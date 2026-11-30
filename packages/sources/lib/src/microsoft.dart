import 'package:http/http.dart' as http;

import 'agenda.dart';
import 'http.dart';
import 'mail.dart';
import 'oauth.dart';

/// Microsoft account (personal or work/school): Outlook calendar and mail headers via
/// Microsoft Graph. `Mail.ReadBasic` excludes bodies and attachments.
abstract final class Microsoft {
  static const scopes = ['openid', 'profile', 'email', 'offline_access', 'User.Read', 'Calendars.Read', 'Mail.ReadBasic'];

  static OAuthConfig config({required String clientId, required String redirectUri}) => OAuthConfig(
        authorizeEndpoint: Uri.parse('https://login.microsoftonline.com/common/oauth2/v2.0/authorize'),
        tokenEndpoint: Uri.parse('https://login.microsoftonline.com/common/oauth2/v2.0/token'),
        clientId: clientId,
        redirectUri: redirectUri,
        scopes: scopes,
        authorizeParams: const {'prompt': 'select_account'},
      );
}

final _graph = Uri.parse('https://graph.microsoft.com/v1.0/');

/// Graph date-times have seven fractional digits and no zone (the zone is asked for
/// in the `Prefer` header).
DateTime graphTime(String value, {bool utc = true}) {
  final m = RegExp(r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})(\.\d{1,6})?').firstMatch(value);
  if (m == null) return DateTime.parse(value);
  final base = '${m.group(1)}${m.group(2) ?? ''}';
  return utc ? DateTime.parse('${base}Z').toLocal() : DateTime.parse(base);
}

class OutlookCalendar implements AgendaSource {
  OutlookCalendar(this._http, this._token);
  final http.Client _http;
  final AccessToken _token;

  @override
  String get provider => 'microsoft';

  @override
  Future<List<CalendarInfo>> calendars() async {
    final json = await fetchJson(_http, _graph.resolve(r'me/calendars?$select=id,name'), 'Outlook', headers: {'Authorization': 'Bearer ${await _token()}'});
    return [
      for (final c in (json['value'] as List? ?? const []).cast<Map<String, Object?>>()) CalendarInfo(id: c['id']! as String, name: c['name'] as String? ?? '', provider: provider),
    ];
  }

  @override
  Future<List<CalendarEvent>> events(DateTime from, DateTime to, {Set<String>? calendarIds}) async {
    final headers = {'Authorization': 'Bearer ${await _token()}', 'Prefer': 'outlook.timezone="UTC"'};
    final paths = calendarIds == null ? ['me/calendarView'] : [for (final id in calendarIds) 'me/calendars/${Uri.encodeComponent(id)}/calendarView'];
    final out = <CalendarEvent>[];
    for (final path in paths) {
      final uri = _graph.resolve(path).replace(queryParameters: {
        'startDateTime': from.toUtc().toIso8601String(),
        'endDateTime': to.toUtc().toIso8601String(),
        r'$select': 'subject,start,end,isAllDay,location,isCancelled,responseStatus',
        r'$top': '50',
      });
      final json = await fetchJson(_http, uri, 'Outlook', headers: headers);
      for (final e in (json['value'] as List? ?? const []).cast<Map<String, Object?>>()) {
        if (e['isCancelled'] == true) continue;
        if ((e['responseStatus'] as Map?)?['response'] == 'declined') continue;
        final allDay = e['isAllDay'] == true;
        // All-day events are midnight-to-midnight in their own zone: keep the date only.
        DateTime at(String key) => graphTime((e[key] as Map)['dateTime']! as String, utc: !allDay);
        final place = ((e['location'] as Map?)?['displayName'] as String?)?.trim();
        out.add(CalendarEvent(
          title: e['subject'] as String? ?? '',
          start: at('start'),
          end: at('end'),
          allDay: allDay,
          location: place == null || place.isEmpty ? null : place,
          calendar: 'Outlook',
        ));
      }
    }
    return out..sort((a, b) => a.start.compareTo(b.start));
  }
}

class OutlookMail implements MailSource {
  OutlookMail(this._http, this._token, {required this.account});
  final http.Client _http;
  final AccessToken _token;
  final String account;

  @override
  String get provider => 'microsoft';

  @override
  Future<MailSummary> unread({int limit = 20}) async {
    final headers = {'Authorization': 'Bearer ${await _token()}'};
    final inbox = await fetchJson(_http, _graph.resolve(r'me/mailFolders/inbox?$select=unreadItemCount'), 'Outlook', headers: headers);
    // Default order is newest first; Graph refuses $orderby on a property not in $filter.
    final list = await fetchJson(
      _http,
      _graph.resolve('me/mailFolders/inbox/messages').replace(queryParameters: {
        r'$filter': 'isRead eq false',
        r'$top': '$limit',
        r'$select': 'subject,from,receivedDateTime,importance,flag,inferenceClassification',
      }),
      'Outlook',
      headers: headers,
    );
    final messages = [
      for (final m in (list['value'] as List? ?? const []).cast<Map<String, Object?>>())
        MailMessage(
          from: (((m['from'] as Map?)?['emailAddress'] as Map?)?['name'] as String?) ?? (((m['from'] as Map?)?['emailAddress'] as Map?)?['address'] as String?) ?? '',
          address: ((((m['from'] as Map?)?['emailAddress'] as Map?)?['address'] as String?) ?? '').toLowerCase(),
          subject: m['subject'] as String? ?? '',
          received: m['receivedDateTime'] == null ? null : DateTime.parse(m['receivedDateTime']! as String).toLocal(),
          marked: m['inferenceClassification'] == 'focused',
          flagged: (m['flag'] as Map?)?['flagStatus'] == 'flagged',
          highPriority: m['importance'] == 'high',
        ),
    ];
    return MailSummary(account: account, unread: (inbox['unreadItemCount'] as num?)?.toInt() ?? messages.length, messages: messages);
  }
}
