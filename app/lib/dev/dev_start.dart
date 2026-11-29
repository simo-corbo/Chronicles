import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/edition/edition_screen.dart';
import '../features/print/print_screen.dart';
import '../state/navigation_state.dart';

/// Debug-only shortcut to open a screen at launch, for simulators that cannot be tapped:
/// `flutter run --dart-define=CHRONICLES_START=print` opens the print screen, which
/// starts a job on the selected printer (the simulated one in debug); `edition` opens
/// the edition screen; `games` and `write` select those tabs.
/// Does nothing in release builds.
const devStart = String.fromEnvironment('CHRONICLES_START');

class DevStart extends ConsumerStatefulWidget {
  const DevStart({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<DevStart> createState() => _DevStartState();
}

class _DevStartState extends ConsumerState<DevStart> {
  @override
  void initState() {
    super.initState();
    if (!kDebugMode || devStart.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (devStart == 'games' || devStart == 'write') {
        ref.read(tabProvider.notifier).select(devStart == 'games' ? 2 : 1);
        return;
      }
      final screen = switch (devStart) {
        'edition' => const EditionScreen(),
        _ => const PrintScreen(),
      };
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
