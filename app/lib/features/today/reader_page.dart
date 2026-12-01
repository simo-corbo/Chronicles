import 'package:flutter/material.dart';

import 'newspaper_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../l10n/app_localizations.dart';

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
            ]),
          ),
          // The page as on a desk: zoom with two fingers or a double tap.
          const Expanded(child: NewspaperViewer()),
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
