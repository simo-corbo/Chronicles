import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/blocks.dart';
import '../../receipt/edition_data.dart';
import '../../state/extras_state.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/print_state.dart';
import '../../state/settings_state.dart';
import 'edition_view.dart';

/// The edition editor on its own page (debug shortcut).
class EditionScreen extends ConsumerWidget {
  const EditionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final layout = ref.watch(editionLayoutProvider);
    final rendered = ref.watch(renderedEditionProvider).value;
    return Scaffold(
      backgroundColor: p.paper,
      body: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: PageHeader(
              title: l.edition,
              overline: rendered == null ? null : '${l.mm(rendered.lengthMm.round())} ${l.lengthLimit(layout.maxLengthMm)}',
              onClose: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 10),
          const Expanded(child: EditionEditor()),
        ]),
      ),
    );
  }
}

/// The edition, edited on the page itself: each block is a cutting of today's page with
/// its real content. Drag a cutting to move it, switch it off to take it out of the
/// edition (it stays at the bottom, dimmed, ready to come back). The length updates live.
/// The order is the paper's, on the printer and on screen.
class EditionEditor extends ConsumerWidget {
  const EditionEditor({super.key, this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 16), this.header});

  final EdgeInsets padding;

  /// Shown above the cuttings, scrolling with them.
  final Widget? header;

  static const _fixed = {'masthead', 'footer'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final layout = ref.watch(editionLayoutProvider);
    final catalogue = ref.watch(catalogueProvider);
    final settings = ref.watch(editionSettingsProvider);
    final notifier = ref.read(editionLayoutProvider.notifier);
    final rendered = ref.watch(renderedEditionProvider).value;
    final data = ref.watch(editionDataProvider).value;
    final strings = ReceiptStrings.of(settings.receiptLanguage);
    final insets = MediaQuery.paddingOf(context);

    bool printable(String id) => (catalogue[id]?.isAvailable ?? false) && blockRenderers.containsKey(id);

    String detail(String id) => switch (id) {
          'masthead' => l.detailMasthead,
          'weather' => l.detailPlaces(settings.places.length),
          'agenda' => l.detailAgenda,
          'reminders' => l.detailReminders(settings.reminderList),
          'news' => l.detailOutlets({for (final (_, ids) in settings.newsSections) ...ids}.length),
          'wikipedia' => l.detailWikipedia,
          'game' => l.detailGame,
          'mail' => l.detailMail,
          'countdowns' => l.detailCountdowns,
          'notes' => l.detailNotes,
          'riddle' => l.detailRiddle,
          'quote' => l.detailQuote,
          'almanac' => l.detailAlmanac,
          'fuel' => l.detailFuel,
          'curiosities' => l.detailCuriosities,
          'bins' => l.detailBins,
          'strikes' => l.detailStrikes,
          'rates' => l.detailRates,
          'stocks' => l.detailStocks,
          'tomorrow' => l.detailTomorrow,
          'birthdays' => l.detailBirthdays,
          'discord' => l.detailDiscord,
          'notion' => l.detailNotion,
          'footer' => l.detailFooter,
          _ => '',
        };

    final reduced = rendered == null || rendered.reductions.isEmpty
        ? null
        : {for (final r in rendered.reductions) r.blockId: r}.values.map((r) => r.removed ? l.blockRemoved(l.blockName(r.blockId)) : l.blockShortened(l.blockName(r.blockId))).join(' · ');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ReorderableListView.builder(
              padding: padding,
              header: header,
              buildDefaultDragHandles: false,
              itemCount: layout.slots.length,
              onReorderStart: (_) => HapticFeedback.selectionClick(),
              onReorderItem: notifier.move,
              proxyDecorator: (child, _, animation) => AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (_, child) => Transform.rotate(
                  angle: -0.015 * animation.value,
                  child: Transform.scale(scale: 1 + 0.03 * animation.value, child: Material(color: Colors.transparent, child: child)),
                ),
              ),
              itemBuilder: (context, i) {
                final slot = layout.slots[i];
                final id = slot.blockId;
                final fixed = _fixed.contains(id);
                final available = printable(id);
                final on = available && slot.enabled;
                final content = on && data != null ? blockSection(id, data, strings, PaperStyle(ref.watch(extrasProvider).paperTemplate, number: i)) : null;
                return Padding(
                  key: ValueKey(id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Cutting(
                    index: i,
                    movable: !fixed,
                    name: l.blockName(id),
                    detail: detail(id),
                    on: on,
                    trailing: fixed
                        ? Icon(Icons.lock_outline_rounded, size: 18, color: p.inkSoft, semanticLabel: l.fixedBlock)
                        : !available
                            ? const ComingSoonTag()
                            : Switch.adaptive(
                                key: ValueKey('toggle-$id'),
                                value: slot.enabled,
                                activeTrackColor: p.cobalt,
                                onChanged: (_) {
                                  HapticFeedback.lightImpact();
                                  notifier.toggle(id);
                                },
                              ),
                    content: on
                        ? (content ??
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(l.nothingToday, style: Paper.body(12.5).copyWith(fontStyle: FontStyle.italic, color: Paper.soft)),
                            ))
                        : null,
                  ),
                );
              },
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: padding.left),
            padding: EdgeInsets.only(top: 12, bottom: insets.bottom + 12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.ruleSoft))),
            child: Text(
              '${rendered == null ? '' : '${l.mm(rendered.lengthMm.round())} ${l.lengthLimit(layout.maxLengthMm)} · '}${reduced ?? l.lengthNote(layout.maxLengthMm)}',
              style: TextStyles.body(p, size: 12.5, color: reduced == null ? p.inkSoft : p.crimson),
            ),
          ),
        ]);
  }
}

/// One block as a cutting of the page: a header to grab and switch, then the block as
/// it will look (capped, fading out when long). Switched off, only the header remains.
class _Cutting extends StatelessWidget {
  const _Cutting({required this.index, required this.movable, required this.name, required this.detail, required this.on, required this.trailing, this.content});
  final int index;
  final bool movable;
  final String name;
  final String detail;
  final bool on;
  final Widget trailing;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 6),
      child: Row(children: [
        SizedBox(
          width: 36,
          height: 36,
          child: movable ? Icon(Icons.drag_indicator_rounded, size: 20, color: on ? Paper.soft : p.inkSoft.withValues(alpha: 0.5)) : null,
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyles.body(p, size: 15, color: on ? Paper.ink : p.inkSoft).copyWith(fontWeight: FontWeight.w600)),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 12, color: on ? Paper.soft : p.inkSoft)),
          ]),
        ),
        trailing,
      ]),
    );

    final body = AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: content == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Colors.white, Colors.white, Colors.transparent],
                    stops: [0, r.height >= 239 ? 0.8 : 1, 1],
                  ).createShader(r),
                  child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), child: IgnorePointer(child: content)),
                ),
              ),
            ),
    );

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: on ? Paper.card : BoxDecoration(color: p.tint.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, body]),
    );

    return movable ? ReorderableDelayedDragStartListener(index: index, child: card) : card;
  }
}
