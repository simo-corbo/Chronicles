import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Debug-only: `--dart-define=CHRONICLES_SNAPSHOT=<seconds>` saves a PNG of the app's
/// own window after that many seconds, in the app's temporary folder (printed as
/// `SNAPSHOT: <path>`). For desktop screenshots without screen-recording rights.
const snapshotAfter = int.fromEnvironment('CHRONICLES_SNAPSHOT');

class DebugSnapshot extends StatefulWidget {
  const DebugSnapshot({super.key, required this.child});
  final Widget child;

  @override
  State<DebugSnapshot> createState() => _DebugSnapshotState();
}

class _DebugSnapshotState extends State<DebugSnapshot> {
  final _boundary = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (kDebugMode && snapshotAfter > 0) Timer(const Duration(seconds: snapshotAfter), _save);
  }

  Future<void> _save() async {
    final box = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (box == null) return;
    final image = await box.toImage(pixelRatio: View.of(context).devicePixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('${Directory.systemTemp.path}/chronicles-snapshot.png');
    await file.writeAsBytes(png!.buffer.asUint8List());
    debugPrint('SNAPSHOT: ${file.path}');
  }

  @override
  Widget build(BuildContext context) =>
      kDebugMode && snapshotAfter > 0 ? RepaintBoundary(key: _boundary, child: widget.child) : widget.child;
}
