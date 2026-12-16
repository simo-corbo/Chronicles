import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../features/today/newspaper_page.dart';
import 'address.dart';

/// The newspaper page drawn off screen, at print resolution, cut into A4 pages.
/// [container] gives the page the app's state (data, settings, layout).
Future<List<ui.Image>> renderNewspaperPages(ProviderContainer container, {double pixelRatio = 2.2}) async {
  const width = NewspaperSheet.pageWidth;
  final boundary = RenderRepaintBoundary();
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final renderView = RenderView(
    view: view,
    configuration: const ViewConfiguration(
      logicalConstraints: BoxConstraints(minWidth: width, maxWidth: width, maxHeight: width * 6),
      devicePixelRatio: 1,
    ),
    child: RenderPositionedBox(alignment: Alignment.topLeft, child: boundary),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final build = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: UncontrolledProviderScope(
      container: container,
      child: const MediaQuery(
        data: MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: TextStyle(),
            child: SizedBox(width: width, child: NewspaperSheet()),
          ),
        ),
      ),
    ),
  ).attachToRenderTree(build);
  void frame() {
    build
      ..buildScope(root)
      ..finalizeTree();
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  frame();
  // Pictures decode asynchronously: give them a moment, then draw again.
  await Future<void>.delayed(const Duration(milliseconds: 400));
  frame();
  return slicePages(await boundary.toImage(pixelRatio: pixelRatio));
}

/// A long image cut into A4-proportioned pages; [whole] is consumed. A narrow image
/// (a receipt) is centred on pages of a sensible width.
Future<List<ui.Image>> slicePages(ui.Image whole) async {
  final pageWidth = whole.width < 1200 ? (whole.width * 2.4).round() : whole.width;
  final left = (pageWidth - whole.width) / 2;
  final pageHeight = (pageWidth * 1.4142).floor();
  final pages = <ui.Image>[];
  for (var top = 0; top < whole.height; top += pageHeight) {
    final h = (whole.height - top).clamp(1, pageHeight);
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(const Color(0xFFFBFAF6), BlendMode.src)
      ..drawImageRect(whole, Rect.fromLTWH(0, top.toDouble(), whole.width.toDouble(), h.toDouble()), Rect.fromLTWH(left, 0, whole.width.toDouble(), h.toDouble()), Paint());
    pages.add(await recorder.endRecording().toImage(pageWidth, pageHeight));
  }
  whole.dispose();
  return pages;
}

/// The pages as an A4 PDF, one image per page, edge to edge.
Future<Uint8List> pagesToPdf(List<ui.Image> pages, {String title = 'Chronicles'}) async {
  final doc = pw.Document(title: title, creator: 'Chronicles');
  for (final page in pages) {
    final png = (await page.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain),
      ),
    );
  }
  return doc.save();
}

/// Sends a PDF to a system printer or hands it over as a file. No print dialog where
/// the system allows it: AirPrint and Windows print directly to the chosen printer,
/// Linux through CUPS; Android always shows its own print screen.
Future<void> sendDocument(PrinterAddress address, Uint8List pdf, {required String name}) async {
  switch (address) {
    case PdfFileAddress():
      await Printing.sharePdf(bytes: pdf, filename: '$name.pdf');
    case SystemPrinterAddress(:final url, name: final printer):
      if (!kIsWeb && Platform.isLinux) {
        final file = File('${Directory.systemTemp.path}/$name.pdf');
        await file.writeAsBytes(pdf);
        final result = await Process.run('lp', [
          if (url.isNotEmpty) ...['-d', url],
          '-t',
          name,
          file.path,
        ]);
        if (result.exitCode != 0) throw PrinterException('${result.stderr}');
      } else if (!kIsWeb && Platform.isAndroid || url.isEmpty) {
        await Printing.layoutPdf(name: name, format: PdfPageFormat.a4, onLayout: (_) async => pdf);
      } else {
        final ok = await Printing.directPrintPdf(
          printer: Printer(url: url, name: printer),
          name: name,
          format: PdfPageFormat.a4,
          onLayout: (_) async => pdf,
        );
        if (!ok) throw const PrinterException('refused');
      }
    default:
      throw UnsupportedError('not a page printer');
  }
}

class PrinterException implements Exception {
  const PrinterException(this.message);
  final String message;

  @override
  String toString() => 'PrinterException($message)';
}
