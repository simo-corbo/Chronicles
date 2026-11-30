# Google and Microsoft accounts

The app signs in with OAuth 2.0 (authorization code + PKCE) as a public client, without a secret. The phone talks to Google and Microsoft directly. Tokens stay in the Keychain (iOS) or in encrypted storage (Android).

The registrations below are done **once, by whoever builds the app**. After that each user only taps *Continue with Google / Microsoft*.

| Provider | Scopes | What is read |
|---|---|---|
| Google | `calendar.readonly`, `gmail.metadata`, `openid email profile` | events of the calendars shown in Google Calendar; sender, subject and labels of unread inbox mail |
| Microsoft | `Calendars.Read`, `Mail.ReadBasic`, `User.Read`, `offline_access`, `openid profile email` | events of the default calendar; sender, subject, flag and importance of unread inbox mail |

## Where the ids go

The client ids are not in git. They live in `app/accounts.json`, which is git-ignored:

```sh
cp app/accounts.example.json app/accounts.json   # then fill it in
```

```json
{
  "GOOGLE_IOS_CLIENT_ID": "1234-abcd.apps.googleusercontent.com",
  "GOOGLE_ANDROID_CLIENT_ID": "1234-efgh.apps.googleusercontent.com",
  "MICROSOFT_CLIENT_ID": "00000000-0000-0000-0000-000000000000"
}
```

`tools/iphone.sh` and `tools/android.sh` pass the file to the build when it exists. For `flutter run`, add `--dart-define-from-file=accounts.json`. Leave an id empty and that account shows as "coming soon".

## Before starting: the two app identities

- **iOS bundle id**: the `CHRONICLES_BUNDLE_ID` in `app/ios/Flutter/Signing.xcconfig`. The first run of `tools/iphone.sh` writes it.
- **Android package**: `it.chronicles.chronicles`. The **SHA-1** of the key that signs the APK is the debug key of the Mac that builds it:
  ```sh
  "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" -list -v \
    -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA1
  ```

## Google Cloud (console.cloud.google.com)

1. Create a project named `Chronicles`.
2. Under **APIs & Services → Library**, enable **Google Calendar API** and **Gmail API**.
3. Set up **Google Auth Platform**:
   - **Branding**: app name `Chronicles`, your email as support and developer contact. No logo, so that no review is needed.
   - **Audience**: user type **External**, publishing status **Testing**. Under *Test users*, add the Gmail address of everyone who will sign in (up to 100).
   - **Data access**: add the scopes `.../auth/calendar.readonly` and `.../auth/gmail.metadata`.
4. Create the OAuth clients under **Clients → Create client**:
   - **iOS**: bundle id as above; App Store ID and Team ID can stay empty. The client id goes in `GOOGLE_IOS_CLIENT_ID`.
   - **Android**: package `it.chronicles.chronicles`, the SHA-1 as above. Then open *Advanced settings* and tick **Enable custom URI scheme**. The client id goes in `GOOGLE_ANDROID_CLIENT_ID`.

While the app is in Testing, Google ends the sign-in after 7 days and the app shows "Da ricollegare": one tap signs in again. Leaving Testing would need Google's verification, which includes a paid security assessment for Gmail scopes.

## Microsoft Entra (entra.microsoft.com, with a personal Microsoft account)

1. Go to **App registrations → New registration**:
   - name `Chronicles`;
   - supported account types: **Accounts in any organizational directory and personal Microsoft accounts**;
   - redirect URI: platform **Public client/native (mobile & desktop)**, value `it.chronicles.chronicles://auth`.
2. Copy **Overview → Application (client) ID** into `MICROSOFT_CLIENT_ID`.
3. Under **API permissions → Add → Microsoft Graph → Delegated**, add `Calendars.Read`, `Mail.ReadBasic`, `offline_access`, `openid`, `profile`, `email`. `User.Read` is already there. No admin consent is needed for personal accounts.

Work or university accounts (Microsoft 365) may need their IT to approve the app, so they are not supported. Their calendar still reaches the edition through the phone's Calendar app.

## Duplicates

If the same calendar also reaches the phone's Calendar app (an account added in iOS Settings), its events arrive twice. The edition prints each one once: same title and same time, across time zones.
