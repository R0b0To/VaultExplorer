/// A one-page PDF for keeping an armored age file on paper: a heading, the QR
/// code, how to get the file back, and the armored text itself for when the code
/// no longer scans. It holds ciphertext, plus whatever the user wrote in the
/// heading.
///
/// Only what this page needs of PDF is written here. The code and the armored
/// text are vectors (Courier is built into every reader, so no font is
/// embedded). The heading and instructions arrive as pictures, so that they can
/// be in any language the app draws.
library;

import 'dart:convert';
import 'dart:io' show zlib;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/qr_code.dart';

/// Page sizes in PDF points (1/72 inch).
enum PaperSize {
  a4(595.28, 841.89),
  letter(612, 792);

  const PaperSize(this.width, this.height);

  final double width;
  final double height;

  /// Letter where it is what printers hold, A4 everywhere else.
  static PaperSize forCountry(String? countryCode) =>
      const {'US', 'CA', 'MX'}.contains(countryCode) ? letter : a4;
}

/// Text already drawn to pixels: 8-bit grey, black on white, row by row.
class PdfTextImage {
  const PdfTextImage({
    required this.gray,
    required this.width,
    required this.height,
    required this.widthPt,
    required this.heightPt,
  });

  final Uint8List gray;
  final int width;
  final int height;

  /// The size on paper.
  final double widthPt;
  final double heightPt;
}

/// The margin on every side. Home printers cannot print much closer to the edge.
const double kPaperMargin = 36;

/// Where things go on the page, measured from its top left corner.
class PaperBackupLayout {
  const PaperBackupLayout({
    required this.qrTop,
    required this.qrSide,
    required this.instructionsTop,
    required this.textTop,
    required this.fontSize,
    required this.leading,
    required this.pictureScale,
  });

  final double qrTop;

  /// Includes the quiet zone.
  final double qrSide;
  final double instructionsTop;
  final double textTop;
  final double fontSize;
  final double leading;

  /// 1, or less when a tall heading has to shrink to leave the code its room.
  final double pictureScale;

  static const double _gap = 8;
  static const double _leadingFactor = 1.16;
  static const double _largestQr = 320;
  static const double _smallestFont = 6.5;

  /// The armored text is printed as large as it can be while the code keeps
  /// this much room.
  static const double _wantedQr = 250;

  /// Below this a full code (version 40) has modules too small to scan reliably.
  static const double smallestQr = 200;

  /// Throws [StateError] when [lineCount] lines and a readable code cannot share
  /// a page, which no armored file small enough for a QR code reaches.
  static PaperBackupLayout compute({
    required PaperSize paper,
    required double headerHeight,
    required double instructionsHeight,
    required int lineCount,
  }) {
    final page = paper.height - 2 * kPaperMargin - 3 * _gap;
    final forPictures = page - lineCount * _smallestFont * _leadingFactor - smallestQr;
    if (forPictures <= 0) {
      throw StateError('The backup does not fit on one page');
    }
    final pictureScale = math.min(1.0, forPictures / (headerHeight + instructionsHeight));
    final header = headerHeight * pictureScale;
    final instructions = instructionsHeight * pictureScale;

    final room = page - header - instructions;
    var fontSize = 8.5;
    while (fontSize > _smallestFont && room - lineCount * fontSize * _leadingFactor < _wantedQr) {
      fontSize -= 0.5;
    }
    final leading = fontSize * _leadingFactor;
    final qrSide = math.min(room - lineCount * leading, _largestQr);
    final qrTop = kPaperMargin + header + _gap;
    final instructionsTop = qrTop + qrSide + _gap;
    return PaperBackupLayout(
      qrTop: qrTop,
      qrSide: qrSide,
      instructionsTop: instructionsTop,
      textTop: instructionsTop + instructions + _gap,
      fontSize: fontSize,
      leading: leading,
      pictureScale: pictureScale,
    );
  }
}

/// Courier glyphs are all 0.6 em wide.
const double _courierAdvance = 0.6;

Uint8List buildPaperBackupPdf({
  required PaperSize paper,
  required PdfTextImage header,
  required PdfTextImage instructions,
  required QrCode code,
  required String armored,
}) {
  final lines = const LineSplitter().convert(armored.trim());
  if (lines.any((line) => line.codeUnits.any((c) => c < 0x20 || c > 0x7E))) {
    throw ArgumentError.value(armored, 'armored', 'Not printable ASCII');
  }
  final layout = PaperBackupLayout.compute(
    paper: paper,
    headerHeight: header.heightPt,
    instructionsHeight: instructions.heightPt,
    lineCount: lines.length,
  );

  final content = StringBuffer();
  String n(double value) => value.toStringAsFixed(3);

  // PDF measures from the bottom left corner; the layout from the top left.
  void image(String name, PdfTextImage picture, double top) {
    final width = picture.widthPt * layout.pictureScale;
    final height = picture.heightPt * layout.pictureScale;
    content.writeln(
      'q ${n(width)} 0 0 ${n(height)} ${n((paper.width - width) / 2)} '
      '${n(paper.height - top - height)} cm /$name Do Q',
    );
  }

  image('Head', header, kPaperMargin);
  image('How', instructions, layout.instructionsTop);

  // One path for the whole code, filled once, so no hairlines show between rows.
  const quiet = 4;
  final module = layout.qrSide / (code.size + quiet * 2);
  final qrLeft = (paper.width - layout.qrSide) / 2;
  content.writeln('0 g');
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      if (!code.isDark(x, y)) continue;
      var end = x + 1;
      while (end < code.size && code.isDark(end, y)) {
        end++;
      }
      content.writeln(
        '${n(qrLeft + (x + quiet) * module)} '
        '${n(paper.height - layout.qrTop - (y + quiet + 1) * module)} '
        '${n((end - x) * module)} ${n(module)} re',
      );
      x = end - 1;
    }
  }
  content.writeln('f');

  final longest = lines.fold<int>(0, (most, line) => math.max(most, line.length));
  final textLeft = (paper.width - longest * _courierAdvance * layout.fontSize) / 2;
  content
    ..writeln('BT /F1 ${n(layout.fontSize)} Tf ${n(layout.leading)} TL')
    ..writeln('${n(textLeft)} ${n(paper.height - layout.textTop - layout.fontSize)} Td');
  for (var i = 0; i < lines.length; i++) {
    final escaped = lines[i].replaceAll(r'\', r'\\').replaceAll('(', r'\(').replaceAll(')', r'\)');
    content.writeln('${i == 0 ? '' : 'T* '}($escaped) Tj');
  }
  content.writeln('ET');

  final pdf = _PdfWriter();
  pdf.object('<< /Type /Catalog /Pages 2 0 R >>');
  pdf.object('<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
  pdf.object(
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${paper.width} ${paper.height}] '
    '/Resources << /Font << /F1 5 0 R >> /XObject << /Head 6 0 R /How 7 0 R >> >> '
    '/Contents 4 0 R >>',
  );
  pdf.stream('', latin1.encode(content.toString()));
  pdf.object('<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>');
  for (final picture in [header, instructions]) {
    if (picture.gray.length != picture.width * picture.height) {
      throw ArgumentError('A text picture does not match its size');
    }
    pdf.stream(
      '/Type /XObject /Subtype /Image /Width ${picture.width} /Height ${picture.height} '
      '/ColorSpace /DeviceGray /BitsPerComponent 8 /Interpolate true',
      picture.gray,
    );
  }
  return pdf.finish();
}

/// Objects numbered in the order they are added, then the cross-reference table
/// that says where each one starts.
class _PdfWriter {
  _PdfWriter() {
    // The comment's high bytes mark the file as binary.
    _write('%PDF-1.4\n');
    _bytes.add(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  }

  final BytesBuilder _bytes = BytesBuilder();
  final List<int> _offsets = [];

  void _write(String text) => _bytes.add(latin1.encode(text));

  void _begin() {
    _offsets.add(_bytes.length);
    _write('${_offsets.length} 0 obj\n');
  }

  void object(String body) {
    _begin();
    _write('$body\nendobj\n');
  }

  void stream(String entries, List<int> data) {
    final packed = zlib.encode(data);
    _begin();
    _write('<< $entries /Filter /FlateDecode /Length ${packed.length} >>\nstream\n');
    _bytes.add(packed);
    _write('\nendstream\nendobj\n');
  }

  Uint8List finish() {
    final xref = _bytes.length;
    _write('xref\n0 ${_offsets.length + 1}\n0000000000 65535 f \n');
    for (final offset in _offsets) {
      _write('${offset.toString().padLeft(10, '0')} 00000 n \n');
    }
    _write('trailer\n<< /Size ${_offsets.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
    return _bytes.takeBytes();
  }
}
