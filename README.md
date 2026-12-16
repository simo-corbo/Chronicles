# Chronicles

**The morning paper, printed on the nearest printer.** Every morning the app lays out a small newspaper: weather, agenda, reminders, news, Wikipedia, games and a riddle. One tap and it comes out of the printer (a receipt printer, a portable or label printer, an office printer, or a PDF), so it can be read on paper while the phone stays in the pocket.

Chronicles is a Flutter app for iOS, Android, macOS, Windows and Linux. On computers and tablets it uses a desktop layout. It is private by design: everything is read and laid out on the device, and there is no backend.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home: today's paper in its plastic wrapper and one command">
  <img src="docs/screenshots/write.png" width="200" alt="Write: quick prints">
  <img src="docs/screenshots/printed.png" width="200" alt="Printed: the screen dims, enjoy reading">
</p>
<p align="center">
  <img src="docs/screenshots/onboarding-welcome.png" width="200" alt="Setup: the desk">
  <img src="docs/screenshots/onboarding-news.png" width="200" alt="Setup: the camera moves to the radio to pick the news">
  <img src="docs/screenshots/settings.png" width="200" alt="Settings: the desk, one object per section">
  <img src="docs/screenshots/settings-markets.png" width="200" alt="Settings: the note with the chart opens rates and markets">
</p>

**Contents:**
- [How it works](#how-it-works)
- [What you need](#what-you-need)
- [Try it on a simulator](#try-it-on-a-simulator)
- [Install on an iPhone](#install-on-an-iphone)
- [Install on Android](#install-on-android)
- [Install on a computer](#install-on-a-computer)
- [Permissions on the phone](#permissions-on-the-phone)
- [The printer](#the-printer)
- [Calendars without accounts](#calendars-without-accounts)
- [Google and Microsoft accounts](#google-and-microsoft-accounts)
- [What goes in the edition](#what-goes-in-the-edition)
- [Privacy](#privacy)
- [Development](#development)
- [Automatic builds](#automatic-builds)
- [Discord (paused)](#discord-paused)
- [Roadmap](#roadmap)
- [Licence and credits](#licence-and-credits)

## How it works

1. **Today's paper arrives in its plastic wrapper,** once a day. A tap unwraps it; through the day, and with every page turned, it shows more wear. The front page carries the day's headline, written by fixed rules from the data (a birthday, bad weather, a strike, the first meeting), never by generated text.
2. **On the home it lies open, a real newspaper to leaf through where it is:** drag a page by its edge and it folds over to uncover the next, or tap near an edge. On a phone the paper runs on over pages at reading size, one column each; wider screens set two or three ruled columns a page. The front page has the masthead, the headline and the picture of the day.
3. **One tap prints it.** With several printers, a choice first; then the whole screen becomes that printer and the paper comes out of it. There is no print preview: what goes on the paper, and in which order, is set in the settings.
4. **Settings are a desk,** the fourth section of the app. Each object opens its part: the paper its look, the scissors the order of the blocks, the stamp the masthead, the lamp switches light and dark. The first-run setup walks across the same desk.
5. **Games** (sudoku, word search, maze, chess problems, the riddle) each have their own options, are solved on the phone as on paper, and take turns in the edition.

## What you need

- **Phone or computer:**
  - an iPhone with iOS 15 or later, or an Android phone with Android 7 (API 24) or later;
  - or a computer: macOS 12 or later, Windows 10 or later, or a recent 64-bit Linux.
- **Printer:** any of these (debug builds also include a simulated one):
  - a thermal receipt or portable printer, 58 or 80 mm, speaking ESC/POS, over Bluetooth LE or the network (raw TCP, port 9100);
  - a label printer speaking TSPL, same connections (best effort, untested on hardware);
  - the ETIKEZ PM290C sticker printer (54 mm, the Labelnize app's printers), over Bluetooth LE, recognised by its name and tested on hardware;
  - an office printer known to the system (AirPrint, Windows, CUPS);
  - or none: the paper as a PDF.
- **To build for iPhone:** a Mac with Xcode and a free Apple ID.
- **To build for Android:** Android Studio, or the Android SDK command-line tools.
- **To build for Windows or Linux:** a Windows or Linux computer, or the [automatic builds](#automatic-builds).
- **Flutter 3.47 or later** (Dart 3.13).

```sh
git clone <this repository> && cd Chronicles
dart pub get
```

## Try it on a simulator

```sh
cd app
flutter run          # picks a running simulator or emulator
```

Debug builds offer a **simulated printer**, so the whole flow can be tried without hardware. Google and Microsoft sign-in show as "coming soon" until [their ids are set up](#google-and-microsoft-accounts).

## Install on an iPhone

A free Apple ID is enough. Apps signed this way **expire after 7 days**: reinstall to renew them. Settings are kept.

1. **Sign in to Xcode.** Go to Xcode → Settings → Accounts → **+** → Apple ID. Select the account, then Manage Certificates → **+** → *Apple Development*.
2. **Prepare the iPhone.**
   - Connect it with a cable, unlock it and tap *Trust*.
   - Turn on Settings → Privacy & Security → **Developer Mode**. The phone restarts.
3. **Build and install:**
   ```sh
   tools/iphone.sh
   ```
   - The first run reads your team from the certificate, or asks for it.
   - It also picks a unique bundle id (`it.chronicles.app…`).
   - Both are saved in `app/ios/Flutter/Signing.xcconfig`, which is not in git.
4. **Trust the developer (first time only).** On the iPhone, open Settings → General → VPN & Device Management → *Apple Development* → **Trust**.

**To update or renew,** run `tools/iphone.sh` again. The app is replaced in place and keeps its settings and linked accounts.

**To install without the cable,** open Xcode → Window → Devices and Simulators, select the iPhone and tick *Connect via network*. Later runs then work on the same Wi-Fi.

`tools/iphone.sh --reset` forgets the saved team and bundle id.

## Install on Android

```sh
tools/android.sh            # builds the APK, installs it on a connected phone
tools/android.sh --build    # builds only
```

The APK is in `app/build/app/outputs/flutter-apk/app-release.apk`. It is signed with the debug key of the computer that builds it.

- **To install on a phone by cable:** turn on Developer options and *USB debugging*, then connect the phone. Updates are installed over the existing app and keep its settings.
- **To share the APK:** send the file. The recipient allows *Install unknown apps* for the app they open it with (Files, a browser), then opens it.
- **Updates from another computer:** they must be signed with the same key. Build from the same computer, or keep `~/.android/debug.keystore`.

## Install on a computer

Ready-made builds for every platform come from the [automatic builds](#automatic-builds).

- **macOS:** unzip `chronicles-macos.zip` and move *Chronicles* to Applications.
  - The app is not notarized (that needs a paid Apple account). The first time, open it, then go to System Settings → Privacy & Security → *Open Anyway*.
  - To build it yourself and install it in Applications: `tools/mac.sh` (`--build` only builds it). Updates keep the settings.
- **Windows:** unzip `chronicles-windows.zip` anywhere and run `chronicles.exe`. SmartScreen may warn about an unknown publisher: choose *More info → Run anyway*.
- **Linux:** extract `chronicles-linux-x64.tar.gz` and run `bundle/chronicles`. It needs GTK 3 and libsecret, plus a keyring (GNOME Keyring or KWallet) to keep sign-ins. On Debian or Ubuntu:
  ```sh
  sudo apt install libgtk-3-0 libsecret-1-0
  ```

**What works where:**
- The system calendar and reminders can be read on phones and on the Mac. On Windows and Linux, use [calendar links](#calendars-without-accounts).
- Google and Microsoft accounts work everywhere. The Mac uses the iOS client id; Windows and Linux sign in through the default browser and use the desktop client.
- Printers work over Bluetooth LE and over the network everywhere.

## Permissions on the phone

The app asks for each permission at the step that needs it, during setup or in settings. Every one is optional: a refused permission only leaves its block empty.

| Permission | iOS | Android | Used for |
|---|---|---|---|
| Calendar | *Full access to Calendars* (also on macOS) | *Calendar* | today's events, tomorrow, birthdays |
| Reminders | *Full access to Reminders* | not available | one list of reminders, chosen in settings |
| Bluetooth | *Bluetooth* | *Nearby devices* (Android 11 and earlier: *Location*, needed by the system to scan) | finding and talking to the printer |
| Local network | *Local Network* (only with a network printer) | not needed | reaching a printer by IP address |

**To change a permission later,** go to iOS Settings → Chronicles, or to Android Settings → Apps → Chronicles → Permissions. In the app, Settings → calendar (on the desk) shows the current state and opens the system settings when access was refused.

**Calendars from your accounts come for free.** On iOS, add an account in Settings → Calendar → Accounts (Google, Outlook, Exchange, iCloud…). On Android, add it in the Google Calendar app or the vendor's calendar app. Its events then reach Chronicles through the phone, with no sign-in in the app. If the same calendar also comes from a [linked account](#google-and-microsoft-accounts) or an `.ics` link, each event is printed once.

## The printer

1. Turn the printer on, load the paper and keep it near the phone.
2. Open the printer step of the setup, or Settings → printer (on the desk) → *Printers*:
   - **Bluetooth:** nearby printers are listed after a short search; pick yours. **Do not pair it in the system Bluetooth settings,** because the app connects directly.
   - **Network:** enter its IP address, optionally with `:port` (the default port is 9100).
   - **Office printer:** pick it once from the system's printers. Afterwards it prints straight away, without a dialog (AirPrint on iPhone and Mac, the installed printers on Windows, CUPS `lp` on Linux). On Android the system shows its print screen each time.
   - **PDF file:** the paper in A4, to save or share.
3. For thermal printers, say what kind it is (receipt, portable, label) and the paper width (58 or 80 mm). The kind decides how the printing looks on screen; label printers are driven with TSPL. A model the app knows by its Bluetooth name (the PM290C) brings its own paper and way of printing, and only the kind is asked.
4. To test, print a short note from *Write*.

Thermal printers get the receipt, cut to the maximum length set with the scissors on the desk (blocks are shortened or dropped by priority); they must speak ESC/POS raster graphics (`GS v 0`), as most generic thermal printers do. Office printers and PDF get the newspaper page in A4, in columns.

## Calendars without accounts

Any calendar published as an `.ics` link can be added in Settings → calendar → *Calendars by link*. Links are kept in the Keychain or encrypted storage.

- **Google Calendar:** on the web, open the calendar's settings and copy *Secret address in iCal format*.
- **Outlook:** in Outlook on the web, go to Settings → Calendar → Shared calendars → *Publish a calendar*, and copy the ICS link.
- **School, team or sports calendars:** any `https://…ics` address.

## Google and Microsoft accounts

Linking an account adds its calendar and its **important unread mail** to the edition. Phones cannot read the mail of the system Mail app, so mail needs a linked account.

Sign-in is OAuth 2.0 (authorization code + PKCE). The app is a public client: the desktop client's "secret" ships inside the app, as Google expects for installed apps, and protects nothing. Tokens stay in the system's secure storage (Keychain, Android Keystore, Windows Credential Manager, Linux Secret Service), and access is read-only:

| Provider | Scopes | What is read |
|---|---|---|
| Google | `calendar.readonly`, `gmail.metadata`, `openid email profile` | events of the calendars shown in Google Calendar; sender, subject and labels of unread inbox mail |
| Microsoft | `Calendars.Read`, `Mail.ReadBasic`, `User.Read`, `offline_access`, `openid profile email` | events of the default calendar; sender, subject, flag and importance of unread inbox mail |

**Who does what:**
- Whoever builds the app registers it **once** with Google and Microsoft, and puts the ids in `app/accounts.json` (not in git).
- Each user then only taps *Link* in Settings → phone (on the desk), or in the setup.

### Before starting: the app's identities

- **iOS bundle id:** the `CHRONICLES_BUNDLE_ID` in `app/ios/Flutter/Signing.xcconfig`, written by the first run of `tools/iphone.sh`.
- **Android package:** `it.chronicles.chronicles`.
- **SHA-1** of the key that signs the APK, which is the debug key of the building computer:
  ```sh
  keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA1
  ```
  On a Mac without Java, use Android Studio's copy: `"/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"`.

### Google (console.cloud.google.com)

1. Create a project named `Chronicles`.
2. Under APIs & Services → Library, enable **Google Calendar API** and **Gmail API**.
3. Set up Google Auth Platform:
   - **Branding:** app name `Chronicles`, and your email as support and developer contact. Add no logo, so that no review is needed.
   - **Audience:** user type **External**, status **Testing**. Under *Test users*, add the Gmail address of everyone who will sign in (up to 100).
   - **Data access:** add `.../auth/calendar.readonly` and `.../auth/gmail.metadata`.
4. Create the OAuth clients under Clients → Create client:
   - **iOS:** use the bundle id above; App Store ID and Team ID can stay empty.
   - **Android:** package `it.chronicles.chronicles` and the SHA-1 above. Then open *Advanced settings* and tick **Enable custom URI scheme**.
   - **Desktop app** (Windows and Linux): only a name. Copy both the client id and the client secret.

While the app is in Testing, Google ends the sign-in **after 7 days** and the app shows "Da ricollegare": one tap links it again. Leaving Testing needs Google's verification, which includes a paid security assessment for Gmail. On the first sign-in Google warns that the app is not verified: choose *Continue*.

### Microsoft (entra.microsoft.com, signed in with a personal Microsoft account)

1. Go to App registrations → **New registration**:
   - name `Chronicles`;
   - supported accounts: *Accounts in any organizational directory and personal Microsoft accounts*;
   - redirect URI: platform **Public client/native (mobile & desktop)**, value `it.chronicles.chronicles://auth`. For Windows and Linux, add `http://localhost` on the same platform.
2. Under API permissions → Add → Microsoft Graph → **Delegated**, add `Calendars.Read`, `Mail.ReadBasic`, `offline_access`, `openid`, `profile` and `email` (`User.Read` is already there).
3. Copy Overview → **Application (client) ID**.

Personal accounts (outlook.com, hotmail.com) need no further approval. Work and university accounts (Microsoft 365) may require their IT to approve the app, so they are not supported. Their calendar still arrives through the phone's Calendar.

### Where the ids go

```sh
cp app/accounts.example.json app/accounts.json
```

```json
{
  "GOOGLE_IOS_CLIENT_ID": "1234-abcd.apps.googleusercontent.com",
  "GOOGLE_ANDROID_CLIENT_ID": "1234-efgh.apps.googleusercontent.com",
  "GOOGLE_DESKTOP_CLIENT_ID": "1234-ijkl.apps.googleusercontent.com",
  "GOOGLE_DESKTOP_CLIENT_SECRET": "GOCSPX-...",
  "MICROSOFT_CLIENT_ID": "00000000-0000-0000-0000-000000000000"
}
```

- `tools/iphone.sh`, `tools/android.sh` and `tools/mac.sh` pass the file to the build; the automatic builds take it from the `ACCOUNTS_JSON` secret.
- With `flutter run`, add `--dart-define-from-file=accounts.json`.
- An empty id leaves that account as "coming soon". Rebuild and reinstall after changing the file.

### Important mail

Only unread messages that meet **at least one** rule are printed. The count at the top is the whole inbox. Each user sets the rules in Settings → phone:

- marked by the service ("Important" in Gmail, "Focused" in Outlook);
- starred or flagged;
- high priority;
- from chosen senders or domains (`relatore@uni.it`, `@uni.it`).

The subject can be hidden, so that only senders are printed, because the paper stays on the desk.

## What goes in the edition

Blocks are turned on, ordered and trimmed with the scissors on the desk (Settings), or in the setup.

| Block | Source | Notes |
|---|---|---|
| Headline | the edition's own data | fixed rules, no generated text |
| Weather, air quality, pollen, moon | [Open-Meteo](https://open-meteo.com) (CAMS for air) | any city; only rounded coordinates are sent |
| Agenda, reminders, birthdays, tomorrow | phone calendar and reminders, `.ics` links, linked accounts | duplicates removed |
| News | RSS: built-in outlets and your own feeds | headline and first line, as published |
| Wikipedia | Wikimedia feed | featured article, on this day, most read, picture of the day, "Did you know" |
| Strikes (Italy) | Ministero delle Infrastrutture e dei Trasporti, public RSS | national, plus any regions and provinces |
| Exchange rates | ECB reference rates via [Frankfurter](https://frankfurter.dev) | |
| Markets | Yahoo Finance public chart endpoint (not an official API) | chosen securities and indices: last close, change and the month as a line; only the symbol is sent |
| Mail | linked Google and Microsoft accounts | important unread only |
| Countdowns, bins, handwritten notes | set in the app | notes are blank ruled lines |
| Games | generated on the phone from the date | sudoku (3 levels), word search (theme, grid, words, directions), maze (3 sizes), chess (mate in one or two, from 240 problems composed by search with unique solutions); in turn among the chosen ones |
| Riddle of the day | riddles written for the app, and a quiz from the [Open Trivia Database](https://opentdb.com) (bundled) | the same for everybody, answered in the next edition |

Everything except mail works without accounts, keys or servers.

**Receipt templates** are data ([`ReceiptTemplate`](app/lib/receipt/template.dart)): masthead, fonts, section style and cover picture. Four come with the app.

<p align="center">
  <img src="docs/screenshots/receipt-newspaper.png" width="190" alt="Newspaper template">
  <img src="docs/screenshots/receipt-paper.png" width="190" alt="Scientific paper template">
  <img src="docs/screenshots/receipt-tabloid.png" width="190" alt="Tabloid template">
  <img src="docs/screenshots/receipt-minimal.png" width="190" alt="Basic template">
</p>

## Privacy

- Calendar, reminders, mail and printed text are read on the phone and never leave it.
- The phone talks to each source directly. There are no analytics, no tracking and no backend.
- Tokens and calendar links are kept in the Keychain (iOS) or encrypted storage (Android). Unlinking an account revokes its token.
- Mail bodies are never requested: the scopes only allow headers.

## Development

| Path | What |
|---|---|
| `app/` | Flutter app: `features/` (screens), `state/` (Riverpod, the only bridge to the packages), `receipt/` (rendering), `printing/` (BLE and TCP transports), `core/` (theme, desk, shared UI) |
| `packages/edition` | block catalogue, layout, fit-to-length composition |
| `packages/sources` | data sources behind small interfaces (pure Dart, tested) |
| `packages/games` | sudoku, word search, maze, riddles and quiz data |
| `packages/printing` | ESC/POS, TSPL and the Labelnize printers' protocol, 1-bit bitmaps, printer profiles, transport interfaces |
| `relay/` | Cloudflare Worker for Discord (paused) |
| `tools/` | install scripts, screenshots, icon, quiz download |
| `.github/workflows/` | tests and builds for every platform |

**Rules:**
- Packages know nothing about Flutter, and screens know nothing about HTTP.
- A source that fails leaves only its block empty, and its errors never carry response bodies.
- Games are seeded by the date, so every phone gets the same puzzle.

```sh
(cd app && flutter test)                    # widget and rendering tests
(cd packages/sources && dart test)          # same for each package
(cd app && flutter analyze)
```

**Debug-only switches**, for `flutter run`:
- `--dart-define=CHRONICLES_START=home|print|games|game-<game>|write-sample|settings|settings-<object>|ob<N>` opens a screen. `<game>` is `sudoku`, `wordsearch`, `maze`, `chess` or `riddle`; `<object>` is one of `paper`, `scissors`, `stamp`, `printer`, `window`, `calendar`, `phone`, `notebook`, `radio`, `ticket`, `chart`, `coffee`; `ob<N>` opens setup step N.
- `CHRONICLES_LOCALE=it|en` forces the language.
- `CHRONICLES_SAMPLE=true` uses an invented edition and fetches nothing.
- `CHRONICLES_SNAPSHOT=<seconds>` makes the app save a PNG of its own window (desktop screenshots without screen-recording rights). `tools/mac_snapshot.sh <start> <out.png>` wraps it for macOS.

**Other tools:**
- `tools/screenshots.sh <simulator-udid>` regenerates the images above from the sample edition.
- `tools/make_icon.py` draws the app icon.
- `tools/fetch_trivia.py` refreshes the bundled quiz.

**Adding a block:**
1. Add a `BlockDefinition` to `Blocks.catalogue` (`packages/edition`).
2. Add a source with tests (`packages/sources`).
3. Add a renderer in `app/lib/receipt/blocks.dart`, its page view in `edition_view.dart`, and its name in the `.arb` files.

**Adding a printer:**
- Most generic printers only need a `PrinterProfile`.
- A different protocol implements `PrinterProtocol`; one that waits for the printer's replies (like `LabelnizeProtocol`) implements `ConversationalProtocol` and needs a `TwoWayTransport`.
- A different connection type implements `PrinterTransport`.
- A model with its own protocol is recognised by its Bluetooth name in `Profiles.forDeviceName`.

## Automatic builds

`.github/workflows/build.yml` runs on every push to `main`, on pull requests and on demand (Actions → Build → *Run workflow*).

1. It runs the package and app tests.
2. It builds:
   - Android APK;
   - iOS IPA, unsigned, to re-sign with AltStore, SideStore or Xcode;
   - macOS app (zip);
   - Windows app (zip);
   - Linux bundle (tar.gz).
3. Each build can be downloaded from the run's *Artifacts*.

**To publish a version,** push a tag. A GitHub release is created with all the builds attached:
```sh
git tag v1.0.0 && git push origin v1.0.0
```

**Optional repository secrets** (Settings → Secrets and variables → Actions):
- `ACCOUNTS_JSON`: the contents of `app/accounts.json`, so the builds include the Google and Microsoft client ids.
- `ANDROID_DEBUG_KEYSTORE`: the output of `base64 -i ~/.android/debug.keystore`. With it, the APK is signed with the key whose SHA-1 is registered with Google; without it, Google sign-in fails on the CI-built APK.

## Discord (paused)

A bot token cannot ship inside a phone app, so Discord channels would be read through `relay/`. It is a stateless Cloudflare Worker with no database, no logs, and access limited to members of one server. It is written and tested, but it needs an admin of the server to add a read-only bot.

1. In the Discord developer portal, create an application.
   - Enable the bot's *Message Content Intent*.
   - Invite the bot with *View Channels* and *Read Message History* only.
2. Fill `GUILD_ID`, `REQUIRED_ROLE_ID` and `ALLOWED_CHANNEL_IDS` in `relay/wrangler.toml`.
3. Set the token: `npx wrangler secret put DISCORD_BOT_TOKEN`.
4. Deploy: `npm run deploy`. Or paste `npm run bundle`'s `dist/index.js` into a new Worker from the Cloudflare dashboard.

The relay is tested with `cd relay && npm install && npm test`.

## Roadmap

- First real-printer test (PM290C over Bluetooth): print characteristic, chunk size and pacing.
- Template editor: make your own template from the same data the built-in ones use.
- Official weather alerts (MeteoAlarm).
- More games: killer sudoku, crossword (needs clue data under an open licence), nonogram, kakuro; checking a solved paper game with a photo.
- Other personal mailboxes over IMAP, with an app password.
- Photos and stickers as quick prints.
- Discord, once a server admin adds the bot.

## Licence and credits

The code is under the [MIT licence](LICENSE).

Made with love by Simone Corbo.

Third-party material keeps its own terms:
- **Quiz questions:** Open Trivia Database, CC BY-SA 4.0 ([notice](packages/games/lib/src/data/NOTICE.md)).
- **Paintings:** Art Institute of Chicago, CC0.
- **Fonts:** Inter, Source Serif 4, Playfair Display, Oswald and UnifrakturMaguntia, under the SIL Open Font License ([`OFL.txt`](app/assets/fonts/OFL.txt)).
