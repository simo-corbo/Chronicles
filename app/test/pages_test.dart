import 'dart:convert';

import 'package:chronicles/printing/document_printer.dart';
import 'package:chronicles/state/edition_data_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('the newspaper page becomes A4 pages and a PDF', (tester) async {
    final container = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(MockClient((_) async => http.Response('', 404))),
      storeProvider.overrideWithValue(MemoryStore()..write(StoreKeys.onboarding, {'done': true})),
    ]);
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await container.read(editionDataProvider.future);
      final pages = await renderNewspaperPages(container, pixelRatio: 1);
      expect(pages, isNotEmpty);
      expect(pages.first.height / pages.first.width, closeTo(1.414, 0.01), reason: 'A4 proportions');
      final pdf = await pagesToPdf(pages);
      expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    });
  });
}
