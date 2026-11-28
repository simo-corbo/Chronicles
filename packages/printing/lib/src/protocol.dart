import 'dart:typed_data';

import 'bitmap.dart';
import 'profile.dart';

/// What to print. Always a raster: layout and fonts are the renderer's job, not the printer's.
class PrintJob {
  const PrintJob(this.image);
  final MonoBitmap image;
}

/// Turns a job into the byte stream a family of printers understands.
abstract interface class PrinterProtocol {
  String get id;

  /// Ordered byte chunks; transports may split them further but never reorder them.
  List<Uint8List> encode(PrintJob job, PrinterProfile profile);
}

/// The protocols the app knows. Supporting a new printer family = registering one more.
class ProtocolRegistry {
  ProtocolRegistry([Iterable<PrinterProtocol> protocols = const []]) {
    protocols.forEach(register);
  }

  final _byId = <String, PrinterProtocol>{};

  void register(PrinterProtocol protocol) => _byId[protocol.id] = protocol;

  PrinterProtocol forProfile(PrinterProfile profile) =>
      _byId[profile.protocol] ?? (throw StateError('no protocol "${profile.protocol}" for ${profile.id}'));

  Iterable<String> get ids => _byId.keys;
}
