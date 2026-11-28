# Chronicles

The morning edition on a thermal printer, for a small office. Flutter app (iOS + Android), printer-agnostic, private by design: everything is read and laid out on the phone.

- [Checkpoint v1](docs/CHECKPOINT.md): frozen features and decisions
- [Architecture](docs/ARCHITECTURE.md): packages, rules, how to add blocks and printers
- [Relay](relay/README.md): the only server-side piece, for Discord

```sh
dart pub get
(cd app && flutter run)
```
