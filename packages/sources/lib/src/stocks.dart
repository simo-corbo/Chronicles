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
  static const indices = [
    StockPick('FTSEMIB.MI', 'FTSE MIB'),
    StockPick('^STOXX50E', 'Euro Stoxx 50'),
    StockPick('^GDAXI', 'DAX'),
    StockPick('^GSPC', 'S&P 500'),
    StockPick('^IXIC', 'Nasdaq'),
    StockPick('^N225', 'Nikkei 225'),
  ];

  /// In euro.
  static const crypto = [
    StockPick('BTC-EUR', 'Bitcoin'),
    StockPick('ETH-EUR', 'Ethereum'),
    StockPick('SOL-EUR', 'Solana'),
  ];

  /// Futures, in their own currency (dollars; euro for the TTF gas).
  static const commodities = [
    StockPick('GC=F', 'Oro'),
    StockPick('SI=F', 'Argento'),
    StockPick('BZ=F', 'Brent'),
    StockPick('CL=F', 'WTI'),
    StockPick('TTF=F', 'Gas TTF'),
  ];

  static const popular = [...indices, ...crypto, ...commodities];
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

/// One chart response: the last price, the close of the trading day before it and the
/// month of closes.
Quote? parseChart(Map<String, Object?> json, StockPick pick) {
  final result = ((json['chart'] as Map?)?['result'] as List?)?.firstOrNull as Map?;
  if (result == null) return null;
  final meta = (result['meta'] as Map).cast<String, Object?>();
  final quote = (((result['indicators'] as Map?)?['quote'] as List?)?.firstOrNull as Map?)?.cast<String, Object?>();
  final stamps = result['timestamp'] as List? ?? const [];
  final rawCloses = quote?['close'] as List? ?? const [];
  // Exchange-local trading day of a Unix time.
  final offset = (meta['gmtoffset'] as num?)?.toInt() ?? 0;
  DateTime day(num t) {
    final d = DateTime.fromMillisecondsSinceEpoch((t.toInt() + offset) * 1000, isUtc: true);
    return DateTime.utc(d.year, d.month, d.day);
  }

  // Bars with a close (today's may still be empty), oldest first.
  final bars = <(DateTime, double)>[
    for (var i = 0; i < rawCloses.length && i < stamps.length; i++)
      if (rawCloses[i] is num && stamps[i] is num) (day(stamps[i] as num), (rawCloses[i] as num).toDouble()),
  ];
  final closes = [for (final b in bars) b.$2];
  final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? (closes.isEmpty ? null : closes.last);
  if (price == null) return null;
  final marketTime = meta['regularMarketTime'] is num ? meta['regularMarketTime']! as num : null;
  // The change is against the last close of a day before the price's own day. Today's
  // bar, when present, closes at the price only approximately, so days are compared,
  // not values.
  final today = marketTime != null ? day(marketTime) : (bars.isEmpty ? null : bars.last.$1);
  final before = [for (final b in bars) if (today == null || b.$1.isBefore(today)) b.$2];
  final previous = before.isNotEmpty ? before.last : (meta['chartPreviousClose'] as num?)?.toDouble();
  final time = marketTime != null ? DateTime.fromMillisecondsSinceEpoch(marketTime.toInt() * 1000) : DateTime.now();
  return Quote(pick: pick, currency: meta['currency'] as String? ?? '', price: price, previous: previous, closes: closes, time: time);
}
