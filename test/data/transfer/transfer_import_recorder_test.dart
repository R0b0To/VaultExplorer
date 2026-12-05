import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_import_recorder.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';

import 'transfer_test_support.dart';

/// Two picked items: the folder Trip (a.jpg, sub/, sub/b.jpg) and the file
/// notes.txt.
TransferManifest importManifest() => TransferManifest.create(
  source: const TransferEndpoint(
    uri: 'device:picked',
    displayName: 'Device',
    isVault: false,
  ),
  destination: vaultA,
  destinationDir: 'Docs',
  isMove: false,
  isImport: true,
  items: [
    TransferItem(
      index: 0,
      sourcePath: 'Trip',
      destPath: 'Trip',
      isDirectory: true,
    ),
    TransferItem(
      index: 1,
      sourcePath: 'notes.txt',
      destPath: 'notes.txt',
      isDirectory: false,
    ),
  ],
);

const tripPlan = <ImportPlannedEntry>[
  (path: '', isDir: true, sizeBytes: 0),
  (path: 'a.jpg', isDir: false, sizeBytes: 100),
  (path: 'sub', isDir: true, sizeBytes: 0),
  (path: 'sub/b.jpg', isDir: false, sizeBytes: 200),
];
const notesPlan = <ImportPlannedEntry>[
  (path: '', isDir: false, sizeBytes: 50),
];

ImportEntryResult ok(int item, String rel, {bool dir = false}) =>
    (itemIndex: item, srcRel: rel, isDir: dir, success: true, errorCode: null);

ImportEntryResult bad(int item, String rel, String code) =>
    (itemIndex: item, srcRel: rel, isDir: false, success: false, errorCode: code);

TransferEntry entryOf(TransferManifest m, int item, String rel) =>
    m.item(item).entries.firstWhere((e) => e.relPath == rel);

void main() {
  group('TransferImportRecorder', () {
    test('a plan sent in chunks is installed with its last chunk', () {
      final m = importManifest();
      final r = TransferImportRecorder(m);

      r.applyPlan(0, tripPlan.sublist(0, 2), last: false);
      expect(m.item(0).isPlanned, isFalse);

      r.applyPlan(0, tripPlan.sublist(2), last: true);
      expect(m.item(0).isPlanned, isTrue);
      expect(m.item(0).entries, hasLength(4));
      expect(m.item(0).entries.every((e) => e.state == TransferEntryState.pending), isTrue);
    });

    test('results mark entries done or failed', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan, last: true)
        ..applyPlan(1, notesPlan, last: true);

      r.applyResults([
        ok(0, 'a.jpg'),
        ok(0, 'sub', dir: true),
        bad(0, 'sub/b.jpg', 'write'),
        ok(1, ''),
      ]);

      expect(entryOf(m, 0, 'a.jpg').state, TransferEntryState.completed);
      expect(entryOf(m, 0, 'sub').state, TransferEntryState.completed);
      expect(entryOf(m, 0, 'sub/b.jpg').state, TransferEntryState.failed);
      expect(
        entryOf(m, 0, 'sub/b.jpg').failure,
        TransferFailureReason.destinationWriteFailed,
      );
      expect(entryOf(m, 1, '').state, TransferEntryState.completed);
      // The folder itself has not been reported yet.
      expect(entryOf(m, 0, '').state, TransferEntryState.pending);
    });

    test('a result that arrives before its plan is applied once it does', () {
      final m = importManifest();
      final r = TransferImportRecorder(m);

      r.applyResults([ok(0, 'a.jpg')]);
      r.applyPlan(0, tripPlan, last: true);

      expect(entryOf(m, 0, 'a.jpg').state, TransferEntryState.completed);
    });

    test('a result for something never planned is ignored', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)..applyPlan(1, notesPlan, last: true);

      r.applyResults([ok(1, 'other'), ok(7, 'x')]);

      expect(m.item(1).entries.single.state, TransferEntryState.pending);
    });

    test('a lock stop leaves what was not reached pending', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan, last: true)
        ..applyPlan(1, notesPlan, last: true);
      r.applyResults([ok(0, 'a.jpg')]);

      r.settle(ImportRunOutcome.stoppedForLock);

      expect(m.phase, TransferPhase.stopped);
      expect(m.stopReason, TransferStopReason.lock);
      expect(entryOf(m, 0, 'a.jpg').state, TransferEntryState.completed);
      expect(entryOf(m, 0, 'sub/b.jpg').state, TransferEntryState.pending);
      expect(entryOf(m, 1, '').state, TransferEntryState.pending);
      expect(m.hasUnfinishedWork, isTrue);
    });

    test('the other ways of stopping say why', () {
      for (final (outcome, reason) in [
        (ImportRunOutcome.cancelled, TransferStopReason.cancelled),
        (ImportRunOutcome.diskFull, TransferStopReason.diskFull),
        (ImportRunOutcome.failed, TransferStopReason.destinationFailing),
      ]) {
        final m = importManifest();
        TransferImportRecorder(m)
          ..applyPlan(0, tripPlan, last: true)
          ..applyPlan(1, notesPlan, last: true)
          ..settle(outcome);

        expect(m.phase, TransferPhase.stopped, reason: '$outcome');
        expect(m.stopReason, reason, reason: '$outcome');
      }
    });

    test('everything reported done is a finished import with nothing left', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan, last: true)
        ..applyPlan(1, notesPlan, last: true);
      r.applyResults([
        ok(0, 'a.jpg'),
        ok(0, 'sub/b.jpg'),
        ok(0, 'sub', dir: true),
        ok(0, '', dir: true),
        ok(1, ''),
      ]);

      r.settle(ImportRunOutcome.completed);

      expect(m.phase, TransferPhase.finished);
      expect(m.hasUnfinishedWork, isFalse);
    });

    test('inside an imported item, an entry nobody reported was left out for '
        'its name', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan, last: true)
        ..applyPlan(1, notesPlan, last: true);
      r.applyResults([ok(0, 'a.jpg'), ok(0, 'sub', dir: true), ok(0, '', dir: true), ok(1, '')]);

      r.settle(ImportRunOutcome.completed);

      expect(
        entryOf(m, 0, 'sub/b.jpg').failure,
        TransferFailureReason.invalidName,
      );
      expect(m.phase, TransferPhase.finished);
      expect(m.failedFiles, 1);
    });

    test('an item the engine never touched, after a normal end, is nothing '
        'left to do (the person skipped it)', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan, last: true)
        ..applyPlan(1, notesPlan, last: true);
      r.applyResults([ok(1, '')]); // Trip skipped by a conflict choice

      r.settle(ImportRunOutcome.completed);

      expect(m.item(0).entries, isEmpty);
      expect(m.hasUnfinishedWork, isFalse);
    });

    test('an engine that sends no plan leaves one entry per item', () {
      final m = importManifest();
      final r = TransferImportRecorder(m);

      r.settle(ImportRunOutcome.completed, succeededItems: {1});

      expect(m.item(1).entries.single.state, TransferEntryState.completed);
      // Item 0 was not reported done: nothing is claimed about it.
      expect(m.hasUnfinishedWork, isFalse);
    });

    test('a plan cut off by the end keeps what arrived', () {
      final m = importManifest();
      final r = TransferImportRecorder(m)
        ..applyPlan(0, tripPlan.sublist(0, 2), last: false);

      r.settle(ImportRunOutcome.stoppedForLock);

      expect(m.item(0).isPlanned, isTrue);
      expect(m.item(0).entries, hasLength(2));
    });
  });

  group('import records', () {
    test('survive a snapshot round trip as imports', () {
      final m = importManifest();
      TransferImportRecorder(m).applyPlan(0, tripPlan, last: true);

      final json = m.toSnapshotJson();
      expect(json['v'], TransferManifest.kindFormatVersion);
      final back = TransferManifest.fromSnapshotJson(json);

      expect(back.isImport, isTrue);
      expect(back.isDelete, isFalse);
      expect(back.item(0).entries, hasLength(4));
      expect(back.source.isVault, isFalse);
      expect(back.destination.isVault, isTrue);
    });

    test('a delete record is not read as an import and the reverse', () {
      final json = Map<String, Object?>.of(importManifest().toSnapshotJson());
      expect(TransferManifest.fromSnapshotJson(json).isDelete, isFalse);

      json['kd'] = 1;
      final asDelete = TransferManifest.fromSnapshotJson(json);
      expect(asDelete.isDelete, isTrue);
      expect(asDelete.isImport, isFalse);
    });
  });
}
