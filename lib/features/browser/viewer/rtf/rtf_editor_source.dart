import 'dart:typed_data';

import 'package:vaultexplorer/features/browser/viewer/editor_text_encoding.dart';

/// RTF uses byte-oriented control words and may contain legacy code pages.
/// Latin-1 maps each byte to a code unit so the source can be saved intact.
EditorTextEncoding detectRtfSourceEncoding(Uint8List bytes) {
  final detected = EditorTextEncoding.detect(bytes);
  if (!detected.isUtf8) return detected;
  return detected == EditorTextEncoding.utf8Bom
      ? EditorTextEncoding.latin1WithUtf8Bom
      : EditorTextEncoding.latin1;
}

/// The editor normalizes line breaks. Restore a uniform CRLF or CR ending
/// when saving an RTF that used one.
String detectRtfLineEnding(Uint8List bytes) {
  var crlf = 0;
  var cr = 0;
  var lf = 0;
  for (var i = 0; i < bytes.length; i++) {
    if (bytes[i] == 13) {
      if (i + 1 < bytes.length && bytes[i + 1] == 10) {
        crlf++;
        i++;
      } else {
        cr++;
      }
    } else if (bytes[i] == 10) {
      lf++;
    }
  }
  if (crlf > 0 && cr == 0 && lf == 0) return '\r\n';
  if (cr > 0 && crlf == 0 && lf == 0) return '\r';
  return '\n';
}

/// Writes characters Latin-1 cannot hold as RTF `\uN` escapes. The group keeps
/// the `\uc1` fallback rule away from the document's own escapes.
String escapeRtfNonLatin1(String source) {
  if (!source.codeUnits.any((unit) => unit > 0xFF)) return source;
  return source.replaceAllMapped(RegExp(r'(\\*)([^\x00-\xff]+)'), (match) {
    final slashes = match[1]!;
    // An unpaired backslash would turn the group's brace into a literal one.
    final pair = slashes.length.isOdd ? r'\' : '';
    final escapes = match[2]!.codeUnits
        .map((unit) => '\\u${unit > 0x7FFF ? unit - 0x10000 : unit}?')
        .join();
    return '$slashes$pair{\\uc1$escapes}';
  });
}

Future<Uint8List> encodeRtfSource(
  String text,
  EditorTextEncoding encoding, {
  String lineEnding = '\n',
}) async {
  final escaped = encoding.name == 'ISO-8859-1'
      ? escapeRtfNonLatin1(text)
      : text;
  final source = lineEnding == '\n'
      ? escaped
      : escaped.replaceAll('\n', lineEnding);
  return encoding.encode(source);
}
