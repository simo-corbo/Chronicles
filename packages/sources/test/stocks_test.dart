import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const marketTime = 1796055167; // a Monday afternoon

/// Daily bars ending on the price's own day ([lastIsToday]) or on the day before.
Map<String, Object?> chart(List<num?> closes, num price, {bool lastIsToday = true}) => {
      'chart': {
        'result': [
          {
            'meta': {'currency': 'EUR', 'symbol': 'ENEL.MI', 'regularMarketPrice': price, 'regularMarketTime': marketTime, 'gmtoffset': 3600},
            'timestamp': [for (var i = 0; i < closes.length; i++) marketTime - (closes.length - i - (lastIsToday ? 1 : 0)) * 86400],
            'indicators': {
              'quote': [
                {'close': closes},
              ],
            },
          },
        ],
      },
    };

void main() {
  const enel = StockPick('ENEL.MI', 'Enel');

  test('change against the close before the last price', () {
    final q = parseChart(chart([9.0, null, 9.5, 10.0], 10.0), enel)!;
    expect(q.price, 10.0);
    expect(q.previous, 9.5);
    expect(q.changePercent!.toStringAsFixed(2), '5.26');
    expect(q.closes, [9.0, 9.5, 10.0]);
  });

  test('a price newer than the last close compares with that close', () {
    final q = parseChart(chart([9.0, 9.5], 10.0, lastIsToday: false), enel)!;
    expect(q.previous, 9.5);
  });

  test("today's bar closes at the price only approximately: still the day before", () {
    final q = parseChart(chart([7297.49, 7344.72998046875], 7344.73), enel)!;
    expect(q.previous, 7297.49);
    expect(q.changePercent!.toStringAsFixed(2), '0.65');
  });

  test("today's bar still empty: the last close is the previous one", () {
    expect(parseChart(chart([24.1, 24.485, null], 24.675), enel)!.previous, 24.485);
  });

  test('sends only the symbol; a missing quote is skipped', () async {
    final seen = <Uri>[];
    final client = MockClient((r) async {
      seen.add(r.url);
      if (r.url.path.contains('NOPE')) return http.Response('', 404);
      return http.Response(jsonEncode(chart([1, 2], 2)), 200);
    });
    final quotes = await YahooQuotes(client).quotes([enel, const StockPick('NOPE', 'x')]);
    expect(quotes.map((q) => q.pick.symbol), ['ENEL.MI']);
    expect(seen.every((u) => u.queryParameters.keys.toSet().difference({'range', 'interval'}).isEmpty), isTrue);
  });

  test('search keeps securities, indices and funds', () async {
    final client = MockClient((_) async => http.Response(
        jsonEncode({
          'quotes': [
            {'symbol': 'RACE.MI', 'shortname': 'FERRARI', 'exchDisp': 'Milano', 'quoteType': 'EQUITY'},
            {'symbol': 'X', 'quoteType': 'OPTION'},
          ],
        }),
        200));
    final r = await YahooQuotes(client).search('ferrari');
    expect(r.single.symbol, 'RACE.MI');
    expect(r.single.exchange, 'Milano');
  });
}
