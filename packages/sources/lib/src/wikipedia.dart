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

/// Wikimedia Commons picture of the day, with the credit its licence requires.
class PictureOfTheDay {
  const PictureOfTheDay({required this.image, required this.description, required this.artist, required this.license});
  final Uri image;
  final String description;
  final String artist;
  final String license;
}

/// The rest of the daily feed: most read articles, "in the news" (English only),
/// picture of the day.
class WikipediaExtras {
  const WikipediaExtras({this.mostRead = const [], this.inTheNews = const [], this.picture});
  final List<String> mostRead;
  final List<String> inTheNews;
  final PictureOfTheDay? picture;
}

abstract interface class WikipediaSource {
  Future<FeaturedArticle?> featured(String language, DateTime day);
  Future<List<HistoricalEvent>> onThisDay(String language, DateTime day, {int count = 2});
  Future<WikipediaExtras> extras(String language, DateTime day, {int mostRead = 5});

  /// "Did you know…" hooks of the day (English Wikipedia only), without the leading "...".
  Future<List<String>> didYouKnow(DateTime day, {int count = 3});

}

/// Plain text from the feed's HTML snippets.
String stripHtml(String html) => html
    .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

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

  /// Most read yesterday (people and topics, not the main page or special pages).
  @override
  Future<WikipediaExtras> extras(String language, DateTime day, {int mostRead = 5}) async {
    final uri = Uri.parse('https://api.wikimedia.org/feed/v1/wikipedia/$language/featured/${day.year}/${_two(day.month)}/${_two(day.day)}');
    final Map<String, Object?> json;
    try {
      json = await fetchJson(client, uri, 'wikipedia');
    } on SourceException catch (e) {
      if (e.reason == 'HTTP 404') return const WikipediaExtras();
      rethrow;
    }
    final read = ((json['mostread'] as Map?)?['articles'] as List? ?? const []).cast<Map<String, Object?>>();
    final news = (json['news'] as List? ?? const []).cast<Map<String, Object?>>();
    final image = json['image'] as Map<String, Object?>?;
    final source = (image?['thumbnail'] as Map?)?['source'] as String?;
    String text(Object? m) => stripHtml(((m as Map?)?['text'] ?? '') as String);
    return WikipediaExtras(
      mostRead: [
        for (final a in read)
          if (a['namespace'] is! Map || (a['namespace'] as Map)['id'] == 0) (a['normalizedtitle'] ?? a['title'] ?? '') as String,
      ].where((t) => t.isNotEmpty).take(mostRead).toList(),
      inTheNews: [for (final n in news.take(3)) stripHtml(n['story'] as String? ?? '')],
      picture: source == null
          ? null
          : PictureOfTheDay(
              image: Uri.parse(source),
              description: text(image!['description']),
              artist: text(image['artist']),
              license: ((image['license'] as Map?)?['type'] ?? '') as String,
            ),
    );
  }

  @override
  Future<List<String>> didYouKnow(DateTime day, {int count = 3}) async {
    final uri = Uri.parse('https://api.wikimedia.org/feed/v1/wikipedia/en/featured/${day.year}/${_two(day.month)}/${_two(day.day)}');
    final json = await fetchJson(client, uri, 'wikipedia');
    return [
      for (final h in (json['dyk'] as List? ?? const []).cast<Map<String, Object?>>())
        if (h['text'] is String) stripHtml(h['text']! as String).replaceFirst(RegExp(r'^\.\.\.\s*'), '…'),
    ].take(count).toList();
  }

  static String _capitalise(String s) => s[0].toUpperCase() + s.substring(1);
}
