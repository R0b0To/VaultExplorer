import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';

import 'transfer_test_support.dart';

/// /Photos: a.jpg b.jpg trip/c.jpg trip/day2/d.jpg  (copy order is
/// '', a, b, trip, trip/c, trip/day2, trip/day2/d).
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

const a = '/Photos/a.jpg';
const b = '/Photos/b.jpg';
const c = '/Photos/trip/c.jpg';
const d = '/Photos/trip/day2/d.jpg';

Future<TransferManifest> plan(FakeBackend fs, {bool move = false}) async {
  final item = folderItem(move: move);
  final m = newManifest([item], move: move);
  await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
  return m;
}

TransferEntry entry(TransferManifest m, String rel) =>
    m.item(0).entries.firstWhere((e) => e.relPath == rel);

class Run {
  Run(this.executor, this.outcomes);
  final TransferExecutor executor;
  final List<TransferItemOutcome> outcomes;
}

Future<Run> execute(
  TransferManifest m,
  FakeBackend fs,
  TestControl control, {
  int concurrency = 1,
  Future<TransferItemOutcome?> Function(TransferItem)? handleItem,
}) async {
  final ex = TransferExecutor(manifest: m, backend: fs, control: control);
  final outcomes = <TransferItemOutcome>[];
  await ex.runAll(
    m.items,
    concurrency: concurrency,
    handleItem: handleItem,
    onItemDone: (_, o) => outcomes.add(o),
  );
  return Run(ex, outcomes);
}

void main() {
  group('copying', () {
    test('copies every file and records it as completed', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(m.completedFiles, 4);
      expect(m.failedFiles, 0);
      expect(m.pendingFiles, 0);
      expect(m.completedBytes, 1000);
      expect(m.phase, TransferPhase.finished);
      expect(m.isFullyCompleted, isTrue);
      expect(
        fs.destFiles.keys,
        containsAll(['/Backup/Photos/a.jpg', '/Backup/Photos/trip/day2/d.jpg']),
      );
      expect(fs.destDirs, contains('/Backup/Photos/trip/day2'));
      // A copy leaves the originals alone.
      expect(fs.srcFiles.keys, hasLength(4));
    });

    test('bytes recorded are what the backend reports, not the plan', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      fs.srcFiles[a] = 150; // grew after planning
      await execute(m, fs, TestControl());
      expect(entry(m, 'a.jpg').transferredBytes, 150);
      expect(m.completedBytes, 1050);
    });

    test('one failing file does not stop the others', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferException(
        TransferFailureReason.copyFailed,
      );
      fs.partialBytesOnError[b] = 80;
      final m = await plan(fs);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.failed]));
      expect(m.completedFiles, 3);
      expect(m.failedFiles, 1);
      expect(entry(m, 'b.jpg').failure, TransferFailureReason.copyFailed);
      // The half-written file is gone, and is not marked dirty.
      expect(fs.destFiles.containsKey('/Backup/Photos/b.jpg'), isFalse);
      expect(entry(m, 'b.jpg').destinationDirty, isFalse);
      expect(m.phase, TransferPhase.finished);
      expect(m.isFullyCompleted, isFalse);
    });

    test('a partial file that cannot be removed is flagged dirty', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferException(
        TransferFailureReason.copyFailed,
      );
      fs.partialBytesOnError[b] = 80;
      fs.removeDestFails.add('/Backup/Photos/b.jpg');
      final m = await plan(fs);
      await execute(m, fs, TestControl());
      expect(entry(m, 'b.jpg').state, TransferEntryState.failed);
      expect(entry(m, 'b.jpg').destinationDirty, isTrue);
      // Never counted as transferred.
      expect(entry(m, 'b.jpg').transferredBytes, 0);
    });

    test('a missing source is a failure that touches nothing', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      fs.srcFiles.remove(b);
      await execute(m, fs, TestControl());
      expect(entry(m, 'b.jpg').failure, TransferFailureReason.sourceMissing);
      expect(fs.events.any((e) => e.startsWith('rmdest:')), isFalse);
      expect(m.completedFiles, 3);
    });

    test(
      'an unexpected error becomes a failure with a stable code only',
      () async {
        final fs = sampleTree();
        fs.copyErrors[b] = StateError('path /secret/name leaked');
        final m = await plan(fs);
        await execute(m, fs, TestControl());
        final e = entry(m, 'b.jpg');
        expect(e.failure, TransferFailureReason.unexpected);
        // Only the error's type is kept as detail, not its message.
        expect(e.failureDetail, 'StateError');
        expect(m.completedFiles, 3);
      },
    );

    test(
      'files in a folder that could not be created fail with the parent',
      () async {
        final fs = sampleTree();
        fs.createDirFailsFor.add('/Backup/Photos/trip');
        final m = await plan(fs);
        await execute(m, fs, TestControl());
        expect(entry(m, 'trip').failure, TransferFailureReason.copyFailed);
        expect(
          entry(m, 'trip/c.jpg').failure,
          TransferFailureReason.parentFolderFailed,
        );
        expect(
          entry(m, 'trip/day2').failure,
          TransferFailureReason.parentFolderFailed,
        );
        expect(
          entry(m, 'trip/day2/d.jpg').failure,
          TransferFailureReason.parentFolderFailed,
        );
        expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
        expect(fs.started, equals([a, b]));
      },
    );

    test('items run side by side and all finish', () async {
      final fs = FakeBackend();
      fs.addSourceTree('/One', {'x': 1, 'y': 2});
      fs.addSourceTree('/Two', {'z': 3});
      final i1 = folderItem(index: 0, src: '/One', dst: '/Backup/One');
      final i2 = folderItem(index: 1, src: '/Two', dst: '/Backup/Two');
      final m = newManifest([i1, i2]);
      final planner = TransferPlanner(reader: fs, names: FakeNames());
      await planner.planItem(m, i1);
      await planner.planItem(m, i2);
      final run = await execute(m, fs, TestControl(), concurrency: 2);
      expect(run.outcomes, hasLength(2));
      expect(m.completedFiles, 3);
      expect(m.isFullyCompleted, isTrue);
    });

    test('an item taken over by handleItem is left to the caller', () async {
      final fs = sampleTree();
      final atomic = TransferItem(
        index: 1,
        sourcePath: '/Moved',
        destPath: '/Backup/Moved',
        isDirectory: true,
        strategy: TransferStrategy.atomic,
        removeSource: true,
      );
      final tree = folderItem(index: 0);
      final m = newManifest([tree, atomic], move: true);
      await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, tree);
      m.setPlan(atomic, [
        TransferEntry(relPath: '', kind: TransferEntryKind.directory),
      ]);
      final run = await execute(
        m,
        fs,
        TestControl(),
        handleItem: (item) async {
          if (item.strategy != TransferStrategy.atomic) return null;
          m.beginEntry(item, item.entries.single);
          m.completeEntry(item, item.entries.single);
          return TransferItemOutcome.completed;
        },
      );
      expect(run.outcomes, hasLength(2));
      expect(atomic.entries.single.state, TransferEntryState.completed);
      expect(m.completedFiles, 4);
    });
  });

  group('stopping at a safe boundary (lock request)', () {
    test(
      'finishes the file in flight, starts no other, stays resumable',
      () async {
        final fs = sampleTree();
        final control = TestControl();
        // The lock request arrives while b.jpg is being written.
        fs.afterWrite = (job) async {
          if (job.sourcePath == b) control.stopReason = TransferStopReason.lock;
        };
        final m = await plan(fs);
        final run = await execute(m, fs, control);

        expect(run.outcomes, equals([TransferItemOutcome.interrupted]));
        expect(fs.started, equals([a, b]));
        expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
        expect(entry(m, 'b.jpg').state, TransferEntryState.completed);
        expect(entry(m, 'trip/c.jpg').state, TransferEntryState.pending);
        expect(entry(m, 'trip/day2/d.jpg').state, TransferEntryState.pending);
        expect(m.runningFiles, 0);
        expect(m.phase, TransferPhase.stopped);
        expect(m.stopReason, TransferStopReason.lock);
        expect(m.hasUnfinishedWork, isTrue);
      },
    );

    test('a lock requested before the first file starts nothing', () async {
      final fs = sampleTree();
      final control = TestControl()..stopReason = TransferStopReason.lock;
      final m = await plan(fs);
      final run = await execute(m, fs, control);
      expect(run.outcomes, equals([TransferItemOutcome.interrupted]));
      expect(fs.started, isEmpty);
      expect(m.completedFiles, 0);
      expect(m.phase, TransferPhase.stopped);
    });

    test('a lock during the last file of a copy is simply finished', () async {
      final fs = sampleTree();
      final control = TestControl();
      fs.afterWrite = (job) async {
        if (job.sourcePath == d) control.stopReason = TransferStopReason.lock;
      };
      final m = await plan(fs);
      final run = await execute(m, fs, control);
      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(m.phase, TransferPhase.finished);
    });

    test('resuming copies only what is left', () async {
      final fs = sampleTree();
      final control = TestControl();
      fs.afterWrite = (job) async {
        if (job.sourcePath == b) control.stopReason = TransferStopReason.lock;
      };
      final m = await plan(fs);
      await execute(m, fs, control);
      fs.afterWrite = null;
      fs.started.clear();

      final report = await TransferResumePreparer.prepare(m, fs);
      expect(report.missingAtDestination, 0);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(fs.started, equals([c, d])); // a and b are not copied again
      expect(m.completedFiles, 4);
      expect(m.phase, TransferPhase.finished);
    });

    test('retrying walks a folder that could not be listed, it is not created empty', () async {
      final fs = sampleTree();
      // trip/day2 cannot be read while the transfer is planned...
      fs.unreadableDirs.add('/Photos/trip/day2');
      final m = await plan(fs);
      expect(
        entry(m, 'trip/day2').failure,
        TransferFailureReason.unreadableSource,
      );
      final first = await execute(m, fs, TestControl());
      expect(first.outcomes, equals([TransferItemOutcome.failed]));
      expect(m.completedFiles, 3);

      // ...and can be read when the person retries.
      fs.unreadableDirs.clear();
      fs.started.clear();
      await TransferResumePreparer.prepare(m, fs);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(fs.started, equals([d])); // only what was never copied
      expect(
        fs.destFiles.containsKey('/Backup/Photos/trip/day2/d.jpg'),
        isTrue,
      );
      expect(m.completedFiles, 4);
      expect(m.failedFiles, 0);
      expect(m.isFullyCompleted, isTrue);
    });

    test(
      'a folder that is still unreadable on retry stays failed, not empty',
      () async {
        final fs = sampleTree();
        fs.unreadableDirs.add('/Photos/trip/day2');
        final m = await plan(fs);
        await execute(m, fs, TestControl());

        await TransferResumePreparer.prepare(m, fs);
        final run = await execute(m, fs, TestControl());

        expect(run.outcomes, equals([TransferItemOutcome.failed]));
        expect(entry(m, 'trip/day2').state, TransferEntryState.failed);
        expect(fs.destDirs.contains('/Backup/Photos/trip/day2'), isFalse);
        expect(m.isFullyCompleted, isFalse);
      },
    );

    test('a move whose folder was unreadable keeps every original until it is copied', () async {
      final fs = sampleTree();
      fs.unreadableDirs.add('/Photos/trip/day2');
      final m = await plan(fs, move: true);
      await execute(m, fs, TestControl());
      expect(
        fs.deletedSources,
        isEmpty,
      ); // nothing is removed while one part failed
      expect(fs.srcFiles.containsKey(d), isTrue);

      fs.unreadableDirs.clear();
      await TransferResumePreparer.prepare(m, fs);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(
        fs.destFiles.containsKey('/Backup/Photos/trip/day2/d.jpg'),
        isTrue,
      );
      expect(
        fs.srcFiles,
        isEmpty,
      ); // every original removed, after being copied
    });

    test(
      'a forced abort puts the file back to pending and removes the partial',
      () async {
        final fs = sampleTree();
        final control = TestControl();
        fs.beforeCopy = (job) async {
          if (job.sourcePath != b) return;
          control.stopReason = TransferStopReason.lock;
          control.abortInFlight = true;
          fs.destFiles[job.destPath] = 7; // half written
          throw const TransferAbortedException();
        };
        final m = await plan(fs);
        final run = await execute(m, fs, control);

        expect(run.outcomes, equals([TransferItemOutcome.interrupted]));
        expect(entry(m, 'b.jpg').state, TransferEntryState.pending);
        expect(entry(m, 'b.jpg').destinationDirty, isFalse);
        expect(fs.destFiles.containsKey('/Backup/Photos/b.jpg'), isFalse);
        expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
        expect(m.phase, TransferPhase.stopped);
      },
    );

    test('an abort whose partial cannot be removed is flagged dirty', () async {
      final fs = sampleTree();
      final control = TestControl();
      fs.removeDestFails.add('/Backup/Photos/b.jpg');
      fs.beforeCopy = (job) async {
        if (job.sourcePath != b) return;
        control.abortInFlight = true;
        fs.destFiles[job.destPath] = 7;
        throw const TransferAbortedException();
      };
      final m = await plan(fs);
      await execute(m, fs, control);
      expect(entry(m, 'b.jpg').state, TransferEntryState.pending);
      expect(entry(m, 'b.jpg').destinationDirty, isTrue);
      // abortInFlight alone is enough to stop and be resumable.
      expect(m.phase, TransferPhase.stopped);
      expect(m.stopReason, TransferStopReason.lock);
    });

    test(
      'an error during a forced stop is the stop, not a failed file',
      () async {
        final fs = sampleTree();
        final control = TestControl();
        fs.beforeCopy = (job) async {
          if (job.sourcePath != b) return;
          control.abortInFlight = true; // the vault vanished under the copy
          throw StateError('channel closed');
        };
        final m = await plan(fs);
        await execute(m, fs, control);
        expect(entry(m, 'b.jpg').state, TransferEntryState.pending);
        expect(m.failedFiles, 0);
      },
    );

    test('a native copy that reports failure because of a cancel is not a failed file', () async {
      final fs = sampleTree();
      final control = TestControl();
      fs.beforeCopy = (job) async {
        if (job.sourcePath != b) return;
        // The native layer stopped the copy and reports it as a plain failure.
        control.cancelRequested = true;
        throw const TransferException(TransferFailureReason.copyFailed);
      };
      final m = await plan(fs);
      final run = await execute(m, fs, control);
      expect(run.outcomes, equals([TransferItemOutcome.cancelled]));
      expect(entry(m, 'b.jpg').state, TransferEntryState.pending);
      expect(m.failedFiles, 0);
    });

    test(
      'cancel abandons the file in flight and starts nothing else',
      () async {
        final fs = sampleTree();
        final control = TestControl();
        fs.beforeCopy = (job) async {
          if (job.sourcePath != b) return;
          control.cancelRequested = true;
          fs.destFiles[job.destPath] = 3;
          throw const TransferAbortedException();
        };
        final m = await plan(fs);
        final run = await execute(m, fs, control);
        expect(run.outcomes, equals([TransferItemOutcome.cancelled]));
        expect(fs.destFiles.containsKey('/Backup/Photos/b.jpg'), isFalse);
        expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
        expect(m.stopReason, TransferStopReason.cancelled);
      },
    );
  });

  group('disk full', () {
    test('keeps the files already copied and stops cleanly', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferDiskFullException();
      fs.partialBytesOnError[b] = 50;
      final m = await plan(fs);
      final run = await execute(m, fs, TestControl());

      // The files that made it across are NOT rolled back.
      expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
      expect(fs.destFiles.containsKey('/Backup/Photos/a.jpg'), isTrue);
      expect(entry(m, 'b.jpg').failure, TransferFailureReason.diskFull);
      expect(fs.destFiles.containsKey('/Backup/Photos/b.jpg'), isFalse);
      expect(entry(m, 'trip/c.jpg').state, TransferEntryState.pending);
      expect(fs.started, equals([a, b]));
      expect(run.outcomes, equals([TransferItemOutcome.interrupted]));
      expect(m.phase, TransferPhase.stopped);
      expect(m.stopReason, TransferStopReason.diskFull);
    });

    test('after space is freed a retry does only the remainder', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferDiskFullException();
      final m = await plan(fs);
      await execute(m, fs, TestControl());

      fs.copyErrors.clear();
      fs.started.clear();
      await TransferResumePreparer.prepare(m, fs);
      final run = await execute(m, fs, TestControl());
      expect(fs.started, equals([b, c, d]));
      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(m.completedFiles, 4);
    });

    test('a destination that keeps failing also stops the transfer', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferDestinationFailingException();
      final m = await plan(fs);
      await execute(m, fs, TestControl());
      expect(m.stopReason, TransferStopReason.destinationFailing);
      expect(fs.started, equals([a, b]));
    });
  });

  group('moving: the original stays until everything is across', () {
    test(
      'originals are removed only after the last file is verified',
      () async {
        final fs = sampleTree();
        final m = await plan(fs, move: true);
        final run = await execute(m, fs, TestControl());

        expect(run.outcomes, equals([TransferItemOutcome.completed]));
        expect(fs.srcFiles, isEmpty);
        expect(fs.srcDirs, isEmpty);
        expect(m.item(0).sourceRemoved, isTrue);
        expect(m.isFullyCompleted, isTrue);

        final lastCopy = fs.events.lastIndexWhere((e) => e.startsWith('copy:'));
        final firstDelete = fs.events.indexWhere((e) => e.startsWith('del:'));
        expect(firstDelete, greaterThan(lastCopy));
      },
    );

    test('a failed file means nothing at all is deleted', () async {
      final fs = sampleTree();
      fs.copyErrors[c] = const TransferException(
        TransferFailureReason.copyFailed,
      );
      final m = await plan(fs, move: true);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.failed]));
      expect(fs.deletedSources, isEmpty);
      expect(fs.srcFiles.keys, hasLength(4));
      expect(m.item(0).sourceRemoved, isFalse);
    });

    test('a lock before the end keeps every original', () async {
      final fs = sampleTree();
      final control = TestControl();
      fs.afterWrite = (job) async {
        if (job.sourcePath == b) control.stopReason = TransferStopReason.lock;
      };
      final m = await plan(fs, move: true);
      await execute(m, fs, control);
      expect(fs.deletedSources, isEmpty);
      expect(fs.srcFiles.keys, hasLength(4));
    });

    test(
      'a lock during the last file defers the delete, resume finishes it',
      () async {
        final fs = sampleTree();
        final control = TestControl();
        fs.afterWrite = (job) async {
          if (job.sourcePath == d) control.stopReason = TransferStopReason.lock;
        };
        final m = await plan(fs, move: true);
        final run = await execute(m, fs, control);

        expect(run.outcomes, equals([TransferItemOutcome.interrupted]));
        expect(m.completedFiles, 4);
        expect(fs.deletedSources, isEmpty); // originals untouched at the lock
        expect(m.phase, TransferPhase.stopped);
        expect(m.stopReason, TransferStopReason.lock);
        expect(m.hasUnfinishedWork, isTrue);

        fs.afterWrite = null;
        fs.started.clear();
        await TransferResumePreparer.prepare(m, fs);
        final resumed = await execute(m, fs, TestControl());
        expect(resumed.outcomes, equals([TransferItemOutcome.completed]));
        expect(fs.started, isEmpty); // nothing copied twice
        expect(fs.srcFiles, isEmpty);
        expect(m.item(0).sourceRemoved, isTrue);
      },
    );

    test('a file added to the source meanwhile is never deleted', () async {
      final fs = sampleTree();
      // Even if the storage layer would take a folder's contents with it.
      fs.deleteFolderIsRecursive = true;
      fs.afterWrite = (job) async {
        if (job.sourcePath == a) fs.srcFiles['/Photos/new.txt'] = 5;
      };
      final m = await plan(fs, move: true);
      final run = await execute(m, fs, TestControl());

      expect(fs.srcFiles.keys, equals(['/Photos/new.txt']));
      expect(fs.srcDirs, contains('/Photos'));
      // Reported honestly: everything was copied, the original is not gone.
      expect(run.outcomes, equals([TransferItemOutcome.failed]));
      expect(m.item(0).sourceRemovalFailed, isTrue);
      expect(m.completedFiles, 4);
    });

    test(
      'a file that vanished from the destination is copied again first',
      () async {
        final fs = sampleTree();
        fs.afterWrite = (job) async {
          if (job.sourcePath == d) fs.destFiles.remove('/Backup/Photos/a.jpg');
        };
        final m = await plan(fs, move: true);
        final run = await execute(m, fs, TestControl());

        expect(run.outcomes, equals([TransferItemOutcome.completed]));
        expect(fs.started.where((p) => p == a), hasLength(2));
        expect(fs.destFiles.containsKey('/Backup/Photos/a.jpg'), isTrue);
        expect(fs.srcFiles, isEmpty);
      },
    );

    test(
      'a destination file changed since it was copied is copied again',
      () async {
        final fs = sampleTree();
        fs.afterWrite = (job) async {
          if (job.sourcePath == d) fs.destFiles['/Backup/Photos/a.jpg'] = 3;
        };
        final m = await plan(fs, move: true);
        final run = await execute(m, fs, TestControl());

        expect(run.outcomes, equals([TransferItemOutcome.completed]));
        expect(fs.started.where((p) => p == a), hasLength(2));
        expect(fs.destFiles['/Backup/Photos/a.jpg'], 100);
        expect(fs.srcFiles, isEmpty);
        // The stale copy was cleared out before the file was written again.
        final removed = fs.events.indexOf('rmdest:/Backup/Photos/a.jpg');
        expect(removed, greaterThanOrEqualTo(0));
        expect(removed, lessThan(fs.events.lastIndexOf('copy:$a')));
      },
    );

    test('a file that keeps vanishing leaves the originals in place', () async {
      final fs = sampleTree();
      fs.afterWrite = (job) async {
        if (job.sourcePath == a) fs.destFiles.remove(job.destPath);
      };
      final m = await plan(fs, move: true);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, equals([TransferItemOutcome.failed]));
      expect(fs.deletedSources, isEmpty);
      expect(fs.srcFiles.keys, hasLength(4));
      expect(entry(m, 'a.jpg').state, TransferEntryState.failed);
    });

    test(
      'an original that cannot be deleted is reported, then retried alone',
      () async {
        final fs = sampleTree();
        fs.deleteSourceFails.add(a);
        final m = await plan(fs, move: true);
        final run = await execute(m, fs, TestControl());

        expect(run.outcomes, equals([TransferItemOutcome.failed]));
        expect(m.item(0).sourceRemovalFailed, isTrue);
        expect(m.completedFiles, 4);
        // Everything else was removed; the stuck file and its folder remain.
        expect(fs.srcFiles.keys, equals([a]));
        expect(fs.srcDirs, contains('/Photos'));

        fs.deleteSourceFails.clear();
        fs.started.clear();
        await TransferResumePreparer.prepare(m, fs);
        final retry = await execute(m, fs, TestControl());
        expect(retry.outcomes, equals([TransferItemOutcome.completed]));
        expect(fs.started, isEmpty); // not copied again
        expect(fs.srcFiles, isEmpty);
        expect(fs.srcDirs, isEmpty);
        expect(m.item(0).sourceRemoved, isTrue);
      },
    );

    test('a single file move removes the file after the copy', () async {
      final fs = FakeBackend();
      fs.srcFiles['/a.txt'] = 10;
      final item = fileItem(move: true);
      final m = newManifest([item], move: true);
      await TransferPlanner(
        reader: fs,
        names: FakeNames(),
      ).planItem(m, item, knownSize: 10);
      final run = await execute(m, fs, TestControl());
      expect(run.outcomes, equals([TransferItemOutcome.completed]));
      expect(fs.srcFiles, isEmpty);
      expect(fs.destFiles['/Backup/a.txt'], 10);
      expect(
        fs.events.indexOf('copy:/a.txt'),
        lessThan(fs.events.indexOf('del:/a.txt')),
      );
    });
  });

  group('preparing a retry', () {
    test('a partial file is removed BEFORE the file is copied again', () async {
      final fs = sampleTree();
      fs.copyErrors[b] = const TransferException(
        TransferFailureReason.copyFailed,
      );
      fs.partialBytesOnError[b] = 80;
      fs.removeDestFails.add(
        '/Backup/Photos/b.jpg',
      ); // cleanup failed first time
      final m = await plan(fs);
      await execute(m, fs, TestControl());
      expect(fs.destFiles['/Backup/Photos/b.jpg'], 80); // the stray partial

      fs.removeDestFails.clear();
      fs.copyErrors.clear();
      fs.events.clear();
      final report = await TransferResumePreparer.prepare(m, fs);
      expect(report.partialsRemoved, 1);
      expect(report.partialsLeft, 0);
      expect(entry(m, 'b.jpg').destinationDirty, isFalse);
      await execute(m, fs, TestControl());

      expect(
        fs.events.indexOf('rmdest:/Backup/Photos/b.jpg'),
        lessThan(fs.events.indexOf('copy:$b')),
      );
      expect(fs.destFiles['/Backup/Photos/b.jpg'], 200);
      expect(m.isFullyCompleted, isTrue);
    });

    test(
      'a partial that still cannot be removed is overwritten and cleared',
      () async {
        final fs = sampleTree();
        final m = await plan(fs);
        final item = m.item(0);
        m.beginEntry(item, entry(m, 'b.jpg')); // died mid-copy
        m.recoverAfterProcessEnd();
        fs.destFiles['/Backup/Photos/b.jpg'] = 9;
        fs.removeDestFails.add('/Backup/Photos/b.jpg');

        final report = await TransferResumePreparer.prepare(m, fs);
        expect(report.partialsLeft, 1);
        expect(entry(m, 'b.jpg').destinationDirty, isTrue);
        await execute(m, fs, TestControl());
        expect(entry(m, 'b.jpg').state, TransferEntryState.completed);
        expect(entry(m, 'b.jpg').destinationDirty, isFalse);
        expect(fs.destFiles['/Backup/Photos/b.jpg'], 200);
      },
    );

    test(
      'a completed file missing at the destination is copied again',
      () async {
        final fs = sampleTree();
        final m = await plan(fs);
        await execute(m, fs, TestControl());
        fs.destFiles.remove('/Backup/Photos/trip/c.jpg');
        fs.started.clear();

        final report = await TransferResumePreparer.prepare(m, fs);
        expect(report.missingAtDestination, 1);
        await execute(m, fs, TestControl());
        expect(fs.started, equals([c]));
        expect(m.isFullyCompleted, isTrue);
      },
    );

    test(
      'a completed file at the wrong size is replaced, not trusted',
      () async {
        final fs = sampleTree();
        final m = await plan(fs);
        await execute(m, fs, TestControl());
        fs.destFiles['/Backup/Photos/a.jpg'] = 3; // truncated since
        fs.started.clear();

        final report = await TransferResumePreparer.prepare(m, fs);
        expect(report.missingAtDestination, 1);
        expect(report.partialsRemoved, 1);
        await execute(m, fs, TestControl());
        expect(fs.started, equals([a]));
        expect(fs.destFiles['/Backup/Photos/a.jpg'], 100);
      },
    );

    test('a finished transfer needs nothing', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      await execute(m, fs, TestControl());
      fs.started.clear();
      final report = await TransferResumePreparer.prepare(m, fs);
      // Only the folders are re-run (idempotent); no file is copied again.
      expect(report.missingAtDestination, 0);
      expect(report.partialsRemoved, 0);
      await execute(m, fs, TestControl());
      expect(fs.started, isEmpty);
    });
  });

  group('what this attempt did not write is never removed', () {
    test('a copy refused before it started leaves the destination file alone',
        () async {
      final fs = sampleTree();
      fs.copyErrors[a] = const TransferException(
        TransferFailureReason.unreadableSource,
        null,
        true,
      );
      fs.destFiles['/Backup/Photos/a.jpg'] = 55; // already there, not ours
      final m = await plan(fs);
      await execute(m, fs, TestControl());

      expect(entry(m, 'a.jpg').state, TransferEntryState.failed);
      expect(entry(m, 'a.jpg').destinationDirty, isFalse);
      expect(fs.destFiles['/Backup/Photos/a.jpg'], 55);
      expect(fs.events, isNot(contains('rmdest:/Backup/Photos/a.jpg')));
    });

    test('a failure after the write began still removes the partial', () async {
      final fs = sampleTree();
      fs.copyErrors[a] = const TransferException(
        TransferFailureReason.copyFailed,
      );
      fs.partialBytesOnError[a] = 40;
      final m = await plan(fs);
      await execute(m, fs, TestControl());

      expect(fs.destFiles.containsKey('/Backup/Photos/a.jpg'), isFalse);
      expect(fs.events, contains('rmdest:/Backup/Photos/a.jpg'));
    });

    test('an abort before the destination was touched keeps its file', () async {
      final fs = sampleTree();
      fs.destFiles['/Backup/Photos/a.jpg'] = 55;
      fs.beforeCopy = (job) async {
        if (job.sourcePath == a) {
          throw const TransferAbortedException(destinationUntouched: true);
        }
      };
      final m = await plan(fs);
      final run = await execute(m, fs, TestControl());

      expect(run.outcomes, [TransferItemOutcome.interrupted]);
      expect(entry(m, 'a.jpg').state, TransferEntryState.pending);
      expect(fs.destFiles['/Backup/Photos/a.jpg'], 55);
      expect(fs.events, isNot(contains('rmdest:/Backup/Photos/a.jpg')));
    });
  });

  group('a move writes its progress down before the first original goes', () {
    test('the checkpoint runs once, ahead of every deletion', () async {
      final fs = sampleTree();
      final m = await plan(fs, move: true);
      final ex = TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
        checkpoint: () async => fs.events.add('checkpoint'),
      );
      await ex.runAll(m.items);

      expect(fs.events.where((e) => e == 'checkpoint'), hasLength(1));
      final firstDelete = fs.events.indexWhere((e) => e.startsWith('del:'));
      expect(firstDelete, greaterThan(-1));
      expect(fs.events.indexOf('checkpoint'), lessThan(firstDelete));
      expect(m.item(0).sourceRemoved, isTrue);
    });

    test('a copy has nothing to checkpoint', () async {
      final fs = sampleTree();
      final m = await plan(fs);
      var calls = 0;
      final ex = TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
        checkpoint: () async => calls++,
      );
      await ex.runAll(m.items);
      expect(calls, 0);
    });

    test('a checkpoint that fails does not stop the move', () async {
      final fs = sampleTree();
      final m = await plan(fs, move: true);
      final ex = TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
        checkpoint: () async => throw StateError('disk'),
      );
      await ex.runAll(m.items);
      expect(m.item(0).sourceRemoved, isTrue);
    });
  });

  group('a record that is behind the real state cannot destroy the only copy',
      () {
    /// The app died after the original of a.jpg was removed, but the journal
    /// on disk still said the copy was running: after recovery the entry is
    /// pending and flagged dirty.
    Future<TransferManifest> staleRecord(FakeBackend fs) async {
      final m = await plan(fs, move: true);
      m.beginEntry(m.item(0), entry(m, 'a.jpg'));
      m.recoverAfterProcessEnd();
      expect(entry(m, 'a.jpg').destinationDirty, isTrue);
      fs.srcFiles.remove(a); // the move had already taken the original away
      return m;
    }

    test('resume keeps the destination file and takes it as the copy', () async {
      final fs = sampleTree();
      final m = await staleRecord(fs);
      fs.destFiles['/Backup/Photos/a.jpg'] = 100; // whole, as planned

      final report = await TransferResumePreparer.prepare(m, fs);

      expect(report.partialsRemoved, 0);
      expect(fs.destFiles['/Backup/Photos/a.jpg'], 100);
      expect(fs.events, isNot(contains('rmdest:/Backup/Photos/a.jpg')));
      expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
      expect(entry(m, 'a.jpg').destinationDirty, isFalse);
    });

    test('a destination of another size is kept and reported, not removed',
        () async {
      final fs = sampleTree();
      final m = await staleRecord(fs);
      fs.destFiles['/Backup/Photos/a.jpg'] = 60;

      await TransferResumePreparer.prepare(m, fs);

      expect(fs.destFiles['/Backup/Photos/a.jpg'], 60);
      expect(fs.events, isNot(contains('rmdest:/Backup/Photos/a.jpg')));
      expect(entry(m, 'a.jpg').state, TransferEntryState.failed);
      expect(entry(m, 'a.jpg').failure, TransferFailureReason.sourceMissing);
    });

    test('running the entry without preparing is just as careful', () async {
      final fs = sampleTree();
      final m = await staleRecord(fs);
      fs.destFiles['/Backup/Photos/a.jpg'] = 100;

      await execute(m, fs, TestControl());

      expect(fs.destFiles['/Backup/Photos/a.jpg'], 100);
      expect(fs.events, isNot(contains('rmdest:/Backup/Photos/a.jpg')));
      expect(fs.started, isNot(contains(a)));
      expect(entry(m, 'a.jpg').state, TransferEntryState.completed);
    });

    test('a source that cannot be checked leaves the file for the copy',
        () async {
      final fs = sampleTree();
      final m = await plan(fs, move: true);
      m.beginEntry(m.item(0), entry(m, 'b.jpg'));
      m.recoverAfterProcessEnd();
      fs.destFiles['/Backup/Photos/b.jpg'] = 80;
      final unknown = _UnknownSource(fs);

      final report = await TransferResumePreparer.prepare(m, unknown);

      expect(report.partialsRemoved, 0);
      expect(report.partialsLeft, 1);
      expect(fs.destFiles['/Backup/Photos/b.jpg'], 80);
      expect(entry(m, 'b.jpg').destinationDirty, isTrue);
    });
  });

  group('an item that is already moved is not touched by a resume', () {
    test('an edited destination file survives', () async {
      final fs = FakeBackend()
        ..srcFiles['/one.txt'] = 100
        ..srcFiles['/two.txt'] = 200;
      final i0 = fileItem(
        index: 0,
        src: '/one.txt',
        dst: '/D/one.txt',
        move: true,
      );
      final i1 = fileItem(
        index: 1,
        src: '/two.txt',
        dst: '/D/two.txt',
        move: true,
      );
      final m = newManifest(
        [i0, i1],
        move: true,
        source: vaultA,
        destination: vaultA,
      );
      final planner = TransferPlanner(reader: fs, names: FakeNames());
      await planner.planItem(m, i0);
      await planner.planItem(m, i1);
      // Item 0 is moved completely; item 1 has not started (lock / crash).
      await TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
      ).runItem(i0);
      expect(i0.sourceRemoved, isTrue);
      m.recoverAfterProcessEnd();

      // The person edits the moved file in the meantime: its size changes.
      fs.destFiles['/D/one.txt'] = 150;

      final report = await TransferResumePreparer.prepare(
        m,
        fs,
        names: FakeNames(),
      );
      await TransferExecutor(
        manifest: m,
        backend: fs,
        control: TestControl(),
      ).runAll(m.items);

      expect(report.missingAtDestination, 0);
      expect(fs.destFiles['/D/one.txt'], 150);
      expect(i0.entries.first.state, TransferEntryState.completed);
      expect(fs.destFiles['/D/two.txt'], 200);
      expect(m.isFullyCompleted, isTrue);
    });
  });
}

/// A source whose existence cannot be determined (the call throws).
class _UnknownSource implements TransferBackend {
  _UnknownSource(this.inner);
  final FakeBackend inner;

  @override
  Future<bool> sourceExists(String path, {required bool isDirectory}) async =>
      throw StateError('cannot tell');

  @override
  Future<List<TransferSourceEntry>?> listSource(String path) =>
      inner.listSource(path);
  @override
  Future<void> createDirectory(String destPath, {required int modifiedSecs}) =>
      inner.createDirectory(destPath, modifiedSecs: modifiedSecs);
  @override
  Future<int> copyFile(TransferFileJob job) => inner.copyFile(job);
  @override
  Future<bool> removeDestination(
    String destPath, {
    required bool isDirectory,
  }) => inner.removeDestination(destPath, isDirectory: isDirectory);
  @override
  Future<int?> destinationSize(String destPath) =>
      inner.destinationSize(destPath);
  @override
  Future<bool> deleteSource(String sourcePath, {required bool isDirectory}) =>
      inner.deleteSource(sourcePath, isDirectory: isDirectory);
}
