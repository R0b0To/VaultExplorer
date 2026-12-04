import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_delete_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart'
    show TransferItemOutcome;
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';

import 'transfer_test_support.dart';

const a = '/Photos/a.jpg';
const b = '/Photos/b.jpg';
const c = '/Photos/trip/c.jpg';

/// /Photos: a.jpg b.jpg trip/c.jpg trip/day2/d.jpg. Planned in copy order
/// ('', a, b, trip, trip/c, trip/day2, trip/day2/d), so a delete visits them
/// backwards: d, day2, c, trip, b, a, then /Photos itself.
FakeBackend tree() {
  final fs = FakeBackend();
  fs.addSourceTree('/Photos', {
    'a.jpg': 100,
    'b.jpg': 200,
    'trip/c.jpg': 300,
    'trip/day2/d.jpg': 400,
  });
  return fs;
}

Future<TransferManifest> planDelete(FakeBackend fs) async {
  final item = TransferItem(
    index: 0,
    sourcePath: '/Photos',
    destPath: '/Photos',
    isDirectory: true,
  );
  final m = TransferManifest.create(
    source: vaultA,
    destination: vaultA,
    destinationDir: '',
    isMove: false,
    items: [item],
    isDelete: true,
  );
  await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
  return m;
}

TransferEntry entryOf(TransferManifest m, String rel) =>
    m.item(0).entries.firstWhere((e) => e.relPath == rel);

Future<List<TransferItemOutcome>> runDelete(
  TransferManifest m,
  FakeBackend fs,
  TestControl control, {
  bool verifySizes = false,
}) async {
  final outcomes = <TransferItemOutcome>[];
  await TransferDeleteExecutor(
    manifest: m,
    backend: fs,
    control: control,
    verifySizes: verifySizes,
  ).runAll(m.items, onItemDone: (_, o) => outcomes.add(o));
  return outcomes;
}

/// Asks for a stop once [after] deletions have happened.
class StoppingBackend extends FakeBackend {
  StoppingBackend(this.control, this.after);

  final TestControl control;
  final int after;
  bool _fired = false;

  @override
  Future<bool> deleteSource(
    String sourcePath, {
    required bool isDirectory,
  }) async {
    final ok = await super.deleteSource(sourcePath, isDirectory: isDirectory);
    if (!_fired && deletedSources.length >= after) {
      _fired = true; // once: the resume must be free to run on
      control.stopReason = TransferStopReason.lock;
    }
    return ok;
  }
}

void main() {
  group('TransferDeleteExecutor', () {
    test('removes everything, each folder after what is in it', () async {
      final fs = tree();
      final m = await planDelete(fs);

      final outcomes = await runDelete(m, fs, TestControl());

      expect(outcomes, [TransferItemOutcome.completed]);
      expect(fs.deletedSources, [
        '/Photos/trip/day2/d.jpg',
        '/Photos/trip/day2',
        '/Photos/trip/c.jpg',
        '/Photos/trip',
        '/Photos/b.jpg',
        '/Photos/a.jpg',
        '/Photos',
      ]);
      expect(fs.srcFiles, isEmpty);
      expect(fs.srcDirs, isEmpty);
      expect(m.phase, TransferPhase.finished);
      expect(m.isFullyCompleted, isTrue);
    });

    test('never removes what the plan did not list, even if the storage '
        'layer would take a whole folder', () async {
      final fs = tree()..deleteFolderIsRecursive = true;
      final m = await planDelete(fs);
      fs.srcFiles['/Photos/trip/new.txt'] = 5; // added after the plan

      final outcomes = await runDelete(m, fs, TestControl());

      expect(outcomes, [TransferItemOutcome.failed]);
      expect(fs.srcFiles.containsKey('/Photos/trip/new.txt'), isTrue);
      expect(
        entryOf(m, 'trip').failure,
        TransferFailureReason.deleteFailed,
      );
      // The listed files that could go, went.
      expect(fs.srcFiles.containsKey('/Photos/a.jpg'), isFalse);
      expect(fs.srcFiles.containsKey('/Photos/trip/c.jpg'), isFalse);
    });

    test('something already gone counts as done', () async {
      final fs = tree();
      final m = await planDelete(fs);
      fs.srcFiles.remove(a); // an earlier run got further than its record

      final outcomes = await runDelete(m, fs, TestControl());

      expect(outcomes, [TransferItemOutcome.completed]);
      expect(fs.deletedSources, isNot(contains(a)));
      expect(entryOf(m, 'a.jpg').state, TransferEntryState.completed);
    });

    test('a stop finishes the entry in flight and leaves the rest pending, '
        'and a resume deletes only what is left', () async {
      final control = TestControl();
      final fs = StoppingBackend(control, 3)
        ..addSourceTree('/Photos', {
          'a.jpg': 100,
          'b.jpg': 200,
          'trip/c.jpg': 300,
          'trip/day2/d.jpg': 400,
        });
      final m = await planDelete(fs);

      final first = await runDelete(m, fs, control);
      expect(first, [TransferItemOutcome.interrupted]);
      expect(fs.deletedSources, hasLength(3));
      expect(m.phase, TransferPhase.stopped);
      expect(m.stopReason, TransferStopReason.lock);
      expect(m.pendingFiles, 2); // b and a are still to go

      final doneBefore = List<String>.of(fs.deletedSources);
      control.stopReason = null;
      m.prepareForRetry();
      final second = await runDelete(m, fs, control);

      expect(second, [TransferItemOutcome.completed]);
      expect(fs.srcFiles, isEmpty);
      expect(fs.srcDirs, isEmpty);
      // Nothing was deleted twice.
      expect(
        fs.deletedSources.toSet().length,
        fs.deletedSources.length,
      );
      expect(fs.deletedSources.take(3).toList(), doneBefore);
    });

    test('a request to cancel deletes nothing', () async {
      final fs = tree();
      final m = await planDelete(fs);

      final outcomes = await runDelete(
        m,
        fs,
        TestControl()..cancelRequested = true,
      );

      expect(outcomes, [TransferItemOutcome.cancelled]);
      expect(fs.deletedSources, isEmpty);
      expect(m.stopReason, TransferStopReason.cancelled);
    });

    test('a refused delete fails that entry and keeps its folder', () async {
      final fs = tree()..deleteSourceFails.add(c);
      final m = await planDelete(fs);

      final outcomes = await runDelete(m, fs, TestControl());

      expect(outcomes, [TransferItemOutcome.failed]);
      expect(entryOf(m, 'trip/c.jpg').failure, TransferFailureReason.deleteFailed);
      expect(fs.srcFiles.containsKey(c), isTrue);
      expect(fs.srcDirs, contains('/Photos/trip')); // not empty, not removed

      // Retry once it can be removed.
      fs.deleteSourceFails.clear();
      m.prepareForRetry();
      final again = await runDelete(m, fs, TestControl());
      expect(again, [TransferItemOutcome.completed]);
      expect(fs.srcFiles, isEmpty);
    });

    group('after time has passed (verifySizes)', () {
      test('a file recreated with another size is left alone', () async {
        final fs = tree();
        final m = await planDelete(fs);
        fs.srcFiles[b] = 999; // not the 200-byte file that was planned

        final outcomes = await runDelete(m, fs, TestControl(), verifySizes: true);

        expect(outcomes, [TransferItemOutcome.failed]);
        expect(entryOf(m, 'b.jpg').failure, TransferFailureReason.sourceChanged);
        expect(fs.srcFiles[b], 999);
        expect(fs.srcFiles.containsKey(a), isFalse);
      });

      test('a file that is no longer listed counts as done', () async {
        final fs = tree();
        final m = await planDelete(fs);
        fs.srcFiles.remove(b);

        final outcomes = await runDelete(m, fs, TestControl(), verifySizes: true);

        expect(outcomes, [TransferItemOutcome.completed]);
      });

      test('an unreadable folder is not guessed at', () async {
        final fs = tree();
        final m = await planDelete(fs);
        fs.unreadableDirs.add('/Photos/trip');

        await runDelete(m, fs, TestControl(), verifySizes: true);

        // c.jpg sits in a folder that cannot be listed now: left alone.
        expect(fs.srcFiles.containsKey(c), isTrue);
        expect(entryOf(m, 'trip/c.jpg').failure, TransferFailureReason.deleteFailed);
      });
    });

    test('a folder removed earlier is not removed again on retry', () async {
      final fs = tree();
      final m = await planDelete(fs);
      await runDelete(m, fs, TestControl());

      fs.srcDirs.add('/Photos'); // the person made a new folder of that name
      m.prepareForRetry();
      final outcomes = await runDelete(m, fs, TestControl(), verifySizes: true);

      expect(outcomes, [TransferItemOutcome.completed]);
      expect(fs.srcDirs, contains('/Photos'));
    });
  });

  group('delete manifest records', () {
    test('survive a snapshot round trip as deletes', () async {
      final fs = tree();
      final m = await planDelete(fs);

      final json = m.toSnapshotJson();
      expect(json['v'], TransferManifest.deleteFormatVersion);
      final back = TransferManifest.fromSnapshotJson(json);

      expect(back.isDelete, isTrue);
      expect(back.item(0).entryCount, m.item(0).entryCount);
    });

    test('copy records are written as before and load as copies', () {
      final m = newManifest([fileItem()]);
      final json = m.toSnapshotJson();

      expect(json['v'], TransferManifest.formatVersion);
      expect(json.containsKey('kd'), isFalse);
      expect(TransferManifest.fromSnapshotJson(json).isDelete, isFalse);
    });

    test('a record of an unknown kind loads as a copy', () {
      final json = Map<String, Object?>.of(newManifest([fileItem()]).toSnapshotJson())
        ..['v'] = TransferManifest.deleteFormatVersion
        ..['kd'] = 77;

      expect(TransferManifest.fromSnapshotJson(json).isDelete, isFalse);
    });

    test('a version this code does not know is refused', () {
      final json = Map<String, Object?>.of(newManifest([fileItem()]).toSnapshotJson())
        ..['v'] = 99;

      expect(
        () => TransferManifest.fromSnapshotJson(json),
        throwsFormatException,
      );
    });
  });
}
