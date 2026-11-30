import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'client_ids.dart';

enum AccountKind {
  google('Google'),
  microsoft('Microsoft');

  const AccountKind(this.label);
  final String label;
}

/// The app's own scheme: Android package / iOS bundle id. Android redirects come back
/// through it (registered in AndroidManifest.xml).
const appScheme = 'it.chronicles.chronicles';

/// OAuth settings for an account on this platform, or null when not set up.
OAuthConfig? accountConfig(AccountKind kind, {TargetPlatform? platform}) {
  final p = platform ?? defaultTargetPlatform;
  // Windows and Linux would sign in through a loopback address and need their own
  // registrations: not set up yet.
  if (p == TargetPlatform.windows || p == TargetPlatform.linux) return null;
  // macOS signs in like iOS: Google's iOS-type client and its reversed-id redirect.
  final ios = p == TargetPlatform.iOS || p == TargetPlatform.macOS;
  switch (kind) {
    case AccountKind.google:
      final id = ios ? ClientIds.googleIos : ClientIds.googleAndroid;
      if (id.isEmpty) return null;
      return Google.config(clientId: id, redirectUri: ios ? Google.iosRedirect(id) : '$appScheme:/oauth2redirect');
    case AccountKind.microsoft:
      if (ClientIds.microsoft.isEmpty) return null;
      return Microsoft.config(clientId: ClientIds.microsoft, redirectUri: '$appScheme://auth');
  }
}

/// Where tokens live: the Keychain on iOS, the Keystore-backed storage on Android.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class KeychainStore implements SecretStore {
  const KeychainStore();
  // macOS: the login keychain (the data protection keychain needs a paid signing team).
  static const _s = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

class MemorySecretStore implements SecretStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Opens the provider's sign-in page in the system browser sheet and returns the
/// redirect it came back with.
abstract interface class AuthBrowser {
  Future<Uri> open(Uri url, String callbackScheme);
}

class SystemAuthBrowser implements AuthBrowser {
  const SystemAuthBrowser();

  @override
  Future<Uri> open(Uri url, String callbackScheme) async {
    try {
      // Ephemeral: the sign-in does not share cookies with Safari/Chrome.
      final result = await FlutterWebAuth2.authenticate(url: url.toString(), callbackUrlScheme: callbackScheme, options: const FlutterWebAuth2Options(preferEphemeral: true));
      return Uri.parse(result);
    } on Object catch (e) {
      throw OAuthException(e.toString().contains('CANCELED') ? 'cancelled' : 'browser');
    }
  }
}
