import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accounts/accounts.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/desk.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/device_agenda.dart';
import '../../receipt/template.dart';
import '../../state/accounts_state.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/ics_state.dart';
import '../../state/onboarding_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../../state/sources_state.dart';
import '../../storage/local_store.dart';
import '../edition/edition_screen.dart';
import 'account_sheet.dart';
import 'extras_sheets.dart';
import 'places_sheet.dart';
import 'printers_sheet.dart';

/// Settings as the desk seen from above: each object leads to its section (the paper
/// to the edition, the printer, the window to the weather, the calendar to the agenda,
/// the phone to the accounts, the notebook to the small modules, the coffee to the app).
/// Everything here is saved on the phone only.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.inSheet = false});

  /// Kept for callers that open it as a sheet: shows a close control instead of back.
  final bool inSheet;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _keys = {for (final item in DeskItem.values) item: GlobalKey()};
  DeskItem? _focus;

  Future<void> _goTo(DeskItem item) async {
    final target = switch (item) {
      DeskItem.plant => DeskItem.notebook,
      final other => other,
    };
    setState(() => _focus = target);
    final ctx = _keys[target]!.currentContext;
    if (ctx != null) await Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic, alignment: 0.05);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _focus = null);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final settings = ref.watch(editionSettingsProvider);
    final layout = ref.watch(editionLayoutProvider);
    final printers = ref.watch(printersProvider);
    final access = ref.watch(deviceAccessStatusProvider).value;
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final ics = ref.watch(icsCalendarsProvider);
    final s = ref.read(editionSettingsProvider.notifier);
    final weather = ref.watch(editionDataProvider).value?.weather.firstOrNull;
    String lang(String code) => code == 'en' ? l.english : l.italian;

    Future<void> editText(String title, String initial, void Function(String) apply, {String? hint, bool allowEmpty = false}) async {
      final v = await showSheet<String>(context, TextEditSheet(title: title, initial: initial, hint: hint));
      if (v != null && (allowEmpty || v.isNotEmpty)) apply(v);
    }

    Future<void> pickLanguage(String title, String current, void Function(String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: [('it', l.italian), ('en', l.english)], selected: current));
      if (v != null) apply(v);
    }

    Widget anchor(DeskItem item, Widget group) => KeyedSubtree(key: _keys[item], child: group);

    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
              child: Row(children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: Icon(widget.inSheet ? Icons.close_rounded : Icons.arrow_back_rounded, color: p.ink),
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l.settings, style: TextStyles.headline(p, size: 42)),
                const SizedBox(height: 6),
                Text(l.settingsDeskHint, style: TextStyles.italic(p, size: 16, color: p.inkSoft)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 250,
                  child: Desk(
                    focus: _focus,
                    onTap: _goTo,
                    masthead: settings.title,
                    day: DateTime.now().day,
                    weatherCode: weather?.code ?? 2,
                    tilt: false,
                  ),
                ),
                const SizedBox(height: 30),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            sliver: SliverList.list(children: [
              anchor(
                DeskItem.paper,
                SettingsGroup(number: 1, title: l.settingsEdition, children: [
                  SettingsRow(label: l.masthead, value: settings.title, onTap: () => editText(l.masthead, settings.title, (v) => s.update((e) => e.copyWith(title: v)))),
                  SettingsRow(label: l.yourName, value: settings.reader, onTap: () => editText(l.yourName, settings.reader, (v) => s.update((e) => e.copyWith(reader: v)))),
                  // The template in use, drawn on today's page.
                  GestureDetector(
                    onTap: () => showSheet<void>(context, const TemplateSheet()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(width: 150, child: TemplateThumbnail(template: Templates.byId(extras.receiptStyle), height: 200)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.receiptStyle.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.inkSoft)),
                            const SizedBox(height: 6),
                            Text(templateName(l, extras.receiptStyle), style: TextStyles.title(p, size: 22)),
                            const SizedBox(height: 4),
                            Text(templateNote(l, extras.receiptStyle), style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                            const SizedBox(height: 10),
                            Text(l.changeTemplate, style: TextStyles.body(p, size: 14).copyWith(fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  SettingsRow(label: l.customTemplate, comingSoon: true),
                  SettingsRow(label: l.blocks, value: l.blocksCount(layout.printable(ref.watch(catalogueProvider)).length), onTap: () => showSheet<void>(context, const EditionScreen())),
                  SwitchRow(label: l.dayHeadline, value: extras.headline, onChanged: (v) => x.update((e) => e.copyWith(headline: v))),
                  SettingsRow(label: l.coverLabel, value: coverName(l, extras.cover), onTap: () => showSheet<void>(context, const CoverSheet())),
                  SettingsRow(
                    label: l.maxLength,
                    value: l.mm(layout.maxLengthMm),
                    onTap: () async {
                      final v = await showSheet<int>(context, ChoiceSheet(title: l.maxLength, choices: [for (final mm in const [200, 250, 300, 350, 450, 600]) (mm, l.mm(mm))], selected: layout.maxLengthMm));
                      if (v != null) ref.read(editionLayoutProvider.notifier).setMaxLength(v);
                    },
                  ),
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
                    onTap: () => pickLanguage(l.receiptLanguage, settings.receiptLanguage, (v) => s.update((e) => e.copyWith(receiptLanguage: v))),
                  ),
                ]),
              ),
              anchor(
                DeskItem.printer,
                SettingsGroup(number: 2, title: l.printers, children: [
                  SettingsRow(label: l.printers, value: printers.current?.name ?? l.noPrinter, onTap: () => showSheet<void>(context, const PrintersSheet())),
                ]),
              ),
              anchor(
                DeskItem.window,
                SettingsGroup(number: 3, title: l.settingsWeather, children: [
                  SettingsRow(label: l.places, value: settings.places.map((e) => e.name).join(', '), onTap: () => showSheet<void>(context, const PlacesSheet())),
                  SwitchRow(label: l.airQuality, value: extras.airQuality, onChanged: (v) => x.update((e) => e.copyWith(airQuality: v))),
                  SwitchRow(label: l.moonPhase, value: extras.moon, onChanged: (v) => x.update((e) => e.copyWith(moon: v))),
                ]),
              ),
              anchor(
                DeskItem.calendar,
                SettingsGroup(number: 4, title: l.settingsAgenda, footer: l.accessNote, children: [
                  for (final (reminders, label) in [(false, l.accessCalendar), (true, l.accessReminders)])
                    if (access != null && (reminders ? access.reminders : access.calendar) != DeviceAccess.unsupported)
                      _AccessRow(label: label, status: reminders ? access.reminders : access.calendar),
                  SettingsRow(label: l.icsCalendars, value: ics.isEmpty ? l.icsNone : ics.map((c) => c.name).join(', '), onTap: () => showSheet<void>(context, const IcsSheet())),
                  SettingsRow(label: l.reminderList, value: settings.reminderList, onTap: () => editText(l.reminderList, settings.reminderList, (v) => s.update((e) => e.copyWith(reminderList: v)))),
                  SettingsRow(
                    label: l.excludedCalendars,
                    value: settings.excludedCalendars.join(', '),
                    onTap: () => editText(l.excludedCalendars, settings.excludedCalendars.join(', '),
                        (v) => s.update((e) => e.copyWith(excludedCalendars: [for (final c in v.split(',')) if (c.trim().isNotEmpty) c.trim()])), hint: l.commaSeparated),
                  ),
                  SettingsRow(
                    label: l.birthdayCalendars,
                    value: settings.birthdayCalendars.join(', '),
                    onTap: () => editText(l.birthdayCalendars, settings.birthdayCalendars.join(', '),
                        (v) => s.update((e) => e.copyWith(birthdayCalendars: [for (final c in v.split(',')) if (c.trim().isNotEmpty) c.trim()])), hint: l.commaSeparated),
                  ),
                ]),
              ),
              SettingsGroup(number: 5, title: l.settingsNews, children: [
                SettingsRow(
                  label: l.outlets,
                  value: '${{for (final (_, ids) in settings.newsSections) ...ids}.length}${extras.customFeeds.isEmpty ? '' : ' + ${extras.customFeeds.length}'}',
                  onTap: () => showSheet<void>(context, const NewsSheet()),
                ),
                SettingsRow(
                  label: l.featuredLanguage,
                  value: lang(settings.featuredLanguage),
                  onTap: () => pickLanguage(l.featuredLanguage, settings.featuredLanguage, (v) => s.update((e) => e.copyWith(featuredLanguage: v))),
                ),
                SettingsRow(
                  label: l.onThisDayLanguage,
                  value: lang(settings.onThisDayLanguage),
                  onTap: () => pickLanguage(l.onThisDayLanguage, settings.onThisDayLanguage, (v) => s.update((e) => e.copyWith(onThisDayLanguage: v))),
                ),
                SwitchRow(label: l.wikiMostRead, value: extras.wikiMostRead, onChanged: (v) => x.update((e) => e.copyWith(wikiMostRead: v))),
                SwitchRow(label: l.wikiNews, value: extras.wikiNews, onChanged: (v) => x.update((e) => e.copyWith(wikiNews: v))),
                SwitchRow(label: l.wikiPicture, value: extras.wikiPicture, onChanged: (v) => x.update((e) => e.copyWith(wikiPicture: v))),
              ]),
              anchor(
                DeskItem.notebook,
                SettingsGroup(number: 6, title: l.settingsMore, children: [
                  SettingsRow(label: l.countdowns, value: extras.countdowns.isEmpty ? l.none : '${extras.countdowns.length}', onTap: () => showSheet<void>(context, const CountdownsSheet())),
                  SettingsRow(label: l.bins, value: extras.bins.isEmpty ? l.none : '${extras.bins.length}', onTap: () => showSheet<void>(context, const BinsSheet())),
                  SettingsRow(
                    label: l.rates,
                    value: '${extras.currencyBase} → ${extras.currencies.join(', ')}',
                    onTap: () => editText(l.ratesSymbols, extras.currencies.join(', '),
                        (v) => x.update((e) => e.copyWith(currencies: [for (final c in v.toUpperCase().split(RegExp(r'[,\s]+'))) if (c.length == 3) c])), hint: 'USD, GBP, CHF'),
                  ),
                  SettingsRow(
                    label: l.strikeRegion,
                    value: extras.strikeRegion.isEmpty ? l.strikeRegionNational : extras.strikeRegion,
                    onTap: () => editText(l.strikeRegion, extras.strikeRegion, (v) => x.update((e) => e.copyWith(strikeRegion: v.trim())), hint: 'Lombardia', allowEmpty: true),
                  ),
                  SettingsRow(
                    label: l.strikeProvince,
                    value: extras.strikeProvince.isEmpty ? l.none : extras.strikeProvince,
                    onTap: () => editText(l.strikeProvince, extras.strikeProvince, (v) => x.update((e) => e.copyWith(strikeProvince: v.trim())), hint: 'Milano', allowEmpty: true),
                  ),
                ]),
              ),
              anchor(
                DeskItem.phone,
                SettingsGroup(number: 7, title: l.settingsAccounts, footer: l.accountsNote, children: const [
                  AccountRow(AccountKind.google),
                  AccountRow(AccountKind.microsoft),
                  SettingsRow(label: 'Discord', comingSoon: true),
                ]),
              ),
              anchor(
                DeskItem.coffee,
                SettingsGroup(number: 8, title: l.settingsApp, footer: l.privacyNote, children: [
                  SettingsRow(
                    label: l.redoSetup,
                    onTap: () {
                      // Restart first: once this page is popped its ref can no longer be used.
                      ref.read(onboardingDoneProvider.notifier).restart();
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                  ),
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
              ),
              // Credits.
              const SizedBox(height: 10),
              Center(child: Text('✦', style: TextStyles.body(p, size: 14, color: p.crimson))),
              const SizedBox(height: 10),
              Text(l.madeWithLove, textAlign: TextAlign.center, style: TextStyles.italic(p, size: 17)),
              const SizedBox(height: 4),
              Text('Chronicles · ${l.versionLabel} 1.0', textAlign: TextAlign.center, style: TextStyles.kicker(p, size: 10, color: p.inkSoft)),
            ]),
          ),
        ]),
      ),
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
