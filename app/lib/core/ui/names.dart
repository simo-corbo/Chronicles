import '../../l10n/app_localizations.dart';

/// Localised names for ids that live in pure-Dart packages (which know no languages).
extension Names on AppLocalizations {
  String blockName(String id) => switch (id) {
        'masthead' => blockMasthead,
        'weather' => blockWeather,
        'agenda' => blockAgenda,
        'reminders' => blockReminders,
        'birthdays' => blockBirthdays,
        'tomorrow' => blockTomorrow,
        'discord' => blockDiscord,
        'news' => blockNews,
        'wikipedia' => blockWikipedia,
        'game' => blockGame,
        'mail' => blockMail,
        'countdowns' => blockCountdowns,
        'notes' => blockNotes,
        'riddle' => blockRiddle,
        'quote' => blockQuote,
        'almanac' => blockAlmanac,
        'fuel' => blockFuel,
        'curiosities' => blockCuriosities,
        'bins' => blockBins,
        'strikes' => blockStrikes,
        'rates' => blockRates,
        'stocks' => blockStocks,
        'notion' => blockNotion,
        'footer' => blockFooter,
        _ => id,
      };

  String moduleName(String id) => switch (id) {
        'sudoku' => gameSudoku,
        'crossword' => gameCrossword,
        'word-search' => gameWordSearch,
        'maze' => gameMaze,
        'nonogram' => gameNonogram,
        'kakuro' => gameKakuro,
        'chess' => gameChess,
        'note' => note,
        'list' => list,
        'qr' => qr,
        'blank' => blankPaper,
        'photo' => photo,
        'label' => label,
        'photo-check' => gamePhotoCheck,
        _ => id,
      };
}
