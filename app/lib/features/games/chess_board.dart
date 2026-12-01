import 'package:flutter/material.dart';

import '../../receipt/blocks.dart' show chessGlyph;

/// A chess board in ink: dark squares as a dot screen, the pieces as type. Squares are
/// indexed a8 = 0 … h1 = 63. [onTap] makes it playable.
class ChessBoardView extends StatelessWidget {
  const ChessBoardView({super.key, required this.squares, this.selected, this.targets = const {}, this.marks = const {}, this.onTap, this.coordinates = false});
  final List<String> squares;
  final int? selected;

  /// Squares the selected piece can reach.
  final Set<int> targets;

  /// Squares of the last move, outlined.
  final Set<int> marks;
  final ValueChanged<int>? onTap;
  final bool coordinates;

  static const _ink = Color(0xFF17150F), _sheet = Color(0xFFFBFAF6), _red = Color(0xFFC8321C);

  static String name(int i) => '${'abcdefgh'[i % 8]}${8 - i ~/ 8}';
  static int index(String square) => (8 - int.parse(square[1])) * 8 + 'abcdefgh'.indexOf(square[0]);

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (context, box) {
          final cell = box.maxWidth / 8;
          return Container(
            decoration: BoxDecoration(border: Border.all(color: _ink, width: 2)),
            child: Column(children: [
              for (var r = 0; r < 8; r++)
                Expanded(
                  child: Row(children: [
                    for (var c = 0; c < 8; c++)
                      Expanded(
                        child: GestureDetector(
                          onTap: onTap == null ? null : () => onTap!(r * 8 + c),
                          behavior: HitTestBehavior.opaque,
                          child: CustomPaint(
                            painter: _Square(dark: (r + c).isOdd, selected: selected == r * 8 + c, mark: marks.contains(r * 8 + c)),
                            child: Stack(alignment: Alignment.center, children: [
                              if (squares[r * 8 + c].isNotEmpty)
                                Text(chessGlyph(squares[r * 8 + c]), style: TextStyle(fontSize: cell * 0.78, height: 1.05, color: _ink)),
                              if (targets.contains(r * 8 + c))
                                Container(
                                  width: cell * (squares[r * 8 + c].isEmpty ? 0.26 : 0.9),
                                  height: cell * (squares[r * 8 + c].isEmpty ? 0.26 : 0.9),
                                  decoration: squares[r * 8 + c].isEmpty
                                      ? const BoxDecoration(color: _red, shape: BoxShape.circle)
                                      : BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _red, width: 2.5)),
                                ),
                              if (coordinates && c == 0)
                                Positioned(left: 2, top: 1, child: Text('${8 - r}', style: TextStyle(fontSize: cell * 0.18, fontWeight: FontWeight.w700, color: _ink.withValues(alpha: 0.6)))),
                              if (coordinates && r == 7)
                                Positioned(right: 2, bottom: 1, child: Text('abcdefgh'[c], style: TextStyle(fontSize: cell * 0.18, fontWeight: FontWeight.w700, color: _ink.withValues(alpha: 0.6)))),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
            ]),
          );
        }),
      );
}

class _Square extends CustomPainter {
  _Square({required this.dark, required this.selected, required this.mark});
  final bool dark;
  final bool selected;
  final bool mark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = selected ? const Color(0xFFF2D7CF) : ChessBoardView._sheet);
    if (dark) {
      final dot = Paint()..color = const Color(0xFF8E8778);
      final pitch = size.width / 7;
      for (var y = pitch / 2; y < size.height; y += pitch) {
        for (var x = pitch / 2 + ((y / pitch).floor().isOdd ? pitch / 2 : 0); x < size.width; x += pitch) {
          canvas.drawCircle(Offset(x, y), pitch * 0.26, dot);
        }
      }
    }
    if (mark) {
      canvas.drawRect(
        (Offset.zero & size).deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = ChessBoardView._red.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_Square old) => old.dark != dark || old.selected != selected || old.mark != mark;
}
