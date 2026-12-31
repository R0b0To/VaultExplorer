import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/text_editor_appearance_service.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_encoding.dart';

Uint8List b(List<int> v) => Uint8List.fromList(v);

void main() {
  tearDown(() {
    PlatformFeatures.debugIsDesktopOverride = null;
  });

  group('isValidUtf8', () {
    test('accepts empty, ASCII, Hangul, emoji, and RFC 3629 boundary values', () {
      expect(isValidUtf8(Uint8List(0)), isTrue);
      expect(isValidUtf8(b(utf8.encode('hello\r\nworld'))), isTrue);
      expect(isValidUtf8(b(utf8.encode('안녕하세요 € 日本 😀'))), isTrue);
      // U+0080 (min 2-byte), U+07FF (max 2-byte)
      expect(isValidUtf8(b([0xC2, 0x80, 0xDF, 0xBF])), isTrue);
      // U+0800 (min 3-byte), U+D7FF, U+E000, U+FFFF
      expect(isValidUtf8(b([0xE0, 0xA0, 0x80])), isTrue);
      expect(isValidUtf8(b([0xED, 0x9F, 0xBF])), isTrue);
      expect(isValidUtf8(b([0xEE, 0x80, 0x80])), isTrue);
      expect(isValidUtf8(b([0xEF, 0xBF, 0xBF])), isTrue);
      // U+10000 (min 4-byte), U+10FFFF (max 4-byte)
      expect(isValidUtf8(b([0xF0, 0x90, 0x80, 0x80])), isTrue);
      expect(isValidUtf8(b([0xF4, 0x8F, 0xBF, 0xBF])), isTrue);
    });

    test('respects startOffset', () {
      final bytes = b([0xFF, 0xFE, ...utf8.encode('ok')]);
      expect(isValidUtf8(bytes), isFalse);
      expect(isValidUtf8(bytes, startOffset: 2), isTrue);
    });

    test('rejects overlong, surrogate, out-of-range, stray, and truncated bytes', () {
      // Overlong 2-, 3-, and 4-byte sequences.
      expect(isValidUtf8(b([0xC0, 0xAF])), isFalse);
      expect(isValidUtf8(b([0xC1, 0xBF])), isFalse);
      expect(isValidUtf8(b([0xE0, 0x9F, 0x80])), isFalse);
      expect(isValidUtf8(b([0xF0, 0x8F, 0xBF, 0xBF])), isFalse);
      // UTF-16 surrogates (U+D800..U+DFFF).
      expect(isValidUtf8(b([0xED, 0xA0, 0x80])), isFalse);
      expect(isValidUtf8(b([0xED, 0xBF, 0xBF])), isFalse);
      // Above U+10FFFF.
      expect(isValidUtf8(b([0xF4, 0x90, 0x80, 0x80])), isFalse);
      expect(isValidUtf8(b([0xF5, 0x80, 0x80, 0x80])), isFalse);
      // Stray continuation bytes.
      expect(isValidUtf8(b([0x80])), isFalse);
      expect(isValidUtf8(b([0x41, 0xBF])), isFalse);
      // Truncated sequences.
      expect(isValidUtf8(b([0xC2])), isFalse);
      expect(isValidUtf8(b([0xE2, 0x82])), isFalse);
      expect(isValidUtf8(b([0xF0, 0x9F, 0x98])), isFalse);
      // Bad continuation byte.
      expect(isValidUtf8(b([0xE2, 0x28, 0xA1])), isFalse);
    });

    test('rejects EUC-KR Hangul bytes including after an ASCII header', () {
      // "안녕하세요" encoded as EUC-KR.
      final eucKr = [0xBE, 0xC8, 0xB3, 0xE7, 0xC7, 0xCF, 0xBC, 0xBC, 0xBF, 0xE4];
      expect(isValidUtf8(b(eucKr)), isFalse);
      expect(isValidUtf8(b([...ascii.encode('header line\n'), ...eucKr])), isFalse);
    });
  });

  group('EditorTextEncoding.detect and resolveFallback on Android', () {
    const eucKr = EditorTextEncoding('EUC-KR', 'EUC-KR');
    final eucKrBytes = b([
      ...ascii.encode('title: '),
      0xBE, 0xC8, 0xB3, 0xE7, 0xC7, 0xCF, 0xBC, 0xBC, 0xBF, 0xE4,
    ]);

    setUp(() {
      PlatformFeatures.debugIsDesktopOverride = false;
    });

    test('BOM always takes precedence over fallback', () {
      expect(
        EditorTextEncoding.detect(b([0xEF, 0xBB, 0xBF, 0x61]), fallback: eucKr),
        EditorTextEncoding.utf8Bom,
      );
      expect(
        EditorTextEncoding.detect(b([0xFF, 0xFE, 0x61, 0x00]), fallback: eucKr),
        EditorTextEncoding.utf16Le,
      );
      expect(
        EditorTextEncoding.detect(b([0xFE, 0xFF, 0x00, 0x61]), fallback: eucKr),
        EditorTextEncoding.utf16Be,
      );
    });

    test('valid UTF-8 and pure ASCII stay UTF-8 even with non-UTF-8 fallback', () {
      expect(
        EditorTextEncoding.detect(b(utf8.encode('안녕하세요')), fallback: eucKr),
        EditorTextEncoding.utf8,
      );
      expect(
        EditorTextEncoding.detect(b(ascii.encode('plain ascii')), fallback: eucKr),
        EditorTextEncoding.utf8,
      );
    });

    test('invalid UTF-8 uses configured fallback when non-UTF-8', () {
      expect(EditorTextEncoding.detect(eucKrBytes, fallback: eucKr), eucKr);
      expect(EditorTextEncoding.detect(eucKrBytes), EditorTextEncoding.utf8);
      expect(
        EditorTextEncoding.detect(eucKrBytes, fallback: EditorTextEncoding.utf8),
        EditorTextEncoding.utf8,
      );
    });

    test('resolveFallback handles blank, UTF-8, and named charsets', () {
      expect(EditorTextEncoding.resolveFallback(null), EditorTextEncoding.utf8);
      expect(EditorTextEncoding.resolveFallback('   '), EditorTextEncoding.utf8);
      expect(EditorTextEncoding.resolveFallback('utf8'), EditorTextEncoding.utf8);
      expect(EditorTextEncoding.resolveFallback('UTF-8'), EditorTextEncoding.utf8);
      expect(EditorTextEncoding.resolveFallback(' EUC-KR '), eucKr);
    });
  });

  group('EditorTextEncoding fallback on desktop', () {
    const eucKr = EditorTextEncoding('EUC-KR', 'EUC-KR');
    final invalidUtf8 = b([0xBE, 0xC8, 0xB3, 0xE7]);

    setUp(() {
      PlatformFeatures.debugIsDesktopOverride = true;
    });

    test('unsupported imported charsets gracefully resolve and fall back to UTF-8', () {
      expect(eucKr.isSupportedOnCurrentPlatform, isFalse);
      expect(EditorTextEncoding.resolveFallback('EUC-KR'), EditorTextEncoding.utf8);
      expect(
        EditorTextEncoding.detect(invalidUtf8, fallback: eucKr),
        EditorTextEncoding.utf8,
      );
    });

    test('Dart-supported non-UTF-8 fallback still applies on desktop', () {
      expect(EditorTextEncoding.latin1.isSupportedOnCurrentPlatform, isTrue);
      expect(EditorTextEncoding.resolveFallback('ISO-8859-1'), EditorTextEncoding.latin1);
      expect(
        EditorTextEncoding.detect(invalidUtf8, fallback: EditorTextEncoding.latin1),
        EditorTextEncoding.latin1,
      );
    });
  });

  group('TextEditorAppearancePrefs.defaultEncoding', () {
    test('defaults to UTF-8 and round-trips through JSON', () {
      const defaults = TextEditorAppearancePrefs();
      expect(defaults.defaultEncoding, 'UTF-8');

      final updated = defaults.copyWith(defaultEncoding: 'EUC-KR');
      expect(updated.defaultEncoding, 'EUC-KR');
      expect(
        TextEditorAppearancePrefs.fromJson(updated.toJson()).defaultEncoding,
        'EUC-KR',
      );
    });

    test('falls back to UTF-8 for missing, blank, or non-string values', () {
      expect(TextEditorAppearancePrefs.fromJson({}).defaultEncoding, 'UTF-8');
      expect(
        TextEditorAppearancePrefs.fromJson({'defaultEncoding': '  '}).defaultEncoding,
        'UTF-8',
      );
      expect(
        TextEditorAppearancePrefs.fromJson({'defaultEncoding': 42}).defaultEncoding,
        'UTF-8',
      );
    });
  });
}
