import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';
import 'print_state.dart';

/// When today's paper was taken out of its plastic sleeve, or null while it is still
/// wrapped. Each new day the paper arrives wrapped again.
final unwrappedProvider = NotifierProvider<UnwrappedNotifier, DateTime?>(UnwrappedNotifier.new);

class UnwrappedNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    persist<DateTime?>(ref, StoreKeys.paper, (at) => {'unwrapped': ?at?.toIso8601String()}, listenSelf);
    final at = restore(ref, StoreKeys.paper, decode: (json) => DateTime.tryParse(json['unwrapped'] as String? ?? ''), fallback: () => null);
    final now = ref.read(clockProvider)();
    return at != null && at.year == now.year && at.month == now.month && at.day == now.day ? at : null;
  }

  /// Tears the sleeve off (once a day).
  void unwrap() => state ??= ref.read(clockProvider)();
}

/// How worn today's paper is, 0 (just out of the sleeve) to 1 (an evening of handling):
/// it grows slowly over about fourteen hours, and the paper shows it only slightly.
double paperWear(DateTime? unwrapped, DateTime now) =>
    unwrapped == null ? 0 : (now.difference(unwrapped).inMinutes / (14 * 60)).clamp(0.0, 1.0).toDouble();
