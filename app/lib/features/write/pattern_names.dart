import '../../l10n/app_localizations.dart';
import '../../receipt/paper_patterns.dart';

String patternName(AppLocalizations l, PaperPattern p) => switch (p) {
        PaperPattern.plain => l.patternPlain,
        PaperPattern.lines => l.patternLines,
        PaperPattern.narrowLines => l.patternNarrowLines,
        PaperPattern.squares => l.patternSquares,
        PaperPattern.bigSquares => l.patternBigSquares,
        PaperPattern.dots => l.patternDots,
        PaperPattern.millimetre => l.patternMillimetre,
        PaperPattern.hexagons => l.patternHexagons,
        PaperPattern.isometric => l.patternIsometric,
        PaperPattern.semiLog => l.patternSemiLog,
        PaperPattern.logLog => l.patternLogLog,
        PaperPattern.polar => l.patternPolar,
        PaperPattern.staff => l.patternStaff,
        PaperPattern.handwriting => l.patternHandwriting,
        PaperPattern.checklist => l.patternChecklist,
      };
