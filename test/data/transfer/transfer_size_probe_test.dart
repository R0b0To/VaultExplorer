import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_size_probe.dart';

/// A file of [size] bytes, read the way the provider's chunk reader answers:
/// short at the end, empty past it, null for a failure.
ChunkReader fileOf(int size, {bool fails = false, bool throws = false}) {
  return (offset, length) async {
    if (throws) throw StateError('boom');
    if (fails) return null;
    final end = (offset + length) > size ? size : offset + length;
    final n = end > offset ? end - offset : 0;
    return Uint8List(n);
  };
}

void main() {
  group('what a reported size of 0 hides', () {
    test('an empty file is empty', () async {
      expect(await probeSourceContent(fileOf(0)), SourceContent.empty);
    });

    test('a file with bytes is not empty, whatever size was reported', () async {
      expect(await probeSourceContent(fileOf(5)), SourceContent.hasContent);
    });

    test('a failed read does not say the file is empty', () async {
      expect(
        await probeSourceContent(fileOf(5, fails: true)),
        SourceContent.unreadable,
      );
      expect(
        await probeSourceContent(fileOf(5, throws: true)),
        SourceContent.unreadable,
      );
    });
  });

  group('confirming a destination by reading it', () {
    test('a file of exactly the expected size is confirmed', () async {
      expect(await hasExactlyBytes(fileOf(100), 100), isTrue);
    });

    test('a short file is not confirmed', () async {
      expect(await hasExactlyBytes(fileOf(99), 100), isFalse);
      expect(await hasExactlyBytes(fileOf(0), 100), isFalse);
    });

    test('a longer file is not confirmed', () async {
      expect(await hasExactlyBytes(fileOf(101), 100), isFalse);
    });

    test('a failed read is not a confirmation', () async {
      expect(await hasExactlyBytes(fileOf(100, fails: true), 100), isFalse);
      expect(await hasExactlyBytes(fileOf(100, throws: true), 100), isFalse);
    });

    test('nothing can be confirmed for a size that is not positive', () async {
      expect(await hasExactlyBytes(fileOf(0), 0), isFalse);
      expect(await hasExactlyBytes(fileOf(10), -1), isFalse);
    });
  });
}
