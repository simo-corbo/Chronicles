import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'bitmap.dart';
import 'printer.dart';
import 'profile.dart';
import 'protocol.dart';

/// The printers of the Labelnize app (ETIKEZ PM290C and its family). They take a
/// label-style text header and a raster, and set the pace themselves:
///
/// 1. status `1b 21 3f 0d 0a` → `00` when ready;
/// 2. the header (`SIZE`, `DENSITY`, `PRINT 1,1`, `BITMAP …,1,`) in one go;
/// 3. the printer grants a number of bytes (`f0 00 hi lo`); after a short pause it is
///    sent at most that many raster bytes, and the next grant follows;
/// 4. `63 00` when the paper is printed.
///
/// The raster is 0 for black. Some blank paper follows the image, so all of it clears
/// the tear bar. Learnt from a capture of the app's own traffic
/// (github.com/ryancnelson/PM290C-labelprinter) and checked on a PM290C.
class LabelnizeProtocol implements ConversationalProtocol {
  const LabelnizeProtocol({this.timeout = const Duration(seconds: 10), this.settle = const Duration(milliseconds: 400)});

  /// How long to wait for each reply of the printer.
  final Duration timeout;

  /// Pause after each grant before the raster, as the app does.
  final Duration settle;

  /// Blank paper after the image: the distance from the print head to the tear bar.
  static const tearMm = 15;

  static final status = Uint8List.fromList([0x1b, 0x21, 0x3f, 0x0d, 0x0a]);

  /// DENSITY for each darkness; 10 is what the Labelnize app sends.
  static const densities = [6, 10, 13, 15];

  /// The printer counts lengths at exactly 8 dots a millimetre.
  static const dotsPerMm = 8;

  @override
  String get id => 'labelnize';

  /// The image ready to send: centred on the printable width, blank paper added for
  /// the tear bar, bits inverted (0 = black).
  MonoBitmap _image(PrintJob job, PrinterProfile profile) {
    if (job.image.width > profile.widthDots) {
      throw ArgumentError('image is ${job.image.width} dots wide, ${profile.id} prints ${profile.widthDots}');
    }
    final image = job.image.padToWidth(profile.widthDots);
    const tail = tearMm * dotsPerMm;
    final out = MonoBitmap(image.width, image.height + tail);
    out.data
      ..fillRange(0, out.data.length, 0xff)
      ..setRange(0, image.data.length, [for (final b in image.data) b ^ 0xff]);
    return out;
  }

  /// The header for an image of [rows] dots, every line ending in CR LF but the last.
  String header(PrinterProfile profile, int rows) => [
    'SIZE ${profile.paperWidthMm} mm,${(rows / dotsPerMm).ceil()} mm',
    'GAP 0,0',
    'DIRECTION 0,0',
    'DENSITY ${densities[profile.darkness]}',
    'CLS',
    'PRINT 1,1',
    'BITMAP 0,0,${(profile.widthDots + 7) >> 3},$rows,1,',
  ].join('\r\n');

  /// The bytes of a job without the pacing: header, then raster.
  @override
  List<Uint8List> encode(PrintJob job, PrinterProfile profile) {
    final image = _image(job, profile);
    return [Uint8List.fromList(ascii.encode(header(profile, image.height))), image.data];
  }

  @override
  Future<void> converse(PrintJob job, PrinterProfile profile, TwoWayTransport transport, {void Function(double progress)? onProgress, bool Function()? isCancelled}) async {
    final [head, raster] = encode(job, profile);
    final replies = _Replies(transport.incoming);
    try {
      Future<void> send(Uint8List bytes) async {
        for (var i = 0; i < bytes.length; i += transport.maxWriteLength) {
          if (isCancelled?.call() ?? false) throw const PrintCancelled();
          await transport.write(Uint8List.sublistView(bytes, i, (i + transport.maxWriteLength).clamp(0, bytes.length)));
        }
      }

      await send(status);
      final ready = await replies.next(timeout);
      if (ready.length != 1 || ready[0] != 0) throw PrinterReplied(ready);
      await send(head);
      var sent = 0;
      while (true) {
        final reply = await replies.next(timeout);
        if (reply.length >= 2 && reply[0] == 0x63 && reply[1] == 0x00) break; // printed
        if (reply.length < 4 || reply[0] != 0xf0) throw PrinterReplied(reply);
        final grant = (reply[2] << 8) | reply[3];
        final n = (raster.length - sent).clamp(0, grant);
        await Future<void>.delayed(settle);
        await send(Uint8List.sublistView(raster, sent, sent + n));
        sent += n;
        onProgress?.call(sent / raster.length);
      }
    } finally {
      await replies.close();
    }
  }
}

/// The printer's replies in order, each taken once.
class _Replies {
  _Replies(Stream<Uint8List> incoming) {
    _sub = incoming.listen((m) {
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete(m);
      } else {
        _queue.add(m);
      }
    });
  }

  late final StreamSubscription<Uint8List> _sub;
  final _queue = Queue<Uint8List>();
  final _waiting = Queue<Completer<Uint8List>>();

  Future<Uint8List> next(Duration timeout) {
    if (_queue.isNotEmpty) return Future.value(_queue.removeFirst());
    final c = Completer<Uint8List>();
    _waiting.add(c);
    return c.future.timeout(
      timeout,
      onTimeout: () {
        _waiting.remove(c);
        throw TimeoutException('no reply from the printer', timeout);
      },
    );
  }

  Future<void> close() => _sub.cancel();
}
