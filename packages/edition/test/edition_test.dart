import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:test/test.dart';

BlockVariants<int> block(String id, int priority, List<int> heights, {bool droppable = true}) =>
    BlockVariants(id: id, priority: priority, variants: heights, droppable: droppable);

void main() {
  group('compose', () {
    int h(int v) => v;

    test('keeps everything when it fits', () {
      final c = compose([block('a', 1, [10]), block('b', 2, [20])], 100, h);
      expect(c.parts.map((p) => p.id), ['a', 'b']);
      expect(c.reductions, isEmpty);
      expect(c.height, 30);
    });

    test('reduces the highest priority first, one variant at a time', () {
      final c = compose([block('weather', 1, [40, 20]), block('news', 9, [60, 40, 20])], 70, h);
      expect(c.parts.map((p) => p.variant), [40, 20]);
      expect(c.reductions.map((r) => r.toString()), ['news: variant 1', 'news: variant 2']);
      expect(c.fits(70), isTrue);
    });

    test('drops droppable blocks, keeps the shortest form of the others', () {
      final c = compose([block('agenda', 2, [30, 10], droppable: false), block('wiki', 8, [50])], 20, h);
      expect(c.parts.map((p) => (p.id, p.variant)), [('agenda', 10)]);
      expect(c.reductions.last.removed, isFalse);
      expect(c.reductions.first.toString(), 'wiki: removed');
    });

    test('reports when even the shortest edition is too long', () {
      final c = compose([block('masthead', 0, [50], droppable: false)], 20, h);
      expect(c.fits(20), isFalse);
      expect(c.parts.length, 1);
    });

    test('equal priorities are cut in edition order', () {
      final c = compose([block('a', 5, [10, 5]), block('b', 5, [10, 5])], 15, h);
      expect(c.reductions.map((r) => r.blockId), ['a']);
    });

    test('ignores blocks with nothing to show', () {
      final c = compose([block('empty', 1, []), block('a', 1, [5])], 10, h);
      expect(c.parts.map((p) => p.id), ['a']);
    });
  });

  group('layout', () {
    final catalogue = Blocks.catalogue;

    test('defaults leave coming-soon and opt-in blocks off', () {
      final layout = EditionLayout.defaults(catalogue);
      final printable = layout.printable(catalogue).map((s) => s.blockId).toList();
      expect(printable, contains('weather'));
      expect(printable, isNot(contains('notion')));
      expect(printable, isNot(contains('mail')));
      expect(printable.first, 'masthead');
      expect(printable.last, 'footer');
    });

    test('unknown blocks from a newer version are skipped, not fatal', () {
      const layout = EditionLayout(slots: [BlockSlot(blockId: 'weather'), BlockSlot(blockId: 'hologram')]);
      expect(layout.printable(catalogue).map((s) => s.blockId), ['weather']);
    });

    test('new catalogue blocks are appended, switched off', () {
      const old = EditionLayout(slots: [BlockSlot(blockId: 'weather')]);
      final updated = old.withNewBlocks(catalogue);
      expect(updated.slots.first.blockId, 'weather');
      expect(updated.slots.skip(1).every((s) => !s.enabled), isTrue);
      expect(updated.slots.length, catalogue.all.length);
    });

    test('reorders, toggles and round-trips through JSON', () {
      var layout = EditionLayout.defaults(catalogue);
      final second = layout.slots[1].blockId;
      layout = layout.move(1, 4).update('news', (s) => s.copyWith(enabled: false, settings: {'feeds': ['ansa']}));
      expect(layout.slots[4].blockId, second);
      final back = EditionLayout.fromJson(layout.toJson());
      expect(back.slots.map((s) => s.blockId), layout.slots.map((s) => s.blockId));
      final news = back.slots.firstWhere((s) => s.blockId == 'news');
      expect(news.enabled, isFalse);
      expect(news.settings['feeds'], ['ansa']);
    });

    test('catalogue rejects duplicate ids', () {
      expect(() => BlockCatalogue([Blocks.weather, Blocks.weather]), throwsArgumentError);
    });
  });
}
