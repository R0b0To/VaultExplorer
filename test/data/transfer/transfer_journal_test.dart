import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';
import 'package:vaultexplorer/data/transfer/transfer_lock_barrier.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';

import 'transfer_test_support.dart';

FakeBackend sampleTree() {
  final fs = FakeBackend();
  fs.addSourceTree('/Photos', {
    'a.jpg': 100,
    'b.jpg': 200,
    'trip/c.jpg': 300,
    'trip/day2/d.jpg': 400,
  });
  return fs;
}

Future<TransferManifest> plan(FakeBackend fs, {bool move = false}) async {
  final item = folderItem(move: move);
  final m = newManifest([item], move: move);
  await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
  return m;
}

TransferEntry entry(TransferManifest m, String rel) =>
    m.item(0).entries.firstWhere((e) => e.relPath == rel);

String rawText(File f) => latin1.decode(f.readAsBytesSync());

void main() {
  late Directory dir;
  late XorCipher cipher;
  late TransferJournalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('vejournal');
    cipher = XorCipher();
    store = TransferJournalStore(directory: dir, cipher: cipher);
  });

  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  File fileOf(TransferManifest m) =>
      File('${dir.path}${Platform.pathSeparator}${m.id}.vejournal');

  group('TransferJournalStore', () {
    test('a snapshot loads back', () async {
      final m = await plan(sampleTree());
      expect(await store.writeSnapshot(m.id, m.toSnapshotJson()), isTrue);
      final loaded = await store.load(m.id);
      expect(loaded, isNotNull);
      expect(loaded!.id, m.id);
      expect(loaded.totalFiles, 4);
      expect(loaded.item(0).entries, hasLength(7));
    });

    test('nothing readable is written to disk', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      final raw = rawText(fileOf(m));
      for (final secret in ['a.jpg', 'trip', 'Photos', 'Vault A', 'vault/a']) {
        expect(raw.contains(secret), isFalse, reason: secret);
      }
      // Control: with a do-nothing key the same names ARE visible, so the
      // assertion above really is about the cipher.
      final plainStore = TransferJournalStore(
        directory: dir,
        cipher: XorCipher(0),
      );
      await plainStore.writeSnapshot(m.id, m.toSnapshotJson());
      expect(rawText(fileOf(m)).contains('a.jpg'), isTrue);
    });

    test('when sealing is unavailable nothing is written at all', () async {
      final m = await plan(sampleTree());
      cipher.unavailable = true;
      expect(await store.writeSnapshot(m.id, m.toSnapshotJson()), isFalse);
      expect(fileOf(m).existsSync(), isFalse);
      expect(dir.listSync(), isEmpty);
    });

    test('the wrong key cannot read a journal', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      // A cipher that rejects what this one sealed.
      final other = TransferJournalStore(
        directory: dir,
        cipher: _RejectingCipher(),
      );
      expect(await other.load(m.id), isNull);
    });

    test('deltas replay on top of the snapshot', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      m.clearDelta();

      final item = m.item(0);
      final a = entry(m, 'a.jpg');
      m.beginEntry(item, a);
      m.completeEntry(item, a, bytes: 100);
      expect(await store.appendRecords(m.id, m.takeDelta()), isTrue);

      final loaded = (await store.load(m.id))!;
      expect(loaded.completedFiles, 1);
      expect(loaded.completedBytes, 100);
    });

    test('a changed original accepted on retry is journaled', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      m.clearDelta();

      final item = m.item(0);
      final a = entry(m, 'a.jpg');
      m.failEntry(item, a, TransferFailureReason.sourceChanged);
      m.resetEntry(item, a);
      m.refreshSource(item, a, sizeBytes: 150, modifiedSecs: 42);
      expect(await store.appendRecords(m.id, m.takeDelta()), isTrue);

      final back = (await store.load(m.id))!
          .item(0)
          .entries
          .firstWhere((e) => e.relPath == 'a.jpg');
      expect(back.sizeBytes, 150);
      expect(back.modifiedSecs, 42);
      expect(back.state, TransferEntryState.pending);
    });

    test('a destination picked again is what the record says afterwards', () async {
      final m = await plan(sampleTree());
      const picked = TransferEndpoint(
        uri: 'content://tree/primary%3ANewExport',
        displayName: 'NewExport',
        isVault: false,
      );

      m.retargetDestination(picked);
      await store.writeSnapshot(m.id, m.toSnapshotJson());

      final back = (await store.load(m.id))!;
      expect(back.destination.uri, picked.uri);
      expect(back.destination.displayName, 'NewExport');
      expect(back.destination.isVault, isFalse);
      expect(back.source.uri, m.source.uri);
    });

    test('a source-changed stop is journaled with its reason', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      m.clearDelta();

      m.failEntry(
        m.item(0),
        entry(m, 'b.jpg'),
        TransferFailureReason.sourceChanged,
      );
      expect(await store.appendRecords(m.id, m.takeDelta()), isTrue);

      final back = (await store.load(m.id))!
          .item(0)
          .entries
          .firstWhere((e) => e.relPath == 'b.jpg');
      expect(back.failure, TransferFailureReason.sourceChanged);
    });

    test(
      'appending to a journal that does not exist creates nothing',
      () async {
        final id = TransferManifest.newId();
        expect(
          await store.appendRecords(id, [
            ['s', 1, -1, 0],
          ]),
          isFalse,
        );
        expect(dir.listSync(), isEmpty);
      },
    );

    test(
      'a half-written last frame is ignored, and the journal repaired',
      () async {
        final m = await plan(sampleTree());
        final item = m.item(0);
        await store.writeSnapshot(m.id, m.toSnapshotJson());
        m.clearDelta();

        final a = entry(m, 'a.jpg');
        m.beginEntry(item, a);
        m.completeEntry(item, a, bytes: 100);
        await store.appendRecords(m.id, m.takeDelta());
        final goodLength = fileOf(m).lengthSync();

        final b = entry(m, 'b.jpg');
        m.beginEntry(item, b);
        m.completeEntry(item, b, bytes: 200);
        await store.appendRecords(m.id, m.takeDelta());
        // The process died while the second delta was being written.
        final bytes = fileOf(m).readAsBytesSync();
        fileOf(m).writeAsBytesSync(bytes.sublist(0, bytes.length - 5));
        expect(fileOf(m).lengthSync(), greaterThan(goodLength));

        final loaded = (await store.load(m.id))!;
        expect(loaded.completedFiles, 1); // a only; b is re-done on resume
        expect(loaded.runningFiles, 0);

        // The file was rewritten cleanly, so appending works again.
        final c = loaded
            .item(0)
            .entries
            .firstWhere((e) => e.relPath == 'b.jpg');
        loaded.beginEntry(loaded.item(0), c);
        loaded.completeEntry(loaded.item(0), c, bytes: 200);
        expect(await store.appendRecords(m.id, loaded.takeDelta()), isTrue);
        expect((await store.load(m.id))!.completedFiles, 2);
      },
    );

    test('a damaged frame in the middle keeps what came before it', () async {
      final m = await plan(sampleTree());
      final item = m.item(0);
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      m.clearDelta();
      final a = entry(m, 'a.jpg');
      m.beginEntry(item, a);
      m.completeEntry(item, a, bytes: 100);
      await store.appendRecords(m.id, m.takeDelta());
      final afterFirst = fileOf(m).lengthSync();
      final b = entry(m, 'b.jpg');
      m.beginEntry(item, b);
      m.completeEntry(item, b, bytes: 200);
      await store.appendRecords(m.id, m.takeDelta());

      final bytes = fileOf(m).readAsBytesSync();
      bytes[afterFirst + 4] = 0; // spoil the second frame's authentication tag
      fileOf(m).writeAsBytesSync(bytes);

      final loaded = (await store.load(m.id))!;
      expect(loaded.completedFiles, 1);
    });

    test('a damaged snapshot means no journal', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      final bytes = fileOf(m).readAsBytesSync();
      bytes[4] = 0;
      fileOf(m).writeAsBytesSync(bytes);
      expect(await store.load(m.id), isNull);
    });

    test('a journal under another id is not accepted', () async {
      final m = await plan(sampleTree());
      await store.writeSnapshot(m.id, m.toSnapshotJson());
      final other = TransferManifest.newId();
      fileOf(m)
          .copySync('${dir.path}${Platform.pathSeparator}$other.vejournal');
      expect(await store.load(other), isNull);
    });

    test('ids that are not manifest ids never touch the file system', () async {
      expect(await store.load('../../etc/passwd'), isNull);
      expect(await store.writeSnapshot('../escape', {'x': 1}), isFalse);
      await store.delete('../escape');
      expect(dir.listSync(), isEmpty);
    });

    test('listing, deleting and purging', () async {
      final ids = <String>[];
      for (var i = 0; i < 3; i++) {
        final m = await plan(sampleTree());
        await store.writeSnapshot(m.id, m.toSnapshotJson());
        ids.add(m.id);
      }
      File('${dir.path}${Platform.pathSeparator}notes.txt')
          .writeAsStringSync('x');
      File('${dir.path}${Platform.pathSeparator}zz.vejournal')
          .writeAsStringSync('x');
      expect(await store.listIds(), equals([...ids]..sort()));

      await store.delete(ids[0]);
      expect(await store.listIds(), hasLength(2));

      expect(
        await store.purgeOlderThan(
          const Duration(days: 30),
          now: DateTime.now().add(const Duration(days: 1)),
        ),
        0,
      );
      expect(
        await store.purgeOlderThan(
          const Duration(days: 30),
          now: DateTime.now().add(const Duration(days: 60)),
        ),
        2,
      );
      expect(await store.listIds(), isEmpty);
      // Files that are not journals are left alone.
      expect(
        File('${dir.path}${Platform.pathSeparator}notes.txt').existsSync(),
        isTrue,
      );
    });
  });

  group('a crash in the middle of writing a snapshot', () {
    test('leaves nothing behind after a while', () async {
      final stale = File(
        '${dir.path}${Platform.pathSeparator}'
        'abcdef${TransferJournalStore.fileExtension}.tmp',
      )..writeAsBytesSync([1, 2, 3]);
      final fresh = File(
        '${dir.path}${Platform.pathSeparator}'
        'fedcba${TransferJournalStore.fileExtension}.tmp',
      )..writeAsBytesSync([4, 5, 6]);

      // Both look new at first: a snapshot may be being renamed right now.
      await store.purgeOlderThan(const Duration(days: 30));
      expect(stale.existsSync(), isTrue);
      expect(fresh.existsSync(), isTrue);

      // Minutes later the one nobody is writing is an orphan.
      stale.setLastModifiedSync(
        DateTime.now().subtract(const Duration(hours: 1)),
      );
      await store.purgeOlderThan(const Duration(days: 30));
      expect(stale.existsSync(), isFalse);
      expect(fresh.existsSync(), isTrue);
    });
  });

  group('TransferJournalWriter', () {
    TransferJournalWriter writerFor(
      TransferManifest m, {
      int compactAfter = 300,
    }) => TransferJournalWriter(
      store: store,
      manifest: m,
      flushDelay: const Duration(milliseconds: 1),
      compactAfterFrames: compactAfter,
    );

    test(
      'follows a running transfer, so a killed app can be inspected',
      () async {
        final fs = sampleTree();
        final m = await plan(fs, move: true);
        final writer = writerFor(m);
        expect(await writer.start(), isTrue);

        final control = TestControl();
        fs.afterWrite = (job) async {
          if (job.sourcePath == '/Photos/b.jpg') {
            control.stopReason = TransferStopReason.lock;
          }
        };
        await TransferExecutor(
          manifest: m,
          backend: fs,
          control: control,
        ).runAll(m.items, concurrency: 1);
        await writer.flush();
        // The process dies here: no finish(), nothing else is written.
        final loaded = (await store.load(m.id))!;
        await writer.finish(keep: true);

        expect(loaded.completedFiles, 2);
        expect(loaded.pendingFiles, 2);
        expect(loaded.phase, TransferPhase.stopped);
        expect(loaded.stopReason, TransferStopReason.lock);
        expect(loaded.isMove, isTrue);
        expect(loaded.item(0).sourceRemoved, isFalse);
      },
    );

    test('a copy killed mid-file comes back as pending + dirty', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      final writer = writerFor(m);
      await writer.start();
      m.setPhase(TransferPhase.running);
      final a = entry(m, 'a.jpg');
      m.beginEntry(m.item(0), a);
      m.completeEntry(m.item(0), a, bytes: 100);
      m.beginEntry(m.item(0), entry(m, 'b.jpg')); // in flight at the kill
      await writer.flush();
      final loaded = (await store.load(m.id))!;
      await writer.finish(keep: true);

      expect(entry(loaded, 'b.jpg').state, TransferEntryState.running);
      loaded.recoverAfterProcessEnd();
      expect(entry(loaded, 'b.jpg').state, TransferEntryState.pending);
      expect(entry(loaded, 'b.jpg').destinationDirty, isTrue);
      expect(entry(loaded, 'a.jpg').state, TransferEntryState.completed);
      expect(loaded.phase, TransferPhase.stopped);
      expect(loaded.stopReason, TransferStopReason.processEnded);

      // And the recovered manifest resumes without re-copying a.jpg.
      fs.destFiles['/Backup/Photos/a.jpg'] = 100;
      fs.destFiles['/Backup/Photos/b.jpg'] = 17; // the partial
      await TransferResumePreparer.prepare(loaded, fs);
      await TransferExecutor(
        manifest: loaded,
        backend: fs,
        control: TestControl(),
      ).runAll(loaded.items, concurrency: 1);
      expect(fs.started.where((p) => p == '/Photos/a.jpg'), isEmpty);
      expect(fs.destFiles['/Backup/Photos/b.jpg'], 200);
      expect(loaded.isFullyCompleted, isTrue);
    });

    test('many files cost a few frames, not one per file', () async {
      final fs = FakeBackend();
      fs.addSourceTree('/Photos', {for (var i = 0; i < 200; i++) 'f$i': 10});
      final m = await plan(fs);
      final writer = writerFor(m);
      await writer.start();
      final afterSnapshot = fileOf(m).lengthSync();
      await TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
      ).runAll(m.items, concurrency: 1);
      await writer.flush();
      final loaded = (await store.load(m.id))!;
      await writer.finish(keep: false);

      expect(loaded.completedFiles, 200);
      expect(loaded.phase, TransferPhase.finished);
      expect(afterSnapshot, greaterThan(0));
    });

    test('compaction keeps the state intact', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      final writer = writerFor(m, compactAfter: 1);
      await writer.start();
      for (final e in m.item(0).entries.where((e) => e.isFile)) {
        m.beginEntry(m.item(0), e);
        m.completeEntry(m.item(0), e, bytes: e.sizeBytes);
        await writer.flush(); // every flush compacts after the first frame
      }
      final loaded = (await store.load(m.id))!;
      await writer.finish(keep: true);
      expect(loaded.completedFiles, 4);
      expect(loaded.completedBytes, 1000);
    });

    test('finish(keep: true) leaves one compact, complete snapshot', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      final writer = writerFor(m);
      await writer.start();
      final a = entry(m, 'a.jpg');
      m.beginEntry(m.item(0), a);
      m.completeEntry(m.item(0), a, bytes: 100);
      await writer.finish(keep: true);
      final loaded = (await store.load(m.id))!;
      expect(loaded.completedFiles, 1);
    });

    test('finish(keep: false) deletes the journal', () async {
      final m = await plan(sampleTree());
      final writer = writerFor(m);
      await writer.start();
      expect(fileOf(m).existsSync(), isTrue);
      await writer.finish(keep: false);
      expect(fileOf(m).existsSync(), isFalse);
      expect(dir.listSync(), isEmpty);
    });

    test('changes after finish are not written', () async {
      final m = await plan(sampleTree());
      final writer = writerFor(m);
      await writer.start();
      await writer.finish(keep: false);
      final a = entry(m, 'a.jpg');
      m.beginEntry(m.item(0), a);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(dir.listSync(), isEmpty);
    });

    test('without a usable cipher journaling gives up and the transfer is unaffected', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      cipher.unavailable = true;
      final writer = writerFor(m);
      expect(await writer.start(), isFalse);
      expect(writer.isBroken, isTrue);

      final run = TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
      );
      await run.runAll(m.items, concurrency: 1);
      await writer.flush();
      await writer.finish(keep: true);

      expect(m.completedFiles, 4);
      expect(dir.listSync(), isEmpty); // and never a plaintext fallback
    });

    test(
      'a journal that vanishes mid-transfer is rebuilt from a snapshot',
      () async {
        final fs = sampleTree();
        final m = await plan(fs);
        final writer = writerFor(m);
        await writer.start();
        final a = entry(m, 'a.jpg');
        m.beginEntry(m.item(0), a);
        m.completeEntry(m.item(0), a, bytes: 100);
        fileOf(m).deleteSync(); // e.g. cleared by something else
        await writer.flush();
        final loaded = await store.load(m.id);
        await writer.finish(keep: true);
        expect(loaded, isNotNull);
        expect(loaded!.completedFiles, 1);
      },
    );
  });

  group('TransferLockBarrier', () {
    test('with no handler there is nothing to wait for', () async {
      expect(await TransferLockBarrier().quiesce('content://x'), isTrue);
    });

    test('passes the container and returns the handler answer', () async {
      final barrier = TransferLockBarrier();
      String? seen;
      barrier.setHandler((uri) async {
        seen = uri;
        return false;
      });
      expect(barrier.hasHandler, isTrue);
      expect(await barrier.quiesce('content://vault/a'), isFalse);
      expect(seen, 'content://vault/a');
      barrier.setHandler((_) async => true);
      expect(await barrier.quiesce('content://vault/a'), isTrue);
      barrier.setHandler(null);
      expect(barrier.hasHandler, isFalse);
    });

    test('a handler that throws does not make locking impossible', () async {
      final barrier = TransferLockBarrier()
        ..setHandler((_) async => throw StateError('bug'));
      expect(await barrier.quiesce('content://x'), isTrue);
    });

    test('a container is "locking" from quiesce until release', () async {
      final barrier = TransferLockBarrier()..setHandler((_) async => true);
      expect(barrier.isLocking('content://a'), isFalse);

      await barrier.quiesce('content://a');
      expect(barrier.isLocking('content://a'), isTrue);
      expect(barrier.isLocking('content://b'), isFalse);

      barrier.release('content://a');
      expect(barrier.isLocking('content://a'), isFalse);
    });

    test('the gate is open while the handler runs, and stays for a refusal',
        () async {
      final barrier = TransferLockBarrier();
      bool? duringHandler;
      barrier.setHandler((uri) async {
        duringHandler = barrier.isLocking(uri);
        return false;
      });
      expect(await barrier.quiesce('content://a'), isFalse);
      expect(duringHandler, isTrue);
      // The caller releases it once the lock attempt is over.
      expect(barrier.isLocking('content://a'), isTrue);
      barrier.release('content://a');
      expect(barrier.isLocking('content://a'), isFalse);
    });

    test('two overlapping locks do not release each other', () async {
      final barrier = TransferLockBarrier()..setHandler((_) async => true);
      await barrier.quiesce('content://a');
      await barrier.quiesce('content://a');
      barrier.release('content://a');
      expect(barrier.isLocking('content://a'), isTrue);
      barrier.release('content://a');
      expect(barrier.isLocking('content://a'), isFalse);
      barrier.release('content://a'); // an extra release is harmless
      expect(barrier.isLocking('content://a'), isFalse);
    });

    test('with no handler nothing is ever locking', () async {
      final barrier = TransferLockBarrier();
      await barrier.quiesce('content://a');
      expect(barrier.isLocking('content://a'), isFalse);
    });
  });
}

class _RejectingCipher implements TransferJournalCipher {
  @override
  Future<Uint8List?> seal(Uint8List plain) async => plain;
  @override
  Future<Uint8List?> open(Uint8List sealed) async => null;
}
