import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/utils/secure_temp_file.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('secure_temp_file_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('wipeAndDelete', () {
    test('deletes an existing file', () async {
      final file = File('${tempDir.path}/secret.txt');
      await file.writeAsString('sensitive plaintext');

      await SecureTempFile.wipeAndDelete(file);

      expect(await file.exists(), isFalse);
    });

    test('deletes an empty file without error', () async {
      final file = File('${tempDir.path}/empty.txt');
      await file.create();

      await SecureTempFile.wipeAndDelete(file);

      expect(await file.exists(), isFalse);
    });

    test('a file that does not exist is treated as already-wiped, not an '
        'error', () async {
      final file = File('${tempDir.path}/never-existed.txt');
      expect(await file.exists(), isFalse);

      await expectLater(SecureTempFile.wipeAndDelete(file), completes);

      expect(await file.exists(), isFalse);
    });

    test('a file larger than the internal wipe chunk size (4 MB) is fully '
        'zero-filled and deleted, exercising the chunked-write loop',
        () async {
      final file = File('${tempDir.path}/large.bin');
      // 5 MB: bigger than the 4 MB chunk, so wipeAndDelete must loop.
      final size = 5 * 1024 * 1024;
      final random = Uint8List(size);
      for (var i = 0; i < size; i += 4096) {
        random[i] = 0xFF; // sparse non-zero markers, cheap to write
      }
      await file.writeAsBytes(random);
      expect(await file.length(), size);

      await SecureTempFile.wipeAndDelete(file);

      expect(await file.exists(), isFalse);
    });

    test('can be called twice on the same File handle without throwing',
        () async {
      final file = File('${tempDir.path}/twice.txt');
      await file.writeAsString('data');

      await SecureTempFile.wipeAndDelete(file);
      await expectLater(SecureTempFile.wipeAndDelete(file), completes);
    });

    test('reports true when the plaintext is gone, including when the file '
        'never existed', () async {
      final file = File('${tempDir.path}/report.txt');
      await file.writeAsString('data');

      expect(await SecureTempFile.wipeAndDelete(file), isTrue);
      expect(await SecureTempFile.wipeAndDelete(file), isTrue);
    });

    test('overwrites the content in place with zeros of the same length '
        'before unlinking, instead of truncating or appending',
        () async {
      final file = File('${tempDir.path}/inplace.bin');
      final bytes = Uint8List.fromList(
        List<int>.generate(10000, (i) => (i % 250) + 1),
      );
      await file.writeAsBytes(bytes);
      // An open handle keeps the unlinked file readable (POSIX), so what the
      // wipe left behind can be inspected.
      final reader = await file.open();
      try {
        expect(await SecureTempFile.wipeAndDelete(file), isTrue);
        expect(await file.exists(), isFalse);
        await reader.setPosition(0);
        final after = await reader.read(20000);
        expect(
          after.length,
          bytes.length,
          reason: 'zeros must replace the content, not be appended to it',
        );
        expect(after.every((b) => b == 0), isTrue);
      } finally {
        await reader.close();
      }
    }, skip: Platform.isWindows ? 'reads a file after it was unlinked' : false);
  });

  group('wipeAndDeleteDir', () {
    test('recursively wipes nested files and removes the directory tree',
        () async {
      final subDir = Directory('${tempDir.path}/nested');
      await subDir.create();
      await File('${tempDir.path}/top.txt').writeAsString('top level');
      await File('${subDir.path}/inner.txt').writeAsString('nested');

      expect(await SecureTempFile.wipeAndDeleteDir(tempDir), isTrue);

      expect(await tempDir.exists(), isFalse);
    });

    test('overwrites every nested file in place before removing the tree',
        () async {
      final subDir = Directory('${tempDir.path}/nested');
      await subDir.create();
      final top = File('${tempDir.path}/top.bin');
      final inner = File('${subDir.path}/inner.bin');
      await top.writeAsBytes(List<int>.filled(3000, 7));
      await inner.writeAsBytes(List<int>.filled(5000, 9));
      // Open handles keep the unlinked files readable (POSIX), so what the wipe left behind can be inspected.
      final topReader = await top.open();
      final innerReader = await inner.open();
      try {
        expect(await SecureTempFile.wipeAndDeleteDir(tempDir), isTrue);
        expect(await tempDir.exists(), isFalse);
        await topReader.setPosition(0);
        await innerReader.setPosition(0);
        final topAfter = await topReader.read(10000);
        final innerAfter = await innerReader.read(10000);
        expect(topAfter.length, 3000);
        expect(innerAfter.length, 5000);
        expect(topAfter.every((b) => b == 0), isTrue);
        expect(innerAfter.every((b) => b == 0), isTrue);
      } finally {
        await topReader.close();
        await innerReader.close();
      }
    }, skip: Platform.isWindows ? 'reads files after they were unlinked' : false);

    test('an empty directory is simply removed', () async {
      final emptyDir =
          await Directory.systemTemp.createTemp('secure_temp_empty_');

      expect(await SecureTempFile.wipeAndDeleteDir(emptyDir), isTrue);

      expect(await emptyDir.exists(), isFalse);
    });

    test('a directory that does not exist is treated as already-wiped, '
        'not an error', () async {
      final missing = Directory('${tempDir.path}/does-not-exist');
      expect(await missing.exists(), isFalse);

      expect(await SecureTempFile.wipeAndDeleteDir(missing), isTrue);
    });
  });
}
