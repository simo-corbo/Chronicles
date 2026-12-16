import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/halftone.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/headline.dart';
import '../../receipt/template.dart';
import '../../state/edition_data_state.dart';
import '../../state/edition_state.dart';
import '../../state/extras_state.dart';
import '../../state/paper_state.dart';
import '../../state/print_state.dart';
import '../../state/settings_state.dart';
import '../../receipt/marks.dart';
import '../edition/edition_view.dart';
import 'newspaper.dart';
import 'page_flip.dart';

/// Today's paper opened in the hand, to leaf through: pages the size of the screen,
/// the front page with the masthead, the headline and the picture of the day, then
/// every block in the order chosen in the settings, set at reading size down as many
/// columns as the page holds (one on a phone) and running on from page to page. Blocks
/// break between their lines, and a section's title never ends a column alone. The
/// pages turn like paper ([PageFlip]) and show the day's handling.
class NewspaperReader extends ConsumerStatefulWidget {
  const NewspaperReader({super.key, this.controller, this.onPages});

  final PageFlipController? controller;

  /// Told the open page and the number of pages, whenever either changes.
  final void Function(int page, int count)? onPages;

  @override
  ConsumerState<NewspaperReader> createState() => _NewspaperReaderState();
}

class _NewspaperReaderState extends ConsumerState<NewspaperReader> {
  /// Measured heights: the front page's head, the running head, then every piece.
  List<double>? _heights;
  int _page = 0;
  (int, int)? _told;

  void _tell(int count) {
    final now = (math.min(_page, count - 1), count);
    if (now == _told || widget.onPages == null) return;
    _told = now;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onPages?.call(now.$1, now.$2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(editionDataProvider).value;
    final settings = ref.watch(editionSettingsProvider);
    final extras = ref.watch(extrasProvider);
    final wear = ref.watch(paperDayProvider).wearAt(ref.watch(clockProvider)());
    final sheet = wornSheet(Paper.sheet, wear);
    if (data == null) return DecoratedBox(decoration: _shadow(sheet));

    final strings = ReceiptStrings.of(settings.receiptLanguage);
    final template = extras.paperTemplate;
    final layout = ref.watch(editionLayoutProvider).printable(ref.watch(catalogueProvider));
    final pieces = _pieces(data, strings, template, [for (final s in layout) s.blockId]);

    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth, 1000.0), height = box.maxHeight;
        final margin = (width * 0.05).clamp(16.0, 40.0);
        final pad = EdgeInsets.fromLTRB(margin, margin * 0.9, margin, margin * 0.5);
        final contentW = width - pad.horizontal, contentH = height - pad.vertical - _folio;
        const gap = 26.0;
        final columns = ((contentW + gap) / (290 + gap)).floor().clamp(1, 4);
        final columnW = (contentW - gap * (columns - 1)) / columns;

        final front = _FrontHead(data: data, strings: strings, title: settings.title, reader: settings.reader, headline: extras.headline, width: contentW, height: contentH, template: template);
        final running = _RunningHead(title: settings.title, date: _date(strings, data.date));
        final heights = _heights;
        final ready = heights != null && heights.length == pieces.length + 2;
        final pages = ready ? paginate(heights.sublist(2), [for (final p in pieces) p.keep], first: contentH - heights[0], rest: contentH - heights[1], columns: columns) : [<List<int>>[]];
        _tell(pages.length);

        Widget page(int i) {
          final available = contentH - (ready ? heights[i == 0 ? 0 : 1] : 0);
          // How far down its column the [k]th piece starts.
          double above(List<int> column, int k) => ready ? column.take(k).fold(0.0, (y, m) => y + heights[m + 2]) : 0;

          // [room]: what is left of the column where the piece starts.
          Widget piece(int n, double room) {
            final child = pieces[n].child;
            // Taller than what is left of a fresh column (a game with its title on a
            // small screen): drawn smaller rather than parted.
            if (ready && heights[n + 2] > room + 0.5) {
              return SizedBox(
                height: math.max(0.0, room),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(width: columnW, child: child),
                ),
              );
            }
            return child;
          }

          final cols = pages[i];
          return Container(
            color: sheet,
            padding: pad,
            child: CustomPaint(
              foregroundPainter: WearPainter(wear, (width / 300).clamp(1.0, 1.6), crease: 0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (i == 0) front else running,
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var c = 0; c < columns; c++) ...[
                          if (c > 0)
                            const SizedBox(
                              width: gap,
                              child: Center(child: VerticalDivider(width: 1, thickness: 1, color: Paper.rule)),
                            ),
                          SizedBox(
                            width: columnW,
                            child: ClipRect(
                              child: OverflowBox(
                                alignment: Alignment.topCenter,
                                maxHeight: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (c < cols.length)
                                      for (final (k, n) in cols[c].indexed) piece(n, available - above(cols[c], k)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    height: _folio,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        '— ${i + 1} —',
                        style: const TextStyle(fontFamily: Fonts.text, fontSize: 11, fontStyle: FontStyle.italic, color: Paper.soft),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Every piece measured off the page, at the width it is set in.
                Offstage(
                  child: _Measure(
                    widths: [contentW, contentW, for (final _ in pieces) columnW],
                    onMeasured: (h) => setState(() => _heights = h),
                    children: [front, running, for (final p in pieces) p.child],
                  ),
                ),
                // The pages still to read, as edges behind the open one.
                for (var k = math.min(2, pages.length - 1 - math.min(_page, pages.length - 1)); k > 0; k--)
                  Transform.translate(
                    offset: Offset(2.0 * k, 2.5 * k),
                    child: DecoratedBox(decoration: _shadow(Color.lerp(sheet, Paper.ink, 0.04 * k)!)),
                  ),
                DecoratedBox(
                  decoration: _shadow(sheet),
                  child: PageFlip(
                    controller: widget.controller,
                    count: pages.length,
                    back: Color.lerp(sheet, const Color(0xFFD9D2C2), 0.35)!,
                    onTurn: (p) {
                      setState(() => _page = p);
                      ref.read(paperDayProvider.notifier).turned();
                    },
                    builder: (_, i) => page(i),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const _folio = 22.0;

  static BoxDecoration _shadow(Color sheet) => BoxDecoration(
    color: sheet,
    boxShadow: const [
      BoxShadow(color: Color(0x2E17150F), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x3317150F), blurRadius: 40, spreadRadius: -16, offset: Offset(0, 22)),
    ],
  );
}

String _date(ReceiptStrings s, DateTime d) => '${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase();

/// A piece of the paper that is never split, and whether it must stay with the next
/// one (a section's title).
typedef _Piece = ({Widget child, bool keep});

/// Blocks that are lists, which may run on from one column or page to the next between
/// their lines. The others (a game, the weather, a table of quotes) are read as a whole
/// and are never parted from their title.
const _lists = {'news', 'agenda', 'reminders', 'birthdays', 'wikipedia', 'curiosities', 'strikes', 'mail', 'footer'};

/// The blocks broken into pieces: a list gives one piece per line, its title kept with
/// the first; any other block is one piece. The sources close the paper.
List<_Piece> _pieces(EditionData data, ReceiptStrings strings, ReceiptTemplate template, List<String> ids) {
  final out = <_Piece>[];
  var n = 0;
  void add(String id, Widget? block) {
    if (block == null) return;
    // Several games: each one whole, on its own.
    if (block is Column && block.key == const ValueKey('games')) {
      for (final game in block.children) {
        out.add((child: game, keep: false));
      }
      return;
    }
    if (_lists.contains(id) && block is Column && block.children.length > 1) {
      for (final (i, c) in block.children.indexed) {
        out.add((child: c, keep: i == 0));
      }
    } else {
      out.add((child: block, keep: false));
    }
  }

  for (final id in ids) {
    if (id == 'masthead' || id == 'footer') continue;
    final block = blockSection(id, data, strings, PaperStyle(template, number: n + 1));
    if (block != null) n++;
    add(id, block);
  }
  final footer = ids.contains('footer') ? blockSection('footer', data, strings, PaperStyle(template)) : null;
  if (footer != null) {
    out.add((
      child: const Padding(
        padding: EdgeInsets.only(top: 18),
        child: Divider(height: 1, thickness: 1, color: Paper.ink),
      ),
      keep: true,
    ));
    add('footer', footer);
  }
  return out;
}

/// Lays pieces of the given [heights] down the pages, in order: [columns] columns a
/// page, each filled before the next, [first] tall on the front page (under its head)
/// and [rest] on the others. A piece that must stay with the next one moves on with
/// it, and when even a fresh column cannot hold both they stay together all the same
/// (the second is then drawn smaller). Only what is taller than a whole page is drawn
/// smaller; what just does not fit under the front page's head goes to the next. Returns, for every page, the pieces of each of
/// its columns.
List<List<List<int>>> paginate(List<double> heights, List<bool> keep, {required double first, required double rest, required int columns}) {
  final pages = <List<List<int>>>[];
  var page = <List<int>>[[]];
  var room = first, y = 0.0;
  // A front page with no room left for the text: the text starts on the next one.
  if (first < 60) {
    pages.add(page);
    page = [[]];
    room = rest;
  }
  void nextColumn() {
    if (page.length < columns) {
      page.add([]);
    } else {
      pages.add(page);
      page = [[]];
      room = rest;
    }
    y = 0;
  }

  var glued = false;
  for (var i = 0; i < heights.length; i++) {
    final need = heights[i] + (keep[i] && i + 1 < heights.length ? heights[i + 1] : 0);
    if (!glued && y > 0 && y + need > room + 0.5) nextColumn();
    // Too tall for what the front page leaves under its head, but not for a whole
    // page: it goes on, rather than being drawn smaller.
    while (!glued && y == 0 && need > room + 0.5 && room < rest && need <= rest + 0.5) {
      nextColumn();
    }
    // A title at the top of a column takes its first line with it, whatever its size.
    glued = keep[i] && y == 0;
    page.last.add(i);
    y += heights[i];
  }
  pages.add(page);
  return pages;
}

/// The head of the front page: the masthead with the number and the weather in its
/// ears, the date line, the headline and its dek, the picture of the day.
class _FrontHead extends StatelessWidget {
  const _FrontHead({required this.data, required this.strings, required this.title, required this.reader, required this.headline, required this.width, required this.height, required this.template});
  final ReceiptTemplate template;
  final EditionData data;
  final ReceiptStrings strings;
  final String title;
  final String reader;
  final bool headline;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final k = (width / 330).clamp(0.9, 1.9);
    final now = data.date;
    final h = headline ? buildHeadline(data, strings) : null;
    final weather = data.weather.firstOrNull;
    const ink = Paper.ink, soft = Paper.soft;
    TextStyle caps(double size, [Color c = ink]) => TextStyle(fontFamily: Fonts.ui, fontSize: size, fontWeight: FontWeight.w700, letterSpacing: size * 0.16, color: c);
    TextStyle serif(double size, {FontWeight weight = FontWeight.w700, FontStyle? style, Color color = ink, double height = 1.06}) => TextStyle(
      fontFamily: Fonts.text,
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      height: height,
      letterSpacing: weight == FontWeight.w700 ? -size * 0.02 : 0,
      color: color,
      fontVariations: [FontVariation('opsz', size.clamp(8, 60).toDouble())],
    );
    final picture = data.coverPicture != null
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]),
            child: Image.memory(data.coverPicture!.bytes, fit: BoxFit.cover, gaplessPlayback: true),
          )
        : (data.skyPicture || data.coverPicture == null) && weather != null
        ? Halftone(density: Skies.forCode(weather.code), pitch: 6)
        : null;
    final wide = width >= 640;
    final pictureH = math.min(height * (wide ? 0.34 : 0.25), width * (wide ? 0.3 : 0.56));
    final lead = <Widget>[
      if (h != null) ...[
        Text(h.title, textAlign: wide ? TextAlign.left : TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis, style: PaperStyle(template).head(29 * k)),
        if (h.dek.isNotEmpty) ...[
          SizedBox(height: 8 * k),
          Text(
            h.dek,
            textAlign: wide ? TextAlign.left : TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: serif(14 * k * template.textScale, weight: FontWeight.w400, style: FontStyle.italic, color: soft, height: 1.3),
          ),
        ],
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (MastheadLogo.byName(data.logo) case final logo?) ...[
          Center(child: CustomPaint(size: Size.square(22 * k), painter: LogoPainter(logo))),
          SizedBox(height: 4 * k),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // The ears as chosen; on a phone there is no room for them.
            if (wide)
              switch (earLines(data.earLeft, data, strings)) {
                final (String, String) e => _ear(e.$1, e.$2, caps, serif),
                null => const SizedBox(width: 170),
              },
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 18 : 0),
                  child: Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(fontFamily: Fonts.masthead, fontSize: 50 * k, height: 1.05, color: ink),
                  ),
                ),
              ),
            ),
            if (wide)
              switch (earLines(data.earRight, data, strings)) {
                final (String, String) e => _ear(e.$1, e.$2, caps, serif, right: true),
                null => const SizedBox(width: 170),
              },
          ],
        ),
        if (data.motto.isNotEmpty) ...[
          SizedBox(height: 4 * k),
          Text(data.motto, textAlign: TextAlign.center, maxLines: 2, style: serif(12.5 * k, weight: FontWeight.w400, style: FontStyle.italic, color: soft, height: 1.25)),
        ],
        SizedBox(height: 8 * k),
        Container(height: 2.5, color: ink),
        const SizedBox(height: 2),
        Container(height: 1, color: ink),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(_date(strings, now), maxLines: 1, overflow: TextOverflow.ellipsis, style: caps(9.5)),
            ),
            // On a phone the name is in the masthead already, and the date needs the room.
            if (wide && reader.isNotEmpty)
              Flexible(
                child: Text(
                  '${strings.code == 'it' ? 'per' : 'for'} $reader',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: serif(11, weight: FontWeight.w400, style: FontStyle.italic, color: soft),
                ),
              ),
            if (!wide && weather != null) ...[const SizedBox(width: 10), Text('${weather.maxTemperature}°', style: caps(9.5))],
          ],
        ),
        const SizedBox(height: 6),
        Container(height: 1, color: ink),
        SizedBox(height: 14 * k),
        if (wide && picture != null)
          SizedBox(
            height: pictureH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: lead),
                ),
                const SizedBox(width: 22),
                Container(width: 1, color: ink),
                const SizedBox(width: 22),
                Expanded(flex: 4, child: ClipRect(child: picture)),
              ],
            ),
          )
        else ...[
          ...lead,
          if (picture != null) ...[
            SizedBox(height: 14 * k),
            SizedBox(
              height: pictureH,
              child: ClipRect(child: picture),
            ),
          ],
        ],
        SizedBox(height: 14 * k),
        Container(height: 2, color: ink),
        const SizedBox(height: 2),
      ],
    );
  }

  Widget _ear(
    String top,
    String bottom,
    TextStyle Function(double, [Color]) caps,
    TextStyle Function(double, {FontWeight weight, FontStyle? style, Color color, double height}) serif, {
    bool right = false,
  }) => Container(
    width: 170,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(border: Border.all(color: Paper.ink, width: 1.2)),
    child: Column(
      crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(top, maxLines: 1, overflow: TextOverflow.ellipsis, style: caps(9.5)),
        const SizedBox(height: 4),
        Text(
          bottom,
          style: serif(15, weight: FontWeight.w400, style: FontStyle.italic, height: 1.2),
        ),
      ],
    ),
  );
}

/// The head of the pages after the first: the masthead small, the date, a rule.
class _RunningHead extends StatelessWidget {
  const _RunningHead({required this.title, required this.date});
  final String title;
  final String date;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 19, height: 1.1, color: Paper.ink),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            date,
            style: const TextStyle(fontFamily: Fonts.ui, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.4, color: Paper.ink),
          ),
        ],
      ),
      const SizedBox(height: 5),
      Container(height: 1, color: Paper.ink),
      const SizedBox(height: 4),
    ],
  );
}

/// Lays out its children one under the other, each at its own width from [widths] and
/// as tall as it needs, and reports their heights after the frame whenever they change.
/// It takes no room and paints nothing (it sits in an [Offstage]).
class _Measure extends MultiChildRenderObjectWidget {
  const _Measure({required this.widths, required this.onMeasured, super.children});
  final List<double> widths;
  final ValueChanged<List<double>> onMeasured;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasure(widths, onMeasured);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) => renderObject
    ..widths = widths
    ..onMeasured = onMeasured;
}

class _MeasureData extends ContainerBoxParentData<RenderBox> {}

class _RenderMeasure extends RenderBox with ContainerRenderObjectMixin<RenderBox, _MeasureData>, RenderBoxContainerDefaultsMixin<RenderBox, _MeasureData> {
  _RenderMeasure(this._widths, this.onMeasured);

  ValueChanged<List<double>> onMeasured;
  List<double>? _reported;

  List<double> _widths;
  set widths(List<double> v) {
    if (listEquals(v, _widths)) return;
    _widths = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MeasureData) child.parentData = _MeasureData();
  }

  @override
  void performLayout() {
    final heights = <double>[];
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c), i++) {
      c.layout(BoxConstraints.tightFor(width: i < _widths.length ? _widths[i] : constraints.maxWidth), parentUsesSize: true);
      heights.add(c.size.height);
    }
    size = constraints.smallest;
    if (!listEquals(heights, _reported)) {
      _reported = heights;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (attached) onMeasured(heights);
      });
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {}

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => false;
}
