import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:test/test.dart';

class RecordingTransport implements PrinterTransport {
  RecordingTransport(this.maxWriteLength);

  @override
  final int maxWriteLength;
  final writes = <Uint8List>[];
  var opened = false;
  var closed = false;

  @override
  Future<void> open() async => opened = true;
  @override
  Future<void> write(Uint8List bytes) async => writes.add(Uint8List.fromList(bytes));
  @override
  Future<void> close() async => closed = true;

  List<int> get bytes => [for (final w in writes) ...w];
}

void main() {
  group('MonoBitmap', () {
    test('packs rows MSB-first with padding to whole bytes', () {
      final b = MonoBitmap(10, 2)
        ..set(0, 0, true)
        ..set(9, 0, true)
        ..set(1, 1, true);
      expect(b.bytesPerRow, 2);
      expect(b.data, [0x80, 0x40, 0x40, 0x00]);
      expect(b.get(9, 0), isTrue);
      expect(b.get(8, 0), isFalse);
    });

    test('centres on a wider canvas', () {
      final b = MonoBitmap(8, 1)..set(0, 0, true);
      final padded = b.padToWidth(16);
      expect(padded.get(4, 0), isTrue);
      expect(() => padded.padToWidth(8), throwsArgumentError);
    });
  });

  group('dithering', () {
    test('threshold keeps black text black and paper white', () {
      final gray = Uint8List.fromList([0, 127, 128, 255]);
      final b = toMono(gray, 4, 1);
      expect([for (var x = 0; x < 4; x++) b.get(x, 0)], [true, true, false, false]);
    });

    test('error diffusion approximates mid-grey with about half the dots', () {
      for (final method in [Dither.floydSteinberg, Dither.atkinson]) {
        final gray = Uint8List(64 * 64)..fillRange(0, 64 * 64, 128);
        final b = toMono(gray, 64, 64, method: method);
        var black = 0;
        for (var y = 0; y < 64; y++) {
          for (var x = 0; x < 64; x++) {
            if (b.get(x, y)) black++;
          }
        }
        expect(black / (64 * 64), closeTo(0.5, 0.15), reason: method.name);
      }
    });
  });

  group('ESC/POS', () {
    const profile = PrinterProfile(id: 't', name: 't', widthDots: 16, protocol: 'escpos', bandHeight: 2, feedLinesAfter: 3);

    test('initialises, sends raster bands, feeds', () {
      final image = MonoBitmap(16, 3)..set(0, 0, true);
      final chunks = const EscPosProtocol().encode(PrintJob(image), profile);
      expect(chunks.first, [0x1B, 0x40]);
      expect(chunks[1], [0x1D, 0x76, 0x30, 0x00, 2, 0, 2, 0]);
      expect(chunks[2], [0x80, 0x00, 0x00, 0x00]);
      expect(chunks[3], [0x1D, 0x76, 0x30, 0x00, 2, 0, 1, 0]);
      expect(chunks[4].length, 2);
      expect(chunks.last, [0x1B, 0x64, 3]);
    });

    test('cuts only on printers that can', () {
      final image = MonoBitmap(16, 1);
      final withCut = const EscPosProtocol().encode(PrintJob(image), const PrinterProfile(id: 'c', name: 'c', widthDots: 16, protocol: 'escpos', supportsCut: true));
      expect(withCut.last, [0x1D, 0x56, 0x42, 0x00]);
    });

    test('refuses images wider than the paper', () {
      expect(() => const EscPosProtocol().encode(PrintJob(MonoBitmap(32, 1)), profile), throwsArgumentError);
    });
  });

  test('registry resolves the protocol named by the profile', () {
    final registry = ProtocolRegistry([const EscPosProtocol()]);
    expect(registry.forProfile(Profiles.generic58), isA<EscPosProtocol>());
    expect(() => registry.forProfile(const PrinterProfile(id: 'x', name: 'x', widthDots: 8, protocol: 'unknown')), throwsStateError);
  });

  test('profiles round-trip through JSON', () {
    final back = PrinterProfile.fromJson(Profiles.generic80.toJson());
    expect(back.toJson(), Profiles.generic80.toJson());
    expect(Profiles.generic58.printableWidthMm, closeTo(48, 0.1));
  });

  test('printer stops between writes when cancelled, and still closes the transport', () async {
    final transport = RecordingTransport(8);
    final printer = Printer(profile: Profiles.generic58, protocol: const EscPosProtocol(), transport: transport);
    var writes = 0;
    await expectLater(
      printer.print(PrintJob(MonoBitmap(384, 40)), onProgress: (_) => writes++, isCancelled: () => writes >= 3),
      throwsA(isA<PrintCancelled>()),
    );
    expect(transport.writes.length, 3);
    expect(transport.closed, isTrue);
  });

  test('printer splits writes to the transport limit and reports progress', () async {
    final transport = RecordingTransport(5);
    final printer = Printer(profile: Profiles.generic58, protocol: const EscPosProtocol(), transport: transport);
    final image = MonoBitmap(384, 4)..set(0, 0, true);
    final progress = <double>[];
    await printer.print(PrintJob(image), onProgress: progress.add);

    final expected = [for (final c in const EscPosProtocol().encode(PrintJob(image), Profiles.generic58)) ...c];
    expect(transport.bytes, expected);
    expect(transport.writes.every((w) => w.length <= 5), isTrue);
    expect(progress.last, 1.0);
    expect(transport.opened && transport.closed, isTrue);
  });

  test('TSPL: a continuous label per piece, bitmap inverted', () {
    final image = MonoBitmap(16, 3)..set(0, 0, true);
    final chunks = const TsplProtocol().encode(PrintJob(image), Profiles.label58);
    final header = String.fromCharCodes(chunks.first);
    expect(header, startsWith('SIZE 48 mm,1 mm'));
    expect(header, endsWith('BITMAP 0,0,48,3,0,'));
    expect(chunks[1].length, 48 * 3);
    // The one black dot (the image is centred on the label) is the one cleared bit.
    final cleared = [for (final b in chunks[1]) 8 - (b & 0xFF).toRadixString(2).replaceAll('0', '').length].fold(0, (a, b) => a + b);
    expect(cleared, 1);
    expect(String.fromCharCodes(chunks.last), contains('PRINT 1,1'));
  });
}
