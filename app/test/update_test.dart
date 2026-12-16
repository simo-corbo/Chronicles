import 'dart:io';

import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles/update/app_update.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('versions compare by number, not by text', () {
    expect(compareVersions('0.10.0', '0.9.2'), 1);
    expect(compareVersions('v0.2.0', '0.2.0'), 0);
    expect(compareVersions('0.2.0', '0.2.1'), -1);
    expect(compareVersions('1.0', '0.99.99'), 1);
    expect(compareVersions('0.3.0+5', '0.3.0'), 0);
  });

  test('the version of the app is the one in pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(appVersion, line.split(':').last.trim().split('+').first);
  });

  test('a release from GitHub: its version, notes and the file for each system', () {
    final r = Release.fromJson({
      'tag_name': 'v9.1.0',
      'body': '  Novità  ',
      'html_url': 'https://github.com/simo-corbo/Chronicles/releases/tag/v9.1.0',
      'assets': [
        for (final n in ['chronicles-macos.zip', 'chronicles-android.apk', 'chronicles-windows.zip', 'chronicles-linux-x64.tar.gz', 'chronicles-ios-unsigned.ipa'])
          {'name': n, 'browser_download_url': 'https://example.org/$n'},
      ],
    });
    expect(r.version, '9.1.0');
    expect(r.notes, 'Novità');
    expect(r.isNewer, isTrue);
    for (final (platform, file) in [
      (TargetPlatform.macOS, 'chronicles-macos.zip'),
      (TargetPlatform.android, 'chronicles-android.apk'),
      (TargetPlatform.windows, 'chronicles-windows.zip'),
      (TargetPlatform.linux, 'chronicles-linux-x64.tar.gz'),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(r.download?.pathSegments.last, file);
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(r.download, isNull, reason: 'an iPhone cannot update itself');
    debugDefaultTargetPlatformOverride = null;
    expect(Release.fromJson(const {'tag_name': 'v0.0.1'}).isNewer, isFalse);
  });

  test('settings from the sandboxed app are brought over as they were', () async {
    final store = MemoryStore();
    await importSettings(store, {
      'onboarding': '{"done":true}',
      'extras': '{"theme":"dark"}',
      'not-ours': '{"x":1}',
      'printers': 'broken',
    });
    expect(store.read('onboarding'), {'done': true});
    expect(store.read('extras'), {'theme': 'dark'});
    expect(store.read('not-ours'), isNull);
    expect(store.read('printers'), isNull, reason: 'a broken value is left behind');
  });
}
