// RTF reader: bytes in, [RtfDocument] out. Pure Dart with no Flutter imports,
// so it runs on a background isolate and in plain `dart test`.
//
// It reads what a viewer can show -- text with its character formatting,
// paragraph alignment / indents / spacing, lists (through the bullet or number
// text every writer includes for simple readers), tables, hyperlink fields and
// PNG / JPEG pictures -- and steps over everything else. RTF is designed for
// that: an unknown control word is ignored, and a group that starts with `\*`
// followed by an unknown word is skipped whole.
//
// The input is untrusted (a file from a vault, an archive or device storage),
// so nothing here trusts a length or a nesting depth the file states: group
// depth, parameter digits and the total size of embedded pictures are capped,
// and embedded objects (`\object`, OLE data) are never decoded.

import 'dart:typed_data';

import 'rtf_code_page_tables.dart';
import 'rtf_document.dart';

/// The bytes are not an RTF document, or are nested too deeply to be one a
/// word processor wrote.
class RtfFormatException implements Exception {
  const RtfFormatException(this.message);

  final String message;

  @override
  String toString() => 'RtfFormatException: $message';
}

/// Deepest `{` nesting accepted. Real documents stay well under 100.
const int kRtfMaxGroupDepth = 1000;

/// Most picture data kept across the whole document; pictures past it become
/// placeholders.
const int kRtfMaxPictureBytes = 128 * 1024 * 1024;

/// Whether [bytes] start like an RTF file (`{\rtf`, after an optional UTF-8
/// byte-order mark and whitespace).
bool looksLikeRtf(Uint8List bytes) => _rtfStart(bytes) >= 0;

int _rtfStart(Uint8List b) {
  var i = 0;
  if (b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) i = 3;
  while (i < b.length &&
      (b[i] == 0x20 || b[i] == 0x09 || b[i] == 0x0D || b[i] == 0x0A)) {
    i++;
  }
  const magic = [0x7B, 0x5C, 0x72, 0x74, 0x66]; // {\rtf
  if (b.length - i < magic.length) return -1;
  for (var k = 0; k < magic.length; k++) {
    if (b[i + k] != magic[k]) return -1;
  }
  return i;
}

/// Parses an RTF file. Throws [RtfFormatException] when [bytes] are not RTF.
/// A truncated or sloppy document is read as far as it goes, the way word
/// processors do.
RtfDocument parseRtf(Uint8List bytes) {
  final start = _rtfStart(bytes);
  if (start < 0) throw const RtfFormatException('missing {\\rtf header');
  return _RtfParser(bytes, start).parse();
}

enum _Dest { body, skip, fontTable, colorTable, pict, fieldInst, listText }

class _State {
  _Dest dest = _Dest.body;

  /// This group is the one that switched to [dest] (not one nested in it).
  bool ownsDest = false;

  /// Set inside `{\upr ...}`: the destination its `{\*\ud ...}` half goes to.
  _Dest? uprParentDest;
  bool isFieldGroup = false;
  RtfCharStyle chr = const RtfCharStyle();
  RtfParagraphStyle para = const RtfParagraphStyle();
  bool inTable = false;
  int ucSkip = 1;
  int? fontIndex;
  bool hidden = false;
  bool caps = false;

  _State copy() => _State()
    ..dest = dest
    ..uprParentDest = uprParentDest
    ..chr = chr
    ..para = para
    ..inTable = inTable
    ..ucSkip = ucSkip
    ..fontIndex = fontIndex
    ..hidden = hidden
    ..caps = caps;
}

enum _SymbolFont { symbol, wingdings }

class _Font {
  int? codePage;
  bool monospace = false;
  _SymbolFont? symbol;
}

class _Field {
  _Field(this.parentDest);

  final _Dest parentDest;
  final StringBuffer instruction = StringBuffer();
}

class _Pict {
  _Pict(this.parentDest, this.hidden);

  final _Dest parentDest;
  final bool hidden;
  bool declaredDrawable = false;
  int? goalWidth;
  int? goalHeight;
  int scaleX = 100;
  int scaleY = 100;
  int hexHigh = -1;
  bool overBudget = false;
  Uint8List buffer = Uint8List(4096);
  int length = 0;

  void addByte(int value) {
    if (length == buffer.length) {
      final grown = Uint8List(buffer.length * 2)..setRange(0, length, buffer);
      buffer = grown;
    }
    buffer[length++] = value;
  }

  void addAll(Uint8List source, int start, int end) {
    final needed = length + (end - start);
    if (needed > buffer.length) {
      var capacity = buffer.length;
      while (capacity < needed) {
        capacity *= 2;
      }
      buffer = Uint8List(capacity)..setRange(0, length, buffer);
    }
    buffer.setRange(length, needed, source, start);
    length = needed;
  }
}

/// `\fcharset` values and the Windows code page each one means.
const Map<int, int> _charsetCodePages = {
  0: 1252,
  77: 10000,
  128: 932,
  129: 949,
  130: 1361,
  134: 936,
  136: 950,
  161: 1253,
  162: 1254,
  163: 1258,
  177: 1255,
  178: 1256,
  186: 1257,
  204: 1251,
  222: 874,
  238: 1250,
  254: 437,
  255: 850,
};

/// Double-byte code pages. Their tables are not bundled: a character written
/// only in one of them (no `\u` escape beside it) is shown as U+FFFD, one per
/// character, so the text around it stays in step.
const Set<int> _doubleByteCodePages = {932, 936, 949, 950, 1361};

/// Bullets that list markers use from the Symbol and Wingdings fonts, whose
/// glyphs do not sit at their Unicode positions.
const Map<int, String> _symbolFontGlyphs = {0xB7: '\u2022', 0xA8: '\u25CA'};
const Map<int, String> _wingdingsGlyphs = {
  0x6C: '\u25CF',
  0x6E: '\u25A0',
  0x6F: '\u25A1',
  0x71: '\u2751',
  0x76: '\u2756',
  0x9F: '\u2022',
  0xA7: '\u25AA',
  0xA8: '\u25FB',
  0xD8: '\u27A2',
  0xE0: '\u2192',
  0xFC: '\u2713',
};

/// Destinations with nothing to show that are not marked `\*` (older ones
/// predate the marker). The group is skipped whole.
const Set<String> _skippedDestinations = {
  'stylesheet', 'info', 'header', 'headerl', 'headerr', 'headerf', 'footer',
  'footerl', 'footerr', 'footerf', 'footnote', 'annotation', 'atnid',
  'atnauthor', 'atntime', 'atnref', 'comment', 'filetbl', 'revtbl', 'rsidtbl',
  'listtable', 'listoverridetable', 'generator', 'themedata',
  'colorschememapping', 'latentstyles', 'datastore', 'xmlnstbl', 'template',
  'private', 'falt', 'panose', 'fname', 'fontemb', 'fontfile', 'nonshppict',
  'bkmkstart', 'bkmkend', 'xe', 'tc', 'pntxta', 'pntxtb', 'pnseclvl',
  'objdata', 'objclass', 'objname', 'do', 'mmathPr', 'pgdsctbl', 'userprops',
  'wgrffmtfilter', 'ftnsep', 'ftnsepc', 'ftncn', 'aftnsep', 'aftnsepc',
  'aftncn', 'keywords', 'author', 'operator', 'title', 'subject', 'doccomm',
};

/// `\*` destinations that are read instead of skipped.
const Set<String> _keptStarDestinations = {'shppict', 'fldinst', 'ud'};

final RegExp _hyperlinkInstruction = RegExp(
  r'''^\s*HYPERLINK\s+(?:\\[a-z]\s+)*(?:"([^"]*)"|(\S+))''',
  caseSensitive: false,
);

class _RtfParser {
  _RtfParser(this._b, this._i);

  final Uint8List _b;
  int _i;

  final List<_State> _stack = [];
  _State _state = _State();

  int _docCodePage = 1252;
  int? _defaultFont;
  final Map<int, _Font> _fonts = {};
  _Font? _fontEntry;
  final List<int?> _colors = [];
  int _red = 0, _green = 0, _blue = 0;
  bool _colorHasComponent = false;

  bool _starPending = false;
  int _fallbackToSkip = 0;
  bool _awaitingTrailByte = false;

  final List<_Field> _fields = [];
  _Pict? _pict;
  int _pictureBytes = 0;

  // The document being built.
  final List<RtfBlock> _blocks = [];
  RtfTable? _openTable;
  List<RtfInline> _inlines = [];
  final StringBuffer _run = StringBuffer();
  RtfCharStyle _runStyle = const RtfCharStyle();
  final StringBuffer _listMarker = StringBuffer();
  bool _hasListMarker = false;
  List<RtfParagraph> _cellParagraphs = [];
  List<RtfTableCell> _rowCells = [];
  final List<int> _cellEdges = [];

  RtfDocument parse() {
    final b = _b;
    final n = b.length;
    var opened = false;
    while (_i < n) {
      final c = b[_i];
      if (c == 0x7B) {
        _i++;
        _openGroup();
        opened = true;
      } else if (c == 0x7D) {
        _i++;
        // The brace that closes the document ends it; anything after is junk.
        if (_stack.length <= 1) break;
        _closeGroup();
      } else if (c == 0x5C) {
        _i++;
        _control();
      } else {
        _i++;
        if (c == 0x0D || c == 0x0A || c == 0x00) continue;
        final dest = _state.dest;
        if (dest == _Dest.skip) continue;
        if (dest == _Dest.pict) {
          _pictHexDigit(c);
          continue;
        }
        _starPending = false;
        _textByte(c);
      }
    }
    if (!opened) throw const RtfFormatException('no group');
    // A truncated file leaves groups open: close what is pending so a picture
    // cut off mid-way still ends cleanly.
    if (_pict != null) _finishPicture();
    _finishDocument();
    return RtfDocument(_blocks);
  }

  // ── Groups ────────────────────────────────────────────────────────────

  void _openGroup() {
    if (_stack.length >= kRtfMaxGroupDepth) {
      throw const RtfFormatException('groups nested too deeply');
    }
    _stack.add(_state);
    _state = _state.copy();
    _starPending = false;
    _fallbackToSkip = 0;
    _awaitingTrailByte = false;
  }

  void _closeGroup() {
    final closing = _state;
    if (closing.ownsDest) {
      switch (closing.dest) {
        case _Dest.pict:
          _finishPicture();
        case _Dest.fontTable:
          _fontEntry = null;
        default:
          break;
      }
    }
    if (closing.isFieldGroup && _fields.isNotEmpty) _fields.removeLast();
    _state = _stack.removeLast();
    _starPending = false;
    _fallbackToSkip = 0;
    _awaitingTrailByte = false;
  }

  void _enter(_Dest dest) {
    _state
      ..dest = dest
      ..ownsDest = true;
  }

  // ── Control words and symbols ─────────────────────────────────────────

  static bool _isLetter(int c) =>
      (c >= 0x61 && c <= 0x7A) || (c >= 0x41 && c <= 0x5A);

  void _control() {
    final b = _b;
    final n = b.length;
    if (_i >= n) return;
    final c = b[_i];
    if (!_isLetter(c)) {
      _i++;
      _controlSymbol(c);
      return;
    }
    final wordStart = _i;
    while (_i < n && _isLetter(b[_i]) && _i - wordStart < 32) {
      _i++;
    }
    final word = String.fromCharCodes(b, wordStart, _i);
    var hasParam = false;
    var param = 0;
    if (_i < n) {
      var negative = false;
      var p = _i;
      if (b[p] == 0x2D) {
        negative = true;
        p++;
      }
      final digitsStart = p;
      // Ten digits hold any 32-bit value; longer runs are not parameters a
      // writer produces, so the rest is left to be read as text.
      while (p < n && b[p] >= 0x30 && b[p] <= 0x39 && p - digitsStart < 10) {
        param = param * 10 + (b[p] - 0x30);
        p++;
      }
      if (p > digitsStart) {
        hasParam = true;
        if (negative) param = -param;
        _i = p;
      }
    }
    // One space after a control word belongs to it.
    if (_i < n && b[_i] == 0x20) _i++;
    _controlWord(word, hasParam, param);
  }

  void _controlSymbol(int c) {
    final dest = _state.dest;
    switch (c) {
      case 0x2A: // \*
        _starPending = true;
        return;
      case 0x27: // \'hh
        final hi = _i < _b.length ? _hexValue(_b[_i]) : -1;
        final lo = _i + 1 < _b.length ? _hexValue(_b[_i + 1]) : -1;
        if (hi < 0 || lo < 0) return;
        _i += 2;
        _starPending = false;
        if (dest == _Dest.skip || dest == _Dest.pict) return;
        _textByte((hi << 4) | lo);
        return;
    }
    _starPending = false;
    if (dest == _Dest.skip || dest == _Dest.pict) return;
    if (_fallbackToSkip > 0) {
      _fallbackToSkip--;
      return;
    }
    _awaitingTrailByte = false;
    switch (c) {
      case 0x5C: // \\
      case 0x7B: // \{
      case 0x7D: // \}
        _text(String.fromCharCode(c));
      case 0x7E: // \~ non-breaking space
        _text('\u00A0');
      case 0x5F: // \_ non-breaking hyphen
        _text('\u2011');
      case 0x0D: // a backslash at the end of a line is a paragraph break
      case 0x0A:
        if (dest == _Dest.body) _endParagraph();
      // \- (optional hyphen), \| and \: (index markers) show nothing.
    }
  }

  static int _hexValue(int c) {
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
    if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
    return -1;
  }

  void _controlWord(String word, bool hasParam, int param) {
    // Raw bytes follow \binN whatever the destination; they must never be
    // read as RTF.
    if (word == 'bin') {
      final count = hasParam && param > 0 ? param : 0;
      final end = _i + count > _b.length ? _b.length : _i + count;
      final pict = _pict;
      if (_state.dest == _Dest.pict && pict != null) {
        _addPictureBytes(pict, _b, _i, end);
      }
      _i = end;
      return;
    }

    final star = _starPending;
    _starPending = false;
    // A control word ends any \u fallback still owed (see [_unicode]).
    _fallbackToSkip = 0;
    _awaitingTrailByte = false;
    final state = _state;

    if (star && !_keptStarDestinations.contains(word)) {
      _enter(_Dest.skip);
      return;
    }
    if (state.dest == _Dest.skip) {
      // {\upr{ansi text}{\*\ud{unicode text}}}: only the \ud half is shown.
      final resume = state.uprParentDest;
      if (word == 'ud' && resume != null) {
        state
          ..dest = resume
          ..uprParentDest = null;
      }
      return;
    }
    if (_skippedDestinations.contains(word)) {
      _enter(_Dest.skip);
      return;
    }
    if (state.dest == _Dest.pict) {
      _pictWord(word, hasParam, param);
      return;
    }

    final on = !hasParam || param != 0;
    switch (word) {
      // ── Destinations ──
      case 'fonttbl':
        _enter(_Dest.fontTable);
      case 'colortbl':
        _enter(_Dest.colorTable);
        _colors.clear();
        _colorHasComponent = false;
      case 'pict':
        if (_pict != null) {
          // A picture inside a picture is not RTF; ignore the inner one.
          _enter(_Dest.skip);
          return;
        }
        _pict = _Pict(state.dest, state.hidden);
        _enter(_Dest.pict);
      case 'field':
        _fields.add(_Field(state.dest));
        state.isFieldGroup = true;
      case 'fldinst':
        if (_fields.isEmpty) {
          _enter(_Dest.skip);
        } else {
          _enter(_Dest.fieldInst);
        }
      case 'fldrslt':
        if (_fields.isNotEmpty) {
          final field = _fields.last;
          state.dest = field.parentDest;
          final link = _hyperlinkTarget(field.instruction.toString());
          if (link != null) state.chr = state.chr.copyWith(link: () => link);
        }
      case 'listtext' || 'pntext':
        _enter(_Dest.listText);
        _listMarker.clear();
        _hasListMarker = true;
      case 'upr':
        state.uprParentDest = state.dest;
        _enter(_Dest.skip);

      // ── Document setup ──
      case 'ansicpg':
        if (hasParam && param > 0) _docCodePage = param;
      case 'mac':
        _docCodePage = 10000;
      case 'pc':
        _docCodePage = 437;
      case 'pca':
        _docCodePage = 850;
      case 'deff':
        if (hasParam) _defaultFont = param;
      case 'uc':
        if (hasParam && param >= 0 && param <= 16) state.ucSkip = param;

      // ── Font and colour tables ──
      case 'f':
        if (state.dest == _Dest.fontTable) {
          _fontEntry = _fonts[param] = _Font();
        } else {
          state.fontIndex = param;
          final monospace = _fonts[param]?.monospace ?? false;
          if (state.chr.monospace != monospace) {
            state.chr = state.chr.copyWith(monospace: monospace);
          }
        }
      case 'fcharset':
        if (state.dest == _Dest.fontTable) {
          _fontEntry?.codePage = param == 2
              ? null
              : _charsetCodePages[param];
          if (param == 2) _fontEntry?.symbol ??= _SymbolFont.symbol;
        }
      case 'cpg':
        if (state.dest == _Dest.fontTable && param > 0) {
          _fontEntry?.codePage = param;
        }
      case 'fmodern':
        if (state.dest == _Dest.fontTable) _fontEntry?.monospace = true;
      case 'red':
        _red = param & 0xFF;
        _colorHasComponent = true;
      case 'green':
        _green = param & 0xFF;
        _colorHasComponent = true;
      case 'blue':
        _blue = param & 0xFF;
        _colorHasComponent = true;

      // ── Character formatting ──
      case 'plain':
        state
          ..chr = RtfCharStyle(link: state.chr.link)
          ..hidden = false
          ..caps = false
          ..fontIndex = null;
      case 'b':
        state.chr = state.chr.copyWith(bold: on);
      case 'i':
        state.chr = state.chr.copyWith(italic: on);
      case 'ul' ||
          'uld' ||
          'uldb' ||
          'ulw' ||
          'uldash' ||
          'uldashd' ||
          'uldashdd' ||
          'ulth' ||
          'ulwave':
        state.chr = state.chr.copyWith(underline: on);
      case 'ulnone':
        state.chr = state.chr.copyWith(underline: false);
      case 'strike' || 'striked':
        state.chr = state.chr.copyWith(strikethrough: on);
      case 'super':
        state.chr = state.chr.copyWith(superscript: on, subscript: false);
      case 'sub':
        state.chr = state.chr.copyWith(subscript: on, superscript: false);
      case 'nosupersub':
        state.chr = state.chr.copyWith(superscript: false, subscript: false);
      case 'v':
        state.hidden = on;
      case 'caps':
        state.caps = on;
      case 'fs':
        if (hasParam) {
          state.chr = state.chr.copyWith(
            fontSizeHalfPoints: param.clamp(2, 800),
          );
        }
      case 'cf':
        final color = _colorAt(param);
        state.chr = state.chr.copyWith(color: () => color);
      case 'cb' || 'highlight' || 'chcbpat':
        final color = param == 0 ? null : _colorAt(param);
        state.chr = state.chr.copyWith(background: () => color);

      // ── Paragraph formatting ──
      case 'pard':
        state
          ..para = const RtfParagraphStyle()
          ..inTable = false;
      case 'ql':
        state.para = state.para.copyWith(alignment: RtfAlignment.left);
      case 'qr':
        state.para = state.para.copyWith(alignment: RtfAlignment.right);
      case 'qc':
        state.para = state.para.copyWith(alignment: RtfAlignment.center);
      case 'qj':
        state.para = state.para.copyWith(alignment: RtfAlignment.justify);
      case 'li':
        state.para = state.para.copyWith(leftIndent: _twips(param));
      case 'ri':
        state.para = state.para.copyWith(rightIndent: _twips(param));
      case 'fi':
        state.para = state.para.copyWith(firstLineIndent: _twips(param));
      case 'sb':
        state.para = state.para.copyWith(spaceBefore: _twips(param));
      case 'sa':
        state.para = state.para.copyWith(spaceAfter: _twips(param));
      case 'rtlpar':
        state.para = state.para.copyWith(rightToLeft: true);
      case 'ltrpar':
        state.para = state.para.copyWith(rightToLeft: false);

      // ── Tables ──
      case 'trowd':
        _cellEdges.clear();
      case 'cellx':
        if (_cellEdges.length < 256) _cellEdges.add(_twips(param));
      case 'intbl':
        state.inTable = true;
      case 'cell':
        if (state.dest == _Dest.body) _endCell();
      case 'row':
        if (state.dest == _Dest.body) _endRow();
      case 'nestcell':
        if (state.dest == _Dest.body) _endParagraph();

      // ── Breaks and special characters ──
      case 'par' || 'sect' || 'page' || 'column':
        if (state.dest == _Dest.body) _endParagraph();
      case 'line':
        _text('\n');
      case 'tab':
        _text('\t');
      case 'emdash':
        _text('\u2014');
      case 'endash':
        _text('\u2013');
      case 'emspace':
        _text('\u2003');
      case 'enspace':
        _text('\u2002');
      case 'qmspace':
        _text('\u2005');
      case 'bullet':
        _text('\u2022');
      case 'lquote':
        _text('\u2018');
      case 'rquote':
        _text('\u2019');
      case 'ldblquote':
        _text('\u201C');
      case 'rdblquote':
        _text('\u201D');
      case 'ltrmark':
        _text('\u200E');
      case 'rtlmark':
        _text('\u200F');
      case 'zwj':
        _text('\u200D');
      case 'zwnj':
        _text('\u200C');
      case 'u':
        if (hasParam) _unicode(param);
    }
  }

  /// Indents and spacing a real document uses are a few thousand twips;
  /// anything wild is clamped so layout stays sane.
  static int _twips(int value) => value.clamp(-31680, 31680);

  int? _colorAt(int index) =>
      index >= 0 && index < _colors.length ? _colors[index] : null;

  static String? _hyperlinkTarget(String instruction) {
    final match = _hyperlinkInstruction.firstMatch(instruction);
    if (match == null) return null;
    final target = (match.group(1) ?? match.group(2) ?? '').trim();
    return target.isEmpty ? null : target;
  }

  // ── Text ──────────────────────────────────────────────────────────────

  _Font? get _currentFont {
    final index = _state.fontIndex ?? _defaultFont;
    return index == null ? null : _fonts[index];
  }

  void _unicode(int param) {
    var code = param;
    if (code < 0) code += 0x10000;
    code &= 0xFFFF;
    // Writers put the character again in the old code page right after, for
    // readers that predate \u; \ucN says how many such characters to drop.
    final skip = _state.ucSkip;
    // Symbol-font characters are written in the private use area (U+F0xx).
    if (code >= 0xF020 && code <= 0xF0FF) {
      final glyph = _symbolGlyph(code & 0xFF);
      if (glyph != null) {
        _text(glyph);
        _fallbackToSkip = skip;
        return;
      }
    }
    _text(String.fromCharCode(code));
    _fallbackToSkip = skip;
  }

  String? _symbolGlyph(int byte) => switch (_currentFont?.symbol) {
    _SymbolFont.symbol => _symbolFontGlyphs[byte],
    _SymbolFont.wingdings => _wingdingsGlyphs[byte],
    null => null,
  };

  /// One byte of document text (typed directly or as `\'hh`), in the code
  /// page of the current font.
  void _textByte(int byte) {
    if (_fallbackToSkip > 0) {
      _fallbackToSkip--;
      return;
    }
    if (_awaitingTrailByte) {
      _awaitingTrailByte = false;
      _text('\uFFFD');
      return;
    }
    final dest = _state.dest;
    if (dest == _Dest.fontTable) {
      _fontNameByte(byte);
      return;
    }
    if (dest == _Dest.colorTable) {
      if (byte == 0x3B) {
        _colors.add(
          _colorHasComponent ? (_red << 16) | (_green << 8) | _blue : null,
        );
        _red = _green = _blue = 0;
        _colorHasComponent = false;
      }
      return;
    }
    final font = _currentFont;
    if (font?.symbol != null) {
      final glyph = _symbolGlyph(byte);
      if (glyph != null) {
        _text(glyph);
        return;
      }
    }
    if (byte < 0x80) {
      _text(String.fromCharCode(byte));
      return;
    }
    final codePage = font?.codePage ?? _docCodePage;
    if (_doubleByteCodePages.contains(codePage)) {
      if (codePage == 932 && byte >= 0xA1 && byte <= 0xDF) {
        // Shift-JIS half-width katakana: single bytes, in Unicode order.
        _text(String.fromCharCode(0xFF61 + byte - 0xA1));
      } else if (byte == 0x80 || byte == 0xFF) {
        _text('\uFFFD');
      } else {
        _awaitingTrailByte = true;
      }
      return;
    }
    final table =
        kRtfSingleByteCodePages[codePage] ?? kRtfSingleByteCodePages[1252]!;
    _text(table[byte - 0x80]);
  }

  final StringBuffer _fontName = StringBuffer();

  void _fontNameByte(int byte) {
    final entry = _fontEntry;
    if (entry == null) return;
    if (byte != 0x3B) {
      if (_fontName.length < 64) _fontName.writeCharCode(byte);
      return;
    }
    final name = _fontName.toString().trim().toLowerCase();
    _fontName.clear();
    if (name == 'symbol') {
      entry.symbol = _SymbolFont.symbol;
    } else if (name.startsWith('wingdings')) {
      entry.symbol = _SymbolFont.wingdings;
    } else if (name.startsWith('courier') ||
        name.startsWith('consolas') ||
        name.contains(' mono') ||
        name.startsWith('lucida console')) {
      entry.monospace = true;
    }
    _fontEntry = null;
  }

  void _text(String text) {
    final state = _state;
    switch (state.dest) {
      case _Dest.body:
        if (state.hidden) return;
        final style = state.chr;
        if (!identical(style, _runStyle) && style != _runStyle) {
          _flushRun();
        }
        _runStyle = style;
        _run.write(state.caps ? text.toUpperCase() : text);
      case _Dest.listText:
        if (_listMarker.length < 64) _listMarker.write(text);
      case _Dest.fieldInst:
        final field = _fields.isEmpty ? null : _fields.last;
        if (field != null && field.instruction.length < 4096) {
          field.instruction.write(text);
        }
      case _Dest.fontTable:
      case _Dest.colorTable:
      case _Dest.pict:
      case _Dest.skip:
        break;
    }
  }

  // ── Pictures ──────────────────────────────────────────────────────────

  void _pictWord(String word, bool hasParam, int param) {
    final pict = _pict;
    if (pict == null) return;
    switch (word) {
      case 'pngblip' || 'jpegblip':
        pict.declaredDrawable = true;
      case 'picwgoal':
        if (param > 0) pict.goalWidth = param;
      case 'pichgoal':
        if (param > 0) pict.goalHeight = param;
      case 'picscalex':
        if (param > 0) pict.scaleX = param;
      case 'picscaley':
        if (param > 0) pict.scaleY = param;
    }
  }

  void _pictHexDigit(int c) {
    final pict = _pict;
    if (pict == null) return;
    final value = _hexValue(c);
    if (value < 0) return; // whitespace between digits
    if (pict.hexHigh < 0) {
      pict.hexHigh = value;
      return;
    }
    final byte = (pict.hexHigh << 4) | value;
    pict.hexHigh = -1;
    if (pict.overBudget) return;
    if (_pictureBytes >= kRtfMaxPictureBytes) {
      pict.overBudget = true;
      return;
    }
    _pictureBytes++;
    pict.addByte(byte);
  }

  void _addPictureBytes(_Pict pict, Uint8List source, int start, int end) {
    if (pict.overBudget || end <= start) return;
    if (_pictureBytes + (end - start) > kRtfMaxPictureBytes) {
      pict.overBudget = true;
      return;
    }
    _pictureBytes += end - start;
    pict.addAll(source, start, end);
  }

  void _finishPicture() {
    final pict = _pict;
    _pict = null;
    if (pict == null) return;
    if (pict.parentDest != _Dest.body || pict.hidden) return;

    // The bytes decide the format, not the keyword: a file can claim a PNG
    // and carry something else.
    var format = RtfImageFormat.unsupported;
    final data = pict.buffer;
    final length = pict.length;
    if (!pict.overBudget) {
      if (length > 8 &&
          data[0] == 0x89 &&
          data[1] == 0x50 &&
          data[2] == 0x4E &&
          data[3] == 0x47) {
        format = RtfImageFormat.png;
      } else if (length > 3 &&
          data[0] == 0xFF &&
          data[1] == 0xD8 &&
          data[2] == 0xFF) {
        format = RtfImageFormat.jpeg;
      }
    }
    int? scaled(int? goal, int scale) {
      if (goal == null) return null;
      final value = goal * scale ~/ 100;
      return value <= 0 ? null : value.clamp(1, 10 * 31680);
    }

    _flushRun();
    _inlines.add(
      RtfImage(
        format: format,
        bytes: format == RtfImageFormat.unsupported
            ? Uint8List(0)
            : Uint8List.sublistView(data, 0, length),
        widthTwips: scaled(pict.goalWidth, pict.scaleX),
        heightTwips: scaled(pict.goalHeight, pict.scaleY),
      ),
    );
  }

  // ── Building the document ─────────────────────────────────────────────

  void _flushRun() {
    if (_run.isEmpty) return;
    _inlines.add(RtfText(_run.toString(), _runStyle));
    _run.clear();
  }

  RtfParagraph _takeParagraph() {
    _flushRun();
    String? marker;
    if (_hasListMarker) {
      final text = _listMarker.toString().replaceAll('\t', ' ').trim();
      if (text.isNotEmpty) marker = text;
    }
    _listMarker.clear();
    _hasListMarker = false;
    final paragraph = RtfParagraph(
      inlines: _inlines,
      style: _state.para,
      listMarker: marker,
    );
    _inlines = [];
    return paragraph;
  }

  bool get _paragraphPending =>
      _inlines.isNotEmpty || _run.isNotEmpty || _hasListMarker;

  void _endParagraph() {
    final paragraph = _takeParagraph();
    if (_state.inTable) {
      _cellParagraphs.add(paragraph);
    } else {
      _openTable = null;
      _blocks.add(paragraph);
    }
  }

  void _endCell() {
    if (_paragraphPending || _cellParagraphs.isEmpty) {
      _cellParagraphs.add(_takeParagraph());
    }
    _rowCells.add(RtfTableCell(_cellParagraphs));
    _cellParagraphs = [];
  }

  void _endRow() {
    if (_rowCells.isEmpty) return;
    var table = _openTable;
    if (table == null) {
      table = RtfTable([]);
      _openTable = table;
      _blocks.add(table);
    }
    table.rows.add(
      RtfTableRow(cells: _rowCells, cellRightEdges: List.of(_cellEdges)),
    );
    _rowCells = [];
  }

  void _finishDocument() {
    if (_rowCells.isNotEmpty || _cellParagraphs.isNotEmpty) {
      // A table cut off before its \cell / \row.
      if (_paragraphPending || _cellParagraphs.isNotEmpty) _endCell();
      _endRow();
    } else if (_paragraphPending) {
      _state.inTable = false;
      _endParagraph();
    }
  }
}
