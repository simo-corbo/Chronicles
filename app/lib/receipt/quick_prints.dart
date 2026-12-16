import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter/painting.dart';

import '../core/theme/tokens.dart';
import '../write/draft.dart';
import 'edition_data.dart';
import 'edition_renderer.dart';
import 'paper_patterns.dart';
import 'raster.dart';
import 'receipt_builder.dart';

/// Renders a quick print (note, list, QR) for [profile]: same type and rules as the
/// edition, with an optional small masthead.
Future<RenderedEdition> renderQuickPrint({
  required WriteDraft draft,
  required String title,
  required PrinterProfile profile,
  required ReceiptStrings strings,
  required DateTime now,
}) async {
  final width = profile.widthDots;
  if (draft.kind == DraftKind.blank) return _blank(draft, profile);
  final parts = <ReceiptPart>[
    if (draft.withMasthead) _masthead(width, title, strings, now),
    switch (draft.kind) {
      DraftKind.note => _note(width, draft.paragraphs),
      DraftKind.list => _list(width, draft.listTitle, draft.items),
      DraftKind.qr => _qr(width, draft.qrText, draft.qrCaption),
      DraftKind.blank => throw StateError('blank paper is not drawn'),
    },
  ];
  final bitmap = await rasterize(parts, width);
  return RenderedEdition(
    bitmap: bitmap,
    reductions: const [],
    dotsPerMm: profile.dotsPerMm,
    fits: true,
    blocks: [for (final (i, p) in parts.indexed) (id: i == 0 && draft.withMasthead ? 'masthead' : draft.kind.name, height: p.height)],
  );
}

/// Paper a printer feeds by itself after an image, so the print clears the tear bar.
double feedAfterMm(PrinterProfile p) => switch (p.protocol) {
      'labelnize' => LabelnizeProtocol.tearMm.toDouble(),
      'escpos' => p.feedLinesAfter * 25.4 / 6, // ESC d n: lines of 1/6 inch
      _ => 0,
    };

/// Blank paper as long as chosen once torn (the printer's own feed counts towards it),
/// ruled where it is printed.
RenderedEdition _blank(WriteDraft draft, PrinterProfile profile) {
  final rows = ((draft.blankMm - feedAfterMm(profile)) * profile.dotsPerMm).round().clamp(0, 1 << 16);
  final bitmap = MonoBitmap(profile.widthDots, rows);
  PaperPattern.byName(draft.blankPattern)
      .draw(BitmapPen(bitmap, profile.dotsPerMm), profile.widthDots / profile.dotsPerMm, rows / profile.dotsPerMm, step: draft.blankStep, margin: draft.blankMargin);
  return RenderedEdition(
    bitmap: bitmap,
    reductions: const [],
    dotsPerMm: profile.dotsPerMm,
    fits: true,
    blocks: [(id: 'blank', height: rows)],
  );
}

ReceiptPart _masthead(int width, String title, ReceiptStrings s, DateTime d) {
  final b = ReceiptBuilder(width)..gap(6);
  b
    ..fitted(title, ReceiptBuilder.style(Fonts.masthead, b.type.big * 0.7, height: 1.15))
    ..gap(2)
    ..rule(3)
    ..gap(2)
    ..rule()
    ..gap(5)
    ..text('${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase(), b.labelStyle(b.type.small, tracking: 0.22),
        align: TextAlign.center)
    ..gap(4)
    ..rule();
  return b.finish(bottomGap: 6);
}

ReceiptPart _note(int width, List<Paragraph> paragraphs) {
  final b = ReceiptBuilder(width)..gap(4);
  for (final p in paragraphs) {
    final text = p.text.trim();
    if (text.isEmpty) continue;
    switch (p.style) {
      case ParagraphStyle.label:
        b
          ..text(text.toUpperCase(), b.labelStyle(b.type.label, weight: 600, tracking: 0.16))
          ..gap(4);
      case ParagraphStyle.title:
        b
          ..text(text, b.headlineStyle(b.type.headline + 10))
          ..gap(6);
      case ParagraphStyle.text:
        b
          ..text(text, b.bodyStyle(b.type.body + 1))
          ..gap(6);
      case ParagraphStyle.quote:
        final top = b.y;
        b.text('«$text»', ReceiptBuilder.style(Fonts.display, b.type.headline + 2, weight: 700, italic: true, height: 1.2), indent: 14);
        b.canvas.drawRect(Rect.fromLTWH(b.type.margin, top + 2, 3, b.y - top - 4), Paint()..color = const Color(0xFF000000));
        b.gap(6);
    }
  }
  return b.finish(bottomGap: 10);
}

ReceiptPart _list(int width, String title, List<String> items) {
  final b = ReceiptBuilder(width)..gap(4);
  if (title.trim().isNotEmpty) {
    b
      ..text(title.trim(), b.headlineStyle(b.type.headline + 6))
      ..gap(8);
  }
  final box = b.type.body * 0.85;
  for (final item in items) {
    if (item.trim().isEmpty) continue;
    b.checkbox(b.type.margin, b.y + 3, box);
    b
      ..text(item.trim(), b.bodyStyle(b.type.body + 1), maxLines: 3, indent: box + 10)
      ..gap(6);
  }
  return b.finish(bottomGap: 10);
}

ReceiptPart _qr(int width, String data, String caption) {
  final b = ReceiptBuilder(width)..gap(10);
  final text = data.trim();
  if (text.isNotEmpty) {
    final size = b.qrAt(text, b.y, module: 6, centered: true);
    b.y += size + 10;
  }
  if (caption.trim().isNotEmpty) b.text(caption.trim(), b.bodyStyle(b.type.body + 1), align: TextAlign.center);
  return b.finish(bottomGap: 12);
}
