import 'dart:typed_data';

import 'bitmap.dart';

/// How greys become black and white dots.
enum Dither {
  /// Hard cut: best for text and line art.
  threshold,

  /// Error diffusion over four neighbours: smooth gradients.
  floydSteinberg,

  /// Diffuses only 3/4 of the error: crisper photos on thermal paper.
  atkinson,
}

/// Converts an 8-bit grayscale buffer (0 = black, 255 = white) to a 1-bit bitmap.
MonoBitmap toMono(Uint8List gray, int width, int height, {Dither method = Dither.threshold, int threshold = 128}) {
  if (gray.length != width * height) throw ArgumentError('expected ${width * height} pixels, got ${gray.length}');
  final out = MonoBitmap(width, height);
  if (method == Dither.threshold) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (gray[y * width + x] < threshold) out.set(x, y, true);
      }
    }
    return out;
  }

  final buf = Float32List.fromList([for (final v in gray) v.toDouble()]);
  void spread(int x, int y, double amount) {
    if (x < 0 || x >= width || y >= height) return;
    buf[y * width + x] += amount;
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final old = buf[y * width + x];
      final black = old < threshold;
      if (black) out.set(x, y, true);
      final err = old - (black ? 0 : 255);
      if (method == Dither.floydSteinberg) {
        spread(x + 1, y, err * 7 / 16);
        spread(x - 1, y + 1, err * 3 / 16);
        spread(x, y + 1, err * 5 / 16);
        spread(x + 1, y + 1, err * 1 / 16);
      } else {
        final e = err / 8;
        spread(x + 1, y, e);
        spread(x + 2, y, e);
        spread(x - 1, y + 1, e);
        spread(x, y + 1, e);
        spread(x + 1, y + 1, e);
        spread(x, y + 2, e);
      }
    }
  }
  return out;
}
