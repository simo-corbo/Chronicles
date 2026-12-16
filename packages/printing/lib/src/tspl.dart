import 'dart:convert';
import 'dart:typed_data';

import 'protocol.dart';
import 'profile.dart';

/// TSPL, the command language of most label printers (TSC and the many compatible
/// ones). The image goes as BITMAP on a continuous label, cut into pieces of at most
/// [maxPieceMm] so long receipts fit the printer's buffer. Untested on hardware:
/// best effort.
class TsplProtocol implements PrinterProtocol {
  const TsplProtocol({this.maxPieceMm = 150});

  final int maxPieceMm;

  @override
  String get id => 'tspl';

  /// DENSITY (0–15) for each darkness.
  static const densities = [5, 8, 11, 14];

  static Uint8List _text(String s) => Uint8List.fromList(ascii.encode(s));

  @override
  List<Uint8List> encode(PrintJob job, PrinterProfile profile) {
    if (job.image.width > profile.widthDots) {
      throw ArgumentError('image is ${job.image.width} dots wide, ${profile.id} prints ${profile.widthDots}');
    }
    final image = job.image.padToWidth(profile.widthDots);
    final dotsPerMm = profile.dotsPerMm;
    final widthMm = (profile.widthDots / dotsPerMm).round();
    final pieceRows = (maxPieceMm * dotsPerMm).floor();
    final chunks = <Uint8List>[];
    for (var y = 0; y < image.height; y += pieceRows) {
      final rows = (image.height - y).clamp(1, pieceRows);
      final heightMm = (rows / dotsPerMm).ceil();
      chunks.add(_text('SIZE $widthMm mm,$heightMm mm\r\nGAP 0 mm,0 mm\r\nDIRECTION 1\r\nDENSITY ${densities[profile.darkness]}\r\nCLS\r\nBITMAP 0,0,${image.bytesPerRow},$rows,0,'));
      // In TSPL a set bit leaves the dot white: the rows go inverted.
      final data = Uint8List.fromList(image.rows(y, rows));
      for (var i = 0; i < data.length; i++) {
        data[i] = ~data[i] & 0xFF;
      }
      chunks
        ..add(data)
        ..add(_text('\r\nPRINT 1,1\r\n'));
    }
    return chunks;
  }
}
