// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get tabToday => 'Oggi';

  @override
  String get tabWrite => 'Scrivi';

  @override
  String get tabGames => 'Giochi';

  @override
  String get comingSoon => 'In arrivo';

  @override
  String get editionReady => 'L\'edizione del mattino è pronta per la stampa.';

  @override
  String get printEdition => 'Stampa l\'edizione';

  @override
  String get editEdition => 'Modifica';

  @override
  String get edition => 'Edizione';

  @override
  String lengthLimit(int max) {
    return 'su $max mm';
  }

  @override
  String get addBlock => 'Aggiungi blocco';

  @override
  String get fixedBlock => 'Blocco fisso';

  @override
  String get games => 'Giochi';

  @override
  String get gameOfTheDay => 'Gioco del giorno';

  @override
  String get sameForEveryone => 'Uguale per tutti';

  @override
  String get onlyForMe => 'Solo per me';

  @override
  String get print => 'Stampa';

  @override
  String get otherGames => 'Altri giochi';

  @override
  String get write => 'Scrivi';

  @override
  String get note => 'Nota';

  @override
  String get list => 'Lista';

  @override
  String get qr => 'QR';

  @override
  String get photo => 'Foto';

  @override
  String get label => 'Etichetta';

  @override
  String get blockMasthead => 'Testata';

  @override
  String get blockWeather => 'Meteo';

  @override
  String get blockAgenda => 'Agenda';

  @override
  String get blockReminders => 'Promemoria';

  @override
  String get blockBirthdays => 'Compleanni';

  @override
  String get blockTomorrow => 'Domani';

  @override
  String get blockDiscord => 'Discord';

  @override
  String get blockNews => 'Notizie';

  @override
  String get blockWikipedia => 'Wikipedia';

  @override
  String get blockGame => 'Gioco del giorno';

  @override
  String get blockMail => 'Posta';

  @override
  String get blockNotion => 'Notion';

  @override
  String get blockFooter => 'Piede';

  @override
  String get gameSudoku => 'Sudoku';

  @override
  String get gameCrossword => 'Cruciverba';

  @override
  String get gameWordSearch => 'Parole nascoste';

  @override
  String get gameMaze => 'Labirinto';

  @override
  String get gameNonogram => 'Nonogramma';

  @override
  String get gameKakuro => 'Kakuro';

  @override
  String get gameChess => 'Scacchi · matto in due';

  @override
  String get printTitle => 'Stampa';

  @override
  String get printing => 'Si stampa.';

  @override
  String get printDone => 'Stampata.';

  @override
  String get printStopped => 'Stampa fermata.';

  @override
  String get printFailed => 'Stampa non riuscita';

  @override
  String get stopPrint => 'Ferma la stampa';

  @override
  String get printAgain => 'Stampa di nuovo';

  @override
  String get noPrinter => 'Nessuna stampante';

  @override
  String get addPrinter => 'Aggiungi stampante';

  @override
  String get preparing => 'Impaginazione in corso…';

  @override
  String mm(int mm) {
    return '$mm mm';
  }

  @override
  String progressMm(int done, int total) {
    return '$done di $total mm';
  }

  @override
  String reducedTo(int max) {
    return 'Ridotta per stare in $max mm';
  }

  @override
  String tooLong(int max) {
    return 'Anche la versione più corta supera $max mm';
  }

  @override
  String blockRemoved(String block) {
    return '$block tolto';
  }

  @override
  String blockShortened(String block) {
    return '$block ridotto';
  }

  @override
  String get ready => 'Pronta';

  @override
  String get quickPrint => 'Stampa al volo';

  @override
  String get render3d => 'Render 3D';

  @override
  String printerCaption(String name, int mm) {
    return '$name: carta da $mm mm.';
  }

  @override
  String datelineNumber(String year, int number) {
    return 'Anno $year · N. $number';
  }

  @override
  String get datelineEdition => 'Ed. del mattino';

  @override
  String datelinePaper(int cm) {
    return '$cm cm di carta';
  }

  @override
  String blocksCount(int n) {
    return '$n blocchi';
  }

  @override
  String get briefNote => 'Testo, liste, citazioni';

  @override
  String get briefPhoto => 'Retinata o adesivo';

  @override
  String get briefGame => 'Sudoku, scacchi e altri';

  @override
  String get briefQr => 'Wi-Fi, link, biglietti';

  @override
  String get game => 'Gioco';

  @override
  String get printingKicker => 'In stampa';

  @override
  String get preparingKicker => 'Impaginazione';

  @override
  String get preparingTitle => 'Si prepara.';

  @override
  String get doneKicker => 'Stampata';

  @override
  String get stoppedKicker => 'Fermata';

  @override
  String get failedKicker => 'Non riuscita';

  @override
  String aboutSeconds(int s) {
    return 'circa $s s';
  }

  @override
  String ofMm(int total) {
    return 'di $total mm';
  }

  @override
  String get keepOpen => 'non chiudere l\'app finché la carta non si ferma';

  @override
  String get tearHint => 'Si può strappare la carta.';

  @override
  String get backToToday => 'Torna a Oggi';

  @override
  String get retry => 'Riprova';

  @override
  String get printerConnectionFailed =>
      'La stampante non risponde. Controllare che sia accesa e vicina.';

  @override
  String updatedAt(String time) {
    return 'aggiornata alle $time';
  }

  @override
  String lengthNote(int max) {
    return 'su $max · oltre, si accorciano i blocchi meno importanti';
  }

  @override
  String scale(String n) {
    return 'Scala 1:$n';
  }

  @override
  String get detailMasthead => 'Fissa · edizione del mattino';

  @override
  String get detailFooter => 'Fisso · fonti e ora di stampa';

  @override
  String detailPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi',
      one: '1 luogo',
    );
    return '$_temp0';
  }

  @override
  String get detailAgenda => 'Calendario del telefono · max 8';

  @override
  String detailReminders(String list) {
    return 'Lista «$list» · max 6';
  }

  @override
  String detailOutlets(int n) {
    return '$n testate';
  }

  @override
  String get detailWikipedia => 'Voce del giorno, accadde oggi';

  @override
  String get detailGame => 'Sudoku · medio';

  @override
  String get detailMail => 'Importanti e conteggio';

  @override
  String get detailTomorrow => 'Impegni e previsioni';

  @override
  String get detailBirthdays => 'Dal calendario';

  @override
  String get detailDiscord => 'Canali e menzioni';

  @override
  String get detailNotion => 'Pagine scelte';

  @override
  String sudokuNumber(int n) {
    return 'Sudoku n. $n';
  }

  @override
  String get difficulty => 'Difficoltà';

  @override
  String get verify => 'Verifica';

  @override
  String get chess => 'Scacchi';

  @override
  String get mateInTwo => 'Matto in due';

  @override
  String get chessNote => 'Muove il bianco · soluzione sulla stampa di domani';

  @override
  String get streak => 'Serie';

  @override
  String get bestSudoku => 'Miglior sudoku';

  @override
  String get onThisPhone => 'Solo su questo telefono';

  @override
  String get gameWordSearchShort => 'Parole nascoste';

  @override
  String get styleTitle => 'Titolo';

  @override
  String get styleLabel => 'Etichetta';

  @override
  String get styleText => 'Testo';

  @override
  String get styleQuote => 'Citazione';

  @override
  String get styleRow => 'Stile';

  @override
  String get withMasthead => 'Con testata';

  @override
  String get withoutMasthead => 'Senza testata';

  @override
  String get lengthRow => 'Lunghezza';

  @override
  String aboutMm(int mm) {
    return 'circa $mm mm';
  }

  @override
  String get noteHint => 'Scrivere qui';

  @override
  String get listTitleHint => 'Titolo della lista';

  @override
  String get itemHint => 'Voce';

  @override
  String get qrHint => 'Testo o link';

  @override
  String get qrCaptionHint => 'Didascalia, facoltativa';

  @override
  String get stop => 'Ferma';

  @override
  String get done => 'Fatto';

  @override
  String get printedHint => 'Stampata · si può strappare la carta';

  @override
  String get morningEdition => 'Edizione del mattino';

  @override
  String chipEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n impegni',
      one: '1 impegno',
      zero: 'Nessun impegno',
    );
    return '$_temp0';
  }

  @override
  String chipNews(int n) {
    return '$n notizie';
  }

  @override
  String chipReminders(int n) {
    return '$n promemoria';
  }

  @override
  String get editEditionLink => 'Modifica edizione';

  @override
  String printingProgress(int done, int total) {
    return '$done di $total mm';
  }
}
