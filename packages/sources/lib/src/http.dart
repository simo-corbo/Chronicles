import 'dart:convert';

import 'package:http/http.dart' as http;

/// Raised when a source cannot answer. Carries no response body: it may be personal data.
class SourceException implements Exception {
  const SourceException(this.source, this.reason);
  final String source;
  final String reason;

  @override
  String toString() => 'SourceException($source: $reason)';
}

const userAgent = 'Chronicles/1.0 (personal thermal printout)';
const defaultTimeout = Duration(seconds: 15);

Future<http.Response> fetch(http.Client client, Uri uri, String source, {Map<String, String> headers = const {}}) async {
  final http.Response res;
  try {
    res = await client.get(uri, headers: {'User-Agent': userAgent, ...headers}).timeout(defaultTimeout);
  } on Exception catch (e) {
    throw SourceException(source, e.runtimeType.toString());
  }
  if (res.statusCode != 200) throw SourceException(source, 'HTTP ${res.statusCode}');
  return res;
}

Future<Map<String, Object?>> fetchJson(http.Client client, Uri uri, String source, {Map<String, String> headers = const {}}) async {
  final res = await fetch(client, uri, source, headers: headers);
  try {
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
  } on FormatException {
    throw SourceException(source, 'invalid JSON');
  }
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Stable 32-bit hash (FNV-1a) for deterministic, per-day choices.
int stableHash(String text) {
  var hash = 0x811C9DC5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
