import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('finds places by name, with region and country', () async {
    Uri? asked;
    final client = MockClient((req) async {
      asked = req.url;
      return http.Response(
          jsonEncode({
            'results': [
              {'name': 'Milano', 'latitude': 45.46, 'longitude': 9.19, 'admin1': 'Lombardia', 'country': 'Italia'},
              {'name': 'Milano Marittima', 'latitude': 44.27, 'longitude': 12.35, 'country': 'Italia'},
            ],
          }),
          200);
    });
    final r = await OpenMeteoGeocoding(client).search(' Milano ');
    expect(asked!.queryParameters['name'], 'Milano');
    expect(r.first.place.name, 'Milano');
    expect(r.first.description, 'Lombardia, Italia');
    expect(r.last.description, 'Italia');
  });

  test('no request for one letter; no results is an empty list', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('{}', 200);
    });
    expect(await OpenMeteoGeocoding(client).search('M'), isEmpty);
    expect(calls, 0);
    expect(await OpenMeteoGeocoding(client).search('Zzzz'), isEmpty);
  });
}
