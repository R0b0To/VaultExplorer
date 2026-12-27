/// Runs copies, moves, deletes, imports, exports and archive jobs. The
/// operations it runs are [FileOperation]s (`data/models/file_operation.dart`).
/// The class is here; its private runners are split by job into
/// `file_operation/`.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_channel.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/filesystem/file_size.dart';
import 'package:vaultexplorer/core/filesystem/local_path_metadata.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/locking/transfer_lock_barrier.dart';
import 'package:vaultexplorer/core/models/archive_models.dart';
import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/transfer_lock_barrier_provider.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/listener_registry.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/data/services/transfer_journal_app.dart';
import 'package:vaultexplorer/data/transfer/archive_output_check.dart';
import 'package:vaultexplorer/data/transfer/local_transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_delete_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_import_recorder.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_persist_policy.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';
import 'package:vaultexplorer/data/transfer/transfer_size_probe.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

export 'package:vaultexplorer/data/models/file_operation.dart';

part 'file_operation/adapters.dart';
part 'file_operation/archive.dart';
part 'file_operation/delete.dart';
part 'file_operation/file_io.dart';
part 'file_operation/import_export.dart';
part 'file_operation/journal.dart';
part 'file_operation/local.dart';
part 'file_operation/progress.dart';
part 'file_operation/transfer.dart';
part 'file_operation_service.g.dart';

@Riverpod(keepAlive: true)
Raw<FileOperationService> fileOperationService(Ref ref) =>
    FileOperationService.withEngineApis(
      engineEvents: ref.watch(vaultEngineEventsProvider),
      fileIoApi: ref.watch(vaultFileIoApiProvider),
      lifecycleApi: ref.watch(vaultLifecycleApiProvider),
      lockBarrier: ref.watch(transferLockBarrierProvider),
      journalStoreOpener: () =>
          openAppTransferJournalStore(ref.read(vaultCryptoApiProvider)),
    );

// ── Internal exceptions ───────────────────────────────────────────────────────

class _CancelledException implements Exception {
  const _CancelledException();
}


/// Opens the transfer journal (see [FileOperationService.restoreInterrupted]).
typedef TransferJournalStoreOpener = Future<TransferJournalStore?> Function();

/// One selected item after name conflicts are settled. [destPath] is relative
/// to the destination container, like every path in the transfer manifest.
typedef _ResolvedItem = ({
  ClipboardItem item,
  String destPath,
  bool skip,
  bool mergeOverwrite,
  bool overwrite,
  bool destIsDir,
});

// ── FileOperationService ──────────────────────────────────────────────────────

/// Published by [FileOperationService] once an operation has finished changing
/// the contents of a volume, so every view of that volume (not only the one
/// that started the operation) can bring its listing up to date.
class VolumeContentChange {
  VolumeContentChange({required this.volId, required this.opId});

  /// The volume whose contents changed.
  final int volId;

  /// The operation that changed it. Zero means the write happened outside an
  /// operation; a view that started a numbered operation can skip its own
  /// notification after refreshing directly.
  final int opId;

  final List<Future<void>> _refreshes = <Future<void>>[];

  /// A view that re-lists its folder because of this change hands the listing
  /// in here. The service keeps the operation's placeholders on screen until
  /// every tracked refresh has finished (see
  /// [FileOperationService.dismissWhenRefreshed]), so the placeholder is
  /// replaced by the real entry in the same frame instead of vanishing for the
  /// length of the re-list.
  void trackRefresh(Future<void> refresh) => _refreshes.add(refresh);
}
class FileOperationService extends ChangeNotifier {
  FileOperationService._(
    this._engineEvents,
    this._fileIoApi,
    this._lifecycleApi, {
    TransferLockBarrier? lockBarrier,
    this._journalStoreOpener,
    this._lockGrace = const Duration(seconds: 15),
    this._lockAbortWait = const Duration(seconds: 10),
  }) : _lockBarrier = lockBarrier {
    lockBarrier?.setHandler(_quiesceForLock);
    _mirrorPushActiveCount = _engineEvents.mirrorPushActiveCount;
    _engineEvents.addMirrorPushActivityListener(_onMirrorPushActivityChanged);
    _engineEvents.addImportItemFinishedListener((event) {
      final op = _operations.cast<FileOperation?>().firstWhere(
        (o) => o?.id == event.opId,
        orElse: () => null,
      );
      if (op != null) {
        op.mutate.recordImportItemFinished(
          sourceName: event.sourceName,
          resolvedName: event.resolvedName,
          isDir: event.isDir,
          success: event.success,
        );
        notifyListeners();
      }
    });
    _engineEvents.addExportItemFinishedListener((event) {
      final op = _operations.cast<FileOperation?>().firstWhere(
        (o) => o?.id == event.opId,
        orElse: () => null,
      );
      if (op != null) {
        op.mutate.recordExportItemFinished(
          sourceName: event.sourceName,
          success: event.success,
        );
        notifyListeners();
      }
    });
  }

  /// For tests: builds its own APIs, with none of the lock hooks the
  /// provider-built lifecycle API has.
  @visibleForTesting
  FileOperationService.withEngineEvents(
    VaultEngineEvents engineEvents, {
    TransferLockBarrier? lockBarrier,
    TransferJournalStoreOpener? journalStoreOpener,
  }) : this._(
         engineEvents,
         VaultFileIoApi(kVaultEngineChannel),
         VaultLifecycleApi(kVaultEngineChannel, engineEvents),
         lockBarrier: lockBarrier,
         journalStoreOpener: journalStoreOpener,
       );

  FileOperationService.withEngineApis({
    required VaultEngineEvents engineEvents,
    required VaultFileIoApi fileIoApi,
    required VaultLifecycleApi lifecycleApi,
    TransferLockBarrier? lockBarrier,
    TransferJournalStoreOpener? journalStoreOpener,
    Duration lockGrace = const Duration(seconds: 15),
    Duration lockAbortWait = const Duration(seconds: 10),
  }) : this._(
         engineEvents,
         fileIoApi,
         lifecycleApi,
         lockBarrier: lockBarrier,
         journalStoreOpener: journalStoreOpener,
         lockGrace: lockGrace,
         lockAbortWait: lockAbortWait,
       );

  final VaultEngineEvents _engineEvents;
  final VaultFileIoApi _fileIoApi;
  final VaultLifecycleApi _lifecycleApi;

  /// Opens the encrypted journal that lets a transfer be resumed after the app
  /// was closed. Null in tests and wherever recovery is not wanted.
  final TransferJournalStoreOpener? _journalStoreOpener;
  TransferJournalStore? _journalStore;

  /// Journal writers of the transfers running now, by operation id.
  final Map<int, TransferJournalWriter> _writers = {};
  final TransferLockBarrier? _lockBarrier;

  /// Whether transfers are journaled and kept across a lock. Switched on by
  /// [restoreInterrupted], which only the real app shell calls: the decoy
  /// shell must not remember, or show, anything about a real vault.
  bool _recoveryEnabled = false;

  /// Whether copies and moves between plain device folders are journaled too
  /// (the app setting; see [TransferPersistPolicy]). Transfers that involve a
  /// vault are journaled regardless.
  bool _persistLocalRecords = true;

  bool _mayPersist({required bool involvesVault}) =>
      TransferPersistPolicy.shouldPersist(
        recoveryEnabled: _recoveryEnabled,
        involvesVault: involvesVault,
        localRecordsEnabled: _persistLocalRecords,
      );

  /// How long a lock request lets the file being copied finish before it is
  /// abandoned, and how long it then waits for that to take effect.
  final Duration _lockGrace;
  final Duration _lockAbortWait;

  /// Transfers on plain device storage, run through dart:io (see [_runLocal]).
  final Set<int> _rawLocalOps = <int>{};

  /// Journals older than this are discarded without being offered.
  static const Duration _journalMaxAge = Duration(days: 30);

  final ListenerRegistry<VolumeContentChange> _volumeContentChanged =
      ListenerRegistry<VolumeContentChange>();

  /// Subscribes to [VolumeContentChange]s. Unlike a scan of [operations], this
  /// cannot miss an operation that its initiator dismisses before another
  /// listener gets to look at it.
  void addVolumeContentChangedListener(
    void Function(VolumeContentChange change) listener,
  ) => _volumeContentChanged.add(listener);

  void removeVolumeContentChangedListener(
    void Function(VolumeContentChange change) listener,
  ) => _volumeContentChanged.remove(listener);

  /// Announces a content change made outside this service, such as a camera
  /// capture or a file created directly by a dialog/editor.
  void notifyVolumeContentChanged(int volId) {
    _volumeContentChanged.notify(VolumeContentChange(volId: volId, opId: 0));
  }

  /// Operations whose initiator has handed over their dismissal until the
  /// destination listing has been refreshed.
  final Set<int> _dismissWhenRefreshed = <int>{};

  /// Settled once every view of the destination volume has finished the
  /// refresh it started for the operation, by operation id.
  final Map<int, Future<void>> _destRefreshSettled = <int, Future<void>>{};

  /// Dismisses [id] once the views of its destination have re-listed their
  /// folder, so the operation's placeholders stay until the real entries are
  /// listed. Dismisses right away when that refresh has already finished or no
  /// view is doing one. Use it where the initiator is not the destination view
  /// (a drag-and-drop), so it cannot reload and dismiss itself like a paste.
  void dismissWhenRefreshed(int id) {
    final settled = _destRefreshSettled[id];
    if (settled != null) {
      _destRefreshSettled.remove(id);
      unawaited(settled.whenComplete(() => dismiss(id)));
      return;
    }
    final op = _operations.cast<FileOperation?>().firstWhere(
      (o) => o?.id == id,
      orElse: () => null,
    );
    if (op == null) return;
    if (op.status == FileOperationStatus.pending ||
        op.status == FileOperationStatus.running) {
      return;
    }
    // The finished status reaches the initiator before the volume-changed
    // notification does, so the refresh is not known yet: wait for it.
    _dismissWhenRefreshed.add(id);
  }

  Future<void> _cancelNativeOperation(
    int operationId,
    bool isImport,
    bool isExport,
  ) {
    if (isImport) return _fileIoApi.cancelImport(operationId);
    if (isExport) return _fileIoApi.cancelExport(operationId);
    return _fileIoApi.cancelCopy(operationId);
  }

  static const _maxConcurrentItems = 4;

  /// Consecutive destination write failures (with free space still
  /// available) after which a batch stops attempting further items.
  static const _maxWriteFailureStreak = 3;

  static const _chunkSize = 2 * 1024 * 1024; // 2 MB
  static const _kNotificationThrottleDuration = Duration(milliseconds: 250);

  // ── State ─────────────────────────────────────────────────────────────────

  int _nextId = 1;
  final Map<int, int> _writeFailureStreak = {}; // op.id -> consecutive failures
  final List<FileOperation> _operations = [];
  final Map<FileOperation, VoidCallback> _opListeners = {};
  int _mirrorPushActiveCount = 0;
  int get mirrorPushActiveCount => _mirrorPushActiveCount;

  void _onMirrorPushActivityChanged(int activeCount) {
    if (_mirrorPushActiveCount == activeCount) return;
    _mirrorPushActiveCount = activeCount;
    notifyListeners();
  }

  Timer? _notificationThrottleTimer;
  DateTime? _lastNotificationPushTime;

  List<FileOperation> get operations => List.unmodifiable(_operations);

  List<FileOperation> get activeOperations => _operations
      .where(
        (op) =>
            op.status == FileOperationStatus.pending ||
            op.status == FileOperationStatus.running,
      )
      .toList();

  int get activeCount => activeOperations.length;

  /// Mirrors are the storage-commit phase of a transfer, so they extend an
  /// active transfer instead of incrementing the app-bar operation count.
  /// A mirror activity without a tracked transfer still represents one item.
  int get combinedActivityCount =>
      activeCount > 0 ? activeCount : (_mirrorPushActiveCount > 0 ? 1 : 0);

  List<RawEntry> getActivePlaceholders(int volId, String dirPath) {
    final placeholders = <RawEntry>[];
    final active = _operations.where(
      (op) =>
          !op.isDelete &&
          op.destVolId == volId &&
          op.destDirPath == dirPath &&
          op.status != FileOperationStatus.cancelled &&
          op.status != FileOperationStatus.failed &&
          // Stopped transfers have nothing arriving: their pending files
          // would show as entries that do not exist.
          op.status != FileOperationStatus.interrupted &&
          op.status != FileOperationStatus.diskFull,
    );
    for (final op in active) {
      // Archive-create: the items list holds *source* files, but the only
      // entry created at the destination is the archive itself.
      if (op.isArchiveCreate) {
        final name = op.archiveName;
        if (name != null && name.isNotEmpty) {
          placeholders.add(
            RawEntry(
              name: name,
              isDir: false,
              sizeBytes: op.archiveBytesWritten,
              modifiedSecs: 0,
              isPlaceholder: true,
            ),
          );
        }
        continue;
      }

      for (int i = 0; i < op.items.length; i++) {
        final status = i < op.itemStatuses.length ? op.itemStatuses[i] : null;
        final result = status?.result ?? FileItemResult.pending;
        if (result == FileItemResult.failed ||
            result == FileItemResult.skipped) {
          continue;
        }
        final item = op.items[i];
        final name = op.resolvedDestName(i) ?? item.name;
        placeholders.add(
          RawEntry(
            name: name,
            isDir: item.isDir,
            sizeBytes: item.sizeBytes,
            modifiedSecs: 0,
            isPlaceholder: true,
          ),
        );
      }
    }
    return placeholders;
  }

  Set<String> getPendingDeletedNames(int volId, String dirPath) {
    final deletedNames = <String>{};
    final activeDeletes = _operations.where(
      (op) =>
          op.isDelete &&
          op.sourceVolId == volId &&
          op.status != FileOperationStatus.cancelled &&
          op.status != FileOperationStatus.failed &&
          // Stopped by a lock: what is left is still there.
          op.status != FileOperationStatus.interrupted,
    );

    final normalizedDir = dirPath.trim().replaceAll(r'\', '/');
    final cleanDir = normalizedDir.startsWith('/')
        ? normalizedDir.substring(1)
        : normalizedDir;

    for (final op in activeDeletes) {
      for (int i = 0; i < op.items.length; i++) {
        final status = i < op.itemStatuses.length ? op.itemStatuses[i] : null;
        final result = status?.result ?? FileItemResult.pending;
        if (result == FileItemResult.failed) continue;

        final item = op.items[i];
        final itemPath = item.path.replaceAll(r'\', '/');
        final cleanItemPath = itemPath.startsWith('/')
            ? itemPath.substring(1)
            : itemPath;

        final lastSlash = cleanItemPath.lastIndexOf('/');
        final itemParent = lastSlash != -1
            ? cleanItemPath.substring(0, lastSlash)
            : '';
        final itemName = lastSlash != -1
            ? cleanItemPath.substring(lastSlash + 1)
            : cleanItemPath;

        if (itemParent == cleanDir) {
          deletedNames.add(itemName);
        }
      }
    }
    return deletedNames;
  }

  // ── Public API ────────────────────────────────────────────────────────────

  FileOperation enqueue({
    required bool isCut,
    required MountedContainer source,
    required MountedContainer dest,
    required String destDirPath,
    required List<ClipboardItem> items,
    ConflictPlan? conflictPlan,
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: isCut,
      sourceVolId: source.volId,
      sourceDisplayName: source.displayName,
      destVolId: dest.volId,
      destDisplayName: dest.displayName,
      destDirPath: destDirPath,
      items: items,
      sourceUri: source.uri,
      destUri: dest.uri,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _run(op, source, dest, conflictPlan ?? {});
    return op;
  }

  FileOperation enqueueLocalTransfer({
    required bool isCut,
    required MountedContainer source,
    required MountedContainer dest,
    required String destDirPath,
    required List<ClipboardItem> items,
    ConflictPlan? conflictPlan,
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: isCut,
      sourceVolId: source.volId,
      sourceDisplayName: source.displayName,
      destVolId: dest.volId,
      destDisplayName: dest.displayName,
      destDirPath: destDirPath,
      items: items,
      sourceUri: source.uri,
      destUri: dest.uri,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _rawLocalOps.add(op.id);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _runLocal(op, source, dest, conflictPlan ?? {});
    return op;
  }

  FileOperation enqueueImport({
    required MountedContainer dest,
    required String destDirPath,
    List<ClipboardItem> items = const [],
    required bool isFolder,
    required Future<int> Function(int opId) performImport,
    required AppLocalizations l10n,
    String sourceDisplayName = 'Device',

    /// Keep a per-file record of the import (see [TransferImportRecorder]).
    /// Not for an import that is not a list of picked items, such as a video
    /// still being written.
    bool recordProgress = true,
  }) {
    final record =
        recordProgress &&
        items.isNotEmpty &&
        !dest.isLocalStorage &&
        _mayPersist(involvesVault: true);
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: false,
      sourceVolId: 0,
      sourceDisplayName: sourceDisplayName,
      destVolId: dest.volId,
      destDisplayName: dest.displayName,
      destDirPath: destDirPath,
      destUri: dest.uri,
      manifest: record
          ? TransferManifest.create(
              source: TransferEndpoint(
                uri: 'device:picked',
                displayName: sourceDisplayName,
                isVault: false,
              ),
              destination: _endpointOf(dest),
              destinationDir: destDirPath,
              isMove: false,
              isImport: true,
              items: [
                for (var i = 0; i < items.length; i++)
                  TransferItem(
                    index: i,
                    sourcePath: items[i].path,
                    destPath: items[i].path,
                    isDirectory: items[i].isDir,
                  ),
              ],
            )
          : null,
      items: items.isNotEmpty
          ? items
          : [
              ClipboardItem(
                path: isFolder ? 'Folder' : 'Files',
                isDir: isFolder,
                sizeBytes: 0,
              ),
            ],
      isImport: true,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _runImport(op, dest, performImport);
    return op;
  }

  FileOperation enqueueExport({
    required MountedContainer source,
    required List<ClipboardItem> items,
    required Future<int> Function(int opId) performExport,
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: false,
      sourceVolId: source.volId,
      sourceDisplayName: source.displayName,
      destVolId: 0,
      destDisplayName: 'Device',
      destDirPath: '',
      items: items,
      isExport: true,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _runExport(op, source, performExport);
    return op;
  }

  FileOperation enqueueDelete({
    required MountedContainer container,
    required List<ClipboardItem> items,
    String locationLabel = '',
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: false,
      sourceVolId: container.volId,
      sourceDisplayName: container.displayName,
      destVolId: container.volId,
      destDisplayName: container.displayName,
      destDirPath: locationLabel,
      items: items,
      sourceUri: container.uri,
      destUri: container.uri,
      isDelete: true,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _runDelete(op, container);
    return op;
  }

  /// The note kept while an archive is created or extracted, so a crash leaves
  /// something to show: what was being archived (or which archive was being
  /// extracted) and where the output goes. Null where records are not kept.
  /// A compression stream cannot be picked up again, so this is never resumed.
  TransferManifest? _archiveManifest({
    required MountedContainer source,
    required MountedContainer dest,
    required String destinationDir,
    required List<ClipboardItem> items,
    required bool create,
  }) {
    final involvesVault = !source.isLocalStorage || !dest.isLocalStorage;
    if (items.isEmpty || !_mayPersist(involvesVault: involvesVault)) {
      return null;
    }
    final manifest = TransferManifest.create(
      source: _endpointOf(source),
      destination: _endpointOf(dest),
      destinationDir: destinationDir,
      isMove: false,
      isArchiveCreate: create,
      isArchiveExtract: !create,
      items: [
        for (var i = 0; i < items.length; i++)
          TransferItem(
            index: i,
            sourcePath: items[i].path,
            destPath: items[i].path,
            isDirectory: items[i].isDir,
          ),
      ],
    );
    // One pending entry per item: what is left until the run finishes.
    for (final item in manifest.items) {
      manifest.setPlan(item, [
        TransferEntry(
          relPath: '',
          kind: item.isDirectory
              ? TransferEntryKind.directory
              : TransferEntryKind.file,
        ),
      ]);
    }
    return manifest;
  }

  /// Enqueues background archive creation.
  FileOperation enqueueArchiveCreate({
    required MountedContainer source,
    required MountedContainer dest,
    required String destDirPath,
    required String archiveName,
    required List<ClipboardItem> items,
    required ArchiveFormatType format,
    String? passphrase,
    bool encryptFilenames = false,
    bool deleteSourceAfter = false,
    ArchiveCompressionLevel compressionLevel = ArchiveCompressionLevel.normal,
    ArchiveCompressionMethod compressionMethod = ArchiveCompressionMethod.auto,
    int splitSizeBytes = 0,
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: false,
      sourceVolId: source.volId,
      sourceDisplayName: source.displayName,
      destVolId: dest.volId,
      destDisplayName: dest.displayName,
      destDirPath: destDirPath,
      items: items,
      sourceUri: source.uri,
      destUri: dest.uri,
      manifest: _archiveManifest(
        source: source,
        dest: dest,
        destinationDir: destDirPath.isEmpty
            ? archiveName
            : '$destDirPath/$archiveName',
        items: items,
        create: true,
      ),
      isArchiveCreate: true,
      archiveName: archiveName,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    _runArchiveCreate(
      op,
      source,
      dest,
      destDirPath,
      archiveName,
      items,
      format,
      passphrase,
      encryptFilenames,
      deleteSourceAfter,
      compressionLevel,
      compressionMethod,
      splitSizeBytes,
    );
    return op;
  }

  FileOperation enqueueArchiveExtract({
    required MountedContainer source,
    required MountedContainer dest,
    required String destDirPath,
    required String archivePath,
    required String archiveName,
    required ArchiveContext archiveContext,
    List<String>? selectedEntryPaths,
    int totalEntries = 0,
    String subPath = '',
    bool deleteArchiveAfter = false,
    required AppLocalizations l10n,
  }) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: false,
      sourceVolId: source.volId,
      sourceDisplayName: source.displayName,
      destVolId: dest.volId,
      destDisplayName: dest.displayName,
      destDirPath: destDirPath,
      items: [ClipboardItem(path: archivePath, isDir: false, sizeBytes: 0)],
      sourceUri: source.uri,
      destUri: dest.uri,
      manifest: _archiveManifest(
        source: source,
        dest: dest,
        destinationDir: destDirPath,
        items: [ClipboardItem(path: archivePath, isDir: false, sizeBytes: 0)],
        create: false,
      ),
      isArchiveExtract: true,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
    );
    _operations.add(op);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    // A nested archive is read from a temporary copy that the browser wipes
    // when the archive is closed, which can happen right after the paste
    // while this operation is still running. Hold the copy until it is done.
    archiveContext.retainSource();
    _runArchiveExtract(
      op,
      source,
      dest,
      destDirPath,
      archivePath,
      archiveName,
      archiveContext,
      selectedEntryPaths,
      totalEntries,
      subPath,
      deleteArchiveAfter,
    );
    return op;
  }

  void clearForVolume(int volId) {
    final affected = _operations
        .where((op) => op.sourceVolId == volId || op.destVolId == volId)
        .toList();
    for (final op in affected) {
      // A transfer with work left outlives the lock: it stays in the list, no
      // longer attached to the (now unmounted) volume, so the person can see
      // what was done and resume it after unlocking. Only where recovery is
      // on (not in the decoy shell).
      if (op.isRunning) {
        // The vault is already gone (the lock barrier did not stop it, or the
        // run was still resolving names): make it stop at once instead of
        // failing against an unmounted volume, whether or not it is kept.
        op.mutate.requestStop(TransferStopReason.lock);
        op.mutate.requestAbortInFlight();
        unawaited(
          _cancelNativeOperation(
            op.id,
            op.isImport,
            op.isExport,
          ).catchError((_) {}),
        );
      }
      final keep =
          _recoveryEnabled &&
          (op.isRunning ||
              (op.manifest != null && op.canResume) ||
              // An import cannot be resumed (its files are picked again), but
              // its record of what was and was not imported stays.
              (op.isImport && (op.manifest?.hasUnfinishedWork ?? false)) ||
              // An archive stopped by a lock stays in the list, as a note.
              ((op.isArchiveCreate || op.isArchiveExtract) &&
                  op.status == FileOperationStatus.interrupted));
      if (!keep) {
        _forget(op);
        _operations.remove(op);
        continue;
      }
      op.mutate.detachVolume(volId, FileOperation.detachedVolumeId);
    }
    notifyListeners();
    _syncNotificationProgress();
  }

  void clearFinished() {
    final toRemove = _operations.where((op) {
      if (op.status == FileOperationStatus.pending ||
          op.status == FileOperationStatus.running) {
        return false;
      }
      // Not finished for good: it can still be resumed, and clearing the
      // list must not throw that away.
      final stopped =
          op.status == FileOperationStatus.interrupted ||
          op.status == FileOperationStatus.diskFull;
      return !(stopped && op.canResume);
    }).toSet();
    for (final op in toRemove) {
      _forget(op);
    }
    _operations.removeWhere(toRemove.contains);
    notifyListeners();
    _syncNotificationProgress();
  }

  void dismiss(int id) {
    final op = _operations.cast<FileOperation?>().firstWhere(
      (o) => o?.id == id,
      orElse: () => null,
    );
    if (op == null) return;
    if (op.status == FileOperationStatus.pending ||
        op.status == FileOperationStatus.running) {
      return;
    }
    _forget(op);
    _operations.remove(op);
    notifyListeners();
    _syncNotificationProgress();
  }

  // ── Size measurement ──────────────────────────────────────────────────────

  Future<int> measureTreeBytes(
    MountedContainer container,
    String dirPath,
  ) async {
    int total = 0;
    final entries = await _fileIoApi.listDirectory(container, dirPath) ?? [];
    for (final entry in entries) {
      if (entry.startsWith('System:')) continue;
      final e = RawEntry.parse(entry);
      if (e.isDir) {
        total += await measureTreeBytes(container, '$dirPath/${e.name}');
      } else {
        total += e.sizeBytes;
      }
    }
    return total;
  }

  // ── Unique-name helper ────────────────────────────────────────────────────

  /// [existingNames] must already be folded the same way as [caseSensitive]:
  /// lowercased when `false` (the default), exact when `true`.
  static String makeUniqueName(
    String fileName,
    Set<String> existingNames, {
    bool caseSensitive = false,
  }) {
    String fold(String n) => foldEntryName(n, caseSensitive: caseSensitive);
    if (!existingNames.contains(fold(fileName))) return fileName;
    final dotIdx = fileName.lastIndexOf('.');
    final stem = dotIdx != -1 ? fileName.substring(0, dotIdx) : fileName;
    final ext = dotIdx != -1 ? fileName.substring(dotIdx) : '';
    for (int i = 1; i < 9999; i++) {
      final candidate = '$stem ($i)$ext';
      if (!existingNames.contains(fold(candidate))) return candidate;
    }
    return '$fileName-${DateTime.now().millisecondsSinceEpoch}';
  }

  // ── Copy name of a symbolic link ──────────────────────────────────────────

  /// The name a *copy* of the symbolic link called [linkName] should get,
  /// given that the link points at a file called [targetName].
  ///
  /// Copying a link copies the file it points at, not the link, but the copy
  /// used to keep the link's own name. A link's name is arbitrary -- it often
  /// has no extension ("Holiday") or a different one -- so the copy landed in
  /// the new place as a file nothing could open. The copy keeps the link's
  /// name and gains the target's extension unless it already ends with it:
  /// "Holiday" -> "Holiday.jpg", "Holiday.JPG" stays as it is.
  ///
  /// A target with no extension leaves the name alone.
  static String nameWithTargetExtension(String linkName, String targetName) {
    final ext = _extensionOf(targetName);
    if (ext.isEmpty) return linkName;
    // Already ends with the target's last extension: a name like "backup.gz"
    // for a ".tar.gz" target is left as the person named it.
    final lastDot = targetName.lastIndexOf('.');
    final last = targetName.substring(lastDot).toLowerCase();
    if (linkName.toLowerCase().endsWith(last)) return linkName;
    return '$linkName$ext';
  }

  /// ".jpg" for "a.jpg", ".tar.gz" for "a.tar.gz", "" when there is none. A
  /// leading dot alone (".bashrc") is a name, not an extension.
  static String _extensionOf(String fileName) {
    final compound = RegExp(
      r'\.tar\.[^./\\\s]+$',
      caseSensitive: false,
    ).firstMatch(fileName);
    if (compound != null && compound.start > 0) return compound.group(0)!;
    final dot = fileName.lastIndexOf('.');
    if (dot <= 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot);
  }

  /// Deletes the archive an interrupted run may have left half-written, then
  /// dismisses the note about it. False when it could not be removed. (The note
  /// only says the app stopped while the archive was being written: the caller
  /// confirms with the person first, because the archive may in fact be whole.)
  Future<bool> removePartialArchive(
    FileOperation op,
    MountedContainer dest,
  ) async {
    final m = op.manifest;
    if (m == null ||
        !m.isArchiveCreate ||
        op.isRunning ||
        !_operations.contains(op)) {
      return false;
    }
    final ok = await _fileIoApi.deleteFile(dest, m.destinationDir);
    _publishVolumeContentChanged(op, dest.volId);
    if (ok) dismiss(op.id);
    return ok;
  }

  static TransferEndpoint _endpointOf(MountedContainer c) => TransferEndpoint(
    uri: c.uri,
    displayName: c.displayName,
    isVault: !c.isLocalStorage,
  );

  // ── Resuming ──────────────────────────────────────────────────────────────

  /// Runs what is left of a stopped or partly failed copy or move again.
  ///
  /// Files already copied are not copied again; a half-written destination
  /// file is removed first; failed files are retried from the beginning. For a
  /// move the originals stay until every file is verified across.
  ///
  /// [source] and [dest] are the containers the operation's ends are mounted
  /// as *now* (their native ids change with every unlock); they must be the
  /// same containers the operation used. Returns false when it cannot run.
  ///
  /// With [retargetDestination] the destination is a different folder than the
  /// one the operation was started with (the person picked it again because
  /// access to the first was lost): the record is pointed at it, and what was
  /// copied earlier is checked against it, so anything missing is copied again.
  bool resume(
    FileOperation op, {
    required MountedContainer source,
    required MountedContainer dest,
    bool retargetDestination = false,
  }) {
    if (!_operations.contains(op) || !op.canResume || op.isRunning) {
      return false;
    }
    if (op.sourceUri != source.uri) return false;
    if (retargetDestination) {
      final m = op.manifest;
      // Only a copy or move can be pointed somewhere else; a delete has no
      // destination.
      if (m == null || op.isDelete) return false;
      m.retargetDestination(
        TransferEndpoint(
          uri: dest.uri,
          displayName: dest.displayName,
          isVault: false,
        ),
      );
      op.mutate.retargetDestination(uri: dest.uri, displayName: dest.displayName);
    } else if (op.destUri != dest.uri) {
      return false;
    }
    final verify =
        retargetDestination ||
        op.isRestored ||
        op.manifest?.stopReason == TransferStopReason.processEnded;
    op.mutate.rebind(sourceVolId: source.volId, destVolId: dest.volId);
    _bindOperationListener(op);
    notifyListeners();
    _syncNotificationProgress();
    if (op.isDelete) {
      unawaited(_resumeDelete(op, source));
    } else {
      unawaited(_resumeRun(op, source, dest, verifyCompleted: verify));
    }
    return true;
  }

  /// Whether [dest] is the folder [op] has been copying into: at least one
  /// finished file, and every finished file checked (up to [sample], spread
  /// over the whole list) found at its recorded place with its recorded size.
  /// A folder picked again after access was lost must pass this before the
  /// transfer is pointed at it, so a wrong folder is never written into with
  /// names that were chosen for another one.
  Future<bool> destinationHoldsCopiedFiles(
    FileOperation op,
    MountedContainer source,
    MountedContainer dest, {
    int sample = 200,
  }) async {
    final m = op.manifest;
    if (m == null || op.isDelete) return false;
    final finished = <(String, int)>[];
    for (final item in m.items) {
      if (item.skipped || !item.isPlanned) continue;
      for (final e in item.entries) {
        if (e.isFile && e.state == TransferEntryState.completed) {
          finished.add((
            TransferPaths.join(item.destPath, e.destRelPath),
            e.transferredBytes,
          ));
        }
      }
    }
    if (finished.isEmpty) return false;
    final step = finished.length <= sample ? 1 : finished.length ~/ sample;
    final backend = _VaultTransferBackend(this, op, source, dest);
    for (var i = 0; i < finished.length; i += step) {
      final (path, size) = finished[i];
      final there = await backend.destinationSize(path);
      if (there != size) return false;
    }
    return true;
  }

  //
  // Local Storage, a SAF folder added as a storage location, and a second
  // entry for that same folder can all show one set of files while having
  // different volIds / URIs. Everything below answers "is this the same file
  // on disk?" so a copy never deletes or truncates its own source.

  /// Canonical real path of each local/SAF container's root, by container URI.
  /// null = no real path exists (cloud/virtual provider, or a vault).
  final Map<String, String?> _physicalRootCache = {};

  /// Asked by the lock path (through [TransferLockBarrier]) before it
  /// unmounts the container at [uri]. Transfers using it finish the file they
  /// are on, start no other, and stop, so the vault is never unmounted in the
  /// middle of a protected write.
  ///
  /// True when nothing of theirs is writing any more. False when a file is
  /// still being written after the grace period AND the forced stop that
  /// followed: the lock must then not go ahead.
  Future<bool> _quiesceForLock(String uri) async {
    // Every run in progress, including one that is still resolving name
    // conflicts and has no manifest yet: it is told to stop too, and starts
    // nothing once it gets to the files.
    final running = _operations
        .where(
          (op) =>
              op.isRunning && (op.sourceUri == uri || op.destUri == uri),
        )
        .toList();
    if (running.isEmpty) return true;

    for (final op in running) {
      op.mutate.requestStop(TransferStopReason.lock);
    }
    if (await _allStopped(running, _lockGrace)) return true;

    // Too slow: give up on the file in flight. It is removed and goes back to
    // pending, to be copied from the beginning when the transfer is resumed.
    for (final op in running) {
      op.mutate.requestAbortInFlight();
      unawaited(
        _cancelNativeOperation(
          op.id,
          op.isImport,
          op.isExport,
        ).catchError((_) {}),
      );
    }
    return _allStopped(running, _lockAbortWait);
  }

  /// Switches recovery on and lists the transfers an earlier run of the app
  /// left unfinished (from the encrypted journal), as `interrupted` operations
  /// the person can inspect and resume once the vaults are unlocked again.
  ///
  /// Called once by the real app shell, never by the decoy one.
  ///
  /// [persistLocalRecords] is the setting for records of copies between plain
  /// device folders. While it is off, such records found here are deleted
  /// instead of listed.
  Future<void> restoreInterrupted(
    AppLocalizations l10n, {
    bool persistLocalRecords = true,
  }) async {
    _recoveryEnabled = true;
    _persistLocalRecords = persistLocalRecords;
    final store = await _openJournalStore();
    if (store == null) return;
    try {
      await store.purgeOlderThan(_journalMaxAge);
      for (final id in await store.listIds()) {
        if (_operations.any((o) => o.manifest?.id == id)) continue;
        // Null: unreadable (damaged, other key). Left for the age purge rather
        // than deleted: the key may only be briefly unavailable.
        final manifest = await store.load(id);
        if (manifest == null) continue;
        if (!manifest.involvesVault && !_persistLocalRecords) {
          await store.delete(id);
          continue;
        }
        manifest.recoverAfterProcessEnd();
        if (!manifest.hasUnfinishedWork) {
          await store.delete(id);
          continue;
        }
        _addRestored(manifest, l10n);
      }
    } catch (e) {
      VeLog.w(
        'FileOperationService',
        'restoring transfers failed: ${e.runtimeType}',
      );
    }
    notifyListeners();
  }

  /// Switches the saving of records for copies between plain device folders
  /// on or off (the app setting). Switching it off deletes the saved ones at
  /// once, including the one of a copy that is running right now.
  Future<void> setPersistLocalRecords(bool enabled) async {
    if (_persistLocalRecords == enabled) return;
    _persistLocalRecords = enabled;
    if (enabled || !_recoveryEnabled) return;
    // A copy of the list: finishing a writer awaits, and the list can change.
    for (final op in _operations.toList()) {
      final m = op.manifest;
      if (m == null || m.involvesVault) continue;
      final writer = _writers.remove(op.id);
      if (writer == null) continue;
      try {
        await writer.finish(keep: false);
      } catch (e) {
        VeLog.w(
          'FileOperationService',
          'journal finish failed: ${e.runtimeType}',
        );
      }
    }
    final store = await _openJournalStore();
    if (store == null) return;
    try {
      for (final id in await store.listIds()) {
        final manifest = await store.load(id);
        // Unreadable ones are left for the age purge, as when restoring.
        if (manifest == null || manifest.involvesVault) continue;
        await store.delete(id);
      }
    } catch (e) {
      VeLog.w(
        'FileOperationService',
        'removing local transfer records failed: ${e.runtimeType}',
      );
    }
  }

  /// For the part files: [notifyListeners] is protected from their extensions.
  void _notify() => notifyListeners();
}
