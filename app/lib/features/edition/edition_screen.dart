import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/edition_state.dart';

/// The edition editor, flat (2D): reorder by long press, toggle with the checkbox.
/// Reads and writes only [editionLayoutProvider]; knows nothing about sources or printing.
class EditionScreen extends ConsumerWidget {
  const EditionScreen({super.key});

  static const _fixed = {'masthead', 'footer'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final layout = ref.watch(editionLayoutProvider);
    final catalogue = ref.watch(catalogueProvider);
    final notifier = ref.read(editionLayoutProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            PageTitle(
              l.edition,
              folioLeft: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.chevron_left, color: p.ink, size: 18),
                label: Text(l.tabToday.toUpperCase(), style: TextStyles.kicker(p, color: p.ink)),
              ),
              folioRight: Text(l.lengthLimit(layout.maxLengthMm).toUpperCase(), style: TextStyles.kicker(p)),
            ),
            const SizedBox(height: 16),
            const Rule(),
            Expanded(
              child: ReorderableListView.builder(
                buildDefaultDragHandles: false,
                itemCount: layout.slots.length,
                onReorderItem: notifier.move,
                itemBuilder: (context, i) {
                  final slot = layout.slots[i];
                  final def = catalogue[slot.blockId];
                  final available = def?.isAvailable ?? false;
                  final fixed = _fixed.contains(slot.blockId);
                  return ReorderableDelayedDragStartListener(
                    key: ValueKey(slot.blockId),
                    index: i,
                    enabled: !fixed,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ruleSoft))),
                      child: Row(children: [
                        Expanded(
                          child: Text(l.blockName(slot.blockId),
                              style: TextStyles.body(p, color: available && slot.enabled ? p.ink : p.inkSoft).copyWith(fontWeight: FontWeight.w600)),
                        ),
                        if (!available)
                          const ComingSoonTag()
                        else if (fixed)
                          Icon(Icons.lock_outline, size: 16, color: p.inkSoft, semanticLabel: l.fixedBlock)
                        else
                          _SquareCheck(
                            key: ValueKey('toggle-${slot.blockId}'),
                            value: slot.enabled,
                            label: l.blockName(slot.blockId),
                            onChanged: () => notifier.toggle(slot.blockId),
                          ),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SquareCheck extends StatelessWidget {
  const _SquareCheck({super.key, required this.value, required this.onChanged, required this.label});
  final bool value;
  final VoidCallback onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      checked: value,
      label: label,
      child: InkWell(
        onTap: onChanged,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: value ? p.ink : null, border: Border.all(color: p.ink, width: 1.5)),
              child: value ? Icon(Icons.check, size: 16, color: p.paper) : null,
            ),
          ),
        ),
      ),
    );
  }
}
