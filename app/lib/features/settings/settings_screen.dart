import 'dart:math' as math;

import 'package:chronicles_sources/chronicles_sources.dart' show italianProvinces;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accounts/accounts.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/desk.dart';
import '../../core/ui/layout.dart';
import '../../core/ui/settings_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/device_agenda.dart';
import '../../receipt/headline.dart';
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
import '../../update/app_update.dart';
import '../../update/update_sheet.dart';
import 'account_sheet.dart';
import 'extras_sheets.dart';
import 'headline_sheet.dart';
import 'marks_sheet.dart';
import 'pickers.dart';
import 'places_sheet.dart';
import 'printers_sheet.dart';

/// Settings as the desk seen from above, the one place for every setting: each object
/// leads to its section (the paper to its look, the scissors to the order of the blocks,
/// the stamp to the masthead, the printer, the window to the weather, the calendar to
/// the agenda, the phone to the accounts, the notebook to the small modules, the lamp
/// to light and dark, the coffee to the app). Everything here is saved on the device.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.inSheet = false, this.initial, this.embedded = false});

  /// Shown as a section of the app (tab or sidebar) rather than as a page on top: no
  /// back control on the desk itself.
  final bool embedded;

  /// A section open from the start (debug shortcut for screenshots).
  final DeskItem? initial;

  /// Kept for callers that open it as a sheet: shows a close control instead of back.
  final bool inSheet;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// The object in focus: its section is open under the desk.
  late DeskItem? _open = widget.initial;

  /// Objects that lead somewhere, in reading order.
  static const sections = [
    DeskItem.paper,
    DeskItem.scissors,
    DeskItem.stamp,
    DeskItem.printer,
    DeskItem.window,
    DeskItem.calendar,
    DeskItem.phone,
    DeskItem.notebook,
    DeskItem.radio,
    DeskItem.ticket,
    DeskItem.chart,
    DeskItem.coffee,
  ];

  static String deskName(AppLocalizations l, DeskItem item) => switch (item) {
    DeskItem.paper => l.deskEdition,
    DeskItem.printer => l.deskPrinter,
    DeskItem.window => l.deskWeather,
    DeskItem.calendar => l.deskAgenda,
    DeskItem.radio => l.deskNews,
    DeskItem.notebook => l.deskNotebook,
    DeskItem.ticket => l.deskStrikes,
    DeskItem.chart => l.deskMarkets,
    DeskItem.phone => l.deskAccounts,
    DeskItem.coffee => l.deskApp,
    DeskItem.scissors => l.deskLayout,
    DeskItem.stamp => l.deskMasthead,
    DeskItem.lamp => l.deskLight,
    _ => '',
  };

  /// The lamp is a switch, not a section: system (solar panel) → on (light) → off (dark).
  void _toggleLamp() {
    final x = ref.read(extrasProvider.notifier);
    final next = switch (ref.read(extrasProvider).theme) {
      'system' => 'light',
      'light' => 'dark',
      _ => 'system',
    };
    x.update((e) => e.copyWith(theme: next));
  }

  /// What the lamp's caption says: its name and the look in use.
  String _lampLabel(AppLocalizations l) =>
      '${l.deskLight} · ${switch (ref.watch(extrasProvider).theme) {
        'light' => l.themeLight,
        'dark' => l.themeDark,
        _ => l.themeAuto,
      }}';

  void _focus(DeskItem? item) {
    if (item == DeskItem.lamp) return _toggleLamp();
    if (item != null && !sections.contains(item)) return;
    setState(() => _open = item == _open ? null : item);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final settings = ref.watch(editionSettingsProvider);
    final weather = ref.watch(editionDataProvider).value?.weather.firstOrNull;
    final open = _open;
    return PopScope(
      canPop: open == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _focus(null);
      },
      child: Scaffold(
        backgroundColor: p.paper,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
                child: Row(
                  children: [
                    if (open != null || !widget.embedded)
                      IconButton(
                        onPressed: () => open != null ? _focus(null) : Navigator.of(context).maybePop(),
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        icon: Icon(widget.inSheet && open == null ? Icons.close_rounded : Icons.arrow_back_rounded, color: p.ink),
                      )
                    else
                      const SizedBox(height: 48),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: open == null
                          ? const SizedBox.shrink()
                          : Text(
                              '${sections.indexOf(open) + 1}/${sections.length}',
                              key: ValueKey(open),
                              style: TextStyles.kicker(p, size: 11, color: p.inkSoft),
                            ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                // The title changes height between the desk and a section: the space
                // follows the title in view, the old one fades over it.
                child: AnimatedSize(
                  duration: Desk.glide,
                  curve: Desk.glideCurve,
                  alignment: Alignment.topLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    layoutBuilder: (current, previous) => Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topLeft,
                      children: [
                        for (final old in previous) Positioned(left: 0, right: 0, top: 0, child: old),
                        ?current,
                      ],
                    ),
                    child: open == null
                        ? Column(
                            key: const ValueKey('title'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l.settings, style: TextStyles.headline(p, size: 42)),
                              const SizedBox(height: 4),
                              Text(l.settingsDeskHint, style: TextStyles.italic(p, size: 16, color: p.inkSoft)),
                            ],
                          )
                        : Row(
                            key: ValueKey(open),
                            children: [
                              Container(width: 18, height: 2, color: p.crimson),
                              const SizedBox(width: 8),
                              Text(l.settings.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.crimson)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(deskName(l, open), style: TextStyles.headline(p, size: 30), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (isWide(context))
                Expanded(child: _wideBody(open, settings.title, weather?.code ?? 2))
              else
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final deskHeight = open == null ? math.max(0.0, box.maxHeight - 44 - MediaQuery.paddingOf(context).bottom) : (box.maxHeight * 0.36).clamp(160.0, 250.0);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AnimatedContainer(
                            duration: Desk.glide,
                            curve: Desk.glideCurve,
                            height: deskHeight,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Desk(
                              focus: open,
                              onTap: _focus,
                              masthead: settings.title,
                              day: DateTime.now().day,
                              weatherCode: weather?.code ?? 2,
                              tilt: false,
                              labels: {for (final item in sections) item: deskName(l, item), DeskItem.lamp: _lampLabel(l)},
                              captions: open == null,
                              lamp: ref.watch(extrasProvider).theme,
                            ),
                          ),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 380),
                              switchInCurve: Curves.easeOutCubic,
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: SlideTransition(
                                  position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(a),
                                  child: child,
                                ),
                              ),
                              child: open == null
                                  ? Align(
                                      key: const ValueKey('credits'),
                                      alignment: Alignment.bottomCenter,
                                      child: Padding(
                                        padding: EdgeInsets.only(bottom: 12 + MediaQuery.paddingOf(context).bottom),
                                        child: Text(
                                          '${l.madeWithLove}  ·  ${l.versionLabel} $appVersion',
                                          textAlign: TextAlign.center,
                                          style: TextStyles.italic(p, size: 14, color: p.inkSoft),
                                        ),
                                      ),
                                    )
                                  : KeyedSubtree(key: ValueKey(open), child: _roomy(_body(open, EdgeInsets.fromLTRB(24, 8, 24, 32 + MediaQuery.paddingOf(context).bottom)))),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Desktop: the whole desk on the left (the open object highlighted, no zoom), its
  /// section on the right.
  Widget _wideBody(DeskItem? open, String masthead, int weatherCode) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Desk(
              focus: open,
              zoom: false,
              onTap: _focus,
              masthead: masthead,
              day: DateTime.now().day,
              weatherCode: weatherCode,
              tilt: false,
              labels: {for (final item in sections) item: deskName(l, item), DeskItem.lamp: _lampLabel(l)},
              lamp: ref.watch(extrasProvider).theme,
            ),
          ),
        ),
        Container(width: 1, color: p.ink),
        SizedBox(
          width: 440,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: open == null
                ? Padding(
                    key: const ValueKey('none'),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l.settingsDeskHint,
                          textAlign: TextAlign.center,
                          style: TextStyles.italic(p, size: 18, color: p.inkSoft),
                        ),
                        const Spacer(),
                        Text(
                          '${l.madeWithLove}  ·  ${l.versionLabel} $appVersion',
                          textAlign: TextAlign.center,
                          style: TextStyles.italic(p, size: 14, color: p.inkSoft),
                        ),
                      ],
                    ),
                  )
                : _body(open, const EdgeInsets.fromLTRB(28, 8, 28, 32)),
          ),
        ),
      ],
    );
  }

  /// A section coming in while the desk is still shrinking has little room for a
  /// moment: it is laid out at a comfortable height and clipped, rather than squeezed.
  static Widget _roomy(Widget child) => ClipRect(
        child: LayoutBuilder(
          builder: (context, box) {
            final h = math.max(box.maxHeight, 220.0);
            return OverflowBox(alignment: Alignment.topCenter, minHeight: h, maxHeight: h, child: child);
          },
        ),
      );

  /// An open section: a list of settings, or for the scissors the cuttings of the paper.
  Widget _body(DeskItem item, EdgeInsets padding) => item == DeskItem.scissors
      ? EditionEditor(
          key: ValueKey(item),
          padding: EdgeInsets.fromLTRB(padding.left - 8, 0, padding.right - 8, 16),
          header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _section(item)),
        )
      : ListView(key: ValueKey(item), padding: padding, children: _section(item));

  /// The quote, the saints and the horoscope, the region of the fuel prices.
  List<Widget> _almanacRows() {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final kinds = [('quote', l.quoteKindQuote), ('word', l.quoteKindWord)];
    final signs = [
      ('', l.none),
      for (final (id, name) in [
        ('aries', l.sAries), ('taurus', l.sTaurus), ('gemini', l.sGemini), ('cancer', l.sCancer), ('leo', l.sLeo), ('virgo', l.sVirgo),
        ('libra', l.sLibra), ('scorpio', l.sScorpio), ('sagittarius', l.sSagittarius), ('capricorn', l.sCapricorn), ('aquarius', l.sAquarius), ('pisces', l.sPisces),
      ])
        (id, name),
    ];
    final regions = [('', l.fuelRegionAuto), for (final r in italianProvinces.keys) (r, r)];
    String name(List<(String, String)> list, String v) => list.firstWhere((c) => c.$1 == v, orElse: () => list.first).$2;
    Future<void> pick(String title, List<(String, String)> choices, String current, ExtrasSettings Function(ExtrasSettings, String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: choices, selected: current));
      if (v != null) x.update((e) => apply(e, v));
    }

    return [
      SettingsRow(label: l.quoteKind, value: name(kinds, extras.quoteKind), onTap: () => pick(l.quoteKind, kinds, extras.quoteKind, (e, v) => e.copyWith(quoteKind: v))),
      SwitchRow(label: l.saintsSwitch, value: extras.saints, onChanged: (v) => x.update((e) => e.copyWith(saints: v))),
      SettingsRow(label: l.zodiac, value: name(signs, extras.zodiac), onTap: () => pick(l.zodiac, signs, extras.zodiac, (e, v) => e.copyWith(zodiac: v))),
      SettingsRow(
        label: l.fuelRegion,
        value: extras.fuelRegion.isEmpty ? '${l.fuelRegionAuto}${extras.fuelArea.isEmpty ? '' : ' · ${extras.fuelArea}'}' : extras.fuelRegion,
        onTap: () => pick(l.fuelRegion, regions, extras.fuelRegion, (e, v) => e.copyWith(fuelRegion: v)),
      ),
    ];
  }

  /// The masthead's extras, each optional: motto, ears, logo.
  List<Widget> _mastheadRows() {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final ears = [('weather', l.earWeather), ('number', l.earNumber), ('date', l.earDate), ('reader', l.earReader), ('sun', l.earSun), ('none', l.earNone)];
    final logos = [('none', l.none), ('star', l.logoStar), ('sun', l.logoSun), ('moon', l.logoMoon), ('heart', l.logoHeart), ('diamond', l.logoDiamond), ('plus', l.logoPlus), ('ring', l.logoRing)];
    String name(List<(String, String)> list, String v) => list.firstWhere((c) => c.$1 == v, orElse: () => list.first).$2;
    Future<void> pick(String title, List<(String, String)> choices, String current, ExtrasSettings Function(ExtrasSettings, String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: choices, selected: current));
      if (v != null) x.update((e) => apply(e, v));
    }

    return [
      SettingsRow(
        label: l.motto,
        value: extras.motto.isEmpty ? l.none : extras.motto,
        onTap: () async {
          final v = await showSheet<String>(context, TextEditSheet(title: l.motto, initial: extras.motto, hint: l.mottoHint));
          if (v != null) x.update((e) => e.copyWith(motto: v.trim()));
        },
      ),
      SettingsRow(label: l.earLeft, value: name(ears, extras.earLeft), onTap: () => pick(l.earLeft, ears, extras.earLeft, (e, v) => e.copyWith(earLeft: v))),
      SettingsRow(label: l.earRight, value: name(ears, extras.earRight), onTap: () => pick(l.earRight, ears, extras.earRight, (e, v) => e.copyWith(earRight: v))),
      SettingsRow(label: l.logo, value: name(logos, extras.logo), onTap: () => pick(l.logo, logos, extras.logo, (e, v) => e.copyWith(logo: v))),
    ];
  }

  /// Text size and fonts of the paper, printed and on screen.
  List<Widget> _lookRows() {
    final l = AppLocalizations.of(context);
    final extras = ref.watch(extrasProvider);
    final x = ref.read(extrasProvider.notifier);
    final sizes = [('small', l.sizeSmall), ('normal', l.sizeNormal), ('large', l.sizeLarge), ('larger', l.sizeLarger)];
    final titles = [('style', l.fontStyle), ('serif', l.fontSerif), ('sans', l.fontSans), ('condensed', l.fontCondensed), ('display', l.fontDisplay)];
    final bodies = [('style', l.fontStyle), ('serif', l.fontSerif), ('sans', l.fontSans)];
    String name(List<(String, String)> list, String v) => list.firstWhere((c) => c.$1 == v, orElse: () => list.first).$2;
    Future<void> pick(String title, List<(String, String)> choices, String current, ExtrasSettings Function(ExtrasSettings, String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: choices, selected: current));
      if (v != null) x.update((e) => apply(e, v));
    }

    return [
      SettingsRow(label: l.textSize, value: name(sizes, extras.textSize), onTap: () => pick(l.textSize, sizes, extras.textSize, (e, v) => e.copyWith(textSize: v))),
      SettingsRow(label: l.titleFont, value: name(titles, extras.titleFont), onTap: () => pick(l.titleFont, titles, extras.titleFont, (e, v) => e.copyWith(titleFont: v))),
      SettingsRow(label: l.bodyFont, value: name(bodies, extras.bodyFont), onTap: () => pick(l.bodyFont, bodies, extras.bodyFont, (e, v) => e.copyWith(bodyFont: v))),
    ];
  }

  /// The settings behind one object of the desk.
  List<Widget> _section(DeskItem item) {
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
    String lang(String code) => code == 'en' ? l.english : l.italian;

    Future<void> editText(String title, String initial, void Function(String) apply, {String? hint, bool allowEmpty = false}) async {
      final v = await showSheet<String>(context, TextEditSheet(title: title, initial: initial, hint: hint));
      if (v != null && (allowEmpty || v.isNotEmpty)) apply(v);
    }

    Future<void> pickLanguage(String title, String current, void Function(String) apply) async {
      final v = await showSheet<String>(context, ChoiceSheet(title: title, choices: [('it', l.italian), ('en', l.english)], selected: current));
      if (v != null) apply(v);
    }

    return switch (item) {
      DeskItem.paper => [
        // The template in use, drawn on today's page.
        GestureDetector(
          onTap: () => showSheet<void>(context, const TemplateSheet()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 150, child: TemplateThumbnail(template: extras.paperTemplate, height: 200)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.receiptStyle.toUpperCase(), style: TextStyles.kicker(p, size: 10.5, color: p.inkSoft)),
                      const SizedBox(height: 6),
                      Text(templateName(l, extras.receiptStyle), style: TextStyles.title(p, size: 22)),
                      const SizedBox(height: 4),
                      Text(templateNote(l, extras.receiptStyle), style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                      const SizedBox(height: 10),
                      Text(
                        l.changeTemplate,
                        style: TextStyles.body(p, size: 14).copyWith(fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SwitchRow(
          label: l.dayHeadline,
          value: extras.headline,
          onChanged: (v) => x.update((e) => e.copyWith(headline: v)),
        ),
        if (extras.headline) ...[
          SettingsRow(
            label: l.headlineToday,
            value: extras.headlineFor(DateTime.now()) ?? l.automatic,
            onTap: () async {
              final now = DateTime.now();
              final v = await showSheet<String>(context, TextEditSheet(title: l.headlineToday, initial: extras.headlineFor(now) ?? '', hint: l.headlineTodayHint));
              if (v == null) return;
              final iso = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
              x.update((e) => e.copyWith(headlineToday: v.trim(), headlineTodayDate: v.trim().isEmpty ? '' : iso));
            },
          ),
          SettingsRow(label: l.headlineOrder, value: headlineTopicName(l, completeTopics(extras.headlineOrder).first), onTap: () => showSheet<void>(context, const HeadlineOrderSheet())),
        ],
        SettingsRow(label: l.coverLabel, value: coverName(l, extras.cover), onTap: () => showSheet<void>(context, const CoverSheet())),
        ..._lookRows(),
      ],
      DeskItem.scissors => [
        _Padded(_Note(l.layoutNote)),
        _Padded(
          SettingsRow(
            label: l.maxLength,
            value: l.mm(layout.maxLengthMm),
            onTap: () async {
              final v = await showSheet<int>(
                context,
                ChoiceSheet(
                  title: l.maxLength,
                  choices: [
                    for (final mm in const [200, 250, 300, 350, 450, 600]) (mm, l.mm(mm)),
                  ],
                  selected: layout.maxLengthMm,
                ),
              );
              if (v != null) ref.read(editionLayoutProvider.notifier).setMaxLength(v);
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
      DeskItem.stamp => [
        SettingsRow(
          label: l.masthead,
          value: settings.title,
          onTap: () => editText(l.masthead, settings.title, (v) => s.update((e) => e.copyWith(title: v))),
        ),
        SettingsRow(
          label: l.yourName,
          value: settings.reader,
          onTap: () => editText(l.yourName, settings.reader, (v) => s.update((e) => e.copyWith(reader: v))),
        ),
        SettingsRow(
          label: l.receiptLanguage,
          value: lang(settings.receiptLanguage),
          onTap: () => pickLanguage(l.receiptLanguage, settings.receiptLanguage, (v) => s.update((e) => e.copyWith(receiptLanguage: v))),
        ),
        ..._mastheadRows(),
      ],
      DeskItem.printer => [
        SettingsRow(label: l.printers, value: printers.current?.name ?? l.noPrinter, onTap: () => showSheet<void>(context, const PrintersSheet())),
        // How dark the printer in use prints: a density command where it has one,
        // thicker strokes on ESC/POS printers (which cannot print lighter).
        if (printers.current case final current? when current.kind.thermal)
          SettingsRow(
            label: l.printDarkness,
            value: [l.darknessLight, l.darknessNormal, l.darknessDark, l.darknessDarkest][current.profile.darkness],
            onTap: () async {
              final v = await showSheet<int>(
                context,
                ChoiceSheet(
                  title: l.printDarkness,
                  choices: [
                    if (current.profile.canLighten) (0, l.darknessLight),
                    (1, l.darknessNormal),
                    (2, l.darknessDark),
                    (3, l.darknessDarkest),
                  ],
                  selected: current.profile.darkness,
                ),
              );
              if (v != null) ref.read(printersProvider.notifier).setDarkness(printers.selected!, v);
            },
          ),
      ],
      DeskItem.window => [
        SettingsRow(label: l.places, value: settings.places.map((e) => e.name).join(', '), onTap: () => showSheet<void>(context, const PlacesSheet())),
        SwitchRow(
          label: l.airQuality,
          value: extras.airQuality,
          onChanged: (v) => x.update((e) => e.copyWith(airQuality: v)),
        ),
        SwitchRow(
          label: l.moonPhase,
          value: extras.moon,
          onChanged: (v) => x.update((e) => e.copyWith(moon: v)),
        ),
        SwitchRow(label: l.weatherWind, value: extras.weatherWind, onChanged: (v) => x.update((e) => e.copyWith(weatherWind: v))),
        SwitchRow(label: l.weatherHumidity, value: extras.weatherHumidity, onChanged: (v) => x.update((e) => e.copyWith(weatherHumidity: v))),
        SwitchRow(label: l.weatherUv, value: extras.weatherUv, onChanged: (v) => x.update((e) => e.copyWith(weatherUv: v))),
        SwitchRow(label: l.weatherRain, value: extras.weatherRain, onChanged: (v) => x.update((e) => e.copyWith(weatherRain: v))),
        SwitchRow(label: l.fahrenheit, value: extras.fahrenheit, onChanged: (v) => x.update((e) => e.copyWith(fahrenheit: v))),
      ],
      DeskItem.calendar => [
        for (final (reminders, label) in [(false, l.accessCalendar), (true, l.accessReminders)])
          if (access != null && (reminders ? access.reminders : access.calendar) != DeviceAccess.unsupported) _AccessRow(label: label, status: reminders ? access.reminders : access.calendar),
        SettingsRow(label: l.icsCalendars, value: ics.isEmpty ? l.icsNone : ics.map((c) => c.name).join(', '), onTap: () => showSheet<void>(context, const IcsSheet())),
        SwitchRow(label: l.agendaDetails, value: extras.agendaDetails, onChanged: (v) => x.update((e) => e.copyWith(agendaDetails: v))),
        SwitchRow(label: l.hideAllDay, value: extras.hideAllDay, onChanged: (v) => x.update((e) => e.copyWith(hideAllDay: v))),
        SettingsRow(
          label: l.calendarMarks,
          value: extras.calendarMarks.isEmpty ? l.none : '${extras.calendarMarks.length}',
          onTap: () => showSheet<void>(context, const CalendarMarksSheet()),
        ),
        SettingsRow(
          label: l.reminderList,
          value: settings.reminderList,
          onTap: () => editText(l.reminderList, settings.reminderList, (v) => s.update((e) => e.copyWith(reminderList: v))),
        ),
        SettingsRow(
          label: l.excludedCalendars,
          value: settings.excludedCalendars.join(', '),
          onTap: () => editText(
            l.excludedCalendars,
            settings.excludedCalendars.join(', '),
            (v) => s.update(
              (e) => e.copyWith(
                excludedCalendars: [
                  for (final c in v.split(','))
                    if (c.trim().isNotEmpty) c.trim(),
                ],
              ),
            ),
            hint: l.commaSeparated,
          ),
        ),
        SettingsRow(
          label: l.birthdayCalendars,
          value: settings.birthdayCalendars.join(', '),
          onTap: () => editText(
            l.birthdayCalendars,
            settings.birthdayCalendars.join(', '),
            (v) => s.update(
              (e) => e.copyWith(
                birthdayCalendars: [
                  for (final c in v.split(','))
                    if (c.trim().isNotEmpty) c.trim(),
                ],
              ),
            ),
            hint: l.commaSeparated,
          ),
        ),
        _Note(l.accessNote),
      ],
      DeskItem.radio => [
        SettingsRow(
          label: l.newsCount,
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              key: const ValueKey('news-fewer'),
              visualDensity: VisualDensity.compact,
              tooltip: '−1',
              onPressed: settings.newsCount > 1 ? () => s.update((e) => e.copyWith(newsCount: e.newsCount - 1)) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 28,
              child: Text('${settings.newsCount}', key: const ValueKey('news-count'), textAlign: TextAlign.center, style: TextStyles.body(p, size: 16).copyWith(fontWeight: FontWeight.w600)),
            ),
            IconButton(
              key: const ValueKey('news-more'),
              visualDensity: VisualDensity.compact,
              tooltip: '+1',
              onPressed: settings.newsCount < EditionSettings.maxNews ? () => s.update((e) => e.copyWith(newsCount: e.newsCount + 1)) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ]),
        ),
        _Note(l.newsCountNote),
        SwitchRow(label: l.newsTitlesOnly, value: extras.newsTitlesOnly, onChanged: (v) => x.update((e) => e.copyWith(newsTitlesOnly: v))),
        for (final (label, words, apply) in [
          (l.newsExclude, extras.newsExclude, (List<String> w) => x.update((e) => e.copyWith(newsExclude: w))),
          (l.newsPromote, extras.newsPromote, (List<String> w) => x.update((e) => e.copyWith(newsPromote: w))),
        ])
          SettingsRow(
            label: label,
            value: words.isEmpty ? l.none : words.join(', '),
            onTap: () => editText(label, words.join(', '), (v) => apply([for (final w in v.split(',')) if (w.trim().isNotEmpty) w.trim()]), hint: l.newsWordsHint, allowEmpty: true),
          ),
        const SizedBox(height: 8),
        const OutletPicker(),
        const SizedBox(height: 8),
        SettingsRow(label: l.customFeeds, value: extras.customFeeds.isEmpty ? l.none : '${extras.customFeeds.length}', onTap: () => showSheet<void>(context, const NewsSheet())),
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
        SwitchRow(
          label: l.wikiMostRead,
          value: extras.wikiMostRead,
          onChanged: (v) => x.update((e) => e.copyWith(wikiMostRead: v)),
        ),
        SwitchRow(
          label: l.wikiNews,
          value: extras.wikiNews,
          onChanged: (v) => x.update((e) => e.copyWith(wikiNews: v)),
        ),
        SwitchRow(
          label: l.wikiPicture,
          value: extras.wikiPicture,
          onChanged: (v) => x.update((e) => e.copyWith(wikiPicture: v)),
        ),
      ],
      DeskItem.notebook => [
        ..._almanacRows(),
        SettingsRow(label: l.countdowns, value: extras.countdowns.isEmpty ? l.none : '${extras.countdowns.length}', onTap: () => showSheet<void>(context, const CountdownsSheet())),
        SettingsRow(label: l.bins, value: extras.bins.isEmpty ? l.none : '${extras.bins.length}', onTap: () => showSheet<void>(context, const BinsSheet())),
        SettingsRow(
          label: l.noteLines,
          value: '${extras.noteLines}',
          onTap: () async {
            final v = await showSheet<int>(
              context,
              ChoiceSheet(
                title: l.noteLines,
                choices: [
                  for (final n in const [3, 5, 8, 12]) (n, '$n'),
                ],
                selected: extras.noteLines,
              ),
            );
            if (v != null) x.update((e) => e.copyWith(noteLines: v));
          },
        ),
      ],
      DeskItem.ticket => [_Note(l.obStrikesBody), const StrikePicker()],
      DeskItem.chart => [_Note(l.ratesNote), const RatesPicker(), const SizedBox(height: 26), _Note(l.stocksNote), const StocksPicker()],
      DeskItem.phone => [
        const AccountRow(AccountKind.google),
        const AccountRow(AccountKind.microsoft),
        const SettingsRow(label: 'Discord', comingSoon: true),
        _Note(l.accountsNote),
        const SizedBox(height: 18),
        Text(l.mailImportant.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.crimson)),
        _Note(l.mailRulesNote),
        SwitchRow(
          label: l.mailMarked,
          value: extras.mailMarked,
          onChanged: (v) => x.update((e) => e.copyWith(mailMarked: v)),
        ),
        SwitchRow(
          label: l.mailFlagged,
          value: extras.mailFlagged,
          onChanged: (v) => x.update((e) => e.copyWith(mailFlagged: v)),
        ),
        SwitchRow(
          label: l.mailHighPriority,
          value: extras.mailHighPriority,
          onChanged: (v) => x.update((e) => e.copyWith(mailHighPriority: v)),
        ),
        SettingsRow(
          label: l.mailSenders,
          value: extras.mailSenders.isEmpty ? l.none : extras.mailSenders.join(', '),
          onTap: () => editText(
            l.mailSenders,
            extras.mailSenders.join(', '),
            (v) => x.update(
              (e) => e.copyWith(
                mailSenders: [
                  for (final a in v.split(RegExp(r'[,\s]+')))
                    if (a.contains('@')) a.trim().toLowerCase(),
                ],
              ),
            ),
            hint: 'relatore@uni.it, @uni.it',
            allowEmpty: true,
          ),
        ),
        SwitchRow(
          label: l.mailSubjects,
          value: extras.mailSubjects,
          onChanged: (v) => x.update((e) => e.copyWith(mailSubjects: v)),
        ),
      ],
      DeskItem.coffee => [
        SettingsRow(
          label: l.updates,
          value: switch (ref.watch(latestReleaseProvider)) {
            AsyncData(value: final r?) when r.isNewer => l.updateAvailable(r.version),
            AsyncData(value: _?) => l.updateUpToDate(appVersion),
            _ => appVersion,
          },
          onTap: () => showSheet<void>(context, const UpdateSheet()),
        ),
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
                  TextButton(
                    onPressed: () => Navigator.of(c).pop(true),
                    child: Text(l.erase, style: TextStyle(color: ChroniclesTheme.of(c).crimson)),
                  ),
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
        _Note(l.privacyNote),
        const SizedBox(height: 24),
        Center(
          child: Text('✦', style: TextStyles.body(p, size: 14, color: p.crimson)),
        ),
        const SizedBox(height: 10),
        Text(l.madeWithLove, textAlign: TextAlign.center, style: TextStyles.italic(p, size: 17)),
        const SizedBox(height: 4),
        Text(
          'Chronicles · ${l.versionLabel} $appVersion',
          textAlign: TextAlign.center,
          style: TextStyles.kicker(p, size: 10, color: p.inkSoft),
        ),
      ],
      _ => const [],
    };
  }
}

/// Inside the scissors' list the cuttings have their own margin: settings above them
/// keep the section's.
class _Padded extends StatelessWidget {
  const _Padded(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: child);
}

/// A short explanation in the section, in italic.
class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: TextStyles.italic(p, size: 14.5, color: p.inkSoft).copyWith(height: 1.4)),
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
