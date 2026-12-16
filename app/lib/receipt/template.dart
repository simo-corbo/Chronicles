import '../core/theme/tokens.dart';

/// How the top of the edition is built.
enum MastheadKind {
  /// A daily: ears either side, a blackletter title, folio line, cover picture.
  gazette,

  /// A journal article: running head, title, abstract, Figure 1.
  journal,

  /// A tabloid: the title reversed out of a black band, a shouting headline.
  tabloid,

  /// Name, date, headline. Nothing else.
  plain,
}

/// How each section opens.
enum SectionKind {
  /// Thick rule, title in spaced capitals, a note on the right.
  ruledCaps,

  /// "2  Agenda", like a numbered section of an article.
  numbered,

  /// White title on a black bar.
  reversed,

  /// Hairline and the title in bold.
  plain,
}

/// The look of the printed edition, as data: what the masthead is, which fonts, how
/// sections open, whether the day's sky is drawn. Built-in templates live in
/// [Templates]; the same shape, saved as JSON, is what a user-made template will be.
class ReceiptTemplate {
  const ReceiptTemplate({
    required this.id,
    required this.masthead,
    required this.section,
    this.mastheadFont = Fonts.masthead,
    this.headlineFont = Fonts.display,
    this.bodyFont = Fonts.receipt,
    this.labelFont = Fonts.label,
    this.serifBody = false,
    this.uppercaseHeadline = false,
    this.cover = true,
    this.sansBody = false,
    this.displayTitles = false,
    this.textScale = 1,
  });

  final String id;
  final MastheadKind masthead;
  final SectionKind section;
  final String mastheadFont;
  final String headlineFont;
  final String bodyFont;
  final String labelFont;

  /// Running text in the serif (journal) instead of the sans.
  final bool serifBody;
  final bool uppercaseHeadline;

  /// The day's sky as a halftone picture under the headline.
  final bool cover;

  /// Running text in the sans everywhere, the page included (chosen by the reader).
  final bool sansBody;

  /// Titles in the display serif on the page too (the reader's choice; the page
  /// otherwise sets them in the text serif).
  final bool displayTitles;

  /// Text size relative to the template's own (the reader's choice).
  final double textScale;

  /// This template with the reader's choices: the font of the titles (`style` keeps
  /// the template's; `serif`, `sans`, `condensed`, `display`), the font of the text
  /// (`style`, `serif`, `sans`) and the size of the text.
  ReceiptTemplate withChoices({String titleFont = 'style', String bodyFont = 'style', double textScale = 1}) => ReceiptTemplate(
        id: id,
        masthead: masthead,
        section: section,
        mastheadFont: mastheadFont,
        headlineFont: switch (titleFont) {
          'serif' => Fonts.text,
          'sans' => Fonts.receipt,
          'condensed' => Fonts.label,
          'display' => Fonts.display,
          _ => headlineFont,
        },
        bodyFont: bodyFont == 'style' ? this.bodyFont : Fonts.receipt,
        labelFont: labelFont,
        serifBody: switch (bodyFont) {
          'serif' => true,
          'sans' => false,
          _ => serifBody,
        },
        sansBody: bodyFont == 'sans',
        displayTitles: titleFont == 'display',
        uppercaseHeadline: uppercaseHeadline,
        cover: cover,
        textScale: textScale,
      );

  /// Text sizes the reader can pick, by name.
  static const textScales = {'small': 0.9, 'normal': 1.0, 'large': 1.15, 'larger': 1.3};

  Map<String, Object?> toJson() => {
        'id': id,
        'masthead': masthead.name,
        'section': section.name,
        'mastheadFont': mastheadFont,
        'headlineFont': headlineFont,
        'bodyFont': bodyFont,
        'labelFont': labelFont,
        'serifBody': serifBody,
        'uppercaseHeadline': uppercaseHeadline,
        'cover': cover,
      };

  factory ReceiptTemplate.fromJson(Map<String, Object?> j) => ReceiptTemplate(
        id: j['id']! as String,
        masthead: MastheadKind.values.byName(j['masthead']! as String),
        section: SectionKind.values.byName(j['section']! as String),
        mastheadFont: j['mastheadFont'] as String? ?? Fonts.masthead,
        headlineFont: j['headlineFont'] as String? ?? Fonts.display,
        bodyFont: j['bodyFont'] as String? ?? Fonts.receipt,
        labelFont: j['labelFont'] as String? ?? Fonts.label,
        serifBody: j['serifBody'] as bool? ?? false,
        uppercaseHeadline: j['uppercaseHeadline'] as bool? ?? false,
        cover: j['cover'] as bool? ?? true,
      );
}

/// The templates that come with the app. Adding one is adding a constant here.
abstract final class Templates {
  static const newspaper = ReceiptTemplate(id: 'newspaper', masthead: MastheadKind.gazette, section: SectionKind.ruledCaps);

  static const journal = ReceiptTemplate(
    id: 'paper',
    masthead: MastheadKind.journal,
    section: SectionKind.numbered,
    mastheadFont: Fonts.text,
    headlineFont: Fonts.text,
    labelFont: Fonts.text,
    serifBody: true,
  );

  static const tabloid = ReceiptTemplate(
    id: 'tabloid',
    masthead: MastheadKind.tabloid,
    section: SectionKind.reversed,
    mastheadFont: Fonts.label,
    headlineFont: Fonts.label,
    uppercaseHeadline: true,
  );

  static const basic = ReceiptTemplate(
    id: 'minimal',
    masthead: MastheadKind.plain,
    section: SectionKind.plain,
    mastheadFont: Fonts.receipt,
    headlineFont: Fonts.receipt,
    labelFont: Fonts.receipt,
    cover: false,
  );

  static const all = [newspaper, journal, tabloid, basic];

  static ReceiptTemplate byId(String id) => all.firstWhere((t) => t.id == id, orElse: () => newspaper);
}
