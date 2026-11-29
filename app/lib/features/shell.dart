import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/navigation_state.dart';
import 'games/games_screen.dart';
import 'settings/settings_screen.dart';
import 'today/today_screen.dart';
import 'write/write_screen.dart';

/// Three sections. Each keeps its state; switching turns the page slightly in depth
/// toward the side it comes from (2.5D), instead of a flat cut.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  var _previous = 0;

  static const _pages = [TodayScreen(), WriteScreen(), GamesScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(tabProvider);
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final tabs = [(l.tabToday, Icons.wb_sunny_outlined, Icons.wb_sunny), (l.tabWrite, Icons.edit_outlined, Icons.edit), (l.tabGames, Icons.grid_view_outlined, Icons.grid_view_rounded), (l.tabSettings, Icons.tune_outlined, Icons.tune_rounded)];
    final direction = index >= _previous ? 1.0 : -1.0;

    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        bottom: false,
        child: Stack(children: [
          for (var i = 0; i < _pages.length; i++)
            _TabPage(key: ValueKey(i), active: i == index, direction: direction, child: _pages[i]),
        ]),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.ruleSoft.withValues(alpha: 0.7)))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(children: [
              for (final (i, (label, icon, selectedIcon)) in tabs.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() => _previous = index);
                        ref.read(tabProvider.notifier).select(i);
                      },
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        AnimatedScale(
                          scale: i == index ? 1.08 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(i == index ? selectedIcon : icon, size: 22, color: i == index ? p.ink : p.inkSoft),
                        ),
                        const SizedBox(height: 3),
                        Text(label, style: TextStyles.body(p, size: 11, color: i == index ? p.ink : p.inkSoft).copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 3),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: i == index ? 4 : 0,
                          height: 4,
                          decoration: BoxDecoration(color: p.crimson, shape: BoxShape.circle),
                        ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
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
