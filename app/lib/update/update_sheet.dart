import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/theme.dart';
import '../core/ui/widgets.dart';
import '../l10n/app_localizations.dart';
import '../state/sources_state.dart';
import 'app_update.dart';

/// The latest published version, or null when it cannot be known (offline, GitHub
/// unreachable). Asked once per run.
final latestReleaseProvider = FutureProvider<Release?>((ref) async {
  try {
    return await latestRelease(ref.read(httpClientProvider));
  } on Object {
    return null;
  }
});

/// The version in use, what is new, and one button to update.
class UpdateSheet extends ConsumerStatefulWidget {
  const UpdateSheet({super.key});

  @override
  ConsumerState<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends ConsumerState<UpdateSheet> {
  double? _progress;
  String? _error;

  Future<void> _update(Release release) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      await installUpdate(ref.read(httpClientProvider), release, onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      });
      // Android: the installer is open; the app is replaced when it is confirmed.
      if (mounted) setState(() => _progress = 1);
    } on Object {
      if (mounted) {
        setState(() {
          _progress = null;
          _error = defaultTargetPlatform == TargetPlatform.android ? l.updateAllowInstalls : l.updateFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final latest = ref.watch(latestReleaseProvider);
    final body = TextStyles.body(p, size: 15, color: p.inkSoft).copyWith(height: 1.45);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(title: l.updates, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 12),
        Text(l.updateInUse(appVersion), style: TextStyles.body(p, size: 15)),
        const SizedBox(height: 14),
        ...switch (latest) {
          AsyncData(value: final r?) when r.isNewer => [
              Text(l.updateAvailable(r.version), style: TextStyles.headline(p, size: 24)),
              if (r.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(child: Text(r.notes, style: body)),
                ),
              ],
              const SizedBox(height: 18),
              if (r.download == null)
                Text(l.updateIphone, style: body)
              else if (_progress != null) ...[
                LinearProgressIndicator(value: _progress, color: p.crimson, backgroundColor: p.ruleSoft),
                const SizedBox(height: 8),
                Text(_progress! >= 1 ? l.updateInstalling : l.updateDownloading, style: body),
              ] else
                FilledButton(
                  key: const ValueKey('update-now'),
                  style: FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54)),
                  onPressed: () => _update(r),
                  child: Text(l.updateNow),
                ),
              if (_progress == null && r.download != null)
                TextButton(onPressed: () => Navigator.of(context).pop(), style: TextButton.styleFrom(foregroundColor: p.inkSoft), child: Text(l.updateLater)),
              if (_error != null) ...[const SizedBox(height: 10), Text(_error!, style: body.copyWith(color: p.crimson))],
            ],
          AsyncData(value: _?) => [Text(l.updateLatest, style: body)],
          AsyncData() || AsyncError() => [Text(l.updateUnknown, style: body)],
          _ => [const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))],
        },
      ]),
    );
  }
}
