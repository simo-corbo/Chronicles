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
  String get edition => 'Edizione';

  @override
  String lengthLimit(int max) {
    return 'su $max mm';
  }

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
  String get blankPaper => 'Carta bianca';

  @override
  String get blankHint => 'Un pezzo di carta vuoto, per appunti al volo.';

  @override
  String cmValue(String cm) {
    return '$cm cm';
  }

  @override
  String get patternPlain => 'Bianca';

  @override
  String get patternLines => 'Righe';

  @override
  String get patternNarrowLines => 'Righe strette';

  @override
  String get patternSquares => 'Quadretti';

  @override
  String get patternBigSquares => 'Quadrettoni';

  @override
  String get patternDots => 'Puntinata';

  @override
  String get patternMillimetre => 'Millimetrata';

  @override
  String get patternHexagons => 'Esagonale';

  @override
  String get patternIsometric => 'Isometrica';

  @override
  String get patternSemiLog => 'Semilogaritmica';

  @override
  String get patternLogLog => 'Logaritmica';

  @override
  String get patternPolar => 'Polare';

  @override
  String get patternStaff => 'Pentagramma';

  @override
  String get patternHandwriting => 'Calligrafia';

  @override
  String get patternChecklist => 'Lista di controllo';

  @override
  String get blankRuling => 'Rigatura';

  @override
  String get blankStep => 'Passo';

  @override
  String get blankMargin => 'Margine a sinistra';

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
  String get gameChess => 'Scacchi';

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
  String get noPrinter => 'Nessuna stampante';

  @override
  String mm(int mm) {
    return '$mm mm';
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
  String blocksCount(int n) {
    return '$n blocchi';
  }

  @override
  String get game => 'Gioco';

  @override
  String aboutSeconds(int s) {
    return 'circa $s s';
  }

  @override
  String get keepOpen => 'non chiudere l\'app finché la carta non si ferma';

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
  String get printedHint => 'Si può strappare la carta.';

  @override
  String printingProgress(int done, int total) {
    return '$done di $total mm';
  }

  @override
  String get printers => 'Stampanti';

  @override
  String get yourPrinters => 'Le tue stampanti';

  @override
  String get nearby => 'Nelle vicinanze';

  @override
  String get onNetwork => 'In rete';

  @override
  String get searching => 'Ricerca in corso…';

  @override
  String get btOff => 'Bluetooth spento: attivarlo nelle Impostazioni.';

  @override
  String get btDenied =>
      'Accesso al Bluetooth negato: consentirlo nelle Impostazioni dell\'app.';

  @override
  String get btUnsupported =>
      'Bluetooth non disponibile su questo dispositivo.';

  @override
  String get noneNearby =>
      'Nessuna stampante trovata. Accenderla e tenerla vicina.';

  @override
  String get paper => 'Carta';

  @override
  String get add => 'Aggiungi';

  @override
  String get remove => 'Rimuovi';

  @override
  String get printerName => 'Nome';

  @override
  String get ipAddress => 'Indirizzo IP';

  @override
  String paperMm(int mm) {
    return '$mm mm';
  }

  @override
  String get addPrinterTitle => 'Nuova stampante';

  @override
  String printerSubtitle(int mm, String via) {
    return 'Carta da $mm mm · $via';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get masthead => 'Testata';

  @override
  String get yourName => 'Il tuo nome';

  @override
  String get maxLength => 'Lunghezza massima';

  @override
  String get receiptLanguage => 'Lingua dello scontrino';

  @override
  String get blocks => 'Blocchi';

  @override
  String get settingsWeather => 'Meteo';

  @override
  String get places => 'Luoghi';

  @override
  String get settingsNews => 'Notizie';

  @override
  String get newsCount => 'Quante notizie';

  @override
  String get newsCountNote =>
      'In tutto, divise tra le sezioni nell’ordine in cui sono elencate.';

  @override
  String get reminderList => 'Lista dei promemoria';

  @override
  String get excludedCalendars => 'Calendari esclusi';

  @override
  String get featuredLanguage => 'Voce del giorno';

  @override
  String get onThisDayLanguage => 'Accadde oggi';

  @override
  String get privacyNote =>
      'Calendario, promemoria, note e stampe restano su questo telefono. Le fonti ricevono solo ciò che serve: la città per il meteo, nient\'altro.';

  @override
  String get eraseData => 'Cancella i dati dell\'app';

  @override
  String get eraseConfirm =>
      'Impostazioni, edizione e stampanti salvate verranno cancellate da questo telefono.';

  @override
  String get cancel => 'Annulla';

  @override
  String get erase => 'Cancella';

  @override
  String get save => 'Salva';

  @override
  String get addPlace => 'Aggiungi luogo';

  @override
  String get searchCity => 'Cerca una città';

  @override
  String get italian => 'Italiano';

  @override
  String get english => 'Inglese';

  @override
  String get commaSeparated => 'Separati da virgola';

  @override
  String get nothingToday => 'Niente da stampare oggi.';

  @override
  String get editHere => 'Modifica';

  @override
  String get read => 'Leggi';

  @override
  String get obWelcomeTitle => 'Un giornale del mattino, su misura.';

  @override
  String get obWelcomeBody =>
      'Ogni mattina un\'edizione con il meteo, l\'agenda, le notizie e i giochi. Esce dalla prima stampante a portata di mano, termica o da ufficio, e si legge sulla carta. Il telefono resta in tasca.';

  @override
  String get obStart => 'Inizia';

  @override
  String get obNext => 'Avanti';

  @override
  String get obSkip => 'Non ora';

  @override
  String get obLater => 'Più tardi';

  @override
  String get obNameTitle => 'Come ti chiami?';

  @override
  String get obNameBody => 'Il nome diventa la testata del tuo giornale.';

  @override
  String get obNameHint => 'Nome';

  @override
  String get obAgendaTitle => 'Calendario e promemoria';

  @override
  String get obAgendaBody =>
      'Gli impegni di oggi e una lista di promemoria vengono letti sul telefono e stampati nell\'edizione. Non lasciano mai il telefono.';

  @override
  String get obAllow => 'Consenti';

  @override
  String get obAllowed => 'Accesso consentito';

  @override
  String get obWeatherTitle => 'Il meteo di';

  @override
  String get obWeatherBody =>
      'La città serve solo al meteo, arrotondata. Se ne possono aggiungere altre in seguito.';

  @override
  String get obPrinterTitle => 'La stampante';

  @override
  String get obPrinterBody =>
      'Qualunque stampante: per scontrini, portatile, di etichette o da ufficio, in Bluetooth o in rete. Oppure un PDF. Se ne aggiunge una anche dopo, dalla stampante sulla scrivania.';

  @override
  String get obSearchPrinters => 'Cerca stampanti';

  @override
  String get obReadyTitle => 'La scrivania è pronta.';

  @override
  String get obReadyBody =>
      'Il giornale di oggi è già impaginato. Un tocco, e arriva sulla carta.';

  @override
  String get obOpen => 'Vai al giornale';

  @override
  String get redoSetup => 'Rifai la configurazione iniziale';

  @override
  String get accountLink => 'Collega';

  @override
  String get accountRelink => 'Da ricollegare';

  @override
  String get accountsNote =>
      'L\'accesso avviene sulla pagina di Google o Microsoft, e il telefono riceve un permesso di sola lettura. Calendario e posta passano direttamente dal provider al telefono: della posta si leggono solo mittente e oggetto dei messaggi non letti, mai il testo.';

  @override
  String get accountCalendar => 'Calendario';

  @override
  String get accountCalendarValue => 'Nell\'agenda';

  @override
  String get accountMail => 'Posta nell\'edizione';

  @override
  String get accountUnlink => 'Scollega';

  @override
  String get accountUnlinkNote =>
      'Il permesso viene revocato e i dati di accesso cancellati dal telefono.';

  @override
  String get accountSignInAgain => 'Accedi di nuovo';

  @override
  String get accountExpiredNote =>
      'Il permesso è scaduto: serve un nuovo accesso.';

  @override
  String accountError(String code) {
    return 'Accesso non riuscito ($code).';
  }

  @override
  String get obAccountsTitle => 'Google e Microsoft';

  @override
  String get obAccountsBody =>
      'Facoltativo: collega un account per avere nell\'edizione il suo calendario e i messaggi non letti, solo mittente e oggetto.';

  @override
  String obContinueWith(String provider) {
    return 'Continua con $provider';
  }

  @override
  String obLinked(String email) {
    return 'Collegato: $email';
  }

  @override
  String get birthdayCalendars => 'Calendari dei compleanni';

  @override
  String get accessCalendar => 'Calendario del telefono';

  @override
  String get accessReminders => 'Promemoria del telefono';

  @override
  String get accessGranted => 'Consentito';

  @override
  String get accessAsk => 'Consenti';

  @override
  String get accessDenied => 'Apri Impostazioni';

  @override
  String get accessNote =>
      'Impegni e promemoria vengono letti sul telefono solo per comporre l\'edizione e non lo lasciano mai. Un accesso negato si cambia dalle Impostazioni di sistema.';

  @override
  String get blockCountdowns => 'Conti alla rovescia';

  @override
  String get blockBins => 'Rifiuti';

  @override
  String get blockStrikes => 'Scioperi';

  @override
  String get blockRates => 'Cambi';

  @override
  String get detailCountdowns => 'Giorni che mancano alle date scelte';

  @override
  String get detailBins => 'Cosa portare fuori la sera';

  @override
  String get detailStrikes =>
      'Nazionali e della regione scelta, prossimi 3 giorni';

  @override
  String get detailRates => 'Tassi BCE del giorno';

  @override
  String get icsCalendars => 'Calendari da link';

  @override
  String get icsNone => 'Nessuno';

  @override
  String get icsTitle => 'Calendari da link';

  @override
  String get icsNote =>
      'Un link .ics dà accesso in sola lettura a un calendario: Google Calendar → Impostazioni del calendario → «Indirizzo segreto in formato iCal»; Outlook → Calendario → Condividi → Pubblica. Il link resta nel portachiavi del telefono.';

  @override
  String get icsAdd => 'Aggiungi calendario';

  @override
  String get icsName => 'Nome';

  @override
  String get icsLink => 'Link .ics';

  @override
  String get icsInvalid => 'Il link non risponde con un calendario.';

  @override
  String get airQuality => 'Qualità dell\'aria e pollini';

  @override
  String get moonPhase => 'Fase lunare';

  @override
  String get wikiMostRead => 'Le più lette';

  @override
  String get wikiNews => 'Nelle notizie (solo inglese)';

  @override
  String get wikiPicture => 'Foto del giorno';

  @override
  String get countdowns => 'Conti alla rovescia';

  @override
  String get countdownAdd => 'Aggiungi data';

  @override
  String get countdownTitle => 'Cosa';

  @override
  String get bins => 'Rifiuti';

  @override
  String get binsNote =>
      'Il giorno di raccolta: l\'edizione del giorno prima ricorda cosa portare fuori la sera.';

  @override
  String get binsAdd => 'Aggiungi raccolta';

  @override
  String get binsLabel => 'Cosa (es. plastica)';

  @override
  String get rates => 'Cambi';

  @override
  String get ratesBase => 'Valuta di base';

  @override
  String get ratesSymbols => 'Valute';

  @override
  String get strikeRegionNational => 'Solo nazionali';

  @override
  String get customFeeds => 'Feed personali';

  @override
  String get feedLink => 'Indirizzo del feed RSS';

  @override
  String get feedInvalid => 'L\'indirizzo non risponde con un feed RSS.';

  @override
  String get weatherWind => 'Vento e raffiche';

  @override
  String get weatherHumidity => 'Umidità';

  @override
  String get weatherUv => 'Indice UV';

  @override
  String get weatherRain => 'Ore di pioggia';

  @override
  String get fahrenheit => 'Gradi Fahrenheit (vento in mph)';

  @override
  String get agendaDetails => 'Luogo e orario di fine';

  @override
  String get hideAllDay => 'Nascondi gli eventi di tutto il giorno';

  @override
  String get calendarMarks => 'Simboli dei calendari';

  @override
  String get calendarMarksNote =>
      'Un piccolo segno prima degli impegni di ogni calendario, per riconoscerli a colpo d’occhio.';

  @override
  String get calendarMarksNone => 'Nessun calendario collegato.';

  @override
  String get newsTitlesOnly => 'Solo i titoli';

  @override
  String get newsExclude => 'Parole da evitare';

  @override
  String get newsPromote => 'Parole in evidenza';

  @override
  String get newsWordsHint =>
      'Separate da virgole. Contano nel titolo e nel sommario.';

  @override
  String get paperFull => 'Completo';

  @override
  String get paperShort => 'Corto';

  @override
  String copiesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n copie',
      one: '1 copia',
    );
    return '$_temp0';
  }

  @override
  String get textSize => 'Grandezza del testo';

  @override
  String get sizeSmall => 'Piccolo';

  @override
  String get sizeNormal => 'Normale';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get sizeLarger => 'Molto grande';

  @override
  String get titleFont => 'Carattere dei titoli';

  @override
  String get bodyFont => 'Carattere del testo';

  @override
  String get fontStyle => 'Come lo stile';

  @override
  String get fontSerif => 'Serif';

  @override
  String get fontSans => 'Sans';

  @override
  String get fontCondensed => 'Stretto';

  @override
  String get fontDisplay => 'Display';

  @override
  String get printDarkness => 'Densità di stampa';

  @override
  String get darknessLight => 'Chiara';

  @override
  String get darknessNormal => 'Normale';

  @override
  String get darknessDark => 'Scura';

  @override
  String get darknessDarkest => 'Molto scura';

  @override
  String get motto => 'Motto';

  @override
  String get mottoHint =>
      'Una riga sotto la testata, per esempio «Fondato nel 2026». Vuoto per non metterla.';

  @override
  String get earLeft => 'Orecchio sinistro';

  @override
  String get earRight => 'Orecchio destro';

  @override
  String get earWeather => 'Meteo';

  @override
  String get earNumber => 'Numero del giorno';

  @override
  String get earDate => 'Data';

  @override
  String get earReader => 'Per chi è';

  @override
  String get earSun => 'Alba e tramonto';

  @override
  String get earNone => 'Niente';

  @override
  String get logo => 'Logo';

  @override
  String get logoStar => 'Stella';

  @override
  String get logoSun => 'Sole';

  @override
  String get logoMoon => 'Luna';

  @override
  String get logoHeart => 'Cuore';

  @override
  String get logoDiamond => 'Rombo';

  @override
  String get logoPlus => 'Croce';

  @override
  String get logoRing => 'Anello';

  @override
  String get headlineOrder => 'Priorità del titolo';

  @override
  String get headlineOrderNote =>
      'Il titolo parla della prima cosa dell’elenco che oggi ha qualcosa da dire. Trascina per cambiare l’ordine.';

  @override
  String get headlineToday => 'Titolo di oggi';

  @override
  String get headlineTodayHint =>
      'Solo per oggi; domani torna quello automatico. Vuoto per l’automatico.';

  @override
  String get automatic => 'Automatico';

  @override
  String get topicCountdown => 'Scadenze di oggi';

  @override
  String get topicBirthday => 'Compleanni';

  @override
  String get topicSevereWeather => 'Maltempo e temperature estreme';

  @override
  String get topicStrike => 'Scioperi';

  @override
  String get topicAgenda => 'Impegni';

  @override
  String get topicWeather => 'Meteo';

  @override
  String get updates => 'Aggiornamenti';

  @override
  String get updateNow => 'Aggiorna ora';

  @override
  String get updateLatest => 'È l’ultima versione.';

  @override
  String get updateUnknown =>
      'Non è possibile controllare adesso: serve la connessione.';

  @override
  String get updateDownloading => 'Scaricamento…';

  @override
  String get updateInstalling => 'Installazione: l’app si riapre da sola.';

  @override
  String get updateFailed =>
      'L’aggiornamento non è riuscito. Si può riprovare, o scaricarlo dalla pagina delle versioni su GitHub.';

  @override
  String get updateAllowInstalls =>
      'Per aggiornare, consenti a Chronicles di installare app nella pagina appena aperta, poi premi di nuovo Aggiorna ora.';

  @override
  String get updateIphone =>
      'Su iPhone l’aggiornamento si installa con Xcode o AltStore, come la prima volta.';

  @override
  String updateInUse(String version) {
    return 'In uso: versione $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Disponibile la versione $version';
  }

  @override
  String updateUpToDate(String version) {
    return '$version, aggiornata';
  }

  @override
  String get gateYes => 'Sì';

  @override
  String get gateNo => 'No, grazie';

  @override
  String get gateNews => 'Vuoi le notizie?';

  @override
  String get gateNewsBody =>
      'Titoli e prime righe dai giornali che scegli, ogni mattina.';

  @override
  String get gateStrikes => 'Vuoi sapere degli scioperi?';

  @override
  String get gateStrikesBody =>
      'Quelli nazionali e quelli della tua zona, dal calendario del Ministero dei Trasporti.';

  @override
  String get gateRates => 'Vuoi cambi e borsa?';

  @override
  String get gateRatesBody =>
      'Il cambio dell’euro e i titoli che segui, con l’andamento dell’ultimo mese.';

  @override
  String get gateGames => 'Vuoi un gioco ogni mattina?';

  @override
  String get gateGamesBody =>
      'Sudoku, crucipuzzle, labirinto e scacchi, a turno; si gioca sulla carta o sul telefono.';

  @override
  String get gateLayout => 'Vuoi cambiare l’ordine del giornale?';

  @override
  String get gateLayoutBody =>
      'Si parte con un ordine pronto: meteo e agenda in alto, giochi in fondo. Si cambia anche dopo, dalle forbici sulla scrivania.';

  @override
  String get gateLayoutYes => 'Sì, lo sistemo';

  @override
  String get gateLayoutNo => 'Va bene così';

  @override
  String get obKickerGames => 'I giochi';

  @override
  String get blockQuote => 'Citazione del giorno';

  @override
  String get detailQuote => 'Da Wikiquote, o la parola inglese del giorno';

  @override
  String get blockAlmanac => 'Santi e oroscopo';

  @override
  String get detailAlmanac => 'Santi da Wikipedia, oroscopo in inglese';

  @override
  String get blockFuel => 'Carburanti';

  @override
  String get detailFuel => 'Prezzi medi della regione, dal Ministero';

  @override
  String get quoteKind => 'Citazione o parola';

  @override
  String get quoteKindQuote => 'Citazione del giorno';

  @override
  String get quoteKindWord => 'Parola inglese del giorno';

  @override
  String get saintsSwitch => 'Santi del giorno';

  @override
  String get zodiac => 'Segno per l’oroscopo';

  @override
  String get fuelRegion => 'Regione per i carburanti';

  @override
  String get fuelRegionAuto => 'Come gli scioperi';

  @override
  String get sAries => 'Ariete';

  @override
  String get sTaurus => 'Toro';

  @override
  String get sGemini => 'Gemelli';

  @override
  String get sCancer => 'Cancro';

  @override
  String get sLeo => 'Leone';

  @override
  String get sVirgo => 'Vergine';

  @override
  String get sLibra => 'Bilancia';

  @override
  String get sScorpio => 'Scorpione';

  @override
  String get sSagittarius => 'Sagittario';

  @override
  String get sCapricorn => 'Capricorno';

  @override
  String get sAquarius => 'Acquario';

  @override
  String get sPisces => 'Pesci';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get gamesPerPaper => 'Giochi nel giornale';

  @override
  String get difficultyAll => 'Difficoltà di tutti i giochi';

  @override
  String get yesterdaySolution => 'Soluzione di ieri';

  @override
  String get printIt => 'Stampala';

  @override
  String get hideIt => 'Non stamparla';

  @override
  String get nonogramPlayHint =>
      'Tocca una casella: piena, poi crocetta, poi vuota.';

  @override
  String get stocksIndices => 'Indici';

  @override
  String get stocksCrypto => 'Criptovalute';

  @override
  String get stocksCommodities => 'Materie prime';

  @override
  String get none => 'Nessuno';

  @override
  String get dayHeadline => 'Titolo del giorno';

  @override
  String get noteLines => 'Righe per le note a mano';

  @override
  String get blockNotes => 'Note a mano';

  @override
  String get detailNotes => 'Righe vuote da scrivere a penna';

  @override
  String get paperPreparing => 'Il giornale è in tipografia…';

  @override
  String get paperArrived => 'Il giornale di oggi è arrivato.';

  @override
  String get printFailedShort =>
      'La stampa non è riuscita. Controlla la stampante.';

  @override
  String get printStoppedShort => 'Stampa interrotta.';

  @override
  String get retryPrint => 'Riprova';

  @override
  String get printThePaper => 'Stampa il giornale';

  @override
  String get printedCaption => 'stampati';

  @override
  String printingCaption(String total) {
    return 'di $total · la carta sta uscendo';
  }

  @override
  String get enjoyReading => 'Buona lettura.';

  @override
  String get putThePhoneDown =>
      'Il giornale è sulla carta.\nIl telefono può riposare.';

  @override
  String get obKickerWelcome => 'Benvenuto';

  @override
  String get obKickerMasthead => 'La testata';

  @override
  String get obKickerAgenda => 'L\'agenda';

  @override
  String get obKickerAccounts => 'Gli account';

  @override
  String get obKickerWeather => 'Il meteo';

  @override
  String get obKickerPrinter => 'La stampante';

  @override
  String get obKickerReady => 'Pronti';

  @override
  String get settingsDeskHint => 'Tocca un oggetto sulla scrivania.';

  @override
  String get receiptStyle => 'Stile dello scontrino';

  @override
  String get styleNewspaper => 'Quotidiano';

  @override
  String get styleScientific => 'Paper scientifico';

  @override
  String get styleMinimal => 'Base';

  @override
  String get madeWithLove => 'Fatto con amore da Simone Corbo';

  @override
  String get versionLabel => 'versione';

  @override
  String get styleTabloid => 'Tabloid';

  @override
  String get customTemplate => 'Crea il tuo template';

  @override
  String get gameInEdition => 'Gioco nell\'edizione';

  @override
  String get gameRotate => 'A rotazione';

  @override
  String get blockRiddle => 'Enigma del giorno';

  @override
  String get detailRiddle => 'Uguale per tutti, risposta domani';

  @override
  String get sudokuDifficulty => 'Difficoltà del sudoku';

  @override
  String get levelEasy => 'Facile';

  @override
  String get levelMedium => 'Media';

  @override
  String get levelHard => 'Difficile';

  @override
  String get coverLabel => 'Copertina';

  @override
  String get coverSky => 'Meteo a puntini';

  @override
  String get coverCommons => 'Foto del giorno';

  @override
  String get coverPainting => 'Un quadro';

  @override
  String get coverNone => 'Nessuna';

  @override
  String get coverNote =>
      'Sotto il titolo del giorno. La foto viene da Wikimedia Commons, i quadri dall\'Art Institute of Chicago (pubblico dominio).';

  @override
  String get obCoverTitle => 'Che cosa in copertina?';

  @override
  String get obCoverBody =>
      'Sotto il titolo del giorno: il meteo disegnato a puntini, la foto del giorno o un quadro. Si cambia quando vuoi.';

  @override
  String get templateNoteNewspaper =>
      'Testata gotica con le orecchie, titolo centrato, copertina.';

  @override
  String get templateNotePaper =>
      'Come un articolo: titolo, abstract, figura e sezioni numerate.';

  @override
  String get templateNoteTabloid =>
      'Testata in negativo, titoli urlati, barre nere.';

  @override
  String get templateNoteBasic => 'Solo testo, pulito.';

  @override
  String get changeTemplate => 'Cambia';

  @override
  String get riddleTomorrow => 'La risposta, domani sulla carta.';

  @override
  String get gamesRotationHint =>
      'Tocca un gioco per metterlo o toglierlo dalla rotazione.';

  @override
  String get gamesFixedHint => 'Tocca un gioco per stamparlo ogni giorno.';

  @override
  String get reorderBlocks => 'Ordina e scegli i blocchi';

  @override
  String get blockCuriosities => 'Lo sapevi che…';

  @override
  String get detailCuriosities => 'Curiosità da Wikipedia, in inglese';

  @override
  String get riddleSourceLabel => 'Enigmi';

  @override
  String get riddleSourceMixed => 'Misti';

  @override
  String get riddleSourceRiddles => 'Indovinelli';

  @override
  String get riddleSourceQuiz => 'Quiz (inglese)';

  @override
  String get obKickerNews => 'Le notizie';

  @override
  String get obNewsTitle => 'Da quali giornali?';

  @override
  String get obNewsBody =>
      'Titoli e prime righe dai feed pubblici delle testate, così come sono pubblicati. Altre fonti si aggiungono dalle impostazioni.';

  @override
  String get obKickerStrikes => 'Gli scioperi';

  @override
  String get obStrikesTitle => 'Scioperi in arrivo';

  @override
  String get obStrikesBody =>
      'Dal calendario del Ministero dei Trasporti: quelli nazionali e quelli della zona scelta. La zona è proposta dalla città del meteo.';

  @override
  String get obKickerRates => 'I mercati';

  @override
  String get obRatesTitle => 'Cambi e borsa';

  @override
  String get obRatesBody =>
      'Tassi di riferimento della Banca Centrale Europea e le chiusure dei titoli scelti, con l\'andamento dell\'ultimo mese.';

  @override
  String get strikesInEdition => 'Scioperi nell\'edizione';

  @override
  String get ratesInEdition => 'Cambi nell\'edizione';

  @override
  String get strikes => 'Scioperi';

  @override
  String get region => 'Regione';

  @override
  String get province => 'Provincia';

  @override
  String get wholeRegion => 'Tutta la regione';

  @override
  String get strikesChosen => 'Zone scelte';

  @override
  String get blockStocks => 'Borsa';

  @override
  String get detailStocks =>
      'Chiusure dei titoli scelti, con il mese in una riga';

  @override
  String get stocksChosen => 'I tuoi titoli';

  @override
  String get stocksSearch => 'Cerca un titolo (Enel, Apple, ETF…)';

  @override
  String get stocksInEdition => 'Borsa nell\'edizione';

  @override
  String get stocksNote =>
      'Ultima chiusura, variazione sul giorno prima e andamento dell\'ultimo mese. Dati Yahoo Finance: viene inviato solo il simbolo del titolo.';

  @override
  String get ratesNote =>
      'Tassi di riferimento della Banca Centrale Europea, aggiornati ogni giorno lavorativo.';

  @override
  String get deskEdition => 'Edizione';

  @override
  String get deskPrinter => 'Stampante';

  @override
  String get deskWeather => 'Meteo';

  @override
  String get deskAgenda => 'Agenda';

  @override
  String get deskNews => 'Notizie';

  @override
  String get deskNotebook => 'Taccuino';

  @override
  String get deskStrikes => 'Scioperi';

  @override
  String get deskMarkets => 'Mercati';

  @override
  String get deskAccounts => 'Account';

  @override
  String get deskApp => 'App';

  @override
  String get mailImportant => 'Mail importanti';

  @override
  String get mailRulesNote =>
      'Si stampano le mail non lette che rispettano almeno una regola. Il numero in alto conta tutta la posta in arrivo.';

  @override
  String get mailMarked => 'Segnate da Gmail o Outlook';

  @override
  String get mailFlagged => 'Con stella o bandierina';

  @override
  String get mailHighPriority => 'Alta priorità';

  @override
  String get mailSenders => 'Mittenti scelti';

  @override
  String get mailSubjects => 'Stampa anche l\'oggetto';

  @override
  String get deskLayout => 'Impaginazione';

  @override
  String get deskMasthead => 'Testata';

  @override
  String get deskLight => 'Luce';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get layoutNote =>
      'Trascina un ritaglio per spostarlo, spegnilo per toglierlo dal giornale. L\'ordine vale per la carta e per lo schermo.';

  @override
  String get themeAuto => 'auto';

  @override
  String get whichPrinter => 'Su quale stampante?';

  @override
  String get kindReceipt => 'Stampante per scontrini';

  @override
  String get kindPocket => 'Stampante portatile';

  @override
  String get kindLabel => 'Stampante di etichette';

  @override
  String get kindOffice => 'Stampante da ufficio';

  @override
  String get kindPdf => 'File PDF';

  @override
  String get close => 'Chiudi';

  @override
  String get pdfSaved => 'Il giornale è pronto da salvare o condividere.';

  @override
  String pagesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get otherPrinters => 'Altre stampanti';

  @override
  String get addOfficePrinter => 'Stampante da ufficio';

  @override
  String get addOfficeNote =>
      'Il giornale esce in A4, a colonne. Si sceglie una volta, poi si stampa senza finestre.';

  @override
  String get addOfficeAndroid =>
      'Su Android il sistema mostra la sua schermata di stampa ogni volta.';

  @override
  String get addPdf => 'File PDF';

  @override
  String get addPdfNote => 'Il giornale in A4, da salvare o condividere.';

  @override
  String printerModelKnown(String model, int mm) {
    return 'Modello riconosciuto: $model, carta da $mm mm';
  }

  @override
  String get printerKind => 'Che stampante è';

  @override
  String get noSystemPrinters => 'Nessuna stampante installata sul sistema.';

  @override
  String get gamesIntro =>
      'Giochi nuovi ogni giorno. Si risolvono sulla carta o qui, come sulla carta.';

  @override
  String get inThePaper => 'Nel giornale';

  @override
  String get todayInThePaper => 'Oggi sul giornale';

  @override
  String get options => 'Opzioni';

  @override
  String get solved => 'Risolto.';

  @override
  String get restart => 'Ricomincia';

  @override
  String get check => 'Controlla';

  @override
  String get allCorrect => 'Finora tutto giusto.';

  @override
  String mistakesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numeri sbagliati, segnati in rosso.',
      one: 'Un numero sbagliato, segnato in rosso.',
    );
    return '$_temp0';
  }

  @override
  String wordsFound(Object found, Object total) {
    return '$found parole su $total';
  }

  @override
  String get wordSearchPlayHint =>
      'Trascina il dito sopra una parola, dalla prima all\'ultima lettera.';

  @override
  String get mazePlayHint =>
      'Traccia la strada con il dito, dall\'ingresso in alto all\'uscita in basso.';

  @override
  String get chessYourMove => 'Tocca un pezzo bianco, poi la casa dove va.';

  @override
  String get chessWrong => 'Non è questa. Riprova.';

  @override
  String get chessReply => 'Il nero risponde. Ora il matto.';

  @override
  String get riddleReveal => 'Mostra la risposta';

  @override
  String get optTheme => 'Tema';

  @override
  String get optRandom => 'Del giorno';

  @override
  String get optGrid => 'Griglia';

  @override
  String get optWords => 'Parole';

  @override
  String get optDirections => 'Direzioni';

  @override
  String get dirSimple => '→ e ↓';

  @override
  String get dirForward => 'Anche in diagonale';

  @override
  String get dirAll => 'Anche al contrario';

  @override
  String get optSize => 'Dimensione';

  @override
  String get sizeMedium => 'Medio';

  @override
  String get optProblem => 'Problema';

  @override
  String get mateIn1 => 'Matto in 1';

  @override
  String get mateIn2 => 'Matto in 2';

  @override
  String get whoGetsIt => 'Per chi';

  @override
  String get sharedNote =>
      'Uguale per tutti: lo stesso gioco a chi usa Chronicles lo stesso giorno, per confrontarsi.';

  @override
  String get gamePhotoCheck => 'Correzione con la foto';

  @override
  String get obLayoutTitle => 'L\'ordine del giornale';

  @override
  String get obLayoutBody =>
      'Dall\'alto in basso, come si legge. Trascina un ritaglio per spostarlo, spegnilo se non serve. Si cambia poi dalle forbici sulla scrivania.';
}
