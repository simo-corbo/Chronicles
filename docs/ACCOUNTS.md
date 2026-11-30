# Google and Microsoft accounts

The app signs in with OAuth 2.0 authorization code + PKCE, as a public client (no
secret). The phone talks to Google/Microsoft directly; tokens are kept in the Keychain
(iOS) / encrypted storage (Android). Read-only scopes:

| Provider | Scopes | What is read |
|---|---|---|
| Google | `calendar.readonly`, `gmail.metadata`, `openid email profile` | events of the calendars shown in Google Calendar; sender and subject of unread inbox mail |
| Microsoft | `Calendars.Read`, `Mail.ReadBasic`, `User.Read`, `offline_access`, `openid profile email` | events of the default calendar; sender and subject of unread inbox mail |

Client ids go in `app/lib/accounts/client_ids.dart`. Empty = the account shows "coming soon".

## Google Cloud

1. console.cloud.google.com → new project `Chronicles`.
2. APIs & Services → Library: enable **Google Calendar API** and **Gmail API**.
3. Google Auth Platform → Branding: app name, support email. Audience: **External**, status **Testing**; add each user's address under *Test users* (max 100).
4. Data access → Add scopes: `.../auth/calendar.readonly`, `.../auth/gmail.metadata`.
5. Clients → Create → **iOS**, bundle id: the `CHRONICLES_BUNDLE_ID` in `app/ios/Flutter/Signing.xcconfig` (written by `tools/iphone.sh`; `it.chronicles.chronicles` without it) → `ClientIds.googleIos`.
6. Clients → Create → **Android**, package `it.chronicles.chronicles`, SHA-1 of the signing key; Advanced settings → **Enable custom URI scheme** → `ClientIds.googleAndroid`.

Testing status: Google expires the grant after 7 days; the app shows "Da ricollegare".
Leaving Testing would need Google's verification (and a paid security assessment for
`gmail.metadata`), so the app stays in Testing.

## Microsoft Entra

1. entra.microsoft.com → App registrations → New registration, name `Chronicles`.
   Supported accounts: **any organizational directory and personal Microsoft accounts**.
   Redirect URI: platform **Public client/native (mobile & desktop)**, `it.chronicles.chronicles://auth`.
2. Overview → Application (client) ID → `ClientIds.microsoft`.
3. API permissions → Microsoft Graph → Delegated: `Calendars.Read`, `Mail.ReadBasic` (plus the default `User.Read`). No admin consent for personal accounts. A university or company account (Microsoft 365) may block apps not approved by its IT: the sign-in then asks for an admin's approval, and only the IT office can grant it.

## Duplicates

If the same calendar also reaches the phone's Calendar app (an account added in iOS Settings), its events come twice; the edition prints each once (same title and same time, across time zones).
