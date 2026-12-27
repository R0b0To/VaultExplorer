import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_parser.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_search.dart';

RtfDocument doc(String source) => parseRtf(Uint8List.fromList(latin1.encode(source)));

RtfParagraph para(String text) => RtfParagraph(inlines: [RtfText(text, const RtfCharStyle())]);

void main() {
  test('an empty query finds nothing', () {
    final result = RtfSearchResult.find(doc(r'{\rtf1 some text\par}'), '');
    expect(result.isEmpty, isTrue);
    expect(identical(result, RtfSearchResult.none), isTrue);
  });

  test('finds every occurrence, in reading order, ignoring case by default', () {
    final document = doc(r'{\rtf1 Cat and cat\par dog\par CAT\par}');
    final result = RtfSearchResult.find(document, 'cat');
    expect(result.length, 3);
    expect([for (final m in result.matches) m.index], [0, 1, 2]);
    expect([for (final m in result.matches) m.blockIndex], [0, 0, 2]);
    expect([for (final m in result.matches) (m.start, m.end)], [(0, 3), (8, 11), (0, 3)]);
  });

  test('case-sensitive search only finds the exact case', () {
    final document = doc(r'{\rtf1 Cat and cat\par CAT\par}');
    final result = RtfSearchResult.find(document, 'cat', caseSensitive: true);
    expect(result.length, 1);
    expect(result.matches.single.start, 8);
  });

  test('a match runs across differently styled text of one paragraph', () {
    final document = doc(r'{\rtf1 one {\b bold} word\par}');
    final result = RtfSearchResult.find(document, 'bold word');
    expect(result.length, 1);
    expect((result.matches.single.start, result.matches.single.end), (4, 13));
  });

  test('a match never crosses a paragraph', () {
    final document = doc(r'{\rtf1 end\par start\par}');
    expect(RtfSearchResult.find(document, 'endstart').isEmpty, isTrue);
    expect(RtfSearchResult.find(document, 'end start').isEmpty, isTrue);
  });

  test('the query is literal: pattern characters mean themselves', () {
    final document = doc(r'{\rtf1 a.c abc (x) [y] 1+1\par}');
    expect(RtfSearchResult.find(document, 'a.c').length, 1);
    expect(RtfSearchResult.find(document, '(x)').length, 1);
    expect(RtfSearchResult.find(document, '[y]').length, 1);
    expect(RtfSearchResult.find(document, '1+1').length, 1);
    expect(RtfSearchResult.find(document, '.*').isEmpty, isTrue);
  });

  test('case is ignored beyond ASCII, and offsets stay in the original text', () {
    final document = RtfDocument([para('É\u0130stanbul ÉCOLE école')]);
    final result = RtfSearchResult.find(document, 'école');
    expect(result.length, 2);
    expect([for (final m in result.matches) m.start], [10, 16]);
  });

  test('text in table cells is found, cell by cell, under the table block', () {
    final document = doc(
      r'{\rtf1 before\par'
      r'\trowd\cellx1000\cellx2000\intbl apple\cell pear\cell\row'
      r'\trowd\cellx1000\cellx2000\intbl plum\cell apple pie\cell\row'
      r'\pard apple\par}',
    );
    final result = RtfSearchResult.find(document, 'apple');
    expect(result.length, 3);
    expect([for (final m in result.matches) m.blockIndex], [1, 1, 2]);
  });

  test('offsets count a tab the way it is drawn', () {
    final document = RtfDocument([para('a\tb')]);
    final result = RtfSearchResult.find(document, 'b');
    expect(result.matches.single.start, 5);
    expect(rtfDisplayText(const RtfText('a\tb', RtfCharStyle())), 'a    b');
  });

  test('matchesIn gives a paragraph its own matches, by identity', () {
    final first = para('same text');
    final second = para('same text');
    final result = RtfSearchResult.find(RtfDocument([first, second]), 'same');
    expect(result.matchesIn(first).single.index, 0);
    expect(result.matchesIn(second).single.index, 1);
    expect(result.matchesIn(para('same text')), isEmpty);
  });

  test('stops at the cap and says so', () {
    final document = RtfDocument([
      for (var i = 0; i < 6; i++) para('a' * 2000),
    ]);
    final result = RtfSearchResult.find(document, 'a');
    expect(result.length, kRtfSearchMaxMatches);
    expect(result.truncated, isTrue);
    expect(RtfSearchResult.find(document, 'aa' * 10).truncated, isFalse);
  });
}
