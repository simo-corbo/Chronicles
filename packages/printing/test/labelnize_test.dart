import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:test/test.dart';

/// A PM290C as it behaves: ready to the status query, then grants of [grant] bytes
/// until the raster is in, then printed.
class FakePm290 implements TwoWayTransport {
  FakePm290({this.grant = 1000, this.status = const [0x00], this.silent = false});
  final int grant;
  final List<int> status;
  final bool silent;

  final _replies = StreamController<Uint8List>.broadcast();
  final written = BytesBuilder();
  final writes = <int>[];
  String? header;
  var _expected = 0, _raster = 0, _granted = 0, maxOverGrant = 0;
  var opened = false, closed = false;

  @override
  Stream<Uint8List> get incoming => _replies.stream;

  @override
  int get maxWriteLength => 180;

  @override
  Future<void> open() async => opened = true;

  void _reply(List<int> b) {
    if (!silent) scheduleMicrotask(() => _replies.add(Uint8List.fromList(b)));
  }

  void _grantNext() {
    final left = _expected - _raster;
    if (left <= 0) return _reply([0x63, 0x00]);
    _granted = grant;
    _reply([0xf0, 0x00, grant >> 8, grant & 0xff]);
  }

  @override
  Future<void> write(Uint8List bytes) async {
    writes.add(bytes.length);
    written.add(bytes);
    if (header == null) {
      final text = latin1.decode(bytes, allowInvalid: true);
      if (text == '\x1b!?\r\n') return _reply(status);
      header = text;
      final m = RegExp(r'BITMAP 0,0,(\d+),(\d+),1,$').firstMatch(text)!;
      _expected = int.parse(m[1]!) * int.parse(m[2]!);
      return _grantNext();
    }
    _raster += bytes.length;
    _granted -= bytes.length;
    if (-_granted > maxOverGrant) maxOverGrant = -_granted;
    if (_granted <= 0 || _raster == _expected) _grantNext();
  }

  @override
  Future<void> close() async => closed = true;
}

void main() {
  const fast = LabelnizeProtocol(settle: Duration.zero, timeout: Duration(milliseconds: 200));

  test('the header is the one the Labelnize app sends', () {
    // From the capture of a 54 mm Sudoku: 432 rows, 90 bytes in one write.
    final h = fast.header(Profiles.pm290c, 432);
    expect(h, 'SIZE 54 mm,54 mm\r\nGAP 0,0\r\nDIRECTION 0,0\r\nDENSITY 10\r\nCLS\r\nPRINT 1,1\r\nBITMAP 0,0,48,432,1,');
    expect(h.length, 90);
  });

  test('raster: 0 is black, and blank paper follows for the tear bar', () {
    final image = MonoBitmap(384, 2)..set(0, 0, true);
    final [_, raster] = fast.encode(PrintJob(image), Profiles.pm290c);
    const tail = 15 * 8;
    expect(raster.length, 48 * (2 + tail));
    expect(raster[0], 0x7f, reason: 'the one black dot is a 0 bit');
    expect(raster.skip(1).every((b) => b == 0xff), isTrue, reason: 'everything else is white');
  });

  test('prints by the grants of the printer, never more than granted', () async {
    final t = FakePm290(grant: 1000);
    final progress = <double>[];
    await Printer(profile: Profiles.pm290c, protocol: fast, transport: t).print(PrintJob(MonoBitmap(384, 200)), onProgress: progress.add);
    final rows = 200 + 15 * 8;
    expect(t.header, endsWith('BITMAP 0,0,48,$rows,1,'));
    expect(t.header, startsWith('SIZE 54 mm,${(rows / 8).ceil()} mm'));
    expect(t.maxOverGrant, 0);
    expect(t.writes.every((n) => n <= 180), isTrue);
    expect(progress.last, 1);
    expect(t.opened && t.closed, isTrue);
  });

  test('a printer that is not ready stops the print with its reply', () async {
    final t = FakePm290(status: const [0x01]);
    await expectLater(Printer(profile: Profiles.pm290c, protocol: fast, transport: t).print(PrintJob(MonoBitmap(384, 8))), throwsA(isA<PrinterReplied>().having((e) => e.reply, 'reply', [0x01])));
    expect(t.closed, isTrue, reason: 'the printer is released all the same');
  });

  test('a silent printer times out instead of waiting forever', () async {
    final t = FakePm290(silent: true);
    await expectLater(Printer(profile: Profiles.pm290c, protocol: fast, transport: t).print(PrintJob(MonoBitmap(384, 8))), throwsA(isA<TimeoutException>()));
  });

  test('a write-only transport is refused for this protocol', () {
    expect(Printer(profile: Profiles.pm290c, protocol: fast, transport: _WriteOnly()).print(PrintJob(MonoBitmap(384, 8))), throwsA(isA<UnsupportedError>()));
  });

  test('the model is recognised by its Bluetooth name; any other printer is generic', () {
    expect(Profiles.forDeviceName('PM290C'), Profiles.pm290c);
    expect(Profiles.forDeviceName(' pm290c-1A2B'), Profiles.pm290c);
    expect(Profiles.forDeviceName('MTP-II'), isNull);
    expect(Profiles.forDeviceName('BlueTooth Printer'), isNull);
  });

  test('darkness: a density command where there is one, thicker strokes on ESC/POS', () {
    expect(fast.header(Profiles.pm290c.withDarkness(3), 8), contains('DENSITY 15'));
    expect(fast.header(Profiles.pm290c.withDarkness(0), 8), contains('DENSITY 6'));
    expect(fast.header(Profiles.pm290c, 8), contains('DENSITY 10'), reason: 'normal is what the Labelnize app sends');
    final tspl = const TsplProtocol().encode(PrintJob(MonoBitmap(384, 8)), Profiles.label58.withDarkness(2));
    expect(String.fromCharCodes(tspl.first), contains('DENSITY 11'));

    final dot = MonoBitmap(384, 4)..set(10, 1, true);
    int ink(List<int> bytes) => bytes.fold(0, (n, b) => n + b.toRadixString(2).replaceAll('0', '').length);
    List<int> raster(int darkness) => const EscPosProtocol().encode(PrintJob(dot), Profiles.generic58.withDarkness(darkness))[2];
    expect(ink(raster(1)), 1);
    expect(ink(raster(2)), 2, reason: 'one dot to the right');
    expect(ink(raster(3)), 4, reason: 'and one below');
    expect(Profiles.generic58.canLighten, isFalse);
    expect(Profiles.pm290c.canLighten, isTrue);
    expect(PrinterProfile.fromJson(Profiles.pm290c.withDarkness(2).toJson()).darkness, 2);
    expect(PrinterProfile.fromJson(const {'id': 'x', 'name': 'x', 'widthDots': 384, 'protocol': 'escpos'}).darkness, 1);
  });

  test('a thickened stroke carries across byte boundaries', () {
    final b = MonoBitmap(16, 1)..set(7, 0, true);
    final t = b.thickened();
    expect([t.get(7, 0), t.get(8, 0), t.get(9, 0)], [true, true, false]);
  });

  test('the paper width survives a round trip and defaults to 58 or 80 mm', () {
    expect(PrinterProfile.fromJson(Profiles.pm290c.toJson()).paperWidthMm, 54);
    expect(Profiles.generic58.paperWidthMm, 58);
    expect(Profiles.generic80.paperWidthMm, 80);
    expect(PrinterProfile.fromJson({'id': 'x', 'name': 'x', 'widthDots': 576, 'protocol': 'escpos'}).paperWidthMm, 80);
  });
}

class _WriteOnly implements PrinterTransport {
  @override
  int get maxWriteLength => 100;
  @override
  Future<void> open() async {}
  @override
  Future<void> write(Uint8List bytes) async {}
  @override
  Future<void> close() async {}
}
