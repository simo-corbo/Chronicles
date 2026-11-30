import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/settings_state.dart';
import 'extras_sheets.dart' show SwitchRow;

/// Pickers shared by the setup and the settings: news outlets, strikes area, exchange
/// rates. Choices are tags; a choice that only makes sense with its block on turns it on.

/// A round tag, ink-filled when chosen.
class Tag extends StatelessWidget {
  const Tag({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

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
            border: Border.all(color: selected ? p.ink : p.ruleSoft, width: selected ? 1.5 : 1),
          ),
          child: Text(label, style: TextStyles.body(p, size: 14, color: selected ? p.paper : p.ink).copyWith(fontWeight: FontWeight.w600)),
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

/// Strikes: the block, then a region and a province (from the official list).
class StrikePicker extends ConsumerStatefulWidget {
  const StrikePicker({super.key});

  @override
  ConsumerState<StrikePicker> createState() => _StrikePickerState();
}

class _StrikePickerState extends ConsumerState<StrikePicker> {
  late var _choosingRegion = ref.read(extrasProvider).strikeRegion.isEmpty;

  void _set({required String region, required String province}) {
    ref.read(extrasProvider.notifier).update((e) => e.copyWith(strikeRegion: region, strikeProvince: province));
    ref.read(editionLayoutProvider.notifier).setEnabled('strikes', true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final on = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == 'strikes' && s.enabled);
    final region = italianProvinces.containsKey(extras.strikeRegion) ? extras.strikeRegion : '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchRow(label: l.strikesInEdition, value: on, onChanged: (v) => ref.read(editionLayoutProvider.notifier).setEnabled('strikes', v)),
      _Label(l.region),
      _tags([
        if (_choosingRegion || region.isEmpty) ...[
          Tag(label: l.strikeRegionNational, selected: extras.strikeRegion.isEmpty, onTap: () => _set(region: '', province: '')),
          for (final r in italianProvinces.keys)
            Tag(
              label: r,
              selected: r == region,
              onTap: () {
                _set(region: r, province: '');
                setState(() => _choosingRegion = false);
              },
            ),
        ] else ...[
          Tag(label: region, selected: true, onTap: () => setState(() => _choosingRegion = true)),
          Tag(label: l.changeRegion, selected: false, onTap: () => setState(() => _choosingRegion = true)),
        ],
      ]),
      if (region.isNotEmpty && !_choosingRegion) ...[
        _Label(l.province),
        _tags([
          Tag(label: l.wholeRegion, selected: extras.strikeProvince.isEmpty, onTap: () => _set(region: region, province: '')),
          for (final p in italianProvinces[region]!) Tag(label: p, selected: extras.strikeProvince == p, onTap: () => _set(region: region, province: p)),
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

class RatesSheet extends StatelessWidget {
  const RatesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _PickerSheet(title: l.rates, note: l.obRatesBody, child: const RatesPicker());
  }
}

/// "Lombardia · Bergamo", or "Solo nazionali".
String strikeArea(AppLocalizations l, ExtrasSettings e) =>
    e.strikeRegion.isEmpty ? l.strikeRegionNational : [e.strikeRegion, if (e.strikeProvince.isNotEmpty) e.strikeProvince].join(' · ');
