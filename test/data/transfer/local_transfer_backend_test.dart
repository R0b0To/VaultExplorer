import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/local_transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';

import 'transfer_test_support.dart';

/// Runs the real planner + executor against real files in a temp directory.
void main() {
  late Directory root;
  late Directory srcRoot;
  late Directory dstRoot;

  setUp(() {
    root = Directory.systemTemp.createTempSync('velocal');
    srcRoot = Directory('${root.path}/src')..createSync();
    dstRoot = Directory('${root.path}/dst')..createSync();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String rel, int size, {String base = 'src'}) {
    final f = File('${root.path}/$base/$rel');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(
      Uint8List.fromList(List<int>.generate(size, (i) => i % 251)),
    );
  }

  LocalTransferBackend backend({
    TestControl? control,
    void Function(int)? onBytes,
    void Function(String, int)? onDirectory,
    int chunk = 64,
  }) => LocalTransferBackend(
    resolveSource: (p) => '${srcRoot.path}/$p',
    resolveDest: (p) => '${dstRoot.path}/$p',
    control: control ?? TestControl(),
    onBytes: onBytes,
    onDirectory: onDirectory,
    chunkBytes: chunk,
  );

  Future<TransferManifest> plan(
    LocalTransferBackend b, {
    bool move = false,
  }) async {
    final item = TransferItem(
      index: 0,
      sourcePath: 'Photos',
      destPath: 'Backup/Photos',
      isDirectory: true,
      removeSource: move,
    );
    final m = TransferManifest.create(
      source: phone,
      destination: const TransferEndpoint(
        uri: 'file:///other',
        displayName: 'Other',
        isVault: false,
      ),
      destinationDir: 'Backup',
      isMove: move,
      items: [item],
    );
    await TransferPlanner(
      reader: b,
      names: FakeNames(caseSensitive: false),
    ).planItem(m, item);
    return m;
  }

  Future<void> run(
    TransferManifest m,
    LocalTransferBackend b,
    TransferRunControl c,
  ) => TransferExecutor(
    manifest: m,
    backend: b,
    control: c,
  ).runAll(m.items, concurrency: 1);

  group('real files', () {
    test('copies a tree byte for byte and leaves the original', () async {
      write('Photos/a.jpg', 500);
      write('Photos/trip/b.jpg', 130);
      write('Photos/trip/day2/empty.txt', 0);
      final b = backend();
      final m = await plan(b);
      await run(m, b, TestControl());

      expect(m.completedFiles, 3);
      expect(m.isFullyCompleted, isTrue);
      expect(
        File('${dstRoot.path}/Backup/Photos/trip/b.jpg').readAsBytesSync(),
        equals(File('${srcRoot.path}/Photos/trip/b.jpg').readAsBytesSync()),
      );
      expect(
        File('${dstRoot.path}/Backup/Photos/trip/day2/empty.txt').existsSync(),
        isTrue,
      );
      expect(File('${srcRoot.path}/Photos/a.jpg').existsSync(), isTrue);
    });

    test('every folder created is reported, with its source time', () async {
      write('Photos/a.jpg', 10);
      write('Photos/trip/b.jpg', 10);
      final seen = <String, int>{};
      final b = backend(onDirectory: (path, secs) => seen[path] = secs);
      final m = await plan(b);
      await run(m, b, TestControl());

      expect(seen.keys.toSet(), {'Backup/Photos', 'Backup/Photos/trip'});
      // A nested folder's time comes from the listing of its parent; the top
      // one is given by the caller when the item is planned.
      expect(seen['Backup/Photos/trip'], greaterThan(0));
    });

    test(
      'progress is reported in chunks that add up to the bytes written',
      () async {
        write('Photos/a.jpg', 500);
        var total = 0;
        final b = backend(onBytes: (n) => total += n);
        final m = await plan(b);
        await run(m, b, TestControl());
        expect(total, 500);
        expect(m.completedBytes, 500);
      },
    );

    test(
      'a move removes the originals and the emptied folders afterwards',
      () async {
        write('Photos/a.jpg', 100);
        write('Photos/trip/b.jpg', 100);
        final b = backend();
        final m = await plan(b, move: true);
        await run(m, b, TestControl());

        expect(m.item(0).sourceRemoved, isTrue);
        expect(Directory('${srcRoot.path}/Photos').existsSync(), isFalse);
        expect(
          File('${dstRoot.path}/Backup/Photos/trip/b.jpg').existsSync(),
          isTrue,
        );
      },
    );

    test('a file added to the source during a move is kept', () async {
      write('Photos/a.jpg', 100);
      write('Photos/b.jpg', 100);
      final b = backend();
      final m = await plan(b, move: true);
      File('${srcRoot.path}/Photos/new.txt').writeAsStringSync('late');
      await run(m, b, TestControl());

      expect(File('${srcRoot.path}/Photos/new.txt').existsSync(), isTrue);
      expect(File('${srcRoot.path}/Photos/a.jpg').existsSync(), isFalse);
      expect(m.item(0).sourceRemoved, isFalse);
      expect(m.item(0).sourceRemovalFailed, isTrue);
    });

    test(
      'cancelling mid-file leaves no partial file and keeps the original',
      () async {
        write('Photos/a.jpg', 10000);
        write('Photos/b.jpg', 10000);
        final control = TestControl();
        var chunks = 0;
        final b = backend(
          control: control,
          chunk: 100,
          onBytes: (_) {
            if (++chunks == 5) control.cancelRequested = true;
          },
        );
        final m = await plan(b, move: true);
        await run(m, b, control);

        expect(
          File('${dstRoot.path}/Backup/Photos/a.jpg').existsSync(),
          isFalse,
        );
        expect(File('${srcRoot.path}/Photos/a.jpg').existsSync(), isTrue);
        expect(m.completedFiles, 0);
        expect(m.runningFiles, 0);
        expect(m.stopReason, TransferStopReason.cancelled);
      },
    );

    test('a lock request lets the file in flight finish and starts no other', () async {
      write('Photos/a.jpg', 1000);
      write('Photos/b.jpg', 1000);
      final control = TestControl();
      var chunks = 0;
      final b = backend(
        control: control,
        chunk: 100,
        onBytes: (_) {
          if (++chunks == 3) control.stopReason = TransferStopReason.lock;
        },
      );
      final m = await plan(b);
      await run(m, b, control);

      // a.jpg was part-way when the lock came in: it completes, b.jpg is left.
      expect(File('${dstRoot.path}/Backup/Photos/a.jpg').lengthSync(), 1000);
      expect(File('${dstRoot.path}/Backup/Photos/b.jpg').existsSync(), isFalse);
      expect(m.completedFiles, 1);
      expect(m.pendingFiles, 1);
      expect(m.stopReason, TransferStopReason.lock);

      // Resuming copies only b.jpg.
      var copiedAgain = 0;
      final b2 = backend(onBytes: (n) => copiedAgain += n);
      await TransferResumePreparer.prepare(m, b2);
      await run(m, b2, TestControl());
      expect(copiedAgain, 1000);
      expect(m.isFullyCompleted, isTrue);
    });

    test('a missing source file fails only that file', () async {
      write('Photos/a.jpg', 100);
      write('Photos/b.jpg', 100);
      final b = backend();
      final m = await plan(b);
      File('${srcRoot.path}/Photos/a.jpg').deleteSync();
      await run(m, b, TestControl());
      final a = m.item(0).entries.firstWhere((e) => e.relPath == 'a.jpg');
      expect(a.failure, TransferFailureReason.sourceMissing);
      expect(m.completedFiles, 1);
    });

    test('a resume replaces a stale half-written file', () async {
      write('Photos/a.jpg', 300);
      final b = backend();
      final m = await plan(b);
      final item = m.item(0);
      final a = item.entries.firstWhere((e) => e.relPath == 'a.jpg');
      m.beginEntry(item, a);
      m.recoverAfterProcessEnd();
      Directory('${dstRoot.path}/Backup/Photos').createSync(recursive: true);
      File('${dstRoot.path}/Backup/Photos/a.jpg').writeAsBytesSync([1, 2, 3]);

      final report = await TransferResumePreparer.prepare(m, b);
      expect(report.partialsRemoved, 1);
      await run(m, b, TestControl());
      expect(File('${dstRoot.path}/Backup/Photos/a.jpg').lengthSync(), 300);
    });
  });

  group('safety checks', () {
    test('copying a file onto itself is a failure, never a success', () async {
      write('x.bin', 10);
      final same = LocalTransferBackend(
        resolveSource: (p) => '${srcRoot.path}/$p',
        resolveDest: (p) => '${srcRoot.path}/$p',
      );
      await expectLater(
        same.copyFile(
          const TransferFileJob(
            sourcePath: 'x.bin',
            destPath: 'x.bin',
            expectedSize: 10,
            modifiedSecs: 0,
          ),
        ),
        throwsA(isA<TransferException>()),
      );
      expect(File('${srcRoot.path}/x.bin').lengthSync(), 10);
    });

    test('a refused self-copy says the destination was not touched', () async {
      write('x.bin', 10);
      final same = LocalTransferBackend(
        resolveSource: (p) => '${srcRoot.path}/$p',
        resolveDest: (p) => '${srcRoot.path}/$p',
      );
      Object? caught;
      try {
        await same.copyFile(
          const TransferFileJob(
            sourcePath: 'x.bin',
            destPath: 'x.bin',
            expectedSize: 10,
            modifiedSecs: 0,
          ),
        );
      } catch (e) {
        caught = e;
      }
      expect(caught, isA<TransferException>());
      expect((caught! as TransferException).destinationUntouched, isTrue);
    });

    test('a move onto itself fails and the file is still there', () async {
      write('x.bin', 10);
      final same = LocalTransferBackend(
        resolveSource: (p) => '${srcRoot.path}/$p',
        resolveDest: (p) => '${srcRoot.path}/$p',
      );
      final item = fileItem(src: 'x.bin', dst: 'x.bin', move: true);
      final m = newManifest([item], move: true, destination: phone);
      await TransferPlanner(reader: same, names: FakeNames()).planItem(
        m,
        item,
        knownSize: 10,
      );
      await TransferExecutor(
        manifest: m,
        backend: same,
        control: TestControl(),
      ).runAll(m.items);

      expect(item.entries.single.state, TransferEntryState.failed);
      expect(item.sourceRemoved, isFalse);
      expect(File('${srcRoot.path}/x.bin').lengthSync(), 10);
    });

    test('folders are only ever removed when empty', () async {
      write('Photos/a.jpg', 5);
      final b = backend();
      expect(await b.deleteSource('Photos', isDirectory: true), isFalse);
      expect(File('${srcRoot.path}/Photos/a.jpg').existsSync(), isTrue);
      expect(await b.deleteSource('Photos/a.jpg', isDirectory: false), isTrue);
      expect(await b.deleteSource('Photos', isDirectory: true), isTrue);
      // Already gone counts as removed (a retry after a partial delete).
      expect(await b.deleteSource('Photos', isDirectory: true), isTrue);
    });

    test('removeDestination never removes a non-empty folder', () async {
      write('Backup/Photos/a.jpg', 5, base: 'dst');
      final b = backend();
      expect(
        await b.removeDestination('Backup/Photos', isDirectory: true),
        isFalse,
      );
      expect(File('${dstRoot.path}/Backup/Photos/a.jpg').existsSync(), isTrue);
      expect(
        await b.removeDestination('Backup/missing', isDirectory: false),
        isTrue,
      );
    });

    test('destinationSize is null for folders and missing files', () async {
      write('Backup/f.bin', 7, base: 'dst');
      Directory('${dstRoot.path}/Backup/d').createSync();
      final b = backend();
      expect(await b.destinationSize('Backup/f.bin'), 7);
      expect(await b.destinationSize('Backup/d'), isNull);
      expect(await b.destinationSize('Backup/nope'), isNull);
    });

    test('out-of-space errors are recognised on every platform', () {
      FileSystemException withCode(int code) =>
          FileSystemException('write', '/x', OSError('err', code));
      expect(
        LocalTransferBackend.isDiskFullError(withCode(28)),
        isTrue,
      ); // ENOSPC
      expect(
        LocalTransferBackend.isDiskFullError(withCode(112)),
        isTrue,
      ); // Windows
      expect(
        LocalTransferBackend.isDiskFullError(withCode(13)),
        isFalse,
      ); // EACCES
      expect(
        LocalTransferBackend.isDiskFullError(const FileSystemException('x')),
        isFalse,
      );
    });
  });
}
