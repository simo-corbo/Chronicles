# Plan

Scope is frozen in [CHECKPOINT.md](CHECKPOINT.md). This file tracks order and status.

## Done

- Workspace, packages and app shell (see CHANGELOG 0.1.0).
- Relay for Discord, tested, not deployed.

## Next, in order

1. **Print screen** — receipt renderer in the app (dart:ui → `MonoBitmap`), one renderer per block with compact variants, `compose()` to fit, exact 1-bit preview, print with progress and cancel. Simulated printer in debug builds until a real one is connected.
2. **Edition data** — assembler that calls the sources; failures leave a block empty.
3. **Phone agenda and reminders** — EventKit (iOS) and calendar provider (Android) behind `AgendaSource`/`ReminderSource`.
4. **Persistence** — layout and settings on the device.
5. **Transports** — Bluetooth LE and TCP 9100.
6. **Onboarding** — the five permission steps and the morning reminder choice.
7. **Accounts** — Discord sign-in and relay deploy, then Google and Microsoft (free tiers).
8. **On-demand prints** — note, list, QR.

Low priority / coming soon: photos and stickers, other games, photo verification, Notion, Obsidian, mail.

## Open points

- Bluetooth protocol of the target printer is unknown (printer not yet available); ESC/POS assumed.
- Italian crossword clue datasets: licences to verify before use.
- Google in testing mode requires sign-in every 7 days.

## Environment

- Simulator: iPhone 18 Pro (iOS 27.1). The owner's phone is an iPhone 15, which runs iOS 27.0; test on device before releases.
- No paid developer accounts: iOS via AltStore/SideStore, Android via APK.
- Commit messages: plain, no links, no attribution trailers.
