import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:test/test.dart';

void main() {
  PlaceMatch m(String region, String province) => PlaceMatch(const Place('x', 0, 0), region: region, province: province, countryCode: 'IT');

  test('Italian area from a geocoding match', () {
    expect(italianArea(m('Lombardia', 'Provincia di Bergamo')), ('Lombardia', 'Bergamo'));
    expect(italianArea(m('Emilia-Romagna', 'Città Metropolitana di Bologna')), ('Emilia-Romagna', 'Bologna'));
    expect(italianArea(m('Abruzzo', "Provincia dell'Aquila")), ('Abruzzo', "L'Aquila"));
    expect(italianArea(m('Lombardia', 'Provincia di Monza e della Brianza')), ('Lombardia', 'Monza e Brianza'));
    expect(italianArea(m('Trentino-Alto Adige', 'Provincia autonoma di Bolzano - Alto Adige')), ('Trentino-Alto Adige', 'Bolzano'));
    expect(italianArea(const PlaceMatch(Place('x', 0, 0), region: 'Bavaria', countryCode: 'DE')), isNull);
  });

  test('the table has every province', () {
    expect(italianProvinces.length, 20);
    expect(italianProvinces.values.expand((p) => p).length, 107);
  });
}
