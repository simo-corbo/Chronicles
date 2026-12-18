// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabToday => 'Today';

  @override
  String get tabWrite => 'Write';

  @override
  String get tabGames => 'Games';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get edition => 'Edition';

  @override
  String lengthLimit(int max) {
    return 'of $max mm';
  }

  @override
  String get fixedBlock => 'Fixed block';

  @override
  String get games => 'Games';

  @override
  String get gameOfTheDay => 'Game of the day';

  @override
  String get sameForEveryone => 'Same for everyone';

  @override
  String get onlyForMe => 'Just for me';

  @override
  String get print => 'Print';

  @override
  String get otherGames => 'Other games';

  @override
  String get write => 'Write';

  @override
  String get note => 'Note';

  @override
  String get list => 'List';

  @override
  String get blankPaper => 'Blank paper';

  @override
  String get blankHint => 'A blank piece of paper, for quick notes.';

  @override
  String cmValue(String cm) {
    return '$cm cm';
  }

  @override
  String get patternPlain => 'Plain';

  @override
  String get patternLines => 'Lines';

  @override
  String get patternNarrowLines => 'Narrow lines';

  @override
  String get patternSquares => 'Squares';

  @override
  String get patternBigSquares => 'Big squares';

  @override
  String get patternDots => 'Dots';

  @override
  String get patternMillimetre => 'Millimetre';

  @override
  String get patternHexagons => 'Hexagons';

  @override
  String get patternIsometric => 'Isometric';

  @override
  String get patternSemiLog => 'Semi-log';

  @override
  String get patternLogLog => 'Log-log';

  @override
  String get patternPolar => 'Polar';

  @override
  String get patternStaff => 'Music staff';

  @override
  String get patternHandwriting => 'Handwriting';

  @override
  String get patternChecklist => 'Checklist';

  @override
  String get blankRuling => 'Ruling';

  @override
  String get blankStep => 'Spacing';

  @override
  String get blankMargin => 'Left margin';

  @override
  String get qr => 'QR';

  @override
  String get photo => 'Photo';

  @override
  String get label => 'Label';

  @override
  String get blockMasthead => 'Masthead';

  @override
  String get blockWeather => 'Weather';

  @override
  String get blockAgenda => 'Agenda';

  @override
  String get blockReminders => 'Reminders';

  @override
  String get blockBirthdays => 'Birthdays';

  @override
  String get blockTomorrow => 'Tomorrow';

  @override
  String get blockDiscord => 'Discord';

  @override
  String get blockNews => 'News';

  @override
  String get blockWikipedia => 'Wikipedia';

  @override
  String get blockGame => 'Game of the day';

  @override
  String get blockMail => 'Mail';

  @override
  String get blockNotion => 'Notion';

  @override
  String get blockFooter => 'Footer';

  @override
  String get gameSudoku => 'Sudoku';

  @override
  String get gameCrossword => 'Crossword';

  @override
  String get gameWordSearch => 'Word search';

  @override
  String get gameMaze => 'Maze';

  @override
  String get gameNonogram => 'Nonogram';

  @override
  String get gameKakuro => 'Kakuro';

  @override
  String get gameChess => 'Chess';

  @override
  String get printTitle => 'Print';

  @override
  String get printing => 'Printing.';

  @override
  String get printDone => 'Printed.';

  @override
  String get printStopped => 'Print stopped.';

  @override
  String get printFailed => 'Print failed';

  @override
  String get noPrinter => 'No printer';

  @override
  String mm(int mm) {
    return '$mm mm';
  }

  @override
  String blockRemoved(String block) {
    return '$block removed';
  }

  @override
  String blockShortened(String block) {
    return '$block shortened';
  }

  @override
  String get ready => 'Ready';

  @override
  String blocksCount(int n) {
    return '$n blocks';
  }

  @override
  String get game => 'Game';

  @override
  String aboutSeconds(int s) {
    return 'about $s s';
  }

  @override
  String get keepOpen => 'keep the app open until the paper stops';

  @override
  String get retry => 'Retry';

  @override
  String get printerConnectionFailed =>
      'The printer is not responding. Check that it is on and nearby.';

  @override
  String updatedAt(String time) {
    return 'updated at $time';
  }

  @override
  String lengthNote(int max) {
    return 'of $max · beyond that, the least important blocks are shortened';
  }

  @override
  String scale(String n) {
    return 'Scale 1:$n';
  }

  @override
  String get detailMasthead => 'Fixed · morning edition';

  @override
  String get detailFooter => 'Fixed · sources and print time';

  @override
  String detailPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get detailAgenda => 'Phone calendar · max 8';

  @override
  String detailReminders(String list) {
    return 'List “$list” · max 6';
  }

  @override
  String detailOutlets(int n) {
    return '$n outlets';
  }

  @override
  String get detailWikipedia => 'Featured article, on this day';

  @override
  String get detailGame => 'Sudoku · medium';

  @override
  String get detailMail => 'Important and count';

  @override
  String get detailTomorrow => 'Events and forecast';

  @override
  String get detailBirthdays => 'From the calendar';

  @override
  String get detailDiscord => 'Channels and mentions';

  @override
  String get detailNotion => 'Chosen pages';

  @override
  String sudokuNumber(int n) {
    return 'Sudoku no. $n';
  }

  @override
  String get difficulty => 'Difficulty';

  @override
  String get verify => 'Check';

  @override
  String get chess => 'Chess';

  @override
  String get mateInTwo => 'Mate in two';

  @override
  String get chessNote => 'White to move · solution in tomorrow\'s print';

  @override
  String get streak => 'Streak';

  @override
  String get bestSudoku => 'Best sudoku';

  @override
  String get onThisPhone => 'Only on this phone';

  @override
  String get styleTitle => 'Title';

  @override
  String get styleLabel => 'Label';

  @override
  String get styleText => 'Text';

  @override
  String get styleQuote => 'Quote';

  @override
  String get styleRow => 'Style';

  @override
  String get withMasthead => 'With masthead';

  @override
  String get withoutMasthead => 'No masthead';

  @override
  String get lengthRow => 'Length';

  @override
  String aboutMm(int mm) {
    return 'about $mm mm';
  }

  @override
  String get noteHint => 'Write here';

  @override
  String get listTitleHint => 'List title';

  @override
  String get itemHint => 'Item';

  @override
  String get qrHint => 'Text or link';

  @override
  String get qrCaptionHint => 'Caption, optional';

  @override
  String get stop => 'Stop';

  @override
  String get done => 'Done';

  @override
  String get printedHint => 'The paper can be torn off.';

  @override
  String printingProgress(int done, int total) {
    return '$done of $total mm';
  }

  @override
  String get printers => 'Printers';

  @override
  String get yourPrinters => 'Your printers';

  @override
  String get nearby => 'Nearby';

  @override
  String get onNetwork => 'On the network';

  @override
  String get searching => 'Searching…';

  @override
  String get btOff => 'Bluetooth is off: turn it on in Settings.';

  @override
  String get btDenied =>
      'Bluetooth access denied: allow it in the app\'s Settings.';

  @override
  String get btUnsupported => 'Bluetooth is not available on this device.';

  @override
  String get noneNearby => 'No printer found. Turn it on and keep it close.';

  @override
  String get paper => 'Paper';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get printerName => 'Name';

  @override
  String get ipAddress => 'IP address';

  @override
  String paperMm(int mm) {
    return '$mm mm';
  }

  @override
  String get addPrinterTitle => 'New printer';

  @override
  String printerSubtitle(int mm, String via) {
    return '$mm mm paper · $via';
  }

  @override
  String get settings => 'Settings';

  @override
  String get masthead => 'Masthead';

  @override
  String get yourName => 'Your name';

  @override
  String get maxLength => 'Maximum length';

  @override
  String get receiptLanguage => 'Receipt language';

  @override
  String get blocks => 'Blocks';

  @override
  String get settingsWeather => 'Weather';

  @override
  String get places => 'Places';

  @override
  String get settingsNews => 'News';

  @override
  String get newsCount => 'How many stories';

  @override
  String get newsCountNote =>
      'In all, shared among the sections in the order they are listed.';

  @override
  String get reminderList => 'Reminder list';

  @override
  String get excludedCalendars => 'Excluded calendars';

  @override
  String get featuredLanguage => 'Featured article';

  @override
  String get onThisDayLanguage => 'On this day';

  @override
  String get privacyNote =>
      'Calendar, reminders, notes and prints stay on this phone. Sources get only what they need: the city for the weather, nothing else.';

  @override
  String get eraseData => 'Erase app data';

  @override
  String get eraseConfirm =>
      'Settings, edition and saved printers will be erased from this phone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get erase => 'Erase';

  @override
  String get save => 'Save';

  @override
  String get addPlace => 'Add place';

  @override
  String get searchCity => 'Search a city';

  @override
  String get italian => 'Italian';

  @override
  String get english => 'English';

  @override
  String get commaSeparated => 'Comma separated';

  @override
  String get nothingToday => 'Nothing to print today.';

  @override
  String get editHere => 'Edit';

  @override
  String get read => 'Read';

  @override
  String get obWelcomeTitle => 'A morning paper, made to measure.';

  @override
  String get obWelcomeBody =>
      'Every morning an edition with the weather, the agenda, the news and the games. It comes out of the nearest printer, thermal or office, and is read on paper. The phone stays in the pocket.';

  @override
  String get obStart => 'Start';

  @override
  String get obNext => 'Next';

  @override
  String get obSkip => 'Not now';

  @override
  String get obLater => 'Later';

  @override
  String get obNameTitle => 'What\'s your name?';

  @override
  String get obNameBody => 'Your name becomes the masthead of your paper.';

  @override
  String get obNameHint => 'Name';

  @override
  String get obAgendaTitle => 'Calendar and reminders';

  @override
  String get obAgendaBody =>
      'Today\'s events and a reminder list are read on the phone and printed in the edition. They never leave the phone.';

  @override
  String get obAllow => 'Allow';

  @override
  String get obAllowed => 'Access allowed';

  @override
  String get obWeatherTitle => 'Weather for';

  @override
  String get obWeatherBody =>
      'The city is used only for the weather, rounded. More can be added later.';

  @override
  String get obPrinterTitle => 'The printer';

  @override
  String get obPrinterBody =>
      'Any printer: receipt, portable, label or office, over Bluetooth or on the network. Or a PDF. One can also be added later, from the printer on the desk.';

  @override
  String get obSearchPrinters => 'Search printers';

  @override
  String get obReadyTitle => 'The desk is ready.';

  @override
  String get obReadyBody =>
      'Today\'s paper is already laid out. One tap and it\'s on paper.';

  @override
  String get obOpen => 'Go to the paper';

  @override
  String get redoSetup => 'Run the setup again';

  @override
  String get accountLink => 'Link';

  @override
  String get accountRelink => 'Sign in again';

  @override
  String get accountsNote =>
      'Sign-in happens on Google\'s or Microsoft\'s own page, and the phone gets read-only access. Calendar and mail go straight from the provider to the phone: for mail only the sender and subject of unread messages are read, never the text.';

  @override
  String get accountCalendar => 'Calendar';

  @override
  String get accountCalendarValue => 'In the agenda';

  @override
  String get accountMail => 'Mail in the edition';

  @override
  String get accountUnlink => 'Unlink';

  @override
  String get accountUnlinkNote =>
      'Access is revoked and the sign-in data is deleted from the phone.';

  @override
  String get accountSignInAgain => 'Sign in again';

  @override
  String get accountExpiredNote =>
      'Access has expired: a new sign-in is needed.';

  @override
  String accountError(String code) {
    return 'Sign-in failed ($code).';
  }

  @override
  String get obAccountsTitle => 'Google and Microsoft';

  @override
  String get obAccountsBody =>
      'Optional: link an account to get its calendar and unread messages (sender and subject only) in the edition.';

  @override
  String obContinueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String obLinked(String email) {
    return 'Linked: $email';
  }

  @override
  String get birthdayCalendars => 'Birthday calendars';

  @override
  String get accessCalendar => 'Phone calendar';

  @override
  String get accessReminders => 'Phone reminders';

  @override
  String get accessGranted => 'Allowed';

  @override
  String get accessAsk => 'Allow';

  @override
  String get accessDenied => 'Open Settings';

  @override
  String get accessNote =>
      'Events and reminders are read on the phone only to lay out the edition and never leave it. A refused access is changed in the system Settings.';

  @override
  String get blockCountdowns => 'Countdowns';

  @override
  String get blockBins => 'Bins';

  @override
  String get blockStrikes => 'Strikes';

  @override
  String get blockRates => 'Exchange rates';

  @override
  String get detailCountdowns => 'Days left to the chosen dates';

  @override
  String get detailBins => 'What to put out in the evening';

  @override
  String get detailStrikes => 'National and the chosen region, next 3 days';

  @override
  String get detailRates => 'ECB reference rates';

  @override
  String get icsCalendars => 'Calendars by link';

  @override
  String get icsNone => 'None';

  @override
  String get icsTitle => 'Calendars by link';

  @override
  String get icsNote =>
      'An .ics link gives read-only access to a calendar: Google Calendar → calendar settings → \"Secret address in iCal format\"; Outlook → Calendar → Share → Publish. The link stays in the phone\'s Keychain.';

  @override
  String get icsAdd => 'Add calendar';

  @override
  String get icsName => 'Name';

  @override
  String get icsLink => '.ics link';

  @override
  String get icsInvalid => 'The link does not answer with a calendar.';

  @override
  String get airQuality => 'Air quality and pollen';

  @override
  String get moonPhase => 'Moon phase';

  @override
  String get wikiMostRead => 'Most read';

  @override
  String get wikiNews => 'In the news (English only)';

  @override
  String get wikiPicture => 'Picture of the day';

  @override
  String get countdowns => 'Countdowns';

  @override
  String get countdownAdd => 'Add date';

  @override
  String get countdownTitle => 'What';

  @override
  String get bins => 'Bins';

  @override
  String get binsNote =>
      'Collection day: the edition of the day before says what to put out in the evening.';

  @override
  String get binsAdd => 'Add collection';

  @override
  String get binsLabel => 'What (e.g. plastic)';

  @override
  String get rates => 'Exchange rates';

  @override
  String get ratesBase => 'Base currency';

  @override
  String get ratesSymbols => 'Currencies';

  @override
  String get strikeRegionNational => 'National only';

  @override
  String get customFeeds => 'Custom feeds';

  @override
  String get feedLink => 'RSS feed address';

  @override
  String get feedInvalid => 'The address does not answer with an RSS feed.';

  @override
  String get weatherWind => 'Wind and gusts';

  @override
  String get weatherHumidity => 'Humidity';

  @override
  String get weatherUv => 'UV index';

  @override
  String get weatherRain => 'Hours of rain';

  @override
  String get fahrenheit => 'Fahrenheit (wind in mph)';

  @override
  String get agendaDetails => 'Place and end time';

  @override
  String get hideAllDay => 'Hide all-day events';

  @override
  String get calendarMarks => 'Calendar marks';

  @override
  String get calendarMarksNote =>
      'A small mark before the events of each calendar, to tell them apart at a glance.';

  @override
  String get calendarMarksNone => 'No calendar linked.';

  @override
  String get newsTitlesOnly => 'Titles only';

  @override
  String get newsExclude => 'Words to avoid';

  @override
  String get newsPromote => 'Words to feature';

  @override
  String get newsWordsHint =>
      'Separated by commas. Titles and summaries count.';

  @override
  String get paperFull => 'Full';

  @override
  String get paperShort => 'Short';

  @override
  String copiesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n copies',
      one: '1 copy',
    );
    return '$_temp0';
  }

  @override
  String get textSize => 'Text size';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeNormal => 'Normal';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeLarger => 'Larger';

  @override
  String get titleFont => 'Title font';

  @override
  String get bodyFont => 'Text font';

  @override
  String get fontStyle => 'As the style';

  @override
  String get fontSerif => 'Serif';

  @override
  String get fontSans => 'Sans';

  @override
  String get fontCondensed => 'Condensed';

  @override
  String get fontDisplay => 'Display';

  @override
  String get printDarkness => 'Print density';

  @override
  String get darknessLight => 'Light';

  @override
  String get darknessNormal => 'Normal';

  @override
  String get darknessDark => 'Dark';

  @override
  String get darknessDarkest => 'Darkest';

  @override
  String get motto => 'Motto';

  @override
  String get mottoHint =>
      'A line under the masthead, such as “Founded in 2026”. Empty for none.';

  @override
  String get earLeft => 'Left ear';

  @override
  String get earRight => 'Right ear';

  @override
  String get earWeather => 'Weather';

  @override
  String get earNumber => 'Issue number';

  @override
  String get earDate => 'Date';

  @override
  String get earReader => 'Who it is for';

  @override
  String get earSun => 'Sunrise and sunset';

  @override
  String get earNone => 'Nothing';

  @override
  String get logo => 'Logo';

  @override
  String get logoStar => 'Star';

  @override
  String get logoSun => 'Sun';

  @override
  String get logoMoon => 'Moon';

  @override
  String get logoHeart => 'Heart';

  @override
  String get logoDiamond => 'Diamond';

  @override
  String get logoPlus => 'Cross';

  @override
  String get logoRing => 'Ring';

  @override
  String get headlineOrder => 'Headline priorities';

  @override
  String get headlineOrderNote =>
      'The headline is about the first item of the list that has something to say today. Drag to change the order.';

  @override
  String get headlineToday => 'Today’s headline';

  @override
  String get headlineTodayHint =>
      'For today only; tomorrow the automatic one is back. Empty for the automatic one.';

  @override
  String get automatic => 'Automatic';

  @override
  String get topicCountdown => 'Deadlines today';

  @override
  String get topicBirthday => 'Birthdays';

  @override
  String get topicSevereWeather => 'Severe weather';

  @override
  String get topicStrike => 'Strikes';

  @override
  String get topicAgenda => 'Agenda';

  @override
  String get topicWeather => 'Weather';

  @override
  String get updates => 'Updates';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLatest => 'This is the latest version.';

  @override
  String get updateUnknown => 'Cannot check right now: a connection is needed.';

  @override
  String get updateDownloading => 'Downloading…';

  @override
  String get updateInstalling => 'Installing: the app opens again by itself.';

  @override
  String get updateFailed =>
      'The update did not work. Try again, or download it from the releases page on GitHub.';

  @override
  String get updateAllowInstalls =>
      'To update, allow Chronicles to install apps on the page just opened, then press Update now again.';

  @override
  String get updateIphone =>
      'On iPhone the update is installed with Xcode or AltStore, like the first time.';

  @override
  String updateInUse(String version) {
    return 'In use: version $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String updateUpToDate(String version) {
    return '$version, up to date';
  }

  @override
  String get gateYes => 'Yes';

  @override
  String get gateNo => 'No, thanks';

  @override
  String get gateNews => 'Do you want the news?';

  @override
  String get gateNewsBody =>
      'Headlines and first lines from the papers you pick, every morning.';

  @override
  String get gateStrikes => 'Do you want to know about strikes?';

  @override
  String get gateStrikesBody =>
      'National ones and those of your area, from the Ministry of Transport calendar.';

  @override
  String get gateRates => 'Do you want rates and markets?';

  @override
  String get gateRatesBody =>
      'The euro’s exchange rates and the stocks you follow, with the last month’s trend.';

  @override
  String get gateGames => 'Do you want a game every morning?';

  @override
  String get gateGamesBody =>
      'Sudoku, word search, maze and chess, in turn; played on paper or on the phone.';

  @override
  String get gateLayout => 'Do you want to change the order of the paper?';

  @override
  String get gateLayoutBody =>
      'It starts in a ready order: weather and agenda at the top, games at the end. It can be changed later too, from the scissors on the desk.';

  @override
  String get gateLayoutYes => 'Yes, let me arrange it';

  @override
  String get gateLayoutNo => 'It is fine as it is';

  @override
  String get obKickerGames => 'Games';

  @override
  String get blockQuote => 'Quote of the day';

  @override
  String get detailQuote => 'From Wikiquote, or the English word of the day';

  @override
  String get blockAlmanac => 'Saints and horoscope';

  @override
  String get detailAlmanac => 'Saints from Wikipedia, horoscope in English';

  @override
  String get blockFuel => 'Fuel prices';

  @override
  String get detailFuel => 'Regional averages, from the ministry';

  @override
  String get quoteKind => 'Quote or word';

  @override
  String get quoteKindQuote => 'Quote of the day';

  @override
  String get quoteKindWord => 'English word of the day';

  @override
  String get saintsSwitch => 'Saints of the day';

  @override
  String get zodiac => 'Sign for the horoscope';

  @override
  String get fuelRegion => 'Region for fuel prices';

  @override
  String get fuelRegionAuto => 'As for strikes';

  @override
  String get sAries => 'Aries';

  @override
  String get sTaurus => 'Taurus';

  @override
  String get sGemini => 'Gemini';

  @override
  String get sCancer => 'Cancer';

  @override
  String get sLeo => 'Leo';

  @override
  String get sVirgo => 'Virgo';

  @override
  String get sLibra => 'Libra';

  @override
  String get sScorpio => 'Scorpio';

  @override
  String get sSagittarius => 'Sagittarius';

  @override
  String get sCapricorn => 'Capricorn';

  @override
  String get sAquarius => 'Aquarius';

  @override
  String get sPisces => 'Pisces';

  @override
  String get updateLater => 'Later';

  @override
  String get gamesPerPaper => 'Games in the paper';

  @override
  String get difficultyAll => 'Difficulty of all games';

  @override
  String get yesterdaySolution => 'Yesterday’s solution';

  @override
  String get printIt => 'Print it';

  @override
  String get hideIt => 'Leave it out';

  @override
  String get nonogramPlayHint =>
      'Tap a cell: filled, then crossed, then empty.';

  @override
  String get stocksIndices => 'Indices';

  @override
  String get stocksCrypto => 'Crypto';

  @override
  String get stocksCommodities => 'Commodities';

  @override
  String get none => 'None';

  @override
  String get dayHeadline => 'Headline of the day';

  @override
  String get noteLines => 'Lines for handwritten notes';

  @override
  String get blockNotes => 'Handwritten notes';

  @override
  String get detailNotes => 'Blank lines to write on with a pen';

  @override
  String get paperPreparing => 'The paper is at the press…';

  @override
  String get paperArrived => 'Today\'s paper has arrived.';

  @override
  String get printFailedShort => 'Printing failed. Check the printer.';

  @override
  String get printStoppedShort => 'Printing stopped.';

  @override
  String get retryPrint => 'Try again';

  @override
  String get printThePaper => 'Print the paper';

  @override
  String get printedCaption => 'printed';

  @override
  String printingCaption(String total) {
    return 'of $total · the paper is coming out';
  }

  @override
  String get enjoyReading => 'Enjoy reading.';

  @override
  String get putThePhoneDown => 'The paper is on paper.\nThe phone can rest.';

  @override
  String get obKickerWelcome => 'Welcome';

  @override
  String get obKickerMasthead => 'The masthead';

  @override
  String get obKickerAgenda => 'The agenda';

  @override
  String get obKickerAccounts => 'Accounts';

  @override
  String get obKickerWeather => 'The weather';

  @override
  String get obKickerPrinter => 'The printer';

  @override
  String get obKickerReady => 'Ready';

  @override
  String get settingsDeskHint => 'Tap an object on the desk.';

  @override
  String get receiptStyle => 'Receipt style';

  @override
  String get styleNewspaper => 'Newspaper';

  @override
  String get styleScientific => 'Scientific paper';

  @override
  String get styleMinimal => 'Basic';

  @override
  String get madeWithLove => 'Made with love by Simone Corbo';

  @override
  String get versionLabel => 'version';

  @override
  String get styleTabloid => 'Tabloid';

  @override
  String get customTemplate => 'Make your own template';

  @override
  String get gameInEdition => 'Game in the edition';

  @override
  String get gameRotate => 'In turn';

  @override
  String get blockRiddle => 'Riddle of the day';

  @override
  String get detailRiddle => 'The same for everybody, answer tomorrow';

  @override
  String get sudokuDifficulty => 'Sudoku difficulty';

  @override
  String get levelEasy => 'Easy';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHard => 'Hard';

  @override
  String get coverLabel => 'Cover';

  @override
  String get coverSky => 'Weather in dots';

  @override
  String get coverCommons => 'Picture of the day';

  @override
  String get coverPainting => 'A painting';

  @override
  String get coverNone => 'None';

  @override
  String get coverNote =>
      'Under the day\'s headline. The photo comes from Wikimedia Commons, paintings from the Art Institute of Chicago (public domain).';

  @override
  String get obCoverTitle => 'What goes on the cover?';

  @override
  String get obCoverBody =>
      'Under the day\'s headline: the weather drawn in dots, the picture of the day or a painting. Change it whenever you like.';

  @override
  String get templateNoteNewspaper =>
      'Blackletter masthead with ears, centred headline, cover.';

  @override
  String get templateNotePaper =>
      'Like an article: title, abstract, figure, numbered sections.';

  @override
  String get templateNoteTabloid =>
      'Reversed masthead, shouting headlines, black bars.';

  @override
  String get templateNoteBasic => 'Just text, clean.';

  @override
  String get changeTemplate => 'Change';

  @override
  String get riddleTomorrow => 'The answer, tomorrow on paper.';

  @override
  String get gamesRotationHint =>
      'Tap a game to add it to the rotation or take it out.';

  @override
  String get gamesFixedHint => 'Tap a game to print it every day.';

  @override
  String get reorderBlocks => 'Order and choose the blocks';

  @override
  String get blockCuriosities => 'Did you know…';

  @override
  String get detailCuriosities => 'Facts from Wikipedia';

  @override
  String get riddleSourceLabel => 'Riddles';

  @override
  String get riddleSourceMixed => 'Mixed';

  @override
  String get riddleSourceRiddles => 'Riddles';

  @override
  String get riddleSourceQuiz => 'Quiz';

  @override
  String get obKickerNews => 'The news';

  @override
  String get obNewsTitle => 'From which papers?';

  @override
  String get obNewsBody =>
      'Headlines and first lines from the outlets\' public feeds, as published. More sources can be added in settings.';

  @override
  String get obKickerStrikes => 'Strikes';

  @override
  String get obStrikesTitle => 'Strikes ahead';

  @override
  String get obStrikesBody =>
      'From the Italian Ministry of Transport calendar: national strikes and those in the chosen area. The area is suggested from the weather city.';

  @override
  String get obKickerRates => 'Markets';

  @override
  String get obRatesTitle => 'Rates and markets';

  @override
  String get obRatesBody =>
      'European Central Bank reference rates and the closing prices of your picks, with the last month as a line.';

  @override
  String get strikesInEdition => 'Strikes in the edition';

  @override
  String get ratesInEdition => 'Rates in the edition';

  @override
  String get strikes => 'Strikes';

  @override
  String get region => 'Region';

  @override
  String get province => 'Province';

  @override
  String get wholeRegion => 'Whole region';

  @override
  String get strikesChosen => 'Chosen areas';

  @override
  String get blockStocks => 'Markets';

  @override
  String get detailStocks =>
      'Closing prices of your picks, with the month as a line';

  @override
  String get stocksChosen => 'Your picks';

  @override
  String get stocksSearch => 'Search a security (Apple, Enel, ETF…)';

  @override
  String get stocksInEdition => 'Markets in the edition';

  @override
  String get stocksNote =>
      'Last close, change from the day before and the last month. Data from Yahoo Finance: only the symbol is sent.';

  @override
  String get ratesNote =>
      'European Central Bank reference rates, updated every working day.';

  @override
  String get deskEdition => 'Edition';

  @override
  String get deskPrinter => 'Printer';

  @override
  String get deskWeather => 'Weather';

  @override
  String get deskAgenda => 'Agenda';

  @override
  String get deskNews => 'News';

  @override
  String get deskNotebook => 'Notebook';

  @override
  String get deskStrikes => 'Strikes';

  @override
  String get deskMarkets => 'Markets';

  @override
  String get deskAccounts => 'Accounts';

  @override
  String get deskApp => 'App';

  @override
  String get mailImportant => 'Important mail';

  @override
  String get mailRulesNote =>
      'Unread mail meeting at least one rule is printed. The count at the top is the whole inbox.';

  @override
  String get mailMarked => 'Marked by Gmail or Outlook';

  @override
  String get mailFlagged => 'Starred or flagged';

  @override
  String get mailHighPriority => 'High priority';

  @override
  String get mailSenders => 'Chosen senders';

  @override
  String get mailSubjects => 'Print the subject too';

  @override
  String get deskLayout => 'Layout';

  @override
  String get deskMasthead => 'Masthead';

  @override
  String get deskLight => 'Light';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get layoutNote =>
      'Drag a cutting to move it, switch it off to take it out of the paper. The order holds on paper and on screen.';

  @override
  String get themeAuto => 'auto';

  @override
  String get whichPrinter => 'On which printer?';

  @override
  String get kindReceipt => 'Receipt printer';

  @override
  String get kindPocket => 'Portable printer';

  @override
  String get kindLabel => 'Label printer';

  @override
  String get kindOffice => 'Office printer';

  @override
  String get kindPdf => 'PDF file';

  @override
  String get close => 'Close';

  @override
  String get pdfSaved => 'The paper is ready to save or share.';

  @override
  String pagesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get otherPrinters => 'Other printers';

  @override
  String get addOfficePrinter => 'Office printer';

  @override
  String get addOfficeNote =>
      'The paper comes out in A4, in columns. Chosen once, then it prints without dialogs.';

  @override
  String get addOfficeAndroid =>
      'On Android the system shows its print screen each time.';

  @override
  String get addPdf => 'PDF file';

  @override
  String get addPdfNote => 'The paper in A4, to save or share.';

  @override
  String printerModelKnown(String model, int mm) {
    return 'Recognised model: $model, $mm mm paper';
  }

  @override
  String get printerKind => 'What kind';

  @override
  String get noSystemPrinters => 'No printers installed on the system.';

  @override
  String get gamesIntro =>
      'New games every day. Solve them on paper, or here as on paper.';

  @override
  String get inThePaper => 'In the paper';

  @override
  String get todayInThePaper => 'In today\'s paper';

  @override
  String get options => 'Options';

  @override
  String get solved => 'Solved.';

  @override
  String get restart => 'Start over';

  @override
  String get check => 'Check';

  @override
  String get allCorrect => 'All correct so far.';

  @override
  String mistakesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wrong numbers, marked in red.',
      one: 'One wrong number, marked in red.',
    );
    return '$_temp0';
  }

  @override
  String wordsFound(Object found, Object total) {
    return '$found of $total words';
  }

  @override
  String get wordSearchPlayHint =>
      'Drag across a word, from its first letter to its last.';

  @override
  String get mazePlayHint =>
      'Trace the way with a finger, from the entrance at the top to the exit at the bottom.';

  @override
  String get chessYourMove => 'Tap a white piece, then where it goes.';

  @override
  String get chessWrong => 'Not this one. Try again.';

  @override
  String get chessReply => 'Black replies. Now the mate.';

  @override
  String get riddleReveal => 'Show the answer';

  @override
  String get optTheme => 'Theme';

  @override
  String get optRandom => 'The day\'s';

  @override
  String get optGrid => 'Grid';

  @override
  String get optWords => 'Words';

  @override
  String get optDirections => 'Directions';

  @override
  String get dirSimple => '→ and ↓';

  @override
  String get dirForward => 'Diagonals too';

  @override
  String get dirAll => 'Backwards too';

  @override
  String get optSize => 'Size';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get optProblem => 'Problem';

  @override
  String get mateIn1 => 'Mate in 1';

  @override
  String get mateIn2 => 'Mate in 2';

  @override
  String get whoGetsIt => 'For whom';

  @override
  String get sharedNote =>
      'Same for everyone: the same game for everyone using Chronicles that day, to compare.';

  @override
  String get gamePhotoCheck => 'Check by photo';

  @override
  String get obLayoutTitle => 'The order of the paper';

  @override
  String get obLayoutBody =>
      'Top to bottom, as it reads. Drag a cutting to move it, switch it off if not needed. The scissors on the desk change it later.';
}
