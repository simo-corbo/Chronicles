import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../printing/address.dart';
import '../printing/ble_transport.dart';
import '../printing/simulated_transport.dart';
import '../printing/tcp_transport.dart';
import '../printing/universal_ble_link.dart';
import '../storage/local_store.dart';

/// The protocols the app can speak. A new printer family = one more entry.
final protocolRegistryProvider = Provider<ProtocolRegistry>((_) => ProtocolRegistry([const EscPosProtocol(), const TsplProtocol(), const LabelnizeProtocol()]));

/// What a printer is, for how the paper comes out of it on screen: a counter receipt
/// printer, a small portable one, a label printer, an office printer, or a PDF file.
enum PrinterKind {
  receipt,
  pocket,
  label,
  office,
  pdf;

  /// Thermal printers take the receipt raster; office printers and PDF take a page.
  bool get thermal => this == receipt || this == pocket || this == label;

  static PrinterKind byName(String? name, PrinterProfile profile) =>
      values.where((k) => k.name == name).firstOrNull ?? (profile.widthDots >= 500 ? receipt : pocket);
}

/// A printer the user added: which model it is and how to reach it.
class PrinterSetup {
  PrinterSetup({required this.name, required this.profile, required this.address, PrinterKind? kind})
      : kind = kind ?? PrinterKind.byName(null, profile);
  final String name;
  final PrinterProfile profile;
  final PrinterAddress address;
  final PrinterKind kind;

  bool get simulated => address is SimulatedAddress;

  PrinterSetup withKind(PrinterKind kind) => PrinterSetup(name: name, profile: profile, address: address, kind: kind);

  Map<String, Object?> toJson() => {'name': name, 'profile': profile.toJson(), 'address': address.toJson(), 'kind': kind.name};

  factory PrinterSetup.fromJson(Map<String, Object?> json) {
    final profile = PrinterProfile.fromJson(Map<String, Object?>.from(json['profile']! as Map));
    return PrinterSetup(
      name: json['name']! as String,
      profile: profile,
      address: PrinterAddress.fromJson(Map<String, Object?>.from(json['address']! as Map)),
      kind: PrinterKind.byName(json['kind'] as String?, profile),
    );
  }
}

/// Address → a fresh transport for one job. Tests replace it with a recording one.
final transportFactoryProvider = Provider<PrinterTransport Function(PrinterAddress)>(
  (_) => (address) => switch (address) {
        BleAddress(:final deviceId) => BleTransport(const UniversalBleLink(), deviceId),
        TcpAddress(:final host, :final port) => TcpTransport(host, port: port),
        SimulatedAddress() => SimulatedTransport(),
        // Pages, not receipts: they go through the system (printing/document_printer.dart).
        SystemPrinterAddress() || PdfFileAddress() => throw UnsupportedError('page printer'),
      },
);

/// The printers known to the app and the one in use, kept on the phone.
/// Debug builds also list a simulated 58 mm printer, never saved.
class PrintersState {
  const PrintersState({this.printers = const [], this.selected});
  final List<PrinterSetup> printers;
  final int? selected;

  PrinterSetup? get current => selected == null || selected! >= printers.length ? null : printers[selected!];
}

final printersProvider = NotifierProvider<PrintersNotifier, PrintersState>(PrintersNotifier.new);

class PrintersNotifier extends Notifier<PrintersState> {
  static final _simulated = PrinterSetup(name: 'Stampante simulata', profile: Profiles.generic58, address: const SimulatedAddress());
  static const _key = StoreKeys.printers;

  List<PrinterSetup> get _builtIn => kDebugMode ? [_simulated] : const [];

  @override
  PrintersState build() {
    final saved = restore<(List<PrinterSetup>, int?)>(
      ref,
      _key,
      decode: (json) => (
        [for (final p in json['printers']! as List<Object?>) PrinterSetup.fromJson(Map<String, Object?>.from(p! as Map))],
        json['selected'] as int?,
      ),
      fallback: () => (const <PrinterSetup>[], null),
    );
    final all = [..._builtIn, ...saved.$1];
    final selected = saved.$2 != null && saved.$2! < all.length ? saved.$2 : (all.isEmpty ? null : 0);
    return PrintersState(printers: all, selected: selected);
  }

  void _save(PrintersState next) {
    state = next;
    ref.read(storeProvider).write(_key, {
      'printers': [for (final p in next.printers) if (!p.simulated) p.toJson()],
      'selected': next.selected,
    });
  }

  void add(PrinterSetup printer) => _save(PrintersState(printers: [...state.printers, printer], selected: state.printers.length));
  void select(int index) => _save(PrintersState(printers: state.printers, selected: index));

  /// How dark printer [index] prints, 0 (light) to 3 (darkest); kept with it.
  void setDarkness(int index, int darkness) => _save(PrintersState(
        printers: [
          for (final (i, p) in state.printers.indexed) i == index ? PrinterSetup(name: p.name, profile: p.profile.withDarkness(darkness), address: p.address, kind: p.kind) : p,
        ],
        selected: state.selected,
      ));

  void setKind(int index, PrinterKind kind) => _save(PrintersState(printers: [for (final (i, p) in state.printers.indexed) i == index ? p.withKind(kind) : p], selected: state.selected));

  void remove(int index) {
    if (state.printers[index].simulated) return;
    final printers = [...state.printers]..removeAt(index);
    final sel = state.selected;
    _save(PrintersState(
      printers: printers,
      selected: printers.isEmpty ? null : (sel == null || sel == index ? 0 : (sel > index ? sel - 1 : sel)),
    ));
  }
}

/// The paper the edition is laid out for: the selected printer, or 58 mm by default.
final paperProfileProvider = Provider<PrinterProfile>((ref) => ref.watch(printersProvider).current?.profile ?? Profiles.generic58);
