import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/marks.dart';
import '../../state/edition_data_state.dart';
import '../../state/extras_state.dart';
import '../../state/sources_state.dart';
import '../edition/edition_view.dart' show MarkPainter;

/// Calendar names the agenda can show: those of every linked calendar, those seen in
/// today's events, and those that already have a mark.
final calendarNamesProvider = FutureProvider<List<String>>((ref) async {
  final names = <String>{};
  for (final source in await ref.watch(calendarSourcesProvider.future)) {
    try {
      names.addAll([for (final c in await source.calendars()) c.name]);
    } on Object {
      // A source that cannot list its calendars still shows through its events.
    }
  }
  final data = ref.watch(editionDataProvider).value;
  names
    ..addAll([for (final e in [...?data?.events, ...?data?.tomorrowEvents]) ?e.calendar])
    ..addAll(ref.watch(extrasProvider).calendarMarks.keys);
  return names.where((n) => n.trim().isNotEmpty).toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
});

/// A mark for each calendar, printed before its events in the agenda.
class CalendarMarksSheet extends ConsumerWidget {
  const CalendarMarksSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final marks = ref.watch(extrasProvider).calendarMarks;
    final names = ref.watch(calendarNamesProvider);
    void choose(String calendar, CalendarMark? mark) => ref.read(extrasProvider.notifier).update((e) => e.copyWith(calendarMarks: {
          for (final MapEntry(:key, :value) in e.calendarMarks.entries)
            if (key != calendar) key: value,
          if (mark != null) calendar: mark.name,
        }));

    Widget swatch(String calendar, CalendarMark? mark) {
      final selected = CalendarMark.byName(marks[calendar]) == mark;
      return Semantics(
        button: true,
        selected: selected,
        label: mark?.name ?? l.none,
        child: GestureDetector(
          key: ValueKey('mark-$calendar-${mark?.name ?? 'none'}'),
          onTap: () => choose(calendar, mark),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? p.tint : null,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: selected ? p.ink : p.ruleSoft, width: selected ? 1.6 : 1),
            ),
            child: mark == null
                ? Text('–', style: TextStyles.body(p, size: 15, color: p.inkSoft))
                : CustomPaint(size: const Size(14, 14), painter: MarkPainter(mark, color: p.ink)),
          ),
        ),
      );
    }

    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.calendarMarks, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 8),
        Text(l.calendarMarksNote, style: TextStyles.italic(p, size: 14.5, color: p.inkSoft)),
        const SizedBox(height: 16),
        ...switch (names) {
          AsyncData(value: final list) when list.isEmpty => [Text(l.calendarMarksNone, style: TextStyles.body(p, size: 15, color: p.inkSoft))],
          AsyncData(value: final list) => [
              for (final calendar in list) ...[
                Text(calendar, style: TextStyles.body(p, size: 16).copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [swatch(calendar, null), for (final m in CalendarMark.values) swatch(calendar, m)]),
                const SizedBox(height: 18),
              ],
            ],
          _ => [const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))],
        },
      ],
    );
  }
}
