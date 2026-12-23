import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_parser.dart';

RtfDocument parse(String source) =>
    parseRtf(Uint8List.fromList(latin1.encode(source)));

List<RtfParagraph> paragraphs(RtfDocument doc) =>
    doc.blocks.whereType<RtfParagraph>().toList();

List<RtfText> runs(RtfParagraph p) => p.inlines.whereType<RtfText>().toList();

// A 1x1 PNG.
const _pngHex =
    '89504e470d0a1a0a0000000d4948445200000001000000010806000000'
    '1f15c4890000000d49444154789c6360000002000001e221bc330000000049454e44ae426082';

void main() {
  group('header', () {
    test('rejects bytes that are not RTF', () {
      expect(() => parse('Hello'), throwsA(isA<RtfFormatException>()));
      expect(() => parse(''), throwsA(isA<RtfFormatException>()));
      expect(() => parse('{\\html}'), throwsA(isA<RtfFormatException>()));
    });

    test('accepts a byte-order mark and leading whitespace', () {
      final bytes = Uint8List.fromList([
        0xEF, 0xBB, 0xBF, 0x0A, ...latin1.encode('{\\rtf1 Hi}'),
      ]);
      expect(looksLikeRtf(bytes), isTrue);
      expect(parseRtf(bytes).toPlainText().trim(), 'Hi');
    });
  });

  group('text and paragraphs', () {
    test('plain text, paragraph breaks and ignored line endings', () {
      final doc = parse('{\\rtf1\\ansi One\\par Two\r\nstill two\\par}');
      expect(paragraphs(doc).map((p) => p.plainText), ['One', 'Twostill two']);
    });

    test('text after the last \\par is kept', () {
      final doc = parse('{\\rtf1 One\\par Two}');
      expect(paragraphs(doc).map((p) => p.plainText), ['One', 'Two']);
    });

    test('empty paragraphs are kept as blank lines', () {
      final doc = parse('{\\rtf1 A\\par\\par B\\par}');
      expect(paragraphs(doc).map((p) => p.plainText), ['A', '', 'B']);
    });

    test('escaped braces and backslash, and special characters', () {
      final doc = parse(
        '{\\rtf1 a\\{b\\}c\\\\d\\~e\\_f\\-g \\emdash  \\bullet  '
        '\\lquote x\\rquote  \\ldblquote y\\rdblquote\\tab z\\line w}',
      );
      expect(
        paragraphs(doc).single.plainText,
        'a{b}c\\d\u00A0e\u2011fg \u2014 \u2022 \u2018x\u2019 \u201Cy\u201D\tz\nw',
      );
    });

    test('unknown control words are ignored, their space consumed', () {
      final doc = parse('{\\rtf1\\foo12 \\barbaz Hello\\qux-3 !}');
      expect(paragraphs(doc).single.plainText, 'Hello!');
    });

    test('text after the closing brace is ignored', () {
      final doc = parse('{\\rtf1 Body}trailing junk {\\b more}');
      expect(doc.toPlainText().trim(), 'Body');
    });

    test('a truncated document is read as far as it goes', () {
      final doc = parse('{\\rtf1 {\\b Bold and {\\i cut');
      expect(paragraphs(doc).single.plainText, 'Bold and cut');
    });
  });

  group('character formatting', () {
    test('bold, italic, underline, strike toggle on and off', () {
      final doc = parse(
        '{\\rtf1 a\\b b\\i c\\b0 d\\i0\\ul e\\ulnone\\strike f\\strike0 g}',
      );
      final r = runs(paragraphs(doc).single);
      expect(r.map((x) => x.text), ['a', 'b', 'c', 'd', 'e', 'f', 'g']);
      expect(r[1].style.bold, isTrue);
      expect(r[2].style.bold && r[2].style.italic, isTrue);
      expect(r[3].style.bold, isFalse);
      expect(r[3].style.italic, isTrue);
      expect(r[4].style.underline, isTrue);
      expect(r[5].style.strikethrough, isTrue);
      expect(r[6].style, const RtfCharStyle());
    });

    test('formatting ends with its group', () {
      final doc = parse('{\\rtf1 a{\\b b}c}');
      final r = runs(paragraphs(doc).single);
      expect(r.map((x) => x.style.bold), [false, true, false]);
    });

    test('font size, colours and highlight', () {
      final doc = parse(
        '{\\rtf1{\\colortbl;\\red255\\green0\\blue0;\\red0\\green0\\blue255;}'
        '\\fs48\\cf1 red\\cf0\\highlight2 marked\\highlight0\\plain  plain}',
      );
      final r = runs(paragraphs(doc).single);
      expect(r[0].style.fontSizeHalfPoints, 48);
      expect(r[0].style.color, 0xFF0000);
      expect(r[1].style.color, isNull);
      expect(r[1].style.background, 0x0000FF);
      expect(r[2].style, const RtfCharStyle());
    });

    test('superscript and subscript exclude each other', () {
      final doc = parse('{\\rtf1 x\\super 2\\sub i\\nosupersub y}');
      final r = runs(paragraphs(doc).single);
      expect(r[1].style.superscript, isTrue);
      expect(r[2].style.subscript, isTrue);
      expect(r[2].style.superscript, isFalse);
      expect(r[3].style.subscript, isFalse);
    });

    test('hidden text is left out; \\caps upper-cases', () {
      final doc = parse('{\\rtf1 a{\\v secret}b{\\caps shout}}');
      expect(paragraphs(doc).single.plainText, 'abSHOUT');
    });

    test('a fixed-pitch font marks its runs monospace', () {
      final doc = parse(
        '{\\rtf1\\deff0{\\fonttbl{\\f0\\fswiss Arial;}{\\f1\\fmodern Courier New;}}'
        'a\\f1 b\\f0 c}',
      );
      final r = runs(paragraphs(doc).single);
      expect(r.map((x) => x.style.monospace), [false, true, false]);
    });
  });

  group('character sets', () {
    test("\\'hh uses the document code page", () {
      expect(
        paragraphs(parse("{\\rtf1\\ansi\\ansicpg1252 caf\\'e9 \\'80}"))
            .single
            .plainText,
        'caf\u00E9 \u20AC',
      );
      expect(
        paragraphs(parse("{\\rtf1\\ansi\\ansicpg1251 \\'cf\\'f0\\'e8}"))
            .single
            .plainText,
        '\u041F\u0440\u0438',
      );
    });

    test("a font's \\fcharset overrides the document code page", () {
      final doc = parse(
        '{\\rtf1\\ansi\\ansicpg1252{\\fonttbl{\\f0\\fcharset0 Arial;}'
        "{\\f1\\fcharset161 Arial Greek;}}\\f0 \\'e1\\f1 \\'e1}",
      );
      expect(paragraphs(doc).single.plainText, '\u00E1\u03B1');
    });

    test('raw high bytes are decoded like \\\'hh', () {
      final bytes = Uint8List.fromList([
        ...latin1.encode('{\\rtf1\\ansi\\ansicpg1250 '),
        0x9A, // š in cp1250
        ...latin1.encode('}'),
      ]);
      expect(parseRtf(bytes).toPlainText().trim(), '\u0161');
    });

    test('\\u drops its fallback characters, as many as \\uc says', () {
      expect(
        paragraphs(parse('{\\rtf1 a\\u8364?b}')).single.plainText,
        'a\u20ACb',
      );
      expect(
        paragraphs(parse("{\\rtf1\\uc2 a\\u26085\\'93\\'fab}")).single.plainText,
        'a\u65E5b',
      );
      expect(
        paragraphs(parse('{\\rtf1\\uc0 a\\u8364 b}')).single.plainText,
        'a\u20ACb',
      );
    });

    test('negative \\u values and surrogate pairs', () {
      // U+1F600 as two \u halves, each with a fallback.
      final doc = parse('{\\rtf1 \\u-10179?\\u-8704?}');
      expect(paragraphs(doc).single.plainText, '\u{1F600}');
    });

    test('a control word right after \\u is not eaten as its fallback', () {
      final doc = parse('{\\rtf1 a\\u8212\\par b}');
      expect(paragraphs(doc).map((p) => p.plainText), ['a\u2014', 'b']);
    });

    test('\\upr shows only its Unicode half', () {
      final doc = parse(
        '{\\rtf1 a{\\upr{old}{\\*\\ud{new}}}b}',
      );
      expect(paragraphs(doc).single.plainText, 'anewb');
    });

    test('double-byte text without \\u stays in step', () {
      // Two Shift-JIS characters (4 bytes) then ASCII; the trail byte 0x7B
      // would be read as a brace if the pair were not kept together.
      final doc = parse(
        '{\\rtf1{\\fonttbl{\\f0\\fcharset128 MS Mincho;}}'
        "\\f0 \\'93\\'fa\\'83\\'7bok \\'b1}",
      );
      expect(paragraphs(doc).single.plainText, '\uFFFD\uFFFDok \uFF71');
    });
  });

  group('paragraph formatting', () {
    test('alignment, indents and spacing; \\pard resets', () {
      final doc = parse(
        '{\\rtf1\\qc\\li720\\fi-360\\ri100\\sb120\\sa240 A\\par\\pard B\\par}',
      );
      final p = paragraphs(doc);
      expect(p[0].style.alignment, RtfAlignment.center);
      expect(p[0].style.leftIndent, 720);
      expect(p[0].style.firstLineIndent, -360);
      expect(p[0].style.rightIndent, 100);
      expect(p[0].style.spaceBefore, 120);
      expect(p[0].style.spaceAfter, 240);
      expect(p[1].style.alignment, RtfAlignment.left);
      expect(p[1].style.leftIndent, 0);
    });

    test('absurd indents are clamped', () {
      final doc = parse('{\\rtf1\\li999999999 A\\par}');
      expect(paragraphs(doc).single.style.leftIndent, lessThanOrEqualTo(31680));
    });

    test('right-to-left paragraphs are marked', () {
      final doc = parse('{\\rtf1\\rtlpar A\\par\\ltrpar B\\par}');
      expect(paragraphs(doc).map((p) => p.style.rightToLeft), [true, false]);
    });
  });

  group('lists', () {
    test('Word list text becomes the marker', () {
      final doc = parse(
        '{\\rtf1{\\fonttbl{\\f0 Arial;}{\\f3\\fcharset2 Symbol;}}'
        "{\\listtext\\f3\\'b7\\tab}\\ls1\\li720\\fi-360 First\\par"
        '{\\listtext\\tab 2.\\tab}Second\\par Plain\\par}',
      );
      final p = paragraphs(doc);
      expect(p[0].listMarker, '\u2022');
      expect(p[0].plainText, '\u2022 First');
      expect(p[1].listMarker, '2.');
      expect(p[2].listMarker, isNull);
    });

    test('Symbol bullets written as private-use \\u are mapped too', () {
      final doc = parse(
        '{\\rtf1{\\fonttbl{\\f3\\fcharset2 Symbol;}}'
        "{\\listtext\\f3\\u-3913\\'b7\\tab}Item\\par}",
      );
      expect(paragraphs(doc).single.listMarker, '\u2022');
    });

    test('old-style \\pntext markers and skipped \\*\\pn definitions', () {
      final doc = parse(
        '{\\rtf1{\\pntext 1.\\tab}{\\*\\pn\\pnlvlbody\\pndec{\\pntxta .}}Item\\par}',
      );
      final p = paragraphs(doc).single;
      expect(p.listMarker, '1.');
      expect(runs(p).single.text, 'Item');
    });
  });

  group('destinations', () {
    test('font table, style sheet, info and unknown \\* groups show nothing', () {
      final doc = parse(
        '{\\rtf1{\\fonttbl{\\f0 Arial;}}{\\stylesheet{\\s0 Normal;}}'
        '{\\info{\\title Secret title}{\\author Me}}'
        '{\\*\\generator Riched20;}{\\*\\unknowndest{nested} text}'
        '{\\header Head}{\\footer Foot}{\\footnote Note}Body}',
      );
      expect(doc.toPlainText().trim(), 'Body');
    });

    test('hyperlink fields keep their text and carry the target', () {
      final doc = parse(
        '{\\rtf1 See {\\field{\\*\\fldinst{HYPERLINK "https://example.org/a b"}}'
        '{\\fldrslt{\\ul\\cf1 the site}}} now}',
      );
      final r = runs(paragraphs(doc).single);
      expect(r.map((x) => x.text).join(), 'See the site now');
      final linked = r.where((x) => x.style.link != null).toList();
      expect(linked.single.text, 'the site');
      expect(linked.single.style.link, 'https://example.org/a b');
      expect(r.last.style.link, isNull);
    });

    test('other fields show their result without a link', () {
      final doc = parse(
        '{\\rtf1 Page {\\field{\\*\\fldinst PAGE}{\\fldrslt 3}}}',
      );
      final r = runs(paragraphs(doc).single);
      expect(r.map((x) => x.text).join(), 'Page 3');
      expect(r.every((x) => x.style.link == null), isTrue);
    });

    test('embedded objects are never decoded; their result text shows', () {
      final doc = parse(
        '{\\rtf1 a{\\object\\objemb{\\*\\objclass Equation.3}'
        '{\\*\\objdata 0105000002000000}{\\result shown}}b}',
      );
      expect(paragraphs(doc).single.plainText, 'ashownb');
    });
  });

  group('pictures', () {
    test('a PNG is decoded from hex, with its goal size', () {
      final doc = parse(
        '{\\rtf1 a{\\pict\\pngblip\\picwgoal1500\\pichgoal3000\\picscalex50 '
        '${_pngHex.substring(0, 20)}\r\n${_pngHex.substring(20)}}b}',
      );
      final p = paragraphs(doc).single;
      final image = p.inlines.whereType<RtfImage>().single;
      expect(image.format, RtfImageFormat.png);
      expect(image.bytes.length, _pngHex.length ~/ 2);
      expect(image.bytes.sublist(1, 4), latin1.encode('PNG'));
      expect(image.widthTwips, 750);
      expect(image.heightTwips, 3000);
      expect(p.plainText, 'ab');
    });

    test('\\bin data is taken raw and never parsed as RTF', () {
      final png = <int>[
        for (var i = 0; i < _pngHex.length; i += 2)
          int.parse(_pngHex.substring(i, i + 2), radix: 16),
      ];
      // Raw bytes containing braces and a backslash after the PNG.
      final payload = [...png, 0x7D, 0x7B, 0x5C, 0x7D];
      final bytes = Uint8List.fromList([
        ...latin1.encode('{\\rtf1 a{\\pict\\pngblip\\bin${payload.length} '),
        ...payload,
        ...latin1.encode('}b}'),
      ]);
      final p = paragraphs(parseRtf(bytes)).single;
      expect(p.inlines.whereType<RtfImage>().single.bytes, payload);
      expect(p.plainText, 'ab');
    });

    test('metafiles and mislabelled data become placeholders', () {
      final doc = parse(
        '{\\rtf1{\\pict\\wmetafile8 0100090000}{\\pict\\pngblip 00112233}}',
      );
      final images = paragraphs(doc).single.inlines.whereType<RtfImage>();
      expect(images.map((i) => i.format), [
        RtfImageFormat.unsupported,
        RtfImageFormat.unsupported,
      ]);
      expect(images.every((i) => i.bytes.isEmpty), isTrue);
    });

    test('Word writes each picture twice; only \\shppict is kept', () {
      final doc = parse(
        '{\\rtf1{\\*\\shppict{\\pict\\pngblip $_pngHex}}'
        '{\\nonshppict{\\pict\\wmetafile8 0100}}}',
      );
      final images = paragraphs(doc).single.inlines.whereType<RtfImage>();
      expect(images.single.format, RtfImageFormat.png);
    });
  });

  group('tables', () {
    test('rows, cells and cell edges', () {
      final doc = parse(
        '{\\rtf1 Before\\par'
        '\\trowd\\cellx1000\\cellx3000\\intbl A\\cell B1\\par B2\\cell\\row'
        '\\trowd\\cellx1000\\cellx3000\\intbl C\\cell\\cell\\row'
        '\\pard After\\par}',
      );
      expect(doc.blocks.length, 3);
      final table = doc.blocks[1] as RtfTable;
      expect(table.rows.length, 2);
      expect(table.rows[0].cellRightEdges, [1000, 3000]);
      expect(table.rows[0].cells[0].paragraphs.single.plainText, 'A');
      expect(
        table.rows[0].cells[1].paragraphs.map((p) => p.plainText),
        ['B1', 'B2'],
      );
      expect(table.rows[1].cells.length, 2);
      expect(table.rows[1].cells[1].paragraphs.single.plainText, '');
      expect((doc.blocks[2] as RtfParagraph).plainText, 'After');
      expect(doc.toPlainText(), 'Before\nA\tB1 B2\nC\t\nAfter\n');
    });

    test('two tables separated by a paragraph stay separate', () {
      final doc = parse(
        '{\\rtf1\\trowd\\cellx1000\\intbl A\\cell\\row\\pard Mid\\par'
        '\\trowd\\cellx1000\\intbl B\\cell\\row\\pard}',
      );
      expect(doc.blocks.map((b) => b.runtimeType), [
        RtfTable,
        RtfParagraph,
        RtfTable,
      ]);
    });

    test('a table cut off before \\row is still shown', () {
      final doc = parse('{\\rtf1\\trowd\\cellx1000\\intbl A\\cell B');
      final table = doc.blocks.single as RtfTable;
      expect(
        table.rows.single.cells.map((c) => c.paragraphs.single.plainText),
        ['A', 'B'],
      );
    });
  });

  group('hostile input', () {
    test('groups nested past the limit are refused, not recursed into', () {
      final deep = '{\\rtf1 ${'{' * (kRtfMaxGroupDepth + 5)}x';
      expect(() => parse(deep), throwsA(isA<RtfFormatException>()));
    });

    test('nesting just under the limit is fine', () {
      final n = kRtfMaxGroupDepth - 2;
      final doc = parse('{\\rtf1 ${'{' * n}x${'}' * n}}');
      expect(doc.toPlainText().trim(), 'x');
    });

    test('\\bin with a huge or negative count cannot read past the end', () {
      expect(parse('{\\rtf1 a\\bin999999999 xyz}').toPlainText().trim(), 'a');
      expect(parse('{\\rtf1 a\\bin-5 b}').toPlainText().trim(), 'ab');
    });

    test('over-long control words and parameters do not hang or overflow', () {
      final doc = parse(
        '{\\rtf1 a\\${'x' * 500} b\\fs${'9' * 400} c\\u${'9' * 50} d}',
      );
      expect(doc.toPlainText(), contains('a'));
    });

    test("a dangling \\' or backslash at the end is harmless", () {
      expect(parse("{\\rtf1 a\\'").toPlainText().trim(), 'a');
      expect(parse("{\\rtf1 a\\'4").toPlainText().trim(), 'a4');
      expect(parse('{\\rtf1 a\\').toPlainText().trim(), 'a');
    });

    test('every byte value after the header parses without throwing', () {
      for (var seed = 0; seed < 40; seed++) {
        var x = 0x9E3779B9 ^ seed;
        final bytes = Uint8List(600);
        bytes.setAll(0, latin1.encode('{\\rtf1 '));
        for (var i = 7; i < bytes.length; i++) {
          x = (x * 1103515245 + 12345) & 0x7FFFFFFF;
          // Mostly structural characters, to reach deep into the parser.
          const pool = r'{}\\\\*' "'" 'abfiuprtcl0123456789 ;-';
          bytes[i] = (x >> 8) % 5 == 0
              ? (x >> 16) & 0xFF
              : pool.codeUnitAt((x >> 16) % pool.length);
        }
        try {
          parseRtf(bytes);
        } on RtfFormatException {
          // Refusing is fine; anything else is a bug.
        }
      }
    });
  });
}
