import 'dart:convert';

import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../accounts/accounts.dart';
import '../storage/local_store.dart';
import 'sources_state.dart';

/// A linked account as shown in settings. Tokens are not here: they are in the
/// [SecretStore] and never in the plain preferences.
class LinkedAccount {
  const LinkedAccount({required this.kind, required this.email, this.name = '', this.needsSignIn = false});
  final AccountKind kind;
  final String email;
  final String name;

  /// The provider no longer accepts the saved grant (e.g. Google testing apps expire
  /// after seven days): the account stays listed, asking to sign in again.
  final bool needsSignIn;

  LinkedAccount copyWith({bool? needsSignIn}) => LinkedAccount(kind: kind, email: email, name: name, needsSignIn: needsSignIn ?? this.needsSignIn);

  Map<String, Object?> toJson() => {'email': email, 'name': name, 'expired': needsSignIn};
  factory LinkedAccount.fromJson(AccountKind kind, Map<String, Object?> json) =>
      LinkedAccount(kind: kind, email: json['email'] as String? ?? '', name: json['name'] as String? ?? '', needsSignIn: json['expired'] == true);
}

final secretStoreProvider = Provider<SecretStore>((_) => const KeychainStore());
final authBrowserProvider = Provider<AuthBrowser>((_) => const SystemAuthBrowser());

/// OAuth settings per account; null = not set up in this build. Tests override it.
final accountConfigProvider = Provider.family<OAuthConfig?, AccountKind>((_, kind) => accountConfig(kind));

final accountsProvider = NotifierProvider<AccountsNotifier, Map<AccountKind, LinkedAccount>>(AccountsNotifier.new);

class AccountsNotifier extends Notifier<Map<AccountKind, LinkedAccount>> {
  static String _secretKey(AccountKind kind) => 'oauth.${kind.name}';

  @override
  Map<AccountKind, LinkedAccount> build() {
    persist<Map<AccountKind, LinkedAccount>>(ref, StoreKeys.accounts, (m) => {for (final e in m.entries) e.key.name: e.value.toJson()}, listenSelf);
    return restore(
      ref,
      StoreKeys.accounts,
      decode: (json) => {
        for (final kind in AccountKind.values)
          if (json[kind.name] is Map) kind: LinkedAccount.fromJson(kind, (json[kind.name]! as Map).cast<String, Object?>()),
      },
      fallback: () => const {},
    );
  }

  OAuthClient _client(AccountKind kind) {
    final config = ref.read(accountConfigProvider(kind));
    if (config == null) throw const OAuthException('not_configured');
    return OAuthClient(ref.read(httpClientProvider), config);
  }

  /// Opens the provider's sign-in page; on success the account is linked.
  Future<LinkedAccount> link(AccountKind kind) async {
    final client = _client(kind);
    final pending = client.begin();
    final callback = await ref.read(authBrowserProvider).open(pending.url, client.config.callbackScheme);
    final tokens = await client.finish(pending, callback);
    await ref.read(secretStoreProvider).write(_secretKey(kind), jsonEncode(tokens.toJson()));
    final claims = tokens.claims;
    final account = LinkedAccount(
      kind: kind,
      email: (claims['email'] ?? claims['preferred_username'] ?? '') as String,
      name: (claims['name'] ?? '') as String,
    );
    state = {...state, kind: account};
    return account;
  }

  /// Forgets the account on the phone and, where the provider allows it, revokes the grant.
  Future<void> unlink(AccountKind kind) async {
    final secrets = ref.read(secretStoreProvider);
    final raw = await secrets.read(_secretKey(kind));
    final config = ref.read(accountConfigProvider(kind));
    if (raw != null && config != null) {
      try {
        await OAuthClient(ref.read(httpClientProvider), config).revoke(OAuthTokens.fromJson((jsonDecode(raw) as Map).cast<String, Object?>()));
      } on Object {
        // unreadable tokens: nothing to revoke
      }
    }
    await secrets.delete(_secretKey(kind));
    state = {...state}..remove(kind);
  }

  Future<void> unlinkAll() async {
    for (final kind in AccountKind.values) {
      await unlink(kind);
    }
  }

  /// A valid access token, refreshed when it is about to expire.
  Future<String> accessToken(AccountKind kind) async {
    final secrets = ref.read(secretStoreProvider);
    final raw = await secrets.read(_secretKey(kind));
    if (raw == null) throw const OAuthException('invalid_grant');
    var tokens = OAuthTokens.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    if (!tokens.expired(DateTime.now())) return tokens.accessToken;
    try {
      tokens = await _client(kind).refresh(tokens);
    } on OAuthException catch (e) {
      if (e.needsSignIn && state[kind] != null) state = {...state, kind: state[kind]!.copyWith(needsSignIn: true)};
      rethrow;
    }
    await secrets.write(_secretKey(kind), jsonEncode(tokens.toJson()));
    return tokens.accessToken;
  }
}

/// Accounts that can be read right now.
final usableAccountsProvider = Provider<List<LinkedAccount>>((ref) => [
      for (final a in ref.watch(accountsProvider).values)
        if (!a.needsSignIn) a,
    ]);

/// Calendars of the linked accounts, merged into the agenda with the phone's.
final accountAgendasProvider = Provider<List<AgendaSource>>((ref) {
  final http = ref.watch(httpClientProvider);
  final accounts = ref.read(accountsProvider.notifier);
  return [
    for (final a in ref.watch(usableAccountsProvider))
      switch (a.kind) {
        AccountKind.google => GoogleCalendar(http, () => accounts.accessToken(a.kind)),
        AccountKind.microsoft => OutlookCalendar(http, () => accounts.accessToken(a.kind)),
      },
  ];
});

/// Inboxes of the linked accounts, for the mail block.
final mailSourcesProvider = Provider<List<MailSource>>((ref) {
  final http = ref.watch(httpClientProvider);
  final accounts = ref.read(accountsProvider.notifier);
  return [
    for (final a in ref.watch(usableAccountsProvider))
      switch (a.kind) {
        AccountKind.google => Gmail(http, () => accounts.accessToken(a.kind), account: a.email.isEmpty ? 'Gmail' : a.email),
        AccountKind.microsoft => OutlookMail(http, () => accounts.accessToken(a.kind), account: a.email.isEmpty ? 'Outlook' : a.email),
      },
  ];
});
