import 'dart:async';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/extras_state.dart';
import '../../state/settings_state.dart';
import 'extras_sheets.dart';
import '../../state/sources_state.dart';

/// Weather places: the current list (swipe to remove) and a city search.
class PlacesSheet extends ConsumerStatefulWidget {
  const PlacesSheet({super.key});

  @override
  ConsumerState<PlacesSheet> createState() => _PlacesSheetState();
}

class _PlacesSheetState extends ConsumerState<PlacesSheet> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<PlaceMatch> _results = const [];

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
        final language = Localizations.localeOf(context).languageCode;
        final r = await ref.read(geocodingProvider).search(text, language: language);
        if (mounted) setState(() => _results = r);
      } on Object {
        if (mounted) setState(() => _results = const []);
      }
    });
  }

  void _update(List<Place> places) => ref.read(editionSettingsProvider.notifier).update((s) => s.copyWith(places: places));

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final places = ref.watch(editionSettingsProvider.select((s) => s.places));
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
      children: [
        PageHeader(title: l.places, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        SettingsGroup(title: l.settingsWeather, children: [
          for (final (i, place) in places.indexed)
            Dismissible(
              key: ValueKey('${place.name}-${place.latitude}'),
              direction: places.length > 1 ? DismissDirection.endToStart : DismissDirection.none,
              background: Container(color: p.crimson, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: Text(l.remove, style: TextStyles.body(p, size: 15, color: Colors.white))),
              onDismissed: (_) => _update([...places]..removeAt(i)),
              child: SettingsRow(label: place.name, value: '${place.latitude.toStringAsFixed(1)}°, ${place.longitude.toStringAsFixed(1)}°'),
            ),
        ]),
        SettingsGroup(title: l.addPlace, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _query,
              onChanged: _search,
              style: TextStyles.body(p, size: 15.5),
              decoration: InputDecoration(
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: p.inkSoft, size: 20),
                hintText: l.searchCity,
                hintStyle: TextStyles.body(p, size: 15.5, color: p.inkSoft),
              ),
            ),
          ),
          for (final m in _results)
            SettingsRow(
              label: m.place.name,
              value: m.description,
              onTap: () {
                if (!places.any((x) => x.name == m.place.name)) _update([...places, m.place]);
                _query.clear();
                setState(() => _results = const []);
              },
            ),
        ]),
      ],
    );
  }
}

/// News: for each section, the outlets it reads (tap to switch on or off).
class NewsSheet extends ConsumerWidget {
  const NewsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final settings = ref.watch(editionSettingsProvider);
    final notifier = ref.read(editionSettingsProvider.notifier);

    void toggle(int section, String id) => notifier.update((s) => s.copyWith(newsSections: [
          for (final (i, (title, ids)) in s.newsSections.indexed)
            i == section ? (title, ids.contains(id) ? [for (final x in ids) if (x != id) x] : [...ids, id]) : (title, ids),
        ]));

    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.settingsNews, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        SettingsGroup(title: l.perSection, children: [
          SettingsRow(
            label: l.perSection,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                onPressed: settings.newsPerSection > 1 ? () => notifier.update((s) => s.copyWith(newsPerSection: s.newsPerSection - 1)) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Text('${settings.newsPerSection}', style: TextStyles.body(p, size: 16).copyWith(fontWeight: FontWeight.w600)),
              IconButton(
                onPressed: settings.newsPerSection < 5 ? () => notifier.update((s) => s.copyWith(newsPerSection: s.newsPerSection + 1)) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ]),
          ),
        ]),
        const CustomFeedsGroup(),
        for (final (i, (title, ids)) in settings.newsSections.indexed)
          SettingsGroup(title: title, children: [
            for (final o in [
              ...Outlets.all,
              for (final f in ref.watch(extrasProvider).customFeeds) Outlet(id: f.id, name: f.name, feed: Uri.parse(f.url), language: '·', section: ''),
            ])
              SettingsRow(
                label: o.name,
                value: o.language.toUpperCase(),
                onTap: () => toggle(i, o.id),
                trailing: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Icon(ids.contains(o.id) ? Icons.check_circle_rounded : Icons.circle_outlined, color: ids.contains(o.id) ? p.cobalt : p.ruleSoft, size: 22),
                ),
              ),
          ]),
      ],
    );
  }
}
