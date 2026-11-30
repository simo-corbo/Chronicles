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

  /// No description provided for @editionReady.
  ///
  /// In it, this message translates to:
  /// **'L\'edizione del mattino è pronta per la stampa.'**
  String get editionReady;

  /// No description provided for @printEdition.
  ///
  /// In it, this message translates to:
  /// **'Stampa l\'edizione'**
  String get printEdition;

  /// No description provided for @editEdition.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get editEdition;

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

  /// No description provided for @addBlock.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi blocco'**
  String get addBlock;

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
  /// **'Scacchi · matto in due'**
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

  /// No description provided for @stopPrint.
  ///
  /// In it, this message translates to:
  /// **'Ferma la stampa'**
  String get stopPrint;

  /// No description provided for @printAgain.
  ///
  /// In it, this message translates to:
  /// **'Stampa di nuovo'**
  String get printAgain;

  /// No description provided for @noPrinter.
  ///
  /// In it, this message translates to:
  /// **'Nessuna stampante'**
  String get noPrinter;

  /// No description provided for @addPrinter.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi stampante'**
  String get addPrinter;

  /// No description provided for @preparing.
  ///
  /// In it, this message translates to:
  /// **'Impaginazione in corso…'**
  String get preparing;

  /// No description provided for @mm.
  ///
  /// In it, this message translates to:
  /// **'{mm} mm'**
  String mm(int mm);

  /// No description provided for @progressMm.
  ///
  /// In it, this message translates to:
  /// **'{done} di {total} mm'**
  String progressMm(int done, int total);

  /// No description provided for @reducedTo.
  ///
  /// In it, this message translates to:
  /// **'Ridotta per stare in {max} mm'**
  String reducedTo(int max);

  /// No description provided for @tooLong.
  ///
  /// In it, this message translates to:
  /// **'Anche la versione più corta supera {max} mm'**
  String tooLong(int max);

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

  /// No description provided for @quickPrint.
  ///
  /// In it, this message translates to:
  /// **'Stampa al volo'**
  String get quickPrint;

  /// No description provided for @render3d.
  ///
  /// In it, this message translates to:
  /// **'Render 3D'**
  String get render3d;

  /// No description provided for @printerCaption.
  ///
  /// In it, this message translates to:
  /// **'{name}: carta da {mm} mm.'**
  String printerCaption(String name, int mm);

  /// No description provided for @datelineNumber.
  ///
  /// In it, this message translates to:
  /// **'Anno {year} · N. {number}'**
  String datelineNumber(String year, int number);

  /// No description provided for @datelineEdition.
  ///
  /// In it, this message translates to:
  /// **'Ed. del mattino'**
  String get datelineEdition;

  /// No description provided for @datelinePaper.
  ///
  /// In it, this message translates to:
  /// **'{cm} cm di carta'**
  String datelinePaper(int cm);

  /// No description provided for @blocksCount.
  ///
  /// In it, this message translates to:
  /// **'{n} blocchi'**
  String blocksCount(int n);

  /// No description provided for @briefNote.
  ///
  /// In it, this message translates to:
  /// **'Testo, liste, citazioni'**
  String get briefNote;

  /// No description provided for @briefPhoto.
  ///
  /// In it, this message translates to:
  /// **'Retinata o adesivo'**
  String get briefPhoto;

  /// No description provided for @briefGame.
  ///
  /// In it, this message translates to:
  /// **'Sudoku, scacchi e altri'**
  String get briefGame;

  /// No description provided for @briefQr.
  ///
  /// In it, this message translates to:
  /// **'Wi-Fi, link, biglietti'**
  String get briefQr;

  /// No description provided for @game.
  ///
  /// In it, this message translates to:
  /// **'Gioco'**
  String get game;

  /// No description provided for @printingKicker.
  ///
  /// In it, this message translates to:
  /// **'In stampa'**
  String get printingKicker;

  /// No description provided for @preparingKicker.
  ///
  /// In it, this message translates to:
  /// **'Impaginazione'**
  String get preparingKicker;

  /// No description provided for @preparingTitle.
  ///
  /// In it, this message translates to:
  /// **'Si prepara.'**
  String get preparingTitle;

  /// No description provided for @doneKicker.
  ///
  /// In it, this message translates to:
  /// **'Stampata'**
  String get doneKicker;

  /// No description provided for @stoppedKicker.
  ///
  /// In it, this message translates to:
  /// **'Fermata'**
  String get stoppedKicker;

  /// No description provided for @failedKicker.
  ///
  /// In it, this message translates to:
  /// **'Non riuscita'**
  String get failedKicker;

  /// No description provided for @aboutSeconds.
  ///
  /// In it, this message translates to:
  /// **'circa {s} s'**
  String aboutSeconds(int s);

  /// No description provided for @ofMm.
  ///
  /// In it, this message translates to:
  /// **'di {total} mm'**
  String ofMm(int total);

  /// No description provided for @keepOpen.
  ///
  /// In it, this message translates to:
  /// **'non chiudere l\'app finché la carta non si ferma'**
  String get keepOpen;

  /// No description provided for @tearHint.
  ///
  /// In it, this message translates to:
  /// **'Si può strappare la carta.'**
  String get tearHint;

  /// No description provided for @backToToday.
  ///
  /// In it, this message translates to:
  /// **'Torna a Oggi'**
  String get backToToday;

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

  /// No description provided for @gameWordSearchShort.
  ///
  /// In it, this message translates to:
  /// **'Parole nascoste'**
  String get gameWordSearchShort;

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

  /// No description provided for @morningEdition.
  ///
  /// In it, this message translates to:
  /// **'Edizione del mattino'**
  String get morningEdition;

  /// No description provided for @chipEvents.
  ///
  /// In it, this message translates to:
  /// **'{n, plural, =0{Nessun impegno} =1{1 impegno} other{{n} impegni}}'**
  String chipEvents(int n);

  /// No description provided for @chipNews.
  ///
  /// In it, this message translates to:
  /// **'{n} notizie'**
  String chipNews(int n);

  /// No description provided for @chipReminders.
  ///
  /// In it, this message translates to:
  /// **'{n} promemoria'**
  String chipReminders(int n);

  /// No description provided for @editEditionLink.
  ///
  /// In it, this message translates to:
  /// **'Modifica edizione'**
  String get editEditionLink;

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

  /// No description provided for @tabSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get tabSettings;

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @settingsEdition.
  ///
  /// In it, this message translates to:
  /// **'Edizione'**
  String get settingsEdition;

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

  /// No description provided for @outlets.
  ///
  /// In it, this message translates to:
  /// **'Testate'**
  String get outlets;

  /// No description provided for @perSection.
  ///
  /// In it, this message translates to:
  /// **'Notizie per sezione'**
  String get perSection;

  /// No description provided for @settingsAgenda.
  ///
  /// In it, this message translates to:
  /// **'Agenda e promemoria'**
  String get settingsAgenda;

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

  /// No description provided for @settingsWikipedia.
  ///
  /// In it, this message translates to:
  /// **'Wikipedia'**
  String get settingsWikipedia;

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

  /// No description provided for @settingsAccounts.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get settingsAccounts;

  /// No description provided for @settingsPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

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

  /// No description provided for @version.
  ///
  /// In it, this message translates to:
  /// **'Versione'**
  String get version;

  /// No description provided for @commaSeparated.
  ///
  /// In it, this message translates to:
  /// **'Separati da virgola'**
  String get commaSeparated;

  /// No description provided for @sectionTitle.
  ///
  /// In it, this message translates to:
  /// **'Sezione'**
  String get sectionTitle;

  /// No description provided for @swipeToOpen.
  ///
  /// In it, this message translates to:
  /// **'Scorri per aprire il giornale'**
  String get swipeToOpen;

  /// No description provided for @swipeToClose.
  ///
  /// In it, this message translates to:
  /// **'Scorri per richiuderlo'**
  String get swipeToClose;

  /// No description provided for @printThisEdition.
  ///
  /// In it, this message translates to:
  /// **'Stampa questa edizione'**
  String get printThisEdition;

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

  /// No description provided for @foldBack.
  ///
  /// In it, this message translates to:
  /// **'Richiudi'**
  String get foldBack;

  /// No description provided for @printLength.
  ///
  /// In it, this message translates to:
  /// **'Stampa · {cm} cm'**
  String printLength(String cm);

  /// No description provided for @dekToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get dekToday;

  /// No description provided for @dekAnd.
  ///
  /// In it, this message translates to:
  /// **'e'**
  String get dekAnd;

  /// No description provided for @dekWeather.
  ///
  /// In it, this message translates to:
  /// **'{t}° e {desc} a {place}'**
  String dekWeather(int t, String desc, String place);

  /// No description provided for @dekGame.
  ///
  /// In it, this message translates to:
  /// **'il sudoku'**
  String get dekGame;

  /// No description provided for @dekLoading.
  ///
  /// In it, this message translates to:
  /// **'L\'edizione di oggi si sta preparando…'**
  String get dekLoading;

  /// No description provided for @obWelcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Il giornale del mattino, solo per te.'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni mattina un\'edizione su misura (meteo, agenda, notizie, un gioco) esce dalla stampante termica. Si legge sulla carta, il telefono resta in tasca.'**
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
  /// **'Una stampante termica da 58 o 80 mm, via Bluetooth o in rete. Si può collegare anche dopo, dalle impostazioni.'**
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

  /// No description provided for @obStep.
  ///
  /// In it, this message translates to:
  /// **'{n} di {total}'**
  String obStep(int n, int total);

  /// No description provided for @redoSetup.
  ///
  /// In it, this message translates to:
  /// **'Rifai la configurazione iniziale'**
  String get redoSetup;

  /// No description provided for @settingsApp.
  ///
  /// In it, this message translates to:
  /// **'App'**
  String get settingsApp;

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

  /// No description provided for @settingsMore.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get settingsMore;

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

  /// No description provided for @strikeRegion.
  ///
  /// In it, this message translates to:
  /// **'Regione per gli scioperi'**
  String get strikeRegion;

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

  /// No description provided for @feedAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi feed'**
  String get feedAdd;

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
  /// **'Il giornale si sta preparando…'**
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

  /// No description provided for @browseFirst.
  ///
  /// In it, this message translates to:
  /// **'sfoglia prima'**
  String get browseFirst;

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

  /// No description provided for @strikeProvince.
  ///
  /// In it, this message translates to:
  /// **'Provincia per gli scioperi'**
  String get strikeProvince;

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

  /// No description provided for @stocksPopular.
  ///
  /// In it, this message translates to:
  /// **'Indici e materie prime'**
  String get stocksPopular;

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
