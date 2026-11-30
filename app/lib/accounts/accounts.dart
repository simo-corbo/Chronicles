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

/// Where the browser returns on Windows and Linux: the app listens there while a
/// sign-in is open. Google's desktop clients and Microsoft's public clients accept any
/// loopback port.
const loopbackPort = 47321;

/// OAuth settings for an account on this platform, or null when not set up.
OAuthConfig? accountConfig(AccountKind kind, {TargetPlatform? platform}) {
  final p = platform ?? defaultTargetPlatform;
  // Windows and Linux: default browser and a loopback address.
  final desktop = p == TargetPlatform.windows || p == TargetPlatform.linux;
  // macOS signs in like iOS: Google's iOS-type client and its reversed-id redirect.
  final ios = p == TargetPlatform.iOS || p == TargetPlatform.macOS;
  switch (kind) {
    case AccountKind.google:
      if (desktop) {
        if (ClientIds.googleDesktop.isEmpty || ClientIds.googleDesktopSecret.isEmpty) return null;
        return Google.config(
          clientId: ClientIds.googleDesktop,
          clientSecret: ClientIds.googleDesktopSecret,
          redirectUri: 'http://127.0.0.1:$loopbackPort',
        );
      }
      final id = ios ? ClientIds.googleIos : ClientIds.googleAndroid;
      if (id.isEmpty) return null;
      return Google.config(clientId: id, redirectUri: ios ? Google.iosRedirect(id) : '$appScheme:/oauth2redirect');
    case AccountKind.microsoft:
      if (ClientIds.microsoft.isEmpty) return null;
      // Microsoft takes loopback redirects registered as `http://localhost`, any port.
      return Microsoft.config(clientId: ClientIds.microsoft, redirectUri: desktop ? 'http://localhost:$loopbackPort' : '$appScheme://auth');
  }
}

/// Where tokens live: the Keychain on iOS and macOS, the Keystore-backed storage on
/// Android, Credential Manager on Windows, the Secret Service (libsecret) on Linux.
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

/// Opens the provider's sign-in page and returns the redirect it came back with: a
/// browser sheet on iOS, macOS and Android; on Windows and Linux the default browser,
/// which returns to a loopback address the app listens on.
abstract interface class AuthBrowser {
  Future<Uri> open(Uri url, String callbackScheme);
}

class SystemAuthBrowser implements AuthBrowser {
  const SystemAuthBrowser();

  @override
  Future<Uri> open(Uri url, String callbackScheme) async {
    try {
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: callbackScheme,
        options: FlutterWebAuth2Options(
          // Ephemeral: the sign-in does not share cookies with Safari/Chrome.
          preferEphemeral: true,
          // Windows and Linux: Google refuses sign-ins inside embedded webviews.
          useWebview: false,
          landingPageHtml: _landingPage(PlatformDispatcher.instance.locale.languageCode == 'it'),
        ),
      );
      return Uri.parse(result);
    } on Object catch (e) {
      throw OAuthException(e.toString().contains('CANCELED') ? 'cancelled' : 'browser');
    }
  }
}

/// What the browser shows once it is back on the loopback address (Windows, Linux).
String _landingPage(bool it) {
  final title = it ? 'Accesso concluso' : 'Sign-in finished';
  final body = it ? 'Questa scheda si può chiudere: Chronicles continua da solo.' : 'This tab can be closed: Chronicles carries on by itself.';
  return '<!doctype html><html lang="${it ? 'it' : 'en'}"><head><meta charset="utf-8">'
      '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Chronicles</title>'
      '<style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#F4F1EA;color:#141311;'
      'font:17px/1.5 Georgia,serif}main{max-width:26rem;padding:2rem;text-align:center}'
      'h1{font-size:1.6rem;margin:0 0 .5rem}p{margin:0;color:#57534A}'
      'hr{border:0;border-top:2px solid #141311;margin:1rem auto;width:4rem}'
      '@media(prefers-color-scheme:dark){body{background:#12110E;color:#ECE7DC}p{color:#A8A296}hr{border-color:#ECE7DC}}'
      '</style></head><body><main><h1>Chronicles</h1><hr><p><strong>$title.</strong> $body</p></main></body></html>';
}
