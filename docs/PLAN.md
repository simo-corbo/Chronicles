# Plan

Scope is frozen in [CHECKPOINT.md](CHECKPOINT.md). This file tracks order and status.

## Done

- Workspace, packages and app shell (see CHANGELOG 0.1.0).
- Relay for Discord, tested, not deployed — **paused** (no admin access to the office server to add the bot).
- Print screen and receipt renderer, with real weather/news/Wikipedia and simulated printing (debug).
- Receipt polish (icons, sharper 1-bit text, previous sudoku solution).
- Persistence of layout, settings and game choice.
- Main screens; quick prints (note, list, QR).
- Home with the 3D newspaper (open by drag, vector preview of the edition, folds while printing); 3D printer in the print sheet; sheets, 2.5D transitions, modern theme.
- First-run setup (name, calendar/reminders, accounts, weather, printer).
- Google and Microsoft sign-in (PKCE, tokens in the Keychain), their calendars in the agenda, Posta block.
- Settings; Bluetooth LE and TCP transports with printers saved on the device (tested with fakes and a local socket; not yet with a real printer).
- Phone calendar and reminders (native, read-only). Verified with tests and a simulator build; not yet with real events on a device.

## Next, in order

1. **Accounts: configuration** — app side done (sign-in, calendar in the agenda, Posta block); needs the Google and Microsoft client ids (`docs/ACCOUNTS.md`), then a real sign-in test.

2. **Morning reminder** — opt-in local notification at a chosen time (last onboarding step, needs a notifications plugin).

Later in the receipt: tomorrow and birthdays blocks.

Paused: Discord (sign-in, relay deploy, Discord block). Code stays in `relay/`; resumes if a server admin adds the bot.

Low priority / coming soon: photos and stickers, other games, photo verification, Notion, Obsidian, mail.

## Open points

- First real-printer test: check the BLE characteristic chosen and the write pacing on the PM290C.

- Bluetooth protocol of the target printer is unknown (printer not yet available); ESC/POS assumed.
- Italian crossword clue datasets: licences to verify before use.
- Google in testing mode requires sign-in every 7 days.

## Environment

- Simulator: iPhone 18 Pro (iOS 27.1). The owner's phone is an iPhone 15, which runs iOS 27.0; test on device before releases.
- No paid developer accounts: iOS via AltStore/SideStore, Android via APK.
- Commit messages: plain, no links, no attribution trailers.
