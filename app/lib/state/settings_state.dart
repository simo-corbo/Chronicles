import 'package:chronicles_sources/chronicles_sources.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User settings that feed the edition. In memory for now; a persistent repository
/// will back this notifier (see docs/PLAN.md, step 4) without changing its users.
class EditionSettings {
  const EditionSettings({
    this.title = "Simone's Chronicles",
    this.receiptLanguage = 'it',
    this.places = const [Place('Milano', 45.4642, 9.19)],
    this.newsSections = const [
      ('Italia', ['ansa', 'ilpost']),
      ('Mondo', ['bbc']),
      ('Tecnologia', ['ars']),
    ],
    this.newsPerSection = 2,
    this.featuredLanguage = 'it',
    this.onThisDayLanguage = 'it',
    this.reminderList = 'Chronicles',
    this.excludedCalendars = const ['Birthdays', 'Compleanni', 'Festività', 'Holidays'],
  });

  final String title;
  final String receiptLanguage;
  final List<Place> places;

  /// Section title and outlet ids.
  final List<(String, List<String>)> newsSections;
  final int newsPerSection;
  final String featuredLanguage;
  final String onThisDayLanguage;

  /// The reminder list printed every morning.
  final String reminderList;

  /// Calendars kept out of the agenda (matched by name).
  final List<String> excludedCalendars;

  EditionSettings copyWith({String? title, String? receiptLanguage, List<Place>? places}) => EditionSettings(
        title: title ?? this.title,
        receiptLanguage: receiptLanguage ?? this.receiptLanguage,
        places: places ?? this.places,
        newsSections: newsSections,
        newsPerSection: newsPerSection,
        featuredLanguage: featuredLanguage,
        onThisDayLanguage: onThisDayLanguage,
        reminderList: reminderList,
        excludedCalendars: excludedCalendars,
      );
}

final editionSettingsProvider = NotifierProvider<EditionSettingsNotifier, EditionSettings>(EditionSettingsNotifier.new);

class EditionSettingsNotifier extends Notifier<EditionSettings> {
  @override
  EditionSettings build() => const EditionSettings();
  void update(EditionSettings Function(EditionSettings) change) => state = change(state);
}
