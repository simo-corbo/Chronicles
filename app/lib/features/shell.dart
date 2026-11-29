import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/theme.dart';
import '../core/theme/tokens.dart';
import '../l10n/app_localizations.dart';
import '../state/navigation_state.dart';
import 'games/games_screen.dart';
import 'today/today_screen.dart';
import 'write/write_screen.dart';

/// Three sections, typographic tabs. Each tab keeps its own state.
class Shell extends ConsumerWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(tabProvider);
    void setIndex(int i) => ref.read(tabProvider.notifier).select(i);
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final tabs = [l.tabToday, l.tabWrite, l.tabGames];
    return Scaffold(
      backgroundColor: index == 0 ? p.desk : p.paper,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: index, children: const [TodayScreen(), WriteScreen(), GamesScreen()]),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.rule))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: tabs[i],
                  child: InkWell(
                    onTap: () => setIndex(i),
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: i == index ? p.crimson : Colors.transparent, width: 3))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('${i + 1}', style: TextStyle(fontFamily: Fonts.display, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700, fontSize: 15, color: i == index ? p.ink : p.inkSoft)),
                        Text(tabs[i].toUpperCase(), style: TextStyles.kicker(p, size: 10, color: i == index ? p.ink : p.inkSoft)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
