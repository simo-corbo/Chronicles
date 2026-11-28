import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A sheet of paper lying on the desk. [lift] goes from 0 (flat, full-screen 2D) to 1
/// (tilted away in perspective, with a soft shadow). The app is never real 3D: this is
/// one perspective transform, cheap enough for every list item.
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.child, this.lift = 1, this.color, this.padding = EdgeInsets.zero});

  final Widget child;
  final double lift;
  final Color? color;
  final EdgeInsetsGeometry padding;

  /// Tilt at full lift: enough to read as an object, never enough to hurt legibility.
  static const maxTilt = 0.22;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final t = lift.clamp(0.0, 1.0);
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0011 * t) // perspective
      ..rotateX(maxTilt * t)
      ..scaleByDouble(1 - 0.04 * t, 1 - 0.04 * t, 1, 1);
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: transform,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color ?? p.thermal,
          boxShadow: t == 0
              ? const []
              : [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.10 * t), blurRadius: 2, offset: Offset(0, 1 * t)),
                  BoxShadow(color: Colors.black.withValues(alpha: 0.16 * t), blurRadius: 28 * t, spreadRadius: -6, offset: Offset(0, 18 * t)),
                ],
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Opens a screen by "picking up" the paper: the new page starts tilted on the desk and
/// flattens into plain 2D as it arrives; going back lays it down again.
class FlattenRoute<T> extends PageRouteBuilder<T> {
  FlattenRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 320),
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, animation, _, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
            return AnimatedBuilder(
              animation: curved,
              child: child,
              builder: (context, child) {
                final v = curved.value;
                final p = ChroniclesTheme.of(context);
                return ColoredBox(
                  color: Color.lerp(p.desk, p.paper, v)!,
                  child: Opacity(
                    opacity: math.min(1, v * 1.6),
                    child: PaperSheet(lift: 1 - v, color: p.paper, child: child!),
                  ),
                );
              },
            );
          },
        );
}
