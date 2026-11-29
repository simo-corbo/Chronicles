import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../receipt/edition_data.dart';
import '../../receipt/weather_icons.dart';
import '../games/sudoku_grid.dart';

/// Today's edition drawn as a newspaper page: the real content (weather, agenda,
/// reminders, news, Wikipedia, the game) in the app's type, as vectors. Always ink on
/// paper, like the printout, also in the dark theme. Section names follow the receipt language.
class EditionPreview extends StatelessWidget {
  const EditionPreview({super.key, required this.data, required this.strings, this.controller});
  final EditionData data;
  final ReceiptStrings strings;
  final ScrollController? controller;

  static const ink = Color(0xFF141311);
  static const soft = Color(0xFF5A554C);
  static const rule = Color(0xFFC9C0AE);
  static const paper = Color(0xFFFBF9F4);

  static TextStyle _label([Color c = ink]) => TextStyle(fontFamily: Fonts.label, fontSize: 10.5, letterSpacing: 1.6, fontWeight: FontWeight.w600, color: c);
  static TextStyle _head(double size) => TextStyle(fontFamily: Fonts.display, fontWeight: FontWeight.w800, fontSize: size, height: 1.12, color: ink);
  static TextStyle _body([double size = 13]) => TextStyle(fontFamily: Fonts.text, fontSize: size, height: 1.4, color: ink);

  String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = strings, d = data.date;
    final number = d.difference(DateTime(d.year)).inDays + 1;
    final news = [for (final sec in data.news) if (sec.items.isNotEmpty) sec];

    Widget section(String title, {String? right}) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(height: 2, color: ink),
            const SizedBox(height: 5),
            Row(children: [
              Text(title.toUpperCase(), style: _label()),
              const Spacer(),
              if (right != null) Text(right, style: _body(11).copyWith(color: soft)),
            ]),
          ]),
        );

    final weather = data.weather.firstOrNull;
    final hasLeft = data.events.isNotEmpty || data.reminders.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(6), boxShadow: const [
        BoxShadow(color: Color(0x1F141311), blurRadius: 2, offset: Offset(0, 1)),
        BoxShadow(color: Color(0x33141311), blurRadius: 30, spreadRadius: -8, offset: Offset(0, 16)),
      ]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Masthead.
            Row(children: [
              Text('${s['year']} I · ${s['number']} $number'.toUpperCase(), style: _label(soft).copyWith(fontSize: 9)),
              const Spacer(),
              Text(s['morning'].toUpperCase(), style: _label(soft).copyWith(fontSize: 9)),
            ]),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(data.title, style: const TextStyle(fontFamily: Fonts.masthead, fontSize: 40, height: 1.15, color: ink)),
            ),
            Container(height: 3, color: ink),
            const SizedBox(height: 2),
            Container(height: 1, color: ink),
            const SizedBox(height: 5),
            Text('${s.days[d.weekday - 1]} ${d.day} ${s.months[d.month - 1]} ${d.year}'.toUpperCase(), textAlign: TextAlign.center, style: _label().copyWith(fontSize: 9.5)),

            if (weather != null) ...[
              section(s['weather'], right: '${s['sunrise']} ${weather.sunrise} · ${s['sunset']} ${weather.sunset}'),
              for (final w in data.weather) ...[
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  SizedBox(width: 44, height: 40, child: CustomPaint(painter: _Icon(w.code, 40))),
                  const SizedBox(width: 10),
                  Text('${w.maxTemperature}°', style: _head(34)),
                  const SizedBox(width: 6),
                  Text('/ ${w.minTemperature}°', style: _body(15).copyWith(color: soft)),
                  const Spacer(),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(w.place.name.toUpperCase(), style: _label()),
                    Text(s.weatherName(w.code), style: _body(12).copyWith(color: soft)),
                  ]),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  for (final part in w.parts)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: const BoxDecoration(border: Border(top: BorderSide(color: rule))),
                        child: Row(children: [
                          Text(part.part.short, style: _label(soft).copyWith(fontSize: 9)),
                          const SizedBox(width: 4),
                          SizedBox(width: 16, height: 16, child: CustomPaint(painter: _Icon(part.code, 16, isDay: part.isDay))),
                          const SizedBox(width: 4),
                          Text('${part.temperature}°', style: _body(13).copyWith(fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ),
                ]),
              ],
            ],

            // Agenda | reminders.
            if (hasLeft || data.weather.isNotEmpty)
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      section(s['agenda']),
                      if (data.events.isEmpty) Text(s['noEvents'], style: _body(13).copyWith(fontStyle: FontStyle.italic, color: soft)),
                      for (final e in data.events.take(6))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(width: 44, child: Text(e.allDay ? '—' : _hm(e.start), style: _body(12.5).copyWith(fontWeight: FontWeight.w700))),
                            Expanded(child: Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: _body(12.5))),
                          ]),
                        ),
                    ]),
                  ),
                  if (data.reminders.isNotEmpty) ...[
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        section(s['reminders']),
                        for (final r in data.reminders.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 3, right: 7), decoration: BoxDecoration(border: Border.all(color: ink, width: 1.2))),
                              Expanded(child: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: _body(12.5))),
                            ]),
                          ),
                      ]),
                    ),
                  ],
                ]),
              ),

            if (news.isNotEmpty) ...[
              section(s['news']),
              for (final sec in news) ...[
                Padding(padding: const EdgeInsets.only(top: 2, bottom: 4), child: Text(sec.title.toUpperCase(), style: _label(soft).copyWith(fontSize: 9.5))),
                for (final item in sec.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(item.title, style: _head(16.5)),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${item.source.toUpperCase()}  ', style: _label(soft).copyWith(fontSize: 9)),
                          TextSpan(text: item.lead, style: _body(12).copyWith(color: soft)),
                        ]),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ]),
                  ),
              ],
            ],

            // Wikipedia | game.
            if (data.featured != null || data.onThisDay.isNotEmpty || data.sudoku != null)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (data.featured != null || data.onThisDay.isNotEmpty)
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      section(s['wikipedia']),
                      if (data.featured != null) ...[
                        Text(data.featured!.title, style: _head(15)),
                        const SizedBox(height: 3),
                        Text(data.featured!.extract, maxLines: 6, overflow: TextOverflow.ellipsis, style: _body(12)),
                        const SizedBox(height: 8),
                      ],
                      for (final e in data.onThisDay.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text.rich(TextSpan(children: [
                            TextSpan(text: '${e.year}  ', style: _body(12).copyWith(fontWeight: FontWeight.w700)),
                            TextSpan(text: e.text, style: _body(12)),
                          ])),
                        ),
                    ]),
                  ),
                if (data.sudoku != null) ...[
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 128,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      section(s['sudoku']),
                      Container(color: Colors.white, child: SudokuGrid(puzzle: data.sudoku!.puzzle)),
                      const SizedBox(height: 4),
                      Text(s['level.${data.sudoku!.level.name}'], style: _body(10.5).copyWith(color: soft)),
                    ]),
                  ),
                ],
              ]),

            if (data.sources.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(height: 1, color: rule),
              const SizedBox(height: 6),
              Text('${s['sources']}: ${data.sources.join(', ')}', textAlign: TextAlign.center, style: _body(10.5).copyWith(color: soft)),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Icon extends CustomPainter {
  _Icon(this.code, this.size, {this.isDay = true});
  final int code;
  final double size;
  final bool isDay;

  @override
  void paint(Canvas canvas, Size s) => drawWeatherIcon(canvas, code, Offset.zero, size, isDay: isDay);

  @override
  bool shouldRepaint(_Icon old) => old.code != code || old.isDay != isDay;
}
