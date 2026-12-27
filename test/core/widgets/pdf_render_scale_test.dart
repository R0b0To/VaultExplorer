import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/widgets/pdf_render_scale.dart';

void main() {
  group('pdfZoomRenderStep', () {
    test('is 1 at and below 1x, and for a scale that is not a number', () {
      expect(pdfZoomRenderStep(1.0), 1);
      expect(pdfZoomRenderStep(0.5), 1);
      expect(pdfZoomRenderStep(double.nan), 1);
    });

    test('a little zoom does not ask for a new render', () {
      expect(pdfZoomRenderStep(1.1), 1);
    });

    test('rounds up to the next whole step, so text is never magnified', () {
      expect(pdfZoomRenderStep(1.2), 2);
      expect(pdfZoomRenderStep(2.0), 2);
      expect(pdfZoomRenderStep(2.1), 2);
      expect(pdfZoomRenderStep(2.2), 3);
      expect(pdfZoomRenderStep(3.1), 3);
      expect(pdfZoomRenderStep(3.2), 4);
    });

    test('stops at 4', () {
      expect(pdfZoomRenderStep(4.0), 4);
      expect(pdfZoomRenderStep(9.0), 4);
    });
  });

  group('pdfRenderWidthPx', () {
    test('is the 1x width when not zoomed', () {
      expect(
        pdfRenderWidthPx(baseWidthPx: 580, zoomStep: 1, aspectRatio: 0.707),
        580,
      );
    });

    test('multiplies the 1x width by the step', () {
      expect(
        pdfRenderWidthPx(baseWidthPx: 580, zoomStep: 2, aspectRatio: 0.707),
        1160,
      );
      expect(
        pdfRenderWidthPx(baseWidthPx: 580, zoomStep: 4, aspectRatio: 0.707),
        2320,
      );
    });

    test('is held to the pixel budget for the whole page', () {
      // sqrt(8_000_000 * 0.707) is 2378.2: 3984 px wide would be far over.
      expect(
        pdfRenderWidthPx(baseWidthPx: 996, zoomStep: 4, aspectRatio: 0.707),
        2378,
      );
      expect(
        pdfRenderWidthPx(
          baseWidthPx: 500,
          zoomStep: 4,
          aspectRatio: 1.0,
          maxPixels: 1000000,
        ),
        1000,
      );
    });

    test('a tall page can be rendered narrower than the budget allows', () {
      expect(
        pdfRenderWidthPx(baseWidthPx: 100, zoomStep: 4, aspectRatio: 0.1),
        400,
      );
    });

    test('keeps the 1x width when the budget would not make it sharper', () {
      // Already as large as the budget allows: not worth rendering twice.
      expect(
        pdfRenderWidthPx(baseWidthPx: 2200, zoomStep: 3, aspectRatio: 0.707),
        2200,
      );
    });

    test('treats an unusable aspect ratio like a normal page', () {
      expect(
        pdfRenderWidthPx(baseWidthPx: 580, zoomStep: 2, aspectRatio: 0),
        1160,
      );
      expect(
        pdfRenderWidthPx(baseWidthPx: 580, zoomStep: 2, aspectRatio: double.nan),
        1160,
      );
    });
  });

  group('visiblePdfPageRange', () {
    // Square pages 300 wide (so 300 high), 16 between them, 100 above the first.
    ({int first, int last})? range({
      double scrollOffset = 0,
      required double top,
      required double bottom,
      int pageCount = 10,
      double Function(int)? aspectRatioOf,
    }) => visiblePdfPageRange(
      scrollOffset: scrollOffset,
      windowTop: top,
      windowBottom: bottom,
      listTopPadding: 100,
      pageWidth: 300,
      pageSpacing: 16,
      pageCount: pageCount,
      aspectRatioOf: aspectRatioOf ?? (_) => 1.0,
    );

    test('a window over the first page', () {
      expect(range(top: 0, bottom: 200), (first: 0, last: 0));
    });

    test('a window over the second page only', () {
      // Page 0 ends at 400, page 1 spans 416..716, page 2 starts at 732.
      expect(range(top: 450, bottom: 700), (first: 1, last: 1));
    });

    test('a window across two pages', () {
      expect(range(top: 350, bottom: 450), (first: 0, last: 1));
    });

    test('follows the scroll offset', () {
      // Scrolled by one page and its gap: page 0 is just above the window top.
      expect(
        range(scrollOffset: 316, top: 0, bottom: 200),
        (first: 0, last: 1),
      );
    });

    test('null for a window in the gap between two pages', () {
      expect(range(top: 405, bottom: 410), isNull);
    });

    test('null for a document without pages', () {
      expect(range(top: 0, bottom: 200, pageCount: 0), isNull);
    });

    test('uses each page\'s own aspect ratio', () {
      // Page 0 is twice as tall as it is wide: 100..700.
      expect(
        range(
          top: 450,
          bottom: 700,
          aspectRatioOf: (i) => i == 0 ? 0.5 : 1.0,
        ),
        (first: 0, last: 0),
      );
    });
  });

  group('pdfPrintSize', () {
    ({int width, int height, bool turned}) fit(int pageWidth, int pageHeight) =>
        pdfPrintSize(pageWidth: pageWidth, pageHeight: pageHeight, areaWidth: 2400, areaHeight: 3000);

    test('fills the paper without cropping', () {
      expect(fit(600, 900), (width: 2000, height: 3000, turned: false));
      expect(fit(600, 600), (width: 2400, height: 2400, turned: false));
    });

    test('turns a landscape page on upright paper', () {
      expect(fit(900, 600), (width: 2000, height: 3000, turned: true));
    });
  });
}
