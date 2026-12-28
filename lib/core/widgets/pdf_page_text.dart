/// The text of one PDF page as the desktop viewer selects, copies and searches it. Pure Dart: no widgets.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// A rectangle on a page, as fractions of the page from its top left.
typedef PdfRect = ({double left, double top, double right, double bottom});

/// Characters [start] up to (not including) [end] of one page.
typedef PdfTextRange = ({int start, int end});

/// A place between two characters of the document: before character [offset] of page [page].
class PdfTextPosition implements Comparable<PdfTextPosition> {
  const PdfTextPosition(this.page, this.offset);

  final int page;
  final int offset;

  @override
  int compareTo(PdfTextPosition other) => page != other.page
      ? page.compareTo(other.page)
      : offset.compareTo(other.offset);

  @override
  bool operator ==(Object other) =>
      other is PdfTextPosition && other.page == page && other.offset == offset;

  @override
  int get hashCode => Object.hash(page, offset);
}

// What PDFium puts where a word is split over two lines.
const int _splitWord = 0x02;
const int _noncharacter = 0xFFFE;

final RegExp _wordCharacter = RegExp(r"[\p{L}\p{M}\p{N}_'’]", unicode: true);

bool _isSpace(int c) =>
    c == 0x20 ||
    (c >= 0x09 && c <= 0x0D) ||
    c == 0xA0 ||
    (c >= 0x2000 && c <= 0x200B) ||
    c == 0x202F ||
    c == 0x3000;

/// Lower case, any run of white space as one space, and words split over two lines joined again. [owners] gets, for
/// each code unit of the result, the index in [characters] it came from.
String _fold(Iterable<int> characters, [List<int>? owners]) {
  final out = StringBuffer();
  var spaced = false;
  var split = false;
  var index = -1;
  for (final c in characters) {
    index++;
    if (c == _splitWord || c == _noncharacter) {
      split = true;
      continue;
    }
    if (_isSpace(c)) {
      if (spaced || (split && (c == 0x0A || c == 0x0D))) continue;
      out.write(' ');
      owners?.add(index);
      spaced = true;
      continue;
    }
    if (c < 0x20) continue;
    final lower = String.fromCharCode(c).toLowerCase();
    out.write(lower);
    for (var i = 0; owners != null && i < lower.length; i++) {
      owners.add(index);
    }
    spaced = false;
    split = false;
  }
  return out.toString();
}

class PdfPageText {
  /// [chars] holds one code point per character, [boxes] (if known) left, top, right, bottom for each.
  PdfPageText(this.chars, [this.boxes])
    : assert(boxes == null || boxes.length == chars.length * 4);

  factory PdfPageText.empty() => PdfPageText(Int32List(0), Float32List(0));

  final Int32List chars;
  final Float32List? boxes;

  int get length => chars.length;

  /// The form of a query that [find] takes.
  static String foldQuery(String query) => _fold(query.runes);

  late final List<int> _owners = [];
  late final String _searchable = _fold(chars, _owners);

  /// Every place [folded] (see [foldQuery]) occurs, not overlapping.
  List<PdfTextRange> find(String folded) {
    if (folded.trim().isEmpty) return const [];
    final text = _searchable;
    final found = <PdfTextRange>[];
    var from = 0;
    while (true) {
      final at = text.indexOf(folded, from);
      if (at < 0) return found;
      found.add((start: _owners[at], end: _owners[at + folded.length - 1] + 1));
      from = at + folded.length;
    }
  }

  /// The characters of [start]..[end] as they are copied.
  String textBetween(int start, int end) {
    final out = StringBuffer();
    final last = math.min(end, length);
    for (var i = math.max(0, start); i < last; i++) {
      final c = chars[i];
      if (c == _noncharacter ||
          c == 0x0D ||
          (c < 0x20 && c != 0x09 && c != 0x0A)) {
        continue;
      }
      out.writeCharCode(c);
    }
    return out.toString();
  }

  bool _placed(int i) {
    final b = boxes;
    return b != null && b[i * 4 + 2] > b[i * 4] && b[i * 4 + 3] > b[i * 4 + 1];
  }

  PdfRect _box(int i) {
    final b = boxes!;
    return (
      left: b[i * 4],
      top: b[i * 4 + 1],
      right: b[i * 4 + 2],
      bottom: b[i * 4 + 3],
    );
  }

  static PdfRect _join(PdfRect a, PdfRect b) => (
    left: math.min(a.left, b.left),
    top: math.min(a.top, b.top),
    right: math.max(a.right, b.right),
    bottom: math.max(a.bottom, b.bottom),
  );

  /// The lines of the page, in reading order. A line ends at a line break, or where the next character is no longer
  /// level with it (a word split over two lines has no break of its own).
  late final List<PdfTextRange> lines = _findLines();

  List<PdfTextRange> _findLines() {
    final found = <PdfTextRange>[];
    var start = 0;
    PdfRect? band;
    for (var i = 0; i < length; i++) {
      if (_placed(i)) {
        final box = _box(i);
        final line = band;
        if (line != null) {
          final overlap =
              math.min(line.bottom, box.bottom) - math.max(line.top, box.top);
          if (overlap <
              0.5 * math.min(line.bottom - line.top, box.bottom - box.top)) {
            found.add((start: start, end: i));
            start = i;
            band = null;
          }
        }
        band = band == null ? box : _join(band, box);
      }
      if (chars[i] == 0x0A) {
        found.add((start: start, end: i + 1));
        start = i + 1;
        band = null;
      }
    }
    if (start < length) found.add((start: start, end: length));
    return found;
  }

  late final List<PdfRect?> _lineBounds = [
    for (final line in lines)
      [
        for (var i = line.start; i < line.end; i++)
          if (_placed(i)) _box(i),
      ].fold<PdfRect?>(null, (all, box) => all == null ? box : _join(all, box)),
  ];

  /// [line] without the line break at its end.
  PdfTextRange _trimmed(PdfTextRange line) {
    var end = line.end;
    while (end > line.start &&
        (chars[end - 1] == 0x0A || chars[end - 1] == 0x0D)) {
      end--;
    }
    return (start: line.start, end: end);
  }

  /// The caret nearest to a point of the page, or null on a page with no text to point at.
  int? caretAt(double x, double y) {
    var best = -1;
    var bestScore = double.infinity;
    for (var n = 0; n < lines.length; n++) {
      final r = _lineBounds[n];
      if (r == null) continue;
      final dx = math.max(0.0, math.max(r.left - x, x - r.right));
      final dy = math.max(0.0, math.max(r.top - y, y - r.bottom));
      // A line level with the point beats a nearer one above or below it.
      final score = dy * 10 + dx;
      if (score < bestScore) {
        best = n;
        bestScore = score;
      }
    }
    if (best < 0) return null;
    final line = _trimmed(lines[best]);
    final bounds = _lineBounds[best]!;
    // Well above or below the text: its start or end, as when dragging past the last line.
    final height = bounds.bottom - bounds.top;
    if (y < bounds.top - height) return line.start;
    if (y > bounds.bottom + height) return line.end;
    var nearest = -1;
    var distance = double.infinity;
    for (var i = line.start; i < line.end; i++) {
      if (!_placed(i)) continue;
      final box = _box(i);
      final away = math.max(0.0, math.max(box.left - x, x - box.right));
      if (away < distance) {
        nearest = i;
        distance = away;
      }
    }
    if (nearest < 0) return line.start;
    final box = _box(nearest);
    return x > (box.left + box.right) / 2 ? nearest + 1 : nearest;
  }

  /// The character under a point, or null where there is none.
  int? charAt(double x, double y) {
    for (var i = 0; i < length; i++) {
      if (!_placed(i)) continue;
      final box = _box(i);
      if (x >= box.left && x <= box.right && y >= box.top && y <= box.bottom) {
        return i;
      }
    }
    return null;
  }

  bool _isWord(int c) =>
      c == _splitWord || _wordCharacter.hasMatch(String.fromCharCode(c));

  /// The word holding character [index], or that character alone when it is not part of one.
  PdfTextRange wordAt(int index) {
    if (length == 0) return (start: 0, end: 0);
    final i = index.clamp(0, length - 1);
    if (!_isWord(chars[i])) return (start: i, end: i + 1);
    var start = i;
    var end = i + 1;
    while (start > 0 && _isWord(chars[start - 1])) {
      start--;
    }
    while (end < length && _isWord(chars[end])) {
      end++;
    }
    return (start: start, end: end);
  }

  /// The line holding character [index].
  PdfTextRange lineAt(int index) {
    for (final line in lines) {
      if (index < line.end) return _trimmed(line);
    }
    return lines.isEmpty ? (start: 0, end: 0) : _trimmed(lines.last);
  }

  /// What to highlight for [start]..[end]: one rectangle per stretch of a line.
  List<PdfRect> rectsBetween(int start, int end) {
    final rects = <PdfRect>[];
    for (final line in lines) {
      if (line.end <= start || line.start >= end) continue;
      PdfRect? run;
      for (
        var i = math.max(start, line.start);
        i < math.min(end, line.end);
        i++
      ) {
        if (!_placed(i)) continue;
        final box = _box(i);
        if (run == null) {
          run = box;
          continue;
        }
        // A wide gap (columns, table cells) is not part of the selection.
        final gap = math.max(box.left - run.right, run.left - box.right);
        if (gap > 1.5 * (box.bottom - box.top)) {
          rects.add(run);
          run = box;
        } else {
          run = _join(run, box);
        }
      }
      if (run != null) rects.add(run);
    }
    return rects;
  }
}
