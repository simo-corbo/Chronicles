import 'dart:typed_data';

import 'protocol.dart';
import 'profile.dart';

/// ESC/POS raster printing (GS v 0), understood by most generic thermal printers.
class EscPosProtocol implements PrinterProtocol {
  const EscPosProtocol();

  @override
  String get id => 'escpos';

  static final init = Uint8List.fromList([0x1B, 0x40]); // ESC @
  static Uint8List feed(int lines) => Uint8List.fromList([0x1B, 0x64, lines.clamp(0, 255)]); // ESC d n
  static final cut = Uint8List.fromList([0x1D, 0x56, 0x42, 0x00]); // GS V B 0: feed and partial cut

  /// GS v 0 m xL xH yL yH, followed by the packed rows.
  static Uint8List rasterHeader(int bytesPerRow, int rows) => Uint8List.fromList([
    0x1D, 0x76, 0x30, 0x00, //
    bytesPerRow & 0xFF, bytesPerRow >> 8,
    rows & 0xFF, rows >> 8,
  ]);

  @override
  List<Uint8List> encode(PrintJob job, PrinterProfile profile) {
    if (job.image.width > profile.widthDots) {
      throw ArgumentError('image is ${job.image.width} dots wide, ${profile.id} prints ${profile.widthDots}');
    }
    final padded = job.image.padToWidth(profile.widthDots);
    // No density command here: darker means strokes one dot thicker.
    final image = profile.darkness >= 2 ? padded.thickened(down: profile.darkness >= 3) : padded;
    final chunks = <Uint8List>[init];
    for (var y = 0; y < image.height; y += profile.bandHeight) {
      final rows = (image.height - y).clamp(0, profile.bandHeight);
      chunks
        ..add(rasterHeader(image.bytesPerRow, rows))
        ..add(image.rows(y, rows));
    }
    chunks.add(feed(profile.feedLinesAfter));
    if (profile.supportsCut) chunks.add(cut);
    return chunks;
  }
}
