import 'package:flutter/rendering.dart';

/// Chess pieces drawn in ink, the same on screen, on paper and on every system (type
/// faces disagree on the chess glyphs, and some turn the pawn into an emoji). White
/// pieces are paper outlined in ink, black ones are ink with paper details.
abstract final class ChessPieces {
  static const _ink = Color(0xFF17150F), _paper = Color(0xFFFBFAF6);

  /// Paints [piece] (`K Q R B N P` white, lower case black) inside [box].
  static void paint(Canvas canvas, Rect box, String piece, {Color ink = _ink, Color paper = _paper}) {
    if (piece.isEmpty) return;
    final white = piece == piece.toUpperCase();
    final k = box.shortestSide / 100;
    final origin = Offset(box.center.dx - 50 * k, box.center.dy - 50 * k);
    Offset p(double x, double y) => origin + Offset(x * k, y * k);
    final fill = Paint()..color = white ? paper : ink;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2 * k
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final detail = Paint()
      ..color = white ? ink : paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * k
      ..strokeCap = StrokeCap.round;
    void shape(Path path) => canvas
      ..drawPath(path, fill)
      ..drawPath(path, line);
    Path poly(List<(double, double)> pts) {
      final path = Path()..moveTo(p(pts.first.$1, pts.first.$2).dx, p(pts.first.$1, pts.first.$2).dy);
      for (final (x, y) in pts.skip(1)) {
        path.lineTo(p(x, y).dx, p(x, y).dy);
      }
      return path..close();
    }

    // The common base.
    shape(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(22, 80), p(78, 92)), Radius.circular(3 * k))));

    switch (piece.toUpperCase()) {
      case 'P':
        shape(Path()
          ..moveTo(p(36, 80).dx, p(36, 80).dy)
          ..cubicTo(p(36, 64).dx, p(36, 64).dy, p(44, 56).dx, p(44, 56).dy, p(44, 46).dx, p(44, 46).dy)
          ..lineTo(p(56, 46).dx, p(56, 46).dy)
          ..cubicTo(p(56, 56).dx, p(56, 56).dy, p(64, 64).dx, p(64, 64).dy, p(64, 80).dx, p(64, 80).dy)
          ..close());
        shape(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(38, 42), p(62, 48)), Radius.circular(2 * k))));
        shape(Path()..addOval(Rect.fromCircle(center: p(50, 30), radius: 12 * k)));
      case 'R':
        shape(poly(const [(32, 80), (35, 44), (65, 44), (68, 80)]));
        shape(poly(const [(28, 44), (28, 18), (37, 18), (37, 26), (45, 26), (45, 18), (55, 18), (55, 26), (63, 26), (63, 18), (72, 18), (72, 44)]));
        canvas.drawLine(p(35, 56), p(65, 56), detail);
      case 'B':
        shape(Path()
          ..moveTo(p(34, 80).dx, p(34, 80).dy)
          ..cubicTo(p(38, 74).dx, p(38, 74).dy, p(42, 72).dx, p(42, 72).dy, p(42, 66).dx, p(42, 66).dy)
          ..lineTo(p(58, 66).dx, p(58, 66).dy)
          ..cubicTo(p(58, 72).dx, p(58, 72).dy, p(62, 74).dx, p(62, 74).dy, p(66, 80).dx, p(66, 80).dy)
          ..close());
        shape(Path()
          ..moveTo(p(50, 14).dx, p(50, 14).dy)
          ..cubicTo(p(68, 30).dx, p(68, 30).dy, p(66, 52).dx, p(66, 52).dy, p(60, 64).dx, p(60, 64).dy)
          ..lineTo(p(40, 64).dx, p(40, 64).dy)
          ..cubicTo(p(34, 52).dx, p(34, 52).dy, p(32, 30).dx, p(32, 30).dy, p(50, 14).dx, p(50, 14).dy)
          ..close());
        shape(Path()..addOval(Rect.fromCircle(center: p(50, 10), radius: 5 * k)));
        canvas.drawLine(p(56, 30), p(46, 44), detail);
      case 'N':
        shape(poly(const [(30, 80), (32, 62), (44, 50), (36, 48), (28, 54), (20, 50), (22, 42), (38, 24), (44, 14), (50, 22), (62, 26), (72, 42), (74, 60), (70, 80)]));
        canvas
          ..drawCircle(p(44, 32), 3.2 * k, Paint()..color = white ? ink : paper)
          ..drawLine(p(62, 36), p(64, 66), detail);
      case 'Q':
        shape(poly(const [(30, 80), (34, 70), (66, 70), (70, 80)]));
        shape(poly(const [(34, 70), (22, 30), (38, 50), (50, 20), (62, 50), (78, 30), (66, 70)]));
        for (final (x, y) in const [(22.0, 26.0), (50.0, 15.0), (78.0, 26.0), (36.0, 40.0), (64.0, 40.0)]) {
          shape(Path()..addOval(Rect.fromCircle(center: p(x, y), radius: 4.5 * k)));
        }
        canvas.drawLine(p(36, 62), p(64, 62), detail);
      case 'K':
        shape(poly(const [(30, 80), (34, 70), (66, 70), (70, 80)]));
        shape(Path()
          ..moveTo(p(34, 70).dx, p(34, 70).dy)
          ..cubicTo(p(18, 52).dx, p(18, 52).dy, p(26, 30).dx, p(26, 30).dy, p(42, 40).dx, p(42, 40).dy)
          ..lineTo(p(50, 30).dx, p(50, 30).dy)
          ..lineTo(p(58, 40).dx, p(58, 40).dy)
          ..cubicTo(p(74, 30).dx, p(74, 30).dy, p(82, 52).dx, p(82, 52).dy, p(66, 70).dx, p(66, 70).dy)
          ..close());
        // The cross.
        shape(poly(const [(47, 30), (47, 20), (41, 20), (41, 14), (47, 14), (47, 6), (53, 6), (53, 14), (59, 14), (59, 20), (53, 20), (53, 30)]));
        canvas.drawLine(p(36, 62), p(64, 62), detail);
    }
  }
}

/// One piece as a widget.
class ChessPiecePainter extends CustomPainter {
  ChessPiecePainter(this.piece);
  final String piece;

  @override
  void paint(Canvas canvas, Size size) => ChessPieces.paint(canvas, Offset.zero & size, piece);

  @override
  bool shouldRepaint(ChessPiecePainter old) => old.piece != piece;
}
