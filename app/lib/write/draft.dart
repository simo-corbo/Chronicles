import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a paragraph of a note looks like on paper.
enum ParagraphStyle { title, label, text, quote }

class Paragraph {
  const Paragraph(this.id, this.style, this.text);
  final int id;
  final ParagraphStyle style;
  final String text;

  Paragraph copyWith({ParagraphStyle? style, String? text}) => Paragraph(id, style ?? this.style, text ?? this.text);
}

/// The quick prints that work today. Photo and label are modules still to come.
enum DraftKind { note, list, qr, blank }

/// What is being written in Scrivi: one draft per kind, kept while switching tabs.
class WriteDraft {
  const WriteDraft({
    this.kind = DraftKind.note,
    this.paragraphs = const [Paragraph(0, ParagraphStyle.text, '')],
    this.listTitle = '',
    this.items = const [''],
    this.qrText = '',
    this.qrCaption = '',
    this.withMasthead = true,
    this.blankMm = 40,
    this.blankPattern = 'plain',
    this.blankStep,
    this.blankMargin = false,
  });

  final DraftKind kind;
  final List<Paragraph> paragraphs;
  final String listTitle;
  final List<String> items;
  final String qrText;
  final String qrCaption;

  /// Prints the small masthead (title, rules, date) above the content.
  final bool withMasthead;

  /// Blank paper: how long the piece is, tear to tear, in millimetres.
  final int blankMm;

  /// Blank paper: the ruling printed on it, a [PaperPattern] name.
  final String blankPattern;

  /// Blank paper: the ruling's spacing in mm, or null for its own.
  final double? blankStep;

  /// Blank paper: a margin line on the left.
  final bool blankMargin;

  bool get isEmpty => switch (kind) {
        DraftKind.note => paragraphs.every((p) => p.text.trim().isEmpty),
        DraftKind.list => listTitle.trim().isEmpty && items.every((i) => i.trim().isEmpty),
        DraftKind.qr => qrText.trim().isEmpty,
        DraftKind.blank => false,
      };

  WriteDraft copyWith({
    DraftKind? kind,
    List<Paragraph>? paragraphs,
    String? listTitle,
    List<String>? items,
    String? qrText,
    String? qrCaption,
    bool? withMasthead,
    int? blankMm,
    String? blankPattern,
    double? Function()? blankStep,
    bool? blankMargin,
  }) =>
      WriteDraft(
        kind: kind ?? this.kind,
        paragraphs: paragraphs ?? this.paragraphs,
        listTitle: listTitle ?? this.listTitle,
        items: items ?? this.items,
        qrText: qrText ?? this.qrText,
        qrCaption: qrCaption ?? this.qrCaption,
        withMasthead: withMasthead ?? this.withMasthead,
        blankMm: blankMm ?? this.blankMm,
        blankPattern: blankPattern ?? this.blankPattern,
        blankStep: blankStep == null ? this.blankStep : blankStep(),
        blankMargin: blankMargin ?? this.blankMargin,
      );
}

final writeDraftProvider = NotifierProvider<WriteDraftNotifier, WriteDraft>(WriteDraftNotifier.new);

class WriteDraftNotifier extends Notifier<WriteDraft> {
  var _nextId = 1;

  @override
  WriteDraft build() => const WriteDraft();

  void select(DraftKind kind) => state = state.copyWith(kind: kind);
  void toggleMasthead() => state = state.copyWith(withMasthead: !state.withMasthead);

  /// Blank paper from 1 to 30 cm.
  void setBlankMm(int mm) => state = state.copyWith(blankMm: mm.clamp(10, 300));
  /// A new ruling starts at its own spacing.
  void setBlankPattern(String name) => state = state.copyWith(blankPattern: name, blankStep: () => null);
  void setBlankStep(double mm) => state = state.copyWith(blankStep: () => mm);
  void toggleBlankMargin() => state = state.copyWith(blankMargin: !state.blankMargin);

  void setText(int id, String text) => state = state.copyWith(paragraphs: [for (final p in state.paragraphs) p.id == id ? p.copyWith(text: text) : p]);
  void setStyle(int id, ParagraphStyle style) =>
      state = state.copyWith(paragraphs: [for (final p in state.paragraphs) p.id == id ? p.copyWith(style: style) : p]);

  /// Splits paragraph [id] at a new line: the rest becomes a new text paragraph. Returns its id.
  int split(int id, String before, String after) {
    final created = Paragraph(_nextId++, ParagraphStyle.text, after);
    state = state.copyWith(paragraphs: [
      for (final p in state.paragraphs) ...[
        if (p.id == id) p.copyWith(text: before) else p,
        if (p.id == id) created,
      ],
    ]);
    return created.id;
  }

  /// Drops an empty paragraph when it loses focus, keeping at least one.
  void prune(int id) {
    if (state.paragraphs.length <= 1) return;
    final p = state.paragraphs.firstWhere((p) => p.id == id, orElse: () => const Paragraph(-1, ParagraphStyle.text, 'x'));
    if (p.text.isEmpty) state = state.copyWith(paragraphs: [for (final q in state.paragraphs) if (q.id != id) q]);
  }

  void setListTitle(String t) => state = state.copyWith(listTitle: t);
  void setItem(int i, String t) => state = state.copyWith(items: [for (var j = 0; j < state.items.length; j++) j == i ? t : state.items[j]]);
  void insertItem(int after, String t) => state = state.copyWith(items: [...state.items.take(after + 1), t, ...state.items.skip(after + 1)]);
  void removeItem(int i) {
    if (state.items.length > 1) state = state.copyWith(items: [...state.items.take(i), ...state.items.skip(i + 1)]);
  }

  void setQr(String text) => state = state.copyWith(qrText: text);
  void setQrCaption(String text) => state = state.copyWith(qrCaption: text);
}
