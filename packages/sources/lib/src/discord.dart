import 'dart:convert';

import 'package:http/http.dart' as http;

import 'http.dart';

class DiscordChannel {
  const DiscordChannel(this.id, this.name);
  final String id;
  final String name;
}

/// Mirrors the relay's minimal message shape (see relay/src/types.ts).
class DiscordMessage {
  const DiscordMessage({
    required this.id,
    required this.channelId,
    required this.authorName,
    required this.authorIsBot,
    required this.content,
    required this.timestamp,
    required this.pinned,
    required this.mentionsMe,
    required this.reactions,
    required this.attachments,
  });

  factory DiscordMessage.fromJson(Map<String, Object?> j) {
    final author = j['author']! as Map<String, Object?>;
    return DiscordMessage(
      id: j['id']! as String,
      channelId: j['channelId']! as String,
      authorName: author['name']! as String,
      authorIsBot: author['bot'] as bool? ?? false,
      content: j['content'] as String? ?? '',
      timestamp: DateTime.parse(j['timestamp']! as String),
      pinned: j['pinned'] as bool? ?? false,
      mentionsMe: j['mentionsMe'] as bool? ?? false,
      reactions: j['reactions'] as int? ?? 0,
      attachments: j['attachments'] as int? ?? 0,
    );
  }

  final String id;
  final String channelId;
  final String authorName;
  final bool authorIsBot;
  final String content;
  final DateTime timestamp;
  final bool pinned;
  final bool mentionsMe;
  final int reactions;
  final int attachments;
}

class ChannelQuery {
  const ChannelQuery(this.channelId, {this.after, this.limit = 20, this.pinned = false});
  final String channelId;
  final String? after;
  final int limit;
  final bool pinned;

  Map<String, Object?> toJson() => {'id': channelId, 'after': ?after, 'limit': limit, 'pinned': pinned};
}

class DiscordDigest {
  const DiscordDigest(this.channels, this.mentions);
  final Map<String, List<DiscordMessage>> channels;
  final List<DiscordMessage> mentions;
}

/// Client for the Chronicles relay. The access token stays on the phone and is sent
/// only to the relay, which checks it with Discord on every request.
class DiscordRelay {
  DiscordRelay(this.client, this.baseUri, this.accessToken);

  final http.Client client;
  final Uri baseUri;
  final Future<String> Function() accessToken;

  Future<Map<String, String>> _headers() async => {
        'Authorization': 'Bearer ${await accessToken()}',
        'Content-Type': 'application/json',
        'User-Agent': userAgent,
      };

  Future<List<DiscordChannel>> channels() async {
    final json = await fetchJson(client, baseUri.resolve('/v1/channels'), 'discord', headers: await _headers());
    return [for (final c in (json['channels']! as List<Object?>).cast<Map<String, Object?>>()) DiscordChannel(c['id']! as String, c['name']! as String)];
  }

  Future<DiscordDigest> digest(List<ChannelQuery> queries, {String? mentionsAfter, bool mentions = false}) async {
    final body = jsonEncode({
      'channels': [for (final q in queries) q.toJson()],
      if (mentions) 'mentions': {'after': ?mentionsAfter},
    });
    final http.Response res;
    try {
      res = await client.post(baseUri.resolve('/v1/messages'), headers: await _headers(), body: body).timeout(defaultTimeout);
    } on Exception catch (e) {
      throw SourceException('discord', e.runtimeType.toString());
    }
    if (res.statusCode != 200) {
      final code = (jsonDecode(res.body) as Map<String, Object?>?)?['error'] ?? 'HTTP ${res.statusCode}';
      throw SourceException('discord', code.toString());
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
    List<DiscordMessage> parse(Object? list) => [for (final m in (list! as List<Object?>).cast<Map<String, Object?>>()) DiscordMessage.fromJson(m)];
    return DiscordDigest(
      {for (final c in (json['channels']! as List<Object?>).cast<Map<String, Object?>>()) c['id']! as String: parse(c['messages'])},
      parse(json['mentions']),
    );
  }
}
