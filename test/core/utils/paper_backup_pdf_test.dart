import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/paper_backup_pdf.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';

PdfTextImage _picture(double widthPt, double heightPt) {
  final width = widthPt.round(), height = heightPt.round();
  return PdfTextImage(
    gray: Uint8List(width * height)..fillRange(0, width * height, 255),
    width: width,
    height: height,
    widthPt: widthPt,
    heightPt: heightPt,
  );
}

/// The largest block a QR code takes: 45 lines of base64 between the markers.
final _largest = [
  '-----BEGIN AGE ENCRYPTED FILE-----',
  for (var i = 0; i < 44; i++) 'A' * 64,
  'A' * 24,
  '-----END AGE ENCRYPTED FILE-----',
  '',
].join('\n');

void main() {
  Uint8List build(PaperSize paper, {double header = 60, String? armored}) => buildPaperBackupPdf(
    paper: paper,
    header: _picture(500, header),
    instructions: _picture(500, 40),
    code: QrCode.encode((armored ?? _largest).codeUnits)!,
    armored: armored ?? _largest,
  );

  test('writes a one-page PDF whose cross-reference table points at its objects', () {
    final bytes = build(PaperSize.a4);
    final text = latin1.decode(bytes);
    expect(text.startsWith('%PDF-1.4\n'), isTrue);
    expect(text.endsWith('%%EOF\n'), isTrue);
    expect(text.contains('/Count 1'), isTrue);

    final xref = int.parse(RegExp(r'startxref\n(\d+)\n').firstMatch(text)!.group(1)!);
    expect(text.substring(xref, xref + 4), 'xref');
    final offsets = RegExp(r'(\d{10}) 00000 n ').allMatches(text).map((m) => int.parse(m.group(1)!)).toList();
    expect(offsets, hasLength(7));
    for (var i = 0; i < offsets.length; i++) {
      expect(text.substring(offsets[i]).startsWith('${i + 1} 0 obj\n'), isTrue);
    }
  });

  test('the largest backup fits one page on both sizes, under any heading', () {
    for (final paper in PaperSize.values) {
      for (final header in [40.0, 120.0, 400.0]) {
        final layout = PaperBackupLayout.compute(
          paper: paper,
          headerHeight: header,
          instructionsHeight: 45,
          lineCount: 47,
        );
        expect(layout.qrSide >= PaperBackupLayout.smallestQr - 0.01, isTrue);
        final bottom = layout.textTop + 47 * layout.leading;
        expect(bottom <= paper.height - kPaperMargin + 0.01, isTrue);
        expect(build(paper, header: header), isNotNull);
      }
    }
  });

  test('a normal heading is not shrunk', () {
    final layout = PaperBackupLayout.compute(
      paper: PaperSize.a4,
      headerHeight: 70,
      instructionsHeight: 40,
      lineCount: 10,
    );
    expect(layout.pictureScale, 1.0);
    expect(layout.fontSize, 8.5);
  });

  test('refuses what cannot be a page', () {
    expect(
      () => PaperBackupLayout.compute(
        paper: PaperSize.letter,
        headerHeight: 40,
        instructionsHeight: 40,
        lineCount: 200,
      ),
      throwsStateError,
    );
    expect(() => build(PaperSize.a4, armored: 'not ascii: é'), throwsArgumentError);
  });

  test('letter only where it is the usual paper', () {
    expect(PaperSize.forCountry('US'), PaperSize.letter);
    expect(PaperSize.forCountry('IT'), PaperSize.a4);
    expect(PaperSize.forCountry(null), PaperSize.a4);
  });
}
