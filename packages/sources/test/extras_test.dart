import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

http.Response jsonResponse(Object body) => http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});

const ics = '''BEGIN:VCALENDAR
BEGIN:VEVENT
UID:a
DTSTART;VALUE=DATE:20261130
DTEND;VALUE=DATE:20261201
SUMMARY:Ferie
END:VEVENT
BEGIN:VEVENT
UID:b
DTSTART:20261130T080000Z
DTEND:20261130T090000Z
SUMMARY:Call\\, team
LOCATION:Sala 1
END:VEVENT
BEGIN:VEVENT
UID:c
DTSTART:20261102T183000
DTEND:20261102T193000
RRULE:FREQ=WEEKLY;BYDAY=MO,WE
EXDATE:20261125T183000
SUMMARY:Palestra
END:VEVENT
BEGIN:VEVENT
UID:c
RECURRENCE-ID:20261130T183000
DTSTART:20261130T200000
DTEND:20261130T210000
SUMMARY:Palestra (spostata)
END:VEVENT
BEGIN:VEVENT
UID:d
DTSTART:20261101T070000
DTEND:20261101T073000
RRULE:FREQ=DAILY;COUNT=3
SUMMARY:Finito
END:VEVENT
BEGIN:VEVENT
UID:e
DTSTART:20261130T120000
DTEND:20261130T130000
STATUS:CANCELLED
SUMMARY:Annullato
END:VEVENT
END:VCALENDAR''';

void main() {
  group('ICS', () {
    final day = DateTime(2026, 11, 30), next = DateTime(2026, 12, 1);

    test('one day: all-day, UTC, recurring with a moved occurrence, cancelled skipped', () {
      final events = parseIcs(ics, day, next, calendar: 'Lavoro');
      expect(events.map((e) => e.title), ['Ferie', 'Call, team', 'Palestra (spostata)']);
      expect(events.first.allDay, isTrue);
      expect(events[1].start.toUtc(), DateTime.utc(2026, 11, 30, 8));
      expect(events[1].location, 'Sala 1');
      expect(events.every((e) => e.calendar == 'Lavoro'), isTrue);
    });

    test('weekly BYDAY with EXDATE; COUNT ends the series', () {
      final wed = parseIcs(ics, DateTime(2026, 11, 25), DateTime(2026, 11, 26));
      expect(wed, isEmpty, reason: 'excluded date');
      final nextWed = parseIcs(ics, DateTime(2026, 11, 18), DateTime(2026, 11, 19));
      expect(nextWed.single.title, 'Palestra');
      expect(nextWed.single.start, DateTime(2026, 11, 18, 18, 30));
      expect(parseIcs(ics, DateTime(2026, 11, 3), DateTime(2026, 11, 4)).map((e) => e.title), ['Finito']);
      expect(parseIcs(ics, DateTime(2026, 11, 4), DateTime(2026, 11, 5)).where((e) => e.title == 'Finito'), isEmpty);
    });

    test('folded lines and webcal links', () {
      final folded = parseIcs('BEGIN:VEVENT\nDTSTART:20261130T100000\nSUMMARY:Riunione molto\n  lunga\nEND:VEVENT', day, next);
      expect(folded.single.title, 'Riunione molto lunga');
      expect(IcsAgenda.normalise('webcal://example.com/a.ics').scheme, 'https');
    });
  });

  test('air quality: AQI level and notable pollen', () async {
    final air = await OpenMeteoAir(MockClient((req) async {
      expect(req.url.host, 'air-quality-api.open-meteo.com');
      return jsonResponse({
        'hourly': {
          'european_aqi': [12, 45, null],
          'grass_pollen': [10.0, 60.0],
          'birch_pollen': [5.0, 40.0],
          'olive_pollen': [0.0, 0.0],
        },
      });
    })).day(const Place('Milano', 45.46, 9.19), DateTime(2026, 5, 10));
    expect(air.europeanAqi, 45);
    expect(air.aqiLevel, 'moderate');
    expect(air.notablePollen, [('grass', 'high'), ('birch', 'moderate')]);
  });

  test('moon phase', () {
    expect(moonPhaseName(moonPhase(DateTime.utc(2000, 1, 6, 18))), 'new');
    expect(moonPhaseName(moonPhase(DateTime.utc(2000, 1, 21, 12))), 'full');
    expect(moonPhaseName(moonPhase(DateTime.utc(2000, 1, 14, 12))), 'firstQuarter');
  });

  test('rates with the previous working day', () async {
    final rates = await FrankfurterRates(MockClient((req) async {
      if (req.url.path.endsWith('latest')) return jsonResponse({'date': '2026-11-27', 'rates': {'USD': 1.10, 'GBP': 0.83}});
      expect(req.url.path, endsWith('2026-11-26'));
      return jsonResponse({'date': '2026-11-26', 'rates': {'USD': 1.09, 'GBP': 0.84}});
    })).latest('EUR', ['USD', 'GBP', 'XXX']);
    expect(rates.date, DateTime(2026, 11, 27));
    expect(rates.rates.map((r) => (r.currency, r.value, r.previous)), [('USD', 1.10, 1.09), ('GBP', 0.83, 0.84)]);
  });

  test('strikes: national and the chosen region, in the date range', () async {
    String item(String start, String sector, String relevance, String region) => '''<item><title>Data inizio: $start - Settore: $sector</title>
<description><![CDATA[modalità: INTERA GIORNATA<br/>Data fine: $start<br/>Settore: $sector<br/>Rilevanza: $relevance<br/>Regione:  $region<br/>Provincia: ${region == 'Lazio' ? 'Roma' : 'Tutte'}<br/>Categoria interessata: PERSONALE]]></description></item>''';
    final feed = '<rss><channel>${item('04/12/2026', 'Generale', 'Nazionale', 'Italia')}${item('03/12/2026', 'Trasporto pubblico locale', 'Regionale', 'Lombardia')}'
        '${item('03/12/2026', 'Ferroviario', 'Regionale', 'Lazio')}${item('20/12/2026', 'Aereo', 'Nazionale', 'Italia')}</channel></rss>';
    final s = await MitStrikes(MockClient((_) async => http.Response.bytes(utf8.encode(feed), 200))).between(DateTime(2026, 12, 2), DateTime(2026, 12, 5), regions: ['Lombardia']);
    expect(s.map((x) => (x.sector, x.region)), [('Trasporto pubblico locale', 'Lombardia'), ('Generale', 'Italia')]);
    expect(s.first.mode, 'INTERA GIORNATA');
    final rome = await MitStrikes(MockClient((_) async => http.Response.bytes(utf8.encode(feed), 200))).between(DateTime(2026, 12, 2), DateTime(2026, 12, 5), provinces: ['Roma']);
    expect(rome.map((x) => x.sector), ['Ferroviario', 'Generale'], reason: 'national plus the chosen province');
    final two = await MitStrikes(MockClient((_) async => http.Response.bytes(utf8.encode(feed), 200))).between(DateTime(2026, 12, 2), DateTime(2026, 12, 5), provinces: ['Roma', 'Bergamo']);
    expect(two.map((x) => x.sector), ['Trasporto pubblico locale', 'Ferroviario', 'Generale'], reason: 'provinces of two regions; a region-wide strike reaches its provinces');
  });

  test('wikipedia extras: most read, news without HTML, picture with credit', () async {
    final wiki = WikimediaFeed(MockClient((req) async {
      return jsonResponse({
        'mostread': {
          'articles': [
            {'normalizedtitle': 'Coppa Davis', 'namespace': {'id': 0}},
            {'normalizedtitle': 'Speciale:Ricerca', 'namespace': {'id': -1}},
          ],
        },
        'news': [{'story': '<!--Nov 27-->The <a href="x">National Party</a> wins.'}],
        'dyk': [{'text': '... that the gravesite of a dance caller was marked by timothy grass?'}],
        'image': {
          'thumbnail': {'source': 'https://upload.example/p.jpg'},
          'description': {'text': 'Black poplar at sunset'},
          'artist': {'text': '<a>Jane Doe</a>'},
          'license': {'type': 'CC BY-SA 4.0'},
        },
      });
    }));
    final x = await wiki.extras('en', DateTime(2026, 11, 30));
    expect(x.mostRead, ['Coppa Davis']);
    expect(x.inTheNews.single, 'The National Party wins.');
    expect((x.picture!.artist, x.picture!.license), ('Jane Doe', 'CC BY-SA 4.0'));
    expect(await wiki.didYouKnow(DateTime(2026, 11, 30)), ['…that the gravesite of a dance caller was marked by timothy grass?']);
  });

  test('painting of the day: public domain, the IIIF image of the work', () async {
    final art = await ArtInstitutePaintings(MockClient((req) async {
      expect(req.url.queryParameters['query[bool][must][][term][is_public_domain]'], 'true');
      return jsonResponse({
        'data': [
          {'id': 1, 'title': 'Wheat Field', 'artist_title': 'Vincent van Gogh', 'image_id': 'abc', 'date_display': '1889'},
        ],
      });
    })).forDay(DateTime(2026, 11, 30));
    expect(art!.image.toString(), 'https://www.artic.edu/iiif/2/abc/full/600,/0/default.jpg');
    expect(art.artist, 'Vincent van Gogh');
  });
}
