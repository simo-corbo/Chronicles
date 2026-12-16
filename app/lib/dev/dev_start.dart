import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;

import '../features/edition/edition_screen.dart';
import '../state/print_state.dart';
import '../features/games/game_page.dart';
import '../features/print/print_theatre.dart';
import '../core/ui/desk.dart';
import '../features/settings/settings_screen.dart';
import '../state/navigation_state.dart';
import '../write/draft.dart';

/// Debug-only shortcut to open a screen at launch, for simulators that cannot be tapped:
/// `flutter run --dart-define=CHRONICLES_START=print` opens the print screen, which
/// starts a job on the selected printer (the simulated one in debug); `edition` opens
/// the edition screen; `games` and `write` select those tabs
/// (`write-sample` with sample text, `write-blank` on blank squared paper).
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
      if (devStart == 'settings' || devStart.startsWith('settings-')) {
        // `settings-radio` opens the section of that object of the desk.
        final item = DeskItem.values.where((d) => d.name == devStart.replaceFirst('settings-', '')).firstOrNull;
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(initial: item)));
        return;
      }
      if (devStart.startsWith('game-')) {
        // `game-chess` opens that game to play.
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GamePage(game: devStart.substring(5))));
        return;
      }
      if (devStart == 'games' || devStart.startsWith('write')) {
        if (devStart == 'write-sample') {
          // Sample text for simulator screenshots, never in release builds.
          final n = ref.read(writeDraftProvider.notifier)
            ..setStyle(0, ParagraphStyle.label)
            ..setText(0, 'Da ricordare');
          final t = n.split(0, 'Da ricordare', 'Prima di uscire');
          n.setStyle(t, ParagraphStyle.title);
          n.split(t, 'Prima di uscire', "Ritirare il pacco in portineria, comprare il pane, chiamare l'idraulico per giovedì.");
        }
        if (devStart == 'write-blank') {
          ref.read(writeDraftProvider.notifier)
            ..select(DraftKind.blank)
            ..setBlankMm(60)
            ..setBlankPattern('squares');
        }
        ref.read(tabProvider.notifier).select(devStart == 'games' ? 2 : 1);
        return;
      }
      switch (devStart) {
        case 'edition':
          Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => const EditionScreen()));
        case 'print-sheet':
          printWithTheatre(context, ref, renderedGameProvider);
        case 'print':
          printWithTheatre(context, ref, renderedEditionProvider);
        default:
          break; // handled elsewhere (e.g. `open` by the home)
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
