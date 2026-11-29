import 'dart:typed_data';

import 'profile.dart';
import 'protocol.dart';

/// A byte pipe to a printer: Bluetooth LE, TCP, a file... Implementations live where
/// their platform code lives (the app), so this package stays pure Dart.
abstract interface class PrinterTransport {
  Future<void> open();

  /// Largest payload accepted by a single [write] (e.g. the BLE MTU minus overhead).
  int get maxWriteLength;
  Future<void> write(Uint8List bytes);
  Future<void> close();
}

/// Thrown when a print is stopped by the user.
class PrintCancelled implements Exception {
  const PrintCancelled();
}

/// Profile + protocol + transport: everything needed to print, chosen independently.
class Printer {
  Printer({required this.profile, required this.protocol, required this.transport});

  final PrinterProfile profile;
  final PrinterProtocol protocol;
  final PrinterTransport transport;

  /// Sends the job; [onProgress] goes from 0 to 1 with the bytes written.
  /// If [isCancelled] turns true, stops between two writes and throws [PrintCancelled].
  Future<void> print(PrintJob job, {void Function(double progress)? onProgress, bool Function()? isCancelled}) async {
    final chunks = protocol.encode(job, profile);
    final total = chunks.fold<int>(0, (sum, c) => sum + c.length);
    var sent = 0;
    await transport.open();
    try {
      for (final chunk in chunks) {
        for (var i = 0; i < chunk.length; i += transport.maxWriteLength) {
          if (isCancelled?.call() ?? false) throw const PrintCancelled();
          final end = (i + transport.maxWriteLength).clamp(0, chunk.length);
          await transport.write(Uint8List.sublistView(chunk, i, end));
          sent += end - i;
          onProgress?.call(sent / total);
        }
      }
    } finally {
      await transport.close();
    }
  }
}
