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

/// A section of settings, newspaper style: a thick rule, the section name in capitals,
/// rows separated by hairlines, an optional italic footnote.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children, this.footer, this.number});
  final String title;
  final List<Widget> children;
  final String? footer;

  /// A folio number shown before the title ("01").
  final int? number;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title.isNotEmpty) ...[
          Container(height: 2, color: p.ink),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            if (number != null) ...[
              Text(number!.toString().padLeft(2, '0'), style: TextStyles.kicker(p, size: 11, color: p.crimson)),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(title.toUpperCase(), style: TextStyles.kicker(p, size: 11.5))),
          ]),
          const SizedBox(height: 4),
        ] else
          Container(height: 1, color: p.ruleSoft),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Container(height: 1, color: p.ruleSoft),
          children[i],
        ],
        if (footer != null)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(footer!, style: TextStyles.italic(p, size: 13.5, color: p.inkSoft))),
      ]),
    );
  }
}

/// Label on the left, value on the right (serif italic), a small arrow when it opens
/// something.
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
        highlightColor: p.ink.withValues(alpha: 0.04),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Text(label,
                    style: TextStyles.body(p, size: 16, color: destructive ? p.crimson : (comingSoon ? p.inkSoft : p.ink)).copyWith(fontWeight: FontWeight.w500)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: comingSoon
                    ? const Align(alignment: Alignment.centerRight, child: ComingSoonTag())
                    : Text(value ?? '', textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.italic(p, size: 15.5, color: p.inkSoft)),
              ),
              ?trailing,
              if (enabled && trailing == null && !destructive) ...[
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 17, color: p.ink),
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
