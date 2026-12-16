import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/halftone.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/headline.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/settings_state.dart';
import '../../receipt/marks.dart';
import '../edition/edition_view.dart';

/// Today's paper as a real newspaper page: the masthead across the top, the lead story
/// with its picture, then every block in the order chosen in the settings, flowing
/// down three columns divided by rules. Drawn at a fixed [width] (logical pixels) and
/// as tall as its content; the office printer prints it.
class NewspaperSheet extends ConsumerWidget {
  const NewspaperSheet({super.key, this.width = NewspaperSheet.pageWidth});

  /// The page's own width: three columns about as wide as a receipt.
  static const pageWidth = 1100.0;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(editionDataProvider).value;
    final settings = ref.watch(editionSettingsProvider);
    final strings = ReceiptStrings.of(settings.receiptLanguage);
    final template = ref.watch(extrasProvider).paperTemplate;
    final blocks = [
      for (final s in ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider)))
        if (s.blockId != 'masthead' && s.blockId != 'footer') s.blockId,
    ];
    final footer = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == 'footer' && s.enabled);
    if (data == null) return SizedBox(width: width, height: width * 1.414, child: const ColoredBox(color: Paper.sheet));

    final now = data.date;
    final headline = ref.watch(extrasProvider).headline ? buildHeadline(data, strings) : null;
    const ink = Paper.ink, soft = Paper.soft;
    TextStyle caps(double size, [Color c = ink]) => TextStyle(fontFamily: Fonts.ui, fontSize: size, fontWeight: FontWeight.w700, letterSpacing: size * 0.16, color: c);
    TextStyle serif(double size, {FontWeight weight = FontWeight.w700, FontStyle? style, Color color = ink, double height = 1.05}) => TextStyle(
          fontFamily: Fonts.text,
          fontSize: size,
          fontWeight: weight,
          fontStyle: style,
          height: height,
          letterSpacing: weight == FontWeight.w700 ? -size * 0.02 : 0,
          color: color,
          fontVariations: [FontVariation('opsz', size.clamp(8, 60).toDouble())],
        );
    Widget ear(String top, String bottom, {bool right = false}) => SizedBox(
          width: 180,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(border: Border.all(color: ink, width: 1.2)),
            child: Column(crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
              Text(top, style: caps(9.5)),
              const SizedBox(height: 4),
              Text(bottom, textAlign: right ? TextAlign.right : TextAlign.left, style: serif(15, weight: FontWeight.w400, style: FontStyle.italic, height: 1.2)),
            ]),
          ),
        );

    final picture = data.coverPicture != null
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]),
            child: Image.memory(data.coverPicture!.bytes, fit: BoxFit.cover, gaplessPlayback: true),
          )
        : (data.skyPicture || data.coverPicture == null) && data.weather.isNotEmpty
            ? Halftone(density: Skies.forCode(data.weather.first.code), pitch: 7)
            : null;

    final sections = <Widget>[
      for (final (i, id) in blocks.indexed) ?blockSection(id, data, strings, PaperStyle(template, number: i + 1)),
    ];

    return Container(
      width: width,
      color: Paper.sheet,
      padding: const EdgeInsets.fromLTRB(48, 36, 48, 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        // Masthead between its two ears, as chosen; the logo above, the motto below.
        if (MastheadLogo.byName(data.logo) case final logo?) ...[
          Center(child: CustomPaint(size: const Size.square(34), painter: LogoPainter(logo))),
          const SizedBox(height: 8),
        ],
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (earLines(data.earLeft, data, strings) case final e?) ear(e.$1, e.$2) else const SizedBox(width: 180),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(settings.title, maxLines: 1, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 84, height: 1, color: ink)),
              ),
            ),
          ),
          if (earLines(data.earRight, data, strings) case final e?) ear(e.$1, e.$2, right: true) else const SizedBox(width: 180),
        ]),
        if (data.motto.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(data.motto, textAlign: TextAlign.center, style: serif(16, weight: FontWeight.w400, style: FontStyle.italic, color: soft, height: 1.25)),
        ],
        const SizedBox(height: 14),
        Container(height: 3, color: ink),
        const SizedBox(height: 3),
        Container(height: 1, color: ink),
        const SizedBox(height: 7),
        Row(children: [
          Expanded(child: Text('${strings.days[now.weekday - 1]} ${now.day} ${strings.months[now.month - 1]} ${now.year}'.toUpperCase(), style: caps(10.5))),
          Text(settings.reader.isEmpty ? '' : '${strings.code == 'it' ? 'Stampato per' : 'Printed for'} ${settings.reader}', style: serif(12, weight: FontWeight.w400, style: FontStyle.italic, color: soft)),
          Expanded(child: Text(strings.code == 'it' ? 'COPIA UNICA' : 'ONE COPY ONLY', textAlign: TextAlign.right, style: caps(10.5))),
        ]),
        const SizedBox(height: 7),
        Container(height: 1, color: ink),
        const SizedBox(height: 24),
        // The lead: headline and dek beside the picture of the day.
        if (headline != null || picture != null)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (headline != null)
                Expanded(
                  flex: 5,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(headline.title, style: serif(54)),
                    const SizedBox(height: 14),
                    Text(headline.dek, style: serif(19, weight: FontWeight.w400, style: FontStyle.italic, color: soft, height: 1.35)),
                  ]),
                ),
              if (headline != null && picture != null) ...[const SizedBox(width: 22), Container(width: 1, color: ink), const SizedBox(width: 22)],
              if (picture != null) Expanded(flex: 4, child: SizedBox(height: 280, child: ClipRect(child: picture))),
            ]),
          ),
        if (headline != null || picture != null) ...[const SizedBox(height: 22), Container(height: 2, color: ink), const SizedBox(height: 4)],
        ColumnFlow(columns: 3, gap: 30, spacing: 14, rule: Paper.rule, children: sections),
        if (footer ? blockSection('footer', data, strings, PaperStyle(template)) : null case final f?) ...[
          const SizedBox(height: 20),
          Container(height: 1, color: ink),
          f,
        ],
      ]),
    );
  }
}

/// Lays its children down [columns] columns of equal width, in order, filling each
/// column to about an even share of the total height before moving to the next; thin
/// [rule]s between the columns. Children are never split.
class ColumnFlow extends MultiChildRenderObjectWidget {
  const ColumnFlow({super.key, required this.columns, this.gap = 24, this.spacing = 12, this.rule, super.children});
  final int columns;
  final double gap;
  final double spacing;
  final Color? rule;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderColumnFlow(columns, gap, spacing, rule);

  @override
  void updateRenderObject(BuildContext context, RenderColumnFlow renderObject) => renderObject
    ..columns = columns
    ..gap = gap
    ..spacing = spacing
    ..rule = rule;
}

class _FlowData extends ContainerBoxParentData<RenderBox> {}

class RenderColumnFlow extends RenderBox with ContainerRenderObjectMixin<RenderBox, _FlowData>, RenderBoxContainerDefaultsMixin<RenderBox, _FlowData> {
  RenderColumnFlow(this._columns, this._gap, this._spacing, this._rule);

  int _columns;
  set columns(int v) {
    if (v == _columns) return;
    _columns = v;
    markNeedsLayout();
  }

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double v) {
    if (v == _spacing) return;
    _spacing = v;
    markNeedsLayout();
  }

  Color? _rule;
  set rule(Color? v) {
    if (v == _rule) return;
    _rule = v;
    markNeedsPaint();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FlowData) child.parentData = _FlowData();
  }

  double get _columnWidth => (constraints.maxWidth - _gap * (_columns - 1)) / _columns;

  @override
  void performLayout() {
    final width = _columnWidth;
    final children = <RenderBox>[];
    var total = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      children.add(c);
      total += c.size.height + _spacing;
    }
    final target = total / _columns;
    var column = 0, y = 0.0, tallest = 0.0;
    for (final c in children) {
      if (y > 0 && y + c.size.height > target * 1.06 && column < _columns - 1) {
        column++;
        y = 0;
      }
      (c.parentData! as _FlowData).offset = Offset(column * (width + _gap), y);
      y += c.size.height + _spacing;
      if (y > tallest) tallest = y;
    }
    size = constraints.constrain(Size(constraints.maxWidth, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final rule = _rule;
    if (rule != null) {
      final paint = Paint()
        ..color = rule
        ..strokeWidth = 1;
      for (var i = 1; i < _columns; i++) {
        final x = offset.dx + i * (_columnWidth + _gap) - _gap / 2;
        context.canvas.drawLine(Offset(x, offset.dy + 12), Offset(x, offset.dy + size.height), paint);
      }
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);

  @override
  double computeMinIntrinsicHeight(double width) => 0;
  @override
  double computeMaxIntrinsicHeight(double width) => 0;
}
