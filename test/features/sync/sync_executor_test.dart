import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/sync/data/ledger/sync_ledger_repository.dart';
import 'package:vaultexplorer/features/sync/domain/executor/sync_executor.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_plan.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_rule.dart';
import 'package:vaultexplorer/features/sync/domain/sync_cancellation.dart';
import 'package:vaultexplorer/features/sync/domain/sync_rule_runner.dart';

import 'fake_sync_endpoint.dart';

final _at = DateTime(2026, 9, 19, 20, 15, 0);
const _conflictName = 'readme (Vault Conflict 2026-09-19-201500).txt';

SyncRule rule({
  SyncDirection direction = SyncDirection.twoWay,
  ConflictStrategy strategy = ConflictStrategy.renameConflict,
  bool deleteOrphans = false,
  List<String> includePatterns = const [],
  List<String>? ignorePatterns,
  bool deleteSourceAfterImport = false,
}) => SyncRule(
  id: 'r',
  vaultInternalPath: 'Notes',
  targetEndpointUri: '/storage/Documents',
  direction: direction,
  conflictStrategy: strategy,
  deleteOrphans: deleteOrphans,
  includePatterns: includePatterns,
  ignorePatterns: ignorePatterns ?? SyncRule.defaultIgnorePatterns,
  deleteSourceAfterImport: deleteSourceAfterImport,
);

class Harness {
  final clock = FakeClock();
  late final FakeSyncEndpoint vault = FakeSyncEndpoint('vault', clock, encrypted: true);

  /// Like an SAF tree: can't restore a source's modified time on write.
  late final FakeSyncEndpoint target = FakeSyncEndpoint(
    'target',
    clock,
    supportsSetModified: false,
  );
  final ledger = InMemorySyncLedger();
  DateTime now = _at;
  late final SyncExecutor executor = SyncExecutor(now: () => now);
  late final SyncRuleRunner runner = SyncRuleRunner(executor: executor);

  Future<SyncRunReport> run(SyncRule r, {SyncCancellationToken? token}) =>
      runner.run(
        rule: r,
        vault: vault,
        target: target,
        ledger: ledger,
        token: token ?? SyncCancellationToken(),
        now: _at,
      );

  bool get noTempFiles => [
    ...vault.files.keys,
    ...target.files.keys,
  ].every((p) => !p.endsWith('.vexp_tmp') && !p.endsWith('.vexp_old'));
}

void main() {
  group('Test 1: clean 3-way sync', () {
    test('a new host file lands in the vault and in the ledger; a rerun is a no-op', () async {
      final h = Harness();
      h.target.put('note.txt', 'hello');

      final first = await h.run(rule());
      expect(first.copied, 1);
      expect(first.failed, 0);
      expect(h.vault.read('note.txt'), 'hello');
      expect(h.ledger.baselineFor('r').keys, ['note.txt']);
      expect(h.noTempFiles, isTrue);

      final hashCalls = h.vault.hashCalls.length + h.target.hashCalls.length;
      final second = await h.run(rule());
      expect(second.copied + second.deleted + second.adopted + second.conflictsKeptBoth, 0);
      expect(
        h.vault.hashCalls.length + h.target.hashCalls.length,
        hashCalls,
        reason: 'an unchanged tree must not cost any hashing',
      );
    });

    test('a host deletion is propagated to the vault and the ledger row removed', () async {
      final h = Harness();
      h.target.put('note.txt', 'hello');
      await h.run(rule(deleteOrphans: true));

      h.target.files.remove('note.txt');
      final report = await h.run(rule(deleteOrphans: true));

      expect(report.deleted, 1);
      expect(h.vault.has('note.txt'), isFalse);
      expect(h.ledger.baselineFor('r'), isEmpty);
    });

    test('with deleteOrphans off the vault copy survives a host deletion', () async {
      final h = Harness();
      h.target.put('note.txt', 'hello');
      await h.run(rule());

      h.target.files.remove('note.txt');
      final report = await h.run(rule());

      expect(report.deleted, 0);
      expect(h.vault.read('note.txt'), 'hello');
    });

    test('edits flow in the direction they were made', () async {
      final h = Harness();
      h.vault.put('a.txt', 'one');
      h.target.put('b.txt', 'two');
      await h.run(rule());
      expect(h.target.read('a.txt'), 'one');
      expect(h.vault.read('b.txt'), 'two');

      h.vault.put('a.txt', 'one, edited in the vault');
      h.target.put('b.txt', 'two, edited on the host');
      final report = await h.run(rule());

      expect(report.copied, 2);
      expect(h.target.read('a.txt'), 'one, edited in the vault');
      expect(h.vault.read('b.txt'), 'two, edited on the host');
      expect(h.noTempFiles, isTrue);
    });
  });

  group('Test 2: conflict handling', () {
    Future<Harness> conflicted() async {
      final h = Harness();
      h.vault.put('readme.txt', 'v0');
      h.target.put('readme.txt', 'v0');
      await h.run(rule()); // adopted as identical
      h.vault.put('readme.txt', 'vault edit');
      h.target.put('readme.txt', 'target edit!');
      return h;
    }

    test('renameConflict keeps both versions, on both sides, and loses nothing', () async {
      final h = await conflicted();
      final report = await h.run(rule());

      expect(report.conflictsKeptBoth, 1);
      expect(report.failed, 0);
      for (final side in [h.vault, h.target]) {
        expect(side.read('readme.txt'), 'target edit!', reason: 'the host version keeps the name');
        expect(side.read(_conflictName), 'vault edit', reason: 'the vault version is preserved');
      }
      expect(h.noTempFiles, isTrue);
    });

    test('and settles: the next run does nothing (no endless conflict copies)', () async {
      final h = await conflicted();
      await h.run(rule());
      final again = await h.run(rule());

      expect(again.copied + again.conflictsKeptBoth + again.deleted, 0);
      expect(h.vault.files.keys.toSet(), {'readme.txt', _conflictName});
      expect(h.target.files.keys.toSet(), {'readme.txt', _conflictName});
    });

    test('a failed conflict resolution puts the vault file back under its own name', () async {
      final h = await conflicted();
      h.vault.failCopyTo.add('readme.txt'); // writing the winner into the vault fails

      final report = await h.run(rule());

      expect(report.failed, 1);
      expect(h.vault.read('readme.txt'), 'vault edit');
      expect(h.vault.has(_conflictName), isFalse);
      expect(h.noTempFiles, isTrue);
    });

    test('vaultWins overwrites the host copy', () async {
      final h = await conflicted();
      await h.run(rule(strategy: ConflictStrategy.vaultWins));
      expect(h.target.read('readme.txt'), 'vault edit');
      expect(h.vault.read('readme.txt'), 'vault edit');
    });
  });

  group('Test 3: cancellation on lock', () {
    test('cancelling mid-transfer removes the partial temp file and touches nothing else', () async {
      final h = Harness();
      h.target.put('big.bin', 'x' * 100);
      h.target.put('small.txt', 's');
      final token = SyncCancellationToken();
      h.vault.duringCopy = (rel) async {
        if (rel == 'big.bin') token.cancel();
      };

      final report = await h.run(rule(), token: token);

      expect(report.cancelled, isTrue);
      expect(h.vault.files, isEmpty, reason: 'no partial file, and the run stopped');
      expect(h.ledger.baselineFor('r'), isEmpty);
    });

    test('work completed before the cancel is kept and recorded', () async {
      final h = Harness();
      h.target.put('a.txt', 'done');
      h.target.put('b.bin', 'y' * 100);
      final token = SyncCancellationToken();
      h.vault.duringCopy = (rel) async {
        if (rel == 'b.bin') token.cancel();
      };

      final report = await h.run(rule(), token: token);

      expect(report.cancelled, isTrue);
      expect(h.vault.read('a.txt'), 'done');
      expect(h.vault.has('b.bin'), isFalse);
      expect(h.noTempFiles, isTrue);
      expect(h.ledger.baselineFor('r').keys, ['a.txt']);

      // A later run finishes the job.
      final resumed = await h.run(rule());
      expect(resumed.copied, 1);
      expect(h.vault.read('b.bin'), 'y' * 100);
    });

    test('a token cancelled before the run starts does no work', () async {
      final h = Harness();
      h.target.put('a.txt', 'x');
      final token = SyncCancellationToken()..cancel();

      final report = await h.run(rule(), token: token);

      expect(report.cancelled, isTrue);
      expect(h.vault.files, isEmpty);
    });

    test('token: every bound callback runs once; late binders run at once; unbind works', () {
      final token = SyncCancellationToken();
      var a = 0, b = 0, c = 0;
      final onA = () => a++; // a variable: bind and unbind see the same object
      token
        ..bindOnCancel(onA)
        ..bindOnCancel(() => b++);
      token.unbind(onA);
      token.cancel();
      token.cancel();
      token.bindOnCancel(() => c++);

      expect((a, b, c), (0, 1, 1));
      expect(token.isCancelled, isTrue);
    });
  });

  group('Test 4: no bouncing (re-entrancy)', () {
    test('a copy to storage that stamps its own mtime is not seen as a change', () async {
      final h = Harness();
      h.vault.put('a.txt', 'from the vault');

      await h.run(rule());
      expect(h.target.read('a.txt'), 'from the vault');
      expect(
        h.target.files['a.txt']!.mtime,
        isNot(h.vault.files['a.txt']!.mtime),
        reason: 'precondition: the target really did stamp a different mtime',
      );

      final second = await h.run(rule());
      final third = await h.run(rule());
      expect(second.copied + third.copied, 0);
    });

    test('the engine reports its own writes as in-flight / recently written for watchers', () async {
      final h = Harness();
      h.target.put('a.txt', 'x');

      final seenDuringCopy = <bool>[];
      h.vault.duringCopy = (rel) async {
        seenDuringCopy.add(h.executor.isInFlight(SyncSide.vault, rel));
      };
      await h.run(rule());

      expect(seenDuringCopy, [true]);
      expect(h.executor.inFlightPaths, isEmpty);
      expect(h.executor.wasRecentlyWritten(SyncSide.vault, 'a.txt'), isTrue);
      expect(h.executor.wasRecentlyWritten(SyncSide.target, 'a.txt'), isFalse);

      h.now = _at.add(const Duration(seconds: 30));
      expect(h.executor.wasRecentlyWritten(SyncSide.vault, 'a.txt'), isFalse);
    });
  });

  group('atomic replace', () {
    Future<Harness> synced() async {
      final h = Harness();
      h.vault.put('a.txt', 'one');
      h.target.put('a.txt', 'one');
      await h.run(rule());
      return h;
    }

    test('replacing an existing file never relies on rename-over-existing', () async {
      final h = await synced();
      h.target.put('a.txt', 'a much longer replacement');

      final report = await h.run(rule());

      expect(report.copied, 1);
      expect(h.vault.read('a.txt'), 'a much longer replacement');
      expect(h.noTempFiles, isTrue);
    });

    test('if the final swap fails, the old file is put back and no temp files remain', () async {
      final h = await synced();
      h.target.put('a.txt', 'a much longer replacement');
      h.vault.failRenameTo.add('a.txt');

      final report = await h.run(rule());

      expect(report.failed, 1);
      expect(h.vault.read('a.txt'), 'one');
      expect(h.vault.files.keys.toSet(), {'a.txt'});

      // Next run (the storage hiccup is gone) succeeds.
      final retry = await h.run(rule());
      expect(retry.failed, 0);
      expect(h.vault.read('a.txt'), 'a much longer replacement');
    });

    test('one failing file does not stop the others', () async {
      final h = Harness();
      h.target.put('a.txt', 'a');
      h.target.put('b.txt', 'b');
      h.target.put('c.txt', 'c');
      h.vault.failCopyTo.add('b.txt');

      final report = await h.run(rule());

      expect(report.copied, 2);
      expect(report.failed, 1);
      expect(h.vault.has('b.txt'), isFalse);
      expect(h.noTempFiles, isTrue);
      expect(report.completedCleanly, isFalse);
    });
  });

  group('recovery after an interrupted run', () {
    test('a file caught mid-swap is restored, not read as deleted and propagated', () async {
      final h = Harness();
      h.vault.put('a.txt', 'one');
      h.target.put('a.txt', 'one');
      await h.run(rule(deleteOrphans: true));

      // The process died after "a.txt -> a.txt.vexp_old" and while the new
      // copy sat complete in "a.txt.vexp_tmp".
      h.vault.files['a.txt.vexp_old'] = h.vault.files.remove('a.txt')!;
      h.vault.put('a.txt.vexp_tmp', 'two');

      final report = await h.run(rule(deleteOrphans: true));

      expect(h.vault.read('a.txt'), 'one', reason: 'old version restored');
      expect(h.target.read('a.txt'), 'one', reason: 'must NOT have been deleted');
      expect(report.deleted, 0);
      expect(h.noTempFiles, isTrue);
    });

    test('a stray temp file (the swap had not started yet) is removed', () async {
      final h = Harness();
      h.vault.put('a.txt', 'one');
      h.target.put('a.txt', 'one');
      await h.run(rule());
      h.target.put('a.txt.vexp_tmp', 'partial');

      await h.run(rule());

      expect(h.target.has('a.txt.vexp_tmp'), isFalse);
      expect(h.target.read('a.txt'), 'one');
    });
  });

  group('rule options', () {
    test('one-way vault -> target never writes to the vault', () async {
      final h = Harness();
      h.vault.put('from-vault.txt', 'v');
      h.target.put('only-on-host.txt', 't');

      final report = await h.run(rule(direction: SyncDirection.vaultToTarget));

      expect(h.target.read('from-vault.txt'), 'v');
      expect(h.vault.has('only-on-host.txt'), isFalse);
      expect(report.skipped, 1);
    });

    test('ignore patterns keep scratch files and media-store trash out of the vault', () async {
      final h = Harness();
      h.target.put('keep.txt', 'k');
      h.target.put('scratch.tmp', 's');
      h.target.put('.trashed-1700000000-photo.jpg', 'p');
      h.target.put('.vaultexplorer/sync_ledger.json', 'not ours to copy');

      await h.run(rule());

      expect(h.vault.files.keys.toSet(), {'keep.txt'});
    });

    test('a host listing that fails (unreadable folder) never deletes vault files', () async {
      final h = Harness();
      h.vault.put('photos/a.jpg', 'a');
      h.target.put('photos/a.jpg', 'a');
      await h.run(rule(deleteOrphans: true));

      h.target.unreadable.add('photos'); // e.g. the SAF grant was revoked
      final report = await h.run(rule(deleteOrphans: true));

      expect(h.vault.read('photos/a.jpg'), 'a');
      expect(report.deleted, 0);
      expect(report.incompleteScan, isTrue);
      expect(report.completedCleanly, isFalse);
    });
  });

  group('Directory synchronization & folder renaming', () {
    test('empty folders created in Vault are synchronized to Target', () async {
      final h = Harness();
      h.vault.mkdir('EmptyFolder');
      h.vault.mkdir('Nested/SubEmpty');

      final r = rule(direction: SyncDirection.vaultToTarget, deleteOrphans: true);
      final report = await h.run(r);

      expect(report.failed, 0);
      expect(h.target.hasDir('EmptyFolder'), isTrue);
      expect(h.target.hasDir('Nested/SubEmpty'), isTrue);
      expect(h.target.hasDir('Nested'), isTrue);
    });

    test('empty folders deleted from Vault are removed from Target with deleteOrphans enabled', () async {
      final h = Harness();
      h.vault.mkdir('EmptyFolder');
      final r = rule(direction: SyncDirection.vaultToTarget, deleteOrphans: true);
      await h.run(r);
      expect(h.target.hasDir('EmptyFolder'), isTrue);

      // Now delete from vault
      h.vault.explicitDirs.remove('EmptyFolder');
      final report = await h.run(r);

      expect(report.failed, 0);
      expect(report.deleted, 1);
      expect(h.target.hasDir('EmptyFolder'), isFalse);
    });

    test('empty folders deleted from Vault survive on Target with deleteOrphans disabled', () async {
      final h = Harness();
      h.vault.mkdir('EmptyFolder');
      final r = rule(direction: SyncDirection.vaultToTarget, deleteOrphans: false);
      await h.run(r);
      expect(h.target.hasDir('EmptyFolder'), isTrue);

      h.vault.explicitDirs.remove('EmptyFolder');
      final report = await h.run(r);

      expect(report.deleted, 0);
      expect(h.target.hasDir('EmptyFolder'), isTrue);
    });

    test('renaming a folder 3 times updates target without leaving duplicate folders', () async {
      final h = Harness();
      h.vault.put('MyFolder/file.txt', 'hello');

      final r = rule(
        direction: SyncDirection.vaultToTarget,
        strategy: ConflictStrategy.vaultWins,
        deleteOrphans: true,
      );

      // Initial sync
      await h.run(r);
      expect(h.target.read('MyFolder/file.txt'), 'hello');
      expect(h.target.hasDir('MyFolder'), isTrue);

      // Rename 1: MyFolder -> MyFolder 1
      await h.vault.rename('MyFolder', 'MyFolder 1');
      await h.run(r);
      expect(h.target.read('MyFolder 1/file.txt'), 'hello');
      expect(h.target.hasDir('MyFolder 1'), isTrue);
      expect(h.target.hasDir('MyFolder'), isFalse, reason: 'old folder must be removed');
      expect(h.target.has('MyFolder/file.txt'), isFalse);

      // Rename 2: MyFolder 1 -> MyFolder 2
      await h.vault.rename('MyFolder 1', 'MyFolder 2');
      await h.run(r);
      expect(h.target.read('MyFolder 2/file.txt'), 'hello');
      expect(h.target.hasDir('MyFolder 2'), isTrue);
      expect(h.target.hasDir('MyFolder 1'), isFalse, reason: 'old folder 1 must be removed');
      expect(h.target.hasDir('MyFolder'), isFalse);

      // Rename 3: MyFolder 2 -> MyFolder 3
      await h.vault.rename('MyFolder 2', 'MyFolder 3');
      await h.run(r);
      expect(h.target.read('MyFolder 3/file.txt'), 'hello');
      expect(h.target.hasDir('MyFolder 3'), isTrue);
      expect(h.target.hasDir('MyFolder 2'), isFalse, reason: 'old folder 2 must be removed');
      expect(h.target.hasDir('MyFolder 1'), isFalse);
      expect(h.target.hasDir('MyFolder'), isFalse);

      // After 3 renames, target contains ONLY MyFolder 3 and its file -- no duplicate copies!
      expect(h.target.explicitDirs.where((d) => d.startsWith('MyFolder')).toList(), ['MyFolder 3']);
    });

    test('renaming a folder with >= 10 files proceeds without mass-delete guard blocking it', () async {
      final h = Harness();
      for (var i = 1; i <= 15; i++) {
        h.vault.put('BigFolder/file$i.txt', 'content $i');
      }

      final r = rule(
        direction: SyncDirection.vaultToTarget,
        strategy: ConflictStrategy.vaultWins,
        deleteOrphans: true,
      );

      // Initial sync of 15 files + 1 directory
      final initial = await h.run(r);
      expect(initial.copied, 16);
      expect(h.target.hasDir('BigFolder'), isTrue);

      // Rename folder
      await h.vault.rename('BigFolder', 'RenamedBigFolder');
      final renameReport = await h.run(r);

      expect(renameReport.deletionsBlocked, isFalse, reason: 'renames must not be blocked by mass delete guard');
      expect(renameReport.copied, 1, reason: 'the folder rename is handled as one move');
      expect(renameReport.deleted, 0, reason: 'a rename is not propagated as deletions');
      expect(h.target.hasDir('BigFolder'), isFalse);
      expect(h.target.hasDir('RenamedBigFolder'), isTrue);
      for (var i = 1; i <= 15; i++) {
        expect(h.target.read('RenamedBigFolder/file$i.txt'), 'content $i');
        expect(h.target.has('BigFolder/file$i.txt'), isFalse);
      }
    });

    test('two-way folder rename propagates when copy deletions are disabled', () async {
      final h = Harness();
      h.vault.put('BeforeRename/file.txt', 'content');

      final r = rule(direction: SyncDirection.twoWay, deleteOrphans: false);
      await h.run(r);
      await h.vault.rename('BeforeRename', 'AfterRename');

      final report = await h.run(r);

      expect(report.failed, 0);
      expect(report.deletionsBlocked, isFalse);
      expect(report.deleted, 0);
      expect(h.vault.hasDir('AfterRename'), isTrue);
      expect(h.target.hasDir('AfterRename'), isTrue);
      expect(h.target.hasDir('BeforeRename'), isFalse);
      expect(h.target.read('AfterRename/file.txt'), 'content');
      expect(h.ledger.baselineFor('r').keys, contains('AfterRename/file.txt'));
      expect(h.ledger.baselineFor('r').keys, isNot(contains('BeforeRename/file.txt')));
    });

    test('two-way sync creates and propagates empty folders symmetrically', () async {
      final h = Harness();
      h.vault.mkdir('FromVault');
      h.target.mkdir('FromTarget');

      final r = rule(direction: SyncDirection.twoWay, deleteOrphans: true);
      final first = await h.run(r);

      expect(first.failed, 0);
      expect(h.target.hasDir('FromVault'), isTrue);
      expect(h.vault.hasDir('FromTarget'), isTrue);

      // Delete FromVault from vault side
      h.vault.explicitDirs.remove('FromVault');
      final second = await h.run(r);

      expect(second.deleted, 1);
      expect(h.target.hasDir('FromVault'), isFalse);
      expect(h.vault.hasDir('FromVault'), isFalse);
      expect(h.target.hasDir('FromTarget'), isTrue);
      expect(h.vault.hasDir('FromTarget'), isTrue);
    });
  });
  group('include filter', () {
    test('only matching files are copied, in both directions, and no empty folder tree is mirrored', () async {
      final h = Harness();
      h.target.put('a.pdf', 'pdf-a');
      h.target.put('b.txt', 'text-b');
      h.target.put('docs/c.pdf', 'pdf-c');
      h.target.put('docs/d.txt', 'text-d');
      h.target.put('secret-folder/e.txt', 'text-e');
      h.vault.put('from-vault.pdf', 'pdf-v');
      h.vault.put('from-vault.txt', 'text-v');

      final report = await h.run(rule(includePatterns: const ['*.pdf']));

      expect(report.failed, 0);
      expect(h.vault.read('a.pdf'), 'pdf-a');
      expect(h.vault.read('docs/c.pdf'), 'pdf-c');
      expect(h.target.read('from-vault.pdf'), 'pdf-v');
      expect(h.vault.has('b.txt'), isFalse);
      expect(h.vault.has('docs/d.txt'), isFalse);
      expect(h.vault.has('secret-folder/e.txt'), isFalse);
      expect(h.target.has('from-vault.txt'), isFalse);
      expect(
        h.vault.hasDir('secret-folder'),
        isFalse,
        reason: 'a folder with no matching file must not be mirrored (its name would leak)',
      );
      // A folder that holds a matching file is mirrored and tracked as a dir
      // row; 'secret-folder' has none, so it is not.
      expect(
        h.ledger.baselineFor('r').keys.toSet(),
        {'a.pdf', 'docs', 'docs/c.pdf', 'from-vault.pdf'},
      );
    });

    test('an empty include list still syncs everything', () async {
      final h = Harness();
      h.target.put('a.pdf', 'pdf-a');
      h.target.put('b.txt', 'text-b');
      await h.run(rule());
      expect(h.vault.has('a.pdf'), isTrue);
      expect(h.vault.has('b.txt'), isTrue);
    });

    test('skip patterns still win over the include list', () async {
      final h = Harness();
      h.target.put('final.pdf', 'f');
      h.target.put('draft-1.pdf', 'd');
      await h.run(rule(includePatterns: const ['*.pdf'], ignorePatterns: const ['draft*']));
      expect(h.vault.has('final.pdf'), isTrue);
      expect(h.vault.has('draft-1.pdf'), isFalse);
    });

    test('deleting the last matching file never deletes a non-matching file in the same folder', () async {
      final h = Harness();
      h.target.put('docs/c.pdf', 'pdf-c');
      final r = rule(includePatterns: const ['*.pdf'], deleteOrphans: true);
      await h.run(r);
      expect(h.vault.read('docs/c.pdf'), 'pdf-c');

      // The user's own, non-synced file lives next to the synced one.
      h.target.put('docs/notes.txt', 'mine');
      h.vault.put('docs/vault-only.txt', 'also mine');

      h.vault.files.remove('docs/c.pdf');
      final report = await h.run(r);

      expect(report.failed, 0);
      expect(h.target.has('docs/c.pdf'), isFalse, reason: 'the deletion itself is propagated');
      expect(h.target.read('docs/notes.txt'), 'mine');
      expect(h.vault.read('docs/vault-only.txt'), 'also mine');
    });

    test('a folder that really is empty is still removed once its last matching file is gone', () async {
      final h = Harness();
      h.target.mkdir('docs');
      h.target.put('docs/c.pdf', 'pdf-c');
      final r = rule(includePatterns: const ['*.pdf'], deleteOrphans: true);
      await h.run(r);

      h.vault.files.remove('docs/c.pdf');
      h.vault.explicitDirs.remove('docs');
      final report = await h.run(r);

      expect(report.failed, 0);
      expect(h.target.has('docs/c.pdf'), isFalse);
      expect(h.target.hasDir('docs'), isFalse);
    });

    test('narrowing the filter later forgets the excluded files without deleting anything', () async {
      final h = Harness();
      h.target.put('a.pdf', 'pdf-a');
      h.target.put('b.txt', 'text-b');
      await h.run(rule(deleteOrphans: true));
      expect(h.ledger.baselineFor('r').keys.toSet(), {'a.pdf', 'b.txt'});

      final report = await h.run(rule(includePatterns: const ['*.pdf'], deleteOrphans: true));

      expect(report.failed, 0);
      expect(report.deleted, 0);
      expect(h.vault.read('b.txt'), 'text-b');
      expect(h.target.read('b.txt'), 'text-b');
      expect(h.ledger.baselineFor('r').keys.toSet(), {'a.pdf'});
    });

    test('widening the filter later picks up the newly matching files', () async {
      final h = Harness();
      h.target.put('a.pdf', 'pdf-a');
      h.target.put('b.txt', 'text-b');
      await h.run(rule(includePatterns: const ['*.pdf']));
      expect(h.vault.has('b.txt'), isFalse);

      await h.run(rule(includePatterns: const ['*.pdf', '*.txt']));
      expect(h.vault.read('b.txt'), 'text-b');
    });
  });

  group('move mode (delete the source after copying)', () {
    test('vault to folder: files are copied out and removed from the vault', () async {
      final h = Harness();
      h.vault.put('a.txt', 'A');
      h.vault.put('sub/b.txt', 'B');

      final report = await h.run(
        rule(direction: SyncDirection.vaultToTarget, deleteSourceAfterImport: true),
      );

      expect(report.failed, 0);
      expect(h.target.read('a.txt'), 'A');
      expect(h.target.read('sub/b.txt'), 'B');
      expect(h.vault.has('a.txt'), isFalse);
      expect(h.vault.has('sub/b.txt'), isFalse);
    });

    test('folder to vault: files are imported and removed from the folder', () async {
      final h = Harness();
      h.target.put('a.txt', 'A');
      h.target.put('sub/b.txt', 'B');

      final report = await h.run(
        rule(direction: SyncDirection.targetToVault, deleteSourceAfterImport: true),
      );

      expect(report.failed, 0);
      expect(h.vault.read('a.txt'), 'A');
      expect(h.vault.read('sub/b.txt'), 'B');
      expect(h.target.has('a.txt'), isFalse);
      expect(h.target.has('sub/b.txt'), isFalse);
    });

    for (final direction in [SyncDirection.vaultToTarget, SyncDirection.targetToVault]) {
      test('${direction.name}: a moved file is never deleted from its destination on the next run, even with Copy deletions on', () async {
        final h = Harness();
        final fromVault = direction == SyncDirection.vaultToTarget;
        final source = fromVault ? h.vault : h.target;
        final dest = fromVault ? h.target : h.vault;
        // Two files: under the engine's "side looks unexpectedly empty"
        // threshold, so nothing else would stop a wrongful deletion.
        source.put('a.txt', 'A');
        source.put('b.txt', 'B');
        // The risky combination: both switches on (an older saved rule).
        final r = rule(
          direction: direction,
          deleteOrphans: true,
          deleteSourceAfterImport: true,
        );

        await h.run(r);
        expect(source.has('a.txt'), isFalse);
        expect(dest.read('a.txt'), 'A');

        final second = await h.run(r);

        expect(second.failed, 0);
        expect(second.deleted, 0);
        expect(dest.read('a.txt'), 'A');
        expect(dest.read('b.txt'), 'B');
      });
    }

    test('a failed copy leaves the vault source untouched', () async {
      final h = Harness();
      h.vault.put('a.txt', 'A');
      h.vault.put('b.txt', 'B');
      h.target.failCopyTo.add('a.txt');

      final report = await h.run(
        rule(direction: SyncDirection.vaultToTarget, deleteSourceAfterImport: true),
      );

      expect(report.failed, greaterThan(0));
      expect(h.target.has('a.txt'), isFalse);
      expect(h.vault.read('a.txt'), 'A', reason: 'never delete a source whose copy is not verified');
      expect(h.target.read('b.txt'), 'B');
      expect(h.vault.has('b.txt'), isFalse);
    });

    test('a two-way rule ignores the flag and deletes nothing', () async {
      final h = Harness();
      h.vault.put('from-vault.txt', 'V');
      h.target.put('from-target.txt', 'T');

      final report = await h.run(
        rule(direction: SyncDirection.twoWay, deleteSourceAfterImport: true),
      );

      expect(report.failed, 0);
      expect(report.deleted, 0);
      expect(h.vault.read('from-vault.txt'), 'V');
      expect(h.vault.read('from-target.txt'), 'T');
      expect(h.target.read('from-vault.txt'), 'V');
      expect(h.target.read('from-target.txt'), 'T');
    });

    test('with an include filter only the matching vault files are moved out', () async {
      final h = Harness();
      h.vault.put('a.pdf', 'pdf');
      h.vault.put('b.txt', 'text');

      await h.run(
        rule(
          direction: SyncDirection.vaultToTarget,
          deleteSourceAfterImport: true,
          includePatterns: const ['*.pdf'],
        ),
      );

      expect(h.target.read('a.pdf'), 'pdf');
      expect(h.vault.has('a.pdf'), isFalse);
      expect(h.vault.read('b.txt'), 'text', reason: 'not matched by the filter, so never touched');
      expect(h.target.has('b.txt'), isFalse);
    });
  });
}
