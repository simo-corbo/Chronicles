import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_games/chronicles_games.dart';
import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../receipt/edition_data.dart';
import '../receipt/edition_renderer.dart';
import '../receipt/template.dart';
import '../receipt/quick_prints.dart';
import '../write/draft.dart';
import 'edition_data_state.dart';
import 'edition_state.dart';
import 'extras_state.dart';
import 'games_state.dart';
import 'printer_state.dart';
import 'settings_state.dart';

/// Clock, overridable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Today's edition rendered for the selected paper. Re-renders when the layout,
/// the data or the printer change.
final renderedEditionProvider = FutureProvider<RenderedEdition>((ref) async {
  final data = await ref.watch(editionDataProvider.future);
  final layout = ref.watch(editionLayoutProvider);
  return renderEdition(
    data: data,
    // The short paper: half the length, every block at its most compact that fits.
    layout: ref.watch(extrasProvider.select((e) => e.printShort)) ? EditionLayout(slots: layout.slots, maxLengthMm: shortLengthMm(layout.maxLengthMm)) : layout,
    catalogue: ref.watch(catalogueProvider),
    profile: ref.watch(paperProfileProvider),
    strings: ReceiptStrings.of(ref.watch(editionSettingsProvider).receiptLanguage),
    now: ref.watch(clockProvider)(),
    template: Templates.byId(ref.watch(extrasProvider).receiptStyle),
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
    template: Templates.byId(ref.watch(extrasProvider).receiptStyle),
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

/// One game alone (`sudoku`, `wordsearch`, `maze`, `chess`, `riddle`), with its
/// masthead: what "Stampa" prints from the game's page.
final renderedSingleGameProvider = FutureProvider.family<RenderedEdition, String>((ref, game) async {
  final settings = ref.watch(editionSettingsProvider);
  final extras = ref.watch(extrasProvider);
  final day = ref.watch(todayProvider);
  final source = RiddleSource.values.byName(const {'riddles', 'quiz', 'mixed'}.contains(extras.riddleSource) ? extras.riddleSource : 'mixed');
  final data = EditionData(
    date: day,
    title: settings.title,
    sudoku: game == 'sudoku' ? ref.watch(dailySudokuProvider) : null,
    previousSudoku: game == 'sudoku' ? ref.watch(previousSudokuProvider) : null,
    wordSearch: game == 'wordsearch' ? ref.watch(dailyWordSearchProvider) : null,
    maze: game == 'maze' ? ref.watch(dailyMazeProvider) : null,
    chess: game == 'chess' ? ref.watch(dailyChessProvider) : null,
    previousChess: game == 'chess' ? ref.watch(previousChessProvider) : null,
    riddle: game == 'riddle' ? Riddles.forDay(day, language: settings.receiptLanguage, source: source) : null,
    previousRiddle: game == 'riddle' ? Riddles.forDay(day.subtract(Duration(days: day.weekday == DateTime.monday ? 3 : 1)), language: settings.receiptLanguage, source: source) : null,
  );
  return renderEdition(
    data: data,
    layout: EditionLayout(slots: [for (final id in ['masthead', if (game == 'riddle') 'riddle' else 'game']) BlockSlot(blockId: id, enabled: true)]),
    catalogue: ref.watch(catalogueProvider),
    profile: ref.watch(paperProfileProvider),
    strings: ReceiptStrings.of(settings.receiptLanguage),
    now: ref.watch(clockProvider)(),
    template: Templates.byId(extras.receiptStyle),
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

  /// Prints [bitmap] [copies] times in a row, with one progress for all.
  Future<void> print(MonoBitmap bitmap, {int copies = 1}) async {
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
      for (var copy = 0; copy < copies; copy++) {
        await printer.print(PrintJob(bitmap), onProgress: (one) {
          final p = (copy + one) / copies;
          final elapsed = DateTime.now().difference(started);
          state = PrintSending(p, remaining: p < 0.05 ? null : elapsed * ((1 - p) / p));
        }, isCancelled: () => _cancel);
      }
      state = const PrintDone();
    } on PrintCancelled {
      state = const PrintStopped();
    } on Object catch (e) {
      state = PrintFailed(e.runtimeType.toString());
    }
  }

  /// A page job (office printer, PDF): [job] reports its own progress.
  Future<void> printPages(Future<void> Function(void Function(double) progress) job) async {
    if (busy) return;
    state = const PrintSending(0);
    try {
      await job((p) => state = PrintSending(p.clamp(0, 1)));
      state = const PrintDone();
    } on Object catch (e) {
      state = PrintFailed(e.runtimeType.toString());
    }
  }

  void stop() => _cancel = true;
  void fail(Object error) => state = PrintFailed(error.runtimeType.toString());
  void reset() => state = const PrintIdle();
}

/// The short paper's length: half the usual maximum, never under 12 cm.
int shortLengthMm(int maxLengthMm) => maxLengthMm <= 120 ? maxLengthMm : (maxLengthMm ~/ 2).clamp(120, maxLengthMm);
