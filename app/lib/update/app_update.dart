import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../storage/local_store.dart';

/// This build's version: set from the release tag by the automatic builds, otherwise
/// the version in pubspec.yaml (kept the same by a test).
const appVersion = String.fromEnvironment('CHRONICLES_VERSION', defaultValue: '0.3.0');

/// Where releases are published: the GitHub repository of the app.
const releasesApi = 'https://api.github.com/repos/simo-corbo/Chronicles/releases/latest';

/// -1, 0 or 1 as [a] is older, the same or newer than [b] ("0.10.0" > "0.9.2").
int compareVersions(String a, String b) {
  List<int> parts(String v) => [for (final p in v.replaceFirst(RegExp('^v'), '').split(RegExp(r'[.+-]')).take(3)) int.tryParse(p) ?? 0];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0).compareTo(i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

/// A published version of the app.
class Release {
  const Release({required this.version, required this.notes, required this.page, required this.assets});

  /// Without the leading "v".
  final String version;

  /// What changed, as written on the release page.
  final String notes;
  final Uri page;

  /// File name → download address.
  final Map<String, Uri> assets;

  bool get isNewer => compareVersions(version, appVersion) > 0;

  /// The file for this system, or null where the app cannot update itself (iOS).
  Uri? get download => switch (defaultTargetPlatform) {
        TargetPlatform.macOS => assets['chronicles-macos.zip'],
        TargetPlatform.android => assets['chronicles-android.apk'],
        TargetPlatform.windows => assets['chronicles-windows.zip'],
        TargetPlatform.linux => assets['chronicles-linux-x64.tar.gz'],
        _ => null,
      };

  factory Release.fromJson(Map<String, Object?> j) => Release(
        version: (j['tag_name'] as String? ?? '0').replaceFirst(RegExp('^v'), ''),
        notes: (j['body'] as String? ?? '').trim(),
        page: Uri.parse(j['html_url'] as String? ?? 'https://github.com/simo-corbo/Chronicles/releases'),
        assets: {
          for (final a in (j['assets'] as List? ?? const []).cast<Map<String, Object?>>())
            if (a['name'] case final String name) name: Uri.parse(a['browser_download_url']! as String),
        },
      );
}

/// Asks GitHub for the latest release: one request, nothing about the reader sent.
Future<Release?> latestRelease(http.Client client) async {
  final res = await client.get(Uri.parse(releasesApi), headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'Chronicles'}).timeout(const Duration(seconds: 15));
  if (res.statusCode != 200) return null;
  return Release.fromJson(jsonDecode(res.body) as Map<String, Object?>);
}

/// Thrown when this system cannot install the update by itself.
class UpdateUnsupported implements Exception {
  const UpdateUnsupported();
}

/// Downloads [release] for this system and installs it: on a Mac, Windows and Linux
/// the app replaces itself and starts again; on Android the system installer opens
/// and asks. [onProgress] goes from 0 to 1 with the download.
Future<void> installUpdate(http.Client client, Release release, {void Function(double)? onProgress}) async {
  final url = release.download;
  if (url == null || kIsWeb) throw const UpdateUnsupported();
  final dir = await Directory.systemTemp.createTemp('chronicles-update');
  final file = File('${dir.path}/${url.pathSegments.last}');
  final res = await client.send(http.Request('GET', url));
  if (res.statusCode != 200) throw HttpException('download ${res.statusCode}');
  final total = res.contentLength ?? 0;
  var got = 0;
  final sink = file.openWrite();
  await for (final chunk in res.stream) {
    sink.add(chunk);
    got += chunk.length;
    if (total > 0) onProgress?.call(got / total);
  }
  await sink.close();

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      await const MethodChannel('chronicles/update').invokeMethod<void>('installApk', {'path': file.path});
    case TargetPlatform.macOS:
      // …/Chronicles.app/Contents/MacOS/Chronicles → …/Chronicles.app
      final bundle = File(Platform.resolvedExecutable).parent.parent.parent.path;
      final unpacked = '${dir.path}/new';
      final unzip = await Process.run('/usr/bin/ditto', ['-x', '-k', file.path, unpacked]);
      if (unzip.exitCode != 0) throw ProcessException('ditto', [], '${unzip.stderr}', unzip.exitCode);
      await _swapAndRestart(
        "rm -rf '$bundle' && /usr/bin/ditto '$unpacked/Chronicles.app' '$bundle' && /usr/bin/open '$bundle'",
      );
    case TargetPlatform.linux:
      final home = File(Platform.resolvedExecutable).parent.path;
      await _swapAndRestart("tar -xzf '${file.path}' -C '$home' --strip-components=1 && '${Platform.resolvedExecutable}' &");
    case TargetPlatform.windows:
      final home = File(Platform.resolvedExecutable).parent.path;
      await Process.start(
        'powershell',
        [
          '-NoProfile',
          '-Command',
          "Wait-Process -Id $pid -ErrorAction SilentlyContinue; Expand-Archive -Force -Path '${file.path}' -DestinationPath '$home'; Start-Process '${Platform.resolvedExecutable}'",
        ],
        mode: ProcessStartMode.detached,
      );
      exit(0);
    default:
      throw const UpdateUnsupported();
  }
}

/// Runs [then] once this process has quit, from a shell of its own, and quits.
Future<void> _swapAndRestart(String then) async {
  await Process.start('/bin/sh', ['-c', 'while kill -0 $pid 2>/dev/null; do sleep 0.2; done; $then'], mode: ProcessStartMode.detached);
  exit(0);
}

/// On a Mac, the settings saved while the app was sandboxed live in its container:
/// the first time it runs without the sandbox, each one is read from there and written
/// through [store], so it lands where the app now keeps them. Nothing happens once the
/// app has settings of its own, or when there is nothing to bring.
Future<void> bringOverSandboxedSettings(LocalStore store, {String bundleId = 'it.chronicles.chronicles'}) async {
  if (kIsWeb || !Platform.isMacOS) return;
  final home = Platform.environment['HOME'];
  if (home == null || home.contains('/Library/Containers/')) return; // still sandboxed
  if (store.read(StoreKeys.onboarding) != null) return; // settings of its own
  final old = File('$home/Library/Containers/$bundleId/Data/Library/Preferences/$bundleId.plist');
  if (!old.existsSync()) return;
  final json = await Process.run('/usr/bin/plutil', ['-convert', 'json', '-o', '-', old.path]);
  if (json.exitCode != 0) return;
  await importSettings(store, jsonDecode(json.stdout as String) as Map<String, Object?>);
}

/// Writes into [store] every known setting found in [saved] (key → JSON text).
Future<void> importSettings(LocalStore store, Map<String, Object?> saved) async {
  for (final key in StoreKeys.all) {
    if (saved[key] case final String text) {
      try {
        if (jsonDecode(text) case final Map<String, Object?> value) await store.write(key, value);
      } on FormatException {
        // a value that is not ours stays behind
      }
    }
  }
}
