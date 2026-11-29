# Changelog

## Unreleased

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
