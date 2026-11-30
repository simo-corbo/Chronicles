import 'dart:typed_data';
import 'dart:ui' as ui;

/// A photo ready for thermal paper: decoded once to grey levels, dithered to dots at
/// whatever width the printer has. Thermal heads print only black or white, so the
/// greys are made of dot patterns (Floyd–Steinberg), as in old newspapers.
class PrintPicture {
  const PrintPicture({required this.width, required this.height, required this.luma, required this.bytes, required this.caption, required this.credit});
  final int width;
  final int height;

  /// 0 = black … 255 = white, row by row.
  final Uint8List luma;

  /// The original file, for the on-screen page.
  final Uint8List bytes;
  final String caption;
  final String credit;
}

Future<PrintPicture> decodePicture(Uint8List bytes, {required String caption, required String credit, int maxWidth = 576}) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: maxWidth);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
  final luma = Uint8List(image.width * image.height);
  for (var i = 0; i < luma.length; i++) {
    final o = i * 4;
    final l = (rgba[o] * 299 + rgba[o + 1] * 587 + rgba[o + 2] * 114) ~/ 1000;
    // Transparent parts are paper.
    luma[i] = (l * rgba[o + 3] + 255 * (255 - rgba[o + 3])) ~/ 255;
  }
  final out = PrintPicture(width: image.width, height: image.height, luma: luma, bytes: bytes, caption: caption, credit: credit);
  image.dispose();
  codec.dispose();
  return out;
}

/// Dots of [p] scaled to [width] (whole dots): true = black. Slightly brightened, since
/// thermal dots spread.
List<bool> ditherPicture(PrintPicture p, int width) {
  final height = (p.height * width / p.width).round();
  final err = Float32List(width * height);
  for (var y = 0; y < height; y++) {
    final sy = (y * p.height ~/ height).clamp(0, p.height - 1);
    for (var x = 0; x < width; x++) {
      final sx = (x * p.width ~/ width).clamp(0, p.width - 1);
      final v = p.luma[sy * p.width + sx] / 255.0;
      err[y * width + x] = (0.12 + v * 0.88).clamp(0.0, 1.0); // lift the shadows a little
    }
  }
  final dots = List<bool>.filled(width * height, false);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = y * width + x;
      final old = err[i];
      final black = old < 0.5;
      dots[i] = black;
      final e = old - (black ? 0.0 : 1.0);
      if (x + 1 < width) err[i + 1] += e * 7 / 16;
      if (y + 1 < height) {
        if (x > 0) err[i + width - 1] += e * 3 / 16;
        err[i + width] += e * 5 / 16;
        if (x + 1 < width) err[i + width + 1] += e * 1 / 16;
      }
    }
  }
  return dots;
}

/// Paints the dithered picture at [left], [top] on whole dots: runs of black become one
/// rectangle each, so the 1-bit threshold keeps them exactly.
double drawPicture(ui.Canvas canvas, PrintPicture p, double left, double top, int width) {
  final dots = ditherPicture(p, width);
  final height = dots.length ~/ width;
  final paint = ui.Paint()..color = const ui.Color(0xFF000000);
  for (var y = 0; y < height; y++) {
    var x = 0;
    while (x < width) {
      if (!dots[y * width + x]) {
        x++;
        continue;
      }
      final start = x;
      while (x < width && dots[y * width + x]) {
        x++;
      }
      canvas.drawRect(ui.Rect.fromLTWH(left + start, top + y, (x - start).toDouble(), 1), paint);
    }
  }
  return height.toDouble();
}
