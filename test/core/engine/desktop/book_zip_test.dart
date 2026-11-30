import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/book_zip.dart';

import 'zip_test_builder.dart';

Uint8List bytesOf(String s) => Uint8List.fromList(s.codeUnits);

Matcher failsWith(BookError error) => throwsA(isA<BookFormatException>().having((e) => e.error, 'error', error));

/// Sets bits in the first central directory record of [zip] (general-purpose flags at +8, method at +10, sizes at +20 / +24).
Uint8List patchCentral(Uint8List zip, {int? flags, int? method, int? uncompressedSize}) {
  final out = Uint8List.fromList(zip);
  final b = ByteData.sublistView(out);
  var i = out.length - 22;
  while (i >= 0 && b.getUint32(i, Endian.little) != 0x02014b50) {
    i--;
  }
  if (flags != null) b.setUint16(i + 8, flags, Endian.little);
  if (method != null) b.setUint16(i + 10, method, Endian.little);
  if (uncompressedSize != null) b.setUint32(i + 24, uncompressedSize, Endian.little);
  return out;
}

void main() {
  group('reading', () {
    test('lists entries and reads stored and deflated content back', () async {
      final text = bytesOf('hello hello hello hello hello' * 50);
      final raw = Uint8List.fromList(List<int>.generate(4096, (i) => (i * 31) & 0xFF));
      final src = MemorySource(buildZip([ZipSpec('a/page 1.txt', text), ZipSpec('b.bin', raw, deflate: false), const ZipSpec('dir/', [])]));

      final dir = await readZipDirectory(src);
      expect(dir.entries.map((e) => e.name), ['a/page 1.txt', 'b.bin', 'dir/']);
      expect(dir.find('dir/')!.isDirectory, isTrue);
      expect(dir.find('a/page 1.txt')!.method, 8);
      expect(dir.find('b.bin')!.method, 0);

      expect(await readZipEntry(src, dir.find('a/page 1.txt')!), text);
      expect(await readZipEntry(src, dir.find('b.bin')!), raw);
    });

    test('find falls back to a case-insensitive match', () async {
      final src = MemorySource(buildZip([ZipSpec('OEBPS/Text/Ch1.xhtml', bytesOf('x'))]));
      final dir = await readZipDirectory(src);
      expect(dir.find('oebps/text/ch1.xhtml'), isNotNull);
      expect(dir.find('oebps/text/missing.xhtml'), isNull);
    });

    test('reading one entry of a large archive reads only a small part of it', () async {
      final random = Random(7);
      final filler = Uint8List.fromList(List<int>.generate(3 * 1024 * 1024, (_) => random.nextInt(256)));
      final src = MemorySource(buildZip([ZipSpec('big.bin', filler, deflate: false), ZipSpec('page.txt', bytesOf('tiny page'))]));

      final dir = await readZipDirectory(src);
      final afterDirectory = src.bytesRead;
      expect(await readZipEntry(src, dir.find('page.txt')!), bytesOf('tiny page'));

      // The whole point of the reader: no scan from the start, no whole-file copy.
      expect(src.bytesRead, lessThan(src.size ~/ 10), reason: 'read ${src.bytesRead} of ${src.size}');
      expect(src.bytesRead - afterDirectory, lessThan(4096));
    });

    test('utf-8 names survive', () async {
      final src = MemorySource(buildZip([const ZipSpec('漫画/第01話.jpg', [1, 2, 3])]));
      expect((await readZipDirectory(src)).entries.single.name, '漫画/第01話.jpg');
    });

    test('an archive comment does not hide the directory', () async {
      final src = MemorySource(buildZip([ZipSpec('a.txt', bytesOf('abc'))], comment: 'x' * 3000));
      final dir = await readZipDirectory(src);
      expect(await readZipEntry(src, dir.find('a.txt')!), bytesOf('abc'));
    });

    test('an empty archive has no entries', () async {
      expect((await readZipDirectory(MemorySource(buildZip([])))).entries, isEmpty);
    });

    test('a source that answers in small pieces is read to the end', () async {
      final text = bytesOf('page content ' * 2000);
      final zip = buildZip([ZipSpec('p.txt', text), ZipSpec('q.txt', bytesOf('second'))]);
      final src = FunctionByteSource(size: zip.length, read: (offset, length) async => Uint8List.sublistView(zip, offset, min(zip.length, offset + min(length, 1000))));
      final dir = await readZipDirectory(src);
      expect(await readZipEntry(src, dir.find('p.txt')!), text);
      expect(await readZipEntry(src, dir.find('q.txt')!), bytesOf('second'));
    });
  });

  group('Zip64', () {
    test('sizes and offsets in the Zip64 extra field and a Zip64 end record', () async {
      final text = bytesOf('zip64 content ' * 100);
      final src = MemorySource(buildZip([ZipSpec('a.txt', text), ZipSpec('b.bin', bytesOf('stored'), deflate: false)], zip64: true));
      final dir = await readZipDirectory(src);
      expect(dir.entries.map((e) => e.name), ['a.txt', 'b.bin']);
      expect(dir.find('a.txt')!.size, text.length);
      expect(await readZipEntry(src, dir.find('a.txt')!), text);
      expect(await readZipEntry(src, dir.find('b.bin')!), bytesOf('stored'));
    });
  });

  group('refusals', () {
    test('a file that is not a zip is NOT_ZIP', () async {
      final src = MemorySource(bytesOf('Rar!\x1a\x07\x01\x00' * 10));
      await expectLater(readZipDirectory(src), failsWith(BookError.notZip));
    });

    test('a tiny file is NOT_ZIP too', () async {
      await expectLater(readZipDirectory(MemorySource(Uint8List(5))), failsWith(BookError.notZip));
    });

    test('encrypted entries are refused so the caller can fall back', () async {
      final patched = patchCentral(buildZip([ZipSpec('secret.jpg', Uint8List(100)..fillRange(0, 100, 5))]), flags: 0x0801);
      final src = MemorySource(patched);
      final entry = (await readZipDirectory(src)).entries.single;
      expect(entry.isEncrypted, isTrue);
      await expectLater(readZipEntry(src, entry), failsWith(BookError.encrypted));
    });

    test('an exotic compression method is UNSUPPORTED', () async {
      final src = MemorySource(patchCentral(buildZip([ZipSpec('a.bin', bytesOf('abc'), deflate: false)]), method: 12));
      final entry = (await readZipDirectory(src)).entries.single;
      await expectLater(readZipEntry(src, entry), failsWith(BookError.unsupported));
    });

    test('an entry above the cap is TOO_LARGE before anything is read', () async {
      final src = MemorySource(buildZip([ZipSpec('bomb.bin', Uint8List(2 * 1024 * 1024))]));
      final entry = (await readZipDirectory(src)).entries.single;
      final before = src.bytesRead;
      await expectLater(readZipEntry(src, entry, maxBytes: 1024), failsWith(BookError.tooLarge));
      expect(src.bytesRead, before);
    });

    test('a decompression bomb that lies about its size is cut off while inflating', () async {
      // The directory says 100 bytes; the data inflates to 2 MiB.
      final src = MemorySource(patchCentral(buildZip([ZipSpec('bomb.bin', Uint8List(2 * 1024 * 1024))]), uncompressedSize: 100));
      final entry = (await readZipDirectory(src)).entries.single;
      await expectLater(readZipEntry(src, entry, maxBytes: 64 * 1024), failsWith(BookError.tooLarge));
    });

    test('damaged compressed data is CORRUPT', () async {
      final random = Random(3);
      final zip = buildZip([ZipSpec('a.txt', Uint8List.fromList(List<int>.generate(20000, (_) => 'abcdefgh'.codeUnitAt(random.nextInt(8)))))]);
      final entry = (await readZipDirectory(MemorySource(zip))).entries.single;
      // Overwrite the middle of the compressed data (not the headers around it).
      final dataStart = entry.localHeaderOffset + 30 + entry.name.length;
      final damaged = Uint8List.fromList(zip);
      for (var i = dataStart + 100; i < dataStart + 200; i++) {
        damaged[i] = 0xFF;
      }
      final src = MemorySource(damaged);
      await expectLater(readZipEntry(src, (await readZipDirectory(src)).entries.single), failsWith(BookError.corrupt));
    });

    test('a damaged local header is CORRUPT', () async {
      final zip = Uint8List.fromList(buildZip([ZipSpec('a.txt', bytesOf('abc'))]));
      zip[0] = 0;
      final src = MemorySource(zip);
      final entry = (await readZipDirectory(src)).entries.single;
      await expectLater(readZipEntry(src, entry), failsWith(BookError.corrupt));
    });

    test('a truncated archive does not hang or crash', () async {
      final full = buildZip([ZipSpec('a.txt', Uint8List.fromList(List<int>.generate(5000, (i) => i & 0xFF)))]);
      final src = MemorySource(Uint8List.sublistView(full, 0, full.length ~/ 2));
      Future<void> read() async {
        final dir = await readZipDirectory(src);
        for (final e in dir.entries) {
          await readZipEntry(src, e);
        }
      }

      await expectLater(read(), throwsA(isA<BookFormatException>()));
    });

    test('every prefix of an archive gives a book error, never anything else', () async {
      final full = buildZip([ZipSpec('a.txt', bytesOf('hello ' * 100)), ZipSpec('b.bin', bytesOf('stored'), deflate: false)], zip64: true);
      for (var n = 0; n < full.length; n += 7) {
        final src = MemorySource(Uint8List.sublistView(full, 0, n));
        try {
          final dir = await readZipDirectory(src);
          for (final e in dir.entries) {
            await readZipEntry(src, e);
          }
        } on BookFormatException {
          // expected
        }
      }
    });
  });

  group('file source', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('ve_book_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('reads a real file, and many reads at once do not collide', () async {
      final text = bytesOf('on disk ' * 3000);
      final file = File('${tmp.path}/a.cbz')..writeAsBytesSync(buildZip([ZipSpec('p.txt', text), ZipSpec('q.txt', bytesOf('second'))]));
      final src = (await HostFileByteSource.open(file.path))!;
      expect(src.size, file.lengthSync());
      final dir = await readZipDirectory(src);
      final results = await Future.wait([for (var i = 0; i < 20; i++) readZipEntry(src, dir.find(i.isEven ? 'p.txt' : 'q.txt')!)]);
      for (var i = 0; i < 20; i++) {
        expect(results[i], i.isEven ? text : bytesOf('second'));
      }
      await src.close();
    });

    test('a missing file is null', () async {
      expect(await HostFileByteSource.open('${tmp.path}/nope.cbz'), isNull);
    });
  });
}
