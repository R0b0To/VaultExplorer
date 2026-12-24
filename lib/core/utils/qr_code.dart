/// A QR code (ISO/IEC 18004) encoder for byte mode, enough to print an armored
/// age file. Decoding is the engine's job (ZXing); this only draws.
library;

import 'dart:typed_data';

/// Error correction codewords per block, by level (L, M, Q, H) and version.
const List<List<int>> _eccPerBlock = [
  [7, 10, 15, 20, 26, 18, 20, 24, 30, 18, 20, 24, 26, 30, 22, 24, 28, 30, 28, 28, 28, 28, 30, 30, 26, 28, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30],
  [10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22, 24, 24, 28, 28, 26, 26, 26, 26, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28],
  [13, 22, 18, 26, 18, 24, 18, 22, 20, 24, 28, 26, 24, 20, 30, 24, 28, 28, 26, 30, 28, 30, 30, 30, 30, 28, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30],
  [17, 28, 22, 16, 22, 28, 26, 26, 24, 28, 24, 28, 22, 24, 24, 30, 28, 28, 26, 28, 30, 24, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30],
];

/// Number of error correction blocks, by level (L, M, Q, H) and version.
const List<List<int>> _blockCount = [
  [1, 1, 1, 1, 1, 2, 2, 2, 2, 4, 4, 4, 4, 4, 6, 6, 6, 6, 7, 8, 8, 9, 9, 10, 12, 12, 12, 13, 14, 15, 16, 17, 18, 19, 19, 20, 21, 22, 24, 25],
  [1, 1, 1, 2, 2, 4, 4, 4, 5, 5, 5, 8, 9, 9, 10, 10, 11, 13, 14, 16, 17, 17, 18, 20, 21, 23, 25, 26, 28, 29, 31, 33, 35, 37, 38, 40, 43, 45, 47, 49],
  [1, 1, 2, 2, 4, 4, 6, 6, 8, 8, 8, 10, 12, 16, 12, 17, 16, 18, 21, 20, 23, 23, 25, 27, 29, 34, 34, 35, 38, 40, 43, 45, 48, 51, 53, 56, 59, 62, 65, 68],
  [1, 1, 2, 4, 4, 4, 5, 6, 8, 8, 11, 11, 16, 16, 18, 16, 19, 21, 25, 25, 25, 34, 30, 32, 35, 37, 40, 42, 45, 48, 51, 54, 57, 60, 63, 66, 70, 74, 77, 81],
];

/// The two-bit level indicator of the format information, for L, M, Q, H.
const List<int> _levelBits = [1, 0, 3, 2];

enum QrLevel { low, medium, quartile, high }

/// The modules of one symbol, without the quiet zone (which the painter adds).
class QrCode {
  QrCode._(this.version, this.level) : size = version * 4 + 17 {
    _dark = Uint8List(size * size);
    _function = Uint8List(size * size);
  }

  final int version;
  final QrLevel level;
  final int size;
  late final Uint8List _dark;
  late final Uint8List _function;

  bool isDark(int x, int y) => _dark[y * size + x] != 0;

  /// The most bytes a version and level can carry.
  static int capacity(int version, QrLevel level) {
    final header = 4 + (version < 10 ? 8 : 16);
    return (_dataCodewords(version, level) * 8 - header) ~/ 8;
  }

  /// The smallest symbol that holds [data], at medium error correction or
  /// better (low only when nothing else fits). Null when [data] is longer than
  /// any symbol can carry (2,953 bytes).
  static QrCode? encode(List<int> data) {
    for (final wanted in const [QrLevel.medium, QrLevel.low]) {
      for (var version = 1; version <= 40; version++) {
        if (data.length > capacity(version, wanted)) continue;
        var level = wanted;
        // More correction is free when it does not need a bigger symbol.
        for (final higher in QrLevel.values) {
          if (higher.index > level.index && data.length <= capacity(version, higher)) {
            level = higher;
          }
        }
        return encodeAt(data, version, level);
      }
    }
    return null;
  }

  /// [data] in exactly this version and level. It must fit (see [capacity]).
  static QrCode encodeAt(List<int> data, int version, QrLevel level) {
    if (data.length > capacity(version, level)) {
      throw ArgumentError('${data.length} bytes do not fit version $version');
    }
    final code = QrCode._(version, level);
    code._drawFunctionPatterns();
    code._drawCodewords(_addErrorCorrection(_dataBytes(data, version, level), version, level));
    var best = 0;
    var bestPenalty = -1;
    for (var mask = 0; mask < 8; mask++) {
      code._applyMask(mask);
      code._drawFormat(mask);
      final penalty = code._penalty();
      if (bestPenalty < 0 || penalty < bestPenalty) {
        best = mask;
        bestPenalty = penalty;
      }
      code._applyMask(mask); // XOR again to undo
    }
    code._applyMask(best);
    code._drawFormat(best);
    return code;
  }

  static int _rawModules(int version) {
    var result = (16 * version + 128) * version + 64;
    if (version >= 2) {
      final alignments = version ~/ 7 + 2;
      result -= (25 * alignments - 10) * alignments - 55;
      if (version >= 7) result -= 36;
    }
    return result;
  }

  static int _dataCodewords(int version, QrLevel level) =>
      _rawModules(version) ~/ 8 -
      _eccPerBlock[level.index][version - 1] * _blockCount[level.index][version - 1];

  /// Mode, length, the bytes, terminator and padding.
  static Uint8List _dataBytes(List<int> data, int version, QrLevel level) {
    final out = Uint8List(_dataCodewords(version, level));
    var bits = 0;
    void append(int value, int length) {
      for (var i = length - 1; i >= 0; i--, bits++) {
        out[bits >> 3] |= ((value >> i) & 1) << (7 - (bits & 7));
      }
    }

    append(4, 4); // byte mode
    append(data.length, version < 10 ? 8 : 16);
    for (final byte in data) {
      append(byte, 8);
    }
    // The terminator and the bit padding are zeros, which the buffer already is.
    var used = bits + 4 > out.length * 8 ? out.length * 8 : bits + 4;
    used = (used + 7) ~/ 8;
    for (var i = used, pad = 0xEC; i < out.length; i++, pad ^= 0xEC ^ 0x11) {
      out[i] = pad;
    }
    return out;
  }

  /// Multiplication in GF(2^8) modulo x^8 + x^4 + x^3 + x^2 + 1.
  static int _multiply(int x, int y) {
    var z = 0;
    for (var i = 7; i >= 0; i--) {
      z = (z << 1) ^ ((z >> 7) * 0x11D);
      z ^= ((y >> i) & 1) * x;
    }
    return z & 0xFF;
  }

  /// Splits into blocks, appends Reed-Solomon codewords and interleaves.
  static Uint8List _addErrorCorrection(Uint8List data, int version, QrLevel level) {
    final blocks = _blockCount[level.index][version - 1];
    final eccLength = _eccPerBlock[level.index][version - 1];
    final raw = _rawModules(version) ~/ 8;
    final shortBlocks = blocks - raw % blocks;
    final shortData = raw ~/ blocks - eccLength;

    final divisor = Uint8List(eccLength)..[eccLength - 1] = 1;
    var root = 1;
    for (var i = 0; i < eccLength; i++) {
      for (var j = 0; j < eccLength; j++) {
        divisor[j] = _multiply(divisor[j], root);
        if (j + 1 < eccLength) divisor[j] ^= divisor[j + 1];
      }
      root = _multiply(root, 2);
    }

    final dataBlocks = <Uint8List>[];
    final eccBlocks = <Uint8List>[];
    var offset = 0;
    for (var b = 0; b < blocks; b++) {
      final length = shortData + (b < shortBlocks ? 0 : 1);
      final block = Uint8List.sublistView(data, offset, offset + length);
      offset += length;
      final remainder = Uint8List(eccLength);
      for (final byte in block) {
        final factor = byte ^ remainder[0];
        remainder.setRange(0, eccLength - 1, remainder, 1);
        remainder[eccLength - 1] = 0;
        for (var i = 0; i < eccLength; i++) {
          remainder[i] ^= _multiply(divisor[i], factor);
        }
      }
      dataBlocks.add(block);
      eccBlocks.add(remainder);
    }

    final out = Uint8List(raw);
    var at = 0;
    for (var i = 0; i <= shortData; i++) {
      for (final block in dataBlocks) {
        if (i < block.length) out[at++] = block[i];
      }
    }
    for (var i = 0; i < eccLength; i++) {
      for (final block in eccBlocks) {
        out[at++] = block[i];
      }
    }
    return out;
  }

  void _set(int x, int y, bool dark) {
    _dark[y * size + x] = dark ? 1 : 0;
    _function[y * size + x] = 1;
  }

  List<int> _alignmentPositions() {
    if (version == 1) return const [];
    final count = version ~/ 7 + 2;
    final step = version == 32 ? 26 : (version * 4 + count * 2 + 1) ~/ (count * 2 - 2) * 2;
    return [6, for (var i = count - 2; i >= 0; i--) size - 7 - i * step];
  }

  void _drawFunctionPatterns() {
    for (var i = 0; i < size; i++) {
      _set(6, i, i.isEven);
      _set(i, 6, i.isEven);
    }
    // Finder patterns with their light separators.
    for (final (cx, cy) in [(3, 3), (size - 4, 3), (3, size - 4)]) {
      for (var dy = -4; dy <= 4; dy++) {
        for (var dx = -4; dx <= 4; dx++) {
          final x = cx + dx, y = cy + dy;
          final ring = dx.abs() > dy.abs() ? dx.abs() : dy.abs();
          if (x >= 0 && x < size && y >= 0 && y < size) _set(x, y, ring != 2 && ring != 4);
        }
      }
    }
    final positions = _alignmentPositions();
    final last = positions.length - 1;
    for (var i = 0; i <= last; i++) {
      for (var j = 0; j <= last; j++) {
        if ((i == 0 && j == 0) || (i == 0 && j == last) || (i == last && j == 0)) continue;
        for (var dy = -2; dy <= 2; dy++) {
          for (var dx = -2; dx <= 2; dx++) {
            _set(positions[i] + dx, positions[j] + dy, (dx.abs() == 2 || dy.abs() == 2) || (dx == 0 && dy == 0));
          }
        }
      }
    }
    _drawFormat(0); // reserves the area; redrawn once the mask is chosen
    if (version >= 7) {
      var remainder = version;
      for (var i = 0; i < 12; i++) {
        remainder = (remainder << 1) ^ ((remainder >> 11) * 0x1F25);
      }
      final bits = version << 12 | remainder;
      for (var i = 0; i < 18; i++) {
        final dark = (bits >> i) & 1 != 0;
        _set(size - 11 + i % 3, i ~/ 3, dark);
        _set(i ~/ 3, size - 11 + i % 3, dark);
      }
    }
  }

  void _drawFormat(int mask) {
    final data = _levelBits[level.index] << 3 | mask;
    var remainder = data;
    for (var i = 0; i < 10; i++) {
      remainder = (remainder << 1) ^ ((remainder >> 9) * 0x537);
    }
    final bits = (data << 10 | remainder) ^ 0x5412;
    bool bit(int i) => (bits >> i) & 1 != 0;
    for (var i = 0; i <= 5; i++) {
      _set(8, i, bit(i));
    }
    _set(8, 7, bit(6));
    _set(8, 8, bit(7));
    _set(7, 8, bit(8));
    for (var i = 9; i < 15; i++) {
      _set(14 - i, 8, bit(i));
    }
    for (var i = 0; i < 8; i++) {
      _set(size - 1 - i, 8, bit(i));
    }
    for (var i = 8; i < 15; i++) {
      _set(8, size - 15 + i, bit(i));
    }
    _set(8, size - 8, true);
  }

  /// Zig-zags upwards and downwards through two-column strips, right to left.
  void _drawCodewords(Uint8List codewords) {
    var i = 0;
    for (var right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5; // the vertical timing column
      for (var v = 0; v < size; v++) {
        for (var j = 0; j < 2; j++) {
          final x = right - j;
          final upward = (right + 1) & 2 == 0;
          final y = upward ? size - 1 - v : v;
          if (_function[y * size + x] == 0 && i < codewords.length * 8) {
            _dark[y * size + x] = (codewords[i >> 3] >> (7 - (i & 7))) & 1;
            i++;
          }
        }
      }
    }
  }

  void _applyMask(int mask) {
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (_function[y * size + x] != 0) continue;
        final flip = switch (mask) {
          0 => (x + y) % 2 == 0,
          1 => y % 2 == 0,
          2 => x % 3 == 0,
          3 => (x + y) % 3 == 0,
          4 => (x ~/ 3 + y ~/ 2) % 2 == 0,
          5 => x * y % 2 + x * y % 3 == 0,
          6 => (x * y % 2 + x * y % 3) % 2 == 0,
          _ => ((x + y) % 2 + x * y % 3) % 2 == 0,
        };
        if (flip) _dark[y * size + x] ^= 1;
      }
    }
  }

  /// The standard's mask score: long runs, 2x2 blocks, finder look-alikes and
  /// an uneven share of dark modules. Lower is easier to scan.
  int _penalty() {
    var score = 0;
    var darkCount = 0;
    for (var pass = 0; pass < 2; pass++) {
      for (var a = 0; a < size; a++) {
        var run = 0;
        var color = -1;
        var window = 0;
        for (var b = 0; b < size; b++) {
          final module = _dark[pass == 0 ? a * size + b : b * size + a];
          if (module == color) {
            run++;
            if (run == 5) score += 3;
            if (run > 5) score += 1;
          } else {
            color = module;
            run = 1;
          }
          window = ((window << 1) | module) & 0x7FF;
          if (b >= 10 && (window == 0x5D0 || window == 0x05D)) score += 40;
          if (pass == 0) darkCount += module;
        }
      }
    }
    for (var y = 0; y < size - 1; y++) {
      for (var x = 0; x < size - 1; x++) {
        final i = y * size + x;
        final m = _dark[i];
        if (m == _dark[i + 1] && m == _dark[i + size] && m == _dark[i + size + 1]) score += 3;
      }
    }
    final total = size * size;
    final k = ((darkCount * 20 - total * 10).abs() + total - 1) ~/ total - 1;
    return score + k * 10;
  }
}
