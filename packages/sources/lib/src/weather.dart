import 'package:http/http.dart' as http;

import 'http.dart';

class Place {
  const Place(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude;
  final double longitude;
}

/// A part of the day the receipt summarises (morning, afternoon, evening).
class DayPart {
  const DayPart(this.label, this.short, this.startHour, this.endHour);
  final String label;
  final String short;
  final int startHour;
  final int endHour;

  static const defaults = [
    DayPart('Mattina', 'MAT', 7, 12),
    DayPart('Pomeriggio', 'POM', 12, 18),
    DayPart('Sera', 'SERA', 18, 23),
  ];
}

class PartWeather {
  const PartWeather({required this.part, required this.temperature, required this.rainProbability, required this.code, required this.isDay});
  final DayPart part;
  final int temperature;
  final int rainProbability;

  /// WMO weather code.
  final int code;
  final bool isDay;
}

class DayWeather {
  const DayWeather({
    required this.place,
    required this.code,
    required this.minTemperature,
    required this.maxTemperature,
    required this.rainProbability,
    required this.sunrise,
    required this.sunset,
    required this.parts,
    required this.rainWindows,
    this.feelsLikeMin,
    this.uvMax,
    this.gustsMax,
    this.windMax,
    this.humidity,
    this.fahrenheit = false,
  });

  final Place place;
  final int code;
  final int minTemperature;
  final int maxTemperature;
  final int rainProbability;

  /// Local time, `HH:mm`.
  final String sunrise;
  final String sunset;
  final List<PartWeather> parts;

  /// Hours with likely rain, as (start, end) pairs, merged across short dry gaps.
  final List<(int, int)> rainWindows;
  final int? feelsLikeMin;
  final double? uvMax;
  final int? gustsMax;

  /// Strongest sustained wind of the day, km/h (mph when [fahrenheit]).
  final int? windMax;

  /// Mean relative humidity over the hours of the day parts, %.
  final int? humidity;

  /// Temperatures in °F and wind in mph, as asked.
  final bool fahrenheit;
}

abstract interface class WeatherSource {
  /// The day at [place]; [fahrenheit] gives temperatures in °F and wind in mph.
  Future<DayWeather> day(Place place, DateTime date, {bool fahrenheit = false});
}

/// WMO code → how bad it is, to pick the "worst weather" of a part of the day.
int severity(int code) {
  if (code >= 95) return 9;
  if (const {71, 73, 75, 77, 85, 86}.contains(code)) return 8;
  if (const {65, 67, 82}.contains(code)) return 7;
  if (const {61, 63, 66, 80, 81}.contains(code)) return 6;
  if (const {51, 53, 55, 56, 57}.contains(code)) return 5;
  if (const {45, 48}.contains(code)) return 4;
  return code.clamp(0, 3);
}

/// The most frequent code of the part, unless it rains at some point: then the worst rain wins.
int partCode(List<int> codes) {
  final wet = codes.where((c) => severity(c) >= 5).toList();
  if (wet.isNotEmpty) return wet.reduce((a, b) => severity(b) > severity(a) ? b : a);
  final counts = <int, int>{};
  for (final c in codes) {
    counts[c] = (counts[c] ?? 0) + 1;
  }
  return codes.firstWhere((c) => counts[c] == counts.values.reduce((a, b) => a > b ? a : b));
}

/// Joins rain windows separated by a short dry spell (6–7, 8–9 → 6–9).
List<(int, int)> mergeWindows(List<(int, int)> windows, {int gap = 2}) {
  final out = <(int, int)>[];
  for (final w in windows) {
    if (out.isNotEmpty && w.$1 - out.last.$2 <= gap) {
      out[out.length - 1] = (out.last.$1, w.$2);
    } else {
      out.add(w);
    }
  }
  return out;
}

/// Open-Meteo forecast: free, no key. Coordinates are rounded before leaving the phone
/// ([coordinateDecimals] = 1 is about 10 km), and no identifier is ever sent.
class OpenMeteoWeather implements WeatherSource {
  OpenMeteoWeather(this.client, {this.parts = DayPart.defaults, this.rainThreshold = 50, this.coordinateDecimals = 1});

  final http.Client client;
  final List<DayPart> parts;
  final int rainThreshold;
  final int coordinateDecimals;

  static final api = Uri.parse('https://api.open-meteo.com/v1/forecast');

  @override
  Future<DayWeather> day(Place place, DateTime date, {bool fahrenheit = false}) async {
    final d = isoDate(date);
    final uri = api.replace(queryParameters: {
      'latitude': place.latitude.toStringAsFixed(coordinateDecimals),
      'longitude': place.longitude.toStringAsFixed(coordinateDecimals),
      'hourly': 'temperature_2m,apparent_temperature,precipitation_probability,weather_code,is_day,relative_humidity_2m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,wind_gusts_10m_max,wind_speed_10m_max,precipitation_probability_max,uv_index_max',
      if (fahrenheit) ...{'temperature_unit': 'fahrenheit', 'wind_speed_unit': 'mph'},
      'timezone': 'auto',
      'start_date': d,
      'end_date': d,
    });
    final json = await fetchJson(client, uri, 'weather');
    try {
      return _parse(place, json, fahrenheit);
    } on TypeError {
      throw const SourceException('weather', 'unexpected response');
    }
  }

  DayWeather _parse(Place place, Map<String, Object?> json, bool fahrenheit) {
    final h = json['hourly']! as Map<String, Object?>;
    final dl = json['daily']! as Map<String, Object?>;
    List<T> list<T>(Map<String, Object?> m, String k) => (m[k]! as List<Object?>).cast<T>();
    num? firstOf(String k) => (dl[k]! as List<Object?>).first as num?;
    num? optionalFirst(String k) => (dl[k] as List<Object?>?)?.firstOrNull as num?;

    final hours = [for (final t in list<String>(h, 'time')) DateTime.parse(t).hour];
    final temps = list<num>(h, 'temperature_2m');
    final rain = [for (final v in list<num?>(h, 'precipitation_probability')) (v ?? 0).toInt()];
    final codes = [for (final v in list<num>(h, 'weather_code')) v.toInt()];
    final isDay = list<num>(h, 'is_day');
    final feelsAll = list<num?>(h, 'apparent_temperature');

    final summaries = <PartWeather>[];
    for (final p in parts) {
      final idx = [for (var i = 0; i < hours.length; i++) if (hours[i] >= p.startHour && hours[i] < p.endHour) i];
      if (idx.isEmpty) continue;
      summaries.add(PartWeather(
        part: p,
        temperature: (idx.map((i) => temps[i]).reduce((a, b) => a + b) / idx.length).round(),
        rainProbability: idx.map((i) => rain[i]).reduce((a, b) => a > b ? a : b),
        code: partCode([for (final i in idx) codes[i]]),
        isDay: isDay[idx[idx.length ~/ 2]] != 0,
      ));
    }

    final windows = <(int, int)>[];
    int? start;
    for (var i = 0; i < hours.length; i++) {
      final wet = hours[i] >= 6 && rain[i] >= rainThreshold;
      if (wet && start == null) start = hours[i];
      if (!wet && start != null) {
        windows.add((start, hours[i]));
        start = null;
      }
    }
    if (start != null) windows.add((start, 24));

    final first = parts.first.startHour, last = parts.last.endHour;
    final feels = [
      for (var i = 0; i < hours.length; i++)
        if (hours[i] >= first && hours[i] < last && feelsAll[i] != null) feelsAll[i]!,
    ];
    final humidityAll = (h['relative_humidity_2m'] as List<Object?>?)?.cast<num?>();
    final humid = [
      if (humidityAll != null)
        for (var i = 0; i < hours.length; i++)
          if (hours[i] >= first && hours[i] < last && humidityAll[i] != null) humidityAll[i]!,
    ];
    String hhmm(String key) => ((dl[key]! as List<Object?>).first! as String).substring(11, 16);

    return DayWeather(
      place: place,
      code: firstOf('weather_code')!.toInt(),
      minTemperature: firstOf('temperature_2m_min')!.round(),
      maxTemperature: firstOf('temperature_2m_max')!.round(),
      rainProbability: (firstOf('precipitation_probability_max') ?? 0).toInt(),
      sunrise: hhmm('sunrise'),
      sunset: hhmm('sunset'),
      parts: summaries,
      rainWindows: mergeWindows(windows),
      feelsLikeMin: feels.isEmpty ? null : feels.reduce((a, b) => a < b ? a : b).round(),
      uvMax: firstOf('uv_index_max')?.toDouble(),
      gustsMax: firstOf('wind_gusts_10m_max')?.round(),
      windMax: optionalFirst('wind_speed_10m_max')?.round(),
      humidity: humid.isEmpty ? null : (humid.reduce((a, b) => a + b) / humid.length).round(),
      fahrenheit: fahrenheit,
    );
  }
}
