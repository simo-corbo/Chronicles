import 'dart:async';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/settings_state.dart';
import '../../state/sources_state.dart';
import '../../core/ui/settings_widgets.dart' show SettingsRow;
import 'extras_sheets.dart' show SwitchRow;

/// Pickers shared by the setup and the settings: news outlets, strikes area, exchange
/// rates. Choices are tags; a choice that only makes sense with its block on turns it on.

/// A round tag, ink-filled when chosen.
class Tag extends StatelessWidget {
  const Tag({super.key, required this.label, required this.selected, required this.onTap, this.marked = false, this.removable = false});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Outlined in ink: something inside is chosen.
  final bool marked;

  /// Shows a small cross: tapping removes it.
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected || marked ? p.ink : p.ruleSoft, width: selected || marked ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyles.body(p, size: 14, color: selected ? p.paper : p.ink).copyWith(fontWeight: FontWeight.w600)),
            if (removable) ...[const SizedBox(width: 6), Icon(Icons.close_rounded, size: 15, color: selected ? p.paper : p.ink)],
          ]),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(text.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.inkSoft)),
    );
  }
}

Widget _tags(List<Widget> children) => Wrap(spacing: 8, runSpacing: 8, children: children);

/// Built-in outlets, grouped by the sections of the edition.
class OutletPicker extends ConsumerWidget {
  const OutletPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(editionSettingsProvider).newsSections;
    final notifier = ref.read(editionSettingsProvider.notifier);
    final titles = {for (final (t, _) in sections) t};

    void toggle(int section, String id) => notifier.update((s) => s.copyWith(newsSections: [
          for (final (i, (title, ids)) in s.newsSections.indexed)
            i == section ? (title, ids.contains(id) ? [for (final x in ids) if (x != id) x] : [...ids, id]) : (title, ids),
        ]));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, (title, ids)) in sections.indexed) ...[
        _Label(title),
        _tags([
          for (final o in Outlets.all)
            if (o.section == title || (i == 0 && !titles.contains(o.section))) Tag(label: o.name, selected: ids.contains(o.id), onTap: () => toggle(i, o.id)),
        ]),
      ],
    ]);
  }
}

/// Strikes: the block, then any number of regions and provinces (from the official
/// list), also of different regions. A region opens its provinces.
class StrikePicker extends ConsumerStatefulWidget {
  const StrikePicker({super.key});

  @override
  ConsumerState<StrikePicker> createState() => _StrikePickerState();
}

class _StrikePickerState extends ConsumerState<StrikePicker> {
  late String? _open = () {
    final e = ref.read(extrasProvider);
    return e.strikeProvinces.map(regionOf).nonNulls.firstOrNull ?? e.strikeRegions.firstOrNull;
  }();

  static String? regionOf(String province) => italianProvinces.entries.where((r) => r.value.contains(province)).firstOrNull?.key;

  void _update(ExtrasSettings Function(ExtrasSettings) f) {
    ref.read(extrasProvider.notifier).update(f);
    final e = ref.read(extrasProvider);
    if (e.strikeRegions.isNotEmpty || e.strikeProvinces.isNotEmpty) ref.read(editionLayoutProvider.notifier).setEnabled('strikes', true);
  }

  static List<String> _toggle(List<String> list, String x) => list.contains(x) ? [for (final y in list) if (y != x) y] : [...list, x];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = ref.watch(extrasProvider);
    final on = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == 'strikes' && s.enabled);
    int chosenIn(String region) => (e.strikeRegions.contains(region) ? 1 : 0) + e.strikeProvinces.where((p) => regionOf(p) == region).length;
    final open = _open;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchRow(label: l.strikesInEdition, value: on, onChanged: (v) => ref.read(editionLayoutProvider.notifier).setEnabled('strikes', v)),
      _Label(l.strikesChosen),
      _tags([
        if (e.strikeRegions.isEmpty && e.strikeProvinces.isEmpty) Tag(label: l.strikeRegionNational, selected: true, onTap: () {}),
        for (final r in e.strikeRegions) Tag(label: '$r · ${l.wholeRegion.toLowerCase()}', selected: true, removable: true, onTap: () => _update((x) => x.copyWith(strikeRegions: _toggle(x.strikeRegions, r)))),
        for (final p in e.strikeProvinces) Tag(label: p, selected: true, removable: true, onTap: () => _update((x) => x.copyWith(strikeProvinces: _toggle(x.strikeProvinces, p)))),
        if (e.strikeRegions.isNotEmpty || e.strikeProvinces.isNotEmpty)
          Tag(label: l.strikeRegionNational, selected: false, onTap: () => _update((x) => x.copyWith(strikeRegions: const [], strikeProvinces: const []))),
      ]),
      _Label(l.region),
      _tags([
        for (final r in italianProvinces.keys)
          Tag(label: chosenIn(r) > 0 ? '$r · ${chosenIn(r)}' : r, selected: r == open, marked: chosenIn(r) > 0, onTap: () => setState(() => _open = r == open ? null : r)),
      ]),
      if (open != null) ...[
        _Label('${l.province} · $open'),
        _tags([
          Tag(label: l.wholeRegion, selected: e.strikeRegions.contains(open), onTap: () => _update((x) => x.copyWith(strikeRegions: _toggle(x.strikeRegions, open)))),
          for (final p in italianProvinces[open]!)
            Tag(label: p, selected: e.strikeProvinces.contains(p), onTap: () => _update((x) => x.copyWith(strikeProvinces: _toggle(x.strikeProvinces, p)))),
        ]),
      ],
    ]);
  }
}

/// ECB reference currencies most people look for.
const _currencies = ['EUR', 'USD', 'GBP', 'CHF', 'JPY', 'CNY', 'CAD', 'AUD', 'SEK', 'NOK', 'DKK', 'PLN', 'CZK', 'HUF', 'RON', 'TRY', 'INR', 'BRL'];

/// Exchange rates: the block, the base currency and the ones to show.
class RatesPicker extends ConsumerWidget {
  const RatesPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final layout = ref.read(editionLayoutProvider.notifier);
    final on = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == 'rates' && s.enabled);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchRow(label: l.ratesInEdition, value: on, onChanged: (v) => layout.setEnabled('rates', v)),
      _Label(l.ratesBase),
      _tags([
        for (final c in const ['EUR', 'USD', 'GBP', 'CHF'])
          Tag(
            label: c,
            selected: extras.currencyBase == c,
            onTap: () => x.update((e) => e.copyWith(currencyBase: c, currencies: [for (final s in e.currencies) if (s != c) s])),
          ),
      ]),
      _Label(l.ratesSymbols),
      _tags([
        for (final c in _currencies)
          if (c != extras.currencyBase)
            Tag(
              label: c,
              selected: extras.currencies.contains(c),
              onTap: () {
                x.update((e) => e.copyWith(currencies: e.currencies.contains(c) ? [for (final s in e.currencies) if (s != c) s] : [...e.currencies, c]));
                layout.setEnabled('rates', true);
              },
            ),
      ]),
    ]);
  }
}

/// Securities and indices for the Borsa block: one-tap indices, search, and the picks.
class StocksPicker extends ConsumerStatefulWidget {
  const StocksPicker({super.key});

  @override
  ConsumerState<StocksPicker> createState() => _StocksPickerState();
}

class _StocksPickerState extends ConsumerState<StocksPicker> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<QuoteMatch> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final r = await ref.read(quotesSourceProvider).search(text);
        if (mounted) setState(() => _results = r.take(6).toList());
      } on Object {
        if (mounted) setState(() => _results = const []);
      }
    });
  }

  void _toggle(StockPick pick) {
    ref.read(extrasProvider.notifier).update((e) => e.copyWith(
        stocks: e.stocks.any((s) => s.symbol == pick.symbol) ? [for (final s in e.stocks) if (s.symbol != pick.symbol) s] : [...e.stocks, pick]));
    if (ref.read(extrasProvider).stocks.isNotEmpty) ref.read(editionLayoutProvider.notifier).setEnabled('stocks', true);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final stocks = ref.watch(extrasProvider).stocks;
    final on = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == 'stocks' && s.enabled);
    final chosen = {for (final s in stocks) s.symbol};
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchRow(label: l.stocksInEdition, value: on, onChanged: (v) => ref.read(editionLayoutProvider.notifier).setEnabled('stocks', v)),
      if (stocks.isNotEmpty) ...[
        _Label(l.stocksChosen),
        _tags([for (final s in stocks) Tag(label: s.name, selected: true, removable: true, onTap: () => _toggle(s))]),
      ],
      _Label(l.stocksPopular),
      _tags([
        for (final s in StockPick.popular)
          if (!chosen.contains(s.symbol)) Tag(label: s.name, selected: false, onTap: () => _toggle(s)),
      ]),
      const SizedBox(height: 14),
      TextField(
        controller: _query,
        onChanged: _search,
        cursorColor: p.crimson,
        style: TextStyles.body(p, size: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search_rounded, color: p.inkSoft),
          hintText: l.stocksSearch,
          isDense: true,
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.ink, width: 1.5)),
          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.ink, width: 2.5)),
        ),
      ),
      for (final m in _results)
        SettingsRow(
          label: m.name,
          value: [m.symbol, if (m.exchange.isNotEmpty) m.exchange].join(' · '),
          trailing: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Icon(chosen.contains(m.symbol) ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded, color: chosen.contains(m.symbol) ? p.cobalt : p.inkSoft, size: 22),
          ),
          onTap: () => _toggle(StockPick(m.symbol, m.name)),
        ),
    ]);
  }
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.title, required this.note, required this.child});
  final String title;
  final String note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        PageHeader(title: title, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 6),
        Text(note, style: TextStyles.italic(p, size: 15, color: p.inkSoft)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class StrikesSheet extends StatelessWidget {
  const StrikesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _PickerSheet(title: l.strikes, note: l.obStrikesBody, child: const StrikePicker());
  }
}

class StocksSheet extends StatelessWidget {
  const StocksSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _PickerSheet(title: l.blockStocks, note: l.stocksNote, child: const StocksPicker());
  }
}

class RatesSheet extends StatelessWidget {
  const RatesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _PickerSheet(title: l.rates, note: l.ratesNote, child: const RatesPicker());
  }
}

/// "Lombardia, Roma, Bergamo", or "Solo nazionali".
String strikeArea(AppLocalizations l, ExtrasSettings e) =>
    e.strikeRegions.isEmpty && e.strikeProvinces.isEmpty ? l.strikeRegionNational : [...e.strikeRegions, ...e.strikeProvinces].join(', ');
