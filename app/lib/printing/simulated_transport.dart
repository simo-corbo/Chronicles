import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';

/// Accepts bytes at roughly the pace of a Bluetooth thermal printer and discards them.
/// Debug builds only: lets the whole print flow run before a real printer is paired.
class SimulatedTransport implements PrinterTransport {
  SimulatedTransport({this.bytesPerSecond = 24000});

  final int bytesPerSecond;
  var bytesReceived = 0;

  @override
  int get maxWriteLength => 180;

  @override
  Future<void> open() async => bytesReceived = 0;

  @override
  Future<void> write(Uint8List bytes) async {
    bytesReceived += bytes.length;
    await Future<void>.delayed(Duration(microseconds: bytes.length * 1000000 ~/ bytesPerSecond));
  }

  @override
  Future<void> close() async {}
}
