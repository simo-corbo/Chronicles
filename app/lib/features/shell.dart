import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/navigation_state.dart';
import '../state/print_state.dart';
import 'games/games_screen.dart';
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

  static const _pages = [TodayScreen(), WriteScreen(), GamesScreen()];

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(tabProvider);
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final tabs = [l.tabToday, l.tabWrite, l.tabGames];
    final status = ref.watch(printControllerProvider);
    final printing = index == 0 && (status is PrintSending || status is PrintDone);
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
      // Text tabs, newspaper-section style; hidden while the paper is printing.
      bottomNavigationBar: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        child: printing
            ? const SizedBox(width: double.infinity)
            : DecoratedBox(
                decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.ink, width: 1))),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 56,
                    child: Row(children: [
                      for (final (i, label) in tabs.indexed)
                        Expanded(
                          child: Semantics(
                            selected: i == index,
                            button: true,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() => _previous = index);
                                ref.read(tabProvider.notifier).select(i);
                              },
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(
                                  label,
                                  style: TextStyles.title(p, size: 17, color: i == index ? p.ink : p.inkSoft).copyWith(
                                    fontWeight: i == index ? FontWeight.w700 : FontWeight.w400,
                                    fontStyle: i == index ? FontStyle.normal : FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  width: i == index ? 22 : 0,
                                  height: 2,
                                  color: p.ink,
                                ),
                              ]),
                            ),
                          ),
                        ),
                    ]),
                  ),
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
