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

Future<Uint8List> encodeRtfSource(
  String text,
  EditorTextEncoding encoding, {
  String lineEnding = '\n',
}) async {
  if (encoding.name == 'ISO-8859-1' &&
      text.codeUnits.any((unit) => unit > 0xFF)) {
    throw const FormatException('Character outside the selected encoding');
  }
  final source = lineEnding == '\n' ? text : text.replaceAll('\n', lineEnding);
  return encoding.encode(source);
}
