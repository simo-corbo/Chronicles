import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'geocoding.dart';
import 'http.dart';
import 'weather.dart';

// ---------------------------------------------------------------------------------
// Air quality and pollen (Open-Meteo, CAMS Europe; free, no key).

class AirQuality {
  const AirQuality({required this.europeanAqi, required this.pollen});

  /// Daily maximum of the European AQI (0–20 good … 100+ extremely poor).
  final int? europeanAqi;

  /// Pollen type → daily maximum, grains/m³; only types present that day.
  final Map<String, double> pollen;

  /// `good`, `fair`, `moderate`, `poor`, `veryPoor`, `extremelyPoor`.
  String? get aqiLevel => switch (europeanAqi) {
        null => null,
        <= 20 => 'good',
        <= 40 => 'fair',
        <= 60 => 'moderate',
        <= 80 => 'poor',
        <= 100 => 'veryPoor',
        _ => 'extremelyPoor',
      };

  /// Pollen worth printing (moderate or more), highest first: `grass` → `high`.
  List<(String, String)> get notablePollen {
    // Rough thresholds per type, grains/m³ (moderate, high).
    const thresholds = {'grass': (20, 50), 'birch': (30, 100), 'alder': (30, 100), 'olive': (30, 100), 'mugwort': (10, 30), 'ragweed': (10, 30)};
    final out = <(String, String, double)>[];
    for (final MapEntry(:key, :value) in pollen.entries) {
      final (moderate, high) = thresholds[key] ?? (30, 100);
      if (value >= high) {
        out.add((key, 'high', value));
      } else if (value >= moderate) {
        out.add((key, 'moderate', value));
      }
    }
    out.sort((a, b) => b.$3.compareTo(a.$3));
    return [for (final (k, l, _) in out) (k, l)];
  }
}

class OpenMeteoAir {
  OpenMeteoAir(this.client);
  final http.Client client;
  static const _pollen = ['alder', 'birch', 'grass', 'mugwort', 'olive', 'ragweed'];

  Future<AirQuality> day(Place place, DateTime date) async {
    final d = isoDate(date);
    final uri = Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
      'latitude': place.latitude.toStringAsFixed(2),
      'longitude': place.longitude.toStringAsFixed(2),
      'hourly': ['european_aqi', for (final p in _pollen) '${p}_pollen'].join(','),
      'timezone': 'auto',
      'start_date': d,
      'end_date': d,
    });
    final json = await fetchJson(client, uri, 'air');
    final h = json['hourly'] as Map<String, Object?>? ?? const {};
    double? max(String key) {
      final values = [for (final v in (h[key] as List? ?? const [])) if (v is num) v.toDouble()];
      return values.isEmpty ? null : values.reduce(math.max);
    }

    return AirQuality(
      europeanAqi: max('european_aqi')?.round(),
      pollen: {for (final p in _pollen) if ((max('${p}_pollen') ?? 0) > 0) p: max('${p}_pollen')!},
    );
  }
}

// ---------------------------------------------------------------------------------
// Moon phase, computed (no network).

/// Phase 0..1 (0 new, 0.25 first quarter, 0.5 full, 0.75 last quarter) at [t].
double moonPhase(DateTime t) {
  const synodic = 29.530588853;
  final reference = DateTime.utc(2000, 1, 6, 18, 14); // a new moon
  final days = t.toUtc().difference(reference).inMinutes / 1440;
  final p = (days / synodic) % 1;
  return p < 0 ? p + 1 : p;
}

/// `new`, `waxingCrescent`, `firstQuarter`, `waxingGibbous`, `full`, `waningGibbous`,
/// `lastQuarter`, `waningCrescent`.
String moonPhaseName(double phase) {
  const names = ['new', 'waxingCrescent', 'firstQuarter', 'waxingGibbous', 'full', 'waningGibbous', 'lastQuarter', 'waningCrescent'];
  return names[((phase * 8) + 0.5).floor() % 8];
}

// ---------------------------------------------------------------------------------
// Exchange rates (Frankfurter, European Central Bank reference rates; free, no key).

class Rate {
  const Rate(this.currency, this.value, this.previous);
  final String currency;
  final double value;

  /// The previous working day's rate, for the arrow.
  final double? previous;
}

class Rates {
  const Rates({required this.base, required this.date, required this.rates});
  final String base;

  /// The ECB publishes on working days: the date of the latest rates.
  final DateTime date;
  final List<Rate> rates;
}

class FrankfurterRates {
  FrankfurterRates(this.client);
  final http.Client client;

  Future<Rates> latest(String base, List<String> symbols) async {
    Future<Map<String, Object?>> at(String path) =>
        fetchJson(client, Uri.https('api.frankfurter.dev', '/v1/$path', {'base': base, 'symbols': symbols.join(',')}), 'rates');
    final now = await at('latest');
    final date = DateTime.parse(now['date']! as String);
    // Asking for the day before returns the closest earlier working day.
    final before = await at(isoDate(date.subtract(const Duration(days: 1))));
    final cur = (now['rates'] as Map).cast<String, num>(), prev = (before['rates'] as Map? ?? const {}).cast<String, num>();
    return Rates(base: base, date: date, rates: [
      for (final s in symbols)
        if (cur[s] != null) Rate(s, cur[s]!.toDouble(), prev[s]?.toDouble()),
    ]);
  }
}

// ---------------------------------------------------------------------------------
// Strikes in Italy (Ministero delle Infrastrutture e dei Trasporti, public RSS).

class Strike {
  const Strike({required this.start, required this.end, required this.sector, required this.relevance, required this.region, required this.mode, required this.category, this.province = ''});
  final DateTime start;
  final DateTime end;

  /// `Generale`, `Ferroviario`, `Aereo`, `Trasporto pubblico locale`...
  final String sector;

  /// `Nazionale`, `Regionale`, `Provinciale`, `Locale`.
  final String relevance;
  final String region;

  /// `Milano`, `Tutte`...
  final String province;

  /// How long, as published: "INTERA GIORNATA", "DALLE 9.00 ALLE 17.00"...
  final String mode;
  final String category;

  bool get national => relevance.toLowerCase().startsWith('naz');
}

class MitStrikes {
  MitStrikes(this.client);
  final http.Client client;
  static final feed = Uri.parse('https://scioperi.mit.gov.it/mit2/public/scioperi/rss');

  /// Strikes starting from [from] to [to] (inclusive days): national ones, those of
  /// [regions], those of [provinces], and region-wide ones of a chosen province's region.
  Future<List<Strike>> between(DateTime from, DateTime to, {List<String> regions = const [], List<String> provinces = const []}) async {
    final provinceRegions = [
      for (final p in provinces)
        for (final MapEntry(key: r, value: ps) in italianProvinces.entries)
          if (ps.any((x) => placeKey(x) == placeKey(p))) r,
    ];
    final res = await fetch(client, feed, 'strikes');
    return parseStrikes(utf8.decode(res.bodyBytes, allowMalformed: true)).where((s) {
      final day = DateTime(s.start.year, s.start.month, s.start.day);
      final inRange = !day.isBefore(DateTime(from.year, from.month, from.day)) && !day.isAfter(DateTime(to.year, to.month, to.day));
      bool has(String field, String wanted) => wanted.trim().isNotEmpty && placeKey(field).contains(placeKey(wanted));
      final regionWide = s.province.isEmpty || placeKey(s.province) == 'tutte';
      final where = s.national ||
          regions.any((r) => has(s.region, r)) ||
          provinces.any((p) => has(s.province, p)) ||
          (regionWide && provinceRegions.any((r) => has(s.region, r)));
      return inRange && where;
    }).toList();
  }
}

/// Letters only, lower case: "Emilia-Romagna" and "emilia romagna" compare equal.
String placeKey(String name) => name.toLowerCase().replaceAll(RegExp(r'[^a-zà-ÿ]'), '');

/// Italian regions and their provinces, as the strike calendar names them.
const italianProvinces = <String, List<String>>{
  'Abruzzo': ["L'Aquila", 'Chieti', 'Pescara', 'Teramo'],
  'Basilicata': ['Matera', 'Potenza'],
  'Calabria': ['Catanzaro', 'Cosenza', 'Crotone', 'Reggio Calabria', 'Vibo Valentia'],
  'Campania': ['Avellino', 'Benevento', 'Caserta', 'Napoli', 'Salerno'],
  'Emilia-Romagna': ['Bologna', 'Ferrara', 'Forlì-Cesena', 'Modena', 'Parma', 'Piacenza', 'Ravenna', 'Reggio Emilia', 'Rimini'],
  'Friuli-Venezia Giulia': ['Gorizia', 'Pordenone', 'Trieste', 'Udine'],
  'Lazio': ['Frosinone', 'Latina', 'Rieti', 'Roma', 'Viterbo'],
  'Liguria': ['Genova', 'Imperia', 'La Spezia', 'Savona'],
  'Lombardia': ['Bergamo', 'Brescia', 'Como', 'Cremona', 'Lecco', 'Lodi', 'Mantova', 'Milano', 'Monza e Brianza', 'Pavia', 'Sondrio', 'Varese'],
  'Marche': ['Ancona', 'Ascoli Piceno', 'Fermo', 'Macerata', 'Pesaro e Urbino'],
  'Molise': ['Campobasso', 'Isernia'],
  'Piemonte': ['Alessandria', 'Asti', 'Biella', 'Cuneo', 'Novara', 'Torino', 'Verbano-Cusio-Ossola', 'Vercelli'],
  'Puglia': ['Bari', 'Barletta-Andria-Trani', 'Brindisi', 'Foggia', 'Lecce', 'Taranto'],
  'Sardegna': ['Cagliari', 'Nuoro', 'Oristano', 'Sassari', 'Sud Sardegna'],
  'Sicilia': ['Agrigento', 'Caltanissetta', 'Catania', 'Enna', 'Messina', 'Palermo', 'Ragusa', 'Siracusa', 'Trapani'],
  'Toscana': ['Arezzo', 'Firenze', 'Grosseto', 'Livorno', 'Lucca', 'Massa-Carrara', 'Pisa', 'Pistoia', 'Prato', 'Siena'],
  'Trentino-Alto Adige': ['Bolzano', 'Trento'],
  'Umbria': ['Perugia', 'Terni'],
  "Valle d'Aosta": ['Aosta'],
  'Veneto': ['Belluno', 'Padova', 'Rovigo', 'Treviso', 'Venezia', 'Verona', 'Vicenza'],
};

/// The region and province of [match] as written in [italianProvinces], when it is in Italy.
(String, String)? italianArea(PlaceMatch match) {
  if (match.countryCode != 'IT' || match.region == null) return null;
  final region = italianProvinces.keys.where((r) => placeKey(r) == placeKey(match.region!)).firstOrNull;
  if (region == null) return null;
  final key = placeKey(match.province ?? '');
  bool named(String p) => key.contains(placeKey(p)) || (p.split(' ').first.length >= 4 && key.contains(placeKey(p.split(' ').first)));
  final province = key.isEmpty ? null : italianProvinces[region]!.where(named).firstOrNull;
  return (region, province ?? '');
}

List<Strike> parseStrikes(String xml) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(xml);
  } on XmlException {
    throw const SourceException('strikes', 'invalid feed');
  }
  DateTime? date(String? v) {
    final m = RegExp(r'(\d{2})/(\d{2})/(\d{4})').firstMatch(v ?? '');
    return m == null ? null : DateTime(int.parse(m.group(3)!), int.parse(m.group(2)!), int.parse(m.group(1)!));
  }

  final out = <Strike>[];
  for (final item in doc.findAllElements('item')) {
    final desc = item.getElement('description')?.innerText ?? '';
    final fields = <String, String>{};
    final lines = desc.split(RegExp(r'<br\s*/?>'));
    for (final line in lines) {
      final i = line.indexOf(':');
      if (i > 0) fields[line.substring(0, i).trim().toLowerCase()] = line.substring(i + 1).trim();
    }
    final title = item.getElement('title')?.innerText ?? '';
    final start = date(title);
    if (start == null) continue;
    String clean(String? s) => (s ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    out.add(Strike(
      start: start,
      end: date(fields['data fine']) ?? start,
      sector: clean(fields['settore']),
      relevance: clean(fields['rilevanza']),
      region: clean(fields['regione']),
      mode: clean(fields['modalità'] ?? fields['modalita']),
      category: clean(fields['categoria interessata']),
      province: clean(fields['provincia']),
    ));
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

// ---------------------------------------------------------------------------------
// A painting a day (Art Institute of Chicago, public-domain works, CC0 images, no key).

class ArtInstitutePaintings {
  ArtInstitutePaintings(this.client);
  final http.Client client;
  static const _total = 2000;

  /// The same painting for everybody on the same day.
  Future<({Uri image, String title, String artist, String date})?> forDay(DateTime day) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final page = 1 + (stableHash('painting-${isoDate(day)}-$attempt') % _total);
      final uri = Uri.parse('https://api.artic.edu/api/v1/artworks/search').replace(queryParameters: {
        'query[bool][must][][term][is_public_domain]': 'true',
        'query[bool][must][][term][artwork_type_id]': '1',
        'fields': 'id,title,artist_title,image_id,date_display',
        'limit': '1',
        'page': '$page',
      });
      final json = await fetchJson(client, uri, 'paintings');
      final item = ((json['data'] as List?) ?? const []).cast<Map<String, Object?>>().firstOrNull;
      final imageId = item?['image_id'] as String?;
      if (item == null || imageId == null) continue;
      return (
        image: Uri.parse('https://www.artic.edu/iiif/2/$imageId/full/600,/0/default.jpg'),
        title: (item['title'] ?? '') as String,
        artist: (item['artist_title'] ?? '') as String,
        date: (item['date_display'] ?? '') as String,
      );
    }
    return null;
  }
}
