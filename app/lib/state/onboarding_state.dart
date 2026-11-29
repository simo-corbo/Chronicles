import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';

/// Whether the first-run setup has been completed on this phone.
final onboardingDoneProvider = NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    persist<bool>(ref, StoreKeys.onboarding, (done) => {'done': done}, listenSelf);
    return restore(ref, StoreKeys.onboarding, decode: (json) => json['done'] == true, fallback: () => false);
  }

  void complete() => state = true;

  /// Shows the setup again (from settings); current choices are kept as defaults.
  void restart() => state = false;
}
