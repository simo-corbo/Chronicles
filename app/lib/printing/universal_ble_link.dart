import 'dart:async';
import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart' show Profiles;
import 'package:universal_ble/universal_ble.dart';

import 'ble_transport.dart';

/// [BleLink] over universal_ble (iOS, Android).
class UniversalBleLink implements BleLink {
  const UniversalBleLink();

  @override
  Future<void> connect(String deviceId) => UniversalBle.connect(deviceId, timeout: const Duration(seconds: 12));

  @override
  Future<List<GattCharacteristic>> characteristics(String deviceId) async => [
    for (final s in await UniversalBle.discoverServices(deviceId))
      for (final c in s.characteristics)
        GattCharacteristic(
          s.uuid,
          c.uuid,
          write: c.properties.contains(CharacteristicProperty.write),
          writeWithoutResponse: c.properties.contains(CharacteristicProperty.writeWithoutResponse),
          notify: c.properties.contains(CharacteristicProperty.notify) || c.properties.contains(CharacteristicProperty.indicate),
        ),
  ];

  @override
  Future<int> requestMtu(String deviceId, int mtu) => UniversalBle.requestMtu(deviceId, mtu);

  @override
  Future<void> write(String deviceId, GattCharacteristic c, Uint8List bytes, {required bool withoutResponse}) =>
      UniversalBle.write(deviceId, c.service, c.uuid, bytes, withoutResponse: withoutResponse);

  @override
  Stream<Uint8List> notifications(String deviceId, GattCharacteristic c) {
    StreamSubscription<Uint8List>? values;
    late final StreamController<Uint8List> out;
    out = StreamController<Uint8List>(
      onListen: () async {
        values = UniversalBle.characteristicValueStream(deviceId, c.uuid, serviceId: c.service).listen(out.add, onError: out.addError);
        try {
          await UniversalBle.subscribeNotifications(deviceId, c.service, c.uuid);
        } on Object catch (e) {
          out.addError(e);
        }
      },
      onCancel: () async {
        await values?.cancel();
        try {
          await UniversalBle.unsubscribe(deviceId, c.service, c.uuid);
        } on Object {
          // already disconnected
        }
      },
    );
    return out.stream;
  }

  @override
  Future<void> disconnect(String deviceId) async {
    try {
      await UniversalBle.disconnect(deviceId);
    } on Object {
      // already gone
    }
  }
}

/// A printer seen while scanning.
class NearbyPrinter {
  const NearbyPrinter(this.deviceId, this.name, this.rssi);
  final String deviceId;
  final String name;
  final int? rssi;
}

/// Bluetooth state as the printers sheet shows it.
enum BluetoothState { ready, off, unauthorized, unsupported, unknown }

/// Scanning for nearby devices with a name (printers always advertise one).
class BleScanner {
  const BleScanner();

  Future<BluetoothState> state() async {
    try {
      return switch (await UniversalBle.getBluetoothAvailabilityState()) {
        AvailabilityState.poweredOn => BluetoothState.ready,
        AvailabilityState.poweredOff => BluetoothState.off,
        AvailabilityState.unauthorized => BluetoothState.unauthorized,
        AvailabilityState.unsupported => BluetoothState.unsupported,
        _ => BluetoothState.unknown,
      };
    } on Object {
      return BluetoothState.unsupported;
    }
  }

  /// Nearby devices with a name, as a list that holds still: in the order they were
  /// found, those that look like printers first, and updated only when a device
  /// appears (at most every [settle]), never because a signal got stronger or weaker,
  /// so a row does not move away from the finger about to tap it.
  Stream<List<NearbyPrinter>> scan({Duration settle = const Duration(milliseconds: 700)}) {
    final seen = <String, NearbyPrinter>{};
    StreamSubscription<BleDevice>? sub;
    Timer? pending;
    late final StreamController<List<NearbyPrinter>> out;
    void flush() {
      pending = null;
      if (!out.isClosed) out.add(orderNearby(seen.values));
    }

    out = StreamController<List<NearbyPrinter>>(
      onListen: () async {
        try {
          await UniversalBle.requestPermissions();
        } on Object {
          // the state check reports it
        }
        try {
          await UniversalBle.startScan();
        } on Object catch (e) {
          out.addError(e);
          return;
        }
        sub = UniversalBle.scanStream.listen((d) {
          final name = (d.name ?? '').trim();
          if (name.isEmpty) return;
          final known = seen[d.deviceId];
          seen[d.deviceId] = NearbyPrinter(d.deviceId, name, d.rssi);
          if (known == null || known.name != name) pending ??= Timer(settle, flush);
        }, onError: out.addError);
      },
      onCancel: () async {
        pending?.cancel();
        await sub?.cancel();
        try {
          await UniversalBle.stopScan();
        } on Object {
          // already stopped
        }
      },
    );
    return out.stream;
  }
}

/// Names thermal and label printers usually advertise.
final _printerName = RegExp(r'print|pos|thermal|label|sticker|\bpt-|mtp|^pm\d|^gb\d|^mx\d|^m\d{2,3}\b|phomemo|niimbot|munbyn|xprinter|peripage|paperang|cat', caseSensitive: false);

/// Whether a device's name says it is probably a printer.
bool looksLikePrinter(String name) => Profiles.forDeviceName(name) != null || _printerName.hasMatch(name);

/// Devices in the order found, those that look like printers first.
List<NearbyPrinter> orderNearby(Iterable<NearbyPrinter> found) {
  final list = found.toList();
  return [...list.where((d) => looksLikePrinter(d.name)), ...list.where((d) => !looksLikePrinter(d.name))];
}
