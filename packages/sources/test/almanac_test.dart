import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('the Italian quote of the day, as Wikiquote writes it', () {
    final q = parseQuote(
      '{{Cdg|citazione=Se anche parlassi le lingue degli uomini e degli angeli, ma non avessi la carità, sono come un bronzo che risuona.|tipo=uomo|autore=Paolo di Tarso}}',
    );
    expect(q!.text, 'Se anche parlassi le lingue degli uomini e degli angeli, ma non avessi la carità, sono come un bronzo che risuona.');
    expect(q.author, 'Paolo di Tarso');
  });

  test('the English quote of the day, its links and comments made plain', () {
    final q = parseQuote('''{{Wikiquote:Quote of the day/Template
| image1 = Roma,Piazza S.Pietro - panoramio (1).jpg
| quote = <!-- ⨀ <br/> -->[[Human rights]] are not only violated by [[terrorism]], repression or [[assassination]], but also by unfair [[economic]] structures.
| author = Pope Francis
}}''');
    expect(q!.text, 'Human rights are not only violated by terrorism, repression or assassination, but also by unfair economic structures.');
    expect(q.author, 'Pope Francis');
  });

  test('the word of the day, its meaning in plain words', () {
    final w = parseWord(
      '{{WOTD|Beethovenian|adj|{{lb|en|chiefly|music}} Of or [[relate|relating]] to {{w|Ludwig van Beethoven}}, his [[style#Noun|style]] of [[music]].\n# Second sense.|tl=x}}',
    );
    expect(w!.word, 'Beethovenian');
    expect(w.partOfSpeech, 'adj');
    expect(w.meaning, 'Of or relating to Ludwig van Beethoven, his style of music.');
  });

  test('the saints from the date page, names only', () {
    const page = '''== Feste e ricorrenze ==
=== Civili ===
* Qualcosa
=== Religiose ===
[[Cristianesimo]]:
* Santi [[Azaria, Anania e Misaele]]
* San [[Briaco eremita]]
* Santa [[Begga di Andenne]], badessa
* Sant'[[Olimpia di Nicomedia]], vedova
* Santa [[Wivine di Gran Bigard]] (Vivina), badessa
* Beato [[Giacinto Maria Cormier]], domenicano
== Altri progetti ==''';
    expect(parseSaints(page), ['Santi Azaria, Anania e Misaele', 'San Briaco eremita', 'Santa Begga di Andenne', "Sant'Olimpia di Nicomedia", 'Santa Wivine di Gran Bigard']);
  });

  test('pages are asked by the date, in the language of the paper', () async {
    final asked = <String>[];
    final client = MockClient((req) async {
      asked.add(req.url.queryParameters['page'] ?? req.url.toString());
      return http.Response(jsonEncode({'parse': {'wikitext': '{{Cdg|citazione=Ciao.|autore=X}}'}}), 200);
    });
    final a = AlmanacSource(client);
    await a.quote(DateTime(2026, 12, 17), 'it');
    await a.quote(DateTime(2026, 12, 17), 'en');
    await a.saints(DateTime(2026, 12, 17));
    expect(asked, ['Template:Qotd/17dicembre', 'Wikiquote:Quote of the day/December 17, 2026', '17 dicembre']);
  });

  test('the word of the day falls back to yesterday when today has none yet', () async {
    final client = MockClient((req) async {
      final page = req.url.queryParameters['page']!;
      return page.endsWith('December 17') ? http.Response('{"error":{"code":"missingtitle"}}', 200) : http.Response(jsonEncode({'parse': {'wikitext': '{{WOTD|serendipity|noun|A happy accident.}}'}}), 200);
    });
    expect((await AlmanacSource(client).word(DateTime(2026, 12, 17)))!.word, 'serendipity');
  });

  test('the horoscope of a sign', () async {
    final client = MockClient((req) async {
      expect(req.url.queryParameters['sign'], 'aries');
      return http.Response(jsonEncode({'data': {'date': '2026-12-16', 'sign': 'Aries', 'horoscope': ' Today is a good day. '}}), 200);
    });
    final h = await AlmanacSource(client).horoscope('aries');
    expect(h!.text, 'Today is a good day.');
  });

  test('fuel: the averages of one region, matched however the region is written', () {
    const csv = '''Aggiornamento 16-12-2026
REGIONE;TIPOLOGIA;EROGAZIONE;PREZZO MEDIO
Abruzzo;Gasolio;SELF;2.151
Emilia Romagna;Benzina;SELF;1.890
Emilia Romagna;Gasolio;SELF;2.150
Bolzano;Benzina;SELF;1.888
Trento;Benzina;SELF;1.870''';
    final e = parseFuel(csv, 'Emilia-Romagna')!;
    expect(e.region, 'Emilia Romagna');
    expect(e.updated, DateTime(2026, 12, 16));
    expect([for (final p in e.prices) (p.fuel, p.service, p.price)], [('Benzina', 'SELF', 1.890), ('Gasolio', 'SELF', 2.150)]);
    expect(parseFuel(csv, 'Trentino-Alto Adige', province: 'Bolzano')!.prices.single.price, 1.888);
    expect(parseFuel(csv, 'Trentino-Alto Adige')!.region, 'Trento');
    expect(parseFuel(csv, 'Lazio'), isNull);
  });
}
