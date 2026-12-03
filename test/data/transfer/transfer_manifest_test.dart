import 'dart:convert';

import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';

import 'transfer_test_support.dart';

Future<TransferManifest> planned(
  FakeBackend fs, {
  bool move = false,
  FakeNames? names,
}) async {
  final item = folderItem(move: move);
  final m = newManifest([item], move: move);
  await TransferPlanner(
    reader: fs,
    names: names ?? FakeNames(),
  ).planItem(m, item, modifiedSecs: 9);
  return m;
}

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

void main() {
  group('TransferPlanner', () {
    test('records every file and folder, parents before children', () async {
      final m = await planned(sampleTree());
      final item = m.item(0);
      expect(item.isPlanned, isTrue);
      expect(
        [for (final e in item.entries) '${e.kind.name}:${e.relPath}'],
        equals([
          'directory:',
          'file:a.jpg',
          'file:b.jpg',
          'directory:trip',
          'file:trip/c.jpg',
          'directory:trip/day2',
          'file:trip/day2/d.jpg',
        ]),
      );
      expect(m.totalFiles, 4);
      expect(m.pendingFiles, 4);
      expect(m.totalBytes, 1000);
      expect(m.completedBytes, 0);
      expect(m.remainingBytes, 1000);
    });

    test(
      'an unreadable folder is recorded as failed, not copied empty',
      () async {
        final fs = sampleTree();
        // Listed as a child of /Photos/trip but cannot be read itself.
        final reader = _UnreadableReader(fs, '/Photos/trip/day2');
        final item = folderItem();
        final m = newManifest([item]);
        await TransferPlanner(
          reader: reader,
          names: FakeNames(),
        ).planItem(m, item);
        final bad = item.entries.singleWhere((e) => e.relPath == 'trip/day2');
        expect(bad.state, TransferEntryState.failed);
        expect(bad.failure, TransferFailureReason.unreadableSource);
        expect(m.hasUnfinishedWork, isTrue);
      },
    );

    test(
      'names that differ only by case get unique destination names',
      () async {
        final fs = FakeBackend();
        fs.addSourceTree('/Photos', {
          'Notes.txt': 1,
          'notes.txt': 2,
          'other': 3,
        });
        final m = await planned(fs, names: FakeNames(caseSensitive: false));
        final dests = {
          for (final e in m.item(0).entries.where((e) => e.isFile))
            e.relPath: e.destRelPath,
        };
        expect(dests['Notes.txt'], 'Notes.txt');
        expect(dests['notes.txt'], 'notes.txt (1)');
        expect(dests['other'], 'other');
      },
    );

    test('case-sensitive destinations keep names as they are', () async {
      final fs = FakeBackend();
      fs.addSourceTree('/Photos', {'Notes.txt': 1, 'notes.txt': 2});
      final m = await planned(fs);
      expect([
        for (final e in m.item(0).entries.where((e) => e.isFile)) e.destRelPath,
      ], equals(['Notes.txt', 'notes.txt']));
    });

    test('a single file is one entry with the known size', () async {
      final item = fileItem();
      final m = newManifest([item]);
      await TransferPlanner(
        reader: FakeBackend(),
        names: FakeNames(),
      ).planItem(m, item, knownSize: 42);
      expect(item.entries, hasLength(1));
      expect(item.entries.single.relPath, '');
      expect(m.totalBytes, 42);
    });

    test('planning stops when asked to', () async {
      final fs = sampleTree();
      final item = folderItem();
      final m = newManifest([item]);
      final planner = TransferPlanner(
        reader: fs,
        names: FakeNames(),
        shouldStop: () => true,
      );
      await expectLater(
        planner.planItem(m, item),
        throwsA(isA<TransferAbortedException>()),
      );
      expect(item.isPlanned, isFalse);
    });
  });

  group('TransferManifest counters', () {
    test('follow every transition', () async {
      final m = await planned(sampleTree());
      final item = m.item(0);
      final files = item.entries.where((e) => e.isFile).toList();

      m.beginEntry(item, files[0]);
      expect(m.runningFiles, 1);
      expect(m.pendingFiles, 3);

      m.completeEntry(item, files[0], bytes: 100);
      expect(m.completedFiles, 1);
      expect(m.completedBytes, 100);
      expect(m.remainingBytes, 900);

      m.beginEntry(item, files[1]);
      m.failEntry(item, files[1], TransferFailureReason.copyFailed);
      expect(m.failedFiles, 1);
      expect(m.remainingBytes, 900);
      expect(files[1].failure, TransferFailureReason.copyFailed);

      // A retried failure starts clean.
      m.beginEntry(item, files[1]);
      expect(files[1].failure, isNull);
      expect(files[1].attempts, 2);
      m.completeEntry(item, files[1], bytes: 200);
      expect(m.completedFiles, 2);
      expect(m.failedFiles, 0);
    });

    test('a folder entry does not count as a file', () async {
      final m = await planned(sampleTree());
      final dir = m.item(0).entries.first;
      m.beginEntry(m.item(0), dir);
      m.completeEntry(m.item(0), dir);
      expect(m.completedFiles, 0);
      expect(m.totalFiles, 4);
    });

    test('hasUnfinishedWork / hasWorkLeft', () async {
      final m = await planned(sampleTree(), move: true);
      final item = m.item(0);
      expect(m.hasUnfinishedWork, isTrue);
      expect(m.hasWorkLeft, isTrue);
      for (final e in item.entries) {
        m.beginEntry(item, e);
        m.completeEntry(item, e, bytes: e.isFile ? e.sizeBytes : null);
      }
      // Everything copied, but the move has not removed the original yet.
      expect(m.hasUnfinishedWork, isTrue);
      expect(m.hasWorkLeft, isTrue);
      m.markSourceRemovalFailed(item);
      expect(m.hasUnfinishedWork, isTrue);
      expect(m.hasWorkLeft, isFalse); // tried, did not work
      m.markSourceRemoved(item);
      expect(m.hasUnfinishedWork, isFalse);
      expect(m.isFullyCompleted, isTrue);
    });
  });

  group('TransferManifest persistence', () {
    test('snapshot round-trips', () async {
      final m = await planned(sampleTree(), move: true);
      final item = m.item(0);
      final f = item.entries.firstWhere((e) => e.relPath == 'a.jpg');
      m.beginEntry(item, f);
      m.completeEntry(item, f, bytes: 100);
      final g = item.entries.firstWhere((e) => e.relPath == 'b.jpg');
      m.beginEntry(item, g);
      m.failEntry(
        item,
        g,
        TransferFailureReason.diskFull,
        detail: '/secret/path',
      );
      m.setPhase(TransferPhase.stopped, stopReason: TransferStopReason.lock);

      final json = jsonDecode(jsonEncode(m.toSnapshotJson()));
      final copy = TransferManifest.fromSnapshotJson(json);
      expect(copy.id, m.id);
      expect(copy.isMove, isTrue);
      expect(copy.phase, TransferPhase.stopped);
      expect(copy.stopReason, TransferStopReason.lock);
      expect(copy.completedFiles, 1);
      expect(copy.failedFiles, 1);
      expect(copy.pendingFiles, 2);
      expect(copy.completedBytes, 100);
      expect(copy.source.uri, phone.uri);
      expect(copy.destination.isVault, isTrue);
      final cg = copy.item(0).entries.firstWhere((e) => e.relPath == 'b.jpg');
      expect(cg.failure, TransferFailureReason.diskFull);
    });

    test('free-text failure details are never serialised', () async {
      final m = await planned(sampleTree());
      final item = m.item(0);
      final f = item.entries.firstWhere((e) => e.isFile);
      m.beginEntry(item, f);
      m.failEntry(
        item,
        f,
        TransferFailureReason.copyFailed,
        detail: 'secret-detail-xyz',
      );
      expect(
        jsonEncode(m.toSnapshotJson()).contains('secret-detail-xyz'),
        isFalse,
      );
      expect(jsonEncode(m.takeDelta()).contains('secret-detail-xyz'), isFalse);
    });

    test(
      'a delta replayed over the snapshot rebuilds the live state',
      () async {
        final m = await planned(sampleTree(), move: true);
        final snapshot = jsonDecode(jsonEncode(m.toSnapshotJson()));
        m.clearDelta();

        final item = m.item(0);
        for (final e in item.entries.where((e) => e.relPath != 'b.jpg')) {
          m.beginEntry(item, e);
          m.completeEntry(item, e, bytes: e.isFile ? e.sizeBytes : null);
        }
        m.beginEntry(
          item,
          item.entries.firstWhere((e) => e.relPath == 'b.jpg'),
        );
        m.markSourceRemovalFailed(item);
        m.setPhase(
          TransferPhase.stopped,
          stopReason: TransferStopReason.diskFull,
        );

        final delta = jsonDecode(jsonEncode(m.takeDelta())) as List;
        final rebuilt = TransferManifest.fromSnapshotJson(snapshot);
        for (final r in delta) {
          rebuilt.applyRecord(r);
        }
        expect(rebuilt.completedFiles, m.completedFiles);
        expect(rebuilt.runningFiles, m.runningFiles);
        expect(rebuilt.completedBytes, m.completedBytes);
        expect(rebuilt.phase, TransferPhase.stopped);
        expect(rebuilt.stopReason, TransferStopReason.diskFull);
        expect(rebuilt.item(0).sourceRemovalFailed, isTrue);
        expect(rebuilt.hasUnfinishedWork, m.hasUnfinishedWork);
      },
    );

    test('nothing queued when a manifest does not track changes', () async {
      final item = folderItem();
      final m = newManifest([item], trackChanges: false);
      await TransferPlanner(
        reader: sampleTree(),
        names: FakeNames(),
      ).planItem(m, item);
      m.beginEntry(item, item.entries[1]);
      expect(m.hasPendingDelta, isFalse);
    });

    test('garbage is rejected with a FormatException', () {
      expect(
        () => TransferManifest.fromSnapshotJson('nope'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => TransferManifest.fromSnapshotJson({'v': 99}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => TransferManifest.fromSnapshotJson({
          'v': 1,
          'id': '../../etc/passwd',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('ids are random 128-bit hex', () {
      final a = TransferManifest.newId();
      final b = TransferManifest.newId();
      expect(TransferManifest.idPattern.hasMatch(a), isTrue);
      expect(a == b, isFalse);
    });
  });

  group('recovery', () {
    test(
      'after a process end, running entries are pending and dirty',
      () async {
        final m = await planned(sampleTree());
        final item = m.item(0);
        m.setPhase(TransferPhase.running);
        final f = item.entries.firstWhere((e) => e.relPath == 'a.jpg');
        m.beginEntry(item, f);
        m.recoverAfterProcessEnd();
        expect(f.state, TransferEntryState.pending);
        expect(f.destinationDirty, isTrue);
        expect(m.phase, TransferPhase.stopped);
        expect(m.stopReason, TransferStopReason.processEnded);
      },
    );

    test('a finished manifest stays finished after a restart', () async {
      final m = await planned(sampleTree());
      m.setPhase(TransferPhase.finished);
      m.recoverAfterProcessEnd();
      expect(m.phase, TransferPhase.finished);
    });

    test('prepareForRetry keeps completed files and resets the rest', () async {
      final m = await planned(sampleTree());
      final item = m.item(0);
      final files = item.entries.where((e) => e.isFile).toList();
      m.beginEntry(item, files[0]);
      m.completeEntry(item, files[0], bytes: 100);
      m.beginEntry(item, files[1]);
      m.failEntry(item, files[1], TransferFailureReason.copyFailed);
      m.beginEntry(item, files[2]);
      final todo = m.prepareForRetry();
      expect(files[0].state, TransferEntryState.completed);
      expect(files[1].state, TransferEntryState.pending);
      expect(files[1].failure, isNull);
      expect(files[2].state, TransferEntryState.pending);
      expect(files[2].destinationDirty, isTrue);
      // 3 files + 3 folders (folders are always re-run; they are idempotent).
      expect(todo, 6);
      expect(m.phase, TransferPhase.planned);
    });

    test('a move whose original is already gone is not redone', () async {
      final m = await planned(sampleTree(), move: true);
      final item = m.item(0);
      for (final e in item.entries) {
        m.beginEntry(item, e);
        m.completeEntry(item, e, bytes: e.isFile ? e.sizeBytes : null);
      }
      m.markSourceRemoved(item);
      expect(m.prepareForRetry(), 0);
      expect(
        item.entries.every((e) => e.state == TransferEntryState.completed),
        isTrue,
      );
    });

    test('an entry that failed at planning is a visible failure', () {
      final item = fileItem();
      final m = newManifest([item]);
      m.setPlan(item, [
        TransferEntry.failedAtPlanning(
          relPath: '',
          kind: TransferEntryKind.file,
          reason: TransferFailureReason.sourceMissing,
        ),
      ]);
      expect(m.failedFiles, 1);
      expect(item.entries.single.failure, TransferFailureReason.sourceMissing);
      expect(m.hasUnfinishedWork, isTrue);
      expect(m.hasWorkLeft, isFalse);
      // A retry gives it another go.
      m.prepareForRetry();
      expect(item.entries.single.state, TransferEntryState.pending);
    });

    test('a finished atomic item (a rename) is not reset by a retry', () {
      final item = TransferItem(
        index: 0,
        sourcePath: '/dir',
        destPath: '/Backup/dir',
        isDirectory: true,
        strategy: TransferStrategy.atomic,
        removeSource: true,
      );
      final m = newManifest([item], move: true);
      m.setPlan(item, [
        TransferEntry(relPath: '', kind: TransferEntryKind.directory),
      ]);
      m.beginEntry(item, item.entries.single);
      m.completeEntry(item, item.entries.single);
      m.prepareForRetry();
      expect(item.entries.single.state, TransferEntryState.completed);
    });
  });

  group('folder times to stamp at the destination', () {
    TransferManifest planned() {
      final item = folderItem();
      final m = newManifest([item]);
      m.setPlan(item, [
        TransferEntry(
          relPath: '',
          kind: TransferEntryKind.directory,
          modifiedSecs: 100,
        ),
        TransferEntry(
          relPath: 'trip',
          kind: TransferEntryKind.directory,
          modifiedSecs: 200,
        ),
        TransferEntry(
          relPath: 'other',
          kind: TransferEntryKind.directory,
          modifiedSecs: 0,
        ),
        TransferEntry(
          relPath: 'trip/a.jpg',
          kind: TransferEntryKind.file,
          sizeBytes: 10,
          modifiedSecs: 300,
        ),
      ]);
      return m;
    }

    test('only folders that were created are listed', () {
      final m = planned();
      expect(m.createdFolderTimes(), isEmpty);

      final item = m.item(0);
      for (final e in item.entries.where((e) => e.isDirectory)) {
        m.beginEntry(item, e);
        m.completeEntry(item, e);
      }
      final times = m.createdFolderTimes();
      // The one with no known time, and the file, are left out.
      expect(times.map((t) => t.path).toSet(), {
        '/Backup/Photos',
        '/Backup/Photos/trip',
      });
      expect(times.firstWhere((t) => t.path == '/Backup/Photos/trip').secs, 200);
    });

    test('a transfer restored after a restart still knows them', () {
      final m = planned();
      final item = m.item(0);
      for (final e in item.entries.where((e) => e.isDirectory)) {
        m.beginEntry(item, e);
        m.completeEntry(item, e);
      }
      final copy = TransferManifest.fromSnapshotJson(
        jsonDecode(jsonEncode(m.toSnapshotJson())),
      );
      expect(copy.createdFolderTimes(), hasLength(2));
    });

    test('a folder that was renamed into place is left out', () {
      final item = TransferItem(
        index: 0,
        sourcePath: '/Photos',
        destPath: '/Backup/Photos',
        isDirectory: true,
        strategy: TransferStrategy.atomic,
      );
      final m = newManifest([item]);
      final e = TransferEntry(
        relPath: '',
        kind: TransferEntryKind.directory,
        modifiedSecs: 100,
      );
      m.setPlan(item, [e]);
      m.beginEntry(item, e);
      m.completeEntry(item, e);
      expect(m.createdFolderTimes(), isEmpty);
    });
  });

  group('partial destination files', () {
    test('the manifest says whether any may be left at the destination',
        () async {
      final fs = FakeBackend()..addSourceTree('/Photos', {'a.jpg': 10});
      final item = folderItem();
      final m = newManifest([item]);
      await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
      expect(m.hasDirtyDestination, isFalse);

      final a = item.entries.firstWhere((e) => e.relPath == 'a.jpg');
      m.beginEntry(item, a);
      m.recoverAfterProcessEnd(); // the app died mid-copy
      expect(m.hasDirtyDestination, isTrue);

      m.clearDirty(item, a); // removed before the retry
      expect(m.hasDirtyDestination, isFalse);
    });
  });
}

/// Reports one folder as unreadable, everything else as the wrapped backend.
class _UnreadableReader implements TransferSourceReader {
  _UnreadableReader(this.inner, this.unreadable);
  final FakeBackend inner;
  final String unreadable;
  @override
  Future<List<TransferSourceEntry>?> listSource(String path) async =>
      path == unreadable ? null : inner.listSource(path);
}
