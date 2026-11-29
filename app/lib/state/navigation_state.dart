import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected bottom tab, so any screen can jump to a section (e.g. the quick-print links).
final tabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);

class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void select(int index) => state = index;
}
