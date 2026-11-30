import 'package:flutter/widgets.dart';

/// From this window width the app uses its desktop layout (computers, tablets): a
/// sidebar instead of the bottom tabs, panels side by side instead of stacked.
const wideLayout = 900.0;

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideLayout;

/// A readable column in the middle of a wide window.
class ReadingColumn extends StatelessWidget {
  const ReadingColumn({super.key, required this.child, this.maxWidth = 680});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}
