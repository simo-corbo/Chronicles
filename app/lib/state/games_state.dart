import 'package:chronicles_games/chronicles_games.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today's date; overridable in tests.
final todayProvider = Provider<DateTime>((_) => DateTime.now());

/// Shared (same for everyone) or personal daily game.
final sharedGameProvider = NotifierProvider<SharedGameNotifier, bool>(SharedGameNotifier.new);

class SharedGameNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool shared) => state = shared;
}

/// The user's personal salt for "just for me" puzzles. Will come from the local profile.
final personalSaltProvider = Provider<String>((_) => 'me');

final dailySudokuProvider = Provider<Sudoku>((ref) {
  final shared = ref.watch(sharedGameProvider);
  return Sudoku.forDay(ref.watch(todayProvider), salt: shared ? 'shared' : ref.watch(personalSaltProvider));
});
