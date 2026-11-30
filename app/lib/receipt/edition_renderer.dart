import 'package:chronicles_edition/chronicles_edition.dart';
import 'package:chronicles_printing/chronicles_printing.dart';

import 'blocks.dart';
import 'edition_data.dart';
import 'raster.dart';
import 'receipt_builder.dart';
import 'template.dart';

/// The edition as it will come out of the printer.
class RenderedEdition {
  const RenderedEdition({required this.bitmap, required this.reductions, required this.dotsPerMm, required this.fits, this.blocks = const []});
  final MonoBitmap bitmap;

  /// Printed blocks in order, with their height in dots: what the edition screen draws.
  final List<({String id, int height})> blocks;

  /// Blocks shortened or removed to respect the maximum length.
  final List<Reduction> reductions;
  final double dotsPerMm;

  /// False when even the shortest edition exceeds the maximum length.
  final bool fits;

  double get lengthMm => bitmap.height / dotsPerMm;
}

/// Layout + data → 1-bit receipt for [profile]. Blocks follow the user's order; when the
/// edition is too long, [compose] shortens the blocks with the highest priority first.
Future<RenderedEdition> renderEdition({
  required EditionData data,
  required EditionLayout layout,
  required BlockCatalogue catalogue,
  required PrinterProfile profile,
  required ReceiptStrings strings,
  required DateTime now,
  ReceiptTemplate template = Templates.newspaper,
  Map<String, BlockRenderer> renderers = blockRenderers,
}) async {
  final width = profile.widthDots;
  final ctx = ReceiptContext(width: width, strings: strings, now: now, template: template);
  var section = 0;
  final blocks = <BlockVariants<ReceiptPart>>[];
  for (final slot in layout.printable(catalogue)) {
    final def = catalogue[slot.blockId]!;
    final render = renderers[slot.blockId];
    if (render == null) continue;
    final fixed = def.id == 'masthead' || def.id == 'footer';
    final variants = render(data, fixed ? ctx : ctx.numbered(section + 1));
    // Blocks with nothing today take no section number.
    if (!fixed && variants.isNotEmpty) section++;
    blocks.add(BlockVariants(id: def.id, priority: def.priority, droppable: def.droppable, variants: variants));
  }
  final maxHeight = (layout.maxLengthMm * profile.dotsPerMm).round();
  final composition = compose<ReceiptPart>(blocks, maxHeight, (p) => p.height);
  final bitmap = await rasterize([for (final p in composition.parts) p.variant], width);
  return RenderedEdition(
    bitmap: bitmap,
    reductions: composition.reductions,
    dotsPerMm: profile.dotsPerMm,
    fits: composition.fits(maxHeight),
    blocks: [for (final p in composition.parts) (id: p.id, height: p.variant.height)],
  );
}
