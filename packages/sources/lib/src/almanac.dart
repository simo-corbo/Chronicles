import 'package:http/http.dart' as http;

import 'http.dart';

/// A quote of the day: the words and who said them.
class DailyQuote {
  const DailyQuote(this.text, this.author);
  final String text;
  final String author;
}

/// A word of the day: the word, what kind of word, what it means.
class DailyWord {
  const DailyWord(this.word, this.partOfSpeech, this.meaning);
  final String word;
  final String partOfSpeech;
  final String meaning;
}

/// Today's sign and what it is told (for fun).
class Horoscope {
  const Horoscope(this.sign, this.text);
  final String sign;
  final String text;
}

const _itMonths = ['gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', 'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'];
const _enMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/// The quote of the day, the word of the day and the saints, from the Wikimedia
/// projects (CC BY-SA), and a horoscope from freehoroscopeapi.com. One request each,
/// nothing about the reader sent.
class AlmanacSource {
  AlmanacSource(this.client);
  final http.Client client;

  Future<String?> _wikitext(String host, String page) async {
    final json = await fetchJson(
      client,
      Uri.https(host, '/w/api.php', {'action': 'parse', 'page': page, 'prop': 'wikitext', 'format': 'json', 'formatversion': '2', 'redirects': '1'}),
      'almanac',
    );
    return (json['parse'] as Map<String, Object?>?)?['wikitext'] as String?;
  }

  /// Wikiquote's quote of the day: in Italian one for each day of the year, in
  /// English one for each date.
  Future<DailyQuote?> quote(DateTime day, String language) async {
    final it = language == 'it';
    final text = await _wikitext(
      it ? 'it.wikiquote.org' : 'en.wikiquote.org',
      it ? 'Template:Qotd/${day.day}${_itMonths[day.month - 1]}' : 'Wikiquote:Quote of the day/${_enMonths[day.month - 1]} ${day.day}, ${day.year}',
    );
    return text == null ? null : parseQuote(text);
  }

  /// Wiktionary's English word of the day; the page sometimes appears late in the
  /// day, so yesterday's stands in.
  Future<DailyWord?> word(DateTime day) async {
    for (final d in [day, day.subtract(const Duration(days: 1))]) {
      try {
        final text = await _wikitext('en.wiktionary.org', 'Wiktionary:Word of the day/${d.year}/${_enMonths[d.month - 1]} ${d.day}');
        if (text != null) return parseWord(text);
      } on SourceException {
        continue;
      }
    }
    return null;
  }

  /// The saints of the day from Italian Wikipedia's page for the date, as listed there.
  Future<List<String>> saints(DateTime day) async {
    final text = await _wikitext('it.wikipedia.org', '${day.day} ${_itMonths[day.month - 1]}');
    return text == null ? const [] : parseSaints(text);
  }

  /// Today's horoscope for [sign] (`aries`…`pisces`), in English.
  Future<Horoscope?> horoscope(String sign) async {
    final json = await fetchJson(client, Uri.https('freehoroscopeapi.com', '/api/v1/get-horoscope/daily', {'sign': sign}), 'horoscope');
    final data = json['data'] as Map<String, Object?>?;
    final text = (data?['horoscope'] as String?)?.trim();
    return text == null || text.isEmpty ? null : Horoscope(sign, text);
  }
}

/// The zodiac signs as the horoscope source names them.
const zodiacSigns = ['aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo', 'libra', 'scorpio', 'sagittarius', 'capricorn', 'aquarius', 'pisces'];

/// Wiki markup as plain text: comments, references and most templates go; links keep
/// their words; bold and italics lose their quotes.
String wikiPlain(String text) {
  var s = text
      .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')
      .replaceAll(RegExp(r'<ref[^>]*/>'), '')
      .replaceAll(RegExp(r'<ref[^>]*>.*?</ref>', dotAll: true), '')
      .replaceAll(RegExp(r'<br\s*/?>'), ' ');
  // {{w|Ludwig van Beethoven}} keeps its text; other templates go, innermost first.
  for (var i = 0; i < 6; i++) {
    final before = s;
    s = s
        .replaceAllMapped(RegExp(r'\{\{(?:w|l|m)\|(?:[a-z-]+\|)?([^{}|]+)(?:\|[^{}]*)?\}\}'), (m) => m[1]!)
        .replaceAll(RegExp(r'\{\{[^{}]*\}\}'), '');
    if (s == before) break;
  }
  s = s
      .replaceAllMapped(RegExp(r'\[\[(?:[^\]|]*\|)?([^\]]*)\]\]'), (m) => m[1]!)
      .replaceAll(RegExp(r"'{2,}"), '')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// The parameters of the first template in [text]: positional ones as '1', '2'…,
/// named ones by name; pipes inside links and nested templates are not split on.
Map<String, String> templateParams(String text) {
  final start = text.indexOf('{{');
  if (start < 0) return const {};
  final parts = <String>[];
  var depth = 0, from = start + 2;
  for (var i = start + 2; i < text.length; i++) {
    final two = i + 1 < text.length ? text.substring(i, i + 2) : '';
    if (two == '{{' || two == '[[') {
      depth++;
      i++;
    } else if (two == ']]') {
      depth--;
      i++;
    } else if (two == '}}') {
      if (depth == 0) {
        parts.add(text.substring(from, i));
        break;
      }
      depth--;
      i++;
    } else if (text[i] == '|' && depth == 0) {
      parts.add(text.substring(from, i));
      from = i + 1;
    }
  }
  final out = <String, String>{};
  var position = 0;
  for (final p in parts.skip(1)) {
    final eq = p.indexOf('=');
    final named = eq > 0 && RegExp(r'^\s*[A-Za-z0-9_ ]+\s*$').hasMatch(p.substring(0, eq));
    if (named) {
      out[p.substring(0, eq).trim()] = p.substring(eq + 1).trim();
    } else {
      out['${++position}'] = p.trim();
    }
  }
  return out;
}

/// Italian `{{Cdg|citazione=…|autore=…}}` or English `{{…|quote=…|author=…}}`.
DailyQuote? parseQuote(String wikitext) {
  final p = templateParams(wikitext);
  final text = wikiPlain(p['citazione'] ?? p['quote'] ?? '');
  final author = wikiPlain(p['autore'] ?? p['author'] ?? '');
  return text.isEmpty ? null : DailyQuote(text, author);
}

/// `{{WOTD|word|part of speech|meaning…}}`.
DailyWord? parseWord(String wikitext) {
  final p = templateParams(wikitext);
  final word = wikiPlain(p['1'] ?? '');
  final meaning = wikiPlain((p['3'] ?? '').split(RegExp(r'\n#')).first);
  return word.isEmpty || meaning.isEmpty ? null : DailyWord(word, wikiPlain(p['2'] ?? ''), meaning);
}

/// The saints in the "Religiose" section of an Italian Wikipedia date page: the
/// entries that start with San, Santa, Sant', Santo or Santi, names only.
List<String> parseSaints(String wikitext) {
  final start = wikitext.indexOf('=== Religiose ===');
  if (start < 0) return const [];
  final end = wikitext.indexOf(RegExp(r'\n==[^=]'), start + 1);
  final section = wikitext.substring(start, end < 0 ? wikitext.length : end);
  final out = <String>[];
  for (final line in section.split('\n')) {
    final m = RegExp(r"^\*\s*((?:Santi|Santa|Santo|San|Sant')\s*.*)$").firstMatch(line.trim());
    if (m == null) continue;
    // The name ends at the first comma outside a link: what follows describes them.
    final raw = m[1]!;
    var depth = 0, cut = raw.length;
    for (var i = 0; i < raw.length; i++) {
      if (raw.startsWith('[[', i)) depth++;
      if (raw.startsWith(']]', i)) depth--;
      if (raw[i] == ',' && depth == 0) {
        cut = i;
        break;
      }
    }
    final name = wikiPlain(raw.substring(0, cut)).replaceAll(RegExp(r'\s*\(.*?\)'), '').trim();
    if (name.isNotEmpty) out.add(name);
  }
  return out;
}
