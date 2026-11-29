import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:qr/qr.dart';

import '../core/theme/tokens.dart';

/// A rendered piece of receipt: a recorded drawing and its height in dots.
class ReceiptPart {
  const ReceiptPart(this.picture, this.height);
  final ui.Picture picture;
  final int height;
}

/// Type sizes in dots for a 48 mm (384-dot) receipt; scaled for other widths.
class ReceiptType {
  const ReceiptType(this.width);
  final int width;

  double get _k => width / 384;
  double get margin => 6 * _k;
  double get contentWidth => width - 2 * margin;

  double get small => 12 * _k;
  double get label => 13 * _k;
  double get section => 18 * _k;
  double get body => 16 * _k;
  double get headline => 20 * _k;
  double get big => 44 * _k;
}

const _ink = Color(0xFF000000);

/// Draws one block top to bottom. Everything is black on white: the thermal head
/// prints no greys, so the renderer never uses them for text.
class ReceiptBuilder {
  ReceiptBuilder(this.width) : type = ReceiptType(width) {
    _canvas = ui.Canvas(_recorder);
  }

  final int width;
  final ReceiptType type;
  final _recorder = ui.PictureRecorder();
  late final ui.Canvas _canvas;
  double y = 0;

  ui.Canvas get canvas => _canvas;

  /// [opsz] picks the optical size on variable fonts that have one: small optical
  /// sizes have thicker hairlines and wider spacing, which survive the 1-bit threshold.
  static TextStyle style(String family, double size, {double weight = 400, double tracking = 0, bool italic = false, double height = 1.2, double? opsz}) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height,
        letterSpacing: tracking,
        color: _ink,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
        fontVariations: [ui.FontVariation('wght', weight), if (opsz != null) ui.FontVariation('opsz', opsz)],
      );

  TextStyle labelStyle(double size, {double weight = 500, double tracking = 0.14}) =>
      style(Fonts.label, size, weight: weight, tracking: size * tracking, height: 1.1);
  /// Running text never goes below 14 dots: smaller, the dot of the i fuses with the stem.
  TextStyle bodyStyle([double? size, double weight = 450]) {
    final s = size ?? type.body, floor = 14 * type.width / 384;
    return style(Fonts.receipt, s < floor ? floor : s, weight: weight, height: 1.25, opsz: 14);
  }

  /// Headlines: Playfair only where it is large enough for its hairlines to print;
  /// below that Source Serif at its caption optical size, which keeps the newspaper
  /// voice with strokes the thermal head can render.
  TextStyle headlineStyle([double? size]) {
    final s = size ?? type.headline;
    return s >= 30 ? style(Fonts.display, s, weight: 800, height: 1.1) : style(Fonts.text, s, weight: 700, height: 1.15, opsz: 8);
  }

  /// Paints text on whole dots: fractional positions blur glyph edges before the threshold.
  void paintText(TextPainter tp, Offset at) => tp.paint(_canvas, Offset(at.dx.roundToDouble(), at.dy.roundToDouble()));

  TextPainter _layout(String text, TextStyle s, double maxWidth, {TextAlign align = TextAlign.left, int? maxLines}) =>
      TextPainter(
        text: TextSpan(text: text, style: s),
        textDirection: TextDirection.ltr,
        textAlign: align,
        maxLines: maxLines,
        ellipsis: maxLines == null ? null : '…',
      )..layout(maxWidth: maxWidth);

  /// Lays out a single line without painting it, for custom compositions.
  TextPainter measure(String text, TextStyle s) => _layout(text, s, double.infinity);

  /// Wrapped paragraph across the content width.
  void text(String text, TextStyle s, {TextAlign align = TextAlign.left, int? maxLines, double indent = 0}) {
    final tp = _layout(text, s, type.contentWidth - indent, align: align, maxLines: maxLines);
    paintText(tp, Offset(type.margin + indent + (align == TextAlign.center ? (type.contentWidth - indent - tp.width) / 2 : 0), y));
    y += tp.height;
  }

  /// One line with a left part and a right part.
  void row(String left, TextStyle ls, String right, TextStyle rs) {
    final r = _layout(right, rs, type.contentWidth / 2);
    final l = _layout(left, ls, type.contentWidth - r.width - 8, maxLines: 1);
    final h = l.height > r.height ? l.height : r.height;
    paintText(l, Offset(type.margin, y + (h - l.height)));
    paintText(r, Offset(width - type.margin - r.width, y + (h - r.height)));
    y += h;
  }

  /// A label in a fixed-width left column, and wrapped text beside it (agenda, rows).
  void columns(String left, TextStyle ls, double leftWidth, String right, TextStyle rs, {int? maxLines, String? note, TextStyle? noteStyle}) {
    final l = _layout(left, ls, leftWidth);
    final r = _layout(right, rs, type.contentWidth - leftWidth, maxLines: maxLines);
    paintText(l, Offset(type.margin, y + 2));
    paintText(r, Offset(type.margin + leftWidth, y));
    var h = r.height > l.height ? r.height : l.height;
    if (note != null && note.isNotEmpty) {
      final n = _layout(note, noteStyle ?? bodyStyle(type.small), type.contentWidth - leftWidth, maxLines: 1);
      paintText(n, Offset(type.margin + leftWidth, y + r.height));
      h = r.height + n.height > h ? r.height + n.height : h;
    }
    y += h;
  }

  /// Text scaled down until it fits on one line (the masthead).
  void fitted(String text, TextStyle s) {
    var size = s.fontSize!;
    var tp = _layout(text, s, double.infinity);
    while (tp.width > type.contentWidth && size > 8) {
      size -= 1;
      tp = _layout(text, s.copyWith(fontSize: size), double.infinity);
    }
    paintText(tp, Offset((width - tp.width) / 2, y));
    y += tp.height;
  }

  /// Horizontal rule, snapped to whole dots (at least one) so every rule prints evenly.
  void rule([double thickness = 1]) {
    final t = thickness.roundToDouble().clamp(1, 8).toDouble();
    y = y.roundToDouble();
    _canvas.drawRect(Rect.fromLTWH(type.margin.roundToDouble(), y, type.contentWidth.roundToDouble(), t), Paint()..color = _ink);
    y += t;
  }

  void gap(double dots) => y += dots;

  /// Section heading: rule, uppercase title, optional right-hand note.
  void section(String title, {String right = ''}) {
    rule(2);
    gap(5);
    row(title.toUpperCase(), labelStyle(type.section, weight: 600, tracking: 0.18), right.toUpperCase(), labelStyle(type.small + 1, weight: 500, tracking: 0.08));
    gap(5);
  }

  /// An empty square, for reminders and lists.
  void checkbox(double x, double top, double size) {
    _canvas.drawRect(Rect.fromLTWH(x, top, size, size), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _ink);
  }

  /// A QR code with [module] dots per module, at the right edge, starting at [top].
  /// Returns its size in dots.
  double qrAt(String data, double top, {double module = 2, bool centered = false}) {
    final qr = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.L));
    final size = qr.moduleCount * module;
    final x = centered ? ((width - size) / 2).roundToDouble() : width - type.margin - size;
    final paint = Paint()..color = _ink;
    for (var r = 0; r < qr.moduleCount; r++) {
      for (var c = 0; c < qr.moduleCount; c++) {
        if (qr.isDark(r, c)) _canvas.drawRect(Rect.fromLTWH(x + c * module, top + r * module, module, module), paint);
      }
    }
    return size;
  }

  ReceiptPart finish({double bottomGap = 10}) {
    y += bottomGap;
    return ReceiptPart(_recorder.endRecording(), y.ceil());
  }
}
