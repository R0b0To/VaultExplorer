import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';

/// The most matches a search keeps. A one-letter query in a long document
/// would otherwise mark tens of thousands of places nobody will step through.
const int kRtfSearchMaxMatches = 10000;

/// The text of a run as the viewer draws it. Search offsets are offsets into
/// this, so a match can be highlighted without mapping back and forth.
///
/// Flutter draws a tab as a single space; the viewer widens it so
/// tab-separated columns stay apart.
String rtfDisplayText(RtfText run) => run.text.replaceAll('\t', '    ');

/// One occurrence of the query: [start] to [end] in the paragraph's display
/// text (all its text runs joined, pictures left out).
class RtfSearchMatch {
  const RtfSearchMatch({
    required this.index,
    required this.blockIndex,
    required this.start,
    required this.end,
  });

  /// Position among all the document's matches, in reading order.
  final int index;

  /// The top-level block (paragraph or table) the match is in.
  final int blockIndex;
  final int start;
  final int end;
}

/// Every occurrence of a query in a document.
///
/// A match may run across text of different styles ("**bold** word" finds
/// "bold word"): each paragraph is searched as one string, not run by run.
/// It never crosses a paragraph or a table cell.
class RtfSearchResult {
  RtfSearchResult._(this.query, this.caseSensitive, this.matches, this._byParagraph, this.truncated);

  /// No query, so no matches.
  static final RtfSearchResult none = RtfSearchResult._('', false, const [], Map.identity(), false);

  final String query;
  final bool caseSensitive;

  /// In reading order: top to bottom, and within a table row by row, cell by
  /// cell.
  final List<RtfSearchMatch> matches;

  /// True when the document held more than [kRtfSearchMaxMatches] matches and
  /// the rest were left out.
  final bool truncated;

  // By identity: two paragraphs with the same content are still two places.
  final Map<RtfParagraph, List<RtfSearchMatch>> _byParagraph;

  bool get isEmpty => matches.isEmpty;
  int get length => matches.length;

  /// The matches inside [paragraph], in order; empty when it has none.
  List<RtfSearchMatch> matchesIn(RtfParagraph paragraph) => _byParagraph[paragraph] ?? const [];

  /// Searches [document] for [query]. An empty query finds nothing.
  ///
  /// The query is taken literally (no wildcards). Unless [caseSensitive], case
  /// is ignored by Unicode's rules, so `É` finds `é`.
  factory RtfSearchResult.find(RtfDocument document, String query, {bool caseSensitive = false}) {
    if (query.isEmpty) return none;
    final pattern = RegExp(RegExp.escape(query), caseSensitive: caseSensitive, unicode: true);
    final matches = <RtfSearchMatch>[];
    final byParagraph = Map<RtfParagraph, List<RtfSearchMatch>>.identity();
    var truncated = false;

    void searchParagraph(RtfParagraph paragraph, int blockIndex) {
      if (truncated) return;
      final text = StringBuffer();
      for (final inline in paragraph.inlines) {
        if (inline is RtfText) text.write(rtfDisplayText(inline));
      }
      if (text.isEmpty) return;
      List<RtfSearchMatch>? mine;
      for (final m in pattern.allMatches(text.toString())) {
        if (matches.length >= kRtfSearchMaxMatches) {
          truncated = true;
          break;
        }
        final match = RtfSearchMatch(index: matches.length, blockIndex: blockIndex, start: m.start, end: m.end);
        matches.add(match);
        (mine ??= byParagraph[paragraph] = []).add(match);
      }
    }

    final blocks = document.blocks;
    for (var i = 0; i < blocks.length && !truncated; i++) {
      switch (blocks[i]) {
        case final RtfParagraph paragraph:
          searchParagraph(paragraph, i);
        case final RtfTable table:
          for (final row in table.rows) {
            for (final cell in row.cells) {
              for (final paragraph in cell.paragraphs) {
                searchParagraph(paragraph, i);
              }
            }
          }
      }
    }
    return RtfSearchResult._(query, caseSensitive, List.unmodifiable(matches), byParagraph, truncated);
  }
}
