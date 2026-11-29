/// How to reach a printer. Saved with it; turned into a transport for each job.
sealed class PrinterAddress {
  const PrinterAddress();

  Map<String, Object?> toJson();

  /// Short, human description ("Bluetooth", "192.168.1.20").
  String get label;

  static PrinterAddress fromJson(Map<String, Object?> json) => switch (json['kind']) {
        'ble' => BleAddress(json['device']! as String),
        'tcp' => TcpAddress(json['host']! as String, port: json['port'] as int? ?? 9100),
        _ => const SimulatedAddress(),
      };
}

/// A Bluetooth LE printer, by the platform's device id (MAC on Android, UUID on iOS).
class BleAddress extends PrinterAddress {
  const BleAddress(this.deviceId);
  final String deviceId;

  @override
  String get label => 'Bluetooth';

  @override
  Map<String, Object?> toJson() => {'kind': 'ble', 'device': deviceId};
}

/// A network printer speaking raw TCP (port 9100, "JetDirect").
class TcpAddress extends PrinterAddress {
  const TcpAddress(this.host, {this.port = 9100});
  final String host;
  final int port;

  @override
  String get label => port == 9100 ? host : '$host:$port';

  @override
  Map<String, Object?> toJson() => {'kind': 'tcp', 'host': host, 'port': port};
}

/// Debug builds only: accepts the bytes and discards them.
class SimulatedAddress extends PrinterAddress {
  const SimulatedAddress();

  @override
  String get label => 'Simulata';

  @override
  Map<String, Object?> toJson() => {'kind': 'simulated'};
}
