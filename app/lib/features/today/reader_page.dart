import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/template.dart';
import '../../state/extras_state.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/settings_state.dart';
import '../edition/edition_screen.dart';
import '../edition/edition_view.dart';

/// Today's page on the phone, for a look before printing: the page, edit, print.
/// Pops `true` when the user asks to print.
class ReaderPage extends ConsumerWidget {
  const ReaderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: 48,
            child: Row(children: [
              IconButton(onPressed: () => Navigator.of(context).pop(), icon: Icon(Icons.arrow_back_rounded, color: p.ink), tooltip: MaterialLocalizations.of(context).backButtonTooltip),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).push(CupertinoSheetRoute<void>(showDragHandle: true, scrollableBuilder: (_, _) => const EditionScreen())),
                child: Text(l.editHere),
              ),
              const SizedBox(width: 8),
            ]),
          ),
          const Expanded(child: Padding(padding: EdgeInsets.fromLTRB(14, 0, 14, 0), child: TodayPage(bottomPadding: 120))),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(58)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.printThePaper),
          ),
        ),
      ),
    );
  }
}

/// Today's page as it will print, in the chosen template; scrolls. Shared by the reader
/// and by the desktop home, where it sits beside the paper.
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key, this.bottomPadding = 24});
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(editionDataProvider).value;
    final settings = ref.watch(editionSettingsProvider);
    final blocks = pageBlocks(ref.watch(editionLayoutProvider), ref.watch(catalogueProvider));
    if (data == null) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    return EditionPage(
      data: data,
      strings: ReceiptStrings.of(settings.receiptLanguage),
      blocks: blocks,
      bottomPadding: bottomPadding,
      template: Templates.byId(ref.watch(extrasProvider).receiptStyle),
    );
  }
}
