import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:chronicles/printing/address.dart';
import 'package:chronicles/printing/ble_transport.dart';
import 'package:chronicles/printing/tcp_transport.dart';
import 'package:chronicles/printing/universal_ble_link.dart';
import 'package:chronicles/state/printer_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLink implements BleLink {
  FakeLink(this.chars, {this.mtu = 185});
  final List<GattCharacteristic> chars;
  final int mtu;
  final writes = <(String, bool, int)>[];
  var connected = false;

  @override
  Future<void> connect(String deviceId) async => connected = true;
  @override
  Future<List<GattCharacteristic>> characteristics(String deviceId) async => chars;
  @override
  Future<int> requestMtu(String deviceId, int mtu) async => this.mtu;
  @override
  Future<void> write(String deviceId, GattCharacteristic c, Uint8List bytes, {required bool withoutResponse}) async => writes.add((c.uuid, withoutResponse, bytes.length));
  final replies = StreamController<Uint8List>.broadcast();
  final listened = <String>[];
  @override
  Stream<Uint8List> notifications(String deviceId, GattCharacteristic c) {
    listened.add(c.uuid);
    return replies.stream;
  }

  @override
  Future<void> disconnect(String deviceId) async => connected = false;
}

const battery = GattCharacteristic('0000180f-0000-1000-8000-00805f9b34fb', '00002a19-0000-1000-8000-00805f9b34fb');
const generic = GattCharacteristic('0000abcd-0000-1000-8000-00805f9b34fb', '0000abce-0000-1000-8000-00805f9b34fb', writeWithoutResponse: true);
const printer = GattCharacteristic('000018f0-0000-1000-8000-00805f9b34fb', '00002af1-0000-1000-8000-00805f9b34fb', write: true, writeWithoutResponse: true);

void main() {
  test('picks a known printer characteristic before any other writable one', () {
    expect(pickPrintCharacteristic([battery, generic, printer]), printer);
    expect(pickPrintCharacteristic([battery, generic]), generic);
    expect(pickPrintCharacteristic([battery]), isNull);
  });

  test('BLE transport sizes chunks to the MTU and writes with response when it can', () async {
    final link = FakeLink([battery, printer], mtu: 100);
    final t = BleTransport(link, 'dev');
    await t.open();
    expect(t.maxWriteLength, 97);
    await Printer(profile: Profiles.generic58, protocol: const EscPosProtocol(), transport: t).print(PrintJob(MonoBitmap(384, 40)));
    expect(link.writes, isNotEmpty);
    expect(link.writes.every((w) => w.$1 == printer.uuid && !w.$2 && w.$3 <= 97), isTrue);
    expect(link.connected, isFalse, reason: 'the printer is released after the job');
  });

  test('a PM290C is written on ff02 and heard on ff01, its partner', () async {
    String u(String short) => '0000$short-0000-1000-8000-00805f9b34fb';
    final ff = u('ff00'), ae = u('ae00');
    final chars = [
      GattCharacteristic(ff, u('ff02'), writeWithoutResponse: true),
      GattCharacteristic(ff, u('ff01'), notify: true),
      GattCharacteristic(ff, u('ff03'), notify: true),
      GattCharacteristic(ff, u('ff10'), write: true),
      GattCharacteristic(ae, u('ae01'), writeWithoutResponse: true),
      GattCharacteristic(ae, u('ae02'), notify: true),
    ];
    final target = pickPrintCharacteristic(chars)!;
    expect(target.uuid, u('ff02'));
    expect(pickReplyCharacteristic(chars, target)!.uuid, u('ff01'));

    final link = FakeLink(chars);
    final t = BleTransport(link, 'dev');
    await t.open();
    final heard = <List<int>>[];
    final sub = t.incoming.listen(heard.add);
    link.replies.add(Uint8List.fromList([0x63, 0x00]));
    await Future<void>.delayed(Duration.zero);
    expect(link.listened, [u('ff01')]);
    expect(heard, [
      [0x63, 0x00],
    ]);
    await sub.cancel();
    await t.close();
  });

  test('a generic printer is never subscribed to', () async {
    final link = FakeLink([battery, printer]);
    final t = BleTransport(link, 'dev');
    await Printer(profile: Profiles.generic58, protocol: const EscPosProtocol(), transport: t).print(PrintJob(MonoBitmap(384, 8)));
    expect(link.listened, isEmpty);
  });

  test('nearby devices keep the order they were found in, printers first', () {
    final list = orderNearby(const [
      NearbyPrinter('a', 'Simone’s AirPods', -40),
      NearbyPrinter('b', 'PM290C', -70),
      NearbyPrinter('c', 'Living Room TV', -50),
      NearbyPrinter('d', 'BlueTooth Printer', -80),
    ]);
    expect(list.map((d) => d.name), ['PM290C', 'BlueTooth Printer', 'Simone’s AirPods', 'Living Room TV']);
    expect(looksLikePrinter('MTP-II'), isTrue);
    expect(looksLikePrinter('iPhone di Simone'), isFalse);
  });

  test('BLE transport refuses a device with nothing to write to', () async {
    final link = FakeLink([battery]);
    await expectLater(BleTransport(link, 'dev').open(), throwsA(isA<NoPrintCharacteristic>()));
    expect(link.connected, isFalse);
  });

  test('TCP transport delivers the exact bytes', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final received = BytesBuilder();
    final done = server.first.then((s) => s.forEach(received.add));
    final job = PrintJob(MonoBitmap(384, 24));
    await Printer(
      profile: Profiles.generic58,
      protocol: const EscPosProtocol(),
      transport: TcpTransport('127.0.0.1', port: server.port),
    ).print(job);
    await done;
    await server.close();
    expect(received.toBytes(), [for (final c in const EscPosProtocol().encode(job, Profiles.generic58)) ...c]);
  });

  test('saved printers survive a restart; the simulated one is never saved', () {
    final store = MemoryStore();
    final a = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    a.read(printersProvider.notifier).add(PrinterSetup(name: 'Ufficio', profile: Profiles.generic80, address: const TcpAddress('192.168.1.20')));
    a.read(printersProvider.notifier).add(PrinterSetup(name: 'PM290C', profile: Profiles.generic58, address: const BleAddress('AA:BB')));
    a.dispose();

    final b = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    addTearDown(b.dispose);
    final s = b.read(printersProvider);
    expect(s.current?.name, 'PM290C');
    expect((s.current?.address as BleAddress).deviceId, 'AA:BB');
    expect(s.printers.where((p) => p.simulated), hasLength(1), reason: 'debug builds list it once');
    expect((store.read('printers')!['printers']! as List).length, 2);
    b.read(printersProvider.notifier).remove(s.printers.indexWhere((p) => p.name == 'PM290C'));
    expect(b.read(printersProvider).printers.map((p) => p.name), isNot(contains('PM290C')));
  });
}
