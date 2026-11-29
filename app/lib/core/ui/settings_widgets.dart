import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'widgets.dart';

/// Opens [child] as a sheet over the current page (the page behind steps back).
Future<T?> showSheet<T>(BuildContext context, Widget child) =>
    Navigator.of(context).push<T>(CupertinoSheetRoute<T>(showDragHandle: true, scrollableBuilder: (_, controller) => _SheetScaffold(controller: controller, child: child)));

class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({required this.controller, required this.child});
  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
        color: ChroniclesTheme.of(context).paper,
        child: PrimaryScrollController(controller: controller, child: SafeArea(top: false, child: child)),
      );
}

/// A titled group of rows on a rounded card.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children, this.footer});
  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Kicker(title)),
        Container(
          decoration: BoxDecoration(color: p.tint.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Padding(padding: const EdgeInsets.only(left: 16), child: Container(height: 1, color: p.ruleSoft.withValues(alpha: 0.6))),
              children[i],
            ],
          ]),
        ),
        if (footer != null)
          Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), child: Text(footer!, style: TextStyles.body(p, size: 12.5, color: p.inkSoft))),
      ]),
    );
  }
}

/// Label on the left, value on the right, chevron when it opens something.
class SettingsRow extends StatelessWidget {
  const SettingsRow({super.key, required this.label, this.value, this.trailing, this.onTap, this.comingSoon = false, this.destructive = false});
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool comingSoon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final enabled = onTap != null && !comingSoon;
    return Semantics(
      button: enabled,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 210),
                child: Text(label,
                    style: TextStyles.body(p, size: 15.5, color: destructive ? p.crimson : (comingSoon ? p.inkSoft : p.ink)).copyWith(fontWeight: FontWeight.w500)),
              ),
              const SizedBox(width: 12),
              // Values sit flush right, before the chevron.
              Expanded(
                child: comingSoon
                    ? const Align(alignment: Alignment.centerRight, child: ComingSoonTag())
                    : Text(value ?? '', textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.body(p, size: 15, color: p.inkSoft)),
              ),
              ?trailing,
              if (enabled && trailing == null && !destructive) ...[
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 20, color: p.inkSoft.withValues(alpha: 0.7)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// Sheet with a single text field; returns the new text on save.
class TextEditSheet extends StatefulWidget {
  const TextEditSheet({super.key, required this.title, required this.initial, this.hint});
  final String title;
  final String initial;
  final String? hint;

  @override
  State<TextEditSheet> createState() => _TextEditSheetState();
}

class _TextEditSheetState extends State<TextEditSheet> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(title: widget.title, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        TextField(
          controller: _c,
          autofocus: true,
          cursorColor: p.crimson,
          style: TextStyles.body(p, size: 17),
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: true,
            fillColor: p.tint.withValues(alpha: 0.6),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
          onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => Navigator.of(context).pop(_c.text.trim()), child: Text(l.save)),
      ]),
    );
  }
}

/// Sheet listing choices; returns the picked value.
class ChoiceSheet<T> extends StatelessWidget {
  const ChoiceSheet({super.key, required this.title, required this.choices, required this.selected});
  final String title;
  final List<(T, String)> choices;
  final T selected;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(title: title, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        SettingsGroup(title: '', children: [
          for (final (value, label) in choices)
            SettingsRow(
              label: label,
              onTap: () => Navigator.of(context).pop(value),
              trailing: value == selected ? Icon(Icons.check_rounded, color: p.cobalt, size: 20) : const SizedBox(width: 20),
            ),
        ]),
      ]),
    );
  }
}
