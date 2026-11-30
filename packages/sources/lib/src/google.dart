import 'package:http/http.dart' as http;

import 'agenda.dart';
import 'http.dart';
import 'mail.dart';
import 'oauth.dart';

/// Google account: Calendar (read only) and Gmail headers. Scopes are the narrowest
/// that do the job; Gmail bodies cannot be read with `gmail.metadata`.
abstract final class Google {
  static const scopes = [
    'openid',
    'email',
    'profile',
    'https://www.googleapis.com/auth/calendar.readonly',
    'https://www.googleapis.com/auth/gmail.metadata',
  ];

  /// A native OAuth client. The redirect is the app's own scheme for the iOS and
  /// Android types (the reversed client id on iOS, the package name on Android), a
  /// loopback address for the desktop type, which also has a [clientSecret].
  static OAuthConfig config({required String clientId, required String redirectUri, String? clientSecret}) => OAuthConfig(
        authorizeEndpoint: Uri.parse('https://accounts.google.com/o/oauth2/v2/auth'),
        tokenEndpoint: Uri.parse('https://oauth2.googleapis.com/token'),
        revokeEndpoint: Uri.parse('https://oauth2.googleapis.com/revoke'),
        clientId: clientId,
        redirectUri: redirectUri,
        clientSecret: clientSecret,
        scopes: scopes,
        authorizeParams: const {'prompt': 'consent select_account', 'access_type': 'offline'},
      );

  /// The iOS redirect for a client id: `com.googleusercontent.apps.<id>:/oauth2redirect`.
  static String iosRedirect(String clientId) =>
      'com.googleusercontent.apps.${clientId.replaceAll('.apps.googleusercontent.com', '')}:/oauth2redirect';
}

Future<Map<String, String>> _auth(AccessToken token) async => {'Authorization': 'Bearer ${await token()}'};

class GoogleCalendar implements AgendaSource {
  GoogleCalendar(this._http, this._token);
  final http.Client _http;
  final AccessToken _token;
  static final _base = Uri.parse('https://www.googleapis.com/calendar/v3/');

  @override
  String get provider => 'google';

  Future<List<(CalendarInfo, bool)>> _calendars() async {
    final json = await fetchJson(_http, _base.resolve('users/me/calendarList?minAccessRole=reader'), 'Google Calendar', headers: await _auth(_token));
    return [
      for (final c in (json['items'] as List? ?? const []).cast<Map<String, Object?>>())
        (CalendarInfo(id: c['id']! as String, name: (c['summaryOverride'] ?? c['summary'] ?? '') as String, provider: provider), c['selected'] == true),
    ];
  }

  @override
  Future<List<CalendarInfo>> calendars() async => [for (final (c, _) in await _calendars()) c];

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    // By default the calendars the user shows in Google Calendar.
    final cals = [for (final (c, shown) in await _calendars()) if (calendarIds?.contains(c.id) ?? shown) c];
    final out = <CalendarEvent>[];
    for (final cal in cals) {
      final uri = _base.resolve('calendars/${Uri.encodeComponent(cal.id)}/events').replace(queryParameters: {
        'timeMin': from.toUtc().toIso8601String(),
        'timeMax': to.toUtc().toIso8601String(),
        'singleEvents': 'true',
        'orderBy': 'startTime',
        'maxResults': '50',
      });
      final json = await fetchJson(_http, uri, 'Google Calendar', headers: await _auth(_token));
      for (final e in (json['items'] as List? ?? const []).cast<Map<String, Object?>>()) {
        if (e['status'] == 'cancelled') continue;
        final declined = (e['attendees'] as List? ?? const []).cast<Map<String, Object?>>().any((a) => a['self'] == true && a['responseStatus'] == 'declined');
        if (declined) continue;
        final start = e['start'] as Map<String, Object?>? ?? const {}, end = e['end'] as Map<String, Object?>? ?? const {};
        final allDay = start['date'] != null;
        DateTime at(Map<String, Object?> m) => allDay ? DateTime.parse(m['date']! as String) : DateTime.parse(m['dateTime']! as String).toLocal();
        out.add(CalendarEvent(
          title: (e['summary'] ?? '') as String,
          start: at(start),
          end: at(end),
          allDay: allDay,
          location: e['location'] as String?,
          calendar: cal.name,
        ));
      }
    }
    return out;
  }
}

class Gmail implements MailSource {
  Gmail(this._http, this._token, {required this.account});
  final http.Client _http;
  final AccessToken _token;
  final String account;
  static final _base = Uri.parse('https://gmail.googleapis.com/gmail/v1/users/me/');

  @override
  String get provider => 'google';

  @override
  Future<MailSummary> unread({int limit = 20}) async {
    final headers = await _auth(_token);
    final inbox = await fetchJson(_http, _base.resolve('labels/INBOX'), 'Gmail', headers: headers);
    // gmail.metadata cannot search (no `q`): list the unread inbox, read labels and headers.
    final list = await fetchJson(_http, _base.resolve('messages?labelIds=INBOX&labelIds=UNREAD&maxResults=$limit'), 'Gmail', headers: headers);
    final ids = [for (final m in (list['messages'] as List? ?? const []).cast<Map<String, Object?>>()) m['id']];
    final messages = await Future.wait(ids.map((id) async {
      final full = await fetchJson(
        _http,
        _base.resolve('messages/$id?format=metadata&metadataHeaders=From&metadataHeaders=Subject&metadataHeaders=Importance&metadataHeaders=X-Priority'),
        'Gmail',
        headers: headers,
      );
      final h = {
        for (final x in ((full['payload'] as Map?)?['headers'] as List? ?? const []).cast<Map<String, Object?>>()) (x['name']! as String).toLowerCase(): x['value'] as String? ?? '',
      };
      final labels = {...(full['labelIds'] as List? ?? const []).cast<String>()};
      final ms = int.tryParse('${full['internalDate']}');
      return MailMessage(
        from: senderName(h['from'] ?? ''),
        address: senderAddress(h['from'] ?? ''),
        subject: h['subject'] ?? '',
        received: ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
        marked: labels.contains('IMPORTANT'),
        flagged: labels.contains('STARRED'),
        highPriority: (h['importance'] ?? '').toLowerCase() == 'high' || RegExp(r'^\s*[12]\b').hasMatch(h['x-priority'] ?? ''),
      );
    }));
    return MailSummary(account: account, unread: (inbox['messagesUnread'] as num?)?.toInt() ?? messages.length, messages: messages);
  }
}
