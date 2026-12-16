import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/modules.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../settings/pickers.dart' show Tag;
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/games_state.dart';
import 'game_page.dart';

/// The games page, as in a paper: every game on its own card, all of equal rank. A
/// card shows today's puzzle small; a tap opens it to solve on the phone, the switch
/// puts it in the paper (the paper rotates among the chosen ones), the dial opens its
/// options. Games still to come carry their sticker.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    const soon = [Modules.crossword, Modules.kakuro, Modules.photoCheck];
    return LayoutBuilder(builder: (context, box) {
      final columns = box.maxWidth >= 840 ? 4 : (box.maxWidth >= 560 ? 3 : 2);
      const gap = 14.0, pad = 20.0;
      final cardW = (box.maxWidth - 2 * pad - gap * (columns - 1)) / columns;
      return ListView(
        padding: const EdgeInsets.fromLTRB(pad, 0, pad, 24),
        children: [
          PageHeader(title: l.games, overline: capitalised(DateFormat('EEEE d MMMM', locale).format(now))),
          const SizedBox(height: 4),
          Text(l.gamesIntro, style: TextStyles.italic(p, size: 15, color: p.inkSoft)),
          const SizedBox(height: 16),
          const _PaperGames(),
          const SizedBox(height: 18),
          Wrap(spacing: gap, runSpacing: gap, children: [
            for (final g in gameIds) SizedBox(width: cardW, child: _GameCard(game: g)),
            for (final m in soon) SizedBox(width: cardW, child: _SoonCard(name: l.moduleName(m.id))),
          ]),
        ],
      );
    });
  }
}

/// For all the paper's games at once: how many go in the paper, and how hard they are.
class _PaperGames extends ConsumerWidget {
  const _PaperGames();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final x = ref.watch(extrasProvider);
    final n = ref.read(extrasProvider.notifier);
    final level = sharedDifficulty(x);
    Widget line(String title, List<Widget> tags) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.inkSoft)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: tags),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      line(l.gamesPerPaper, [
        for (final c in const [1, 2, 3, 4])
          Tag(key: ValueKey('games-per-paper-$c'), label: '$c', selected: x.gamesPerPaper == c, onTap: () => n.update((e) => e.copyWith(gamesPerPaper: c))),
      ]),
      line(l.difficultyAll, [
        for (final (id, name) in [('easy', l.levelEasy), ('medium', l.levelMedium), ('hard', l.levelHard)])
          Tag(key: ValueKey('difficulty-$id'), label: name, selected: level == id, onTap: () => n.update((e) => withDifficulty(e, id))),
      ]),
    ]);
  }
}

class _GameCard extends ConsumerWidget {
  const _GameCard({required this.game});
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final x = ref.watch(extrasProvider);
    final layout = ref.read(editionLayoutProvider.notifier);
    final riddle = game == 'riddle';
    ref.watch(editionLayoutProvider);
    final gameBlockOn = layout.isEnabled('game');
    final inPaper = riddle ? layout.isEnabled('riddle') : gameBlockOn && (x.game == 'rotate' ? x.rotation.contains(game) : x.game == game);
    final today = riddle ? inPaper : gameBlockOn && gamesFor(x.game, ref.watch(todayProvider), rotation: x.rotation, count: x.gamesPerPaper).contains(game);
    final solved = switch (game) {
      'sudoku' => ref.watch(dailySudokuProvider).isSolvedBy([for (final v in (ref.watch(gamePlayProvider)[ref.watch(dailySudokuProvider).id] as List? ?? const [])) (v as num).toInt()]),
      'chess' => ref.watch(gamePlayProvider)[ref.watch(dailyChessProvider).id] == true,
      _ => false,
    };
    final summary = switch (game) {
      'sudoku' => switch (x.sudokuLevel) { 'easy' => l.levelEasy, 'hard' => l.levelHard, _ => l.levelMedium },
      'wordsearch' => '${x.wordSize} × ${x.wordSize} · ${x.wordCount} ${l.optWords.toLowerCase()}',
      'maze' => switch (x.mazeSize) { 'small' => l.sizeSmall, 'large' => l.sizeLarge, _ => l.sizeMedium },
      'chess' => x.chessMate == 1 ? l.mateIn1 : l.mateIn2,
      'nonogram' => switch (x.nonogramSize) { 'large' => '15 × 15', 'medium' => '12 × 12', _ => '10 × 10' },
      _ => switch (x.riddleSource) { 'riddles' => l.riddleSourceRiddles, 'quiz' => l.riddleSourceQuiz, _ => l.riddleSourceMixed },
    };

    void toggle() {
      if (riddle) return layout.setEnabled('riddle', !inPaper);
      final current = x.game == 'rotate' ? x.rotation : [x.game];
      final next = inPaper ? [for (final g in current) if (g != game) g] : [...current, game];
      ref.read(extrasProvider.notifier).update((e) => e.copyWith(game: 'rotate', rotation: [for (final g in gameIds) if (next.contains(g)) g]));
      layout.setEnabled('game', next.isNotEmpty);
    }

    void open() => Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => GamePage(game: game)));

    return Container(
      key: ValueKey('game-card-$game'),
      decoration: BoxDecoration(
        color: gameSheet,
        border: Border.all(color: inPaper ? gameInk : gameRule, width: inPaper ? 2 : 1),
        boxShadow: const [BoxShadow(color: Color(0x1417150F), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(children: [
            Expanded(child: Text(gameTitle(l, game).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.kicker(p, size: 11, color: gameInk))),
            if (today) Text('●', style: TextStyles.kicker(p, size: 10, color: gameRed)),
          ]),
        ),
        GestureDetector(
          key: ValueKey('open-game-$game'),
          onTap: open,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(fit: StackFit.expand, children: [
                if (riddle)
                  Container(
                    color: gameInk,
                    padding: const EdgeInsets.all(10),
                    child: Text('?', style: TextStyles.headline(p, size: 72, color: gameRed)),
                  )
                else
                  GamePreview(game: game),
                if (solved)
                  Align(
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(border: Border.all(color: gameRed, width: 2.5), color: gameSheet.withValues(alpha: 0.85)),
                        child: Text(l.solved.toUpperCase(), style: TextStyles.kicker(p, size: 13, color: gameRed)),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(today ? '${l.todayInThePaper} · $summary' : summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 12.5, color: gameSoft)),
        ),
        const SizedBox(height: 4),
        Container(height: 1, color: gameRule),
        Row(children: [
          Expanded(
            child: InkWell(
              key: ValueKey('in-paper-$game'),
              onTap: toggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                child: Row(children: [
                  Icon(inPaper ? Icons.check_circle_rounded : Icons.circle_outlined, size: 18, color: inPaper ? gameRed : gameRule),
                  const SizedBox(width: 6),
                  Flexible(child: Text(l.inThePaper, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 13, color: gameInk).copyWith(fontWeight: FontWeight.w600))),
                ]),
              ),
            ),
          ),
          IconButton(
            tooltip: l.options,
            visualDensity: VisualDensity.compact,
            onPressed: () => showSheet<void>(context, GameOptionsSheet(game: game)),
            icon: const Icon(Icons.tune_rounded, size: 19, color: gameInk),
          ),
        ]),
      ]),
    );
  }
}

/// A game still to come: an empty card with its sticker.
class _SoonCard extends StatelessWidget {
  const _SoonCard({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(
      decoration: BoxDecoration(border: Border.all(color: p.ruleSoft), color: p.tint.withValues(alpha: 0.35)),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.kicker(p, size: 11, color: p.inkSoft)),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1,
          child: Center(child: Transform.scale(scale: 1.6, child: const ComingSoonTag(angle: -0.12))),
        ),
      ]),
    );
  }
}
