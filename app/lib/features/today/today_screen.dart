import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/paper/paper_sheet.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_state.dart';
import '../edition/edition_screen.dart';

/// Home: today's edition lies on the desk as a sheet of paper; tapping it picks it up
/// (the edition screen flattens into 2D).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final catalogue = ref.watch(catalogueProvider);
    final blocks = ref.watch(editionLayoutProvider).printable(catalogue);
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final date = MaterialLocalizations.of(context).formatFullDate(DateTime.now());

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(date.toUpperCase(), style: TextStyles.kicker(p), semanticsLabel: date, key: ValueKey(localeTag)),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => Navigator.of(context).push(FlattenRoute<void>(builder: (_) => const EditionScreen())),
          child: PaperSheet(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text("Simone's Chronicles", textAlign: TextAlign.center, style: TextStyles.masthead(p, size: 34).copyWith(color: const Color(0xFF141311))),
              const SizedBox(height: 6),
              const DoubleRule(),
              const SizedBox(height: 14),
              Kicker(l.edition, color: p.crimson),
              const SizedBox(height: 4),
              Text(l.editionReady, style: TextStyles.title(p, size: 24).copyWith(color: const Color(0xFF141311))),
              const SizedBox(height: 12),
              Text(
                [for (final b in blocks) l.blockName(b.blockId)].where((n) => n != l.blockMasthead && n != l.blockFooter).join(' · '),
                style: TextStyles.body(p, size: 13, color: const Color(0xFF5A554C)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 28),
        FilledButton(onPressed: () {}, child: Text(l.printEdition.toUpperCase())),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.of(context).push(FlattenRoute<void>(builder: (_) => const EditionScreen())),
          child: Text('${l.editEdition} →'.toUpperCase(), style: TextStyles.kicker(p, color: p.cobalt)),
        ),
      ],
    );
  }
}
