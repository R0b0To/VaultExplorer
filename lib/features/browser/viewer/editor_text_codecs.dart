import 'dart:convert' as convert;
import 'dart:typed_data';

/// The charsets the text editor can convert in plain Dart, with no platform channel.
///
/// Android converts every charset through `TextEncodingChannel.kt` (`java.nio.charset`). The desktop builds have no
/// such channel, so there the editor offers these and converts them here. UTF-8 never needs either (the editor
/// decodes it directly). Malformed input is decoded as U+FFFD; a character a single-byte charset cannot hold is
/// encoded as `?`, and an unpaired surrogate in UTF-16 text as U+FFFD, so a save never fails half way.
const List<String> kDartTextCharsets = ['UTF-8', 'UTF-16LE', 'UTF-16BE', 'ISO-8859-1', 'US-ASCII'];

enum _Kind { utf16le, utf16be, latin1, ascii }

_Kind? _kindOf(String charset) {
  switch (charset.toUpperCase().replaceAll(RegExp(r'[-_]'), '')) {
    case 'UTF16LE':
      return _Kind.utf16le;
    case 'UTF16BE':
      return _Kind.utf16be;
    case 'ISO88591':
    case 'LATIN1':
      return _Kind.latin1;
    case 'USASCII':
    case 'ASCII':
      return _Kind.ascii;
  }
  return null;
}

/// Whether [charset] (any common spelling) is converted by [decodeDartText] / [encodeDartText].
bool isDartTextCharset(String charset) => _kindOf(charset) != null;

const int _replacement = 0xFFFD;

/// Decodes [bytes] (without any byte-order mark) as [charset]. Throws [ArgumentError] for a charset this file does
/// not convert; check [isDartTextCharset] first.
String decodeDartText(String charset, Uint8List bytes) {
  switch (_kindOf(charset)) {
    case _Kind.utf16le:
      return _decodeUtf16(bytes, bigEndian: false);
    case _Kind.utf16be:
      return _decodeUtf16(bytes, bigEndian: true);
    case _Kind.latin1:
      return convert.latin1.decode(bytes);
    case _Kind.ascii:
      return convert.ascii.decode(bytes, allowInvalid: true);
    case null:
      throw ArgumentError.value(charset, 'charset', 'not converted in Dart');
  }
}

/// Encodes [text] as [charset], without a byte-order mark. Throws [ArgumentError] like [decodeDartText].
Uint8List encodeDartText(String charset, String text) {
  switch (_kindOf(charset)) {
    case _Kind.utf16le:
      return _encodeUtf16(text, bigEndian: false);
    case _Kind.utf16be:
      return _encodeUtf16(text, bigEndian: true);
    case _Kind.latin1:
      return _encodeSingleByte(text, 0xFF);
    case _Kind.ascii:
      return _encodeSingleByte(text, 0x7F);
    case null:
      throw ArgumentError.value(charset, 'charset', 'not converted in Dart');
  }
}

String _decodeUtf16(Uint8List bytes, {required bool bigEndian}) {
  final units = <int>[];
  final whole = bytes.length - bytes.length % 2;
  for (var i = 0; i < whole; i += 2) {
    units.add(bigEndian ? (bytes[i] << 8) | bytes[i + 1] : (bytes[i + 1] << 8) | bytes[i]);
  }
  final out = <int>[];
  for (var i = 0; i < units.length; i++) {
    final u = units[i];
    if (u >= 0xD800 && u <= 0xDBFF) {
      if (i + 1 < units.length && units[i + 1] >= 0xDC00 && units[i + 1] <= 0xDFFF) {
        out
          ..add(u)
          ..add(units[i + 1]);
        i++;
      } else {
        out.add(_replacement); // high surrogate with no low one after it
      }
    } else if (u >= 0xDC00 && u <= 0xDFFF) {
      out.add(_replacement); // low surrogate with no high one before it
    } else {
      out.add(u);
    }
  }
  if (bytes.length.isOdd) out.add(_replacement); // a trailing half unit
  return String.fromCharCodes(out);
}

Uint8List _encodeUtf16(String text, {required bool bigEndian}) {
  final units = text.codeUnits;
  final out = Uint8List(units.length * 2);
  for (var i = 0; i < units.length; i++) {
    var u = units[i];
    // An unpaired surrogate is not valid UTF-16 text: write U+FFFD instead.
    if (u >= 0xD800 && u <= 0xDBFF) {
      final paired = i + 1 < units.length && units[i + 1] >= 0xDC00 && units[i + 1] <= 0xDFFF;
      if (!paired) u = _replacement;
    } else if (u >= 0xDC00 && u <= 0xDFFF) {
      final paired = i > 0 && units[i - 1] >= 0xD800 && units[i - 1] <= 0xDBFF;
      if (!paired) u = _replacement;
    }
    if (bigEndian) {
      out[i * 2] = u >> 8;
      out[i * 2 + 1] = u & 0xFF;
    } else {
      out[i * 2] = u & 0xFF;
      out[i * 2 + 1] = u >> 8;
    }
  }
  return out;
}

Uint8List _encodeSingleByte(String text, int max) {
  final out = <int>[];
  for (final rune in text.runes) {
    out.add(rune <= max ? rune : 0x3F);
  }
  return Uint8List.fromList(out);
}
