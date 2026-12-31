import 'dart:convert' as convert;

import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_codecs.dart';

const _textEncodingChannel = MethodChannel(
  'com.aeidolon.vaultexplorer/text_encoding',
);

/// An Android-supported charset used by the text editor.
///
/// The list and conversions come from `java.nio.charset.Charset`, matching
/// Material Files' use of `Charset.availableCharsets()`.
class EditorTextEncoding {
  final String name;
  final String label;
  final List<int> _bom;

  const EditorTextEncoding(this.name, this.label, {this._bom = const []});

  static const defaultCharsetName = 'UTF-8';

  static const utf8 = EditorTextEncoding('UTF-8', 'UTF-8');
  static const utf8Bom = EditorTextEncoding(
    'UTF-8',
    'UTF-8 with BOM',
    bom: [0xEF, 0xBB, 0xBF],
  );
  static const latin1 = EditorTextEncoding('ISO-8859-1', 'ISO-8859-1');
  static const latin1WithUtf8Bom = EditorTextEncoding(
    'ISO-8859-1',
    'ISO-8859-1 with UTF-8 BOM',
    bom: [0xEF, 0xBB, 0xBF],
  );
  static const utf16Le = EditorTextEncoding(
    'UTF-16LE',
    'UTF-16 LE',
    bom: [0xFF, 0xFE],
  );
  static const utf16Be = EditorTextEncoding(
    'UTF-16BE',
    'UTF-16 BE',
    bom: [0xFE, 0xFF],
  );

  static Future<List<EditorTextEncoding>> available() async {
    // The desktop builds have no charset channel (it is `TextEncodingChannel.kt`): they offer what
    // editor_text_codecs.dart converts in Dart.
    if (PlatformFeatures.isDesktop) {
      return [for (final name in kDartTextCharsets) EditorTextEncoding(name, name)];
    }
    final charsets = await _textEncodingChannel.invokeListMethod<Object?>(
      'availableCharsets',
    );
    if (charsets == null) {
      throw PlatformException(
        code: 'NO_CHARSETS',
        message: 'The platform did not return its available charsets.',
      );
    }
    return charsets
        .map((entry) {
          final charset = Map<Object?, Object?>.from(entry! as Map);
          final name = charset['name']! as String;
          final label = charset['displayName']! as String;
          return EditorTextEncoding(name, label);
        })
        .toList(growable: false);
  }

  /// Whether this build can convert this charset natively or in Dart.
  bool get isSupportedOnCurrentPlatform =>
      !PlatformFeatures.isDesktop || isUtf8 || isDartTextCharset(name);

  /// Resolves a saved charset name for use as a fallback on this platform.
  ///
  /// Blank, UTF-8, or charsets unavailable on the current platform (for example
  /// an Android-only charset imported onto desktop) resolve to [utf8].
  static EditorTextEncoding resolveFallback(String? charsetName) {
    final trimmed = charsetName?.trim() ?? '';
    if (trimmed.isEmpty) return utf8;
    final candidate = EditorTextEncoding(trimmed, trimmed);
    if (candidate.isUtf8 || !candidate.isSupportedOnCurrentPlatform) {
      return utf8;
    }
    return candidate;
  }

  /// Picks the encoding for [bytes] using BOM detection, strict UTF-8
  /// validation, and an optional [fallback] for non-UTF-8 bytes.
  ///
  /// When [fallback] is omitted, UTF-8, or unsupported on this platform, this
  /// falls back to [utf8].
  static EditorTextEncoding detect(
    Uint8List bytes, {
    EditorTextEncoding? fallback,
  }) {
    if (_startsWith(bytes, const [0xEF, 0xBB, 0xBF])) return utf8Bom;
    if (_startsWith(bytes, const [0xFF, 0xFE])) return utf16Le;
    if (_startsWith(bytes, const [0xFE, 0xFF])) return utf16Be;

    final useFallback =
        fallback != null &&
        !fallback.isUtf8 &&
        fallback.isSupportedOnCurrentPlatform;
    if (!useFallback) return utf8;

    return isValidUtf8(bytes) ? utf8 : fallback;
  }

  Future<String> decode(Uint8List bytes) async {
    final payload = _withoutPrefix(bytes, _bom);
    // Most editor files are UTF-8. Decode these in Dart to avoid copying the
    // entire file through a platform-channel message and a native String.
    if (_isUtf8) return convert.utf8.decode(payload, allowMalformed: true);
    if (name == 'ISO-8859-1') return convert.latin1.decode(payload);
    if (PlatformFeatures.isDesktop) {
      _requireDartCharset();
      return decodeDartText(name, payload);
    }
    return _textEncodingChannel
        .invokeMethod<String>('decode', {'charset': name, 'bytes': payload})
        .then((text) => text!);
  }

  Future<Uint8List> encode(String text) async {
    if (_isUtf8) {
      final payload = convert.utf8.encoder.convert(text);
      if (_bom.isEmpty) return payload;

      final bytes = Uint8List(_bom.length + payload.length);
      bytes.setRange(0, _bom.length, _bom);
      bytes.setRange(_bom.length, bytes.length, payload);
      return bytes;
    }

    final Uint8List? bytes;
    if (name == 'ISO-8859-1') {
      bytes = encodeDartText(name, text);
    } else if (PlatformFeatures.isDesktop) {
      _requireDartCharset();
      bytes = encodeDartText(name, text);
    } else {
      bytes = await _textEncodingChannel.invokeMethod<Uint8List>('encode', {
        'charset': name,
        'text': text,
      });
    }
    if (bytes == null || _bom.isEmpty) return bytes ?? Uint8List(0);
    return Uint8List.fromList([..._bom, ...bytes]);
  }

  /// A charset only the Android channel can convert (a saved choice, say) is a clear error on desktop, not a missing plugin.
  void _requireDartCharset() {
    if (isDartTextCharset(name)) return;
    throw PlatformException(
      code: 'UNSUPPORTED_CHARSET',
      message: 'This build cannot convert $name. Supported: ${kDartTextCharsets.join(', ')}.',
    );
  }

  bool get _isUtf8 =>
      name.toUpperCase() == 'UTF-8' || name.toUpperCase() == 'UTF8';

  bool get isUtf8 => _isUtf8;

  int utf8PayloadOffset(Uint8List bytes) =>
      _isUtf8 && _bom.isNotEmpty && _startsWith(bytes, _bom) ? _bom.length : 0;

  @override
  bool operator ==(Object other) =>
      other is EditorTextEncoding &&
      name == other.name &&
      _sameBytes(_bom, other._bom);

  @override
  int get hashCode => Object.hash(name, Object.hashAll(_bom));
}

bool _sameBytes(List<int> left, List<int> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}

bool _startsWith(Uint8List bytes, List<int> prefix) {
  if (bytes.length < prefix.length) return false;
  for (var i = 0; i < prefix.length; i++) {
    if (bytes[i] != prefix[i]) return false;
  }
  return true;
}

/// Returns true if [bytes] (from [startOffset]) form strictly valid UTF-8
/// according to RFC 3629.
///
/// Rejects overlong encodings, UTF-16 surrogates (U+D800..U+DFFF), code points
/// above U+10FFFF, stray continuation bytes, and truncated sequences.
bool isValidUtf8(Uint8List bytes, {int startOffset = 0}) {
  var i = startOffset;
  final length = bytes.length;
  while (i < length) {
    final b0 = bytes[i];
    if (b0 <= 0x7F) {
      i++;
      continue;
    }
    if (b0 >= 0xC2 && b0 <= 0xDF) {
      if (i + 1 >= length) return false;
      if ((bytes[i + 1] & 0xC0) != 0x80) return false;
      i += 2;
      continue;
    }
    if (b0 >= 0xE0 && b0 <= 0xEF) {
      if (i + 2 >= length) return false;
      final b1 = bytes[i + 1];
      if ((bytes[i + 2] & 0xC0) != 0x80) return false;
      if (b0 == 0xE0) {
        if (b1 < 0xA0 || b1 > 0xBF) return false;
      } else if (b0 == 0xED) {
        if (b1 < 0x80 || b1 > 0x9F) return false;
      } else {
        if ((b1 & 0xC0) != 0x80) return false;
      }
      i += 3;
      continue;
    }
    if (b0 >= 0xF0 && b0 <= 0xF4) {
      if (i + 3 >= length) return false;
      final b1 = bytes[i + 1];
      if ((bytes[i + 2] & 0xC0) != 0x80) return false;
      if ((bytes[i + 3] & 0xC0) != 0x80) return false;
      if (b0 == 0xF0) {
        if (b1 < 0x90 || b1 > 0xBF) return false;
      } else if (b0 == 0xF4) {
        if (b1 < 0x80 || b1 > 0x8F) return false;
      } else {
        if ((b1 & 0xC0) != 0x80) return false;
      }
      i += 4;
      continue;
    }
    return false;
  }
  return true;
}

Uint8List _withoutPrefix(Uint8List bytes, List<int> prefix) =>
    prefix.isNotEmpty && _startsWith(bytes, prefix)
    ? Uint8List.sublistView(bytes, prefix.length)
    : bytes;
