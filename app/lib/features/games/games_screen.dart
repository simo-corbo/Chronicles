import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/modules.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/extras_state.dart';
import '../../state/games_state.dart';
import '../../state/print_state.dart';
import '../print/print_theatre.dart';
import '../edition/edition_view.dart' show MazeView, WordSearchView;
import '../../state/settings_state.dart';
import 'sudoku_grid.dart';

/// Games, as drawn on the "Giochi" board: today's sudoku beside its controls, the
/// chess problem, local records, and the other games as a leader list.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sudoku = ref.watch(dailySudokuProvider);
    final shared = ref.watch(sharedGameProvider);
    final now = DateTime.now();
    final number = now.difference(DateTime(now.year)).inDays + 1;
    final date = DateFormat('EEEE d MMMM', locale).format(now);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(title: l.games, overline: capitalised(date)),
        const SizedBox(height: 14),
        SettingsRow(
          label: l.gameInEdition,
          value: gameName(l, ref.watch(extrasProvider).game),
          onTap: () async {
            final v = await showSheet<String>(
              context,
              ChoiceSheet(title: l.gameInEdition, choices: [for (final g in const ['rotate', 'sudoku', 'wordsearch', 'maze']) (g, gameName(l, g))], selected: ref.read(extrasProvider).game),
            );
            if (v != null) ref.read(extrasProvider.notifier).update((e) => e.copyWith(game: v));
          },
        ),
        const _GameCards(),
        const SizedBox(height: 8),
        SettingsRow(
          label: l.riddleSourceLabel,
          value: riddleSourceName(l, ref.watch(extrasProvider).riddleSource),
          onTap: () async {
            final v = await showSheet<String>(
              context,
              ChoiceSheet(title: l.riddleSourceLabel, choices: [for (final x in const ['mixed', 'riddles', 'quiz']) (x, riddleSourceName(l, x))], selected: ref.read(extrasProvider).riddleSource),
            );
            if (v != null) ref.read(extrasProvider.notifier).update((e) => e.copyWith(riddleSource: v));
          },
        ),
        if (ref.watch(extrasProvider).game == 'sudoku' || (ref.watch(extrasProvider).game == 'rotate' && ref.watch(extrasProvider).rotation.contains('sudoku')))
        SettingsRow(
          label: l.sudokuDifficulty,
          value: levelName(l, ref.watch(extrasProvider).sudokuLevel),
          onTap: () async {
            final v = await showSheet<String>(
              context,
              ChoiceSheet(title: l.sudokuDifficulty, choices: [for (final x in const ['easy', 'medium', 'hard']) (x, levelName(l, x))], selected: ref.read(extrasProvider).sudokuLevel),
            );
            if (v != null) ref.read(extrasProvider.notifier).update((e) => e.copyWith(sudokuLevel: v));
          },
        ),
        const SizedBox(height: 14),

        // Game of the day.
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.ruleSoft), bottom: BorderSide(color: p.ruleSoft))),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: const [BoxShadow(color: Color(0x14141311), blurRadius: 12, offset: Offset(0, 4))]),
                  child: SudokuGrid(puzzle: sudoku.puzzle),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Kicker(l.gameOfTheDay, color: p.crimson),
                  const SizedBox(height: 4),
                  Text(l.sudokuNumber(number), style: TextStyles.title(p, size: 24).copyWith(height: 1.05)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(l.difficulty, style: TextStyles.body(p, size: 12.5, color: p.inkSoft)),
                    const SizedBox(width: 2),
                    _Dots(filled: sudoku.level.index + 1),
                  ]),
                  const SizedBox(height: 10),
                  _Choice(
                    left: l.sameForEveryone,
                    right: l.onlyForMe,
                    leftSelected: shared,
                    onChanged: (left) => ref.read(sharedGameProvider.notifier).set(left),
                  ),
                  const SizedBox(height: 10),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: () => printWithTheatre(context, ref, renderedGameProvider),
                    child: Text(l.print),
                  ),
                  const SizedBox(height: 6),
                  // Photo check is a later module: the button is drawn, switched off.
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: null,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      CustomPaint(size: const Size.square(15), painter: _ScanGlyph(p.inkSoft)),
                      const SizedBox(width: 8),
                      Flexible(child: Text(l.verify, overflow: TextOverflow.ellipsis)),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),

        // Chess, coming soon.
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ruleSoft))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 112,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: const [BoxShadow(color: Color(0x14141311), blurRadius: 12, offset: Offset(0, 4))]),
              child: const _ChessDiagram(),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Kicker(l.chess),
                const SizedBox(height: 4),
                Text(l.mateInTwo, style: TextStyles.title(p, size: 22).copyWith(height: 1.05)),
                const SizedBox(height: 4),
                Text(l.chessNote, style: TextStyles.body(p, size: 12.5, color: p.inkSoft).copyWith(height: 1.35)),
                const SizedBox(height: 10),
                const ComingSoonTag(),
              ]),
            ),
          ]),
        ),

        // Local records: kept on this phone only.
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Flexible(child: Text.rich(TextSpan(style: TextStyles.body(p, size: 13, color: p.inkSoft), children: [
              TextSpan(text: '${l.streak} '),
              TextSpan(text: '—', style: TextStyle(color: p.ink, fontWeight: FontWeight.w600)),
              TextSpan(text: '    ${l.bestSudoku} '),
              TextSpan(text: '—', style: TextStyle(color: p.ink, fontWeight: FontWeight.w600)),
            ]))),
            const SizedBox(width: 12),
            Flexible(
              child: Text(l.onThisPhone.toUpperCase(),
                  textAlign: TextAlign.right, style: TextStyles.kicker(p, size: 9.5).copyWith(letterSpacing: 1.33)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionHeader(l.otherGames),
        const SizedBox(height: 2),
        for (final m in Modules.ofKind(ModuleKind.game).where((m) => m != Modules.sudoku && m != Modules.photoCheck && m != Modules.chess))
          LeaderRow(label: l.moduleName(m.id), dimmed: !m.isAvailable, value: m.isAvailable ? const SizedBox() : const ComingSoonTag()),
      ]),
    );
  }
}

/// Difficulty as filled and empty rings.
class _Dots extends StatelessWidget {
  const _Dots({required this.filled});
  final int filled;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++)
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(shape: BoxShape.circle, color: i < filled ? p.ink : null, border: Border.all(color: p.ink)),
        ),
    ]);
  }
}

/// Two-way choice outlined in cobalt, the selected half filled.
class _Choice extends StatelessWidget {
  const _Choice({required this.left, required this.right, required this.leftSelected, required this.onChanged});
  final String left;
  final String right;
  final bool leftSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    Widget half(String label, bool selected, bool value) => Expanded(
          child: Semantics(
            inMutuallyExclusiveGroup: true,
            checked: selected,
            button: true,
            child: GestureDetector(
              onTap: () => onChanged(value),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 32,
                alignment: Alignment.center,
                color: selected ? p.cobalt : null,
                child: Text(label.toUpperCase(),
                    textAlign: TextAlign.center, style: TextStyles.kicker(p, size: 10, color: selected ? p.paper : p.cobalt).copyWith(letterSpacing: 0.4), maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
              ),
            ),
          ),
        );
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: p.cobalt, width: 1.5)),
      clipBehavior: Clip.antiAlias,
      child: Row(children: [half(left, leftSelected, true), half(right, !leftSelected, false)]),
    );
  }
}

/// The chess problem as a printed diagram (always ink on white).
class _ChessDiagram extends StatelessWidget {
  const _ChessDiagram();

  static const _position = {
    (0, 6): '♚', (1, 5): '♟', (1, 6): '♟', (1, 7): '♟', (2, 4): '♞', (4, 2): '♗',
    (5, 5): '♘', (6, 5): '♙', (6, 6): '♙', (6, 7): '♙', (7, 3): '♕', (7, 6): '♔',
  };

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFF141311), width: 1.5)),
          child: Column(children: [
            for (var r = 0; r < 8; r++)
              Expanded(
                child: Row(children: [
                  for (var c = 0; c < 8; c++)
                    Expanded(
                      child: Container(
                        color: (r + c).isOdd ? const Color(0xFFB9B1A1) : Colors.white,
                        alignment: Alignment.center,
                        child: Text(_position[(r, c)] ?? '', style: const TextStyle(fontSize: 10, height: 1, color: Color(0xFF141311))),
                      ),
                    ),
                ]),
              ),
          ]),
        ),
      );
}

class _ScanGlyph extends CustomPainter {
  _ScanGlyph(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.square;
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        Path()
          ..moveTo(4, 8)
          ..lineTo(4, 4)
          ..lineTo(8, 4)
          ..moveTo(16, 4)
          ..lineTo(20, 4)
          ..lineTo(20, 8)
          ..moveTo(20, 16)
          ..lineTo(20, 20)
          ..lineTo(16, 20)
          ..moveTo(8, 20)
          ..lineTo(4, 20)
          ..lineTo(4, 16),
        paint,
      )
      ..drawCircle(const Offset(12, 12), 3, paint);
  }

  @override
  bool shouldRepaint(_ScanGlyph old) => old.color != color;
}

/// Name of a game choice.
String gameName(AppLocalizations l, String id) => switch (id) {
      'sudoku' => 'Sudoku',
      'wordsearch' => l.gameWordSearch,
      'maze' => l.gameMaze,
      _ => l.gameRotate,
    };

String levelName(AppLocalizations l, String id) => switch (id) {
      'easy' => l.levelEasy,
      'hard' => l.levelHard,
      _ => l.levelMedium,
    };

/// Today's games drawn small: tap one to put it in the rotation (or to fix it).
class _GameCards extends ConsumerWidget {
  const _GameCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final day = ref.watch(todayProvider);
    final language = ref.watch(editionSettingsProvider).receiptLanguage;
    final rotating = extras.game == 'rotate';
    bool chosen(String g) => rotating ? extras.rotation.contains(g) : extras.game == g;
    void choose(String g) => ref.read(extrasProvider.notifier).update((e) => rotating
        ? e.copyWith(rotation: [for (final x in const ['sudoku', 'wordsearch', 'maze']) if (x == g ? !e.rotation.contains(g) : e.rotation.contains(x)) x])
        : e.copyWith(game: g));
    final riddle = Riddles.forDay(day, language: language, source: RiddleSource.values.byName(extras.riddleSource));
    Widget preview(String g) => switch (g) {
          'sudoku' => Container(color: Colors.white, child: SudokuGrid(puzzle: ref.watch(dailySudokuProvider).puzzle)),
          'wordsearch' => WordSearchView(puzzle: WordSearch.forDay(day, language: language)),
          'maze' => MazeView(maze: Maze.forDay(day)),
          _ => const SizedBox(),
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 214,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final g in const ['sudoku', 'wordsearch', 'maze'])
              GestureDetector(
                onTap: () => choose(g),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 150,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFAF6),
                    border: Border.all(color: chosen(g) ? p.ink : p.ruleSoft, width: chosen(g) ? 2.5 : 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    AspectRatio(aspectRatio: 1, child: Center(child: preview(g))),
                    const Spacer(),
                    Row(children: [
                      Expanded(child: Text(gameName(l, g), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 13.5, color: const Color(0xFF17150F)).copyWith(fontWeight: FontWeight.w600))),
                      Icon(chosen(g) ? Icons.check_circle_rounded : Icons.circle_outlined, size: 18, color: chosen(g) ? p.crimson : p.ruleSoft),
                    ]),
                  ]),
                ),
              ),
            // The riddle of the day, the same for everybody.
            Container(
              width: 200,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(6)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.blockRiddle.toUpperCase(), style: TextStyles.kicker(p, size: 10, color: p.crimson)),
                const SizedBox(height: 8),
                Expanded(child: Text(riddle.question, overflow: TextOverflow.fade, style: TextStyles.title(p, size: 16, color: p.paper))),
                Text(l.riddleTomorrow, style: TextStyles.italic(p, size: 12.5, color: p.paper.withValues(alpha: 0.7))),
              ]),
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Text(rotating ? l.gamesRotationHint : l.gamesFixedHint, style: TextStyles.italic(p, size: 13, color: p.inkSoft)),
    ]);
  }
}

String riddleSourceName(AppLocalizations l, String id) => switch (id) {
      'riddles' => l.riddleSourceRiddles,
      'quiz' => l.riddleSourceQuiz,
      _ => l.riddleSourceMixed,
    };
