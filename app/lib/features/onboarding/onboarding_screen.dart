import 'dart:async';
import 'dart:math' as math;

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accounts/accounts.dart';
import '../../core/theme/theme.dart';
import '../../core/ui/desk.dart';
import '../edition/edition_screen.dart';
import '../../core/ui/layout.dart';
import '../../core/ui/settings_widgets.dart';
import '../../dev/dev_start.dart' show devStart;
import '../../l10n/app_localizations.dart';
import '../../state/accounts_state.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/onboarding_state.dart';
import '../../state/printer_state.dart';
import '../../state/settings_state.dart';
import '../../state/sources_state.dart';
import '../settings/account_sheet.dart';
import '../settings/extras_sheets.dart' show CoverPicker;
import '../settings/pickers.dart';
import '../settings/printers_sheet.dart';

enum _Step { welcome, name, cover, agenda, accounts, weather, news, strikes, rates, games, layout, printer, ready }

/// Steps that start with a question: yes opens their setup and switches their blocks
/// on, no switches them off and goes on. The layout only opens the cuttings.
const _gates = {
  _Step.news: ['news'],
  _Step.strikes: ['strikes'],
  _Step.rates: ['rates', 'stocks'],
  _Step.games: ['game'],
  _Step.layout: <String>[],
};

/// First run, on the desk: each step brings the camera to its object (the paper for
/// the name, the calendar, the window for the weather, the printer), the words and the
/// commands sit underneath. Every step can be skipped and gone back to.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  /// Steps whose question was answered yes: their setup is showing.
  final _opened = <_Step>{};

  // Debug: CHRONICLES_START=ob<N> opens step N (simulator screenshots).
  late var _index = kDebugMode && devStart.startsWith('ob') ? (int.tryParse(devStart.substring(2)) ?? 0) : 0;
  var _forward = true;
  late final TextEditingController _name;
  final _done = <DeskItem>{};

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(editionSettingsProvider).reader);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<_Step> get _steps => [
    for (final s in _Step.values)
      if ((s != _Step.accounts || AccountKind.values.any((k) => ref.read(accountConfigProvider(k)) != null)) &&
          // The system calendar is readable on phones and on the Mac only.
          (s != _Step.agenda || const {TargetPlatform.iOS, TargetPlatform.android, TargetPlatform.macOS}.contains(defaultTargetPlatform)))
        s,
  ];

  static DeskItem? _focus(_Step s) => switch (s) {
    _Step.welcome || _Step.ready => null,
    _Step.name || _Step.cover => DeskItem.paper,
    _Step.agenda => DeskItem.calendar,
    _Step.accounts => DeskItem.phone,
    _Step.weather => DeskItem.window,
    _Step.news => DeskItem.radio,
    _Step.strikes => DeskItem.ticket,
    _Step.rates => DeskItem.chart,
    _Step.games => DeskItem.notebook,
    _Step.layout => DeskItem.scissors,
    _Step.printer => DeskItem.printer,
  };

  void _next() {
    FocusScope.of(context).unfocus();
    final step = _steps[_index];
    if (step == _Step.name) _saveName();
    if (_focus(step) != null) _done.add(_focus(step)!);
    if (_index == _steps.length - 1) {
      HapticFeedback.mediumImpact();
      ref.read(onboardingDoneProvider.notifier).complete();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _forward = true;
      _index++;
    });
  }

  /// The answer to a step's question: yes switches its blocks on and opens its setup
  /// (a step with nothing to set goes straight on); no switches them off and goes on.
  void _answer(_Step step, bool yes) {
    final layout = ref.read(editionLayoutProvider.notifier);
    for (final id in _gates[step]!) {
      layout.setEnabled(id, yes);
    }
    if (yes && step != _Step.games) {
      HapticFeedback.selectionClick();
      setState(() {
        _forward = true;
        _opened.add(step);
      });
    } else {
      _next();
    }
  }

  void _back() {
    final step = _steps[_index];
    // From a step's setup, back to its question.
    if (_opened.remove(step)) {
      HapticFeedback.selectionClick();
      setState(() => _forward = false);
      return;
    }
    if (_index == 0) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      _forward = false;
      _index--;
    });
  }

  void _saveName() {
    final name = _name.text.trim();
    if (name.isNotEmpty) ref.read(editionSettingsProvider.notifier).update((s) => s.copyWith(reader: name, title: "$name's Chronicles"));
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final steps = _steps;
    final step = steps[_index.clamp(0, steps.length - 1)];
    final settings = ref.watch(editionSettingsProvider);
    final weather = ref.watch(editionDataProvider).value?.weather.firstOrNull;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    final desk = Desk(
      focus: _focus(step),
      masthead: step == _Step.name ? (_name.text.trim().isEmpty ? 'Chronicles' : "${_name.text.trim()}'s Chronicles") : settings.title,
      day: DateTime.now().day,
      weatherCode: weather?.code ?? 2,
      done: step == _Step.ready ? {..._done} : const {},
      overview: step == _Step.ready ? null : Desk.top,
    );
    final panel = AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, a) {
        final incoming = child.key == ValueKey((step, _opened.contains(step)));
        final dir = (_forward ? 1.0 : -1.0) * (incoming ? 1 : -1);
        return FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: Offset(0.12 * dir, 0), end: Offset.zero).animate(a),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey((step, _opened.contains(step))), child: _panel(step, l)),
    );
    return PopScope(
      canPop: _index == 0 && !_opened.contains(step),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: p.paper,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: AnimatedOpacity(
                        opacity: _index == 0 ? 0 : 1,
                        duration: const Duration(milliseconds: 250),
                        child: IconButton(
                          onPressed: _index == 0 ? null : _back,
                          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                          icon: Icon(Icons.arrow_back_rounded, color: p.ink),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < steps.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              width: i == _index ? 22 : 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(color: i <= _index ? p.ink : p.ruleSoft, borderRadius: BorderRadius.circular(3)),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '${_index + 1}/${steps.length}',
                        textAlign: TextAlign.center,
                        style: TextStyles.kicker(p, size: 11, color: p.inkSoft),
                      ),
                    ),
                  ],
                ),
              ),
              if (isWide(context))
                // Desktop: the desk on the left, the step on the right.
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), child: desk),
                      ),
                      SizedBox(width: 480, child: panel),
                    ],
                  ),
                )
              else ...[
                // The desk; smaller while typing.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  height: keyboard ? 150 : (MediaQuery.sizeOf(context).height * 0.36).clamp(220, 380),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: desk,
                ),
                Expanded(child: panel),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(_Step step, AppLocalizations l) {
    if (_gates.containsKey(step) && !_opened.contains(step)) {
      final (kicker, question, body, yes, no) = switch (step) {
        _Step.news => (l.obKickerNews, l.gateNews, l.gateNewsBody, l.gateYes, l.gateNo),
        _Step.strikes => (l.obKickerStrikes, l.gateStrikes, l.gateStrikesBody, l.gateYes, l.gateNo),
        _Step.rates => (l.obKickerRates, l.gateRates, l.gateRatesBody, l.gateYes, l.gateNo),
        _Step.games => (l.obKickerGames, l.gateGames, l.gateGamesBody, l.gateYes, l.gateNo),
        _ => (l.deskLayout, l.gateLayout, l.gateLayoutBody, l.gateLayoutYes, l.gateLayoutNo),
      };
      return _Panel(kicker: kicker, title: question, body: body, primary: yes, onPrimary: () => _answer(step, true), secondary: no, onSecondary: () => _answer(step, false), secondaryOutlined: true);
    }
    return _setup(step, l);
  }

  Widget _setup(_Step step, AppLocalizations l) => switch (step) {
    _Step.welcome => _Panel(kicker: l.obKickerWelcome, title: l.obWelcomeTitle, body: l.obWelcomeBody, primary: l.obStart, onPrimary: _next),
    _Step.name => _Panel(
      kicker: l.obKickerMasthead,
      title: l.obNameTitle,
      body: l.obNameBody,
      primary: l.obNext,
      onPrimary: _next,
      onBack: _back,
      child: TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        cursorColor: ChroniclesTheme.of(context).crimson,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _next(),
        style: TextStyles.title(ChroniclesTheme.of(context), size: 22),
        decoration: InputDecoration(
          hintText: l.obNameHint,
          isDense: true,
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: ChroniclesTheme.of(context).ink, width: 1.5)),
          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: ChroniclesTheme.of(context).ink, width: 2.5)),
        ),
      ),
    ),
    _Step.cover => _Panel(kicker: l.coverLabel, title: l.obCoverTitle, body: l.obCoverBody, primary: l.obNext, onPrimary: _next, child: const CoverPicker(compact: true)),
    _Step.agenda => _AgendaPanel(onNext: _next, onBack: _back),
    _Step.accounts => _AccountsPanel(onNext: _next, onBack: _back),
    _Step.weather => _WeatherPanel(onNext: _next, onBack: _back),
    _Step.news => _Panel(kicker: l.obKickerNews, title: l.obNewsTitle, body: l.obNewsBody, primary: l.obNext, onPrimary: _next, child: const OutletPicker()),
    _Step.strikes => _Panel(kicker: l.obKickerStrikes, title: l.obStrikesTitle, body: l.obStrikesBody, primary: l.obNext, onPrimary: _next, child: const StrikePicker()),
    _Step.rates => _Panel(
      kicker: l.obKickerRates,
      title: l.obRatesTitle,
      body: l.obRatesBody,
      primary: l.obNext,
      onPrimary: _next,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RatesPicker(),
          const SizedBox(height: 22),
          Text(l.blockStocks.toUpperCase(), style: TextStyles.kicker(ChroniclesTheme.of(context), size: 11, color: ChroniclesTheme.of(context).crimson)),
          const StocksPicker(),
        ],
      ),
    ),
    _Step.games => const SizedBox.shrink(),
    _Step.layout => _LayoutPanel(onNext: _next),
    _Step.printer => _PrinterPanel(onNext: _next, onBack: _back),
    _Step.ready => _Panel(kicker: l.obKickerReady, title: l.obReadyTitle, body: l.obReadyBody, primary: l.obOpen, onPrimary: _next, accent: true),
  };
}

/// Words and commands of a step: kicker, serif title, body, an optional control, the
/// primary command and a quiet secondary one.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.kicker,
    required this.title,
    required this.body,
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.onBack,
    this.child,
    this.accent = false,
    this.secondaryOutlined = false,
  });
  final String kicker;
  final String title;
  final String body;
  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final VoidCallback? onBack;
  final Widget? child;
  final bool accent;

  /// The second command as a full button (a yes/no question), not a quiet link.
  final bool secondaryOutlined;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 18, 26, 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 34)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(width: 18, height: 2, color: p.crimson),
                    const SizedBox(width: 8),
                    Text(kicker.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.crimson)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(title, style: TextStyles.headline(p, size: 32)),
                const SizedBox(height: 10),
                Text(body, style: TextStyles.body(p, size: 15.5, color: p.inkSoft).copyWith(height: 1.5)),
                if (child != null) ...[const SizedBox(height: 18), child!],
                const SizedBox(height: 22),
                FilledButton(
                  style: accent ? FilledButton.styleFrom(backgroundColor: p.crimson, foregroundColor: Colors.white) : null,
                  onPressed: onPrimary,
                  child: Text(primary),
                ),
                if (secondaryOutlined && secondary != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: onSecondary, child: Text(secondary!)),
                  const SizedBox(height: 16),
                ] else
                SizedBox(
                  height: 46,
                  child: secondary == null
                      ? null
                      : TextButton(
                          onPressed: onSecondary,
                          style: TextButton.styleFrom(foregroundColor: p.inkSoft),
                          child: Text(secondary!),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The order of the blocks: the cuttings of today's paper, to drag and switch.
class _LayoutPanel extends StatelessWidget {
  const _LayoutPanel({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(width: 18, height: 2, color: p.crimson),
          const SizedBox(width: 8),
          Text(l.deskLayout.toUpperCase(), style: TextStyles.kicker(p, size: 11, color: p.crimson)),
        ]),
        const SizedBox(height: 10),
        Text(l.obLayoutTitle, style: TextStyles.headline(p, size: 32)),
        const SizedBox(height: 8),
        Text(l.obLayoutBody, style: TextStyles.body(p, size: 15.5, color: p.inkSoft).copyWith(height: 1.5)),
        const SizedBox(height: 10),
        const Expanded(child: EditionEditor(padding: EdgeInsets.fromLTRB(0, 4, 0, 12))),
        FilledButton(onPressed: onNext, child: Text(l.obNext)),
      ]),
    );
  }
}

class _AgendaPanel extends ConsumerWidget {
  const _AgendaPanel({required this.onNext, required this.onBack});
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final access = ref.watch(deviceAccessProvider).value;
    final granted = access != null && (access.calendar || access.reminders);
    return _Panel(
      kicker: l.obKickerAgenda,
      title: l.obAgendaTitle,
      body: l.obAgendaBody,
      primary: granted ? l.obNext : l.obAllow,
      onPrimary: granted
          ? onNext
          : () async {
              await requestDeviceAccess(ref);
              onNext();
            },
      secondary: granted ? l.obAllowed : l.obSkip,
      onSecondary: granted ? null : onNext,
    );
  }
}

class _AccountsPanel extends ConsumerWidget {
  const _AccountsPanel({required this.onNext, required this.onBack});
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final linked = ref.watch(accountsProvider);
    return _Panel(
      kicker: l.obKickerAccounts,
      title: l.obAccountsTitle,
      body: l.obAccountsBody,
      primary: linked.isEmpty ? l.obSkip : l.obNext,
      onPrimary: onNext,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in AccountKind.values)
            if (ref.watch(accountConfigProvider(kind)) != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: linked[kind] != null ? null : () => linkAccount(context, ref, kind),
                  child: Text(linked[kind] != null ? l.obLinked(linked[kind]!.email) : l.obContinueWith(kind.label)),
                ),
              ),
        ],
      ),
    );
  }
}

class _WeatherPanel extends ConsumerStatefulWidget {
  const _WeatherPanel({required this.onNext, required this.onBack});
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<_WeatherPanel> createState() => _WeatherPanelState();
}

class _WeatherPanelState extends ConsumerState<_WeatherPanel> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<PlaceMatch> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final r = await ref.read(geocodingProvider).search(text, language: Localizations.localeOf(context).languageCode);
        if (mounted) setState(() => _results = r.take(4).toList());
      } on Object {
        if (mounted) setState(() => _results = const []);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final place = ref.watch(editionSettingsProvider.select((s) => s.places.first));
    return _Panel(
      kicker: l.obKickerWeather,
      title: '${l.obWeatherTitle} ${place.name}?',
      body: l.obWeatherBody,
      primary: l.obNext,
      onPrimary: widget.onNext,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _query,
            onChanged: _search,
            cursorColor: p.crimson,
            style: TextStyles.body(p, size: 16),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: p.inkSoft),
              hintText: l.searchCity,
              isDense: true,
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.ink, width: 1.5)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.ink, width: 2.5)),
            ),
          ),
          for (final m in _results)
            SettingsRow(
              label: m.place.name,
              value: m.description,
              onTap: () {
                ref.read(editionSettingsProvider.notifier).update((s) => s.copyWith(places: [m.place]));
                // The strikes step proposes the area of the city, unless one is already set.
                final area = italianArea(m);
                final current = ref.read(extrasProvider);
                if (area != null && current.strikeRegions.isEmpty && current.strikeProvinces.isEmpty) {
                  ref.read(extrasProvider.notifier).update((e) => area.$2.isEmpty ? e.copyWith(strikeRegions: [area.$1]) : e.copyWith(strikeProvinces: [area.$2]));
                }
                _query.clear();
                FocusScope.of(context).unfocus();
                setState(() => _results = const []);
              },
            ),
        ],
      ),
    );
  }
}

class _PrinterPanel extends ConsumerWidget {
  const _PrinterPanel({required this.onNext, required this.onBack});
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final real = ref.watch(printersProvider).printers.where((x) => !x.simulated).toList();
    return _Panel(
      kicker: l.obKickerPrinter,
      title: real.isEmpty ? l.obPrinterTitle : real.last.name,
      body: l.obPrinterBody,
      primary: real.isEmpty ? l.obSearchPrinters : l.obNext,
      onPrimary: real.isEmpty ? () => showSheet<void>(context, const PrintersSheet()) : onNext,
      secondary: real.isEmpty ? l.obLater : null,
      onSecondary: onNext,
    );
  }
}
