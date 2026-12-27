import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/widgets/pdf_page_text.dart';

/// Lays [lines] out as fixed-width text: each character 0.02 wide, each line 0.05 tall and 0.1 apart. A line ending in
/// "\u0002" is a word split over two lines, which PDFium reports without a line break.
PdfPageText _page(List<String> lines) {
  final chars = <int>[];
  final boxes = <double>[];
  for (var n = 0; n < lines.length; n++) {
    final top = 0.1 + n * 0.1;
    final line = lines[n];
    for (var i = 0; i < line.length; i++) {
      chars.add(line.codeUnitAt(i));
      boxes.addAll([0.1 + i * 0.02, top, 0.12 + i * 0.02, top + 0.05]);
    }
    if (n < lines.length - 1 && !line.endsWith('\u0002')) {
      chars.addAll([0x0D, 0x0A]);
      boxes.addAll(List.filled(8, 0));
    }
  }
  return PdfPageText(Int32List.fromList(chars), Float32List.fromList(boxes));
}

void main() {
  final page = _page(['Hello big', 'World, an exam\u0002', 'ple.']);

  List<String> found(String query) => [
    for (final r in page.find(PdfPageText.foldQuery(query)))
      page.textBetween(r.start, r.end),
  ];

  test('search ignores case, spans line breaks and joins split words', () {
    expect(found('hello'), ['Hello']);
    expect(found('BIG   world'), ['big\nWorld']);
    expect(found('example'), ['example']);
    expect(found('absent'), isEmpty);
    expect(found('   '), isEmpty);
  });

  test('copied text has plain line breaks and no split marks', () {
    expect(page.textBetween(0, page.length), 'Hello big\nWorld, an example.');
  });

  test('a word split over two lines is still two lines on screen', () {
    expect(page.lines.length, 3);
    expect(page.rectsBetween(0, page.length).length, 3);
  });

  test('pointing finds carets, words and lines', () {
    // Over the second half of the "e" in "Hello".
    expect(page.caretAt(0.135, 0.12), 2);
    expect(page.charAt(0.135, 0.12), 1);
    expect(page.charAt(0.9, 0.9), isNull);

    final word = page.wordAt(1);
    expect(page.textBetween(word.start, word.end), 'Hello');
    final line = page.lineAt(1);
    expect(page.textBetween(line.start, line.end), 'Hello big');
  });

  test('a page without text has no caret', () {
    expect(PdfPageText.empty().caretAt(0.5, 0.5), isNull);
    expect(PdfPageText.empty().wordAt(0), (start: 0, end: 0));
  });

  test('positions order by page, then by character', () {
    expect(
      const PdfTextPosition(0, 9).compareTo(const PdfTextPosition(1, 0)),
      isNegative,
    );
    expect(const PdfTextPosition(1, 2), const PdfTextPosition(1, 2));
  });
}
