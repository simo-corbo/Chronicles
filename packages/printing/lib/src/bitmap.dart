import 'dart:typed_data';

/// A 1-bit image as thermal printers expect it: rows packed MSB-first, bit set = black dot.
class MonoBitmap {
  MonoBitmap(this.width, this.height)
      : bytesPerRow = (width + 7) >> 3,
        data = Uint8List(((width + 7) >> 3) * height) {
    _checkSize();
  }

  MonoBitmap.fromBytes(this.width, this.height, this.data) : bytesPerRow = (width + 7) >> 3 {
    _checkSize();
    if (data.length != bytesPerRow * height) {
      throw ArgumentError('expected ${bytesPerRow * height} bytes, got ${data.length}');
    }
  }

  final int width;
  final int height;
  final int bytesPerRow;
  final Uint8List data;

  void _checkSize() {
    if (width <= 0 || height < 0) throw ArgumentError('invalid size ${width}x$height');
  }

  bool get(int x, int y) => data[y * bytesPerRow + (x >> 3)] & (0x80 >> (x & 7)) != 0;

  void set(int x, int y, bool black) {
    final i = y * bytesPerRow + (x >> 3);
    final mask = 0x80 >> (x & 7);
    data[i] = black ? data[i] | mask : data[i] & ~mask;
  }

  /// Rows [start, start + count) as a view, without copying.
  Uint8List rows(int start, int count) => Uint8List.sublistView(data, start * bytesPerRow, (start + count) * bytesPerRow);

  /// A copy of this bitmap centred on a wider canvas (e.g. a 48 mm receipt on an 80 mm printer).
  MonoBitmap padToWidth(int target) {
    if (target < width) throw ArgumentError('cannot pad $width to a narrower $target');
    if (target == width) return this;
    final out = MonoBitmap(target, height);
    final offset = (target - width) ~/ 2;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (get(x, y)) out.set(x + offset, y, true);
      }
    }
    return out;
  }
}
