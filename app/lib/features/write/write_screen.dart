import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:qr/qr.dart';

import '../../core/modules.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/print_state.dart';
import '../../receipt/paper_patterns.dart';
import '../../write/draft.dart';
import 'pattern_names.dart';
import '../print/print_theatre.dart';

/// Quick prints, as drawn on the "Scrivi" board: type tabs, a sheet to write on with
/// its style bar, two leader rows (style, length) and the print command.
class WriteScreen extends ConsumerWidget {
  const WriteScreen({super.key});

  static const _kinds = {'note': DraftKind.note, 'list': DraftKind.list, 'qr': DraftKind.qr, 'blank': DraftKind.blank};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final draft = ref.watch(writeDraftProvider);
    final notifier = ref.read(writeDraftProvider.notifier);
    final lengthMm = ref.watch(renderedQuickPrintProvider).whenOrNull(data: (r) => r.lengthMm.round());
    final now = DateTime.now();
    final light = Theme.of(context).brightness == Brightness.light;
    final sheet = light ? const Color(0xFFFBF9F4) : Color.lerp(p.paper, Colors.white, 0.06)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(title: l.write, overline: capitalised(DateFormat('EEEE d MMMM', locale).format(now))),
        const SizedBox(height: 10),

        // Type tabs: underlined in ink; modules still to come are greyed.
        Container(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ruleSoft))),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final m in Modules.ofKind(ModuleKind.print))
                Padding(
                  padding: const EdgeInsets.only(right: 18),
                  child: Semantics(
                    button: true,
                    selected: _kinds[m.id] == draft.kind,
                    enabled: _kinds.containsKey(m.id),
                    child: GestureDetector(
                      onTap: _kinds.containsKey(m.id) ? () => notifier.select(_kinds[m.id]!) : null,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: _kinds[m.id] == draft.kind ? p.ink : Colors.transparent, width: 3)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(
                            l.moduleName(m.id).toUpperCase(),
                            style: TextStyles.kicker(p, size: 12, color: !_kinds.containsKey(m.id) ? p.inkSoft : (_kinds[m.id] == draft.kind ? p.ink : p.inkSoft))
                                .copyWith(letterSpacing: 1.92),
                          ),
                          // Modules still to come carry the sticker.
                          if (!_kinds.containsKey(m.id)) ...[const SizedBox(width: 6), const ComingSoonTag(size: 7.5)],
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 16),

        // The sheet.
        Container(
          decoration: BoxDecoration(color: sheet, borderRadius: BorderRadius.circular(16), boxShadow: const [
            BoxShadow(color: Color(0x1A141311), blurRadius: 2, offset: Offset(0, 1)),
            BoxShadow(color: Color(0x59141311), blurRadius: 24, spreadRadius: -14, offset: Offset(0, 10)),
          ]),
          clipBehavior: Clip.antiAlias,
          child: switch (draft.kind) {
            DraftKind.note => const _NoteEditor(),
            DraftKind.list => const _ListEditor(),
            DraftKind.qr => const _QrEditor(),
            DraftKind.blank => const _BlankEditor(),
          },
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.ruleSoft), bottom: BorderSide(color: p.ruleSoft))),
          child: Column(children: [
            // Blank paper has no masthead, and its length is the one chosen.
            if (draft.kind != DraftKind.blank)
              LeaderRow(
                label: l.styleRow,
                onTap: notifier.toggleMasthead,
                value: Text(draft.withMasthead ? l.withMasthead : l.withoutMasthead, style: TextStyles.body(p, size: 14, color: p.cobalt)),
              ),
            LeaderRow(
              label: l.lengthRow,
              value: Text(
                draft.kind == DraftKind.blank ? l.cmValue(_cm(l, draft.blankMm)) : (lengthMm == null ? '—' : l.aboutMm(lengthMm)),
                style: TextStyles.body(p, size: 14),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: draft.isEmpty
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  printWithTheatre(context, ref, renderedQuickPrintProvider);
                },
          child: Text(l.print),
        ),
      ]),
    );
  }
}

/// Centimetres from millimetres, with a decimal only when there is one ("4", "4,5").
String _cm(AppLocalizations l, int mm) => mm % 10 == 0 ? '${mm ~/ 10}' : (mm / 10).toStringAsFixed(1).replaceAll('.', l.localeName == 'it' ? ',' : '.');

/// Blank paper: a piece of the roll as long as chosen, for quick notes. Common sizes
/// at a tap, half centimetres with − and +; the piece is drawn to scale beside.
class _BlankEditor extends ConsumerWidget {
  const _BlankEditor();

  static const sizes = [20, 40, 60, 80, 100, 150];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final mm = ref.watch(writeDraftProvider.select((d) => d.blankMm));
    final pattern = PaperPattern.byName(ref.watch(writeDraftProvider.select((d) => d.blankPattern)));
    final spacing = ref.watch(writeDraftProvider.select((d) => d.blankStep)) ?? pattern.defaultStep;
    final margin = ref.watch(writeDraftProvider.select((d) => d.blankMargin));
    final notifier = ref.read(writeDraftProvider.notifier);
    // The preview is the printed width (48 mm) drawn 76 points wide.
    const scale = 76 / 48;
    Widget step(IconData icon, int delta, String tip) => IconButton(
          key: ValueKey('blank$delta'),
          onPressed: () => notifier.setBlankMm(mm + delta),
          tooltip: tip,
          icon: Icon(icon, color: p.ink),
          style: IconButton.styleFrom(side: BorderSide(color: p.ruleSoft)),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // The piece of paper to scale up to the frame, ruled, a tear line at the end.
          SizedBox(
            width: 76,
            height: 160,
            child: Align(
              alignment: Alignment.topCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 76,
                height: (mm * scale).clamp(14.0, 160.0),
                decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x2617150F), blurRadius: 6, offset: Offset(0, 2))]),
                clipBehavior: Clip.hardEdge,
                child: Stack(fit: StackFit.expand, children: [
                  CustomPaint(key: const ValueKey('blank-preview'), painter: PatternPainter(pattern, scale, mm.toDouble(), step: spacing, margin: margin)),
                  Align(alignment: Alignment.bottomCenter, child: CustomPaint(size: const Size(76, 2), painter: _TearLine(p.inkSoft))),
                ]),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Kicker(l.blankPaper, color: p.crimson),
              const SizedBox(height: 6),
              Text(l.blankHint, style: TextStyles.body(p, size: 14, color: p.inkSoft)),
              const SizedBox(height: 12),
              Row(children: [
                step(Icons.remove_rounded, -5, '−0,5 cm'),
                Expanded(child: Text(l.cmValue(_cm(l, mm)), key: const ValueKey('blank-size'), textAlign: TextAlign.center, style: TextStyles.headline(p, size: 26))),
                step(Icons.add_rounded, 5, '+0,5 cm'),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final s in sizes)
                  ChoiceChip(
                    label: Text(l.cmValue(_cm(l, s))),
                    selected: mm == s,
                    showCheckmark: false,
                    onSelected: (_) => notifier.setBlankMm(s),
                  ),
              ]),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Kicker(l.blankRuling),
        const SizedBox(height: 10),
        // Every ruling as a swatch of real paper, drawn as it prints.
        LayoutBuilder(builder: (context, box) {
          final size = ((box.maxWidth - 3 * 10) / 4).clamp(56.0, 84.0);
          return Wrap(spacing: 10, runSpacing: 12, children: [
            for (final pp in PaperPattern.values)
              Semantics(
                button: true,
                selected: pp == pattern,
                label: patternName(l, pp),
                excludeSemantics: true,
                child: GestureDetector(
                  key: ValueKey('pattern-${pp.name}'),
                  onTap: () => notifier.setBlankPattern(pp.name),
                  child: SizedBox(
                    width: size,
                    child: Column(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: size,
                        height: size,
                        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: pp == pattern ? p.ink : p.ruleSoft, width: pp == pattern ? 2 : 1)),
                        clipBehavior: Clip.hardEdge,
                        child: CustomPaint(painter: PatternPainter(pp, 2.6, size / 2.6)),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        patternName(l, pp),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyles.body(p, size: 11.5, color: pp == pattern ? p.ink : p.inkSoft).copyWith(fontWeight: pp == pattern ? FontWeight.w700 : FontWeight.w400, height: 1.15),
                      ),
                    ]),
                  ),
                ),
              ),
          ]);
        }),
        const SizedBox(height: 14),
        // The spacing, for the rulings that have one, and the margin.
        if (pattern.adjustable && spacing != null)
          Row(children: [
            Expanded(child: Text(l.blankStep, style: TextStyles.body(p, size: 15))),
            IconButton(
              key: const ValueKey('step-down'),
              visualDensity: VisualDensity.compact,
              tooltip: '−0,5 mm',
              onPressed: spacing > PaperPattern.minStep ? () => notifier.setBlankStep(spacing - 0.5) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(width: 64, child: Text('${_mm(l, spacing)} mm', key: const ValueKey('step'), textAlign: TextAlign.center, style: TextStyles.body(p, size: 15).copyWith(fontWeight: FontWeight.w600))),
            IconButton(
              key: const ValueKey('step-up'),
              visualDensity: VisualDensity.compact,
              tooltip: '+0,5 mm',
              onPressed: spacing < PaperPattern.maxStep ? () => notifier.setBlankStep(spacing + 0.5) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ]),
        Row(children: [
          Expanded(child: Text(l.blankMargin, style: TextStyles.body(p, size: 15))),
          Switch.adaptive(key: const ValueKey('blank-margin'), value: margin, activeTrackColor: p.cobalt, onChanged: (_) => notifier.toggleBlankMargin()),
        ]),
      ]),
    );
  }
}

/// Millimetres with a decimal only when there is one ("5", "4,5").
String _mm(AppLocalizations l, double mm) => mm == mm.roundToDouble() ? '${mm.round()}' : mm.toStringAsFixed(1).replaceAll('.', l.localeName == 'it' ? ',' : '.');

/// A ruling drawn on screen: [scale] points a millimetre, [heightMm] of paper, the
/// pattern centred on the printed width of 48 mm.
class PatternPainter extends CustomPainter {
  PatternPainter(this.pattern, this.scale, this.heightMm, {this.step, this.margin = false});
  final PaperPattern pattern;
  final double scale;
  final double heightMm;
  final double? step;
  final bool margin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final widthMm = size.width / scale;
    // Swatches narrower than the paper show its middle, as it prints.
    canvas.translate((widthMm - 48) / 2 * scale, 0);
    pattern.draw(CanvasPen(canvas, scale, const Color(0xFF17150F)), 48, math.max(heightMm, size.height / scale), step: step, margin: margin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PatternPainter old) => old.pattern != pattern || old.scale != scale || old.heightMm != heightMm || old.step != step || old.margin != margin;
}

class _TearLine extends CustomPainter {
  _TearLine(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 4.0; x < size.width - 4; x += 7) {
      canvas.drawLine(Offset(x, 1), Offset(x + 3.5, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLine old) => old.color != color;
}

/// A note as paragraphs, each with its own style; the bar restyles the focused one.
class _NoteEditor extends ConsumerStatefulWidget {
  const _NoteEditor();

  @override
  ConsumerState<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<_NoteEditor> {
  final _controllers = <int, TextEditingController>{};
  final _focus = <int, FocusNode>{};
  int? _current;

  /// One controller per paragraph, kept in step with the draft unless it is being typed in.
  TextEditingController _controller(Paragraph p) {
    final c = _controllers.putIfAbsent(p.id, () => TextEditingController(text: p.text));
    if (c.text != p.text && !(_focus[p.id]?.hasFocus ?? false)) c.text = p.text;
    return c;
  }

  FocusNode _node(int id) => _focus.putIfAbsent(id, () {
        final node = FocusNode();
        node.addListener(() {
          if (node.hasFocus) {
            setState(() => _current = id);
          } else {
            ref.read(writeDraftProvider.notifier).prune(id);
          }
        });
        return node;
      });

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _changed(Paragraph p, String text) {
    final notifier = ref.read(writeDraftProvider.notifier);
    final cut = text.indexOf('\n');
    if (cut < 0) return notifier.setText(p.id, text);
    final before = text.substring(0, cut), after = text.substring(cut + 1);
    _controllers[p.id]!.text = before;
    final id = notifier.split(p.id, before, after);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _controllers[id];
      if (c == null) return;
      c.selection = const TextSelection.collapsed(offset: 0);
      _focus[id]?.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final paragraphs = ref.watch(writeDraftProvider.select((d) => d.paragraphs));
    final current = paragraphs.where((x) => x.id == _current).firstOrNull ?? paragraphs.first;
    final notifier = ref.read(writeDraftProvider.notifier);
    final light = Theme.of(context).brightness == Brightness.light;

    TextStyle styleOf(ParagraphStyle s) => switch (s) {
          ParagraphStyle.title => TextStyles.title(p, size: 27).copyWith(height: 1.08),
          ParagraphStyle.label => TextStyles.kicker(p, color: p.crimson),
          ParagraphStyle.text => TextStyles.body(p, size: 15).copyWith(height: 1.5),
          ParagraphStyle.quote => TextStyles.title(p, size: 19).copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w400, height: 1.3),
        };

    Widget tool(ParagraphStyle s, String label, TextStyle style, {bool first = false}) => Expanded(
          child: Semantics(
            button: true,
            selected: current.style == s,
            child: GestureDetector(
              onTap: () {
                notifier.setStyle(current.id, s);
                _focus[current.id]?.requestFocus();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: current.style == s ? (light ? const Color(0xFFE9E3D6) : p.tint) : null,
                  border: first ? null : Border(left: BorderSide(color: p.ruleSoft)),
                ),
                child: Text(label, style: style),
              ),
            ),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ruleSoft))),
        child: Row(children: [
          tool(ParagraphStyle.title, l.styleTitle, TextStyles.title(p, size: 13), first: true),
          tool(ParagraphStyle.label, l.styleLabel.toUpperCase(), TextStyles.kicker(p, size: 11, color: p.ink).copyWith(letterSpacing: 1.54)),
          tool(ParagraphStyle.text, l.styleText, TextStyles.body(p, size: 13)),
          tool(ParagraphStyle.quote, l.styleQuote, TextStyles.title(p, size: 13).copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w400)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, para) in paragraphs.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : (para.style == ParagraphStyle.title ? 5 : 8)),
              child: Container(
                padding: para.style == ParagraphStyle.quote ? const EdgeInsets.only(left: 12) : null,
                decoration: para.style == ParagraphStyle.quote ? BoxDecoration(border: Border(left: BorderSide(color: p.ink, width: 3))) : null,
                child: TextField(
                  controller: _controller(para),
                  focusNode: _node(para.id),
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  cursorColor: p.crimson,
                  cursorWidth: 1.5,
                  style: styleOf(para.style),
                  onChanged: (t) => _changed(para, t),
                  decoration: InputDecoration.collapsed(
                    hintText: paragraphs.length == 1 ? l.noteHint : null,
                    hintStyle: styleOf(para.style).copyWith(color: p.inkSoft),
                  ),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// A title and checklist items; a new line starts the next item.
class _ListEditor extends ConsumerStatefulWidget {
  const _ListEditor();

  @override
  ConsumerState<_ListEditor> createState() => _ListEditorState();
}

class _ListEditorState extends ConsumerState<_ListEditor> {
  late final _title = TextEditingController(text: ref.read(writeDraftProvider).listTitle);
  final _items = <TextEditingController>[];
  final _nodes = <FocusNode>[];

  @override
  void dispose() {
    _title.dispose();
    for (final c in _items) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _sync(List<String> items) {
    while (_items.length < items.length) {
      _items.add(TextEditingController(text: items[_items.length]));
      _nodes.add(FocusNode());
    }
    while (_items.length > items.length) {
      _items.removeLast().dispose();
      _nodes.removeLast().dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final items = ref.watch(writeDraftProvider.select((d) => d.items));
    final notifier = ref.read(writeDraftProvider.notifier);
    _sync(items);
    final itemStyle = TextStyles.body(p, size: 15).copyWith(height: 1.5);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _title,
          cursorColor: p.crimson,
          textCapitalization: TextCapitalization.sentences,
          style: TextStyles.title(p, size: 24),
          onChanged: notifier.setListTitle,
          decoration: InputDecoration.collapsed(hintText: l.listTitleHint, hintStyle: TextStyles.title(p, size: 24).copyWith(color: p.inkSoft)),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 16,
                height: 16,
                margin: const EdgeInsets.only(top: 4, right: 10),
                decoration: BoxDecoration(border: Border.all(color: p.ink, width: 1.5)),
              ),
              Expanded(
                child: TextField(
                  controller: _items[i],
                  focusNode: _nodes[i],
                  cursorColor: p.crimson,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  style: itemStyle,
                  onChanged: (t) => notifier.setItem(i, t),
                  onSubmitted: (_) {
                    notifier.insertItem(i, '');
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (i + 1 < _nodes.length) _nodes[i + 1].requestFocus();
                    });
                  },
                  decoration: InputDecoration.collapsed(hintText: l.itemHint, hintStyle: itemStyle.copyWith(color: p.inkSoft)),
                ),
              ),
              if (items.length > 1)
                Semantics(
                  button: true,
                  label: '−',
                  child: GestureDetector(
                    onTap: () => notifier.removeItem(i),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(width: 32, height: 24, child: Center(child: Container(width: 10, height: 1.5, color: p.inkSoft))),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}

/// Text or link to encode, with the code drawn live beside it.
class _QrEditor extends ConsumerStatefulWidget {
  const _QrEditor();

  @override
  ConsumerState<_QrEditor> createState() => _QrEditorState();
}

class _QrEditorState extends ConsumerState<_QrEditor> {
  late final _text = TextEditingController(text: ref.read(writeDraftProvider).qrText);
  late final _caption = TextEditingController(text: ref.read(writeDraftProvider).qrCaption);

  @override
  void dispose() {
    _text.dispose();
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final data = ref.watch(writeDraftProvider.select((d) => d.qrText)).trim();
    final notifier = ref.read(writeDraftProvider.notifier);
    final field = TextStyles.body(p, size: 15).copyWith(height: 1.5);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 104,
          height: 104,
          color: Colors.white,
          padding: const EdgeInsets.all(6),
          child: data.isEmpty
              ? DecoratedBox(decoration: BoxDecoration(border: Border.all(color: p.ruleSoft)))
              : CustomPaint(painter: _QrPainter(data)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Kicker(l.qr, color: p.crimson),
            const SizedBox(height: 6),
            TextField(
              controller: _text,
              cursorColor: p.crimson,
              maxLines: 3,
              minLines: 1,
              keyboardType: TextInputType.url,
              autocorrect: false,
              style: field,
              onChanged: notifier.setQr,
              decoration: InputDecoration.collapsed(hintText: l.qrHint, hintStyle: field.copyWith(color: p.inkSoft)),
            ),
            const SizedBox(height: 8),
            Container(height: 1, color: p.ruleSoft),
            const SizedBox(height: 8),
            TextField(
              controller: _caption,
              cursorColor: p.crimson,
              style: field.copyWith(fontStyle: FontStyle.italic),
              onChanged: notifier.setQrCaption,
              decoration: InputDecoration.collapsed(hintText: l.qrCaptionHint, hintStyle: field.copyWith(color: p.inkSoft, fontStyle: FontStyle.italic)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final QrImage qr;
    try {
      qr = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.L));
    } on Object {
      return; // too long for a code: the box stays empty
    }
    final m = size.width / qr.moduleCount;
    final ink = Paint()..color = const Color(0xFF141311);
    for (var y = 0; y < qr.moduleCount; y++) {
      for (var x = 0; x < qr.moduleCount; x++) {
        if (qr.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * m, y * m, m + 0.3, m + 0.3), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

