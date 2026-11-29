import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accounts/accounts.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../state/accounts_state.dart';
import '../../state/edition_state.dart';

/// Signs in to [kind], reporting failures in a snackbar. Cancelling says nothing.
Future<LinkedAccount?> linkAccount(BuildContext context, WidgetRef ref, AccountKind kind) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final account = await ref.read(accountsProvider.notifier).link(kind);
    HapticFeedback.mediumImpact();
    // First account: the mail block comes on with it.
    final layout = ref.read(editionLayoutProvider);
    if (layout.slots.any((s) => s.blockId == Blocks.mail.id && !s.enabled)) ref.read(editionLayoutProvider.notifier).toggle(Blocks.mail.id);
    return account;
  } on OAuthException catch (e) {
    if (e.code != 'cancelled') messenger?.showSnackBar(SnackBar(content: Text(l.accountError(e.code))));
  } on Object catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l.accountError(e.runtimeType.toString()))));
  }
  return null;
}

/// One row per account in settings: link, linked address, or sign in again.
class AccountRow extends ConsumerWidget {
  const AccountRow(this.kind, {super.key});
  final AccountKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final configured = ref.watch(accountConfigProvider(kind)) != null;
    final account = ref.watch(accountsProvider)[kind];
    if (!configured) return SettingsRow(label: kind.label, comingSoon: true);
    return SettingsRow(
      label: kind.label,
      value: account == null ? l.accountLink : (account.needsSignIn ? l.accountRelink : account.email),
      onTap: () => account == null ? linkAccount(context, ref, kind) : showSheet<void>(context, AccountSheet(kind)),
    );
  }
}

class AccountSheet extends ConsumerWidget {
  const AccountSheet(this.kind, {super.key});
  final AccountKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final account = ref.watch(accountsProvider)[kind];
    final mailOn = ref.watch(editionLayoutProvider).slots.any((s) => s.blockId == Blocks.mail.id && s.enabled);
    if (account == null) return const SizedBox.shrink();
    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: kind.label, overline: account.email, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        if (account.needsSignIn)
          SettingsGroup(title: '', footer: l.accountExpiredNote, children: [
            SettingsRow(label: l.accountSignInAgain, onTap: () => linkAccount(context, ref, kind)),
          ]),
        SettingsGroup(title: '', children: [
          SettingsRow(label: l.accountCalendar, value: l.accountCalendarValue),
          SettingsRow(
            label: l.accountMail,
            trailing: Switch.adaptive(
              value: mailOn,
              activeTrackColor: p.cobalt,
              onChanged: (_) => ref.read(editionLayoutProvider.notifier).toggle(Blocks.mail.id),
            ),
          ),
        ]),
        SettingsGroup(title: '', footer: l.accountUnlinkNote, children: [
          SettingsRow(
            label: l.accountUnlink,
            destructive: true,
            onTap: () async {
              final nav = Navigator.of(context);
              await ref.read(accountsProvider.notifier).unlink(kind);
              nav.pop();
            },
          ),
        ]),
      ],
    );
  }
}
