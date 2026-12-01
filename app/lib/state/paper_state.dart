import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';
import 'print_state.dart';

/// Today's paper in hand: when it came out of its plastic sleeve (null while it is
/// still wrapped) and how many times its pages have been turned since.
class PaperDay {
  const PaperDay({this.unwrapped, this.turns = 0});
  final DateTime? unwrapped;
  final int turns;

  bool get wrapped => unwrapped == null;

  /// How worn the paper is, 0 (just out of the sleeve) to 1 (an evening of reading):
  /// the hours since it was unwrapped, about fourteen to the full mark, and every page
  /// turned adds a little.
  double wearAt(DateTime now) => unwrapped == null ? 0 : (now.difference(unwrapped!).inMinutes / (14 * 60) + turns * 0.012).clamp(0.0, 1.0).toDouble();
}

/// Each new day the paper arrives wrapped again.
final paperDayProvider = NotifierProvider<PaperDayNotifier, PaperDay>(PaperDayNotifier.new);

class PaperDayNotifier extends Notifier<PaperDay> {
  @override
  PaperDay build() {
    persist<PaperDay>(ref, StoreKeys.paper, (d) => {'unwrapped': ?d.unwrapped?.toIso8601String(), 'turns': d.turns}, listenSelf);
    final saved = restore(
      ref,
      StoreKeys.paper,
      decode: (json) => PaperDay(unwrapped: DateTime.tryParse(json['unwrapped'] as String? ?? ''), turns: (json['turns'] as num?)?.toInt() ?? 0),
      fallback: () => const PaperDay(),
    );
    final at = saved.unwrapped, now = ref.read(clockProvider)();
    return at != null && at.year == now.year && at.month == now.month && at.day == now.day ? saved : const PaperDay();
  }

  /// Tears the sleeve off (once a day).
  void unwrap() {
    if (state.wrapped) state = PaperDay(unwrapped: ref.read(clockProvider)());
  }

  /// A page turned: the paper shows a little more handling.
  void turned() {
    if (!state.wrapped) state = PaperDay(unwrapped: state.unwrapped, turns: state.turns + 1);
  }
}
