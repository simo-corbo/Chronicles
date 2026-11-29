/// OAuth client ids of the app's own Google and Microsoft registrations. They are not
/// secrets (native apps are public clients, protected by PKCE); empty means the account
/// is not set up yet and shows as "coming soon". See docs/ACCOUNTS.md.
abstract final class ClientIds {
  /// Google Cloud → Credentials → OAuth client of type iOS.
  static const googleIos = '';

  /// Google Cloud → Credentials → OAuth client of type Android (custom URI scheme on).
  static const googleAndroid = '';

  /// Microsoft Entra → App registrations → Application (client) ID.
  static const microsoft = '';
}
