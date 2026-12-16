/// What the app needs to know about a printer model. New printers are new profiles,
/// not new code, unless they speak a protocol that is not registered yet.
class PrinterProfile {
  const PrinterProfile({
    required this.id,
    required this.name,
    required this.widthDots,
    required this.protocol,
    this.dpi = 203,
    this.bandHeight = 128,
    this.feedLinesAfter = 4,
    this.supportsCut = false,
    int? paperWidthMm,
  }) : paperWidthMm = paperWidthMm ?? (widthDots <= 384 ? 58 : 80);

  final String id;
  final String name;

  /// Printable width in dots (384 for 58 mm paper, 576 for 80 mm at 203 dpi).
  final int widthDots;

  /// Id of a [PrinterProtocol] registered in the [ProtocolRegistry].
  final String protocol;
  final int dpi;

  /// Rows sent per raster command: small enough for cheap printers' buffers.
  final int bandHeight;
  final int feedLinesAfter;
  final bool supportsCut;

  /// Width of the paper roll, wider than what is printed; 58 or 80 mm unless the model says.
  final int paperWidthMm;

  double get dotsPerMm => dpi / 25.4;
  double get printableWidthMm => widthDots / dotsPerMm;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'widthDots': widthDots,
    'protocol': protocol,
    'dpi': dpi,
    'bandHeight': bandHeight,
    'feedLinesAfter': feedLinesAfter,
    'supportsCut': supportsCut,
    'paperWidthMm': paperWidthMm,
  };

  factory PrinterProfile.fromJson(Map<String, Object?> json) => PrinterProfile(
    id: json['id']! as String,
    name: json['name']! as String,
    widthDots: json['widthDots']! as int,
    protocol: json['protocol']! as String,
    dpi: json['dpi'] as int? ?? 203,
    bandHeight: json['bandHeight'] as int? ?? 128,
    feedLinesAfter: json['feedLinesAfter'] as int? ?? 4,
    supportsCut: json['supportsCut'] as bool? ?? false,
    paperWidthMm: json['paperWidthMm'] as int?,
  );
}

/// Built-in profiles: the common generic printers, and models that need their own.
abstract final class Profiles {
  static const generic58 = PrinterProfile(id: 'generic-58', name: 'Termica 58 mm', widthDots: 384, protocol: 'escpos');
  static const generic80 = PrinterProfile(id: 'generic-80', name: 'Termica 80 mm', widthDots: 576, protocol: 'escpos', supportsCut: true);

  static const label58 = PrinterProfile(id: 'label-58', name: 'Etichette 58 mm', widthDots: 384, protocol: 'tspl');
  static const label80 = PrinterProfile(id: 'label-80', name: 'Etichette 80 mm', widthDots: 576, protocol: 'tspl');

  /// ETIKEZ PM290C and the other printers of the Labelnize app: 54 mm sticker paper.
  static const pm290c = PrinterProfile(id: 'pm290c', name: 'PM290C', widthDots: 384, protocol: 'labelnize', paperWidthMm: 54);

  static const all = [generic58, generic80, label58, label80, pm290c];

  /// Models recognised by the name they give themselves over Bluetooth.
  static const _byName = [('PM290', pm290c)];

  /// The profile of a model that needs its own, from its Bluetooth name; null for any
  /// other printer, which is set up as a generic one.
  static PrinterProfile? forDeviceName(String name) {
    final n = name.trim().toUpperCase();
    return _byName.where((m) => n.startsWith(m.$1)).firstOrNull?.$2;
  }
}
