import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/print/print_screen.dart';
import '../state/print_state.dart';

/// Debug-only shortcut to open a screen at launch, for simulators that cannot be tapped:
/// `flutter run --dart-define=CHRONICLES_START=print` (or `printing` to also start a job).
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrintScreen()));
      if (devStart == 'printing') {
        final edition = await ref.read(renderedEditionProvider.future);
        await ref.read(printControllerProvider.notifier).print(edition.bitmap);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
