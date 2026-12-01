/// How to reach a printer. Saved with it; turned into a transport for each job.
sealed class PrinterAddress {
  const PrinterAddress();

  Map<String, Object?> toJson();

  /// Short, human description ("Bluetooth", "192.168.1.20").
  String get label;

  static PrinterAddress fromJson(Map<String, Object?> json) => switch (json['kind']) {
        'ble' => BleAddress(json['device']! as String),
        'tcp' => TcpAddress(json['host']! as String, port: json['port'] as int? ?? 9100),
        'system' => SystemPrinterAddress(json['url'] as String? ?? '', json['name'] as String? ?? ''),
        'pdf' => const PdfFileAddress(),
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

/// A printer of the operating system (AirPrint, Windows, CUPS), by its URL or queue
/// name; empty on Android, where the system asks each time.
class SystemPrinterAddress extends PrinterAddress {
  const SystemPrinterAddress(this.url, this.name);
  final String url;
  final String name;

  @override
  String get label => name.isEmpty ? 'Sistema' : name;

  @override
  Map<String, Object?> toJson() => {'kind': 'system', 'url': url, 'name': name};
}

/// Not a printer: the page saved as a PDF file, to keep or share.
class PdfFileAddress extends PrinterAddress {
  const PdfFileAddress();

  @override
  String get label => 'PDF';

  @override
  Map<String, Object?> toJson() => {'kind': 'pdf'};
}
