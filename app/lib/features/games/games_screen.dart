import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/modules.dart';
import '../../core/paper/paper_sheet.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/games_state.dart';
import 'sudoku_grid.dart';

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final sudoku = ref.watch(dailySudokuProvider);
    final shared = ref.watch(sharedGameProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      children: [
        PageTitle(l.games),
        const SizedBox(height: 18),
        const Rule(thickness: 3),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 150, child: PaperSheet(lift: 0.6, padding: const EdgeInsets.all(4), child: SudokuGrid(puzzle: sudoku.puzzle))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Kicker(l.gameOfTheDay, color: p.crimson),
              const SizedBox(height: 4),
              Text(l.gameSudoku, style: TextStyles.title(p)),
              const SizedBox(height: 10),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(l.sameForEveryone, style: const TextStyle(fontSize: 11))),
                  ButtonSegment(value: false, label: Text(l.onlyForMe, style: const TextStyle(fontSize: 11))),
                ],
                selected: {shared},
                showSelectedIcon: false,
                onSelectionChanged: (s) => ref.read(sharedGameProvider.notifier).set(s.first),
                style: SegmentedButton.styleFrom(
                  shape: const RoundedRectangleBorder(),
                  selectedBackgroundColor: p.cobalt,
                  selectedForegroundColor: Colors.white,
                  side: BorderSide(color: p.cobalt, width: 1.5),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(onPressed: () {}, child: Text(l.print.toUpperCase())),
            ]),
          ),
        ]),
        const SizedBox(height: 22),
        SectionHeader(l.otherGames),
        for (final m in Modules.ofKind(ModuleKind.game).where((m) => m != Modules.sudoku && m != Modules.photoCheck))
          LeaderRow(label: l.moduleName(m.id), dimmed: !m.isAvailable, value: m.isAvailable ? const SizedBox() : const ComingSoonTag()),
      ],
    );
  }
}
