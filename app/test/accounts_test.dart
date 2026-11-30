import 'dart:convert';

import 'package:chronicles/accounts/accounts.dart';
import 'package:chronicles/receipt/edition_data.dart';
import 'package:chronicles/state/accounts_state.dart';
import 'package:chronicles/state/edition_data_state.dart';
import 'package:chronicles/state/edition_state.dart';
import 'package:chronicles/state/sources_state.dart';
import 'package:chronicles/storage/local_store.dart';
import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The browser sheet, answering like Google after a successful sign-in.
class FakeBrowser implements AuthBrowser {
  Uri? opened;
  @override
  Future<Uri> open(Uri url, String callbackScheme) async {
    opened = url;
    return Uri.parse('${url.queryParameters['redirect_uri']}?code=c1&state=${url.queryParameters['state']}');
  }
}

String idToken(Map<String, Object?> claims) => 'h.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll('=', '')}.s';

http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  late MemoryStore store;
  late MemorySecretStore secrets;
  late FakeBrowser browser;
  late List<http.Request> requests;
  var tokenReply = <String, Object?>{};

  ProviderContainer container() {
    final c = ProviderContainer(overrides: [
      storeProvider.overrideWithValue(store),
      secretStoreProvider.overrideWithValue(secrets),
      authBrowserProvider.overrideWithValue(browser),
      accountConfigProvider.overrideWith((_, kind) => switch (kind) {
            AccountKind.google => Google.config(clientId: 'g.apps.googleusercontent.com', redirectUri: Google.iosRedirect('g.apps.googleusercontent.com')),
            AccountKind.microsoft => Microsoft.config(clientId: 'm', redirectUri: '$appScheme://auth'),
          }),
      httpClientProvider.overrideWithValue(MockClient((req) async {
        requests.add(req);
        final path = req.url.path;
        if (path.endsWith('/token')) return json(tokenReply, tokenReply.containsKey('error') ? 400 : 200);
        if (path.endsWith('/revoke')) return http.Response('', 200);
        if (path.endsWith('labels/INBOX')) return json({'messagesUnread': 2});
        if (path.endsWith('/messages')) return json({'messages': [{'id': 'm1'}, {'id': 'm2'}]});
        if (path.contains('/messages/')) {
          // m1 is marked important by Gmail; m2 is plain and stays off the paper.
          final important = path.endsWith('m1');
          return json({
            'labelIds': ['INBOX', 'UNREAD', if (important) 'IMPORTANT'],
            'payload': {
              'headers': [
                {'name': 'From', 'value': important ? 'Ada <ada@example.com>' : 'Newsletter <news@example.com>'},
                {'name': 'Subject', 'value': important ? 'Riunione' : 'Offerte'},
              ],
            },
          });
        }
        return http.Response('', 404);
      })),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    store = MemoryStore();
    secrets = MemorySecretStore();
    browser = FakeBrowser();
    requests = [];
    tokenReply = {'access_token': 'a1', 'refresh_token': 'r1', 'expires_in': 3600, 'id_token': idToken({'email': 'me@example.com', 'name': 'Me'})};
  });

  test('linking keeps tokens in the secret store and only the address in preferences', () async {
    final c = container();
    final account = await c.read(accountsProvider.notifier).link(AccountKind.google);
    expect(account.email, 'me@example.com');
    expect(browser.opened!.queryParameters['code_challenge_method'], 'S256');
    expect(jsonDecode(secrets.values['oauth.google']!)['refresh'], 'r1');
    final saved = jsonEncode(store.read(StoreKeys.accounts));
    expect(saved, contains('me@example.com'));
    expect(saved, isNot(contains('r1')), reason: 'no token in plain preferences');
  });

  test('an expired grant marks the account and drops it from the sources', () async {
    final c = container();
    await c.read(accountsProvider.notifier).link(AccountKind.google);
    secrets.values['oauth.google'] = jsonEncode(OAuthTokens(accessToken: 'old', expiresAt: DateTime(2000), refreshToken: 'r1').toJson());
    tokenReply = {'error': 'invalid_grant'};
    // The token endpoint answers 400 with invalid_grant.
    final c2 = c;
    await expectLater(c2.read(accountsProvider.notifier).accessToken(AccountKind.google), throwsA(isA<OAuthException>()));
    expect(c.read(accountsProvider)[AccountKind.google]!.needsSignIn, isTrue);
    expect(c.read(mailSourcesProvider), isEmpty);
  });

  test('mail of a linked account reaches the edition; unlinking revokes and forgets', () async {
    final c = container();
    await c.read(accountsProvider.notifier).link(AccountKind.google);
    final layout = c.read(editionLayoutProvider);
    if (!layout.slots.firstWhere((s) => s.blockId == 'mail').enabled) c.read(editionLayoutProvider.notifier).toggle('mail');
    final EditionData data = await c.read(editionDataProvider.future);
    expect(data.mail.single.unread, 2);
    expect(data.mail.single.messages.single.from, 'Ada');

    await c.read(accountsProvider.notifier).unlink(AccountKind.google);
    expect(requests.any((r) => r.url.path.endsWith('/revoke')), isTrue);
    expect(secrets.values, isEmpty);
    expect(c.read(accountsProvider), isEmpty);
  });
}
