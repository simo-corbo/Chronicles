import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import '../core/theme/tokens.dart';
import '../l10n/app_localizations.dart';
import 'games/games_screen.dart';
import 'today/today_screen.dart';
import 'write/write_screen.dart';

/// Three sections, typographic tabs. Each tab keeps its own navigation state.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final tabs = [l.tabToday, l.tabWrite, l.tabGames];
    return Scaffold(
      backgroundColor: _index == 0 ? p.desk : p.paper,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: const [TodayScreen(), WriteScreen(), GamesScreen()]),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.rule))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == _index,
                  button: true,
                  label: tabs[i],
                  child: InkWell(
                    onTap: () => setState(() => _index = i),
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: i == _index ? p.crimson : Colors.transparent, width: 3))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('${i + 1}', style: TextStyle(fontFamily: Fonts.display, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700, fontSize: 15, color: i == _index ? p.ink : p.inkSoft)),
                        Text(tabs[i].toUpperCase(), style: TextStyles.kicker(p, size: 10, color: i == _index ? p.ink : p.inkSoft)),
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
