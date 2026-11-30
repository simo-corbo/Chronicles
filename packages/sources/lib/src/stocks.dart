import 'package:http/http.dart' as http;

import 'http.dart';

// ---------------------------------------------------------------------------------
// Stock quotes. Only the chosen symbols are sent; no account, no key.

/// A security or index the user follows, as saved in the settings.
class StockPick {
  const StockPick(this.symbol, this.name);
  final String symbol;
  final String name;

  Map<String, Object?> toJson() => {'symbol': symbol, 'name': name};
  factory StockPick.fromJson(Map<String, Object?> j) => StockPick(j['symbol']! as String, j['name'] as String? ?? j['symbol']! as String);

  /// Indices and commodities offered as one-tap choices.
  static const popular = [
    StockPick('FTSEMIB.MI', 'FTSE MIB'),
    StockPick('^STOXX50E', 'Euro Stoxx 50'),
    StockPick('^GDAXI', 'DAX'),
    StockPick('^GSPC', 'S&P 500'),
    StockPick('^IXIC', 'Nasdaq'),
    StockPick('^N225', 'Nikkei 225'),
    StockPick('GC=F', 'Oro'),
    StockPick('BZ=F', 'Brent'),
    StockPick('BTC-EUR', 'Bitcoin'),
  ];
}

class Quote {
  const Quote({required this.pick, required this.currency, required this.price, required this.previous, required this.closes, required this.time});
  final StockPick pick;
  final String currency;

  /// Last price (the latest close before the morning edition).
  final double price;

  /// The close before [price], for the change.
  final double? previous;

  /// Daily closes of the last month, oldest first, for the sparkline.
  final List<double> closes;
  final DateTime time;

  double? get changePercent => previous == null || previous == 0 ? null : (price - previous!) / previous! * 100;
}

/// A search result for the picker.
class QuoteMatch {
  const QuoteMatch({required this.symbol, required this.name, required this.exchange, required this.type});
  final String symbol;
  final String name;
  final String exchange;
  final String type;
}

abstract interface class QuotesSource {
  Future<List<Quote>> quotes(List<StockPick> picks);
  Future<List<QuoteMatch>> search(String text);
}

/// Yahoo Finance public chart and search endpoints. Not an official API: it may change,
/// so it sits behind [QuotesSource] and a failure only leaves the block empty.
class YahooQuotes implements QuotesSource {
  YahooQuotes(this.client);
  final http.Client client;

  @override
  Future<List<Quote>> quotes(List<StockPick> picks) async {
    final out = await Future.wait(picks.map((p) async {
      try {
        return await _quote(p);
      } on SourceException {
        return null;
      }
    }));
    final found = [for (final q in out) ?q];
    if (found.isEmpty && picks.isNotEmpty) throw const SourceException('stocks', 'no quotes');
    return found;
  }

  Future<Quote?> _quote(StockPick pick) async {
    final json = await fetchJson(client, Uri.https('query1.finance.yahoo.com', '/v8/finance/chart/${pick.symbol}', {'range': '1mo', 'interval': '1d'}), 'stocks');
    return parseChart(json, pick);
  }

  @override
  Future<List<QuoteMatch>> search(String text) async {
    final q = text.trim();
    if (q.length < 2) return const [];
    final json = await fetchJson(client, Uri.https('query1.finance.yahoo.com', '/v1/finance/search', {'q': q, 'quotesCount': '8', 'newsCount': '0'}), 'stocks');
    return [
      for (final m in (json['quotes'] as List? ?? const []).cast<Map<String, Object?>>())
        if (m['symbol'] is String && const {'EQUITY', 'INDEX', 'ETF', 'FUTURE', 'CRYPTOCURRENCY', 'MUTUALFUND'}.contains(m['quoteType']))
          QuoteMatch(
            symbol: m['symbol']! as String,
            name: (m['shortname'] ?? m['longname'] ?? m['symbol'])! as String,
            exchange: m['exchDisp'] as String? ?? '',
            type: m['quoteType']! as String,
          ),
    ];
  }
}

/// One chart response: the last close, the one before and the month of closes.
Quote? parseChart(Map<String, Object?> json, StockPick pick) {
  final result = ((json['chart'] as Map?)?['result'] as List?)?.firstOrNull as Map?;
  if (result == null) return null;
  final meta = (result['meta'] as Map).cast<String, Object?>();
  final quote = (((result['indicators'] as Map?)?['quote'] as List?)?.firstOrNull as Map?)?.cast<String, Object?>();
  final closes = [for (final c in (quote?['close'] as List? ?? const [])) if (c is num) c.toDouble()];
  final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? (closes.isEmpty ? null : closes.last);
  if (price == null) return null;
  // The last close may be today's (same as the price): the change is against the one before.
  final previous = closes.length >= 2 ? ((closes.last - price).abs() < 1e-9 ? closes[closes.length - 2] : closes.last) : (meta['chartPreviousClose'] as num?)?.toDouble();
  final time = meta['regularMarketTime'] is num ? DateTime.fromMillisecondsSinceEpoch((meta['regularMarketTime']! as num).toInt() * 1000) : DateTime.now();
  return Quote(pick: pick, currency: meta['currency'] as String? ?? '', price: price, previous: previous, closes: closes, time: time);
}
