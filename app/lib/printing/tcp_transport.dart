import 'dart:io';
import 'dart:typed_data';

import 'package:chronicles_printing/chronicles_printing.dart';

/// Raw TCP to a network printer (port 9100). Bytes go out as they are.
class TcpTransport implements PrinterTransport {
  TcpTransport(this.host, {this.port = 9100, this.timeout = const Duration(seconds: 5)});

  final String host;
  final int port;
  final Duration timeout;
  Socket? _socket;

  @override
  int get maxWriteLength => 4096;

  @override
  Future<void> open() async => _socket = await Socket.connect(host, port, timeout: timeout);

  @override
  Future<void> write(Uint8List bytes) async {
    final s = _socket ?? (throw StateError('not open'));
    s.add(bytes);
    await s.flush();
  }

  @override
  Future<void> close() async {
    await _socket?.close();
    _socket = null;
  }
}
