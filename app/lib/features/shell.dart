import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/settings_widgets.dart';
import '../update/update_sheet.dart';

import '../core/theme/theme.dart';
import '../core/ui/layout.dart';
import '../l10n/app_localizations.dart';
import '../state/navigation_state.dart';
import '../state/print_state.dart';
import '../state/settings_state.dart';
import 'settings/settings_screen.dart';
import 'games/games_screen.dart';
import 'today/today_screen.dart';
import 'write/write_screen.dart';

/// Four sections: today's paper, quick prints, games and the settings (the desk). Each
/// keeps its state; switching turns the page slightly in depth
/// toward the side it comes from (2.5D), instead of a flat cut.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  var _previous = 0;

  @override
  void initState() {
    super.initState();
    // Once a run: a newer version is said quietly, with the way to get it.
    ref.read(latestReleaseProvider.future).then((r) {
      if (!mounted || r == null || !r.isNewer) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        content: Text(l.updateAvailable(r.version)),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(label: l.updateNow, onPressed: () => showSheet<void>(context, const UpdateSheet())),
      ));
    });
  }

  static const _pages = [TodayScreen(), WriteScreen(), GamesScreen(), SettingsScreen(embedded: true)];

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(tabProvider);
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final tabs = [l.tabToday, l.tabWrite, l.tabGames, l.settings];
    final status = ref.watch(printControllerProvider);
    final printing = index == 0 && (status is PrintSending || status is PrintDone);
    final direction = index >= _previous ? 1.0 : -1.0;
    void select(int i) {
      setState(() => _previous = index);
      ref.read(tabProvider.notifier).select(i);
    }

    final pages = Stack(
      children: [
        for (var i = 0; i < _pages.length; i++)
          _TabPage(
            key: ValueKey(i),
            active: i == index,
            direction: direction,
            child: i == 0 || i == 3 ? _pages[i] : _Column(child: _pages[i]),
          ),
      ],
    );

    // Desktop: the sections as a sidebar, like the index of a paper.
    if (isWide(context)) {
      return Scaffold(
        backgroundColor: p.paper,
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Sidebar(tabs: tabs, index: index, onSelect: select),
              Container(width: 1, color: p.ink),
              Expanded(child: pages),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(bottom: false, child: pages),
      // Text tabs, newspaper-section style; hidden while the paper is printing.
      bottomNavigationBar: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        child: printing
            ? const SizedBox(width: double.infinity)
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: p.paper,
                  border: Border(top: BorderSide(color: p.ink, width: 1)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        for (final (i, label) in tabs.indexed)
                          Expanded(
                            child: Semantics(
                              selected: i == index,
                              button: true,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => select(i),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          label,
                                          maxLines: 1,
                                          style: TextStyles.title(
                                            p,
                                            size: 17,
                                            color: i == index ? p.ink : p.inkSoft,
                                          ).copyWith(fontWeight: i == index ? FontWeight.w700 : FontWeight.w400, fontStyle: i == index ? FontStyle.normal : FontStyle.italic),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    AnimatedContainer(duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic, width: i == index ? 22 : 0, height: 2, color: p.ink),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Write and Games in a readable column on wide windows; unchanged on phones.
class _Column extends StatelessWidget {
  const _Column({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => isWide(context) ? ReadingColumn(child: child) : child;
}

/// Desktop sidebar: the masthead, then the sections in the type of the tabs.
class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.tabs, required this.index, required this.onSelect});
  final List<String> tabs;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    return SizedBox(
      width: 220,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 26, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(ref.watch(editionSettingsProvider).title, maxLines: 1, style: TextStyles.masthead(p, size: 26)),
            ),
            const SizedBox(height: 8),
            Container(height: 2, color: p.ink),
            const SizedBox(height: 2),
            Container(height: 1, color: p.ink),
            const SizedBox(height: 26),
            for (final (i, label) in tabs.indexed)
              Semantics(
                selected: i == index,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        AnimatedContainer(duration: const Duration(milliseconds: 220), width: i == index ? 14 : 0, height: 2, color: p.crimson),
                        SizedBox(width: i == index ? 10 : 0),
                        Text(
                          label,
                          style: TextStyles.title(
                            p,
                            size: 22,
                            color: i == index ? p.ink : p.inkSoft,
                          ).copyWith(fontWeight: i == index ? FontWeight.w700 : FontWeight.w400, fontStyle: i == index ? FontStyle.normal : FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Keeps its page alive; animates in and out with a slight turn in depth.
class _TabPage extends StatelessWidget {
  const _TabPage({super.key, required this.active, required this.direction, required this.child});
  final bool active;
  final double direction;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: active ? 1 : 0),
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
    child: TickerMode(enabled: active, child: child),
    builder: (context, v, child) {
      if (v == 0 && !active) return Offstage(child: child);
      final out = 1 - v;
      return IgnorePointer(
        ignoring: !active,
        child: Opacity(
          opacity: v,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..translateByDouble(direction * 36 * out * (active ? 1 : -1), 0, 0, 1)
              ..rotateY(-direction * 0.18 * out * (active ? 1 : -1))
              ..scaleByDouble(1 - 0.04 * out, 1 - 0.04 * out, 1, 1),
            child: child,
          ),
        ),
      );
    },
  );
}
