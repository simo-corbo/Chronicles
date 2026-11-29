import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/print/print_screen.dart';

/// Debug-only shortcut to open a screen at launch, for simulators that cannot be tapped:
/// `flutter run --dart-define=CHRONICLES_START=print` opens the print screen, which
/// starts a job on the selected printer (the simulated one in debug).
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
      if (mounted) Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrintScreen()));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
