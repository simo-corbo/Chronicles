import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../receipt/edition_data.dart';
import '../receipt/edition_renderer.dart';
import '../receipt/receipt_builder.dart';
import '../receipt/quick_prints.dart';
import '../write/draft.dart';
import 'edition_data_state.dart';
import 'edition_state.dart';
import 'extras_state.dart';
import 'printer_state.dart';
import 'settings_state.dart';

/// Clock, overridable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Today's edition rendered for the selected paper. Re-renders when the layout,
/// the data or the printer change.
final renderedEditionProvider = FutureProvider<RenderedEdition>((ref) async {
  final data = await ref.watch(editionDataProvider.future);
  return renderEdition(
    data: data,
    layout: ref.watch(editionLayoutProvider),
    catalogue: ref.watch(catalogueProvider),
    profile: ref.watch(paperProfileProvider),
    strings: ReceiptStrings.of(ref.watch(editionSettingsProvider).receiptLanguage),
    now: ref.watch(clockProvider)(),
    look: ReceiptStyle.values.byName(switch (ref.watch(extrasProvider).receiptStyle) { 'paper' => 'paper', 'minimal' => 'minimal', _ => 'newspaper' }),
  );
});

/// The game of the day alone, with masthead and footer: what "Stampa" in Giochi prints.
final renderedGameProvider = FutureProvider<RenderedEdition>((ref) async {
  final data = await ref.watch(editionDataProvider.future);
  final catalogue = ref.watch(catalogueProvider);
  return renderEdition(
    data: data,
    layout: EditionLayout(slots: [for (final id in const ['masthead', 'game', 'footer']) BlockSlot(blockId: id, enabled: true)]),
    catalogue: catalogue,
    profile: ref.watch(paperProfileProvider),
    strings: ReceiptStrings.of(ref.watch(editionSettingsProvider).receiptLanguage),
    now: ref.watch(clockProvider)(),
    look: ReceiptStyle.values.byName(switch (ref.watch(extrasProvider).receiptStyle) { 'paper' => 'paper', 'minimal' => 'minimal', _ => 'newspaper' }),
  );
});

/// The quick print being written in Scrivi, as it will come out.
final renderedQuickPrintProvider = FutureProvider<RenderedEdition>((ref) async {
  final settings = ref.watch(editionSettingsProvider);
  return renderQuickPrint(
    draft: ref.watch(writeDraftProvider),
    title: settings.title,
    profile: ref.watch(paperProfileProvider),
    strings: ReceiptStrings.of(settings.receiptLanguage),
    now: ref.watch(clockProvider)(),
  );
});

sealed class PrintStatus {
  const PrintStatus();
}

class PrintIdle extends PrintStatus {
  const PrintIdle();
}

class PrintSending extends PrintStatus {
  const PrintSending(this.progress, {this.remaining});
  final double progress;

  /// Estimated from the pace so far; null until there is enough to measure.
  final Duration? remaining;
}

class PrintDone extends PrintStatus {
  const PrintDone();
}

class PrintStopped extends PrintStatus {
  const PrintStopped();
}

class PrintFailed extends PrintStatus {
  const PrintFailed(this.reason);
  final String reason;
}

final printControllerProvider = NotifierProvider<PrintController, PrintStatus>(PrintController.new);

/// Sends a rendered receipt to the selected printer, with progress and stop.
class PrintController extends Notifier<PrintStatus> {
  var _cancel = false;

  @override
  PrintStatus build() => const PrintIdle();

  bool get busy => state is PrintSending;

  Future<void> print(MonoBitmap bitmap) async {
    final setup = ref.read(printersProvider).current;
    if (busy) return;
    if (setup == null) {
      state = const PrintFailed('no-printer');
      return;
    }
    _cancel = false;
    state = const PrintSending(0);
    final started = DateTime.now();
    final printer = Printer(
      profile: setup.profile,
      protocol: ref.read(protocolRegistryProvider).forProfile(setup.profile),
      transport: ref.read(transportFactoryProvider)(setup.address),
    );
    try {
      await printer.print(PrintJob(bitmap), onProgress: (p) {
        final elapsed = DateTime.now().difference(started);
        state = PrintSending(p, remaining: p < 0.05 ? null : elapsed * ((1 - p) / p));
      }, isCancelled: () => _cancel);
      state = const PrintDone();
    } on PrintCancelled {
      state = const PrintStopped();
    } on Object catch (e) {
      state = PrintFailed(e.runtimeType.toString());
    }
  }

  void stop() => _cancel = true;
  void fail(Object error) => state = PrintFailed(error.runtimeType.toString());
  void reset() => state = const PrintIdle();
}
