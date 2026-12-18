import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:qr/qr.dart';

import '../core/theme/tokens.dart';
import 'template.dart';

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
  ReceiptBuilder(this.width, {this.template = Templates.newspaper, this.number}) : type = ReceiptType(width) {
    _canvas = ui.Canvas(_recorder);
  }

  final int width;
  final ReceiptType type;
  final ReceiptTemplate template;

  /// Section number in the scientific style ("2 Agenda").
  final int? number;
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
        // No italics on paper: slanted strokes break up at one bit.
        fontStyle: FontStyle.normal,
        fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
        fontVariations: [ui.FontVariation('wght', weight), if (opsz != null) ui.FontVariation('opsz', opsz)],
      );

  /// Labels grow half as much as the text with the reader's size (they share lines
  /// with notes and must not crowd them); [scaled] false keeps them as designed,
  /// for lines of fixed room like the masthead's.
  TextStyle labelStyle(double size, {double weight = 500, double tracking = 0.14, bool scaled = true}) =>
      _label(size * (scaled ? 1 + (template.textScale - 1) / 2 : 1), weight: weight, tracking: tracking);

  TextStyle _label(double size, {double weight = 500, double tracking = 0.14}) => switch (template.labelFont) {
        Fonts.text => style(Fonts.text, size + 1, weight: weight + 100, tracking: size * tracking * 0.5, height: 1.15, opsz: 8),
        Fonts.receipt => style(Fonts.receipt, size, weight: weight + 100, tracking: size * tracking * 0.5, height: 1.15),
        final family => style(family, size, weight: weight, tracking: size * tracking, height: 1.1),
      };
  /// Running text never goes below 14 dots: smaller, the dot of the i fuses with the stem.
  TextStyle bodyStyle([double? size, double weight = 450]) {
    final s = (size ?? type.body) * template.textScale, floor = 14 * type.width / 384;
    final size_ = s < floor ? floor : s;
    // The scientific style reads in a serif, like a journal; at small optical size it prints.
    return template.serifBody ? style(Fonts.text, size_ + 1, weight: weight + 50, height: 1.25, opsz: 8) : style(template.bodyFont, size_, weight: weight, height: 1.25, opsz: 14);
  }

  /// Headlines: Playfair only where it is large enough for its hairlines to print;
  /// below that Source Serif at its caption optical size, which keeps the newspaper
  /// voice with strokes the thermal head can render.
  TextStyle headlineStyle([double? size]) {
    final s = (size ?? type.headline) * template.textScale;
    return switch (template.headlineFont) {
      Fonts.receipt => style(Fonts.receipt, s, weight: 700, height: 1.15, tracking: -s * 0.01),
      Fonts.text => style(Fonts.text, s, weight: 700, height: 1.15, opsz: s.clamp(8, 30).toDouble()),
      Fonts.label => style(Fonts.label, s * 1.08, weight: 700, height: 1.02),
      _ => s >= 30 ? style(Fonts.display, s, weight: 800, height: 1.1) : style(Fonts.text, s, weight: 700, height: 1.15, opsz: 8),
    };
  }

  /// Paints text on the dot grid, the way hinting does on screens: the left edge on a
  /// whole dot and the baseline on a whole dot, so the feet of the letters are sharp.
  /// With whole-dot line heights ([_layout]) every line of a paragraph lands the same.
  void paintText(TextPainter tp, Offset at) {
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(_canvas, Offset(at.dx.roundToDouble(), (at.dy + baseline).roundToDouble() - baseline));
  }

  /// Lays out [text] with every line a whole number of dots tall, so the lines of a
  /// paragraph fall on the same phase of the dot grid and print alike.
  TextPainter _layout(String text, TextStyle s, double maxWidth, {TextAlign align = TextAlign.left, int? maxLines}) {
    final size = s.fontSize ?? 14, line = (size * (s.height ?? 1.2)).roundToDouble();
    final style = s.copyWith(height: line / size);
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
      strutStyle: StrutStyle(fontFamily: s.fontFamily, fontSize: size, height: line / size, forceStrutHeight: true, leading: 0),
    )..layout(maxWidth: maxWidth);
  }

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

  /// A name, a small line chart of [series] and a right-aligned value (the Borsa block).
  void sparkRow(String name, TextStyle ns, List<double> series, String right, TextStyle rs) {
    final r = _layout(right, rs, type.contentWidth * 0.45);
    final chartWidth = type.contentWidth * 0.2;
    final chartRight = width - type.margin - r.width - 10;
    final l = _layout(name, ns, chartRight - chartWidth - 8 - type.margin, maxLines: 1);
    final h = l.height > r.height ? l.height : r.height;
    paintText(l, Offset(type.margin, y + (h - l.height)));
    paintText(r, Offset(width - type.margin - r.width, y + (h - r.height)));
    if (series.length >= 2) {
      final lo = series.reduce((a, b) => a < b ? a : b), hi = series.reduce((a, b) => a > b ? a : b);
      final span = hi - lo == 0 ? 1.0 : hi - lo;
      final top = y + h * 0.18, height = h * 0.64, left = chartRight - chartWidth;
      Offset at(int i) => Offset(left + chartWidth * i / (series.length - 1), top + height * (1 - (series[i] - lo) / span));
      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i < series.length; i++) {
        path.lineTo(at(i).dx, at(i).dy);
      }
      _canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6 * width / 384..color = const Color(0xFF000000)..strokeJoin = StrokeJoin.round);
      _canvas.drawCircle(at(series.length - 1), 2.4 * width / 384, Paint()..color = const Color(0xFF000000));
    }
    y += h;
  }

  /// A label in a fixed-width left column, and wrapped text beside it (agenda, rows).
  void columns(String left, TextStyle ls, double leftWidth, String right, TextStyle rs, {int? maxLines, String? note, TextStyle? noteStyle, double rightIndent = 0}) {
    final l = _layout(left, ls, leftWidth);
    final r = _layout(right, rs, type.contentWidth - leftWidth - rightIndent, maxLines: maxLines);
    paintText(l, Offset(type.margin, y + 2));
    paintText(r, Offset(type.margin + leftWidth + rightIndent, y));
    var h = r.height > l.height ? r.height : l.height;
    if (note != null && note.isNotEmpty) {
      final n = _layout(note, noteStyle ?? bodyStyle(type.small), type.contentWidth - leftWidth - rightIndent, maxLines: 1);
      paintText(n, Offset(type.margin + leftWidth + rightIndent, y + r.height));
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
    switch (template.section) {
      case SectionKind.ruledCaps:
        rule(2);
        gap(5);
        row(title.toUpperCase(), labelStyle(type.section, weight: 600, tracking: 0.18), right.toUpperCase(), labelStyle(type.small + 1, weight: 500, tracking: 0.08));
      case SectionKind.numbered:
        // "2  Agenda", like a numbered section of an article.
        gap(8);
        row('${number == null ? '' : '$number  '}$title', headlineStyle(type.section + 2), right, bodyStyle(type.small));
      case SectionKind.reversed:
        // White capitals on a black bar.
        final t = measure(title.toUpperCase(), style(Fonts.label, type.section + 2, weight: 700, tracking: type.section * 0.12, height: 1).copyWith(color: const Color(0xFFFFFFFF)));
        final r = measure(right.toUpperCase(), style(Fonts.label, type.small + 1, weight: 500, tracking: 1.2, height: 1).copyWith(color: const Color(0xFFFFFFFF)));
        final h = (t.height + 10).roundToDouble();
        y = y.roundToDouble();
        _canvas.drawRect(Rect.fromLTWH(0, y, width.toDouble(), h), Paint()..color = _ink);
        paintText(t, Offset(type.margin + 2, y + (h - t.height) / 2));
        paintText(r, Offset(width - type.margin - r.width - 2, y + (h - r.height) / 2));
        y += h + 2;
      case SectionKind.plain:
        rule();
        gap(6);
        row(title, style(template.bodyFont, type.section - 1, weight: 700, height: 1.1), right, bodyStyle(type.small));
    }
    gap(5);
  }

  /// A halftone picture in [rect]: dots whose size follows [density] (unit = rect height).
  void halftone(Rect rect, double Function(double x, double y, double aspect) density, {double pitch = 6}) {
    final paint = Paint()..color = _ink;
    final rMax = pitch * 0.58;
    var row = 0;
    for (var yy = pitch / 2; yy < rect.height; yy += pitch * 0.87, row++) {
      for (var xx = row.isOdd ? pitch : pitch / 2; xx < rect.width; xx += pitch) {
        final v = density(xx / rect.height, yy / rect.height, rect.width / rect.height).clamp(0.0, 1.0);
        if (v < 0.05) continue;
        _canvas.drawCircle(Offset(rect.left + xx, rect.top + yy), rMax * math.sqrt(v), paint);
      }
    }
  }

  /// An empty square, for reminders and lists.
  void checkbox(double x, double top, double size) {
    // On whole dots, so the 2-dot border prints as two full rows and columns.
    _canvas.drawRect(Rect.fromLTWH(x.roundToDouble(), top.roundToDouble(), size.roundToDouble(), size.roundToDouble()), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _ink);
  }

  /// A QR code with [module] dots per module, at the right edge, starting at [top].
  /// Returns its size in dots.
  double qrAt(String data, double top, {double module = 2, bool centered = false}) {
    final qr = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.L));
    final size = qr.moduleCount * module;
    final x = centered ? ((width - size) / 2).roundToDouble() : (width - type.margin - size).roundToDouble();
    top = top.roundToDouble();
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
