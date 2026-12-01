import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import 'newspaper_reader.dart';
import 'page_flip.dart';

/// Today's paper open in the hand, on a phone: the pages to leaf through, the page
/// number, and the command to print. It opens from the paper on the home, which grows
/// into the front page. Pops `true` when the user asks to print.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  /// Shared by the paper on the home and the open pages.
  static const heroTag = 'today-paper';

  /// No slide: the room fades in while the paper itself flies open.
  static Route<bool> route() => PageRouteBuilder<bool>(
    transitionDuration: const Duration(milliseconds: 620),
    reverseTransitionDuration: const Duration(milliseconds: 480),
    pageBuilder: (_, _, _) => const ReaderPage(),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: const Interval(0, 0.55)),
      child: child,
    ),
  );

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _flip = PageFlipController();
  (int, int) _at = (0, 1);

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final (page, count) = _at;
    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.ink),
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  ),
                  const Spacer(),
                  if (count > 1)
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Text(
                        '${page + 1} / $count',
                        key: const ValueKey('reader-folio'),
                        style: TextStyles.kicker(p, size: 11, color: p.inkSoft),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                child: Hero(
                  tag: ReaderPage.heroTag,
                  flightShuttleBuilder: paperFlight,
                  child: NewspaperReader(
                    controller: _flip,
                    onPages: (page, count) {
                      if (mounted) setState(() => _at = (page, count));
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(58)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.printThePaper),
          ),
        ),
      ),
    );
  }
}

/// The paper's flight between the home and the open pages: the folded front grows into
/// the front page (and back again when the paper is put down), the one fading into the
/// other, both drawn at their own size and scaled, so nothing is laid out mid-flight.
Widget paperFlight(BuildContext flight, Animation<double> animation, HeroFlightDirection direction, BuildContext from, BuildContext to) {
  final push = direction == HeroFlightDirection.push;
  final home = push ? from : to, open = push ? to : from;
  Widget frozen(BuildContext context) {
    final size = (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        child: SizedBox.fromSize(size: size, child: (context.widget as Hero).child),
      ),
    );
  }

  final folded = frozen(home), page = frozen(open);
  // The animation runs 0 → 1 opening and 1 → 0 putting it down.
  final fade = CurvedAnimation(
    parent: animation,
    curve: const Interval(0.2, 0.75, curve: Curves.easeInOut),
  );
  // The flight is drawn above both pages, outside either: it needs its own text style.
  return Material(
    type: MaterialType.transparency,
    child: AnimatedBuilder(
      animation: fade,
      builder: (_, _) => Stack(
        fit: StackFit.expand,
        children: [
          Opacity(opacity: 1 - fade.value, child: folded),
          Opacity(opacity: fade.value, child: page),
        ],
      ),
    ),
  );
}
