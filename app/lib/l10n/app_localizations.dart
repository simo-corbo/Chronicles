import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @tabToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get tabToday;

  /// No description provided for @tabWrite.
  ///
  /// In it, this message translates to:
  /// **'Scrivi'**
  String get tabWrite;

  /// No description provided for @tabGames.
  ///
  /// In it, this message translates to:
  /// **'Giochi'**
  String get tabGames;

  /// No description provided for @comingSoon.
  ///
  /// In it, this message translates to:
  /// **'In arrivo'**
  String get comingSoon;

  /// No description provided for @edition.
  ///
  /// In it, this message translates to:
  /// **'Edizione'**
  String get edition;

  /// No description provided for @lengthLimit.
  ///
  /// In it, this message translates to:
  /// **'su {max} mm'**
  String lengthLimit(int max);

  /// No description provided for @fixedBlock.
  ///
  /// In it, this message translates to:
  /// **'Blocco fisso'**
  String get fixedBlock;

  /// No description provided for @games.
  ///
  /// In it, this message translates to:
  /// **'Giochi'**
  String get games;

  /// No description provided for @gameOfTheDay.
  ///
  /// In it, this message translates to:
  /// **'Gioco del giorno'**
  String get gameOfTheDay;

  /// No description provided for @sameForEveryone.
  ///
  /// In it, this message translates to:
  /// **'Uguale per tutti'**
  String get sameForEveryone;

  /// No description provided for @onlyForMe.
  ///
  /// In it, this message translates to:
  /// **'Solo per me'**
  String get onlyForMe;

  /// No description provided for @print.
  ///
  /// In it, this message translates to:
  /// **'Stampa'**
  String get print;

  /// No description provided for @otherGames.
  ///
  /// In it, this message translates to:
  /// **'Altri giochi'**
  String get otherGames;

  /// No description provided for @write.
  ///
  /// In it, this message translates to:
  /// **'Scrivi'**
  String get write;

  /// No description provided for @note.
  ///
  /// In it, this message translates to:
  /// **'Nota'**
  String get note;

  /// No description provided for @list.
  ///
  /// In it, this message translates to:
  /// **'Lista'**
  String get list;

  /// No description provided for @blankPaper.
  ///
  /// In it, this message translates to:
  /// **'Carta bianca'**
  String get blankPaper;

  /// No description provided for @blankHint.
  ///
  /// In it, this message translates to:
  /// **'Un pezzo di carta vuoto, per appunti al volo.'**
  String get blankHint;

  /// No description provided for @cmValue.
  ///
  /// In it, this message translates to:
  /// **'{cm} cm'**
  String cmValue(String cm);

  /// No description provided for @patternPlain.
  ///
  /// In it, this message translates to:
  /// **'Bianca'**
  String get patternPlain;

  /// No description provided for @patternLines.
  ///
  /// In it, this message translates to:
  /// **'Righe'**
  String get patternLines;

  /// No description provided for @patternNarrowLines.
  ///
  /// In it, this message translates to:
  /// **'Righe strette'**
  String get patternNarrowLines;

  /// No description provided for @patternSquares.
  ///
  /// In it, this message translates to:
  /// **'Quadretti'**
  String get patternSquares;

  /// No description provided for @patternBigSquares.
  ///
  /// In it, this message translates to:
  /// **'Quadrettoni'**
  String get patternBigSquares;

  /// No description provided for @patternDots.
  ///
  /// In it, this message translates to:
  /// **'Puntinata'**
  String get patternDots;

  /// No description provided for @patternMillimetre.
  ///
  /// In it, this message translates to:
  /// **'Millimetrata'**
  String get patternMillimetre;

  /// No description provided for @patternHexagons.
  ///
  /// In it, this message translates to:
  /// **'Esagonale'**
  String get patternHexagons;

  /// No description provided for @patternIsometric.
  ///
  /// In it, this message translates to:
  /// **'Isometrica'**
  String get patternIsometric;

  /// No description provided for @patternSemiLog.
  ///
  /// In it, this message translates to:
  /// **'Semilogaritmica'**
  String get patternSemiLog;

  /// No description provided for @patternLogLog.
  ///
  /// In it, this message translates to:
  /// **'Logaritmica'**
  String get patternLogLog;

  /// No description provided for @patternPolar.
  ///
  /// In it, this message translates to:
  /// **'Polare'**
  String get patternPolar;

  /// No description provided for @patternStaff.
  ///
  /// In it, this message translates to:
  /// **'Pentagramma'**
  String get patternStaff;

  /// No description provided for @patternHandwriting.
  ///
  /// In it, this message translates to:
  /// **'Calligrafia'**
  String get patternHandwriting;

  /// No description provided for @patternChecklist.
  ///
  /// In it, this message translates to:
  /// **'Lista di controllo'**
  String get patternChecklist;

  /// No description provided for @blankRuling.
  ///
  /// In it, this message translates to:
  /// **'Rigatura'**
  String get blankRuling;

  /// No description provided for @blankStep.
  ///
  /// In it, this message translates to:
  /// **'Passo'**
  String get blankStep;

  /// No description provided for @blankMargin.
  ///
  /// In it, this message translates to:
  /// **'Margine a sinistra'**
  String get blankMargin;

  /// No description provided for @qr.
  ///
  /// In it, this message translates to:
  /// **'QR'**
  String get qr;

  /// No description provided for @photo.
  ///
  /// In it, this message translates to:
  /// **'Foto'**
  String get photo;

  /// No description provided for @label.
  ///
  /// In it, this message translates to:
  /// **'Etichetta'**
  String get label;

  /// No description provided for @blockMasthead.
  ///
  /// In it, this message translates to:
  /// **'Testata'**
  String get blockMasthead;

  /// No description provided for @blockWeather.
  ///
  /// In it, this message translates to:
  /// **'Meteo'**
  String get blockWeather;

  /// No description provided for @blockAgenda.
  ///
  /// In it, this message translates to:
  /// **'Agenda'**
  String get blockAgenda;

  /// No description provided for @blockReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get blockReminders;

  /// No description provided for @blockBirthdays.
  ///
  /// In it, this message translates to:
  /// **'Compleanni'**
  String get blockBirthdays;

  /// No description provided for @blockTomorrow.
  ///
  /// In it, this message translates to:
  /// **'Domani'**
  String get blockTomorrow;

  /// No description provided for @blockDiscord.
  ///
  /// In it, this message translates to:
  /// **'Discord'**
  String get blockDiscord;

  /// No description provided for @blockNews.
  ///
  /// In it, this message translates to:
  /// **'Notizie'**
  String get blockNews;

  /// No description provided for @blockWikipedia.
  ///
  /// In it, this message translates to:
  /// **'Wikipedia'**
  String get blockWikipedia;

  /// No description provided for @blockGame.
  ///
  /// In it, this message translates to:
  /// **'Gioco del giorno'**
  String get blockGame;

  /// No description provided for @blockMail.
  ///
  /// In it, this message translates to:
  /// **'Posta'**
  String get blockMail;

  /// No description provided for @blockNotion.
  ///
  /// In it, this message translates to:
  /// **'Notion'**
  String get blockNotion;

  /// No description provided for @blockFooter.
  ///
  /// In it, this message translates to:
  /// **'Piede'**
  String get blockFooter;

  /// No description provided for @gameSudoku.
  ///
  /// In it, this message translates to:
  /// **'Sudoku'**
  String get gameSudoku;

  /// No description provided for @gameCrossword.
  ///
  /// In it, this message translates to:
  /// **'Cruciverba'**
  String get gameCrossword;

  /// No description provided for @gameWordSearch.
  ///
  /// In it, this message translates to:
  /// **'Parole nascoste'**
  String get gameWordSearch;

  /// No description provided for @gameMaze.
  ///
  /// In it, this message translates to:
  /// **'Labirinto'**
  String get gameMaze;

  /// No description provided for @gameNonogram.
  ///
  /// In it, this message translates to:
  /// **'Nonogramma'**
  String get gameNonogram;

  /// No description provided for @gameKakuro.
  ///
  /// In it, this message translates to:
  /// **'Kakuro'**
  String get gameKakuro;

  /// No description provided for @gameChess.
  ///
  /// In it, this message translates to:
  /// **'Scacchi'**
  String get gameChess;

  /// No description provided for @printTitle.
  ///
  /// In it, this message translates to:
  /// **'Stampa'**
  String get printTitle;

  /// No description provided for @printing.
  ///
  /// In it, this message translates to:
  /// **'Si stampa.'**
  String get printing;

  /// No description provided for @printDone.
  ///
  /// In it, this message translates to:
  /// **'Stampata.'**
  String get printDone;

  /// No description provided for @printStopped.
  ///
  /// In it, this message translates to:
  /// **'Stampa fermata.'**
  String get printStopped;

  /// No description provided for @printFailed.
  ///
  /// In it, this message translates to:
  /// **'Stampa non riuscita'**
  String get printFailed;

  /// No description provided for @noPrinter.
  ///
  /// In it, this message translates to:
  /// **'Nessuna stampante'**
  String get noPrinter;

  /// No description provided for @mm.
  ///
  /// In it, this message translates to:
  /// **'{mm} mm'**
  String mm(int mm);

  /// No description provided for @blockRemoved.
  ///
  /// In it, this message translates to:
  /// **'{block} tolto'**
  String blockRemoved(String block);

  /// No description provided for @blockShortened.
  ///
  /// In it, this message translates to:
  /// **'{block} ridotto'**
  String blockShortened(String block);

  /// No description provided for @ready.
  ///
  /// In it, this message translates to:
  /// **'Pronta'**
  String get ready;

  /// No description provided for @blocksCount.
  ///
  /// In it, this message translates to:
  /// **'{n} blocchi'**
  String blocksCount(int n);

  /// No description provided for @game.
  ///
  /// In it, this message translates to:
  /// **'Gioco'**
  String get game;

  /// No description provided for @aboutSeconds.
  ///
  /// In it, this message translates to:
  /// **'circa {s} s'**
  String aboutSeconds(int s);

  /// No description provided for @keepOpen.
  ///
  /// In it, this message translates to:
  /// **'non chiudere l\'app finché la carta non si ferma'**
  String get keepOpen;

  /// No description provided for @retry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get retry;

  /// No description provided for @printerConnectionFailed.
  ///
  /// In it, this message translates to:
  /// **'La stampante non risponde. Controllare che sia accesa e vicina.'**
  String get printerConnectionFailed;

  /// No description provided for @updatedAt.
  ///
  /// In it, this message translates to:
  /// **'aggiornata alle {time}'**
  String updatedAt(String time);

  /// No description provided for @lengthNote.
  ///
  /// In it, this message translates to:
  /// **'su {max} · oltre, si accorciano i blocchi meno importanti'**
  String lengthNote(int max);

  /// No description provided for @scale.
  ///
  /// In it, this message translates to:
  /// **'Scala 1:{n}'**
  String scale(String n);

  /// No description provided for @detailMasthead.
  ///
  /// In it, this message translates to:
  /// **'Fissa · edizione del mattino'**
  String get detailMasthead;

  /// No description provided for @detailFooter.
  ///
  /// In it, this message translates to:
  /// **'Fisso · fonti e ora di stampa'**
  String get detailFooter;

  /// No description provided for @detailPlaces.
  ///
  /// In it, this message translates to:
  /// **'{n, plural, =1{1 luogo} other{{n} luoghi}}'**
  String detailPlaces(int n);

  /// No description provided for @detailAgenda.
  ///
  /// In it, this message translates to:
  /// **'Calendario del telefono · max 8'**
  String get detailAgenda;

  /// No description provided for @detailReminders.
  ///
  /// In it, this message translates to:
  /// **'Lista «{list}» · max 6'**
  String detailReminders(String list);

  /// No description provided for @detailOutlets.
  ///
  /// In it, this message translates to:
  /// **'{n} testate'**
  String detailOutlets(int n);

  /// No description provided for @detailWikipedia.
  ///
  /// In it, this message translates to:
  /// **'Voce del giorno, accadde oggi'**
  String get detailWikipedia;

  /// No description provided for @detailGame.
  ///
  /// In it, this message translates to:
  /// **'Sudoku · medio'**
  String get detailGame;

  /// No description provided for @detailMail.
  ///
  /// In it, this message translates to:
  /// **'Importanti e conteggio'**
  String get detailMail;

  /// No description provided for @detailTomorrow.
  ///
  /// In it, this message translates to:
  /// **'Impegni e previsioni'**
  String get detailTomorrow;

  /// No description provided for @detailBirthdays.
  ///
  /// In it, this message translates to:
  /// **'Dal calendario'**
  String get detailBirthdays;

  /// No description provided for @detailDiscord.
  ///
  /// In it, this message translates to:
  /// **'Canali e menzioni'**
  String get detailDiscord;

  /// No description provided for @detailNotion.
  ///
  /// In it, this message translates to:
  /// **'Pagine scelte'**
  String get detailNotion;

  /// No description provided for @sudokuNumber.
  ///
  /// In it, this message translates to:
  /// **'Sudoku n. {n}'**
  String sudokuNumber(int n);

  /// No description provided for @difficulty.
  ///
  /// In it, this message translates to:
  /// **'Difficoltà'**
  String get difficulty;

  /// No description provided for @verify.
  ///
  /// In it, this message translates to:
  /// **'Verifica'**
  String get verify;

  /// No description provided for @chess.
  ///
  /// In it, this message translates to:
  /// **'Scacchi'**
  String get chess;

  /// No description provided for @mateInTwo.
  ///
  /// In it, this message translates to:
  /// **'Matto in due'**
  String get mateInTwo;

  /// No description provided for @chessNote.
  ///
  /// In it, this message translates to:
  /// **'Muove il bianco · soluzione sulla stampa di domani'**
  String get chessNote;

  /// No description provided for @streak.
  ///
  /// In it, this message translates to:
  /// **'Serie'**
  String get streak;

  /// No description provided for @bestSudoku.
  ///
  /// In it, this message translates to:
  /// **'Miglior sudoku'**
  String get bestSudoku;

  /// No description provided for @onThisPhone.
  ///
  /// In it, this message translates to:
  /// **'Solo su questo telefono'**
  String get onThisPhone;

  /// No description provided for @styleTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get styleTitle;

  /// No description provided for @styleLabel.
  ///
  /// In it, this message translates to:
  /// **'Etichetta'**
  String get styleLabel;

  /// No description provided for @styleText.
  ///
  /// In it, this message translates to:
  /// **'Testo'**
  String get styleText;

  /// No description provided for @styleQuote.
  ///
  /// In it, this message translates to:
  /// **'Citazione'**
  String get styleQuote;

  /// No description provided for @styleRow.
  ///
  /// In it, this message translates to:
  /// **'Stile'**
  String get styleRow;

  /// No description provided for @withMasthead.
  ///
  /// In it, this message translates to:
  /// **'Con testata'**
  String get withMasthead;

  /// No description provided for @withoutMasthead.
  ///
  /// In it, this message translates to:
  /// **'Senza testata'**
  String get withoutMasthead;

  /// No description provided for @lengthRow.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza'**
  String get lengthRow;

  /// No description provided for @aboutMm.
  ///
  /// In it, this message translates to:
  /// **'circa {mm} mm'**
  String aboutMm(int mm);

  /// No description provided for @noteHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivere qui'**
  String get noteHint;

  /// No description provided for @listTitleHint.
  ///
  /// In it, this message translates to:
  /// **'Titolo della lista'**
  String get listTitleHint;

  /// No description provided for @itemHint.
  ///
  /// In it, this message translates to:
  /// **'Voce'**
  String get itemHint;

  /// No description provided for @qrHint.
  ///
  /// In it, this message translates to:
  /// **'Testo o link'**
  String get qrHint;

  /// No description provided for @qrCaptionHint.
  ///
  /// In it, this message translates to:
  /// **'Didascalia, facoltativa'**
  String get qrCaptionHint;

  /// No description provided for @stop.
  ///
  /// In it, this message translates to:
  /// **'Ferma'**
  String get stop;

  /// No description provided for @done.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get done;

  /// No description provided for @printedHint.
  ///
  /// In it, this message translates to:
  /// **'Si può strappare la carta.'**
  String get printedHint;

  /// No description provided for @printingProgress.
  ///
  /// In it, this message translates to:
  /// **'{done} di {total} mm'**
  String printingProgress(int done, int total);

  /// No description provided for @printers.
  ///
  /// In it, this message translates to:
  /// **'Stampanti'**
  String get printers;

  /// No description provided for @yourPrinters.
  ///
  /// In it, this message translates to:
  /// **'Le tue stampanti'**
  String get yourPrinters;

  /// No description provided for @nearby.
  ///
  /// In it, this message translates to:
  /// **'Nelle vicinanze'**
  String get nearby;

  /// No description provided for @onNetwork.
  ///
  /// In it, this message translates to:
  /// **'In rete'**
  String get onNetwork;

  /// No description provided for @searching.
  ///
  /// In it, this message translates to:
  /// **'Ricerca in corso…'**
  String get searching;

  /// No description provided for @btOff.
  ///
  /// In it, this message translates to:
  /// **'Bluetooth spento: attivarlo nelle Impostazioni.'**
  String get btOff;

  /// No description provided for @btDenied.
  ///
  /// In it, this message translates to:
  /// **'Accesso al Bluetooth negato: consentirlo nelle Impostazioni dell\'app.'**
  String get btDenied;

  /// No description provided for @btUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Bluetooth non disponibile su questo dispositivo.'**
  String get btUnsupported;

  /// No description provided for @noneNearby.
  ///
  /// In it, this message translates to:
  /// **'Nessuna stampante trovata. Accenderla e tenerla vicina.'**
  String get noneNearby;

  /// No description provided for @paper.
  ///
  /// In it, this message translates to:
  /// **'Carta'**
  String get paper;

  /// No description provided for @add.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get remove;

  /// No description provided for @printerName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get printerName;

  /// No description provided for @ipAddress.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo IP'**
  String get ipAddress;

  /// No description provided for @paperMm.
  ///
  /// In it, this message translates to:
  /// **'{mm} mm'**
  String paperMm(int mm);

  /// No description provided for @addPrinterTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuova stampante'**
  String get addPrinterTitle;

  /// No description provided for @printerSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Carta da {mm} mm · {via}'**
  String printerSubtitle(int mm, String via);

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @masthead.
  ///
  /// In it, this message translates to:
  /// **'Testata'**
  String get masthead;

  /// No description provided for @yourName.
  ///
  /// In it, this message translates to:
  /// **'Il tuo nome'**
  String get yourName;

  /// No description provided for @maxLength.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza massima'**
  String get maxLength;

  /// No description provided for @receiptLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua dello scontrino'**
  String get receiptLanguage;

  /// No description provided for @blocks.
  ///
  /// In it, this message translates to:
  /// **'Blocchi'**
  String get blocks;

  /// No description provided for @settingsWeather.
  ///
  /// In it, this message translates to:
  /// **'Meteo'**
  String get settingsWeather;

  /// No description provided for @places.
  ///
  /// In it, this message translates to:
  /// **'Luoghi'**
  String get places;

  /// No description provided for @settingsNews.
  ///
  /// In it, this message translates to:
  /// **'Notizie'**
  String get settingsNews;

  /// No description provided for @newsCount.
  ///
  /// In it, this message translates to:
  /// **'Quante notizie'**
  String get newsCount;

  /// No description provided for @newsCountNote.
  ///
  /// In it, this message translates to:
  /// **'In tutto, divise tra le sezioni nell’ordine in cui sono elencate.'**
  String get newsCountNote;

  /// No description provided for @reminderList.
  ///
  /// In it, this message translates to:
  /// **'Lista dei promemoria'**
  String get reminderList;

  /// No description provided for @excludedCalendars.
  ///
  /// In it, this message translates to:
  /// **'Calendari esclusi'**
  String get excludedCalendars;

  /// No description provided for @featuredLanguage.
  ///
  /// In it, this message translates to:
  /// **'Voce del giorno'**
  String get featuredLanguage;

  /// No description provided for @onThisDayLanguage.
  ///
  /// In it, this message translates to:
  /// **'Accadde oggi'**
  String get onThisDayLanguage;

  /// No description provided for @privacyNote.
  ///
  /// In it, this message translates to:
  /// **'Calendario, promemoria, note e stampe restano su questo telefono. Le fonti ricevono solo ciò che serve: la città per il meteo, nient\'altro.'**
  String get privacyNote;

  /// No description provided for @eraseData.
  ///
  /// In it, this message translates to:
  /// **'Cancella i dati dell\'app'**
  String get eraseData;

  /// No description provided for @eraseConfirm.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni, edizione e stampanti salvate verranno cancellate da questo telefono.'**
  String get eraseConfirm;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @erase.
  ///
  /// In it, this message translates to:
  /// **'Cancella'**
  String get erase;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @addPlace.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi luogo'**
  String get addPlace;

  /// No description provided for @searchCity.
  ///
  /// In it, this message translates to:
  /// **'Cerca una città'**
  String get searchCity;

  /// No description provided for @italian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get italian;

  /// No description provided for @english.
  ///
  /// In it, this message translates to:
  /// **'Inglese'**
  String get english;

  /// No description provided for @commaSeparated.
  ///
  /// In it, this message translates to:
  /// **'Separati da virgola'**
  String get commaSeparated;

  /// No description provided for @nothingToday.
  ///
  /// In it, this message translates to:
  /// **'Niente da stampare oggi.'**
  String get nothingToday;

  /// No description provided for @editHere.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get editHere;

  /// No description provided for @read.
  ///
  /// In it, this message translates to:
  /// **'Leggi'**
  String get read;

  /// No description provided for @obWelcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Un giornale del mattino, su misura.'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni mattina un\'edizione con il meteo, l\'agenda, le notizie e i giochi. Esce dalla prima stampante a portata di mano, termica o da ufficio, e si legge sulla carta. Il telefono resta in tasca.'**
  String get obWelcomeBody;

  /// No description provided for @obStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get obStart;

  /// No description provided for @obNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get obNext;

  /// No description provided for @obSkip.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get obSkip;

  /// No description provided for @obLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get obLater;

  /// No description provided for @obNameTitle.
  ///
  /// In it, this message translates to:
  /// **'Come ti chiami?'**
  String get obNameTitle;

  /// No description provided for @obNameBody.
  ///
  /// In it, this message translates to:
  /// **'Il nome diventa la testata del tuo giornale.'**
  String get obNameBody;

  /// No description provided for @obNameHint.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get obNameHint;

  /// No description provided for @obAgendaTitle.
  ///
  /// In it, this message translates to:
  /// **'Calendario e promemoria'**
  String get obAgendaTitle;

  /// No description provided for @obAgendaBody.
  ///
  /// In it, this message translates to:
  /// **'Gli impegni di oggi e una lista di promemoria vengono letti sul telefono e stampati nell\'edizione. Non lasciano mai il telefono.'**
  String get obAgendaBody;

  /// No description provided for @obAllow.
  ///
  /// In it, this message translates to:
  /// **'Consenti'**
  String get obAllow;

  /// No description provided for @obAllowed.
  ///
  /// In it, this message translates to:
  /// **'Accesso consentito'**
  String get obAllowed;

  /// No description provided for @obWeatherTitle.
  ///
  /// In it, this message translates to:
  /// **'Il meteo di'**
  String get obWeatherTitle;

  /// No description provided for @obWeatherBody.
  ///
  /// In it, this message translates to:
  /// **'La città serve solo al meteo, arrotondata. Se ne possono aggiungere altre in seguito.'**
  String get obWeatherBody;

  /// No description provided for @obPrinterTitle.
  ///
  /// In it, this message translates to:
  /// **'La stampante'**
  String get obPrinterTitle;

  /// No description provided for @obPrinterBody.
  ///
  /// In it, this message translates to:
  /// **'Qualunque stampante: per scontrini, portatile, di etichette o da ufficio, in Bluetooth o in rete. Oppure un PDF. Se ne aggiunge una anche dopo, dalla stampante sulla scrivania.'**
  String get obPrinterBody;

  /// No description provided for @obSearchPrinters.
  ///
  /// In it, this message translates to:
  /// **'Cerca stampanti'**
  String get obSearchPrinters;

  /// No description provided for @obReadyTitle.
  ///
  /// In it, this message translates to:
  /// **'La scrivania è pronta.'**
  String get obReadyTitle;

  /// No description provided for @obReadyBody.
  ///
  /// In it, this message translates to:
  /// **'Il giornale di oggi è già impaginato. Un tocco, e arriva sulla carta.'**
  String get obReadyBody;

  /// No description provided for @obOpen.
  ///
  /// In it, this message translates to:
  /// **'Vai al giornale'**
  String get obOpen;

  /// No description provided for @redoSetup.
  ///
  /// In it, this message translates to:
  /// **'Rifai la configurazione iniziale'**
  String get redoSetup;

  /// No description provided for @accountLink.
  ///
  /// In it, this message translates to:
  /// **'Collega'**
  String get accountLink;

  /// No description provided for @accountRelink.
  ///
  /// In it, this message translates to:
  /// **'Da ricollegare'**
  String get accountRelink;

  /// No description provided for @accountsNote.
  ///
  /// In it, this message translates to:
  /// **'L\'accesso avviene sulla pagina di Google o Microsoft, e il telefono riceve un permesso di sola lettura. Calendario e posta passano direttamente dal provider al telefono: della posta si leggono solo mittente e oggetto dei messaggi non letti, mai il testo.'**
  String get accountsNote;

  /// No description provided for @accountCalendar.
  ///
  /// In it, this message translates to:
  /// **'Calendario'**
  String get accountCalendar;

  /// No description provided for @accountCalendarValue.
  ///
  /// In it, this message translates to:
  /// **'Nell\'agenda'**
  String get accountCalendarValue;

  /// No description provided for @accountMail.
  ///
  /// In it, this message translates to:
  /// **'Posta nell\'edizione'**
  String get accountMail;

  /// No description provided for @accountUnlink.
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get accountUnlink;

  /// No description provided for @accountUnlinkNote.
  ///
  /// In it, this message translates to:
  /// **'Il permesso viene revocato e i dati di accesso cancellati dal telefono.'**
  String get accountUnlinkNote;

  /// No description provided for @accountSignInAgain.
  ///
  /// In it, this message translates to:
  /// **'Accedi di nuovo'**
  String get accountSignInAgain;

  /// No description provided for @accountExpiredNote.
  ///
  /// In it, this message translates to:
  /// **'Il permesso è scaduto: serve un nuovo accesso.'**
  String get accountExpiredNote;

  /// No description provided for @accountError.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito ({code}).'**
  String accountError(String code);

  /// No description provided for @obAccountsTitle.
  ///
  /// In it, this message translates to:
  /// **'Google e Microsoft'**
  String get obAccountsTitle;

  /// No description provided for @obAccountsBody.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo: collega un account per avere nell\'edizione il suo calendario e i messaggi non letti, solo mittente e oggetto.'**
  String get obAccountsBody;

  /// No description provided for @obContinueWith.
  ///
  /// In it, this message translates to:
  /// **'Continua con {provider}'**
  String obContinueWith(String provider);

  /// No description provided for @obLinked.
  ///
  /// In it, this message translates to:
  /// **'Collegato: {email}'**
  String obLinked(String email);

  /// No description provided for @birthdayCalendars.
  ///
  /// In it, this message translates to:
  /// **'Calendari dei compleanni'**
  String get birthdayCalendars;

  /// No description provided for @accessCalendar.
  ///
  /// In it, this message translates to:
  /// **'Calendario del telefono'**
  String get accessCalendar;

  /// No description provided for @accessReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria del telefono'**
  String get accessReminders;

  /// No description provided for @accessGranted.
  ///
  /// In it, this message translates to:
  /// **'Consentito'**
  String get accessGranted;

  /// No description provided for @accessAsk.
  ///
  /// In it, this message translates to:
  /// **'Consenti'**
  String get accessAsk;

  /// No description provided for @accessDenied.
  ///
  /// In it, this message translates to:
  /// **'Apri Impostazioni'**
  String get accessDenied;

  /// No description provided for @accessNote.
  ///
  /// In it, this message translates to:
  /// **'Impegni e promemoria vengono letti sul telefono solo per comporre l\'edizione e non lo lasciano mai. Un accesso negato si cambia dalle Impostazioni di sistema.'**
  String get accessNote;

  /// No description provided for @blockCountdowns.
  ///
  /// In it, this message translates to:
  /// **'Conti alla rovescia'**
  String get blockCountdowns;

  /// No description provided for @blockBins.
  ///
  /// In it, this message translates to:
  /// **'Rifiuti'**
  String get blockBins;

  /// No description provided for @blockStrikes.
  ///
  /// In it, this message translates to:
  /// **'Scioperi'**
  String get blockStrikes;

  /// No description provided for @blockRates.
  ///
  /// In it, this message translates to:
  /// **'Cambi'**
  String get blockRates;

  /// No description provided for @detailCountdowns.
  ///
  /// In it, this message translates to:
  /// **'Giorni che mancano alle date scelte'**
  String get detailCountdowns;

  /// No description provided for @detailBins.
  ///
  /// In it, this message translates to:
  /// **'Cosa portare fuori la sera'**
  String get detailBins;

  /// No description provided for @detailStrikes.
  ///
  /// In it, this message translates to:
  /// **'Nazionali e della regione scelta, prossimi 3 giorni'**
  String get detailStrikes;

  /// No description provided for @detailRates.
  ///
  /// In it, this message translates to:
  /// **'Tassi BCE del giorno'**
  String get detailRates;

  /// No description provided for @icsCalendars.
  ///
  /// In it, this message translates to:
  /// **'Calendari da link'**
  String get icsCalendars;

  /// No description provided for @icsNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuno'**
  String get icsNone;

  /// No description provided for @icsTitle.
  ///
  /// In it, this message translates to:
  /// **'Calendari da link'**
  String get icsTitle;

  /// No description provided for @icsNote.
  ///
  /// In it, this message translates to:
  /// **'Un link .ics dà accesso in sola lettura a un calendario: Google Calendar → Impostazioni del calendario → «Indirizzo segreto in formato iCal»; Outlook → Calendario → Condividi → Pubblica. Il link resta nel portachiavi del telefono.'**
  String get icsNote;

  /// No description provided for @icsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi calendario'**
  String get icsAdd;

  /// No description provided for @icsName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get icsName;

  /// No description provided for @icsLink.
  ///
  /// In it, this message translates to:
  /// **'Link .ics'**
  String get icsLink;

  /// No description provided for @icsInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il link non risponde con un calendario.'**
  String get icsInvalid;

  /// No description provided for @airQuality.
  ///
  /// In it, this message translates to:
  /// **'Qualità dell\'aria e pollini'**
  String get airQuality;

  /// No description provided for @moonPhase.
  ///
  /// In it, this message translates to:
  /// **'Fase lunare'**
  String get moonPhase;

  /// No description provided for @wikiMostRead.
  ///
  /// In it, this message translates to:
  /// **'Le più lette'**
  String get wikiMostRead;

  /// No description provided for @wikiNews.
  ///
  /// In it, this message translates to:
  /// **'Nelle notizie (solo inglese)'**
  String get wikiNews;

  /// No description provided for @wikiPicture.
  ///
  /// In it, this message translates to:
  /// **'Foto del giorno'**
  String get wikiPicture;

  /// No description provided for @countdowns.
  ///
  /// In it, this message translates to:
  /// **'Conti alla rovescia'**
  String get countdowns;

  /// No description provided for @countdownAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi data'**
  String get countdownAdd;

  /// No description provided for @countdownTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa'**
  String get countdownTitle;

  /// No description provided for @bins.
  ///
  /// In it, this message translates to:
  /// **'Rifiuti'**
  String get bins;

  /// No description provided for @binsNote.
  ///
  /// In it, this message translates to:
  /// **'Il giorno di raccolta: l\'edizione del giorno prima ricorda cosa portare fuori la sera.'**
  String get binsNote;

  /// No description provided for @binsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi raccolta'**
  String get binsAdd;

  /// No description provided for @binsLabel.
  ///
  /// In it, this message translates to:
  /// **'Cosa (es. plastica)'**
  String get binsLabel;

  /// No description provided for @rates.
  ///
  /// In it, this message translates to:
  /// **'Cambi'**
  String get rates;

  /// No description provided for @ratesBase.
  ///
  /// In it, this message translates to:
  /// **'Valuta di base'**
  String get ratesBase;

  /// No description provided for @ratesSymbols.
  ///
  /// In it, this message translates to:
  /// **'Valute'**
  String get ratesSymbols;

  /// No description provided for @strikeRegionNational.
  ///
  /// In it, this message translates to:
  /// **'Solo nazionali'**
  String get strikeRegionNational;

  /// No description provided for @customFeeds.
  ///
  /// In it, this message translates to:
  /// **'Feed personali'**
  String get customFeeds;

  /// No description provided for @feedLink.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo del feed RSS'**
  String get feedLink;

  /// No description provided for @feedInvalid.
  ///
  /// In it, this message translates to:
  /// **'L\'indirizzo non risponde con un feed RSS.'**
  String get feedInvalid;

  /// No description provided for @weatherWind.
  ///
  /// In it, this message translates to:
  /// **'Vento e raffiche'**
  String get weatherWind;

  /// No description provided for @weatherHumidity.
  ///
  /// In it, this message translates to:
  /// **'Umidità'**
  String get weatherHumidity;

  /// No description provided for @weatherUv.
  ///
  /// In it, this message translates to:
  /// **'Indice UV'**
  String get weatherUv;

  /// No description provided for @weatherRain.
  ///
  /// In it, this message translates to:
  /// **'Ore di pioggia'**
  String get weatherRain;

  /// No description provided for @fahrenheit.
  ///
  /// In it, this message translates to:
  /// **'Gradi Fahrenheit (vento in mph)'**
  String get fahrenheit;

  /// No description provided for @agendaDetails.
  ///
  /// In it, this message translates to:
  /// **'Luogo e orario di fine'**
  String get agendaDetails;

  /// No description provided for @hideAllDay.
  ///
  /// In it, this message translates to:
  /// **'Nascondi gli eventi di tutto il giorno'**
  String get hideAllDay;

  /// No description provided for @calendarMarks.
  ///
  /// In it, this message translates to:
  /// **'Simboli dei calendari'**
  String get calendarMarks;

  /// No description provided for @calendarMarksNote.
  ///
  /// In it, this message translates to:
  /// **'Un piccolo segno prima degli impegni di ogni calendario, per riconoscerli a colpo d’occhio.'**
  String get calendarMarksNote;

  /// No description provided for @calendarMarksNone.
  ///
  /// In it, this message translates to:
  /// **'Nessun calendario collegato.'**
  String get calendarMarksNone;

  /// No description provided for @newsTitlesOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo i titoli'**
  String get newsTitlesOnly;

  /// No description provided for @newsExclude.
  ///
  /// In it, this message translates to:
  /// **'Parole da evitare'**
  String get newsExclude;

  /// No description provided for @newsPromote.
  ///
  /// In it, this message translates to:
  /// **'Parole in evidenza'**
  String get newsPromote;

  /// No description provided for @newsWordsHint.
  ///
  /// In it, this message translates to:
  /// **'Separate da virgole. Contano nel titolo e nel sommario.'**
  String get newsWordsHint;

  /// No description provided for @paperFull.
  ///
  /// In it, this message translates to:
  /// **'Completo'**
  String get paperFull;

  /// No description provided for @paperShort.
  ///
  /// In it, this message translates to:
  /// **'Corto'**
  String get paperShort;

  /// No description provided for @copiesCount.
  ///
  /// In it, this message translates to:
  /// **'{n, plural, =1{1 copia} other{{n} copie}}'**
  String copiesCount(int n);

  /// No description provided for @textSize.
  ///
  /// In it, this message translates to:
  /// **'Grandezza del testo'**
  String get textSize;

  /// No description provided for @sizeSmall.
  ///
  /// In it, this message translates to:
  /// **'Piccolo'**
  String get sizeSmall;

  /// No description provided for @sizeNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get sizeNormal;

  /// No description provided for @sizeLarge.
  ///
  /// In it, this message translates to:
  /// **'Grande'**
  String get sizeLarge;

  /// No description provided for @sizeLarger.
  ///
  /// In it, this message translates to:
  /// **'Molto grande'**
  String get sizeLarger;

  /// No description provided for @titleFont.
  ///
  /// In it, this message translates to:
  /// **'Carattere dei titoli'**
  String get titleFont;

  /// No description provided for @bodyFont.
  ///
  /// In it, this message translates to:
  /// **'Carattere del testo'**
  String get bodyFont;

  /// No description provided for @fontStyle.
  ///
  /// In it, this message translates to:
  /// **'Come lo stile'**
  String get fontStyle;

  /// No description provided for @fontSerif.
  ///
  /// In it, this message translates to:
  /// **'Serif'**
  String get fontSerif;

  /// No description provided for @fontSans.
  ///
  /// In it, this message translates to:
  /// **'Sans'**
  String get fontSans;

  /// No description provided for @fontCondensed.
  ///
  /// In it, this message translates to:
  /// **'Stretto'**
  String get fontCondensed;

  /// No description provided for @fontDisplay.
  ///
  /// In it, this message translates to:
  /// **'Display'**
  String get fontDisplay;

  /// No description provided for @printDarkness.
  ///
  /// In it, this message translates to:
  /// **'Densità di stampa'**
  String get printDarkness;

  /// No description provided for @darknessLight.
  ///
  /// In it, this message translates to:
  /// **'Chiara'**
  String get darknessLight;

  /// No description provided for @darknessNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get darknessNormal;

  /// No description provided for @darknessDark.
  ///
  /// In it, this message translates to:
  /// **'Scura'**
  String get darknessDark;

  /// No description provided for @darknessDarkest.
  ///
  /// In it, this message translates to:
  /// **'Molto scura'**
  String get darknessDarkest;

  /// No description provided for @motto.
  ///
  /// In it, this message translates to:
  /// **'Motto'**
  String get motto;

  /// No description provided for @mottoHint.
  ///
  /// In it, this message translates to:
  /// **'Una riga sotto la testata, per esempio «Fondato nel 2026». Vuoto per non metterla.'**
  String get mottoHint;

  /// No description provided for @earLeft.
  ///
  /// In it, this message translates to:
  /// **'Orecchio sinistro'**
  String get earLeft;

  /// No description provided for @earRight.
  ///
  /// In it, this message translates to:
  /// **'Orecchio destro'**
  String get earRight;

  /// No description provided for @earWeather.
  ///
  /// In it, this message translates to:
  /// **'Meteo'**
  String get earWeather;

  /// No description provided for @earNumber.
  ///
  /// In it, this message translates to:
  /// **'Numero del giorno'**
  String get earNumber;

  /// No description provided for @earDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get earDate;

  /// No description provided for @earReader.
  ///
  /// In it, this message translates to:
  /// **'Per chi è'**
  String get earReader;

  /// No description provided for @earSun.
  ///
  /// In it, this message translates to:
  /// **'Alba e tramonto'**
  String get earSun;

  /// No description provided for @earNone.
  ///
  /// In it, this message translates to:
  /// **'Niente'**
  String get earNone;

  /// No description provided for @logo.
  ///
  /// In it, this message translates to:
  /// **'Logo'**
  String get logo;

  /// No description provided for @logoStar.
  ///
  /// In it, this message translates to:
  /// **'Stella'**
  String get logoStar;

  /// No description provided for @logoSun.
  ///
  /// In it, this message translates to:
  /// **'Sole'**
  String get logoSun;

  /// No description provided for @logoMoon.
  ///
  /// In it, this message translates to:
  /// **'Luna'**
  String get logoMoon;

  /// No description provided for @logoHeart.
  ///
  /// In it, this message translates to:
  /// **'Cuore'**
  String get logoHeart;

  /// No description provided for @logoDiamond.
  ///
  /// In it, this message translates to:
  /// **'Rombo'**
  String get logoDiamond;

  /// No description provided for @logoPlus.
  ///
  /// In it, this message translates to:
  /// **'Croce'**
  String get logoPlus;

  /// No description provided for @logoRing.
  ///
  /// In it, this message translates to:
  /// **'Anello'**
  String get logoRing;

  /// No description provided for @headlineOrder.
  ///
  /// In it, this message translates to:
  /// **'Priorità del titolo'**
  String get headlineOrder;

  /// No description provided for @headlineOrderNote.
  ///
  /// In it, this message translates to:
  /// **'Il titolo parla della prima cosa dell’elenco che oggi ha qualcosa da dire. Trascina per cambiare l’ordine.'**
  String get headlineOrderNote;

  /// No description provided for @headlineToday.
  ///
  /// In it, this message translates to:
  /// **'Titolo di oggi'**
  String get headlineToday;

  /// No description provided for @headlineTodayHint.
  ///
  /// In it, this message translates to:
  /// **'Solo per oggi; domani torna quello automatico. Vuoto per l’automatico.'**
  String get headlineTodayHint;

  /// No description provided for @automatic.
  ///
  /// In it, this message translates to:
  /// **'Automatico'**
  String get automatic;

  /// No description provided for @topicCountdown.
  ///
  /// In it, this message translates to:
  /// **'Scadenze di oggi'**
  String get topicCountdown;

  /// No description provided for @topicBirthday.
  ///
  /// In it, this message translates to:
  /// **'Compleanni'**
  String get topicBirthday;

  /// No description provided for @topicSevereWeather.
  ///
  /// In it, this message translates to:
  /// **'Maltempo e temperature estreme'**
  String get topicSevereWeather;

  /// No description provided for @topicStrike.
  ///
  /// In it, this message translates to:
  /// **'Scioperi'**
  String get topicStrike;

  /// No description provided for @topicAgenda.
  ///
  /// In it, this message translates to:
  /// **'Impegni'**
  String get topicAgenda;

  /// No description provided for @topicWeather.
  ///
  /// In it, this message translates to:
  /// **'Meteo'**
  String get topicWeather;

  /// No description provided for @updates.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamenti'**
  String get updates;

  /// No description provided for @updateNow.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna ora'**
  String get updateNow;

  /// No description provided for @updateLatest.
  ///
  /// In it, this message translates to:
  /// **'È l’ultima versione.'**
  String get updateLatest;

  /// No description provided for @updateUnknown.
  ///
  /// In it, this message translates to:
  /// **'Non è possibile controllare adesso: serve la connessione.'**
  String get updateUnknown;

  /// No description provided for @updateDownloading.
  ///
  /// In it, this message translates to:
  /// **'Scaricamento…'**
  String get updateDownloading;

  /// No description provided for @updateInstalling.
  ///
  /// In it, this message translates to:
  /// **'Installazione: l’app si riapre da sola.'**
  String get updateInstalling;

  /// No description provided for @updateFailed.
  ///
  /// In it, this message translates to:
  /// **'L’aggiornamento non è riuscito. Si può riprovare, o scaricarlo dalla pagina delle versioni su GitHub.'**
  String get updateFailed;

  /// No description provided for @updateAllowInstalls.
  ///
  /// In it, this message translates to:
  /// **'Per aggiornare, consenti a Chronicles di installare app nella pagina appena aperta, poi premi di nuovo Aggiorna ora.'**
  String get updateAllowInstalls;

  /// No description provided for @updateIphone.
  ///
  /// In it, this message translates to:
  /// **'Su iPhone l’aggiornamento si installa con Xcode o AltStore, come la prima volta.'**
  String get updateIphone;

  /// No description provided for @updateInUse.
  ///
  /// In it, this message translates to:
  /// **'In uso: versione {version}'**
  String updateInUse(String version);

  /// No description provided for @updateAvailable.
  ///
  /// In it, this message translates to:
  /// **'Disponibile la versione {version}'**
  String updateAvailable(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In it, this message translates to:
  /// **'{version}, aggiornata'**
  String updateUpToDate(String version);

  /// No description provided for @gateYes.
  ///
  /// In it, this message translates to:
  /// **'Sì'**
  String get gateYes;

  /// No description provided for @gateNo.
  ///
  /// In it, this message translates to:
  /// **'No, grazie'**
  String get gateNo;

  /// No description provided for @gateNews.
  ///
  /// In it, this message translates to:
  /// **'Vuoi le notizie?'**
  String get gateNews;

  /// No description provided for @gateNewsBody.
  ///
  /// In it, this message translates to:
  /// **'Titoli e prime righe dai giornali che scegli, ogni mattina.'**
  String get gateNewsBody;

  /// No description provided for @gateStrikes.
  ///
  /// In it, this message translates to:
  /// **'Vuoi sapere degli scioperi?'**
  String get gateStrikes;

  /// No description provided for @gateStrikesBody.
  ///
  /// In it, this message translates to:
  /// **'Quelli nazionali e quelli della tua zona, dal calendario del Ministero dei Trasporti.'**
  String get gateStrikesBody;

  /// No description provided for @gateRates.
  ///
  /// In it, this message translates to:
  /// **'Vuoi cambi e borsa?'**
  String get gateRates;

  /// No description provided for @gateRatesBody.
  ///
  /// In it, this message translates to:
  /// **'Il cambio dell’euro e i titoli che segui, con l’andamento dell’ultimo mese.'**
  String get gateRatesBody;

  /// No description provided for @gateGames.
  ///
  /// In it, this message translates to:
  /// **'Vuoi un gioco ogni mattina?'**
  String get gateGames;

  /// No description provided for @gateGamesBody.
  ///
  /// In it, this message translates to:
  /// **'Sudoku, crucipuzzle, labirinto e scacchi, a turno; si gioca sulla carta o sul telefono.'**
  String get gateGamesBody;

  /// No description provided for @gateLayout.
  ///
  /// In it, this message translates to:
  /// **'Vuoi cambiare l’ordine del giornale?'**
  String get gateLayout;

  /// No description provided for @gateLayoutBody.
  ///
  /// In it, this message translates to:
  /// **'Si parte con un ordine pronto: meteo e agenda in alto, giochi in fondo. Si cambia anche dopo, dalle forbici sulla scrivania.'**
  String get gateLayoutBody;

  /// No description provided for @gateLayoutYes.
  ///
  /// In it, this message translates to:
  /// **'Sì, lo sistemo'**
  String get gateLayoutYes;

  /// No description provided for @gateLayoutNo.
  ///
  /// In it, this message translates to:
  /// **'Va bene così'**
  String get gateLayoutNo;

  /// No description provided for @obKickerGames.
  ///
  /// In it, this message translates to:
  /// **'I giochi'**
  String get obKickerGames;

  /// No description provided for @blockQuote.
  ///
  /// In it, this message translates to:
  /// **'Citazione del giorno'**
  String get blockQuote;

  /// No description provided for @detailQuote.
  ///
  /// In it, this message translates to:
  /// **'Da Wikiquote, o la parola inglese del giorno'**
  String get detailQuote;

  /// No description provided for @blockAlmanac.
  ///
  /// In it, this message translates to:
  /// **'Santi e oroscopo'**
  String get blockAlmanac;

  /// No description provided for @detailAlmanac.
  ///
  /// In it, this message translates to:
  /// **'Santi da Wikipedia, oroscopo in inglese'**
  String get detailAlmanac;

  /// No description provided for @blockFuel.
  ///
  /// In it, this message translates to:
  /// **'Carburanti'**
  String get blockFuel;

  /// No description provided for @detailFuel.
  ///
  /// In it, this message translates to:
  /// **'Prezzi medi della regione, dal Ministero'**
  String get detailFuel;

  /// No description provided for @quoteKind.
  ///
  /// In it, this message translates to:
  /// **'Citazione o parola'**
  String get quoteKind;

  /// No description provided for @quoteKindQuote.
  ///
  /// In it, this message translates to:
  /// **'Citazione del giorno'**
  String get quoteKindQuote;

  /// No description provided for @quoteKindWord.
  ///
  /// In it, this message translates to:
  /// **'Parola inglese del giorno'**
  String get quoteKindWord;

  /// No description provided for @saintsSwitch.
  ///
  /// In it, this message translates to:
  /// **'Santi del giorno'**
  String get saintsSwitch;

  /// No description provided for @zodiac.
  ///
  /// In it, this message translates to:
  /// **'Segno per l’oroscopo'**
  String get zodiac;

  /// No description provided for @fuelRegion.
  ///
  /// In it, this message translates to:
  /// **'Regione per i carburanti'**
  String get fuelRegion;

  /// No description provided for @fuelRegionAuto.
  ///
  /// In it, this message translates to:
  /// **'Come gli scioperi'**
  String get fuelRegionAuto;

  /// No description provided for @sAries.
  ///
  /// In it, this message translates to:
  /// **'Ariete'**
  String get sAries;

  /// No description provided for @sTaurus.
  ///
  /// In it, this message translates to:
  /// **'Toro'**
  String get sTaurus;

  /// No description provided for @sGemini.
  ///
  /// In it, this message translates to:
  /// **'Gemelli'**
  String get sGemini;

  /// No description provided for @sCancer.
  ///
  /// In it, this message translates to:
  /// **'Cancro'**
  String get sCancer;

  /// No description provided for @sLeo.
  ///
  /// In it, this message translates to:
  /// **'Leone'**
  String get sLeo;

  /// No description provided for @sVirgo.
  ///
  /// In it, this message translates to:
  /// **'Vergine'**
  String get sVirgo;

  /// No description provided for @sLibra.
  ///
  /// In it, this message translates to:
  /// **'Bilancia'**
  String get sLibra;

  /// No description provided for @sScorpio.
  ///
  /// In it, this message translates to:
  /// **'Scorpione'**
  String get sScorpio;

  /// No description provided for @sSagittarius.
  ///
  /// In it, this message translates to:
  /// **'Sagittario'**
  String get sSagittarius;

  /// No description provided for @sCapricorn.
  ///
  /// In it, this message translates to:
  /// **'Capricorno'**
  String get sCapricorn;

  /// No description provided for @sAquarius.
  ///
  /// In it, this message translates to:
  /// **'Acquario'**
  String get sAquarius;

  /// No description provided for @sPisces.
  ///
  /// In it, this message translates to:
  /// **'Pesci'**
  String get sPisces;

  /// No description provided for @updateLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get updateLater;

  /// No description provided for @gamesPerPaper.
  ///
  /// In it, this message translates to:
  /// **'Giochi nel giornale'**
  String get gamesPerPaper;

  /// No description provided for @difficultyAll.
  ///
  /// In it, this message translates to:
  /// **'Difficoltà di tutti i giochi'**
  String get difficultyAll;

  /// No description provided for @yesterdaySolution.
  ///
  /// In it, this message translates to:
  /// **'Soluzione di ieri'**
  String get yesterdaySolution;

  /// No description provided for @printIt.
  ///
  /// In it, this message translates to:
  /// **'Stampala'**
  String get printIt;

  /// No description provided for @hideIt.
  ///
  /// In it, this message translates to:
  /// **'Non stamparla'**
  String get hideIt;

  /// No description provided for @nonogramPlayHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca una casella: piena, poi crocetta, poi vuota.'**
  String get nonogramPlayHint;

  /// No description provided for @stocksIndices.
  ///
  /// In it, this message translates to:
  /// **'Indici'**
  String get stocksIndices;

  /// No description provided for @stocksCrypto.
  ///
  /// In it, this message translates to:
  /// **'Criptovalute'**
  String get stocksCrypto;

  /// No description provided for @stocksCommodities.
  ///
  /// In it, this message translates to:
  /// **'Materie prime'**
  String get stocksCommodities;

  /// No description provided for @none.
  ///
  /// In it, this message translates to:
  /// **'Nessuno'**
  String get none;

  /// No description provided for @dayHeadline.
  ///
  /// In it, this message translates to:
  /// **'Titolo del giorno'**
  String get dayHeadline;

  /// No description provided for @noteLines.
  ///
  /// In it, this message translates to:
  /// **'Righe per le note a mano'**
  String get noteLines;

  /// No description provided for @blockNotes.
  ///
  /// In it, this message translates to:
  /// **'Note a mano'**
  String get blockNotes;

  /// No description provided for @detailNotes.
  ///
  /// In it, this message translates to:
  /// **'Righe vuote da scrivere a penna'**
  String get detailNotes;

  /// No description provided for @paperPreparing.
  ///
  /// In it, this message translates to:
  /// **'Il giornale è in tipografia…'**
  String get paperPreparing;

  /// No description provided for @paperArrived.
  ///
  /// In it, this message translates to:
  /// **'Il giornale di oggi è arrivato.'**
  String get paperArrived;

  /// No description provided for @printFailedShort.
  ///
  /// In it, this message translates to:
  /// **'La stampa non è riuscita. Controlla la stampante.'**
  String get printFailedShort;

  /// No description provided for @printStoppedShort.
  ///
  /// In it, this message translates to:
  /// **'Stampa interrotta.'**
  String get printStoppedShort;

  /// No description provided for @retryPrint.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get retryPrint;

  /// No description provided for @printThePaper.
  ///
  /// In it, this message translates to:
  /// **'Stampa il giornale'**
  String get printThePaper;

  /// No description provided for @printedCaption.
  ///
  /// In it, this message translates to:
  /// **'stampati'**
  String get printedCaption;

  /// No description provided for @printingCaption.
  ///
  /// In it, this message translates to:
  /// **'di {total} · la carta sta uscendo'**
  String printingCaption(String total);

  /// No description provided for @enjoyReading.
  ///
  /// In it, this message translates to:
  /// **'Buona lettura.'**
  String get enjoyReading;

  /// No description provided for @putThePhoneDown.
  ///
  /// In it, this message translates to:
  /// **'Il giornale è sulla carta.\nIl telefono può riposare.'**
  String get putThePhoneDown;

  /// No description provided for @obKickerWelcome.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto'**
  String get obKickerWelcome;

  /// No description provided for @obKickerMasthead.
  ///
  /// In it, this message translates to:
  /// **'La testata'**
  String get obKickerMasthead;

  /// No description provided for @obKickerAgenda.
  ///
  /// In it, this message translates to:
  /// **'L\'agenda'**
  String get obKickerAgenda;

  /// No description provided for @obKickerAccounts.
  ///
  /// In it, this message translates to:
  /// **'Gli account'**
  String get obKickerAccounts;

  /// No description provided for @obKickerWeather.
  ///
  /// In it, this message translates to:
  /// **'Il meteo'**
  String get obKickerWeather;

  /// No description provided for @obKickerPrinter.
  ///
  /// In it, this message translates to:
  /// **'La stampante'**
  String get obKickerPrinter;

  /// No description provided for @obKickerReady.
  ///
  /// In it, this message translates to:
  /// **'Pronti'**
  String get obKickerReady;

  /// No description provided for @settingsDeskHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca un oggetto sulla scrivania.'**
  String get settingsDeskHint;

  /// No description provided for @receiptStyle.
  ///
  /// In it, this message translates to:
  /// **'Stile dello scontrino'**
  String get receiptStyle;

  /// No description provided for @styleNewspaper.
  ///
  /// In it, this message translates to:
  /// **'Quotidiano'**
  String get styleNewspaper;

  /// No description provided for @styleScientific.
  ///
  /// In it, this message translates to:
  /// **'Paper scientifico'**
  String get styleScientific;

  /// No description provided for @styleMinimal.
  ///
  /// In it, this message translates to:
  /// **'Base'**
  String get styleMinimal;

  /// No description provided for @madeWithLove.
  ///
  /// In it, this message translates to:
  /// **'Fatto con amore da Simone Corbo'**
  String get madeWithLove;

  /// No description provided for @versionLabel.
  ///
  /// In it, this message translates to:
  /// **'versione'**
  String get versionLabel;

  /// No description provided for @styleTabloid.
  ///
  /// In it, this message translates to:
  /// **'Tabloid'**
  String get styleTabloid;

  /// No description provided for @customTemplate.
  ///
  /// In it, this message translates to:
  /// **'Crea il tuo template'**
  String get customTemplate;

  /// No description provided for @gameInEdition.
  ///
  /// In it, this message translates to:
  /// **'Gioco nell\'edizione'**
  String get gameInEdition;

  /// No description provided for @gameRotate.
  ///
  /// In it, this message translates to:
  /// **'A rotazione'**
  String get gameRotate;

  /// No description provided for @blockRiddle.
  ///
  /// In it, this message translates to:
  /// **'Enigma del giorno'**
  String get blockRiddle;

  /// No description provided for @detailRiddle.
  ///
  /// In it, this message translates to:
  /// **'Uguale per tutti, risposta domani'**
  String get detailRiddle;

  /// No description provided for @sudokuDifficulty.
  ///
  /// In it, this message translates to:
  /// **'Difficoltà del sudoku'**
  String get sudokuDifficulty;

  /// No description provided for @levelEasy.
  ///
  /// In it, this message translates to:
  /// **'Facile'**
  String get levelEasy;

  /// No description provided for @levelMedium.
  ///
  /// In it, this message translates to:
  /// **'Media'**
  String get levelMedium;

  /// No description provided for @levelHard.
  ///
  /// In it, this message translates to:
  /// **'Difficile'**
  String get levelHard;

  /// No description provided for @coverLabel.
  ///
  /// In it, this message translates to:
  /// **'Copertina'**
  String get coverLabel;

  /// No description provided for @coverSky.
  ///
  /// In it, this message translates to:
  /// **'Meteo a puntini'**
  String get coverSky;

  /// No description provided for @coverCommons.
  ///
  /// In it, this message translates to:
  /// **'Foto del giorno'**
  String get coverCommons;

  /// No description provided for @coverPainting.
  ///
  /// In it, this message translates to:
  /// **'Un quadro'**
  String get coverPainting;

  /// No description provided for @coverNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuna'**
  String get coverNone;

  /// No description provided for @coverNote.
  ///
  /// In it, this message translates to:
  /// **'Sotto il titolo del giorno. La foto viene da Wikimedia Commons, i quadri dall\'Art Institute of Chicago (pubblico dominio).'**
  String get coverNote;

  /// No description provided for @obCoverTitle.
  ///
  /// In it, this message translates to:
  /// **'Che cosa in copertina?'**
  String get obCoverTitle;

  /// No description provided for @obCoverBody.
  ///
  /// In it, this message translates to:
  /// **'Sotto il titolo del giorno: il meteo disegnato a puntini, la foto del giorno o un quadro. Si cambia quando vuoi.'**
  String get obCoverBody;

  /// No description provided for @templateNoteNewspaper.
  ///
  /// In it, this message translates to:
  /// **'Testata gotica con le orecchie, titolo centrato, copertina.'**
  String get templateNoteNewspaper;

  /// No description provided for @templateNotePaper.
  ///
  /// In it, this message translates to:
  /// **'Come un articolo: titolo, abstract, figura e sezioni numerate.'**
  String get templateNotePaper;

  /// No description provided for @templateNoteTabloid.
  ///
  /// In it, this message translates to:
  /// **'Testata in negativo, titoli urlati, barre nere.'**
  String get templateNoteTabloid;

  /// No description provided for @templateNoteBasic.
  ///
  /// In it, this message translates to:
  /// **'Solo testo, pulito.'**
  String get templateNoteBasic;

  /// No description provided for @changeTemplate.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get changeTemplate;

  /// No description provided for @riddleTomorrow.
  ///
  /// In it, this message translates to:
  /// **'La risposta, domani sulla carta.'**
  String get riddleTomorrow;

  /// No description provided for @gamesRotationHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca un gioco per metterlo o toglierlo dalla rotazione.'**
  String get gamesRotationHint;

  /// No description provided for @gamesFixedHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca un gioco per stamparlo ogni giorno.'**
  String get gamesFixedHint;

  /// No description provided for @reorderBlocks.
  ///
  /// In it, this message translates to:
  /// **'Ordina e scegli i blocchi'**
  String get reorderBlocks;

  /// No description provided for @blockCuriosities.
  ///
  /// In it, this message translates to:
  /// **'Lo sapevi che…'**
  String get blockCuriosities;

  /// No description provided for @detailCuriosities.
  ///
  /// In it, this message translates to:
  /// **'Curiosità da Wikipedia, in inglese'**
  String get detailCuriosities;

  /// No description provided for @riddleSourceLabel.
  ///
  /// In it, this message translates to:
  /// **'Enigmi'**
  String get riddleSourceLabel;

  /// No description provided for @riddleSourceMixed.
  ///
  /// In it, this message translates to:
  /// **'Misti'**
  String get riddleSourceMixed;

  /// No description provided for @riddleSourceRiddles.
  ///
  /// In it, this message translates to:
  /// **'Indovinelli'**
  String get riddleSourceRiddles;

  /// No description provided for @riddleSourceQuiz.
  ///
  /// In it, this message translates to:
  /// **'Quiz (inglese)'**
  String get riddleSourceQuiz;

  /// No description provided for @obKickerNews.
  ///
  /// In it, this message translates to:
  /// **'Le notizie'**
  String get obKickerNews;

  /// No description provided for @obNewsTitle.
  ///
  /// In it, this message translates to:
  /// **'Da quali giornali?'**
  String get obNewsTitle;

  /// No description provided for @obNewsBody.
  ///
  /// In it, this message translates to:
  /// **'Titoli e prime righe dai feed pubblici delle testate, così come sono pubblicati. Altre fonti si aggiungono dalle impostazioni.'**
  String get obNewsBody;

  /// No description provided for @obKickerStrikes.
  ///
  /// In it, this message translates to:
  /// **'Gli scioperi'**
  String get obKickerStrikes;

  /// No description provided for @obStrikesTitle.
  ///
  /// In it, this message translates to:
  /// **'Scioperi in arrivo'**
  String get obStrikesTitle;

  /// No description provided for @obStrikesBody.
  ///
  /// In it, this message translates to:
  /// **'Dal calendario del Ministero dei Trasporti: quelli nazionali e quelli della zona scelta. La zona è proposta dalla città del meteo.'**
  String get obStrikesBody;

  /// No description provided for @obKickerRates.
  ///
  /// In it, this message translates to:
  /// **'I mercati'**
  String get obKickerRates;

  /// No description provided for @obRatesTitle.
  ///
  /// In it, this message translates to:
  /// **'Cambi e borsa'**
  String get obRatesTitle;

  /// No description provided for @obRatesBody.
  ///
  /// In it, this message translates to:
  /// **'Tassi di riferimento della Banca Centrale Europea e le chiusure dei titoli scelti, con l\'andamento dell\'ultimo mese.'**
  String get obRatesBody;

  /// No description provided for @strikesInEdition.
  ///
  /// In it, this message translates to:
  /// **'Scioperi nell\'edizione'**
  String get strikesInEdition;

  /// No description provided for @ratesInEdition.
  ///
  /// In it, this message translates to:
  /// **'Cambi nell\'edizione'**
  String get ratesInEdition;

  /// No description provided for @strikes.
  ///
  /// In it, this message translates to:
  /// **'Scioperi'**
  String get strikes;

  /// No description provided for @region.
  ///
  /// In it, this message translates to:
  /// **'Regione'**
  String get region;

  /// No description provided for @province.
  ///
  /// In it, this message translates to:
  /// **'Provincia'**
  String get province;

  /// No description provided for @wholeRegion.
  ///
  /// In it, this message translates to:
  /// **'Tutta la regione'**
  String get wholeRegion;

  /// No description provided for @strikesChosen.
  ///
  /// In it, this message translates to:
  /// **'Zone scelte'**
  String get strikesChosen;

  /// No description provided for @blockStocks.
  ///
  /// In it, this message translates to:
  /// **'Borsa'**
  String get blockStocks;

  /// No description provided for @detailStocks.
  ///
  /// In it, this message translates to:
  /// **'Chiusure dei titoli scelti, con il mese in una riga'**
  String get detailStocks;

  /// No description provided for @stocksChosen.
  ///
  /// In it, this message translates to:
  /// **'I tuoi titoli'**
  String get stocksChosen;

  /// No description provided for @stocksSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca un titolo (Enel, Apple, ETF…)'**
  String get stocksSearch;

  /// No description provided for @stocksInEdition.
  ///
  /// In it, this message translates to:
  /// **'Borsa nell\'edizione'**
  String get stocksInEdition;

  /// No description provided for @stocksNote.
  ///
  /// In it, this message translates to:
  /// **'Ultima chiusura, variazione sul giorno prima e andamento dell\'ultimo mese. Dati Yahoo Finance: viene inviato solo il simbolo del titolo.'**
  String get stocksNote;

  /// No description provided for @ratesNote.
  ///
  /// In it, this message translates to:
  /// **'Tassi di riferimento della Banca Centrale Europea, aggiornati ogni giorno lavorativo.'**
  String get ratesNote;

  /// No description provided for @deskEdition.
  ///
  /// In it, this message translates to:
  /// **'Edizione'**
  String get deskEdition;

  /// No description provided for @deskPrinter.
  ///
  /// In it, this message translates to:
  /// **'Stampante'**
  String get deskPrinter;

  /// No description provided for @deskWeather.
  ///
  /// In it, this message translates to:
  /// **'Meteo'**
  String get deskWeather;

  /// No description provided for @deskAgenda.
  ///
  /// In it, this message translates to:
  /// **'Agenda'**
  String get deskAgenda;

  /// No description provided for @deskNews.
  ///
  /// In it, this message translates to:
  /// **'Notizie'**
  String get deskNews;

  /// No description provided for @deskNotebook.
  ///
  /// In it, this message translates to:
  /// **'Taccuino'**
  String get deskNotebook;

  /// No description provided for @deskStrikes.
  ///
  /// In it, this message translates to:
  /// **'Scioperi'**
  String get deskStrikes;

  /// No description provided for @deskMarkets.
  ///
  /// In it, this message translates to:
  /// **'Mercati'**
  String get deskMarkets;

  /// No description provided for @deskAccounts.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get deskAccounts;

  /// No description provided for @deskApp.
  ///
  /// In it, this message translates to:
  /// **'App'**
  String get deskApp;

  /// No description provided for @mailImportant.
  ///
  /// In it, this message translates to:
  /// **'Mail importanti'**
  String get mailImportant;

  /// No description provided for @mailRulesNote.
  ///
  /// In it, this message translates to:
  /// **'Si stampano le mail non lette che rispettano almeno una regola. Il numero in alto conta tutta la posta in arrivo.'**
  String get mailRulesNote;

  /// No description provided for @mailMarked.
  ///
  /// In it, this message translates to:
  /// **'Segnate da Gmail o Outlook'**
  String get mailMarked;

  /// No description provided for @mailFlagged.
  ///
  /// In it, this message translates to:
  /// **'Con stella o bandierina'**
  String get mailFlagged;

  /// No description provided for @mailHighPriority.
  ///
  /// In it, this message translates to:
  /// **'Alta priorità'**
  String get mailHighPriority;

  /// No description provided for @mailSenders.
  ///
  /// In it, this message translates to:
  /// **'Mittenti scelti'**
  String get mailSenders;

  /// No description provided for @mailSubjects.
  ///
  /// In it, this message translates to:
  /// **'Stampa anche l\'oggetto'**
  String get mailSubjects;

  /// No description provided for @deskLayout.
  ///
  /// In it, this message translates to:
  /// **'Impaginazione'**
  String get deskLayout;

  /// No description provided for @deskMasthead.
  ///
  /// In it, this message translates to:
  /// **'Testata'**
  String get deskMasthead;

  /// No description provided for @deskLight.
  ///
  /// In it, this message translates to:
  /// **'Luce'**
  String get deskLight;

  /// No description provided for @themeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get themeDark;

  /// No description provided for @layoutNote.
  ///
  /// In it, this message translates to:
  /// **'Trascina un ritaglio per spostarlo, spegnilo per toglierlo dal giornale. L\'ordine vale per la carta e per lo schermo.'**
  String get layoutNote;

  /// No description provided for @themeAuto.
  ///
  /// In it, this message translates to:
  /// **'auto'**
  String get themeAuto;

  /// No description provided for @whichPrinter.
  ///
  /// In it, this message translates to:
  /// **'Su quale stampante?'**
  String get whichPrinter;

  /// No description provided for @kindReceipt.
  ///
  /// In it, this message translates to:
  /// **'Stampante per scontrini'**
  String get kindReceipt;

  /// No description provided for @kindPocket.
  ///
  /// In it, this message translates to:
  /// **'Stampante portatile'**
  String get kindPocket;

  /// No description provided for @kindLabel.
  ///
  /// In it, this message translates to:
  /// **'Stampante di etichette'**
  String get kindLabel;

  /// No description provided for @kindOffice.
  ///
  /// In it, this message translates to:
  /// **'Stampante da ufficio'**
  String get kindOffice;

  /// No description provided for @kindPdf.
  ///
  /// In it, this message translates to:
  /// **'File PDF'**
  String get kindPdf;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @pdfSaved.
  ///
  /// In it, this message translates to:
  /// **'Il giornale è pronto da salvare o condividere.'**
  String get pdfSaved;

  /// No description provided for @pagesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 pagina} other{{count} pagine}}'**
  String pagesCount(num count);

  /// No description provided for @otherPrinters.
  ///
  /// In it, this message translates to:
  /// **'Altre stampanti'**
  String get otherPrinters;

  /// No description provided for @addOfficePrinter.
  ///
  /// In it, this message translates to:
  /// **'Stampante da ufficio'**
  String get addOfficePrinter;

  /// No description provided for @addOfficeNote.
  ///
  /// In it, this message translates to:
  /// **'Il giornale esce in A4, a colonne. Si sceglie una volta, poi si stampa senza finestre.'**
  String get addOfficeNote;

  /// No description provided for @addOfficeAndroid.
  ///
  /// In it, this message translates to:
  /// **'Su Android il sistema mostra la sua schermata di stampa ogni volta.'**
  String get addOfficeAndroid;

  /// No description provided for @addPdf.
  ///
  /// In it, this message translates to:
  /// **'File PDF'**
  String get addPdf;

  /// No description provided for @addPdfNote.
  ///
  /// In it, this message translates to:
  /// **'Il giornale in A4, da salvare o condividere.'**
  String get addPdfNote;

  /// No description provided for @printerModelKnown.
  ///
  /// In it, this message translates to:
  /// **'Modello riconosciuto: {model}, carta da {mm} mm'**
  String printerModelKnown(String model, int mm);

  /// No description provided for @printerKind.
  ///
  /// In it, this message translates to:
  /// **'Che stampante è'**
  String get printerKind;

  /// No description provided for @noSystemPrinters.
  ///
  /// In it, this message translates to:
  /// **'Nessuna stampante installata sul sistema.'**
  String get noSystemPrinters;

  /// No description provided for @gamesIntro.
  ///
  /// In it, this message translates to:
  /// **'Giochi nuovi ogni giorno. Si risolvono sulla carta o qui, come sulla carta.'**
  String get gamesIntro;

  /// No description provided for @inThePaper.
  ///
  /// In it, this message translates to:
  /// **'Nel giornale'**
  String get inThePaper;

  /// No description provided for @todayInThePaper.
  ///
  /// In it, this message translates to:
  /// **'Oggi sul giornale'**
  String get todayInThePaper;

  /// No description provided for @options.
  ///
  /// In it, this message translates to:
  /// **'Opzioni'**
  String get options;

  /// No description provided for @solved.
  ///
  /// In it, this message translates to:
  /// **'Risolto.'**
  String get solved;

  /// No description provided for @restart.
  ///
  /// In it, this message translates to:
  /// **'Ricomincia'**
  String get restart;

  /// No description provided for @check.
  ///
  /// In it, this message translates to:
  /// **'Controlla'**
  String get check;

  /// No description provided for @allCorrect.
  ///
  /// In it, this message translates to:
  /// **'Finora tutto giusto.'**
  String get allCorrect;

  /// No description provided for @mistakesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un numero sbagliato, segnato in rosso.} other{{count} numeri sbagliati, segnati in rosso.}}'**
  String mistakesCount(num count);

  /// No description provided for @wordsFound.
  ///
  /// In it, this message translates to:
  /// **'{found} parole su {total}'**
  String wordsFound(Object found, Object total);

  /// No description provided for @wordSearchPlayHint.
  ///
  /// In it, this message translates to:
  /// **'Trascina il dito sopra una parola, dalla prima all\'ultima lettera.'**
  String get wordSearchPlayHint;

  /// No description provided for @mazePlayHint.
  ///
  /// In it, this message translates to:
  /// **'Traccia la strada con il dito, dall\'ingresso in alto all\'uscita in basso.'**
  String get mazePlayHint;

  /// No description provided for @chessYourMove.
  ///
  /// In it, this message translates to:
  /// **'Tocca un pezzo bianco, poi la casa dove va.'**
  String get chessYourMove;

  /// No description provided for @chessWrong.
  ///
  /// In it, this message translates to:
  /// **'Non è questa. Riprova.'**
  String get chessWrong;

  /// No description provided for @chessReply.
  ///
  /// In it, this message translates to:
  /// **'Il nero risponde. Ora il matto.'**
  String get chessReply;

  /// No description provided for @riddleReveal.
  ///
  /// In it, this message translates to:
  /// **'Mostra la risposta'**
  String get riddleReveal;

  /// No description provided for @optTheme.
  ///
  /// In it, this message translates to:
  /// **'Tema'**
  String get optTheme;

  /// No description provided for @optRandom.
  ///
  /// In it, this message translates to:
  /// **'Del giorno'**
  String get optRandom;

  /// No description provided for @optGrid.
  ///
  /// In it, this message translates to:
  /// **'Griglia'**
  String get optGrid;

  /// No description provided for @optWords.
  ///
  /// In it, this message translates to:
  /// **'Parole'**
  String get optWords;

  /// No description provided for @optDirections.
  ///
  /// In it, this message translates to:
  /// **'Direzioni'**
  String get optDirections;

  /// No description provided for @dirSimple.
  ///
  /// In it, this message translates to:
  /// **'→ e ↓'**
  String get dirSimple;

  /// No description provided for @dirForward.
  ///
  /// In it, this message translates to:
  /// **'Anche in diagonale'**
  String get dirForward;

  /// No description provided for @dirAll.
  ///
  /// In it, this message translates to:
  /// **'Anche al contrario'**
  String get dirAll;

  /// No description provided for @optSize.
  ///
  /// In it, this message translates to:
  /// **'Dimensione'**
  String get optSize;

  /// No description provided for @sizeMedium.
  ///
  /// In it, this message translates to:
  /// **'Medio'**
  String get sizeMedium;

  /// No description provided for @optProblem.
  ///
  /// In it, this message translates to:
  /// **'Problema'**
  String get optProblem;

  /// No description provided for @mateIn1.
  ///
  /// In it, this message translates to:
  /// **'Matto in 1'**
  String get mateIn1;

  /// No description provided for @mateIn2.
  ///
  /// In it, this message translates to:
  /// **'Matto in 2'**
  String get mateIn2;

  /// No description provided for @whoGetsIt.
  ///
  /// In it, this message translates to:
  /// **'Per chi'**
  String get whoGetsIt;

  /// No description provided for @sharedNote.
  ///
  /// In it, this message translates to:
  /// **'Uguale per tutti: lo stesso gioco a chi usa Chronicles lo stesso giorno, per confrontarsi.'**
  String get sharedNote;

  /// No description provided for @gamePhotoCheck.
  ///
  /// In it, this message translates to:
  /// **'Correzione con la foto'**
  String get gamePhotoCheck;

  /// No description provided for @obLayoutTitle.
  ///
  /// In it, this message translates to:
  /// **'L\'ordine del giornale'**
  String get obLayoutTitle;

  /// No description provided for @obLayoutBody.
  ///
  /// In it, this message translates to:
  /// **'Dall\'alto in basso, come si legge. Trascina un ritaglio per spostarlo, spegnilo se non serve. Si cambia poi dalle forbici sulla scrivania.'**
  String get obLayoutBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
