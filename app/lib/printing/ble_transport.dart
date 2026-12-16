import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';

/// A GATT characteristic as far as printing cares.
class GattCharacteristic {
  const GattCharacteristic(this.service, this.uuid, {this.write = false, this.writeWithoutResponse = false, this.notify = false});
  final String service;
  final String uuid;
  final bool write;
  final bool writeWithoutResponse;

  /// Sends notifications (or indications): how a printer talks back.
  final bool notify;
  bool get writable => write || writeWithoutResponse;
}

/// The few Bluetooth operations a print needs. Implemented over universal_ble; tests use a fake.
abstract interface class BleLink {
  Future<void> connect(String deviceId);
  Future<List<GattCharacteristic>> characteristics(String deviceId);
  Future<int> requestMtu(String deviceId, int mtu);
  Future<void> write(String deviceId, GattCharacteristic c, Uint8List bytes, {required bool withoutResponse});

  /// What [c] notifies, subscribed while listened to.
  Stream<Uint8List> notifications(String deviceId, GattCharacteristic c);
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

/// Where printers that talk back answer, for the characteristic they are written on.
const knownReplyCharacteristics = {'ff02': 'ff01', 'ae01': 'ae02', '2af1': '2af0'};

/// The characteristic a printer answers on, for the one print data goes to: the known
/// partner if present, otherwise the first that notifies in the same service.
GattCharacteristic? pickReplyCharacteristic(List<GattCharacteristic> all, GattCharacteristic target) {
  final sameService = all.where((c) => c.notify && c.service.toLowerCase() == target.service.toLowerCase());
  for (final MapEntry(key: write, value: reply) in knownReplyCharacteristics.entries) {
    if (!_sameUuid(target.uuid, write)) continue;
    final known = sameService.where((c) => _sameUuid(c.uuid, reply)).firstOrNull;
    if (known != null) return known;
  }
  return sameService.firstOrNull;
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
/// without response with a short pause between chunks. For printers that talk back,
/// [incoming] carries their replies; nothing is subscribed until it is listened to.
class BleTransport implements TwoWayTransport {
  BleTransport(this.link, this.deviceId, {this.pause = const Duration(milliseconds: 8)});

  final BleLink link;
  final String deviceId;
  final Duration pause;
  GattCharacteristic? _target;
  GattCharacteristic? _reply;
  int _chunk = 20;

  @override
  int get maxWriteLength => _chunk;

  @override
  Future<void> open() async {
    await link.connect(deviceId);
    final all = await link.characteristics(deviceId);
    final target = pickPrintCharacteristic(all);
    if (target == null) {
      await link.disconnect(deviceId);
      throw const NoPrintCharacteristic();
    }
    _target = target;
    _reply = pickReplyCharacteristic(all, target);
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
  Stream<Uint8List> get incoming {
    final reply = _reply;
    if (_target == null) throw StateError('not open');
    return reply == null ? const Stream.empty() : link.notifications(deviceId, reply);
  }

  @override
  Future<void> close() async {
    _target = null;
    _reply = null;
    await link.disconnect(deviceId);
  }
}
