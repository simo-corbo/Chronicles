import 'package:http/http.dart' as http;

import 'http.dart';

class FeaturedArticle {
  const FeaturedArticle({required this.title, required this.description, required this.extract});
  final String title;
  final String description;
  final String extract;
}

class HistoricalEvent {
  const HistoricalEvent(this.year, this.text);
  final int year;
  final String text;
}

abstract interface class WikipediaSource {
  Future<FeaturedArticle?> featured(String language, DateTime day);
  Future<List<HistoricalEvent>> onThisDay(String language, DateTime day, {int count = 2});
}

/// Wikimedia feed API: featured article of the day and "on this day".
class WikimediaFeed implements WikipediaSource {
  WikimediaFeed(this.client);
  final http.Client client;

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Future<FeaturedArticle?> featured(String language, DateTime day) async {
    final uri = Uri.parse('https://api.wikimedia.org/feed/v1/wikipedia/$language/featured/${day.year}/${_two(day.month)}/${_two(day.day)}');
    final Map<String, Object?> json;
    try {
      json = await fetchJson(client, uri, 'wikipedia');
    } on SourceException catch (e) {
      if (e.reason == 'HTTP 404') return null; // not every language has a featured article
      rethrow;
    }
    final tfa = json['tfa'] as Map<String, Object?>?;
    if (tfa == null) return null;
    final titles = tfa['titles'] as Map<String, Object?>?;
    return FeaturedArticle(
      title: (titles?['normalized'] ?? tfa['title'] ?? '') as String,
      description: (tfa['description'] ?? '') as String,
      extract: (tfa['extract'] ?? '') as String,
    );
  }

  /// Only years before [day] (no "spoilers" on past editions). Curated events first;
  /// if too few, the full list. The choice is deterministic per day.
  @override
  Future<List<HistoricalEvent>> onThisDay(String language, DateTime day, {int count = 2}) async {
    var events = <HistoricalEvent>[];
    for (final kind in ['selected', 'events']) {
      final uri = Uri.parse('https://api.wikimedia.org/feed/v1/wikipedia/$language/onthisday/$kind/${_two(day.month)}/${_two(day.day)}');
      final json = await fetchJson(client, uri, 'wikipedia');
      events = [
        for (final e in (json[kind] as List<Object?>? ?? const []).cast<Map<String, Object?>>())
          if (e['text'] is String && (e['text'] as String).isNotEmpty && e['year'] is int && (e['year'] as int) < day.year)
            HistoricalEvent(e['year'] as int, _capitalise(e['text'] as String)),
      ];
      if (events.length >= count) break;
    }
    final seed = isoDate(day);
    events.sort((a, b) => stableHash('$seed${a.text}').compareTo(stableHash('$seed${b.text}')));
    return events.take(count).toList()..sort((a, b) => a.year.compareTo(b.year));
  }

  static String _capitalise(String s) => s[0].toUpperCase() + s.substring(1);
}
