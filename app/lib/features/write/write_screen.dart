import 'package:flutter/material.dart';

import '../../core/modules.dart';
import '../../core/paper/paper_sheet.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/names.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';

/// On-demand prints. Each type is a module; unavailable ones are listed as coming soon.
class WriteScreen extends StatefulWidget {
  const WriteScreen({super.key});

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  AppModule _selected = Modules.note;
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final types = Modules.ofKind(ModuleKind.print).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      children: [
        PageTitle(l.write),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.rule))),
          child: Wrap(spacing: 18, children: [
            for (final t in types)
              InkWell(
                onTap: t.isAvailable ? () => setState(() => _selected = t) : null,
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t == _selected ? p.cobalt : Colors.transparent, width: 3))),
                  child: Text(l.moduleName(t.id).toUpperCase(),
                      style: TextStyles.kicker(p, size: 12, color: !t.isAvailable ? p.ruleSoft : (t == _selected ? p.ink : p.inkSoft))),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        PaperSheet(
          lift: 0.25,
          color: p.paper,
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _text,
            maxLines: 8,
            minLines: 5,
            style: TextStyles.body(p),
            decoration: InputDecoration.collapsed(hintText: l.moduleName(_selected.id), hintStyle: TextStyles.body(p, color: p.inkSoft)),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: () {}, child: Text(l.print.toUpperCase())),
      ],
    );
  }
}
