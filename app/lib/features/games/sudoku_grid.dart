import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Draws a 9×9 puzzle as it will look on paper (always ink on white).
class SudokuGrid extends StatelessWidget {
  const SudokuGrid({super.key, required this.puzzle});
  final List<int> puzzle;

  @override
  Widget build(BuildContext context) => AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _GridPainter(puzzle)));
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.puzzle);
  final List<int> puzzle;

  static const ink = Color(0xFF141311);
  static const thin = Color(0xFFA39C8E);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 9;
    for (var i = 1; i < 9; i++) {
      final strong = i % 3 == 0;
      final paint = Paint()
        ..color = strong ? ink : thin
        ..strokeWidth = strong ? 1.5 : 0.5;
      canvas.drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), paint);
      canvas.drawLine(Offset(0, i * cell), Offset(size.width, i * cell), paint);
    }
    canvas.drawRect(Offset.zero & size, Paint()
      ..style = PaintingStyle.stroke
      ..color = ink
      ..strokeWidth = 1.5);
    for (var i = 0; i < 81; i++) {
      if (puzzle[i] == 0) continue;
      final tp = TextPainter(
        text: TextSpan(text: '${puzzle[i]}', style: TextStyle(fontFamily: Fonts.text, fontWeight: FontWeight.w600, fontSize: cell * 0.66, color: ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((i % 9) * cell + (cell - tp.width) / 2, (i ~/ 9) * cell + (cell - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.puzzle != puzzle;
}
