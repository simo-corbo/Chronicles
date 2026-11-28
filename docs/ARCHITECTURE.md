# Architecture

```
app/  (Flutter: UI, state, wiring, platform plugins)
 ├─ core/        theme tokens, paper widgets, module switchboard, shared UI
 ├─ state/       Riverpod providers: the only bridge between screens and packages
 └─ features/    one folder per screen; screens read state, never call sources directly
packages/  (pure Dart, no Flutter, no platform code, unit-tested)
 ├─ edition/     block catalogue, user layout, fit-to-length composer
 ├─ printing/    1-bit bitmap, dithering, printer profiles, protocol registry (ESC/POS), transport interface
 ├─ sources/     weather, news, Wikipedia, agenda/reminders interfaces, Discord relay client
 └─ games/       seeded generators (sudoku)
relay/      Cloudflare Worker, stateless, for Discord only
tools/      Blender scripts (renders for onboarding and illustrations)
```

## Rules

1. **Data never depends on the view.** Packages know nothing about Flutter; screens know nothing about HTTP.
2. **One interface per capability, many implementations.** `AgendaSource` can be the phone, Google or Microsoft; `PrinterProtocol` can be ESC/POS or a vendor protocol; `PrinterTransport` can be BLE, TCP or a file.
3. **Modules are switchable.** `app/lib/core/modules.dart` and `Blocks.catalogue` list every feature with its availability. A coming-soon module is shown greyed out; enabling it is a one-line change once its implementation exists. Removing one = deleting its definition and implementation.
4. **Deterministic where shared.** Games use `SeededRandom` (own PRNG), so the same date gives the same puzzle on every phone and Dart version.
5. **Failures are local.** A source that fails returns nothing for its block; the edition still prints. Errors never carry response bodies (they may contain personal data).

## Adding a block

1. `packages/edition`: add a `BlockDefinition` to `Blocks.catalogue` (id, priority, droppable).
2. `packages/sources`: add or reuse a source interface and implementation, with tests.
3. `app`: add its renderer (variants from richest to most compact) and its name in the `.arb` files.

## Adding a printer

- Same protocol (most generic printers): add a `PrinterProfile`.
- New protocol: implement `PrinterProtocol` and register it in the `ProtocolRegistry`.
- New connection type: implement `PrinterTransport` in the app.

## Commands

```sh
dart pub get                      # whole workspace
(cd packages/<name> && dart test) # a package
(cd app && flutter test)          # widget tests
(cd app && flutter run)           # run on a device or simulator
(cd relay && npm test)            # relay
```
