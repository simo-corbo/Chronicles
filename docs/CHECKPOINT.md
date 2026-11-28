# Checkpoint v1 — frozen 29 November 2026

New ideas go to **Later** and do not change v1. Status: ✅ in the first build · ⏳ coming soon (visible, disabled).

## Features

| Area | Scope | First build |
|---|---|---|
| Edition | Block editor (order, on/off, settings), scaled preview, automatic fit to max length | ✅ |
| Blocks | Weather, agenda, reminders, tomorrow, news, Wikipedia, game of the day | ✅ |
| Blocks | Discord (channels, custom filters with suggestions, mentions) | ✅ if possible |
| Blocks | Mail (Google/Microsoft: important + count), Notion, Obsidian | ⏳ |
| On-demand prints | Note, list, QR | ✅ |
| On-demand prints | Photo/sticker (halftone), label | ⏳ |
| Games | Sudoku; same for everyone or personal; discreet QR "scan for the solution" | ✅ |
| Games | Photo verification (incl. past photos, date from the QR; manual correction), local scores | ⏳ |
| Games | Crossword (5×5 mini, open-licence clues), word search, maze, kakuro, nonogram, chess "mate in two" (Lichess CC0) | ⏳ |
| Sources | Phone calendar/reminders (EventKit, Android), Open-Meteo, RSS outlets, Wikipedia | ✅ |
| Sources | Google, Microsoft | ✅ if possible |
| Printers | Any Bluetooth thermal printer; 58/80 mm ESC/POS profiles; density; test print | ✅ |
| Onboarding | Greyscale desk, one permission at a time (Discord, calendar, reminders, weather, printer), morning reminder opt-in | ✅ |
| General | Light/dark (system), Italian + English, receipt language separate, iOS + Android | ✅ |

## Decisions

- **Architecture:** everything on the phone. One stateless serverless relay (no database) only to read Discord channels. Access = Discord role on the office server.
- **Privacy:** calendar, reminders, notes, mail, photos and printed text never leave the phone. No analytics, no tracking, no AI. Weather gets rounded coordinates only.
- **No paid accounts:** iOS via AltStore/SideStore (free Apple ID), Android APK. Free Cloudflare, Discord, Google Cloud (testing mode: sign-in every 7 days), Azure.
- **Style:** newspaper typography, square corners, hairlines, accents crimson `#B4123C` (attention) and cobalt `#0047AB` (interactive). The paper is an object on the desk, seen in perspective, and flattens to 2D when opened. Apple-minimal; illustrations later as line drawings from the 3D models.
- **Printing tests without a printer:** preview + 1-bit export + ESC/POS byte tests + TCP 9100 transport.

## Removed

Leaderboard and score comparison · admin web panel · message board · signature and dedication · print queue and remote printing.

## Later

- App skins, like in the old days.
- Onboarding badge showing Discord directly.
- Line-art illustrations from the Blender models.
