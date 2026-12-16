import 'dart:async';
import 'dart:io';

import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../core/theme/theme.dart';
import '../../core/ui/settings_widgets.dart';
import '../../core/ui/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../printing/address.dart';
import '../../printing/universal_ble_link.dart';
import '../../state/printer_state.dart';
import '../print/print_theatre.dart';

/// Scanner used by the sheet; tests replace it.
final bleScannerProvider = Provider<BleScanner>((_) => const BleScanner());

int paperMm(PrinterProfile p) => p.paperWidthMm;

/// Printers: the saved ones (tap to use, swipe to remove), the ones nearby over
/// Bluetooth, and network printers by IP address.
class PrintersSheet extends ConsumerStatefulWidget {
  const PrintersSheet({super.key});

  @override
  ConsumerState<PrintersSheet> createState() => _PrintersSheetState();
}

class _PrintersSheetState extends ConsumerState<PrintersSheet> {
  BluetoothState? _bt;
  List<NearbyPrinter> _nearby = const [];
  StreamSubscription<List<NearbyPrinter>>? _scan;
  final _ip = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  Future<void> _startScan() async {
    final scanner = ref.read(bleScannerProvider);
    final state = await scanner.state();
    if (!mounted) return;
    setState(() => _bt = state);
    if (state != BluetoothState.ready && state != BluetoothState.unknown) return;
    _scan = scanner.scan().listen(
      (found) {
        if (mounted) setState(() => _nearby = found);
      },
      onError: (_) {
        if (mounted) setState(() => _bt = BluetoothState.unauthorized);
      },
    );
    // Scans are short: battery and radio are shared with everything else.
    Future<void>.delayed(const Duration(seconds: 20), () => _scan?.cancel());
  }

  @override
  void dispose() {
    _scan?.cancel();
    _ip.dispose();
    super.dispose();
  }

  Future<void> _add(String suggestedName, PrinterAddress address, {int defaultMm = 58, PrinterProfile? model}) async {
    final setup = await showSheet<PrinterSetup>(context, _AddPrinterSheet(name: suggestedName, address: address, defaultMm: defaultMm, model: model));
    if (setup != null) ref.read(printersProvider.notifier).add(setup);
  }

  /// A printer of the system: the platform's picker (AirPrint) or the installed list
  /// (Mac, Windows, Linux); on Android the system asks at each print.
  Future<void> _addOffice() async {
    final l = AppLocalizations.of(context);
    void add(String url, String name) => ref
        .read(printersProvider.notifier)
        .add(PrinterSetup(name: name.isEmpty ? l.addOfficePrinter : name, profile: Profiles.generic80, address: SystemPrinterAddress(url, name), kind: PrinterKind.office));
    if (!kIsWeb && Platform.isAndroid) return add('', '');
    final printer = await Printing.pickPrinter(context: context, title: l.addOfficePrinter);
    if (printer != null) add(printer.url, printer.name);
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider);
    final saved = {
      for (final s in printers.printers)
        if (s.address case BleAddress(:final deviceId)) deviceId,
    };

    final btNote = switch (_bt) {
      BluetoothState.off => l.btOff,
      BluetoothState.unauthorized => l.btDenied,
      BluetoothState.unsupported => l.btUnsupported,
      _ => null,
    };

    return ListView(
      controller: PrimaryScrollController.of(context),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader(title: l.printers, onClose: () => Navigator.of(context).pop()),
        const SizedBox(height: 16),
        SettingsGroup(
          title: l.yourPrinters,
          children: [
            if (printers.printers.isEmpty) SettingsRow(label: l.noPrinter),
            for (final (i, s) in printers.printers.indexed)
              Dismissible(
                key: ValueKey('${s.name}-$i'),
                direction: s.simulated ? DismissDirection.none : DismissDirection.endToStart,
                background: Container(
                  color: p.crimson,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: Text(
                    l.remove,
                    style: TextStyles.body(p, size: 15, color: Colors.white).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                onDismissed: (_) => ref.read(printersProvider.notifier).remove(i),
                child: _PrinterRow(
                  name: s.name,
                  subtitle: s.kind.thermal ? '${printerKindName(l, s.kind)} · ${l.printerSubtitle(paperMm(s.profile), s.address.label)}' : printerKindName(l, s.kind),
                  selected: i == printers.selected,
                  onTap: () => ref.read(printersProvider.notifier).select(i),
                ),
              ),
          ],
        ),
        SettingsGroup(
          title: l.nearby,
          footer: btNote,
          children: [
            if (btNote == null && _nearby.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: p.inkSoft)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_scan == null ? l.searching : l.noneNearby, style: TextStyles.body(p, size: 14, color: p.inkSoft)),
                    ),
                  ],
                ),
              ),
            if (btNote != null) SettingsRow(label: 'Bluetooth', value: '—'),
            for (final d in _nearby)
              SettingsRow(
                label: d.name,
                value: saved.contains(d.deviceId) ? '✓' : _signal(d.rssi),
                onTap: saved.contains(d.deviceId) ? null : () => _add(d.name, BleAddress(d.deviceId), model: Profiles.forDeviceName(d.name)),
              ),
          ],
        ),
        SettingsGroup(
          title: l.otherPrinters,
          footer: !kIsWeb && Platform.isAndroid ? l.addOfficeAndroid : null,
          children: [
            SettingsRow(label: l.addOfficePrinter, value: l.addOfficeNote, onTap: _addOffice),
            SettingsRow(
              label: l.addPdf,
              value: l.addPdfNote,
              onTap: printers.printers.any((s) => s.kind == PrinterKind.pdf)
                  ? null
                  : () => ref.read(printersProvider.notifier).add(PrinterSetup(name: l.addPdf, profile: Profiles.generic80, address: const PdfFileAddress(), kind: PrinterKind.pdf)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.onNetwork,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ip,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyles.body(p, size: 15.5),
                      decoration: InputDecoration.collapsed(
                        hintText: l.ipAddress,
                        hintStyle: TextStyles.body(p, size: 15.5, color: p.inkSoft),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final host = _ip.text.trim();
                      if (host.isEmpty) return;
                      final parts = host.split(':');
                      _add(parts.first, TcpAddress(parts.first, port: parts.length > 1 ? int.tryParse(parts[1]) ?? 9100 : 9100), defaultMm: 80);
                    },
                    child: Text(
                      l.add,
                      style: TextStyle(color: p.cobalt, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _signal(int? rssi) {
    if (rssi == null) return '';
    final bars = rssi > -60 ? 3 : (rssi > -75 ? 2 : 1);
    return '${'●' * bars}${'○' * (3 - bars)}';
  }
}

class _PrinterRow extends StatelessWidget {
  const _PrinterRow({required this.name, required this.subtitle, required this.selected, required this.onTap});
  final String name;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyles.body(p, size: 15.5).copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyles.body(p, size: 13, color: p.inkSoft)),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: Icon(Icons.check_rounded, color: p.cobalt, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name and paper width of a printer being added. A model the app recognises by its
/// name brings its own paper and way of printing; any other printer is generic.
class _AddPrinterSheet extends StatefulWidget {
  const _AddPrinterSheet({required this.name, required this.address, required this.defaultMm, this.model});
  final String name;
  final PrinterAddress address;
  final int defaultMm;
  final PrinterProfile? model;

  @override
  State<_AddPrinterSheet> createState() => _AddPrinterSheetState();
}

class _AddPrinterSheetState extends State<_AddPrinterSheet> {
  late final _name = TextEditingController(text: widget.name);
  late int _mm = widget.defaultMm;
  late PrinterKind _kind = widget.defaultMm == 80 ? PrinterKind.receipt : PrinterKind.pocket;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ChroniclesTheme.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(title: l.addPrinterTitle, overline: widget.address.label, onClose: () => Navigator.of(context).pop()),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            style: TextStyles.body(p, size: 17),
            decoration: InputDecoration(
              labelText: l.printerName,
              filled: true,
              fillColor: p.tint.withValues(alpha: 0.6),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          Kicker(l.printerKind),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in const [PrinterKind.receipt, PrinterKind.pocket, PrinterKind.label])
                ChoiceChip(label: Text(printerKindName(l, k)), selected: _kind == k, onSelected: (_) => setState(() => _kind = k)),
            ],
          ),
          const SizedBox(height: 16),
          Kicker(l.paper),
          const SizedBox(height: 8),
          if (widget.model case final model?)
            Text(l.printerModelKnown(model.name, model.paperWidthMm), key: const ValueKey('printer-model'), style: TextStyles.body(p, size: 15))
          else
            SegmentedButton<int>(
              segments: [
                for (final mm in const [58, 80]) ButtonSegment(value: mm, label: Text(l.paperMm(mm))),
              ],
              selected: {_mm},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _mm = s.first),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              PrinterSetup(
                name: _name.text.trim().isEmpty ? widget.name : _name.text.trim(),
                // A recognised model prints its own way; otherwise label printers speak
                // TSPL and the others ESC/POS.
                profile: widget.model ?? (_kind == PrinterKind.label ? (_mm == 58 ? Profiles.label58 : Profiles.label80) : (_mm == 58 ? Profiles.generic58 : Profiles.generic80)),
                address: widget.address,
                kind: _kind,
              ),
            ),
            child: Text(l.add),
          ),
        ],
      ),
    );
  }
}
