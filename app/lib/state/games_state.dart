import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';
import 'extras_state.dart';
import 'settings_state.dart';

/// Today's date; overridable in tests.
final todayProvider = Provider<DateTime>((_) => DateTime.now());

/// Shared (same for everyone) or personal daily game.
final sharedGameProvider = NotifierProvider<SharedGameNotifier, bool>(SharedGameNotifier.new);

class SharedGameNotifier extends Notifier<bool> {
  @override
  bool build() {
    persist<bool>(ref, StoreKeys.games, (shared) => {'shared': shared}, listenSelf);
    return restore(ref, StoreKeys.games, decode: (json) => json['shared']! as bool, fallback: () => true);
  }

  void set(bool shared) => state = shared;
}

/// The user's personal salt for "just for me" puzzles. Will come from the local profile.
final personalSaltProvider = Provider<String>((_) => 'me');

final dailySudokuProvider = Provider<Sudoku>((ref) {
  final shared = ref.watch(sharedGameProvider);
  return Sudoku.forDay(ref.watch(todayProvider), level: SudokuLevel.values.byName(ref.watch(extrasProvider).sudokuLevel), salt: shared ? 'shared' : ref.watch(personalSaltProvider));
});

/// The previous edition's puzzle (Friday's on Mondays: no edition at weekends),
/// whose solution is printed next to today's.
final previousSudokuProvider = Provider<Sudoku>((ref) {
  final today = ref.watch(todayProvider);
  final back = today.weekday == DateTime.monday ? 3 : 1;
  final shared = ref.watch(sharedGameProvider);
  return Sudoku.forDay(today.subtract(Duration(days: back)), level: SudokuLevel.values.byName(ref.watch(extrasProvider).sudokuLevel), salt: shared ? 'shared' : ref.watch(personalSaltProvider));
});

String _salt(Ref ref) => ref.watch(sharedGameProvider) ? 'shared' : ref.watch(personalSaltProvider);

/// Today's crucipuzzle, with the chosen theme, size, number of words and directions.
final dailyWordSearchProvider = Provider<WordSearch>((ref) {
  final x = ref.watch(extrasProvider);
  return WordSearch.forDay(
    ref.watch(todayProvider),
    language: ref.watch(editionSettingsProvider).receiptLanguage,
    salt: _salt(ref),
    size: x.wordSize,
    count: x.wordCount,
    theme: x.wordTheme == 'random' ? null : x.wordTheme,
    directions: WordDirections.values.byName(x.wordDirections),
  );
});

/// Today's maze, at the chosen size.
final dailyMazeProvider = Provider<Maze>((ref) {
  final size = MazeSize.values.byName(ref.watch(extrasProvider).mazeSize);
  return Maze.forDay(ref.watch(todayProvider), salt: _salt(ref), width: size.width, height: size.height);
});

/// Today's chess problem, mate in one or two.
final dailyChessProvider = Provider<ChessProblem>((ref) => ChessProblem.forDay(ref.watch(todayProvider), mateIn: ref.watch(extrasProvider).chessMate, salt: _salt(ref)));

/// The previous edition's problem, whose solution is printed under today's.
final previousChessProvider = Provider<ChessProblem>((ref) {
  final today = ref.watch(todayProvider);
  return ChessProblem.forDay(today.subtract(Duration(days: today.weekday == DateTime.monday ? 3 : 1)), mateIn: ref.watch(extrasProvider).chessMate, salt: _salt(ref));
});

/// Today's games in progress on the phone, by puzzle id: whatever each game keeps
/// (the digits written, the words found, the path drawn). Older days are dropped.
final gamePlayProvider = NotifierProvider<GamePlayNotifier, Map<String, Object?>>(GamePlayNotifier.new);

class GamePlayNotifier extends Notifier<Map<String, Object?>> {
  @override
  Map<String, Object?> build() {
    persist<Map<String, Object?>>(ref, StoreKeys.play, (m) => m, listenSelf);
    final today = ref.watch(todayProvider);
    final date = '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final saved = restore(ref, StoreKeys.play, decode: (json) => json, fallback: () => <String, Object?>{});
    return {for (final e in saved.entries) if (e.key.contains(date)) e.key: e.value};
  }

  void save(String id, Object? value) => state = {...state, id: value};
  void clear(String id) => state = {...state}..remove(id);
}

/// Today's nonogram, at the chosen size.
final dailyNonogramProvider = Provider<Nonogram>((ref) {
  final size = NonogramSize.values.byName(ref.watch(extrasProvider).nonogramSize);
  return Nonogram.forDay(ref.watch(todayProvider), salt: _salt(ref), width: size.width, height: size.height);
});
