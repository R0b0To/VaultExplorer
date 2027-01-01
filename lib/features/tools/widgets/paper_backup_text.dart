import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/paper_backup_pdf.dart';

/// One paragraph of the printed page; [size] is in points.
typedef PaperParagraph = ({String text, double size, FontWeight weight, int maxLines});

/// Pixels per point: 288 dots an inch, sharp on any home printer.
const double _scale = 4;

/// Draws [paragraphs] black on white, [widthPt] wide, with the fonts the app
/// itself draws with, so that every script it can show also prints. Empty
/// paragraphs are left out.
Future<PdfTextImage> drawPaperText(
  List<PaperParagraph> paragraphs, {
  required double widthPt,
  required TextDirection textDirection,
  required Locale locale,
}) async {
  const spacing = 4.0;
  final painters = [
    for (final paragraph in paragraphs)
      if (paragraph.text.isNotEmpty)
        TextPainter(
          text: TextSpan(
            text: paragraph.text,
            style: TextStyle(
              color: const Color(0xFF000000),
              fontSize: paragraph.size,
              fontWeight: paragraph.weight,
              height: 1.3,
            ),
          ),
          textDirection: textDirection,
          locale: locale,
          maxLines: paragraph.maxLines,
          ellipsis: '…',
        )..layout(minWidth: widthPt, maxWidth: widthPt),
  ];

  final heightPt = painters.fold<double>(0, (sum, painter) => sum + painter.height) +
      spacing * math.max(0, painters.length - 1);
  final width = (widthPt * _scale).ceil();
  final height = math.max(1, (heightPt * _scale).ceil());

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = const Color(0xFFFFFFFF),
    )
    ..scale(_scale);
  var top = 0.0;
  for (final painter in painters) {
    painter.paint(canvas, Offset(0, top));
    top += painter.height + spacing;
    painter.dispose();
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  // Black on white: any one colour channel is the grey value.
  final gray = Uint8List(width * height);
  for (var i = 0; i < gray.length; i++) {
    gray[i] = rgba.getUint8(i * 4);
  }
  picture.dispose();
  image.dispose();
  return PdfTextImage(
    gray: gray,
    width: width,
    height: height,
    widthPt: width / _scale,
    heightPt: height / _scale,
  );
}
