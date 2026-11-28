import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'http.dart';

/// A news outlet the user can pick in the "Notizie" screen.
class Outlet {
  const Outlet({required this.id, required this.name, required this.feed, required this.language, required this.section});
  final String id;
  final String name;
  final Uri feed;
  final String language;

  /// Default section on the receipt (politica, mondo, tecnologia...).
  final String section;
}

/// Built-in outlets. Feed URLs are public RSS/Atom endpoints; users can add their own.
abstract final class Outlets {
  static Outlet _o(String id, String name, String url, String lang, String section) =>
      Outlet(id: id, name: name, feed: Uri.parse(url), language: lang, section: section);

  static final all = [
    _o('ansa', 'ANSA', 'https://www.ansa.it/sito/notizie/politica/politica_rss.xml', 'it', 'Italia'),
    _o('ilpost', 'Il Post', 'https://www.ilpost.it/feed/', 'it', 'Italia'),
    _o('corriere', 'Corriere della Sera', 'https://xml2.corriereobjects.it/rss/homepage.xml', 'it', 'Italia'),
    _o('repubblica', 'la Repubblica', 'https://www.repubblica.it/rss/homepage/rss2.0.xml', 'it', 'Italia'),
    _o('sole24ore', 'Il Sole 24 Ore', 'https://www.ilsole24ore.com/rss/italia.xml', 'it', 'Italia'),
    _o('bbc', 'BBC News', 'https://feeds.bbci.co.uk/news/world/rss.xml', 'en', 'Mondo'),
    _o('guardian', 'The Guardian', 'https://www.theguardian.com/world/rss', 'en', 'Mondo'),
    _o('lemonde', 'Le Monde', 'https://www.lemonde.fr/rss/une.xml', 'fr', 'Mondo'),
    _o('aljazeera', 'Al Jazeera', 'https://www.aljazeera.com/xml/rss/all.xml', 'en', 'Mondo'),
    _o('ars', 'Ars Technica', 'https://feeds.arstechnica.com/arstechnica/index', 'en', 'Tecnologia'),
    _o('verge', 'The Verge', 'https://www.theverge.com/rss/index.xml', 'en', 'Tecnologia'),
    _o('wired-it', 'Wired Italia', 'https://www.wired.it/feed/rss', 'it', 'Tecnologia'),
  ];

  static Outlet? byId(String id) => all.where((o) => o.id == id).firstOrNull;
}

class NewsItem {
  const NewsItem({required this.title, required this.lead, required this.source, this.published});
  final String title;

  /// First sentence of the summary, as published (no rewriting, no AI).
  final String lead;
  final String source;
  final DateTime? published;
}

class NewsSection {
  const NewsSection(this.title, this.items);
  final String title;
  final List<NewsItem> items;
}

/// A section of the receipt and the outlets that feed it.
class SectionRequest {
  const SectionRequest(this.title, this.outlets, {this.count = 3});
  final String title;
  final List<Outlet> outlets;
  final int count;
}

abstract interface class NewsSource {
  Future<List<NewsSection>> sections(List<SectionRequest> requests);
}

String cleanText(String text) {
  final noTags = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
  final unescaped = noTags
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAllMapped(RegExp(r'&#(\d+);'), (m) => String.fromCharCode(int.parse(m[1]!)))
      .replaceAll('&amp;', '&');
  return unescaped.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String firstSentence(String text) => RegExp(r'^(.+?[.!?])(\s|$)').firstMatch(text)?.group(1) ?? text;

String _norm(String title) {
  final s = title.toLowerCase().replaceAll(RegExp(r'\W+', unicode: true), '');
  return s.length > 60 ? s.substring(0, 60) : s;
}

/// Parses RSS 2.0 and Atom. Keeps the outlet's own order; drops items older than [maxAge].
List<NewsItem> parseFeed(String body, String source, {Duration maxAge = const Duration(hours: 36), DateTime? now}) {
  final doc = XmlDocument.parse(body);
  final entries = [...doc.findAllElements('item'), ...doc.findAllElements('entry')];
  final cutoff = (now ?? DateTime.now().toUtc()).subtract(maxAge);
  final items = <NewsItem>[];
  for (final e in entries) {
    String text(String name) => e.getElement(name)?.innerText ?? '';
    final title = cleanText(text('title'));
    if (title.isEmpty) continue;
    var lead = firstSentence(cleanText(text('description').isNotEmpty ? text('description') : text('summary')));
    if (lead.replaceAll(RegExp(r'\.$'), '') == title.replaceAll(RegExp(r'\.$'), '')) lead = '';
    final published = _parseDate(text('pubDate').isNotEmpty ? text('pubDate') : (text('published').isNotEmpty ? text('published') : text('updated')));
    if (published != null && published.isBefore(cutoff)) continue; // some feeds keep old pieces on top
    items.add(NewsItem(title: title, lead: lead, source: source, published: published));
  }
  return items;
}

const _months = {'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6, 'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12};

DateTime? _parseDate(String s) {
  s = s.trim();
  if (s.isEmpty) return null;
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso.toUtc();
  // RFC 822: "Sat, 28 Nov 2026 08:31:00 +0100"
  final m = RegExp(r'(\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2})(?::(\d{2}))? ?([+-]\d{4}|GMT|UTC|Z)?').firstMatch(s);
  if (m == null || !_months.containsKey(m[2])) return null;
  var dt = DateTime.utc(int.parse(m[3]!), _months[m[2]]!, int.parse(m[1]!), int.parse(m[4]!), int.parse(m[5]!), int.parse(m[6] ?? '0'));
  final tz = m[7];
  if (tz != null && tz.length == 5) {
    final sign = tz[0] == '-' ? -1 : 1;
    dt = dt.subtract(Duration(hours: sign * int.parse(tz.substring(1, 3)), minutes: sign * int.parse(tz.substring(3))));
  }
  return dt;
}

/// Mixes outlets round-robin within each section, without repeating a story across sections.
List<NewsSection> mixSections(List<(SectionRequest, List<List<NewsItem>>)> fetched) {
  final seen = <String>{};
  final out = <NewsSection>[];
  for (final (request, perOutlet) in fetched) {
    final chosen = <NewsItem>[];
    for (var i = 0; chosen.length < request.count && perOutlet.any((p) => i < p.length); i++) {
      for (final p in perOutlet) {
        if (i < p.length && chosen.length < request.count && seen.add(_norm(p[i].title))) chosen.add(p[i]);
      }
    }
    if (chosen.isNotEmpty) out.add(NewsSection(request.title, chosen));
  }
  return out;
}

class RssNews implements NewsSource {
  RssNews(this.client, {this.maxAge = const Duration(hours: 36)});
  final http.Client client;
  final Duration maxAge;

  /// An outlet that does not answer is skipped; the others still print.
  @override
  Future<List<NewsSection>> sections(List<SectionRequest> requests) async {
    final fetched = await Future.wait(requests.map((r) async {
      final perOutlet = await Future.wait(r.outlets.map((o) async {
        try {
          final res = await fetch(client, o.feed, 'news:${o.id}');
          return parseFeed(res.body, o.name, maxAge: maxAge);
        } on Exception {
          return <NewsItem>[];
        }
      }));
      return (r, perOutlet);
    }));
    return mixSections(fetched);
  }
}
