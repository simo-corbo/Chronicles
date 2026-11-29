import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter/painting.dart';

import 'receipt_builder.dart';

/// Pixels darker than this become dots. 171 matches the Python edition: text comes out
/// slightly fuller, which thermal paper needs.
const printThreshold = 171;

/// Stacks the parts on white paper and converts the result to a 1-bit bitmap:
/// exactly what the printer will receive.
Future<MonoBitmap> rasterize(List<ReceiptPart> parts, int width) async {
  final height = parts.fold<int>(0, (h, p) => h + p.height);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint()..color = const Color(0xFFFFFFFF));
  var y = 0.0;
  for (final p in parts) {
    canvas
      ..save()
      ..translate(0, y)
      ..drawPicture(p.picture)
      ..restore();
    y += p.height;
  }
  final image = await recorder.endRecording().toImage(width, height == 0 ? 1 : height);
  final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
  image.dispose();
  final gray = Uint8List(width * height);
  for (var i = 0; i < gray.length; i++) {
    final o = i * 4;
    gray[i] = (rgba[o] * 299 + rgba[o + 1] * 587 + rgba[o + 2] * 114) ~/ 1000;
  }
  return toMono(gray, width, height, threshold: printThreshold);
}

/// The bitmap as an image for the on-screen preview: same dots, nothing smoothed.
Future<ui.Image> monoToImage(MonoBitmap bitmap) {
  final pixels = Uint8List(bitmap.width * bitmap.height * 4);
  for (var y = 0; y < bitmap.height; y++) {
    for (var x = 0; x < bitmap.width; x++) {
      final o = (y * bitmap.width + x) * 4;
      final v = bitmap.get(x, y) ? 0 : 255;
      pixels[o] = v;
      pixels[o + 1] = v;
      pixels[o + 2] = v;
      pixels[o + 3] = 255;
    }
  }
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(pixels, bitmap.width, bitmap.height == 0 ? 1 : bitmap.height, ui.PixelFormat.rgba8888, completer.complete);
  return completer.future;
}
