import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../receipt/headline.dart';
import '../../state/extras_state.dart';

String headlineTopicName(AppLocalizations l, String topic) => switch (topic) {
      'countdown' => l.topicCountdown,
      'birthday' => l.topicBirthday,
      'severeWeather' => l.topicSevereWeather,
      'strike' => l.topicStrike,
      'agenda' => l.topicAgenda,
      'weather' => l.topicWeather,
      _ => topic,
    };

/// The order in which the day's headline looks for something to say: dragged into place.
class HeadlineOrderSheet extends ConsumerWidget {
  const HeadlineOrderSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final order = completeTopics(ref.watch(extrasProvider).headlineOrder);
    void move(int from, int to) {
      final list = [...order];
      final t = list.removeAt(from);
      list.insert(to, t);
      ref.read(extrasProvider.notifier).update((e) => e.copyWith(headlineOrder: list));
    }

    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(title: l.headlineOrder, onClose: () => Navigator.of(context).pop()),
          const SizedBox(height: 8),
          Text(l.headlineOrderNote, style: TextStyles.italic(p, size: 14.5, color: p.inkSoft)),
          const SizedBox(height: 8),
        ]),
      ),
      ReorderableListView(
        shrinkWrap: true,
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        onReorderStart: (_) => HapticFeedback.selectionClick(),
        onReorderItem: move,
        children: [
          for (final (i, topic) in order.indexed)
            ListTile(
              key: ValueKey('topic-$topic'),
              leading: Text('${i + 1}', style: TextStyles.kicker(p, size: 13, color: p.crimson)),
              title: Text(headlineTopicName(l, topic), style: TextStyles.body(p, size: 16)),
              trailing: ReorderableDragStartListener(index: i, child: Icon(Icons.drag_indicator_rounded, color: p.inkSoft)),
            ),
        ],
      ),
    ]);
  }
}
