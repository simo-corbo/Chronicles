import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../accounts/accounts.dart';
import '../../state/accounts_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/ics_state.dart';
import '../../state/onboarding_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../../state/sources_state.dart';
import '../../platform/device_agenda.dart';
import '../../storage/local_store.dart';
import '../edition/edition_screen.dart';
import 'account_sheet.dart';
import 'extras_sheets.dart';
import 'places_sheet.dart';
import 'printers_sheet.dart';

/// Settings: grouped rows, each opening a small sheet. Everything here is saved on
/// the phone only.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.inSheet = false});

  /// Opened as a sheet from the home: shows a close control.
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(editionSettingsProvider);
    final layout = ref.watch(editionLayoutProvider);
    final printers = ref.watch(printersProvider);
    final access = ref.watch(deviceAccessStatusProvider).value;
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final ics = ref.watch(icsCalendarsProvider);
    final s = ref.read(editionSettingsProvider.notifier);
    String lang(String code) => code == 'en' ? l.english : l.italian;

    Future<void> editText(String title, String initial, void Function(String) apply, {String? hint}) async {
      final v = await showSheet<String>(context, TextEditSheet(title: title, initial: initial, hint: hint));
      if (v != null && v.isNotEmpty) apply(v);
    }

    Future<void> pickLanguage(String title, String current, void Function(String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: [('it', l.italian), ('en', l.english)], selected: current));
      if (v != null) apply(v);
    }

    return ListView(
      controller: inSheet ? PrimaryScrollController.of(context) : null,
      padding: EdgeInsets.fromLTRB(20, inSheet ? 16 : 0, 20, 24),
      children: [
        PageHeader(title: l.settings, onClose: inSheet ? () => Navigator.of(context).pop() : null),
        const SizedBox(height: 16),
        SettingsGroup(title: l.printers, children: [
          SettingsRow(
            label: l.printers,
            value: printers.current?.name ?? l.noPrinter,
            onTap: () => showSheet<void>(context, const PrintersSheet()),
          ),
        ]),
        SettingsGroup(title: l.settingsEdition, children: [
          SettingsRow(label: l.masthead, value: settings.title, onTap: () => editText(l.masthead, settings.title, (v) => s.update((x) => x.copyWith(title: v)))),
          SettingsRow(label: l.yourName, value: settings.reader, onTap: () => editText(l.yourName, settings.reader, (v) => s.update((x) => x.copyWith(reader: v)))),
          SettingsRow(label: l.blocks, onTap: () => showSheet<void>(context, const EditionScreen())),
          SettingsRow(
            label: l.maxLength,
            value: l.mm(layout.maxLengthMm),
            onTap: () async {
              final v = await showSheet<int>(context, ChoiceSheet(title: l.maxLength, choices: [for (final mm in const [200, 250, 300, 350, 450, 600]) (mm, l.mm(mm))], selected: layout.maxLengthMm));
              if (v != null) ref.read(editionLayoutProvider.notifier).setMaxLength(v);
            },
          ),
          SwitchRow(label: l.dayHeadline, value: extras.headline, onChanged: (v) => x.update((e) => e.copyWith(headline: v))),
          SettingsRow(
            label: l.noteLines,
            value: '${extras.noteLines}',
            onTap: () async {
              final v = await showSheet<int>(context, ChoiceSheet(title: l.noteLines, choices: [for (final n in const [3, 5, 8, 12]) (n, '$n')], selected: extras.noteLines));
              if (v != null) x.update((e) => e.copyWith(noteLines: v));
            },
          ),
          SettingsRow(
            label: l.receiptLanguage,
            value: lang(settings.receiptLanguage),
            onTap: () => pickLanguage(l.receiptLanguage, settings.receiptLanguage, (v) => s.update((x) => x.copyWith(receiptLanguage: v))),
          ),
        ]),
        SettingsGroup(title: l.settingsWeather, children: [
          SettingsRow(label: l.places, value: settings.places.map((p) => p.name).join(', '), onTap: () => showSheet<void>(context, const PlacesSheet())),
          SwitchRow(label: l.airQuality, value: extras.airQuality, onChanged: (v) => x.update((e) => e.copyWith(airQuality: v))),
          SwitchRow(label: l.moonPhase, value: extras.moon, onChanged: (v) => x.update((e) => e.copyWith(moon: v))),
        ]),
        SettingsGroup(title: l.settingsNews, children: [
          SettingsRow(
            label: l.outlets,
            value: '${{for (final (_, ids) in settings.newsSections) ...ids}.length}${extras.customFeeds.isEmpty ? '' : ' · ${extras.customFeeds.length} ${l.customFeeds.toLowerCase()}'}',
            onTap: () => showSheet<void>(context, const NewsSheet()),
          ),
        ]),
        SettingsGroup(title: l.settingsAgenda, footer: l.accessNote, children: [
          for (final (reminders, label) in [(false, l.accessCalendar), (true, l.accessReminders)])
            if (access != null && (reminders ? access.reminders : access.calendar) != DeviceAccess.unsupported)
              _AccessRow(label: label, status: reminders ? access.reminders : access.calendar),
          SettingsRow(
            label: l.icsCalendars,
            value: ics.isEmpty ? l.icsNone : ics.map((c) => c.name).join(', '),
            onTap: () => showSheet<void>(context, const IcsSheet()),
          ),
          SettingsRow(
            label: l.reminderList,
            value: settings.reminderList,
            onTap: () => editText(l.reminderList, settings.reminderList, (v) => s.update((x) => x.copyWith(reminderList: v))),
          ),
          SettingsRow(
            label: l.excludedCalendars,
            value: settings.excludedCalendars.join(', '),
            onTap: () => editText(
              l.excludedCalendars,
              settings.excludedCalendars.join(', '),
              (v) => s.update((x) => x.copyWith(excludedCalendars: [for (final c in v.split(',')) if (c.trim().isNotEmpty) c.trim()])),
              hint: l.commaSeparated,
            ),
          ),
          SettingsRow(
            label: l.birthdayCalendars,
            value: settings.birthdayCalendars.join(', '),
            onTap: () => editText(
              l.birthdayCalendars,
              settings.birthdayCalendars.join(', '),
              (v) => s.update((x) => x.copyWith(birthdayCalendars: [for (final c in v.split(',')) if (c.trim().isNotEmpty) c.trim()])),
              hint: l.commaSeparated,
            ),
          ),
        ]),
        SettingsGroup(title: l.settingsWikipedia, children: [
          SettingsRow(
            label: l.featuredLanguage,
            value: lang(settings.featuredLanguage),
            onTap: () => pickLanguage(l.featuredLanguage, settings.featuredLanguage, (v) => s.update((x) => x.copyWith(featuredLanguage: v))),
          ),
          SettingsRow(
            label: l.onThisDayLanguage,
            value: lang(settings.onThisDayLanguage),
            onTap: () => pickLanguage(l.onThisDayLanguage, settings.onThisDayLanguage, (v) => s.update((x) => x.copyWith(onThisDayLanguage: v))),
          ),
          SwitchRow(label: l.wikiMostRead, value: extras.wikiMostRead, onChanged: (v) => x.update((e) => e.copyWith(wikiMostRead: v))),
          SwitchRow(label: l.wikiNews, value: extras.wikiNews, onChanged: (v) => x.update((e) => e.copyWith(wikiNews: v))),
          SwitchRow(label: l.wikiPicture, value: extras.wikiPicture, onChanged: (v) => x.update((e) => e.copyWith(wikiPicture: v))),
        ]),
        SettingsGroup(title: l.settingsMore, children: [
          SettingsRow(
            label: l.countdowns,
            value: extras.countdowns.isEmpty ? l.none : '${extras.countdowns.length}',
            onTap: () => showSheet<void>(context, const CountdownsSheet()),
          ),
          SettingsRow(label: l.bins, value: extras.bins.isEmpty ? l.none : '${extras.bins.length}', onTap: () => showSheet<void>(context, const BinsSheet())),
          SettingsRow(
            label: l.rates,
            value: '${extras.currencyBase} → ${extras.currencies.join(', ')}',
            onTap: () => editText(
              l.ratesSymbols,
              extras.currencies.join(', '),
              (v) => x.update((e) => e.copyWith(currencies: [for (final c in v.toUpperCase().split(RegExp(r'[,\s]+'))) if (c.length == 3) c])),
              hint: 'USD, GBP, CHF',
            ),
          ),
          SettingsRow(
            label: l.strikeRegion,
            value: extras.strikeRegion.isEmpty ? l.strikeRegionNational : extras.strikeRegion,
            onTap: () => editText(l.strikeRegion, extras.strikeRegion, (v) => x.update((e) => e.copyWith(strikeRegion: v)), hint: 'Lombardia'),
          ),
        ]),
        SettingsGroup(title: l.settingsAccounts, footer: l.accountsNote, children: const [
          AccountRow(AccountKind.google),
          AccountRow(AccountKind.microsoft),
          SettingsRow(label: 'Discord', comingSoon: true),
        ]),
        SettingsGroup(title: l.settingsApp, children: [
          SettingsRow(
            label: l.redoSetup,
            onTap: () {
              if (inSheet) Navigator.of(context).pop();
              ref.read(onboardingDoneProvider.notifier).restart();
            },
          ),
        ]),
        SettingsGroup(title: l.settingsPrivacy, footer: l.privacyNote, children: [
          SettingsRow(
            label: l.eraseData,
            destructive: true,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  content: Text(l.eraseConfirm),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel)),
                    TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l.erase, style: TextStyle(color: ChroniclesTheme.of(c).crimson))),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(accountsProvider.notifier).unlinkAll();
              await ref.read(icsCalendarsProvider.notifier).removeAll();
              final store = ref.read(storeProvider);
              for (final key in StoreKeys.all) {
                await store.remove(key);
              }
              ref
                ..invalidate(editionSettingsProvider)
                ..invalidate(editionLayoutProvider)
                ..invalidate(printersProvider)
                ..invalidate(onboardingDoneProvider)
                ..invalidate(accountsProvider)
                ..invalidate(extrasProvider)
                ..invalidate(icsCalendarsProvider);
            },
          ),
        ]),
      ],
    );
  }
}

/// Phone calendar or reminders access: allow (system prompt), allowed, or refused (the
/// system settings are the only place to change it).
class _AccessRow extends ConsumerWidget {
  const _AccessRow({required this.label, required this.status});
  final String label;
  final DeviceAccess status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (status) {
      DeviceAccess.granted => SettingsRow(label: label, value: l.accessGranted),
      DeviceAccess.denied => SettingsRow(label: label, value: l.accessDenied, onTap: () => ref.read(deviceAgendaProvider).openSettings()),
      _ => SettingsRow(label: label, value: l.accessAsk, onTap: () => requestDeviceAccess(ref)),
    };
  }
}
