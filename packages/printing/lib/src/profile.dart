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
  });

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
      );
}

/// Built-in profiles for the common generic printers.
abstract final class Profiles {
  static const generic58 = PrinterProfile(id: 'generic-58', name: 'Termica 58 mm', widthDots: 384, protocol: 'escpos');
  static const generic80 = PrinterProfile(id: 'generic-80', name: 'Termica 80 mm', widthDots: 576, protocol: 'escpos', supportsCut: true);

  static const label58 = PrinterProfile(id: 'label-58', name: 'Etichette 58 mm', widthDots: 384, protocol: 'tspl');
  static const label80 = PrinterProfile(id: 'label-80', name: 'Etichette 80 mm', widthDots: 576, protocol: 'tspl');

  static const all = [generic58, generic80, label58, label80];
}
