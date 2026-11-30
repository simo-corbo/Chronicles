import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'http.dart';

/// An OAuth 2.0 public client for a native app: authorization code with PKCE. The
/// device talks to the provider directly; tokens stay on the device.
class OAuthConfig {
  const OAuthConfig({
    required this.authorizeEndpoint,
    required this.tokenEndpoint,
    required this.clientId,
    required this.redirectUri,
    required this.scopes,
    this.authorizeParams = const {},
    this.revokeEndpoint,
    this.clientSecret,
  });

  final Uri authorizeEndpoint;
  final Uri tokenEndpoint;
  final String clientId;
  final String redirectUri;
  final List<String> scopes;

  /// Provider-specific extras, e.g. `prompt`.
  final Map<String, String> authorizeParams;
  final Uri? revokeEndpoint;

  /// Only Google's desktop clients have one, and it is not confidential: it ships
  /// inside the app like the client id (Google, "OAuth 2.0 for installed apps").
  final String? clientSecret;

  /// What the browser returns to: the scheme (`com.example.app` in
  /// `com.example.app:/cb`), or for a loopback redirect the origin
  /// (`http://127.0.0.1:47321`), where the app listens on Windows and Linux.
  String get callbackScheme {
    final uri = Uri.parse(redirectUri);
    return uri.scheme == 'http' ? uri.origin : uri.scheme;
  }
}

class OAuthTokens {
  const OAuthTokens({required this.accessToken, required this.expiresAt, this.refreshToken, this.idToken});

  final String accessToken;
  final DateTime expiresAt;
  final String? refreshToken;
  final String? idToken;

  bool expired(DateTime now) => !now.isBefore(expiresAt.subtract(const Duration(minutes: 1)));

  /// Display claims from the ID token (name, email). Read only for showing who is
  /// signed in; never used for authorization.
  Map<String, Object?> get claims {
    final parts = idToken?.split('.');
    if (parts == null || parts.length != 3) return const {};
    try {
      return jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map<String, Object?>;
    } on Object {
      return const {};
    }
  }

  Map<String, Object?> toJson() => {
        'access': accessToken,
        'expires': expiresAt.toUtc().toIso8601String(),
        'refresh': ?refreshToken,
        'id': ?idToken,
      };

  factory OAuthTokens.fromJson(Map<String, Object?> json) => OAuthTokens(
        accessToken: json['access']! as String,
        expiresAt: DateTime.parse(json['expires']! as String),
        refreshToken: json['refresh'] as String?,
        idToken: json['id'] as String?,
      );
}

/// A sign-in in progress: the URL to open and what is needed to finish it.
class PendingSignIn {
  const PendingSignIn({required this.url, required this.verifier, required this.state});
  final Uri url;
  final String verifier;
  final String state;
}

class OAuthException implements Exception {
  const OAuthException(this.code);

  /// `cancelled`, `denied`, `state_mismatch`, `invalid_grant`, `no_code`, `HTTP 400`...
  final String code;

  /// The refresh token is no longer valid: the user has to sign in again.
  bool get needsSignIn => code == 'invalid_grant';

  @override
  String toString() => 'OAuthException($code)';
}

class OAuthClient {
  OAuthClient(this._http, this.config, {Random? random}) : _random = random ?? Random.secure();

  final http.Client _http;
  final OAuthConfig config;
  final Random _random;

  String _randomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    return String.fromCharCodes(List.generate(length, (_) => chars.codeUnitAt(_random.nextInt(chars.length))));
  }

  static String challenge(String verifier) => base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');

  PendingSignIn begin() {
    final verifier = _randomString(64), state = _randomString(24);
    final url = config.authorizeEndpoint.replace(queryParameters: {
      ...config.authorizeEndpoint.queryParameters,
      'response_type': 'code',
      'client_id': config.clientId,
      'redirect_uri': config.redirectUri,
      'scope': config.scopes.join(' '),
      'state': state,
      'code_challenge': challenge(verifier),
      'code_challenge_method': 'S256',
      ...config.authorizeParams,
    });
    return PendingSignIn(url: url, verifier: verifier, state: state);
  }

  /// Exchanges the code the browser came back with.
  Future<OAuthTokens> finish(PendingSignIn pending, Uri callback) async {
    final q = callback.queryParameters;
    if (q['error'] != null) throw OAuthException(q['error'] == 'access_denied' ? 'denied' : q['error']!);
    if (q['state'] != pending.state) throw const OAuthException('state_mismatch');
    final code = q['code'];
    if (code == null) throw const OAuthException('no_code');
    return _token({
      'grant_type': 'authorization_code',
      'code': code,
      'redirect_uri': config.redirectUri,
      'client_id': config.clientId,
      'code_verifier': pending.verifier,
      'client_secret': ?config.clientSecret,
    });
  }

  Future<OAuthTokens> refresh(OAuthTokens tokens) async {
    final refresh = tokens.refreshToken;
    if (refresh == null) throw const OAuthException('invalid_grant');
    final next = await _token({
      'grant_type': 'refresh_token',
      'refresh_token': refresh,
      'client_id': config.clientId,
      'client_secret': ?config.clientSecret,
    });
    // Some providers (Google) do not send a new refresh token or ID token on refresh.
    return OAuthTokens(
      accessToken: next.accessToken,
      expiresAt: next.expiresAt,
      refreshToken: next.refreshToken ?? refresh,
      idToken: next.idToken ?? tokens.idToken,
    );
  }

  /// Best effort: tells the provider to forget the grant.
  Future<void> revoke(OAuthTokens tokens) async {
    final endpoint = config.revokeEndpoint;
    if (endpoint == null) return;
    try {
      await _http.post(endpoint, body: {'token': tokens.refreshToken ?? tokens.accessToken}).timeout(defaultTimeout);
    } on Object {
      // offline or already revoked: the local tokens are deleted anyway
    }
  }

  Future<OAuthTokens> _token(Map<String, String> form) async {
    final http.Response res;
    try {
      res = await _http.post(config.tokenEndpoint, headers: {'User-Agent': userAgent, 'Accept': 'application/json'}, body: form).timeout(defaultTimeout);
    } on Exception catch (e) {
      throw OAuthException(e.runtimeType.toString());
    }
    Map<String, Object?> json;
    try {
      json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
    } on Object {
      json = const {};
    }
    if (res.statusCode != 200) throw OAuthException(json['error'] as String? ?? 'HTTP ${res.statusCode}');
    final access = json['access_token'];
    if (access is! String) throw const OAuthException('no_token');
    return OAuthTokens(
      accessToken: access,
      expiresAt: DateTime.now().add(Duration(seconds: (json['expires_in'] as num?)?.toInt() ?? 3600)),
      refreshToken: json['refresh_token'] as String?,
      idToken: json['id_token'] as String?,
    );
  }
}
