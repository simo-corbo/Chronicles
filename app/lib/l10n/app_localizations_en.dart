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
  String get editionReady => 'This morning\'s edition is ready to print.';

  @override
  String get printEdition => 'Print the edition';

  @override
  String get editEdition => 'Edit';

  @override
  String get edition => 'Edition';

  @override
  String lengthLimit(int max) {
    return 'of $max mm';
  }

  @override
  String get addBlock => 'Add block';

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
  String get gameChess => 'Chess · mate in two';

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
  String get stopPrint => 'Stop printing';

  @override
  String get printAgain => 'Print again';

  @override
  String get noPrinter => 'No printer';

  @override
  String get addPrinter => 'Add printer';

  @override
  String get preparing => 'Laying out the edition…';

  @override
  String mm(int mm) {
    return '$mm mm';
  }

  @override
  String progressMm(int done, int total) {
    return '$done of $total mm';
  }

  @override
  String reducedTo(int max) {
    return 'Shortened to fit $max mm';
  }

  @override
  String tooLong(int max) {
    return 'Even the shortest version exceeds $max mm';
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
  String get quickPrint => 'Quick print';

  @override
  String get render3d => '3D render';

  @override
  String printerCaption(String name, int mm) {
    return '$name: $mm mm paper.';
  }

  @override
  String datelineNumber(String year, int number) {
    return 'Year $year · No. $number';
  }

  @override
  String get datelineEdition => 'Morning ed.';

  @override
  String datelinePaper(int cm) {
    return '$cm cm of paper';
  }

  @override
  String blocksCount(int n) {
    return '$n blocks';
  }

  @override
  String get briefNote => 'Text, lists, quotes';

  @override
  String get briefPhoto => 'Halftone or sticker';

  @override
  String get briefGame => 'Sudoku, chess and more';

  @override
  String get briefQr => 'Wi-Fi, links, tickets';

  @override
  String get game => 'Game';

  @override
  String get printingKicker => 'Printing';

  @override
  String get preparingKicker => 'Layout';

  @override
  String get preparingTitle => 'Getting ready.';

  @override
  String get doneKicker => 'Printed';

  @override
  String get stoppedKicker => 'Stopped';

  @override
  String get failedKicker => 'Failed';

  @override
  String aboutSeconds(int s) {
    return 'about $s s';
  }

  @override
  String ofMm(int total) {
    return 'of $total mm';
  }

  @override
  String get keepOpen => 'keep the app open until the paper stops';

  @override
  String get tearHint => 'The paper can be torn off.';

  @override
  String get backToToday => 'Back to Today';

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
  String get gameWordSearchShort => 'Word search';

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
  String get printedHint => 'Printed · the paper can be torn off';

  @override
  String get morningEdition => 'Morning edition';

  @override
  String chipEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
      zero: 'No events',
    );
    return '$_temp0';
  }

  @override
  String chipNews(int n) {
    return '$n news';
  }

  @override
  String chipReminders(int n) {
    return '$n reminders';
  }

  @override
  String get editEditionLink => 'Edit edition';

  @override
  String printingProgress(int done, int total) {
    return '$done of $total mm';
  }
}
