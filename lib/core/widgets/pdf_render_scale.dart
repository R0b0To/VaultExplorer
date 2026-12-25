import 'dart:math' as math;

/// Pixel budget for a page re-rendered because the view is zoomed in. Smaller
/// than the native renderer's own ceiling (`PdfRenderLimits.MAX_PIXELS`) on
/// purpose: the page is rendered, PNG-encoded and decoded again in full, and
/// the renderer handles one page at a time, so a very large bitmap would hold
/// up every other page behind it and cost a lot of memory on a weak device.
/// About 8 MP is a 2380 x 3365 px A4 page.
const int kPdfMaxZoomRenderPixels = 8000000;

/// The aspect ratio assumed for a page whose size is not known yet or is not
/// usable. The same value the page widget lays itself out with.
const double kPdfFallbackAspectRatio = 0.707;

double _usableAspectRatio(double aspectRatio) =>
    aspectRatio <= 0 || aspectRatio.isNaN || aspectRatio.isInfinite
    ? kPdfFallbackAspectRatio
    : aspectRatio;

/// The resolution multiple (1 to 4) pages should be rendered at for a view
/// zoomed to [scale]. Stepped, so that a pinch does not ask for a new render
/// at every fraction, and rounded up so the text is never magnified.
int pdfZoomRenderStep(double scale) {
  if (scale.isNaN || scale <= 1.0) return 1;
  return math.min(4, math.max(1, (scale - 0.15).ceil()));
}

/// The width, in pixels, to render a page at: [baseWidthPx] (what the page
/// needs at 1x) times [zoomStep], limited to [maxPixels] for the whole page.
/// Falls back to [baseWidthPx] when the zoomed render would not be clearly
/// sharper, so a page that is already as large as the budget allows is not
/// rendered a second time for nothing.
int pdfRenderWidthPx({
  required int baseWidthPx,
  required int zoomStep,
  required double aspectRatio,
  int maxPixels = kPdfMaxZoomRenderPixels,
}) {
  if (zoomStep <= 1) return baseWidthPx;
  final ar = _usableAspectRatio(aspectRatio);
  final wanted = baseWidthPx * zoomStep;
  final byBudget = math.sqrt(maxPixels * ar).floor();
  final target = math.min(wanted, byBudget);
  return target > baseWidthPx * 1.15 ? target : baseWidthPx;
}

/// The first and last page that overlap the window [windowTop]..[windowBottom]
/// (in the list's own pixels, measured from the top of the visible list), for
/// a list of pages [pageWidth] wide laid out one under the other:
/// [listTopPadding] above the first, [pageSpacing] under each, scrolled by
/// [scrollOffset]. Null when no page overlaps it.
({int first, int last})? visiblePdfPageRange({
  required double scrollOffset,
  required double windowTop,
  required double windowBottom,
  required double listTopPadding,
  required double pageWidth,
  required double pageSpacing,
  required int pageCount,
  required double Function(int index) aspectRatioOf,
}) {
  int? first;
  int? last;
  var contentTop = listTopPadding;
  for (var i = 0; i < pageCount; i++) {
    final height = (pageWidth / _usableAspectRatio(aspectRatioOf(i)))
        .clamp(10.0, 20000.0)
        .toDouble();
    final top = contentTop - scrollOffset;
    if (top >= windowBottom) break;
    if (top + height > windowTop) {
      first ??= i;
      last = i;
    }
    contentTop += height + pageSpacing;
  }
  if (first == null || last == null) return null;
  return (first: first, last: last);
}

/// How large to draw a page of [pageWidth] x [pageHeight] points so it fills a printable area of [areaWidth] x
/// [areaHeight] pixels without being cropped. [turned] is set when a quarter turn suits the paper better; [width] and
/// [height] are then those of the turned picture.
({int width, int height, bool turned}) pdfPrintSize({
  required int pageWidth,
  required int pageHeight,
  required int areaWidth,
  required int areaHeight,
}) {
  final known = pageWidth > 0 && pageHeight > 0;
  final w = known ? pageWidth : 595;
  final h = known ? pageHeight : 842;
  final turned =
      w != h && areaWidth != areaHeight && (w > h) != (areaWidth > areaHeight);
  final across = turned ? h : w;
  final down = turned ? w : h;
  final scale = math.min(areaWidth / across, areaHeight / down);
  return (
    width: math.max(1, (across * scale).floor()),
    height: math.max(1, (down * scale).floor()),
    turned: turned,
  );
}
