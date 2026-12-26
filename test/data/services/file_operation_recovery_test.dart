// Transfer reporting and recovery at the service level: the per-file manifest
// of a real (local) copy or move, and what the app shows after it was closed
// in the middle of a transfer that involved a vault.
//
// The transfer logic itself (resuming, retrying, lock checkpoints, journal
// encryption) is covered without Flutter in test/data/transfer/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/api/vault_engine_channel.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

import '../transfer/transfer_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = AppLocalizationsEn();

  Future<void> finished(FileOperation op) async {
    while (op.status == FileOperationStatus.running ||
        op.status == FileOperationStatus.pending) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  group('a local copy or move is recorded file by file', () {
    late Directory tempDir;
    late Directory srcDir;
    late Directory destDir;
    late ProviderContainer providers;
    late MountedContainer srcContainer;
    late MountedContainer destContainer;

    void write(String relative, String content) {
      File(p.join(srcDir.path, relative))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('ve_transfer_report_');
      srcDir = Directory(p.join(tempDir.path, 'source'))..createSync();
      destDir = Directory(p.join(tempDir.path, 'dest'))..createSync();
      providers = ProviderContainer();
      srcContainer = buildLocalStorageContainer(
        rootPath: srcDir.path,
        displayName: 'Local Source',
      );
      destContainer = buildLocalStorageContainer(
        rootPath: destDir.path,
        displayName: 'Local Dest',
      );
      write(p.join('Photos', 'a.txt'), 'aaa');
      write(p.join('Photos', 'sub', 'b.txt'), 'bbbb');
      write(p.join('Photos', 'c.txt'), 'c');
    });

    tearDown(() {
      providers.dispose();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });

    FileOperation transfer({required bool isCut}) => providers
        .read(fileOperationServiceProvider)
        .enqueueLocalTransfer(
          isCut: isCut,
          source: srcContainer,
          dest: destContainer,
          destDirPath: '',
          items: const [ClipboardItem(path: 'Photos', isDir: true)],
          l10n: l10n,
        );

    test('every file inside the folder has its own completed state', () async {
      final op = transfer(isCut: false);
      await finished(op);

      expect(op.status, FileOperationStatus.completed);
      final manifest = op.manifest!;
      expect(manifest.totalFiles, 3);
      expect(manifest.completedFiles, 3);
      expect(manifest.failedFiles, 0);
      expect(manifest.pendingFiles, 0);
      expect(manifest.completedBytes, 8);

      final files = manifest.item(0).entries.where((e) => e.isFile);
      expect(files.map((e) => e.relPath).toSet(), {
        'a.txt',
        'c.txt',
        'sub/b.txt',
      });
      expect(
        files.every((e) => e.state == TransferEntryState.completed),
        isTrue,
      );
      expect(
        File(p.join(destDir.path, 'Photos', 'sub', 'b.txt')).readAsStringSync(),
        'bbbb',
      );
      // Nothing left to do, so there is nothing to resume.
      expect(op.canResume, isFalse);
    });

    test('a copy leaves the originals where they were', () async {
      final op = transfer(isCut: false);
      await finished(op);

      expect(op.status, FileOperationStatus.completed);
      expect(File(p.join(srcDir.path, 'Photos', 'a.txt')).existsSync(), isTrue);
      expect(
        File(p.join(srcDir.path, 'Photos', 'sub', 'b.txt')).existsSync(),
        isTrue,
      );
    });

    test('a move takes the originals away only after the copy is whole', () async {
      final op = transfer(isCut: true);
      await finished(op);

      expect(op.status, FileOperationStatus.completed);
      final manifest = op.manifest!;
      expect(manifest.totalFiles, 3);
      expect(manifest.completedFiles, 3);
      for (final rel in ['a.txt', 'c.txt', p.join('sub', 'b.txt')]) {
        expect(
          File(p.join(destDir.path, 'Photos', rel)).existsSync(),
          isTrue,
          reason: '$rel must be at the destination',
        );
      }
      expect(Directory(p.join(srcDir.path, 'Photos')).existsSync(), isFalse);
    });

    test('a local transfer is not written to the recovery journal', () async {
      final op = transfer(isCut: false);
      await finished(op);

      // Local to local involves no vault: nothing sensitive to recover, and
      // nothing is persisted for it.
      expect(op.manifest!.involvesVault, isFalse);
      expect(op.manifest!.trackChanges, isFalse);
    });
  });

  group('after the app was closed in the middle of a transfer', () {
    late Directory journalDir;
    late TransferJournalStore store;
    late FileOperationService service;

    MountedContainer vault(String uri, int volId) => MountedContainer(
      uri: uri,
      displayName: uri == 'content://vault/a' ? 'Vault A' : 'Other',
      volId: volId,
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 100000000,
      freeSpace: 50000000,
    );

    /// A move from Vault A to the phone: one file done, one half-written,
    /// one not started. [killedWhileRunning] leaves the phase as it is when
    /// the process dies; otherwise it was stopped at a lock.
    Future<TransferManifest> savedTransfer({
      bool killedWhileRunning = false,
    }) async {
      final fs = FakeBackend()
        ..addSourceTree('/Photos', {
          'a.jpg': 100,
          'b.jpg': 200,
          'trip/c.jpg': 300,
        });
      final item = folderItem(move: true);
      final m = newManifest(
        [item],
        move: true,
        source: vaultA,
        destination: phone,
      );
      await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
      m.setPhase(TransferPhase.running);
      final entries = m.item(0).entries;
      final a = entries.firstWhere((e) => e.relPath == 'a.jpg');
      final b = entries.firstWhere((e) => e.relPath == 'b.jpg');
      m.beginEntry(m.item(0), a);
      m.completeEntry(m.item(0), a, bytes: 100);
      if (killedWhileRunning) {
        m.beginEntry(m.item(0), b);
      } else {
        m.setPhase(TransferPhase.stopped, stopReason: TransferStopReason.lock);
      }
      expect(await store.writeSnapshot(m.id, m.toSnapshotJson()), isTrue);
      return m;
    }

    setUp(() {
      journalDir = Directory.systemTemp.createTempSync('ve_recovery_');
      store = TransferJournalStore(directory: journalDir, cipher: XorCipher());
      final events = VaultEngineEvents()..registerHandler(kVaultEngineChannel);
      service = FileOperationService.withEngineApis(
        engineEvents: events,
        fileIoApi: VaultFileIoApi(const MethodChannel('test/recovery')),
        lifecycleApi: VaultLifecycleApi(kVaultEngineChannel, events),
        journalStoreOpener: () async => store,
      );
    });

    tearDown(() {
      try {
        journalDir.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('the unfinished transfer is listed, with what was done', () async {
      await savedTransfer();
      await service.restoreInterrupted(l10n);

      final op = service.operations.single;
      expect(op.status, FileOperationStatus.interrupted);
      expect(op.isRestored, isTrue);
      expect(op.isRunning, isFalse);
      expect(op.canResume, isTrue);
      expect(op.manifest!.completedFiles, 1);
      expect(op.manifest!.pendingFiles, 2);
      expect(op.manifest!.stopReason, TransferStopReason.lock);
      expect(op.stopReasonText, l10n.transferStopLock);
      expect(op.sourceUri, 'content://vault/a');
    });

    test('a transfer cut off mid-file is marked as ended with the app', () async {
      await savedTransfer(killedWhileRunning: true);
      await service.restoreInterrupted(l10n);

      final op = service.operations.single;
      expect(op.manifest!.stopReason, TransferStopReason.processEnded);
      expect(op.stopReasonText, l10n.transferStopProcessEnded);
      final b = op.manifest!.item(0).entries.firstWhere(
        (e) => e.relPath == 'b.jpg',
      );
      // Back to the start, and flagged so a half-written destination file is
      // removed before it is copied again.
      expect(b.state, TransferEntryState.pending);
      expect(b.destinationDirty, isTrue);
    });

    test('file names stay hidden while the vault is locked', () async {
      await savedTransfer();
      await service.restoreInterrupted(l10n);

      final op = service.operations.single;
      expect(op.namesHidden, isTrue);
      expect(op.lockedEndpointName, 'Vault A');
      expect(op.shortSummary.contains('Photos'), isFalse);
      expect(op.currentActivity, isEmpty);
    });

    test('a transfer that had in fact finished is not offered again', () async {
      final fs = FakeBackend()..addSourceTree('/Photos', {'a.jpg': 100});
      final item = folderItem(move: true);
      final m = newManifest(
        [item],
        move: true,
        source: vaultA,
        destination: phone,
      );
      await TransferPlanner(reader: fs, names: FakeNames()).planItem(m, item);
      for (final e in m.item(0).entries) {
        m.beginEntry(m.item(0), e);
        m.completeEntry(m.item(0), e, bytes: e.sizeBytes);
      }
      m.markSourceRemoved(m.item(0));
      m.setPhase(TransferPhase.finished);
      await store.writeSnapshot(m.id, m.toSnapshotJson());

      await service.restoreInterrupted(l10n);

      expect(service.operations, isEmpty);
      expect(await store.listIds(), isEmpty);
    });

    test('restoring twice does not list the transfer twice', () async {
      await savedTransfer();
      await service.restoreInterrupted(l10n);
      await service.restoreInterrupted(l10n);

      expect(service.operations, hasLength(1));
    });

    test('clearing finished transfers keeps one that can be resumed', () async {
      final m = await savedTransfer();
      await service.restoreInterrupted(l10n);

      service.clearFinished();

      expect(service.operations, hasLength(1));
      expect(await store.listIds(), [m.id]);
    });

    test('dismissing it is the person giving up: the journal goes too', () async {
      await savedTransfer();
      await service.restoreInterrupted(l10n);

      service.dismiss(service.operations.single.id);
      await pumpEventQueue();

      expect(service.operations, isEmpty);
      expect(await store.listIds(), isEmpty);
    });

    test('it only resumes on the vaults it was started on', () async {
      await savedTransfer();
      await service.restoreInterrupted(l10n);
      final op = service.operations.single;

      final stranger = vault('content://vault/other', 7);
      expect(service.resume(op, source: stranger, dest: stranger), isFalse);
      expect(op.status, FileOperationStatus.interrupted);
      expect(op.isRunning, isFalse);
    });
  });
}
