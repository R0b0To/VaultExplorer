import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_image_probe.dart';

// A minimal PNG header: 8 signature bytes, an IHDR chunk with the size, then enough padding to reach [total] bytes.
Uint8List png(int w, int h, {int total = 100}) {
  List<int> be32(int v) => [v >> 24 & 0xFF, v >> 16 & 0xFF, v >> 8 & 0xFF, v & 0xFF];
  final head = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, ...be32(13), ...'IHDR'.codeUnits, ...be32(w), ...be32(h), 8, 6, 0, 0, 0];
  return Uint8List.fromList([...head, ...List<int>.filled(total > head.length ? total - head.length : 0, 0)]);
}

// A JPEG with [padding] bytes of unrelated segments before its frame header.
Uint8List jpegWithPadding(int w, int h, int padding) {
  List<int> be16(int v) => [v >> 8 & 0xFF, v & 0xFF];
  final out = <int>[0xFF, 0xD8];
  var left = padding;
  while (left > 0) {
    final n = left > 60000 ? 60000 : left;
    out.addAll([0xFF, 0xE2, ...be16(n + 2), ...List<int>.filled(n, 0x55)]);
    left -= n;
  }
  out.addAll([0xFF, 0xC0, ...be16(17), 8, ...be16(h), ...be16(w), 3, 1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1]);
  out.addAll([0xFF, 0xDA, 0, 12, 3, 1, 0, 2, 0x11, 3, 0x11, 0, 63, 0]);
  return Uint8List.fromList(out);
}

/// A reader over in-memory files that also records what was asked for.
class _Files {
  _Files(this.files);

  final Map<String, Uint8List> files;
  final asked = <(String, int, int)>[];

  Future<Uint8List?> read(String path, int offset, int length) async {
    asked.add((path, offset, length));
    final f = files[path];
    if (f == null) return null;
    final end = offset + length > f.length ? f.length : offset + length;
    return Uint8List.sublistView(f, offset, end);
  }
}

void main() {
  group('DesktopImageProbe', () {
    test('answers one width and one height per file, in order, 0 0 for what cannot be read', () async {
      final files = _Files({'a.png': png(33, 77), 'b.png': png(640, 480), 'text.txt': Uint8List.fromList([for (var i = 0; i < 10; i++) ...'not a picture'.codeUnits])});
      final probe = DesktopImageProbe(readRange: files.read);
      expect(await probe.probeAll(['a.png', 'missing.png', 'text.txt', 'b.png']), [33, 77, 0, 0, 0, 0, 640, 480]);
    });

    test('an empty list is an empty answer', () async {
      expect(await DesktopImageProbe(readRange: _Files({}).read).probeAll([]), isEmpty);
    });

    test('a file whose header is in the first read costs one read of 32 KiB', () async {
      final files = _Files({'a.png': png(10, 20, total: 200000)});
      final size = await DesktopImageProbe(readRange: files.read).probe('a.png');
      expect(size, (width: 10, height: 20));
      expect(files.asked, [('a.png', 0, DesktopImageProbe.firstRead)]);
    });

    test('a header further in is found with a few bigger reads, never above the limit', () async {
      final files = _Files({'big.jpg': jpegWithPadding(90, 40, 300000)});
      final size = await DesktopImageProbe(readRange: files.read).probe('big.jpg');
      expect(size, (width: 90, height: 40));
      expect(files.asked.length, lessThan(6), reason: 'the reads grow, they do not creep');
      for (final (_, offset, length) in files.asked) {
        expect(offset, 0);
        expect(length, lessThanOrEqualTo(DesktopImageProbe.maxRead));
      }
    });

    test('a header beyond the limit is "unknown", not an endless read', () async {
      final files = _Files({'huge.jpg': jpegWithPadding(90, 40, 2 * DesktopImageProbe.maxRead)});
      expect(await DesktopImageProbe(readRange: files.read).probe('huge.jpg'), isNull);
      expect(files.asked.length, lessThan(8));
    });

    test('an empty file and a reader that fails are "unknown"', () async {
      expect(await DesktopImageProbe(readRange: _Files({'e': Uint8List(0)}).read).probe('e'), isNull);
      final failing = DesktopImageProbe(readRange: (path, offset, length) async => throw const FileSystemException('denied'));
      expect(await failing.probe('x'), isNull);
      expect(await failing.probeAll(['x', 'y']), [0, 0, 0, 0]);
    });
  });

  group('readHostRange', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('ve_probe_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('reads from the start, a short read at the end, and null for a missing file', () async {
      final f = File('${tmp.path}/a.bin')..writeAsBytesSync(List<int>.generate(100, (i) => i));
      expect((await readHostRange(f.path, 0, 10))!, List<int>.generate(10, (i) => i));
      expect((await readHostRange(f.path, 95, 10))!.length, 5);
      expect(await readHostRange('${tmp.path}/nope.bin', 0, 10), isNull);
    });

    test('works end to end on a real file', () async {
      final f = File('${tmp.path}/p.png')..writeAsBytesSync(png(123, 45));
      expect(await DesktopImageProbe(readRange: readHostRange).probeAll([f.path]), [123, 45]);
    });
  });
}
