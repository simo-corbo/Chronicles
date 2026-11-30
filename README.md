# Chronicles

**The morning paper, printed on a thermal receipt printer.** Every morning the phone lays out a small newspaper: weather, agenda, reminders, news, Wikipedia, a game and a riddle. One tap and it comes out of the printer, so it can be read on paper while the phone stays in the pocket.

Built for a small office (and for anyone with a 58 or 80 mm thermal printer). Flutter app for iOS and Android, printer-agnostic, private by design: everything is read and laid out on the phone.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home: today's paper in its plastic wrapper and one command">
  <img src="docs/screenshots/write.png" width="200" alt="Write: quick prints">
  <img src="docs/screenshots/printed.png" width="200" alt="Printed: the screen dims, enjoy reading">
  <img src="docs/screenshots/reader.png" width="200" alt="Today's page on the phone">
</p>

## How it works

1. **Today's paper arrives in its plastic wrapper.** The front page shows the day's headline, written by fixed rules from the data (a birthday, bad weather, a strike, the first meeting...).
2. **One tap to print.** The wrapper tears off and the paper slides into the slot in sync with the real paper coming out of the printer. The screen dims: the phone gives way to paper.
3. **Everything else is optional.** Browse the page before printing, reorder blocks, pick a template.

<p align="center">
  <img src="docs/screenshots/onboarding-welcome.png" width="200" alt="Setup: the desk">
  <img src="docs/screenshots/onboarding-news.png" width="200" alt="Setup: the camera moves to the radio to pick the news">
  <img src="docs/screenshots/settings.png" width="200" alt="Settings: the desk, one object per section">
  <img src="docs/screenshots/settings-markets.png" width="200" alt="Settings: the note with the chart opens rates and markets">
</p>

## What goes in the edition

| Block | Source | Notes |
|---|---|---|
| Headline | the edition's own data | rules, no generated text |
| Weather, air quality, pollen, moon | [Open-Meteo](https://open-meteo.com) (CAMS for air) | any city in the world |
| Agenda, reminders, birthdays, tomorrow | the phone's calendar (EventKit / CalendarContract), `.ics` links | Google and Microsoft accounts ready, see below |
| News | RSS: built-in outlets and your own feeds | |
| Wikipedia | Wikimedia feed | featured article, on this day, most read, picture of the day (dithered for thermal paper) |
| Strikes (Italy) | Ministero delle Infrastrutture e dei Trasporti, public RSS | national plus any regions and provinces |
| Exchange rates | ECB reference rates via [Frankfurter](https://frankfurter.dev) | |
| Markets | Yahoo Finance public chart endpoint (not an official API) | chosen securities and indices: last close, change, the month as a line; only the symbol is sent |
| Countdowns, bins, handwritten notes | set in the app | notes are blank ruled lines, to write on with a pen |
| Games | generated on the phone from the date | sudoku (3 levels), word search, maze, in turn or fixed |
| Riddle of the day | riddles written for the app, and a quiz from the [Open Trivia Database](https://opentdb.com) (CC BY-SA 4.0, bundled) | the same for everybody, answer in the next edition |
| Did you know… | Wikipedia main page (English) | |

No accounts, keys or servers are needed for any of the above.

<p align="center">
  <img src="docs/screenshots/games.png" width="200" alt="Games: today's puzzles as cards">
</p>

## Receipt templates

Templates are data ([`ReceiptTemplate`](app/lib/receipt/template.dart)): masthead kind, fonts, how sections open, cover picture. Four come with the app.

<p align="center">
  <img src="docs/screenshots/receipt-newspaper.png" width="190" alt="Newspaper template">
  <img src="docs/screenshots/receipt-paper.png" width="190" alt="Scientific paper template">
  <img src="docs/screenshots/receipt-tabloid.png" width="190" alt="Tabloid template">
  <img src="docs/screenshots/receipt-minimal.png" width="190" alt="Basic template">
</p>

## Privacy

- Calendar, reminders and mail are read on the phone and never leave it.
- Account tokens and calendar links live in the Keychain (iOS) or encrypted storage (Android).
- There is no backend. The only server-side piece, an optional stateless relay for Discord, keeps nothing (see [relay](relay/README.md)).

## Printers

Any ESC/POS thermal printer over Bluetooth LE or the network (TCP 9100), 58 or 80 mm. A simulated printer is available in debug builds.

## Getting started

```sh
dart pub get
cd app && flutter run
```

Debug-only shortcuts for screenshots: `--dart-define=CHRONICLES_START=home|print|reader|settings|games|write-sample|ob<N>` and `--dart-define=CHRONICLES_LOCALE=it`. `tools/screenshots.sh <simulator-udid>` regenerates the images above.

On your own iPhone with a free Apple ID: `tools/iphone.sh`, see [docs/IPHONE.md](docs/IPHONE.md). On Android: `tools/android.sh` builds the APK (and installs it on a connected phone); the APK can be shared as it is.

Optional: Google and Microsoft sign-in need your own OAuth client ids, see [docs/ACCOUNTS.md](docs/ACCOUNTS.md).

## Repository

| Path | What |
|---|---|
| `app/` | Flutter app |
| `packages/edition` | blocks catalogue, layout, length composition |
| `packages/sources` | data sources behind small interfaces (pure Dart, tested) |
| `packages/games` | sudoku, word search, maze, riddles |
| `packages/printing` | ESC/POS, bitmaps, transports |
| `relay/` | optional Cloudflare Worker for Discord (paused) |
| `docs/` | [architecture](docs/ARCHITECTURE.md), [roadmap](docs/ROADMAP.md), [plan](docs/PLAN.md), [changelog](CHANGELOG.md) |

## Licence

Code under the [MIT licence](LICENSE). Bundled third-party material keeps its own terms: fonts under the SIL Open Font License, quiz questions under CC BY-SA 4.0 (see Credits).

## Credits

Made with love by Simone Corbo.

Quiz questions: Open Trivia Database, CC BY-SA 4.0 (see `packages/games/lib/src/data/NOTICE.md`). Paintings: Art Institute of Chicago, CC0.

Fonts: Inter, Source Serif 4, Playfair Display, Oswald, UnifrakturMaguntia (SIL Open Font License, see `app/assets/fonts/OFL.txt`).
