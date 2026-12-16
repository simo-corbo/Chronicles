import 'dart:async';
import 'dart:typed_data';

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

  /// Devices as they are found, de-duplicated, strongest signal kept.
  Stream<List<NearbyPrinter>> scan() async* {
    final seen = <String, NearbyPrinter>{};
    try {
      await UniversalBle.requestPermissions();
    } on Object {
      // the state check reports it
    }
    await UniversalBle.startScan();
    try {
      await for (final d in UniversalBle.scanStream) {
        final name = (d.name ?? '').trim();
        if (name.isEmpty) continue;
        seen[d.deviceId] = NearbyPrinter(d.deviceId, name, d.rssi);
        yield seen.values.toList()..sort((a, b) => (b.rssi ?? -127).compareTo(a.rssi ?? -127));
      }
    } finally {
      await UniversalBle.stopScan();
    }
  }
}
