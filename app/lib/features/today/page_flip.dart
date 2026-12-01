import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Turns the pages of a [PageFlip] from outside.
class PageFlipController extends ChangeNotifier {
  _PageFlipState? _state;

  /// The page lying open.
  int get page => _state?._page ?? 0;

  Future<void> next() async => _state?._turnOne(forward: true);
  Future<void> previous() async => _state?._turnOne(forward: false);

  void _turned() => notifyListeners();
}

/// Pages turned like a newspaper's. Taken by its right side and dragged to the left, a
/// page folds back over itself along a line that follows the finger, shows its back,
/// and lifts away to uncover the next one; dragged from the left, the previous page
/// comes back the same way. A tap near the right or left edge turns one page.
class PageFlip extends StatefulWidget {
  const PageFlip({super.key, required this.count, required this.builder, this.controller, this.onTurn, this.back = const Color(0xFFF2EEE4)});

  final int count;
  final IndexedWidgetBuilder builder;
  final PageFlipController? controller;

  /// Called with the new page once a turn is complete.
  final ValueChanged<int>? onTurn;

  /// The colour of a page's back while it is folded over.
  final Color back;

  @override
  State<PageFlip> createState() => _PageFlipState();
}

class _PageFlipState extends State<PageFlip> with SingleTickerProviderStateMixin {
  int _page = 0;

  /// The page being turned while a turn is under way: it lies on top, folded by
  /// [_turn], and the page after it lies beneath.
  int? _turning;

  /// Which corner lifts: the lower one, unless the page was taken by its upper half.
  bool _low = true;

  /// How far the turn has gone: 0 the page lies flat, 1 it has gone over.
  late final AnimationController _turn = AnimationController(vsync: this);

  /// The direction of the drag in progress, decided by its first movement.
  bool? _dragForward;
  double _dragStart = 0;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(PageFlip old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      if (old.controller?._state == this) old.controller!._state = null;
      widget.controller?._state = this;
    }
    // Fewer pages (the paper was laid out again): stay within them.
    if (_page > widget.count - 1) _page = math.max(0, widget.count - 1);
    if (_turning != null && _turning! + 1 > widget.count - 1) _turning = null;
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    _turn.dispose();
    super.dispose();
  }

  bool _canTurn(bool forward) => forward ? _page < widget.count - 1 : _page > 0;

  /// Starts a turn: forward lifts the open page, backward brings the previous one back.
  void _begin(bool forward, {bool low = true}) {
    setState(() {
      _turning = forward ? _page : _page - 1;
      _low = low;
    });
    _turn.value = forward ? 0 : 1;
  }

  /// Lets the page in hand fall: over ([target] 1) or back flat (0).
  Future<void> _settle(double target) async {
    final turning = _turning;
    if (turning == null) return;
    final distance = (target - _turn.value).abs();
    await _turn.animateTo(
      target,
      duration: Duration(milliseconds: (160 + 560 * distance).round()),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || _turning != turning) return;
    final before = _page;
    setState(() {
      _turning = null;
      _page = target == 1 ? turning + 1 : turning;
    });
    if (_page != before) {
      HapticFeedback.selectionClick();
      widget.onTurn?.call(_page);
      widget.controller?._turned();
    }
  }

  Future<void> _turnOne({required bool forward}) async {
    if (_turning != null || !_canTurn(forward)) return;
    _begin(forward);
    await _settle(forward ? 1 : 0);
  }

  void _dragUpdate(DragUpdateDetails d) {
    final dx = d.localPosition.dx - _dragStart;
    if (_dragForward == null) {
      if (_turning != null || dx == 0) return;
      final forward = dx < 0;
      if (!_canTurn(forward)) return;
      _dragForward = forward;
      _begin(forward, low: d.localPosition.dy > _size.height * 0.4);
    }
    // The fold follows the finger: a whole width of drag takes the page most of the way.
    final w = math.max(1.0, _size.width * 1.25);
    _turn.value = (_dragForward! ? -dx / w : 1 - dx / w).clamp(0.0, 1.0);
  }

  void _dragEnd(DragEndDetails d) {
    final forward = _dragForward;
    _dragForward = null;
    if (forward == null) return;
    final v = d.primaryVelocity ?? 0, p = _turn.value;
    final over = forward ? (v < -350 || (v <= 350 && p > 0.22)) : !(v > 350 || (v >= -350 && p < 0.78));
    _settle(over ? 1 : 0);
  }

  Widget _sheet(int i, {CustomClipper<Path>? clipper}) => KeyedSubtree(
    key: ValueKey(i),
    child: ClipPath(
      clipper: clipper,
      clipBehavior: clipper == null ? Clip.none : Clip.antiAlias,
      child: RepaintBoundary(child: widget.builder(context, i)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (widget.count == 0) return const SizedBox.expand();
    final turning = _turning;
    return LayoutBuilder(
      builder: (context, box) {
        _size = box.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => _dragStart = d.localPosition.dx,
          onHorizontalDragUpdate: _dragUpdate,
          onHorizontalDragEnd: _dragEnd,
          onHorizontalDragCancel: () => _dragEnd(DragEndDetails()),
          onTapUp: (d) {
            final x = d.localPosition.dx / _size.width;
            if (x > 0.7) _turnOne(forward: true);
            if (x < 0.3) _turnOne(forward: false);
          },
          child: Stack(
            fit: StackFit.expand,
            children: turning == null
                ? [_sheet(_page)]
                : [
                    _sheet(turning + 1),
                    IgnorePointer(child: CustomPaint(painter: _Uncovered(_turn, _low))),
                    _sheet(turning, clipper: _Kept(_turn, _low)),
                    IgnorePointer(child: CustomPaint(painter: _Flap(_turn, _low, widget.back))),
                  ],
          ),
        );
      },
    );
  }
}

/// Where a page is folded at turn [p]: the corner by the right edge (lower or upper)
/// has been carried to [tip]; the fold is the line halfway between them, at right
/// angles to the way the corner travelled. The corner rises a little on the way, as
/// paper does.
class _Fold {
  _Fold(Size size, double p, bool low) : corner = Offset(size.width, low ? size.height : 0) {
    final lift = size.height * 0.1 * math.sin(math.pi * p) * (low ? -1 : 1);
    tip = Offset(size.width * (1 - 2 * p), corner.dy + lift);
    middle = (corner + tip) / 2;
    final d = corner - tip;
    depth = d.distance / 2;
    normal = d.distance == 0 ? const Offset(1, 0) : d / d.distance;
    sheet = [Offset.zero, Offset(size.width, 0), Offset(size.width, size.height), Offset(0, size.height)];
  }

  final Offset corner;
  late final Offset tip;
  late final Offset middle;

  /// Unit vector from the fold towards the corner's side.
  late final Offset normal;

  /// Distance from the fold to the corner (and to the corner's folded position).
  late final double depth;
  late final List<Offset> sheet;

  double side(Offset x) => (x.dx - middle.dx) * normal.dx + (x.dy - middle.dy) * normal.dy;

  /// The part of the sheet on one side of the fold: still lying flat, or lifted.
  List<Offset> part({required bool lifted}) {
    final out = <Offset>[];
    double s(Offset x) => lifted ? side(x) : -side(x);
    for (var i = 0; i < sheet.length; i++) {
      final a = sheet[i], b = sheet[(i + 1) % sheet.length];
      final sa = s(a), sb = s(b);
      if (sa >= 0) out.add(a);
      if ((sa >= 0) != (sb >= 0)) out.add(Offset.lerp(a, b, sa / (sa - sb))!);
    }
    return out;
  }

  Offset reflect(Offset x) => x - normal * (2 * side(x));

  static Path path(List<Offset> points) => points.length < 3 ? Path() : (Path()..addPolygon(points, true));
}

/// The part of the turning page still lying flat.
class _Kept extends CustomClipper<Path> {
  _Kept(this.turn, this.low) : super(reclip: turn);
  final Animation<double> turn;
  final bool low;

  @override
  Path getClip(Size size) {
    final p = turn.value;
    if (p <= 0) return Path()..addRect(Offset.zero & size);
    if (p >= 1) return Path();
    return _Fold.path(_Fold(size, p, low).part(lifted: false));
  }

  @override
  bool shouldReclip(_Kept old) => old.turn != turn || old.low != low;
}

/// The page beneath where it is uncovered: darker close to the fold, where the lifted
/// paper still shades it.
class _Uncovered extends CustomPainter {
  _Uncovered(this.turn, this.low) : super(repaint: turn);
  final Animation<double> turn;
  final bool low;

  @override
  void paint(Canvas canvas, Size size) {
    final p = turn.value;
    if (p <= 0 || p >= 1) return;
    final f = _Fold(size, p, low);
    final reach = math.min(60.0, f.depth * 0.6) + 8;
    final strength = 0.3 * math.sin(math.pi * p).clamp(0.25, 1.0);
    canvas.drawPath(_Fold.path(f.part(lifted: true)), Paint()..shader = _along(f.middle, f.normal * reach, [Color.fromRGBO(23, 21, 15, strength), const Color(0x0017150F)], const [0, 1]));
  }

  @override
  bool shouldRepaint(_Uncovered old) => old.turn != turn || old.low != low;
}

/// The lifted part of the page, folded back over itself: its back, curving away from
/// the fold, and the shadow it casts on the page below.
class _Flap extends CustomPainter {
  _Flap(this.turn, this.low, this.back) : super(repaint: turn);
  final Animation<double> turn;
  final bool low;
  final Color back;

  @override
  void paint(Canvas canvas, Size size) {
    final p = turn.value;
    if (p <= 0 || p >= 1) return;
    final f = _Fold(size, p, low);
    final flap = _Fold.path([for (final x in f.part(lifted: true)) f.reflect(x)]);
    // The shadow it casts, a little away from the fold.
    canvas
      ..save()
      ..clipPath(_Fold.path(f.part(lifted: false)))
      ..drawPath(
        flap.shift(-f.normal * 3),
        Paint()
          ..color = const Color(0x3817150F)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      )
      ..restore()
      ..drawPath(flap, Paint()..color = back)
      // The back of the paper curves: shaded at the fold, a sheen, darker at the edge.
      ..drawPath(flap, Paint()..shader = _along(f.middle, -f.normal * f.depth, const [Color(0x2617150F), Color(0x00FFFFFF), Color(0x40FFFFFF), Color(0x1417150F)], const [0, 0.18, 0.5, 1]))
      ..drawPath(
        flap,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = const Color(0x2417150F),
      );
  }

  @override
  bool shouldRepaint(_Flap old) => old.turn != turn || old.low != low || old.back != back;
}

/// A linear gradient from [from] along [span].
Shader _along(Offset from, Offset span, List<Color> colors, List<double> stops) {
  final length = math.max(1.0, span.distance);
  final unit = span / length;
  final angle = math.atan2(unit.dy, unit.dx);
  return LinearGradient(colors: colors, stops: stops, transform: GradientRotation(angle)).createShader(Rect.fromCenter(center: from + span / 2, width: length, height: length));
}
