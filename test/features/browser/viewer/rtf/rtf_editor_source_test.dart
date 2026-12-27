import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_encoding.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_editor_source.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_parser.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_screen.dart';

void main() {
  test('RTF tabs start in preview and other tabs retain their own mode', () {
    final rtf = EditorTab(filePath: 'notes.RTF');
    final plain = EditorTab(filePath: 'notes.txt');
    final markdown = EditorTab(filePath: 'notes.md', isMarkdown: true);
    addTearDown(rtf.dispose);
    addTearDown(plain.dispose);
    addTearDown(markdown.dispose);
    expect(rtf.showPreview, isTrue);
    expect(plain.showPreview, isFalse);
    expect(markdown.showPreview, isTrue);
  });

  test('legacy RTF source bytes and a UTF-8 BOM round-trip', () async {
    for (final prefix in [
      <int>[],
      <int>[0xEF, 0xBB, 0xBF],
    ]) {
      final bytes = Uint8List.fromList([
        ...prefix,
        ...r'{\rtf1 '.codeUnits,
        0x80,
        0xE9,
        0xFF,
        0x7D,
      ]);
      final encoding = detectRtfSourceEncoding(bytes);
      final source = await encoding.decode(bytes);
      expect(await encodeRtfSource(source, encoding), bytes);
    }
  });

  test('uniform line endings are restored when source is edited', () async {
    final bytes = Uint8List.fromList('a\r\nb\r\n'.codeUnits);
    final ending = detectRtfLineEnding(bytes);
    expect(ending, '\r\n');
    expect(
      await encodeRtfSource(
        'a\nb changed\n',
        EditorTextEncoding.latin1,
        lineEnding: ending,
      ),
      Uint8List.fromList('a\r\nb changed\r\n'.codeUnits),
    );
    expect(detectRtfLineEnding(Uint8List.fromList('a\rb'.codeUnits)), '\r');
    expect(detectRtfLineEnding(Uint8List.fromList('a\r\nb\n'.codeUnits)), '\n');
  });

  test('characters outside Latin-1 are saved as RTF escapes', () async {
    const typed = '€ ’ Ω 日本 😀';
    final bytes = await encodeRtfSource(
      '{\\rtf1 é $typed}',
      EditorTextEncoding.latin1,
    );
    expect(bytes.where((byte) => byte > 0x7F), [0xE9]);
    expect(parseRtf(bytes).toPlainText(), 'é $typed\n');
  });

  test('a stray backslash before an escape keeps the braces balanced', () {
    expect(escapeRtfNonLatin1(r'a\Ω'), r'a\\{\uc1\u937?}');
    expect(escapeRtfNonLatin1(r'a\\Ω'), r'a\\{\uc1\u937?}');
  });
}
