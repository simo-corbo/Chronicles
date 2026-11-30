import 'dart:convert';
import 'dart:math';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

Future<String> token() async => 'tok';

void main() {
  group('OAuth with PKCE', () {
    final config = Google.config(clientId: '123-abc.apps.googleusercontent.com', redirectUri: Google.iosRedirect('123-abc.apps.googleusercontent.com'));

    test('authorization URL carries an S256 challenge and the app redirect', () {
      final pending = OAuthClient(MockClient((_) async => http.Response('', 500)), config, random: Random(1)).begin();
      final q = pending.url.queryParameters;
      expect(pending.url.host, 'accounts.google.com');
      expect(q['code_challenge'], OAuthClient.challenge(pending.verifier));
      expect(q['code_challenge_method'], 'S256');
      expect(q['redirect_uri'], 'com.googleusercontent.apps.123-abc:/oauth2redirect');
      expect(config.callbackScheme, 'com.googleusercontent.apps.123-abc');
      expect(q['scope'], contains('gmail.metadata'));
      expect(pending.verifier.length, greaterThanOrEqualTo(43));
    });

    test('RFC 7636 test vector', () {
      expect(OAuthClient.challenge('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'), 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
    });

    test('code exchange sends the verifier, no secret; claims come from the ID token', () async {
      late Map<String, String> form;
      final client = OAuthClient(MockClient((req) async {
        form = Uri.splitQueryString(req.body);
        final id = 'x.${base64Url.encode(utf8.encode(jsonEncode({'email': 'ada@example.com', 'name': 'Ada'}))).replaceAll('=', '')}.y';
        return jsonResponse({'access_token': 'a1', 'refresh_token': 'r1', 'expires_in': 3600, 'id_token': id});
      }), config);
      final pending = client.begin();
      final tokens = await client.finish(pending, Uri.parse('${config.redirectUri}?code=c1&state=${pending.state}'));
      expect(form['code_verifier'], pending.verifier);
      expect(form.containsKey('client_secret'), isFalse);
      expect(tokens.refreshToken, 'r1');
      expect(tokens.claims['email'], 'ada@example.com');
    });

    test('wrong state, denial and expired refresh are reported', () async {
      final client = OAuthClient(MockClient((_) async => jsonResponse({'error': 'invalid_grant'}, 400)), config);
      final pending = client.begin();
      expect(() => client.finish(pending, Uri.parse('x:/cb?code=c&state=nope')), throwsA(isA<OAuthException>().having((e) => e.code, 'code', 'state_mismatch')));
      expect(() => client.finish(pending, Uri.parse('x:/cb?error=access_denied')), throwsA(isA<OAuthException>().having((e) => e.code, 'code', 'denied')));
      final old = OAuthTokens(accessToken: 'a', expiresAt: DateTime(2000), refreshToken: 'r');
      expect(() => client.refresh(old), throwsA(isA<OAuthException>().having((e) => e.needsSignIn, 'needsSignIn', isTrue)));
    });

    test('refresh keeps the refresh token when the provider omits it', () async {
      final client = OAuthClient(MockClient((_) async => jsonResponse({'access_token': 'a2', 'expires_in': 3600})), config);
      final next = await client.refresh(OAuthTokens(accessToken: 'a', expiresAt: DateTime(2000), refreshToken: 'r', idToken: 'i'));
      expect((next.accessToken, next.refreshToken, next.idToken), ('a2', 'r', 'i'));
      expect(next.expired(DateTime.now()), isFalse);
    });

    test('desktop client: loopback redirect, secret on exchange and refresh', () async {
      final desktop = Google.config(clientId: '9-d.apps.googleusercontent.com', redirectUri: 'http://127.0.0.1:47321', clientSecret: 's3');
      expect(desktop.callbackScheme, 'http://127.0.0.1:47321');
      final forms = <Map<String, String>>[];
      final client = OAuthClient(MockClient((req) async {
        forms.add(Uri.splitQueryString(req.body));
        return jsonResponse({'access_token': 'a', 'refresh_token': 'r', 'expires_in': 3600});
      }), desktop);
      final pending = client.begin();
      expect(pending.url.queryParameters.containsKey('client_secret'), isFalse);
      final tokens = await client.finish(pending, Uri.parse('http://127.0.0.1:47321/?code=c&state=${pending.state}'));
      await client.refresh(tokens);
      expect(forms.map((f) => (f['grant_type'], f['client_secret'], f['redirect_uri'])), [
        ('authorization_code', 's3', 'http://127.0.0.1:47321'),
        ('refresh_token', 's3', null),
      ]);
    });
  });

  test('birthday names', () {
    expect(birthdayName('Compleanno di Ada Rossi'), 'Ada Rossi');
    expect(birthdayName("Ada Rossi's Birthday"), 'Ada Rossi');
    expect(birthdayName('Ada Rossi’s 30th Birthday'), 'Ada Rossi');
    expect(birthdayName('Ada Rossi - Compleanno'), 'Ada Rossi');
    expect(birthdayName('Ada Rossi'), 'Ada Rossi');
  });

  test('sender names', () {
    expect(senderName('"Ada Lovelace" <ada@example.com>'), 'Ada Lovelace');
    expect(senderName('Bob <bob@example.com>'), 'Bob');
    expect(senderName('<x@example.com>'), 'x@example.com');
    expect(senderName('plain@example.com'), 'plain@example.com');
  });

  group('Google', () {
    test('calendar: shown calendars only, all-day dates, declined and cancelled skipped', () async {
      final asked = <String>[];
      final client = MockClient((req) async {
        expect(req.headers['Authorization'], 'Bearer tok');
        asked.add(req.url.path);
        if (req.url.path.endsWith('calendarList')) {
          return jsonResponse({
            'items': [
              {'id': 'me@example.com', 'summary': 'Personale', 'selected': true},
              {'id': 'hidden', 'summary': 'Nascosto'},
            ],
          });
        }
        return jsonResponse({
          'items': [
            {'summary': 'Ferie', 'start': {'date': '2026-11-29'}, 'end': {'date': '2026-11-30'}},
            {'summary': 'Call', 'start': {'dateTime': '2026-11-29T09:30:00+01:00'}, 'end': {'dateTime': '2026-11-29T10:00:00+01:00'}, 'location': 'Teams'},
            {'summary': 'Annullato', 'status': 'cancelled', 'start': {'dateTime': '2026-11-29T11:00:00Z'}, 'end': {'dateTime': '2026-11-29T12:00:00Z'}},
            {
              'summary': 'Rifiutato',
              'start': {'dateTime': '2026-11-29T15:00:00Z'},
              'end': {'dateTime': '2026-11-29T16:00:00Z'},
              'attendees': [{'self': true, 'responseStatus': 'declined'}],
            },
          ],
        });
      });
      final events = await GoogleCalendar(client, token).events(DateTime(2026, 11, 29), DateTime(2026, 11, 30));
      expect(events.map((e) => e.title), ['Ferie', 'Call']);
      expect(events.first.allDay, isTrue);
      expect(events.first.start, DateTime(2026, 11, 29));
      expect(events.last.start.toUtc(), DateTime.utc(2026, 11, 29, 8, 30));
      expect(asked.where((p) => p.contains('hidden')), isEmpty);
    });

    test('gmail: unread count from the inbox label, sender and subject only', () async {
      final client = MockClient((req) async {
        final path = req.url.path;
        if (path.endsWith('labels/INBOX')) return jsonResponse({'messagesUnread': 12});
        if (path.endsWith('/messages')) {
          expect(req.url.queryParametersAll['labelIds'], ['INBOX', 'UNREAD']);
          return jsonResponse({'messages': [{'id': 'm1'}]});
        }
        expect(req.url.queryParameters['format'], 'metadata');
        return jsonResponse({
          'internalDate': '1764400000000',
          'payload': {
            'headers': [
              {'name': 'From', 'value': 'Ada <Ada@Example.com>'},
              {'name': 'Subject', 'value': 'Riunione'},
              {'name': 'X-Priority', 'value': '1 (Highest)'},
            ],
          },
          'labelIds': ['INBOX', 'UNREAD', 'STARRED'],
        });
      });
      final mail = await Gmail(client, token, account: 'me@example.com').unread();
      expect(mail.unread, 12);
      final m = mail.messages.single;
      expect((m.from, m.subject, m.address), ('Ada', 'Riunione', 'ada@example.com'));
      expect((m.marked, m.flagged, m.highPriority), (false, true, true));
    });
  });

  group('Microsoft', () {
    test('graph times with seven digits', () {
      expect(graphTime('2026-11-29T08:30:00.0000000').toUtc(), DateTime.utc(2026, 11, 29, 8, 30));
      expect(graphTime('2026-11-29T00:00:00.0000000', utc: false), DateTime(2026, 11, 29));
    });

    test('calendar view in UTC, all-day kept as a date, declined skipped', () async {
      final client = MockClient((req) async {
        expect(req.headers['Prefer'], 'outlook.timezone="UTC"');
        return jsonResponse({
          'value': [
            {'subject': 'Standup', 'start': {'dateTime': '2026-11-29T08:00:00.0000000'}, 'end': {'dateTime': '2026-11-29T08:15:00.0000000'}, 'location': {'displayName': ''}},
            {'subject': 'Festa', 'isAllDay': true, 'start': {'dateTime': '2026-11-29T00:00:00.0000000'}, 'end': {'dateTime': '2026-11-30T00:00:00.0000000'}},
            {'subject': 'No', 'responseStatus': {'response': 'declined'}, 'start': {'dateTime': '2026-11-29T10:00:00.0000000'}, 'end': {'dateTime': '2026-11-29T11:00:00.0000000'}},
          ],
        });
      });
      final events = await OutlookCalendar(client, token).events(DateTime(2026, 11, 29), DateTime(2026, 11, 30));
      expect(events.map((e) => e.title), ['Festa', 'Standup']);
      expect(events.first.start, DateTime(2026, 11, 29));
      expect(events.last.location, isNull);
    });

    test('mail: unread count and the latest unread', () async {
      final client = MockClient((req) async {
        if (req.url.path.endsWith('/inbox')) return jsonResponse({'unreadItemCount': 3});
        expect(req.url.queryParameters[r'$filter'], 'isRead eq false');
        return jsonResponse({
          'value': [
            {'subject': 'Fattura', 'from': {'emailAddress': {'name': 'Ufficio', 'address': 'U@example.com'}}, 'receivedDateTime': '2026-11-29T07:00:00Z', 'importance': 'normal', 'flag': {'flagStatus': 'flagged'}, 'inferenceClassification': 'focused'},
          ],
        });
      });
      final mail = await OutlookMail(client, token, account: 'me@outlook.com').unread();
      expect(mail.unread, 3);
      expect(mail.messages.single.from, 'Ufficio');
      expect((mail.messages.single.marked, mail.messages.single.flagged, mail.messages.single.address), (true, true, 'u@example.com'));
    });

    test('mail rules: any rule keeps a message; senders by address or domain', () {
      const plain = MailMessage(from: 'A', subject: 's', address: 'a@x.it');
      const relatore = MailMessage(from: 'R', subject: 's', address: 'relatore@uni.it');
      const focused = MailMessage(from: 'F', subject: 's', address: 'f@x.it', marked: true);
      const urgent = MailMessage(from: 'U', subject: 's', address: 'u@x.it', highPriority: true);
      const box = MailSummary(account: 'me', unread: 4, messages: [plain, relatore, focused, urgent]);
      expect(const MailRules().apply(box).messages.map((m) => m.from), ['F', 'U']);
      expect(const MailRules(senders: ['@UNI.it']).apply(box).messages.map((m) => m.from), ['R', 'F', 'U']);
      expect(const MailRules(marked: false, highPriority: false, senders: ['relatore@uni.it']).apply(box).messages.map((m) => m.from), ['R']);
      expect(const MailRules().apply(box).unread, 4, reason: 'the count is the whole inbox');
    });
  });
}
