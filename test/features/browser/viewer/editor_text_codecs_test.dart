// Tests for the text editor's Dart-side charset conversion (lib/features/browser/viewer/editor_text_codecs.dart),
// which the desktop builds use because they have no Android charset channel.
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_codecs.dart';

Uint8List b(List<int> v) => Uint8List.fromList(v);

void main() {
  group('charset names', () {
    test('common spellings are recognised', () {
      for (final ok in ['UTF-16LE', 'utf-16le', 'UTF_16BE', 'ISO-8859-1', 'latin1', 'US-ASCII', 'ascii']) {
        expect(isDartTextCharset(ok), isTrue, reason: ok);
      }
    });

    test('charsets that need the Android channel are not claimed', () {
      for (final no in ['windows-1252', 'Shift_JIS', 'GB18030', 'UTF-8', '']) {
        expect(isDartTextCharset(no), isFalse, reason: no);
      }
    });

    test('every offered charset except UTF-8 (decoded by the editor itself) is converted here', () {
      for (final name in kDartTextCharsets.where((n) => n != 'UTF-8')) {
        expect(isDartTextCharset(name), isTrue, reason: name);
      }
    });

    test('a charset that is not converted here is an error, not a wrong answer', () {
      expect(() => decodeDartText('windows-1252', b([0x41])), throwsArgumentError);
      expect(() => encodeDartText('windows-1252', 'A'), throwsArgumentError);
    });
  });

  group('UTF-16', () {
    test('byte order', () {
      expect(encodeDartText('UTF-16LE', 'A'), b([0x41, 0x00]));
      expect(encodeDartText('UTF-16BE', 'A'), b([0x00, 0x41]));
      expect(decodeDartText('UTF-16LE', b([0x41, 0x00])), 'A');
      expect(decodeDartText('UTF-16BE', b([0x00, 0x41])), 'A');
    });

    test('text round-trips, including a character outside the BMP', () {
      const text = 'héllo € 日本 😀 end\nline 2';
      for (final cs in ['UTF-16LE', 'UTF-16BE']) {
        expect(decodeDartText(cs, encodeDartText(cs, text)), text, reason: cs);
      }
      // U+1F600 is the surrogate pair D83D DE00.
      expect(encodeDartText('UTF-16BE', '😀'), b([0xD8, 0x3D, 0xDE, 0x00]));
    });

    test('empty input', () {
      expect(decodeDartText('UTF-16LE', Uint8List(0)), '');
      expect(encodeDartText('UTF-16LE', ''), isEmpty);
    });

    test('malformed input becomes U+FFFD and never throws', () {
      expect(decodeDartText('UTF-16LE', b([0x41, 0x00, 0x42])), 'A\uFFFD'); // trailing half unit
      expect(decodeDartText('UTF-16BE', b([0xD8, 0x3D, 0x00, 0x41])), '\uFFFDA'); // high surrogate, no low
      expect(decodeDartText('UTF-16BE', b([0xDE, 0x00, 0x00, 0x41])), '\uFFFDA'); // low surrogate, no high
    });

    test('an unpaired surrogate is written as U+FFFD', () {
      final lone = String.fromCharCode(0xD83D); // high surrogate alone
      expect(encodeDartText('UTF-16BE', 'a${lone}b'), b([0x00, 0x61, 0xFF, 0xFD, 0x00, 0x62]));
    });
  });

  group('single-byte charsets', () {
    test('ISO-8859-1 maps each byte to the same code point, and unencodable characters to ?', () {
      expect(decodeDartText('ISO-8859-1', b([0x41, 0xE9, 0xFF])), 'Aéÿ');
      expect(encodeDartText('ISO-8859-1', 'é€'), b([0xE9, 0x3F]));
      expect(encodeDartText('ISO-8859-1', '😀'), b([0x3F])); // one replacement for the whole character
    });

    test('US-ASCII replaces bytes above 0x7F when decoding and characters above it when encoding', () {
      expect(decodeDartText('US-ASCII', b([0x41, 0xE9])), 'A\uFFFD');
      expect(encodeDartText('US-ASCII', 'aé'), b([0x61, 0x3F]));
    });
  });
}
