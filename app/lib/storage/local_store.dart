import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON documents kept on this phone only (layout, settings, choices).
/// Never synced, never sent: the app has no server-side storage.
abstract interface class LocalStore {
  Map<String, Object?>? read(String key);
  Future<void> write(String key, Map<String, Object?> value);
  Future<void> remove(String key);
}

/// Keys of everything the app keeps. One place, so a reset can clear them all.
abstract final class StoreKeys {
  static const layout = 'edition.layout';
  static const settings = 'edition.settings';
  static const games = 'games.preferences';
  static const printers = 'printers';
  static const onboarding = 'onboarding';

  /// Linked accounts (address and name only; tokens are in the Keychain).
  static const accounts = 'accounts';
  /// Smaller modules (countdowns, bins, rates, extra Wikipedia parts, custom feeds...).
  static const extras = 'extras';

  /// Names of the calendars added by link (the links are in the Keychain).
  static const ics = 'ics';
  /// When today's paper came out of its sleeve.
  static const paper = 'paper';

  /// Games being played today on the phone (entries, words found, the path…).
  static const play = 'games.play';
  static const all = {layout, settings, games, printers, onboarding, accounts, extras, ics, paper, play};
}

class MemoryStore implements LocalStore {
  final _data = <String, String>{};

  @override
  Map<String, Object?>? read(String key) => _decode(_data[key]);

  @override
  Future<void> write(String key, Map<String, Object?> value) async => _data[key] = jsonEncode(value);

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Backed by NSUserDefaults (iOS) and SharedPreferences (Android), read once at start.
class PreferencesStore implements LocalStore {
  PreferencesStore._(this._prefs);
  final SharedPreferencesWithCache _prefs;

  static Future<PreferencesStore> open() async => PreferencesStore._(
        await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions(allowList: StoreKeys.all)),
      );

  @override
  Map<String, Object?>? read(String key) => _decode(_prefs.getString(key));

  @override
  Future<void> write(String key, Map<String, Object?> value) => _prefs.setString(key, jsonEncode(value));

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// A corrupt or foreign value reads as missing: the caller falls back to defaults.
Map<String, Object?>? _decode(String? raw) {
  if (raw == null) return null;
  try {
    final v = jsonDecode(raw);
    return v is Map ? Map<String, Object?>.from(v) : null;
  } on FormatException {
    return null;
  }
}

/// Overridden in main() with [PreferencesStore]; tests use the in-memory default.
final storeProvider = Provider<LocalStore>((_) => MemoryStore());

/// Reads [key] with [decode], falling back to [fallback] when missing or unreadable.
T restore<T>(Ref ref, String key, {required T Function(Map<String, Object?>) decode, required T Function() fallback}) {
  final store = ref.watch(storeProvider);
  final raw = store.read(key);
  if (raw == null) return fallback();
  try {
    return decode(raw);
  } on Object {
    return fallback();
  }
}

/// Writes every new state of the calling notifier under [key].
void persist<T>(Ref ref, String key, Map<String, Object?> Function(T) encode, void Function(void Function(T?, T)) listenSelf) {
  final store = ref.watch(storeProvider);
  listenSelf((previous, next) {
    if (previous != null) store.write(key, encode(next));
  });
}
