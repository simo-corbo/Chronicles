import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';

/// Hairline in ink (or the soft rule colour).
class Rule extends StatelessWidget {
  const Rule({super.key, this.soft = false, this.thickness = 1});
  final bool soft;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Container(height: thickness, color: soft ? p.ruleSoft : p.rule);
  }
}

/// Thick + thin rule under a masthead.
class DoubleRule extends StatelessWidget {
  const DoubleRule({super.key});

  @override
  Widget build(BuildContext context) => const Column(children: [Rule(thickness: 3), SizedBox(height: 2), Rule()]);
}

/// Small uppercase label above titles and sections.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: TextStyles.kicker(ChroniclesTheme.of(context), color: color));
}

/// Section header: kicker followed by a rule to the right edge.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Row(children: [Kicker(text), const SizedBox(width: 10), const Expanded(child: Rule())]);
}

/// "Name ........ value" row, the app's basic list item.
class LeaderRow extends StatelessWidget {
  const LeaderRow({super.key, required this.label, required this.value, this.onTap, this.dimmed = false});
  final String label;
  final Widget value;
  final VoidCallback? onTap;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final row = SizedBox(
      height: 44,
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Flexible(
          flex: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, color: dimmed ? p.inkSoft : p.ink)),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(child: CustomPaint(painter: _DotsPainter(p.inkSoft), size: const Size.fromHeight(2))),
        const SizedBox(width: 6),
        value,
      ]),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 4) {
      canvas.drawCircle(Offset(x, size.height / 2), 0.75, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// Marks a module that is visible but not usable yet.
/// A feature not there yet, marked with a sticker: a vermilion label stuck on a little
/// crooked, one corner lifting.
class ComingSoonTag extends StatelessWidget {
  const ComingSoonTag({super.key, this.angle = -0.07, this.size = 10});
  final double angle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Transform.rotate(
      angle: angle,
      child: CustomPaint(
        painter: _Sticker(size * 0.9),
        child: Padding(
          padding: EdgeInsets.fromLTRB(size * 0.8, size * 0.38, size * 1.2, size * 0.42),
          child: Text(
            AppLocalizations.of(context).comingSoon.toUpperCase(),
            style: TextStyles.kicker(p, size: size, color: Colors.white).copyWith(letterSpacing: size * 0.14),
          ),
        ),
      ),
    );
  }
}

/// The sticker: its body with the top right corner folded back over it.
class _Sticker extends CustomPainter {
  _Sticker(this.corner);
  final double corner;

  @override
  void paint(Canvas canvas, Size box) {
    final w = box.width, h = box.height, k = corner;
    final body = Path()
      ..moveTo(0, 0)
      ..lineTo(w - k, 0)
      ..lineTo(w, k)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas
      ..drawShadow(body, const Color(0xFF17150F), 2, false)
      ..drawPath(body, Paint()..color = const Color(0xFFC8321C))
      // The flap: the corner's underside, paler.
      ..drawPath(Path()..moveTo(w - k, 0)..lineTo(w, k)..lineTo(w - k, k)..close(), Paint()..color = const Color(0xFFF0D9D3))
      ..drawLine(Offset(w - k, 0), Offset(w, k), Paint()
        ..color = const Color(0x5517150F)
        ..strokeWidth = 0.8);
  }

  @override
  bool shouldRepaint(_Sticker old) => old.corner != corner;
}

/// Page header used by every full screen: folio line + big title.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.folioLeft, this.folioRight});
  final String title;
  final Widget? folioLeft;
  final Widget? folioRight;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 32,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [folioLeft ?? const SizedBox(), folioRight ?? const SizedBox()]),
      ),
      const Rule(),
      const SizedBox(height: 12),
      Text(title, style: TextStyles.headline(p)),
    ]);
  }
}

/// Page header shared by every section: a quiet date line, then the title.
/// [trailing] sits at the right of the date line (printer status, number…).
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.overline, this.trailing, this.onClose});
  final String title;
  final String? overline;
  final Widget? trailing;

  /// For sheets: a close control at the right of the title.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 32,
        child: Row(children: [
          if (overline != null) Expanded(child: Text(overline!, style: TextStyles.body(p, size: 13, color: p.inkSoft), overflow: TextOverflow.ellipsis)),
          if (overline == null) const Spacer(),
          ?trailing,
        ]),
      ),
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(title, style: TextStyles.headline(p, size: 34))),
        if (onClose != null)
          Semantics(
            button: true,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            child: GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: p.tint, shape: BoxShape.circle),
                child: Icon(Icons.close_rounded, size: 18, color: p.inkSoft),
              ),
            ),
          ),
      ]),
    ]);
  }
}

/// Capitalises the first letter (dates come lower-case in Italian).
String capitalised(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Scales down a little under the finger and tilts toward the touch point: the small
/// 2.5D response used by cards and tiles.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  Offset? _touch;
  Size _size = Size.zero;

  @override
  Widget build(BuildContext context) {
    final t = _touch;
    final dx = t == null || _size.width == 0 ? 0.0 : (t.dx / _size.width - 0.5);
    final dy = t == null || _size.height == 0 ? 0.0 : (t.dy / _size.height - 0.5);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (d) => setState(() => _touch = d.localPosition),
        onTapUp: (_) => setState(() => _touch = null),
        onTapCancel: () => setState(() => _touch = null),
        onTap: widget.onTap,
        child: LayoutBuilder(builder: (context, box) {
          _size = box.biggest;
          return TweenAnimationBuilder<double>(
            tween: Tween(end: t == null ? 0 : 1),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            builder: (_, v, child) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX(-dy * 0.12 * v)
                ..rotateY(dx * 0.12 * v)
                ..scaleByDouble(1 - 0.03 * v, 1 - 0.03 * v, 1, 1),
              child: child,
            ),
            child: widget.child,
          );
        }),
      ),
    );
  }
}
