import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  group('weather', () {
    final hours = [for (var h = 0; h < 24; h++) '2026-11-29T${h.toString().padLeft(2, '0')}:00'];
    Map<String, Object?> forecast() => {
          'hourly': {
            'time': hours,
            'temperature_2m': [for (var h = 0; h < 24; h++) h < 12 ? 6 : 10],
            'apparent_temperature': [for (var h = 0; h < 24; h++) h < 12 ? 3 : 8],
            'precipitation_probability': [for (var h = 0; h < 24; h++) h >= 13 && h < 16 ? 80 : (h == 18 ? 70 : 10)],
            'weather_code': [for (var h = 0; h < 24; h++) h >= 13 && h < 16 ? 61 : 3],
            'is_day': [for (var h = 0; h < 24; h++) h >= 8 && h < 17 ? 1 : 0],
            'relative_humidity_2m': [for (var h = 0; h < 24; h++) h < 12 ? 80 : 60],
          },
          'daily': {
            'weather_code': [61],
            'temperature_2m_max': [10.4],
            'temperature_2m_min': [5.6],
            'sunrise': ['2026-11-29T07:41'],
            'sunset': ['2026-11-29T16:41'],
            'wind_gusts_10m_max': [32.4],
            'wind_speed_10m_max': [14.6],
            'precipitation_probability_max': [80],
            'uv_index_max': [1.2],
          },
        };

    test('summarises the day and its parts', () async {
      final client = MockClient((_) async => jsonResponse(forecast()));
      final w = await OpenMeteoWeather(client).day(const Place('Milano', 45.4642, 9.19), DateTime(2026, 11, 29));
      expect(w.minTemperature, 6);
      expect(w.maxTemperature, 10);
      expect(w.sunrise, '07:41');
      expect(w.parts.map((p) => p.part.short), ['MAT', 'POM', 'SERA']);
      expect(w.parts[1].code, 61, reason: 'rain wins over the most frequent code');
      expect(w.parts[1].rainProbability, 80);
      expect(w.rainWindows, [(13, 19)], reason: '13-16 and 18-19 are merged');
      expect(w.feelsLikeMin, 3);
      expect(w.gustsMax, 32);
      expect(w.windMax, 15);
      expect(w.humidity, inInclusiveRange(60, 80), reason: 'the mean over the day parts');
      expect(w.fahrenheit, isFalse);
    });

    test('asks for °F and mph when wanted; older answers without wind or humidity still read', () async {
      late Uri asked;
      final bare = forecast();
      (bare['hourly']! as Map).remove('relative_humidity_2m');
      (bare['daily']! as Map).remove('wind_speed_10m_max');
      final client = MockClient((req) async {
        asked = req.url;
        return jsonResponse(bare);
      });
      final w = await OpenMeteoWeather(client).day(const Place('Milano', 45.4642, 9.19), DateTime(2026, 11, 29), fahrenheit: true);
      expect(asked.queryParameters['temperature_unit'], 'fahrenheit');
      expect(asked.queryParameters['wind_speed_unit'], 'mph');
      expect(w.fahrenheit, isTrue);
      expect(w.windMax, isNull);
      expect(w.humidity, isNull);
    });

    test('rounds coordinates before they leave the phone', () async {
      late Uri asked;
      final client = MockClient((req) async {
        asked = req.url;
        return jsonResponse(forecast());
      });
      await OpenMeteoWeather(client).day(const Place('Casa', 45.46421, 9.19087), DateTime(2026, 11, 29));
      expect(asked.queryParameters['latitude'], '45.5');
      expect(asked.queryParameters['longitude'], '9.2');
    });

    test('helpers', () {
      expect(partCode([3, 3, 2]), 3);
      expect(partCode([3, 51, 61, 3]), 61);
      expect(mergeWindows([(6, 7), (8, 9), (14, 15)]), [(6, 9), (14, 15)]);
    });

    test('errors carry no body', () async {
      final client = MockClient((_) async => http.Response('secret body', 500));
      expect(
        () => OpenMeteoWeather(client).day(const Place('x', 0, 0), DateTime(2026)),
        throwsA(isA<SourceException>().having((e) => e.toString(), 'text', isNot(contains('secret')))),
      );
    });
  });

  group('news', () {
    final now = DateTime.utc(2026, 11, 29, 9);
    const rss = '''<?xml version="1.0"?><rss><channel>
      <item><title>Governo, nuovo decreto</title><description>&lt;p&gt;Approvato stamattina. Altri dettagli.&lt;/p&gt;</description><pubDate>Sun, 29 Nov 2026 08:00:00 +0100</pubDate></item>
      <item><title>Notizia vecchia</title><description>x</description><pubDate>Mon, 23 Nov 2026 08:00:00 +0000</pubDate></item>
      <item><title>Stesso titolo.</title><description>Stesso titolo.</description></item>
    </channel></rss>''';
    const atom = '''<?xml version="1.0"?><feed xmlns="http://www.w3.org/2005/Atom">
      <entry><title>Chip nuovo</title><summary>Più veloce del 20%! Poi altro.</summary><updated>2026-11-29T07:00:00Z</updated></entry>
    </feed>''';

    test('parses RSS: cleans HTML, keeps the first sentence, drops stale items', () {
      final items = parseFeed(rss, 'ANSA', now: now);
      expect(items.map((i) => i.title), ['Governo, nuovo decreto', 'Stesso titolo.']);
      expect(items.first.lead, 'Approvato stamattina.');
      expect(items.first.published, DateTime.utc(2026, 11, 29, 7));
      expect(items.last.lead, '', reason: 'lead identical to the title is dropped');
    });

    test('parses Atom', () {
      final items = parseFeed(atom, 'The Verge', now: now);
      expect(items.single.lead, 'Più veloce del 20%!');
    });

    test('mixes outlets round-robin without repeating stories', () {
      NewsItem n(String t) => NewsItem(title: t, lead: '', source: 's');
      final a = SectionRequest('Italia', const [], count: 3);
      final b = SectionRequest('Mondo', const [], count: 2);
      final sections = mixSections([
        (a, [[n('A1'), n('A2')], [n('B1'), n('B2')]]),
        (b, [[n('a1!'), n('C1')]]),
      ]);
      expect(sections[0].items.map((i) => i.title), ['A1', 'B1', 'A2']);
      expect(sections[1].items.map((i) => i.title), ['C1'], reason: 'A1 already printed above');
    });

    test('an outlet that fails does not stop the others', () async {
      final client = MockClient((req) async => req.url.host.contains('ilpost') ? http.Response('down', 503) : http.Response(rss, 200));
      final sections = await RssNews(client, maxAge: const Duration(days: 3650)).sections([
        SectionRequest('Italia', [Outlets.byId('ilpost')!, Outlets.byId('ansa')!]),
      ]);
      expect(sections.single.items.first.source, 'ANSA');
    });

    test('outlet ids are unique', () {
      expect(Outlets.all.map((o) => o.id).toSet().length, Outlets.all.length);
    });
  });

  group('wikipedia', () {
    test('on this day: only past years, deterministic per day, sorted by year', () async {
      final client = MockClient((req) async => jsonResponse({
            'selected': [
              {'year': 1917, 'text': 'la ballerina Mata Hari viene giustiziata.'},
              {'year': 2030, 'text': 'evento futuro'},
              {'year': 533, 'text': 'Belisario conquista Cartagine.'},
              {'year': 1960, 'text': 'altro evento.'},
            ],
          }));
      final source = WikimediaFeed(client);
      final a = await source.onThisDay('it', DateTime(2026, 10, 15));
      final b = await source.onThisDay('it', DateTime(2026, 10, 15));
      expect(a.map((e) => e.text), b.map((e) => e.text));
      expect(a.every((e) => e.year < 2026), isTrue);
      expect(a.first.year, lessThanOrEqualTo(a.last.year));
      expect(a.first.text[0], a.first.text[0].toUpperCase());
    });

    test('featured: missing article is not an error', () async {
      final client = MockClient((_) async => http.Response('', 404));
      expect(await WikimediaFeed(client).featured('it', DateTime(2026, 11, 29)), isNull);
    });
  });

  group('agenda', () {
    test('merges providers, sorts, removes duplicates, survives a failing provider', () async {
      final day = DateTime(2026, 11, 29);
      final merged = MergedAgenda([
        _FakeAgenda('device', [
          CalendarEvent(title: 'Stand-up', start: day.add(const Duration(hours: 10)), end: day.add(const Duration(hours: 10, minutes: 15))),
          CalendarEvent(title: 'Ferie', start: day, end: day.add(const Duration(days: 1)), allDay: true),
        ]),
        _FakeAgenda('google', [
          CalendarEvent(title: 'stand-up ', start: day.add(const Duration(hours: 10)), end: day.add(const Duration(hours: 11))),
          CalendarEvent(title: 'Dentista', start: day.add(const Duration(hours: 8)), end: day.add(const Duration(hours: 9))),
        ]),
        _FakeAgenda('broken', const [], fail: true),
      ]);
      final events = await merged.events(day, day.add(const Duration(days: 1)));
      expect(events.map((e) => e.title), ['Ferie', 'Dentista', 'Stand-up']);
    });

    test('the same event through two paths is printed once, with the details of both', () async {
      final day = DateTime(2026, 11, 29);
      final local = day.add(const Duration(hours: 14, minutes: 30));
      final merged = MergedAgenda([
        _FakeAgenda('device', [
          CalendarEvent(title: 'Riunione di gruppo', start: local, end: local.add(const Duration(hours: 1))),
          CalendarEvent(title: 'Ferie', start: day, end: day.add(const Duration(days: 1)), allDay: true),
        ]),
        _FakeAgenda('outlook', [
          // Same meeting in UTC, different spacing and punctuation, with the room.
          CalendarEvent(title: 'Riunione  di gruppo.', start: local.toUtc(), end: local.add(const Duration(hours: 1)).toUtc(), location: 'Aula 2'),
          CalendarEvent(title: 'ferie', start: DateTime(2026, 11, 29), end: DateTime(2026, 11, 30), allDay: true),
          // A different meeting at the same time stays.
          CalendarEvent(title: 'Call con il relatore', start: local.toUtc(), end: local.add(const Duration(hours: 1)).toUtc()),
        ]),
      ]);
      final events = await merged.events(day, day.add(const Duration(days: 1)));
      expect(events.map((e) => e.title), ['Ferie', 'Riunione di gruppo', 'Call con il relatore']);
      expect(events[1].location, 'Aula 2');
    });
  });

  group('discord relay', () {
    test('sends the token only to the relay and parses the digest', () async {
      final client = MockClient((req) async {
        expect(req.headers['Authorization'], 'Bearer tok');
        expect(req.url.toString(), 'https://relay.example/v1/messages');
        final body = jsonDecode(req.body) as Map<String, Object?>;
        expect(body['channels'], [
          {'id': '400000000000000001', 'limit': 3, 'pinned': true},
        ]);
        expect(body['mentions'], {'after': '600000000000000001'});
        return jsonResponse({
          'me': {'id': '1', 'roles': <String>[]},
          'channels': [
            {
              'id': '400000000000000001',
              'messages': [
                {
                  'id': '600000000000000005',
                  'channelId': '400000000000000001',
                  'author': {'id': '5', 'name': 'Giulia', 'bot': false},
                  'content': 'Release 2.0 alle 15',
                  'timestamp': '2026-11-29T08:00:00.000Z',
                  'editedTimestamp': null,
                  'pinned': true,
                  'mentionsMe': false,
                  'reactions': 3,
                  'attachments': 0,
                },
              ],
            },
          ],
          'mentions': <Object>[],
        });
      });
      final relay = DiscordRelay(client, Uri.parse('https://relay.example'), () async => 'tok');
      final digest = await relay.digest([const ChannelQuery('400000000000000001', limit: 3, pinned: true)], mentions: true, mentionsAfter: '600000000000000001');
      final m = digest.channels['400000000000000001']!.single;
      expect(m.authorName, 'Giulia');
      expect(m.pinned, isTrue);
      expect(m.reactions, 3);
    });

    test('maps relay errors to their code', () async {
      final client = MockClient((_) async => jsonResponse({'error': 'missing_role'}, 403));
      final relay = DiscordRelay(client, Uri.parse('https://relay.example'), () async => 'tok');
      expect(() => relay.digest(const []), throwsA(isA<SourceException>().having((e) => e.reason, 'reason', 'missing_role')));
    });
  });
}

class _FakeAgenda implements AgendaSource {
  _FakeAgenda(this.provider, this._events, {this.fail = false});
  @override
  final String provider;
  final List<CalendarEvent> _events;
  final bool fail;

  @override
  Future<List<CalendarInfo>> calendars() async => const [];

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    if (fail) throw StateError('provider down');
    return _events;
  }
}
