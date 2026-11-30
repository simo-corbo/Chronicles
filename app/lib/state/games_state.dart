import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';
import 'extras_state.dart';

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
