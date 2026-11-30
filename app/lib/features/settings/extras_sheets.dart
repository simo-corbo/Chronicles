import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/theme.dart';
import '../../core/ui/halftone.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/template.dart';
import '../../state/edition_data_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_view.dart';
import '../../state/print_state.dart';
import '../../core/ui/names.dart';
import '../../state/extras_state.dart';
import '../../state/ics_state.dart';
import '../../state/sources_state.dart';

/// A switch row for the settings lists.
class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingsRow(
        label: label,
        trailing: Switch.adaptive(value: value, activeTrackColor: ChroniclesTheme.of(context).cobalt, onChanged: onChanged),
      );
}

InputDecoration _field(BuildContext context, String hint) {
  final p = ChroniclesTheme.of(context);
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: p.tint.withValues(alpha: 0.6),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );
}

/// Name + address form shared by calendars and feeds. [submit] throws to show [error].
class _NameLinkForm extends StatefulWidget {
  const _NameLinkForm({required this.nameHint, required this.linkHint, required this.error, required this.submit});
  final String nameHint;
  final String linkHint;
  final String error;
  final Future<void> Function(String name, String link) submit;

  @override
  State<_NameLinkForm> createState() => _NameLinkFormState();
}

class _NameLinkFormState extends State<_NameLinkForm> {
  final _name = TextEditingController(), _link = TextEditingController();
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_name.text.trim().isEmpty || _link.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(_name.text.trim(), _link.text.trim());
      _name.clear();
      _link.clear();
      if (mounted) FocusScope.of(context).unfocus();
    } on Object {
      _error = widget.error;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(controller: _name, textCapitalization: TextCapitalization.sentences, decoration: _field(context, widget.nameHint)),
      const SizedBox(height: 8),
      TextField(controller: _link, keyboardType: TextInputType.url, autocorrect: false, decoration: _field(context, widget.linkHint)),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyles.body(p, size: 13, color: p.crimson))),
      const SizedBox(height: 10),
      FilledButton(onPressed: _busy ? null : _go, child: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.add)),
    ]);
  }
}

class IcsSheet extends ConsumerWidget {
  const IcsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final calendars = ref.watch(icsCalendarsProvider);
    final notifier = ref.read(icsCalendarsProvider.notifier);
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.icsTitle, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        if (calendars.isNotEmpty)
          SettingsGroup(title: '', children: [
            for (final c in calendars)
              SettingsRow(label: c.name, trailing: IconButton(icon: const Icon(Icons.remove_circle_outline_rounded), onPressed: () => notifier.remove(c.id))),
          ]),
        SettingsGroup(title: l.icsAdd, footer: l.icsNote, children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: _NameLinkForm(nameHint: l.icsName, linkHint: l.icsLink, error: l.icsInvalid, submit: notifier.add),
          ),
        ]),
      ],
    );
  }
}

/// Custom RSS feeds: added here, then picked per section like the built-in outlets.
class CustomFeedsGroup extends ConsumerWidget {
  const CustomFeedsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final notifier = ref.read(extrasProvider.notifier);
    Future<void> add(String name, String link) async {
      final url = Uri.parse(link.startsWith('http') ? link : 'https://$link');
      final res = await ref.read(httpClientProvider).get(url).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw const SourceException('feed', 'http');
      parseFeed(res.body, name, maxAge: const Duration(days: 3650)); // throws when it is not a feed
      final id = 'custom-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
      notifier.update((s) => s.copyWith(customFeeds: [...s.customFeeds, CustomFeed(id: id, name: name, url: url.toString())]));
    }

    return SettingsGroup(title: l.customFeeds, children: [
      for (final f in extras.customFeeds)
        SettingsRow(
          label: f.name,
          value: Uri.parse(f.url).host,
          trailing: IconButton(
            icon: const Icon(Icons.remove_circle_outline_rounded),
            onPressed: () => notifier.update((s) => s.copyWith(customFeeds: [for (final x in s.customFeeds) if (x.id != f.id) x])),
          ),
        ),
      Padding(padding: const EdgeInsets.all(14), child: _NameLinkForm(nameHint: l.icsName, linkHint: l.feedLink, error: l.feedInvalid, submit: add)),
    ]);
  }
}

class CountdownsSheet extends ConsumerStatefulWidget {
  const CountdownsSheet({super.key});

  @override
  ConsumerState<CountdownsSheet> createState() => _CountdownsSheetState();
}

class _CountdownsSheetState extends ConsumerState<CountdownsSheet> {
  final _title = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final extras = ref.watch(extrasProvider);
    final notifier = ref.read(extrasProvider.notifier);
    final fmt = DateFormat('d MMM y', locale);
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.countdowns, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        if (extras.countdowns.isNotEmpty)
          SettingsGroup(title: '', children: [
            for (final c in extras.countdowns)
              SettingsRow(
                label: c.title,
                value: fmt.format(c.date),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: () => notifier.update((s) => s.copyWith(countdowns: [for (final x in s.countdowns) if (x != c) x])),
                ),
              ),
          ]),
        SettingsGroup(title: l.countdownAdd, children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: _title, textCapitalization: TextCapitalization.sentences, decoration: _field(context, l.countdownTitle)),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(context: context, firstDate: now, lastDate: DateTime(now.year + 5), initialDate: _date ?? now.add(const Duration(days: 7)));
                  if (d != null) setState(() => _date = d);
                },
                child: Text(_date == null ? l.countdownAdd : fmt.format(_date!)),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  if (_title.text.trim().isEmpty || _date == null) return;
                  notifier.update((s) => s.copyWith(countdowns: [...s.countdowns, Countdown(title: _title.text.trim(), date: _date!)]));
                  _title.clear();
                  setState(() => _date = null);
                },
                child: Text(l.add),
              ),
            ]),
          ),
        ]),
      ],
    );
  }
}

class BinsSheet extends ConsumerStatefulWidget {
  const BinsSheet({super.key});

  @override
  ConsumerState<BinsSheet> createState() => _BinsSheetState();
}

class _BinsSheetState extends ConsumerState<BinsSheet> {
  final _label = TextEditingController();
  var _weekday = 1;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final extras = ref.watch(extrasProvider);
    final notifier = ref.read(extrasProvider.notifier);
    // 2024-01-01 was a Monday.
    String day(int w) => capitalised(DateFormat('EEEE', locale).format(DateTime(2024, 1, w)));
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.bins, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        if (extras.bins.isNotEmpty)
          SettingsGroup(title: '', children: [
            for (final b in [...extras.bins]..sort((a, b) => a.weekday.compareTo(b.weekday)))
              SettingsRow(
                label: day(b.weekday),
                value: b.label,
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: () => notifier.update((s) => s.copyWith(bins: [for (final x in s.bins) if (x != b) x])),
                ),
              ),
          ]),
        SettingsGroup(title: l.binsAdd, footer: l.binsNote, children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (var w = 1; w <= 7; w++) ChoiceChip(label: Text(day(w).substring(0, 3)), selected: _weekday == w, onSelected: (_) => setState(() => _weekday = w)),
              ]),
              const SizedBox(height: 8),
              TextField(controller: _label, textCapitalization: TextCapitalization.sentences, decoration: _field(context, l.binsLabel)),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  if (_label.text.trim().isEmpty) return;
                  notifier.update((s) => s.copyWith(bins: [...s.bins, BinRule(weekday: _weekday, label: _label.text.trim())]));
                  _label.clear();
                },
                child: Text(l.add),
              ),
            ]),
          ),
        ]),
      ],
    );
  }
}

String coverName(AppLocalizations l, String id) => switch (id) {
      'commons' => l.coverCommons,
      'painting' => l.coverPainting,
      'none' => l.coverNone,
      _ => l.coverSky,
    };

/// The four covers as drawn tiles: the sky as dots, a photo, a framed painting, none.
class CoverPicker extends ConsumerWidget {
  const CoverPicker({super.key, this.compact = false});

  /// Shorter tiles (setup, under the desk).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final current = ref.watch(extrasProvider).cover;
    Widget art(String id) => switch (id) {
          'sky' => Halftone(density: Skies.forCode(61), pitch: 5),
          'commons' => Container(
              decoration: BoxDecoration(border: Border.all(color: p.ink, width: 1.2)),
              child: Halftone(density: (x, y, a) => y > 0.62 ? 0.75 : Skies.dawn(x, y, a) * 0.9, pitch: 4.5),
            ),
          'painting' => Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(border: Border.all(color: p.ink, width: 3)),
              child: Container(
                decoration: BoxDecoration(border: Border.all(color: p.ink, width: 1)),
                child: Halftone(
                  density: (x, y, a) {
                    final dx = x - a / 2, dy = y - 0.42;
                    final head = (dx * dx + dy * dy) < 0.045 ? 0.85 : 0.0;
                    final body = y > 0.62 && (x - a / 2).abs() < 0.32 + (y - 0.62) ? 0.8 : 0.0;
                    return [head, body, 0.18 + 0.1 * y].reduce((u, v) => u > v ? u : v);
                  },
                  pitch: 4,
                ),
              ),
            ),
          _ => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 4; i++) Container(height: 2, margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 6), color: p.ruleSoft),
            ]),
        };
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: compact ? 1.4 : 1.05,
      children: [
        for (final id in const ['sky', 'commons', 'painting', 'none'])
          Semantics(
            button: true,
            selected: current == id,
            child: GestureDetector(
              onTap: () => ref.read(extrasProvider.notifier).update((e) => e.copyWith(cover: id)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBFAF6),
                  border: Border.all(color: current == id ? p.ink : p.ruleSoft, width: current == id ? 2.5 : 1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: art(id)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: Text(coverName(l, id), style: TextStyles.body(p, size: 13.5).copyWith(fontWeight: FontWeight.w600))),
                    if (current == id) Icon(Icons.check_circle_rounded, size: 18, color: p.crimson),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class CoverSheet extends StatelessWidget {
  const CoverSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.coverLabel, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 6),
        Text(l.coverNote, style: TextStyles.italic(p, size: 15, color: p.inkSoft)),
        const SizedBox(height: 16),
        const CoverPicker(),
      ],
    );
  }
}

String templateName(AppLocalizations l, String id) => switch (id) {
      'paper' => l.styleScientific,
      'minimal' => l.styleMinimal,
      'tabloid' => l.styleTabloid,
      _ => l.styleNewspaper,
    };

String templateNote(AppLocalizations l, String id) => switch (id) {
      'paper' => l.templateNotePaper,
      'minimal' => l.templateNoteBasic,
      'tabloid' => l.templateNoteTabloid,
      _ => l.templateNoteNewspaper,
    };

/// Today's page laid out with [template], small: the top of the page in a frame.
class TemplateThumbnail extends ConsumerWidget {
  const TemplateThumbnail({super.key, required this.template, this.height = 300, this.selected = false});
  final ReceiptTemplate template;
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final settings = ref.watch(editionSettingsProvider);
    final data = ref.watch(editionDataProvider).value ?? EditionData(date: DateTime.now(), title: settings.title, headline: true);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: height,
      decoration: BoxDecoration(
        border: Border.all(color: selected ? p.ink : p.ruleSoft, width: selected ? 2.5 : 1),
        boxShadow: const [BoxShadow(color: Color(0x2217150F), blurRadius: 24, spreadRadius: -10, offset: Offset(0, 14))],
      ),
      clipBehavior: Clip.hardEdge,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Colors.white, Colors.transparent], stops: [0, 0.82, 1]).createShader(r),
        child: FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 340,
            height: 340 * height / 230,
            child: EditionPage(
              data: data,
              strings: ReceiptStrings.of(settings.receiptLanguage),
              blocks: const ['masthead', 'weather', 'agenda', 'news'],
              template: template,
              preview: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// The templates side by side, each on today's page; tap to use one.
class TemplateSheet extends ConsumerStatefulWidget {
  const TemplateSheet({super.key});

  @override
  ConsumerState<TemplateSheet> createState() => _TemplateSheetState();
}

class _TemplateSheetState extends ConsumerState<TemplateSheet> {
  late final _pages = PageController(viewportFraction: 0.78, initialPage: Templates.all.indexWhere((t) => t.id == ref.read(extrasProvider).receiptStyle).clamp(0, Templates.all.length - 1));

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final current = ref.watch(extrasProvider).receiptStyle;
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: PageHeader(title: l.receiptStyle, onClose: () => Navigator.of(context).pop())),
        const SizedBox(height: 18),
        SizedBox(
          height: 470,
          child: PageView(
            controller: _pages,
            children: [
              for (final t in Templates.all)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: () => ref.read(extrasProvider.notifier).update((e) => e.copyWith(receiptStyle: t.id)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      TemplateThumbnail(template: t, height: 360, selected: current == t.id),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: Text(templateName(l, t.id), style: TextStyles.title(p, size: 20))),
                        if (current == t.id) Icon(Icons.check_circle_rounded, color: p.crimson, size: 20),
                      ]),
                      const SizedBox(height: 2),
                      Text(templateNote(l, t.id), maxLines: 2, style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The edition as a strip of receipt: each block a band as long as it prints, with its
/// name beside it. Opens the editor.
class ReceiptStrip extends ConsumerWidget {
  const ReceiptStrip({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final rendered = ref.watch(renderedEditionProvider).value;
    // Still being laid out: a quiet placeholder (no spinner).
    if (rendered == null) return SizedBox(height: 60, child: Align(alignment: Alignment.centerLeft, child: Text('…', style: TextStyles.title(p, size: 22, color: p.inkSoft))));
    final total = rendered.blocks.fold<int>(0, (n, b) => n + b.height);
    const height = 230.0;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // The strip.
          Container(
            width: 54,
            height: height,
            decoration: const BoxDecoration(color: Color(0xFFFBFAF6), boxShadow: [BoxShadow(color: Color(0x2217150F), blurRadius: 14, spreadRadius: -6, offset: Offset(0, 8))]),
            child: Column(children: [
              for (final (i, b) in rendered.blocks.indexed)
                Container(
                  height: (height * b.height / total).clamp(2.0, height),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink.withValues(alpha: 0.35), width: 0.8))),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(margin: const EdgeInsets.only(top: 3), height: 3, width: i == 0 ? 42 : 26, color: p.ink),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.blocks.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.inkSoft)),
              const SizedBox(height: 6),
              Text('${l.mm(rendered.lengthMm.round())} · ${l.blocksCount(rendered.blocks.length)}', style: TextStyles.title(p, size: 20)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final b in rendered.blocks)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(border: Border.all(color: p.ruleSoft), borderRadius: BorderRadius.circular(20)),
                    child: Text(l.blockName(b.id), style: TextStyles.body(p, size: 12)),
                  ),
              ]),
              const SizedBox(height: 10),
              Text(l.reorderBlocks, style: TextStyles.body(p, size: 14).copyWith(fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
            ]),
          ),
        ]),
      ),
    );
  }
}
