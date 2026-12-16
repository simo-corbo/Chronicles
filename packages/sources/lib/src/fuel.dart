import 'dart:convert';

import 'package:http/http.dart' as http;

import 'extras.dart' show placeKey;
import 'http.dart';

/// One average price: the fuel, how it is served, euro per litre (per kilo for methane).
class FuelPrice {
  const FuelPrice(this.fuel, this.service, this.price);

  /// `Benzina`, `Gasolio`, `GPL`, `Metano`, as the ministry names them.
  final String fuel;

  /// `SELF` or `SERVITO`.
  final String service;
  final double price;
}

/// The day's average fuel prices of one region.
class FuelPrices {
  const FuelPrices(this.region, this.updated, this.prices);
  final String region;
  final DateTime? updated;
  final List<FuelPrice> prices;
}

/// Average prices by region from the Italian ministry (MIMIT, open data, IODL 2.0),
/// taken at 8 every morning: one small file for all regions.
class FuelSource {
  FuelSource(this.client);
  final http.Client client;

  static final url = Uri.parse('https://www.mimit.gov.it/images/stories/carburanti/MediaRegionaleStradale.csv');

  /// The averages of [region] (as the app names regions, e.g. `Emilia-Romagna`; for
  /// Trentino-Alto Adige, [province] picks Bolzano or Trento), or null if not listed.
  Future<FuelPrices?> region(String region, {String province = ''}) async {
    final res = await fetch(client, url, 'fuel');
    return parseFuel(latin1.decode(res.bodyBytes, allowInvalid: true), region, province: province);
  }
}

FuelPrices? parseFuel(String csv, String region, {String province = ''}) {
  final want = placeKey(region) == placeKey('Trentino-Alto Adige') ? (placeKey(province).contains('bolzano') ? 'bolzano' : 'trento') : placeKey(region);
  DateTime? updated;
  final prices = <FuelPrice>[];
  String? name;
  for (final line in const LineSplitter().convert(csv)) {
    final date = RegExp(r'(\d{2})-(\d{2})-(\d{4})').firstMatch(line);
    if (updated == null && date != null && !line.contains(';')) {
      updated = DateTime(int.parse(date[3]!), int.parse(date[2]!), int.parse(date[1]!));
      continue;
    }
    final f = line.split(';');
    if (f.length < 4 || placeKey(f[0]) != want) continue;
    final price = double.tryParse(f[3].trim().replaceAll(',', '.'));
    if (price == null) continue;
    name = f[0].trim();
    prices.add(FuelPrice(f[1].trim(), f[2].trim(), price));
  }
  return prices.isEmpty ? null : FuelPrices(name!, updated, prices);
}
