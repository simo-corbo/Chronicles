import 'package:http/http.dart' as http;

import 'http.dart';
import 'weather.dart';

/// A place found by name, with enough context to tell homonyms apart.
class PlaceMatch {
  const PlaceMatch(this.place, {this.region, this.country, this.province, this.countryCode});
  final Place place;
  final String? region;
  final String? country;

  /// Second-level area (in Italy: "Provincia di …", "Città Metropolitana di …").
  final String? province;
  final String? countryCode;

  String get description => [?region, ?country].join(', ');
}

abstract interface class GeocodingSource {
  Future<List<PlaceMatch>> search(String name, {String language = 'it'});
}

/// Open-Meteo geocoding: free, no key. Only the typed name is sent.
class OpenMeteoGeocoding implements GeocodingSource {
  OpenMeteoGeocoding(this.client);
  final http.Client client;

  @override
  Future<List<PlaceMatch>> search(String name, {String language = 'it'}) async {
    final query = name.trim();
    if (query.length < 2) return const [];
    final json = await fetchJson(
      client,
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {'name': query, 'count': '6', 'language': language, 'format': 'json'}),
      'geocoding',
    );
    return [
      for (final r in (json['results'] as List<Object?>? ?? const []).cast<Map<String, Object?>>())
        PlaceMatch(
          Place(r['name']! as String, (r['latitude']! as num).toDouble(), (r['longitude']! as num).toDouble()),
          region: r['admin1'] as String?,
          country: r['country'] as String?,
          province: r['admin2'] as String?,
          countryCode: r['country_code'] as String?,
        ),
    ];
  }
}
