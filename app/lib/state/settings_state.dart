import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';

/// User settings that feed the edition, kept on the phone.
class EditionSettings {
  const EditionSettings({
    this.title = "Simone's Chronicles",
    this.reader = 'Simone',
    this.receiptLanguage = 'it',
    this.places = const [Place('Milano', 45.4642, 9.19)],
    this.newsSections = const [
      ('Italia', ['ansa', 'ilpost']),
      ('Mondo', ['bbc']),
      ('Tecnologia', ['ars']),
    ],
    this.newsCount = 6,
    this.featuredLanguage = 'it',
    this.onThisDayLanguage = 'it',
    this.reminderList = 'Chronicles',
    this.excludedCalendars = const ['Birthdays', 'Compleanni', 'Festività', 'Holidays'],
    this.birthdayCalendars = const ['Birthdays', 'Compleanni'],
  });

  final String title;

  /// The name shown in the folio, next to the date.
  final String reader;
  final String receiptLanguage;
  final List<Place> places;

  /// Section title and outlet ids.
  final List<(String, List<String>)> newsSections;

  /// How many stories the paper carries in all, shared among the sections in order.
  final int newsCount;

  static const maxNews = 15;
  final String featuredLanguage;
  final String onThisDayLanguage;

  /// The reminder list printed every morning.
  final String reminderList;

  /// Calendars kept out of the agenda (matched by name).
  final List<String> excludedCalendars;

  /// Calendars whose events are birthdays (matched by name, like the exclusions).
  final List<String> birthdayCalendars;

  EditionSettings copyWith({
    String? title,
    String? reader,
    String? receiptLanguage,
    List<Place>? places,
    List<(String, List<String>)>? newsSections,
    int? newsCount,
    String? featuredLanguage,
    String? onThisDayLanguage,
    String? reminderList,
    List<String>? excludedCalendars,
    List<String>? birthdayCalendars,
  }) =>
      EditionSettings(
        title: title ?? this.title,
        reader: reader ?? this.reader,
        receiptLanguage: receiptLanguage ?? this.receiptLanguage,
        places: places ?? this.places,
        newsSections: newsSections ?? this.newsSections,
        newsCount: newsCount ?? this.newsCount,
        featuredLanguage: featuredLanguage ?? this.featuredLanguage,
        onThisDayLanguage: onThisDayLanguage ?? this.onThisDayLanguage,
        reminderList: reminderList ?? this.reminderList,
        excludedCalendars: excludedCalendars ?? this.excludedCalendars,
        birthdayCalendars: birthdayCalendars ?? this.birthdayCalendars,
      );

  Map<String, Object?> toJson() => {
        'version': 1,
        'title': title,
        'reader': reader,
        'receiptLanguage': receiptLanguage,
        'places': [for (final p in places) {'name': p.name, 'lat': p.latitude, 'lon': p.longitude}],
        'news': [for (final (t, ids) in newsSections) {'title': t, 'outlets': ids}],
        'newsCount': newsCount,
        'featuredLanguage': featuredLanguage,
        'onThisDayLanguage': onThisDayLanguage,
        'reminderList': reminderList,
        'excludedCalendars': excludedCalendars,
        'birthdayCalendars': birthdayCalendars,
      };

  /// Missing fields keep their defaults, so older saved settings still load.
  factory EditionSettings.fromJson(Map<String, Object?> json) {
    const d = EditionSettings();
    List<Object?>? list(String k) => json[k] as List<Object?>?;
    Map<String, Object?> map(Object? o) => Map<String, Object?>.from(o! as Map);
    final sections = list('news')?.map(map).map((n) => (n['title']! as String, [for (final o in n['outlets']! as List<Object?>) o! as String])).toList() ?? d.newsSections;
    // Older settings counted stories per section: the same total carries over.
    final perSection = json['newsPerSection'] as int?;
    return EditionSettings(
      title: json['title'] as String? ?? d.title,
      reader: json['reader'] as String? ?? d.reader,
      receiptLanguage: json['receiptLanguage'] as String? ?? d.receiptLanguage,
      places: list('places')?.map(map).map((p) => Place(p['name']! as String, (p['lat']! as num).toDouble(), (p['lon']! as num).toDouble())).toList() ?? d.places,
      newsSections: sections,
      newsCount: (json['newsCount'] as int? ?? (perSection == null ? d.newsCount : perSection * sections.length)).clamp(1, maxNews),
      featuredLanguage: json['featuredLanguage'] as String? ?? d.featuredLanguage,
      onThisDayLanguage: json['onThisDayLanguage'] as String? ?? d.onThisDayLanguage,
      reminderList: json['reminderList'] as String? ?? d.reminderList,
      excludedCalendars: list('excludedCalendars')?.cast<String>() ?? d.excludedCalendars,
      birthdayCalendars: list('birthdayCalendars')?.cast<String>() ?? d.birthdayCalendars,
    );
  }
}

final editionSettingsProvider = NotifierProvider<EditionSettingsNotifier, EditionSettings>(EditionSettingsNotifier.new);

class EditionSettingsNotifier extends Notifier<EditionSettings> {
  @override
  EditionSettings build() {
    persist<EditionSettings>(ref, StoreKeys.settings, (s) => s.toJson(), listenSelf);
    return restore(ref, StoreKeys.settings, decode: EditionSettings.fromJson, fallback: () => const EditionSettings());
  }
  void update(EditionSettings Function(EditionSettings) change) => state = change(state);
}
