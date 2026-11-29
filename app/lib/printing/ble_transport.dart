import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';

/// A GATT characteristic as far as printing cares.
class GattCharacteristic {
  const GattCharacteristic(this.service, this.uuid, {this.write = false, this.writeWithoutResponse = false});
  final String service;
  final String uuid;
  final bool write;
  final bool writeWithoutResponse;
  bool get writable => write || writeWithoutResponse;
}

/// The few Bluetooth operations a print needs. Implemented over universal_ble; tests use a fake.
abstract interface class BleLink {
  Future<void> connect(String deviceId);
  Future<List<GattCharacteristic>> characteristics(String deviceId);
  Future<int> requestMtu(String deviceId, int mtu);
  Future<void> write(String deviceId, GattCharacteristic c, Uint8List bytes, {required bool withoutResponse});
  Future<void> disconnect(String deviceId);
}

/// Service/characteristic pairs used by common thermal printers, most specific first.
/// Matching is on the short form inside the 128-bit UUID.
const knownPrinterCharacteristics = [
  ('18f0', '2af1'), // many 58 mm "BLE printer" modules
  ('49535343-fe7d-4ae5-8fa9-9fafd205e455', '49535343-8841-43f4-a8d4-ecbe34729bb3'), // ISSC / Microchip transparent UART
  ('e7810a71-73ae-499d-8c15-faa9aef0c3f2', 'bef8d6c9-9c21-4c9e-b632-bd58c1009f9f'),
  ('ae30', 'ae01'), // label / sticker printers
  ('ff00', 'ff02'),
  ('fff0', 'fff2'),
];

bool _sameUuid(String full, String short) {
  final f = full.toLowerCase();
  final s = short.toLowerCase();
  return f == s || (s.length == 4 && f.length >= 8 && f.substring(4, 8) == s);
}

/// Picks the characteristic to send print data to: a known printer pair if present,
/// otherwise the first one accepting writes without response, otherwise any writable.
GattCharacteristic? pickPrintCharacteristic(List<GattCharacteristic> all) {
  for (final (service, char) in knownPrinterCharacteristics) {
    for (final c in all) {
      if (c.writable && _sameUuid(c.service, service) && _sameUuid(c.uuid, char)) return c;
    }
  }
  return all.where((c) => c.writeWithoutResponse).firstOrNull ?? all.where((c) => c.write).firstOrNull;
}

class NoPrintCharacteristic implements Exception {
  const NoPrintCharacteristic();
  @override
  String toString() => 'NoPrintCharacteristic';
}

/// Bluetooth LE transport. Chunks follow the negotiated MTU; writes go with response
/// when the printer allows it (slower but never overruns its buffer), otherwise
/// without response with a short pause between chunks.
class BleTransport implements PrinterTransport {
  BleTransport(this.link, this.deviceId, {this.pause = const Duration(milliseconds: 8)});

  final BleLink link;
  final String deviceId;
  final Duration pause;
  GattCharacteristic? _target;
  int _chunk = 20;

  @override
  int get maxWriteLength => _chunk;

  @override
  Future<void> open() async {
    await link.connect(deviceId);
    final target = pickPrintCharacteristic(await link.characteristics(deviceId));
    if (target == null) {
      await link.disconnect(deviceId);
      throw const NoPrintCharacteristic();
    }
    _target = target;
    int mtu;
    try {
      mtu = await link.requestMtu(deviceId, 247);
    } on Object {
      mtu = 23;
    }
    // ATT header takes 3 bytes; some cheap modules misbehave above ~180.
    _chunk = math.max(20, math.min(mtu - 3, 180));
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final target = _target ?? (throw StateError('not open'));
    final withoutResponse = !target.write;
    await link.write(deviceId, target, bytes, withoutResponse: withoutResponse);
    if (withoutResponse) await Future<void>.delayed(pause);
  }

  @override
  Future<void> close() async {
    _target = null;
    await link.disconnect(deviceId);
  }
}
