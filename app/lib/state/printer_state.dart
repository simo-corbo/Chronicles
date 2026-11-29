import 'package:chronicles_printing/chronicles_printing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../printing/simulated_transport.dart';

/// The protocols the app can speak. A new printer family = one more entry.
final protocolRegistryProvider = Provider<ProtocolRegistry>((_) => ProtocolRegistry([const EscPosProtocol()]));

/// A printer the user added: which model it is and how to reach it.
class PrinterSetup {
  const PrinterSetup({required this.name, required this.profile, required this.connect, this.simulated = false});
  final String name;
  final PrinterProfile profile;

  /// Opens a fresh transport for each job (Bluetooth, TCP...).
  final PrinterTransport Function() connect;
  final bool simulated;
}

/// The printers known to the app and the one in use. Real transports (Bluetooth LE,
/// TCP 9100) plug in here; until then debug builds get a simulated 58 mm printer.
class PrintersState {
  const PrintersState({this.printers = const [], this.selected});
  final List<PrinterSetup> printers;
  final int? selected;

  PrinterSetup? get current => selected == null || selected! >= printers.length ? null : printers[selected!];
}

final printersProvider = NotifierProvider<PrintersNotifier, PrintersState>(PrintersNotifier.new);

class PrintersNotifier extends Notifier<PrintersState> {
  @override
  PrintersState build() => kDebugMode
      ? PrintersState(printers: [
          PrinterSetup(name: 'Stampante simulata', profile: Profiles.generic58, connect: SimulatedTransport.new, simulated: true),
        ], selected: 0)
      : const PrintersState();

  void add(PrinterSetup printer) => state = PrintersState(printers: [...state.printers, printer], selected: state.printers.length);
  void select(int index) => state = PrintersState(printers: state.printers, selected: index);
}

/// The paper the preview is laid out for: the selected printer, or 58 mm by default.
final paperProfileProvider = Provider<PrinterProfile>((ref) => ref.watch(printersProvider).current?.profile ?? Profiles.generic58);
