# Changelog

## Unreleased

- Android checked on an emulator (Android 17): every main screen, calendar permission and events, Bluetooth permission and printer search, release APK (`tools/android.sh`). Fixes: negative sizes during the first layout, lower row of the desk peeking into the setup's view on narrower screens, paper-coloured launch screen.
- Google and Microsoft client ids out of git: `app/accounts.json` (from `accounts.example.json`), passed at build time by the install scripts.
- Mail: only important unread mail is printed, a message is kept if it meets any rule: marked by the service (Gmail Important, Outlook Focused), starred or flagged, high priority, from chosen senders or domains. Subjects can be hidden (only senders printed). Rules in Settings, under the phone.
- Dark mode checked on every main screen: the desk and the paper stay paper-coloured objects; fixed game card captions and the selected option of the game toggle.
- MIT licence. README screenshots from an invented sample edition (`CHRONICLES_SAMPLE`, debug only): no real news or people.
- Agenda: the same event reaching the phone through more than one path (phone calendar synced with Google or Outlook, the account, an .ics link) is printed once: same title ignoring case and punctuation, same instant across time zones; the copies' details (room) are merged.
- Settings are the desk: tapping an object brings the camera to it and opens only its section underneath (back returns to the desk); no more list repeating the desk. New objects: a radio (news), a train ticket (strikes), a note with a chart (rates and markets); the notebook keeps countdowns, bins and the handwritten-notes lines. Fix: taps on the desk only reached the objects in its top-left corner.
- App icon (`tools/make_icon.py`). Installing on an iPhone with a free Apple ID: `tools/iphone.sh` and [docs/IPHONE.md](docs/IPHONE.md); bundle id and team live in an untracked xcconfig.
- Markets block (Borsa): chosen securities and indices (one-tap indices and commodities, search by name), last close, change and the last month as a line. Data from Yahoo Finance's public chart endpoint, behind a replaceable source; only the symbol is sent.
- Strikes: any number of regions and provinces, also of different regions; a region-wide strike reaches the chosen provinces of that region. Earlier settings are converted.
- Setup: news outlets, strikes and exchange rates steps (tags, one tap each). Strikes area from the official list of regions and provinces, proposed from the weather city; choosing an area or a currency turns its block on. The same pickers in settings.
- Riddle of the day: source chosen in Giochi (mixed, riddles, quiz). The quiz is 376 multiple-choice questions from the Open Trivia Database (CC BY-SA 4.0), bundled by `tools/fetch_trivia.py`, printed with choices A–D, the answer in the next edition, credited in the footer. New block "Lo sapevi che…": Wikipedia's "Did you know…" (English).
- Fixes: "Rifai la configurazione iniziale" now restarts the setup; sudoku difficulty only shown when the sudoku can be printed; the page on the phone follows the chosen template (masthead, fonts, section headers, numbering); sections numbered as they appear.
- Cover under the headline, chosen in settings and in the setup: weather in dots, Wikimedia Commons picture of the day, a public-domain painting (Art Institute of Chicago, CC0), none. Printed dithered, shown in grey on the page and on the home paper.
- Visual previews: template picker with today's page laid out by each template; the template in use and the edition as a receipt strip in settings; cover tiles; game cards with today's sudoku, word search, maze and riddle.
- Redesign, "inchiostro termico": paper, ink and one vermilion; Source Serif titles; rules instead of tinted cards; halftone illustrations generated from the day's weather. The pre-rendered 3D (printer and newspaper frames) and the motion sensor are gone.
- Home: today's paper in its plastic wrapper, one command. Printing tears the wrapper off, feeds the paper into a slot in sync with the real progress (a haptic tick per cm), dims the screen and ends on "Buona lettura". Reading on the phone is secondary (reader page).
- Setup and settings share a drawn desk: the camera moves to the object of each setup step (paper, calendar, phone, window, printer); in settings each object leads to its section. Back navigation in the setup. Credits in settings.
- Receipt templates as data (`ReceiptTemplate`): newspaper (ears, folio line, halftone cover), scientific paper (abstract, Figure 1, numbered sections, references), tabloid (reversed masthead, all-caps headline, black section bars), basic.
- Games: word search (themes, including a lab one) and maze; game of the edition in turn or fixed, with the games in the rotation chosen; sudoku difficulty. Riddle of the day, the same for everybody, answered in the next edition.
- Strikes: province filter.
- Repository ready for GitHub: README with screenshots, roadmap, `tools/screenshots.sh`.
- receipt: headline of the day under the masthead, written by fixed rules from the edition's data (countdown due, birthday, severe weather, national strike, agenda, weather), with a sub-line; no generated text. Note a mano block: blank ruled lines to write on with a pen (3–12 lines).
- New, all without accounts or keys, fetched by the phone directly:
  - calendars by .ics link (Google "secret address", Outlook "publish", school/team calendars): recurring events, exceptions and moved occurrences; links kept in the Keychain;
  - Wikipedia: most read yesterday, "in the news" (English), picture of the day dithered for thermal paper with its credit;
  - weather: European air quality and pollen (Open-Meteo/CAMS), moon phase (computed);
  - blocks: Mancano (countdowns), Rifiuti (bins to put out tonight), Cambi (ECB rates via Frankfurter, with the day's direction), Scioperi (MIT feed: national plus a chosen region, next 3 days);
  - news: custom RSS feeds, picked per section like the built-in outlets.
- app: phone calendar loads as soon as access is granted (the edition now follows the agenda sources instead of reading them once); iOS resets its event store after the grant. Settings → Agenda shows calendar and reminders access (allow, allowed, or open the system settings when refused); access is re-checked when the app comes back to the foreground.
- receipt: Compleanni block (today's events from the birthday calendars, reduced to names; calendars chosen in settings) and Domani block (weather of the first place and tomorrow's first events). Both on the page preview and in the editor.
- Google and Microsoft accounts: OAuth with PKCE straight from the phone, tokens in the Keychain, revoked on unlink. Calendars merge into the agenda; new Posta block (unread count, sender and subject only). Settings rows, optional setup step, expired grants shown as "Da ricollegare". Setup: `docs/ACCOUNTS.md`.
- plan: Discord paused; accounts continue with Google and Microsoft.
- app: the 3D newspaper shows the user's own masthead — frames are rendered with a blank masthead and `newspaper.py` exports its screen corners per frame; the app draws the title warped onto them.
- app: Settings → "Rifai la configurazione iniziale".
- app: first-run setup — welcome, name (sets the masthead), calendar and reminders access (the system prompt now appears only here), weather city, printer; then the newspaper. Debug: `CHRONICLES_START=ob<N>` opens step N.
- app: home redesigned around one object — the newspaper, centred and large; a one-line summary; Leggi and Stampa. Reading fills the screen with the page, with edit and print floating at the bottom. Printer status and settings are round buttons at the top; tabs back to three.
- app: one component to read and edit the edition — the open newspaper shows the page in the user's block order; "Modifica" opens the same page as cuttings to drag and switch, with live length. The Menabò diagram is gone.
- app: the home shows the morning edition as a 3D newspaper (`tools/blender/newspaper.py`): drag it like a page to open it; fully open, the page straightens into a vector preview of today's edition with the real content; printing opens it and folds it back as the paper comes out, with haptic ticks.
- app: Settings tab — printers (Bluetooth search, network by IP, paper width), masthead and name, blocks, maximum length, receipt language, weather places (city search), news outlets per section, reminder list, excluded calendars, Wikipedia languages, accounts (coming soon), privacy and data erase.
- printing: Bluetooth LE transport (universal_ble; picks the print characteristic, chunks to the MTU) and TCP 9100 transport; printers saved on the device.
- sources: Open-Meteo geocoding for place search.
- app: home is one scene — the 3D printer (Blender frame sequences, `tools/blender/animate.py`) turns with the phone's tilt or a drag and prints in place: the paper comes out with the real progress, the button becomes the progress bar.
- app: Edizione and printing from Scrivi/Giochi open as sheets over the page (the page behind steps back); tabs switch with a slight turn in depth; tiles respond to touch in 2.5D.
- app: more modern look — Inter for the interface, rounded controls, softer rules; Fraktur masthead and Playfair titles kept.
- app: every main screen redrawn as on the design canvas (Oggi, Stampa, Menabò, Giochi, Scrivi): type and rules, no perspective sheet, no receipt preview; the edition is shown as a drawn scale diagram.
- app: quick prints — note (title, label, text, quote paragraphs), list, QR — with optional masthead; game of the day printable alone.
- app: layout, settings and game choice kept on the device.
- printing: print jobs can be cancelled between writes (`PrintCancelled`); the transport is always closed.
- app: receipt renderer (dart:ui → 1-bit), one renderer per block with compact variants, fit to max length, receipt strings IT/EN.
- app: edition data assembler (weather, news, Wikipedia, sudoku; agenda/reminders wired, providers pending).
- app: print flow with progress ruler and stop; simulated printer in debug builds.
- app: debug launch shortcut `--dart-define=CHRONICLES_START=print|printing`.
- receipt: weather icons, yesterday's sudoku solution, Inter for running text.
- receipt: sharper 1-bit output — small optical sizes, Playfair only at large sizes, text/rules/grid on whole dots, 14-dot minimum for running text; preview at a whole number of screen pixels per dot.
- app: phone calendar and reminders (EventKit on iOS, CalendarContract on Android; Android has no system reminders), birthday/holiday calendars excluded by name.

## 0.1.0 — 2026-11-29

First scaffold.

- Dart workspace: `app`, `packages/{edition,printing,sources,games}`.
- printing: 1-bit bitmap, dithering (threshold, Floyd–Steinberg, Atkinson), 58/80 mm profiles, ESC/POS raster protocol, protocol registry, transport interface, `Printer` with progress.
- edition: block catalogue with availability, user layout (move, toggle, JSON), fit-to-length composer ported from the Python edition.
- sources: Open-Meteo weather (rounded coordinates), RSS/Atom news with built-in outlets, Wikimedia featured/on-this-day, agenda and reminder interfaces with merge, Discord relay client.
- games: sudoku ported from Python with a deterministic PRNG, shared or personal.
- app: theme tokens (light/dark, crimson and cobalt accents), paper-on-desk widgets, module switchboard with "coming soon", tabs Oggi/Scrivi/Giochi, edition editor, IT/EN.
- relay: stateless Cloudflare Worker for Discord (auth per request, channel allowlist, minimal message fields).
- tools: Blender scripts for printer and desk renders.
- docs: checkpoint v1 and architecture.
