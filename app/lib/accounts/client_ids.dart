/// OAuth client ids of the app's own Google and Microsoft registrations, given at build
/// time from `app/accounts.json` (not in git; see accounts.example.json and
/// README.md, "Google and Microsoft accounts"): `--dart-define-from-file=accounts.json`. Empty means the account
/// is not set up and shows as "coming soon".
abstract final class ClientIds {
  /// Google Cloud → Clients → OAuth client of type iOS.
  static const googleIos = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// Google Cloud → Clients → OAuth client of type Android (custom URI scheme on).
  static const googleAndroid = String.fromEnvironment('GOOGLE_ANDROID_CLIENT_ID');

  /// Google Cloud → Clients → OAuth client of type Desktop app (Windows, Linux), and
  /// its secret, which for this type is not confidential.
  static const googleDesktop = String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_ID');
  static const googleDesktopSecret = String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_SECRET');

  /// Microsoft Entra → App registrations → Application (client) ID.
  static const microsoft = String.fromEnvironment('MICROSOFT_CLIENT_ID');
}
