// Part of the file_operation library — do not import this file directly.
// All imports, the library declaration, and the `part` directive live in
// file_operation.dart. Consumer code imports only file_operation.dart.

part of '../models/file_operation.dart';

// ── Internal exceptions ───────────────────────────────────────────────────────

class _CancelledException implements Exception {
  const _CancelledException();
}

/// The id a transfer's source/destination volume has while its vault is not
/// mounted (locked, or the app was restarted): it matches no real volume, so
/// nothing shows the transfer as belonging to a mounted one. Which vault it is
/// is kept in [FileOperation.sourceUri] / [FileOperation.destUri].
const int _detachedVolId = -0x40000000;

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
        op._recordImportItemFinished(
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
        op._recordExportItemFinished(
          sourceName: event.sourceName,
          success: event.success,
        );
        notifyListeners();
      }
    });
  }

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
  bool get recoveryEnabled => _recoveryEnabled;

  /// Whether copies and moves between plain device folders are journaled too
  /// (the app setting; see [TransferPersistPolicy]). Transfers that involve a
  /// vault are journaled regardless.
  bool _persistLocalRecords = true;
  bool get persistLocalRecords => _persistLocalRecords;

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

  void _publishVolumeContentChanged(FileOperation op, int volId) {
    final change = VolumeContentChange(volId: volId, opId: op.id);
    _volumeContentChanged.notify(change);
    if (volId == op.destVolId && !op.isDelete) {
      final refreshes = change._refreshes;
      final settled = refreshes.isEmpty
          ? Future<void>.value()
          : Future.wait<void>(refreshes).then((_) {});
      if (_dismissWhenRefreshed.remove(op.id)) {
        unawaited(settled.whenComplete(() => dismiss(op.id)));
      } else {
        _destRefreshSettled[op.id] = settled;
      }
    }
  }

  /// A copy or move has stopped (finished, failed or cancelled). It changed the
  /// destination volume and, for a move, the volume the entries were taken
  /// from, so a view of either (typically another tab, whose folder is neither
  /// the destination nor on screen) learns its listing is out of date.
  ///
  /// Published whatever the outcome: a move that stopped part-way has still
  /// taken some entries out of the source folder.
  ///
  /// The destination goes first. A view that started the operation skips the
  /// first notification of its own operation (see `_ownedOpIds` in
  /// DirectoryContentView), and the view that starts a paste shows the
  /// destination volume.
  void _publishTransferContentChanged(
    FileOperation op, {
    required int sourceVolId,
    required int destVolId,
  }) {
    _publishVolumeContentChanged(op, destVolId);
    if (op.isCut && sourceVolId != destVolId) {
      _publishVolumeContentChanged(op, sourceVolId);
    }
  }

  /// [interruptible] batches (copy / move) do not make a lock request wait or
  /// fail: the lock stops the transfer at a safe boundary instead (see
  /// [_quiesceForLock]). Every other kind of batch still blocks locking.
  void _beginBatches(Iterable<int> volIds, {bool interruptible = false}) {
    for (final volId in volIds.toSet()) {
      _engineEvents.beginBatch(volId, interruptible: interruptible);
    }
  }

  void _endBatches(Iterable<int> volIds, {bool interruptible = false}) {
    for (final volId in volIds.toSet()) {
      _engineEvents.endBatch(volId, interruptible: interruptible);
    }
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
    final op = FileOperation._internal(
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
        op._requestStop(TransferStopReason.lock);
        op._requestAbortInFlight();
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
      op._detachVolume(volId, _detachedVolId);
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

  // ── Notification Progress Synchronization ─────────────────────────────────

  void _bindOperationListener(FileOperation op) {
    void onOpChanged() {
      _syncNotificationProgress();
    }

    op.addListener(onOpChanged);
    _opListeners[op] = onOpChanged;
  }

  void _unbindOperationListener(FileOperation op) {
    final listener = _opListeners.remove(op);
    if (listener != null) {
      op.removeListener(listener);
    }
  }

  double? _calculateAggregateProgress() {
    final active = activeOperations;
    if (active.isEmpty) return 1.0;

    int totalBytes = 0;
    int transferredBytes = 0;
    bool hasByteTracked = false;

    for (final op in active) {
      if (op.totalBytes > 0) {
        hasByteTracked = true;
        totalBytes += op.totalBytes;
        transferredBytes += op.transferredBytes;
      }
    }

    if (hasByteTracked && totalBytes > 0) {
      return (transferredBytes / totalBytes).clamp(0.0, 1.0);
    }

    final fractions = active.map((op) => op.progressFraction).toList();
    if (fractions.every((f) => f == null)) return null;

    double sum = 0;
    int count = 0;
    for (final f in fractions) {
      if (f != null) {
        sum += f;
        count++;
      }
    }
    return count > 0 ? (sum / active.length).clamp(0.0, 1.0) : null;
  }

  void _syncNotificationProgress() {
    final active = activeOperations;
    if (active.isEmpty) {
      _notificationThrottleTimer?.cancel();
      _notificationThrottleTimer = null;
      _lastNotificationPushTime = null;
      unawaited(
        _lifecycleApi.updateBackgroundServiceProgress(hasActive: false),
      );
      return;
    }

    final now = DateTime.now();
    final lastPush = _lastNotificationPushTime;
    final timeSinceLastPush = lastPush == null
        ? const Duration(seconds: 1)
        : now.difference(lastPush);

    if (timeSinceLastPush < _kNotificationThrottleDuration) {
      if (_notificationThrottleTimer == null) {
        final remaining = _kNotificationThrottleDuration - timeSinceLastPush;
        _notificationThrottleTimer = Timer(remaining, () {
          _notificationThrottleTimer = null;
          _pushNotificationProgress();
        });
      }
      return;
    }

    _notificationThrottleTimer?.cancel();
    _notificationThrottleTimer = null;
    _pushNotificationProgress();
  }

  void _pushNotificationProgress() {
    final active = activeOperations;
    if (active.isEmpty) {
      _lastNotificationPushTime = null;
      unawaited(
        _lifecycleApi.updateBackgroundServiceProgress(hasActive: false),
      );
      return;
    }

    _lastNotificationPushTime = DateTime.now();

    final fraction = _calculateAggregateProgress();
    final progress = fraction != null
        ? (fraction * 1000).round().clamp(0, 1000)
        : null;
    final indeterminate = fraction == null;

    String title;
    String text;

    if (active.length == 1) {
      final op = active.first;
      title = op.shortSummary;

      final parts = <String>[];
      if (op.currentActivity.isNotEmpty &&
          op.currentActivity != op.shortSummary) {
        parts.add(op.currentActivity);
      }
      if (op.totalBytes > 0) {
        parts.add(
          '${formatBytes(op.transferredBytes)} / ${formatBytes(op.totalBytes)}',
        );
        if (op.bytesPerSecond != null && op.bytesPerSecond! > 0) {
          parts.add(
            op.l10n.fileOpsSpeedLabel(formatBytes(op.bytesPerSecond!.round())),
          );
        }
        if (op.estimatedTimeRemaining != null) {
          parts.add(
            op.l10n.fileOpsEtaLabel(formatDuration(op.estimatedTimeRemaining!)),
          );
        }
      } else if (op.isDelete && op.removedCount > 0) {
        parts.add(op.l10n.fileOpDeletedSoFar(op.removedCount));
      } else if ((op.isImport || op.isArchiveExtract) && op.totalCount > 0) {
        parts.add('${op.doneCount} / ${op.totalCount}');
      }
      text = parts.isNotEmpty ? parts.join(' · ') : op.shortSummary;
    } else {
      final l10n = active.first.l10n;
      title = l10n.fileOpsTransfersInProgressTitle;

      final parts = <String>[];
      parts.add(l10n.multiOpLabel(active.length));
      int totalBytes = 0;
      int transferredBytes = 0;
      for (final op in active) {
        if (op.totalBytes > 0) {
          totalBytes += op.totalBytes;
          transferredBytes += op.transferredBytes;
        }
      }
      if (totalBytes > 0) {
        parts.add(
          '${formatBytes(transferredBytes)} / ${formatBytes(totalBytes)}',
        );
      }
      text = parts.join(' · ');
    }

    unawaited(
      _lifecycleApi.updateBackgroundServiceProgress(
        hasActive: true,
        title: title,
        text: text,
        progress: progress,
        max: 1000,
        indeterminate: indeterminate,
      ),
    );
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

  Future<int> measureItemBytes(
    MountedContainer container,
    ClipboardItem item,
  ) async {
    if (!item.isDir) {
      return item.sizeBytes > 0
          ? item.sizeBytes
          : _fileIoApi.getFileSize(container, item.path);
    }
    return measureTreeBytes(container, item.path);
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

  /// The name to give the copy of [item] made from [src]. Only a symbolic link
  /// to a file is renamed (see [nameWithTargetExtension]); everything else,
  /// and any link that cannot be resolved inside its container, keeps its
  /// name. A failed lookup is never a reason to fail the copy.
  ///
  /// [linkNamesByDir] holds each folder's file-link names, read once per
  /// folder (one call) so a large paste does not ask the container about
  /// every file; the caller shares one map across the items of a paste.
  Future<String> _copyNameFor(
    MountedContainer src,
    ClipboardItem item,
    Map<String, Set<String>> linkNamesByDir,
  ) async {
    final name = item.name;
    if (item.isDir || !mayHaveVaultSymbolicLinks(src)) return name;
    try {
      final parent = p.posix.dirname(item.path);
      final dir = parent == '.' ? '' : parent;
      var linkNames = linkNamesByDir[dir];
      if (linkNames == null) {
        final links = await _fileIoApi.listVaultSymlinks(src, dir);
        linkNames = {
          for (final link in links)
            if (!link.isDir) link.name,
        };
        linkNamesByDir[dir] = linkNames;
      }
      if (!linkNames.contains(name)) return name;
      final target = await _fileIoApi.resolveVaultSymlinkTargetPath(
        src,
        item.path,
      );
      if (target == null) return name; // a link we cannot follow
      return nameWithTargetExtension(name, p.posix.basename(target));
    } catch (e) {
      VeLog.w(
        'FileOperationService',
        'link target lookup failed for ${VeLog.censorName(name)}; copy keeps its name',
        e,
      );
      return name;
    }
  }

  // ── Operation runner: Archive Create ──────────────────────────────────────

  Future<void> _runArchiveCreate(
    FileOperation op,
    MountedContainer source,
    MountedContainer dest,
    String destDirPath,
    String archiveName,
    List<ClipboardItem> items,
    ArchiveFormatType format,
    String? passphrase,
    bool encryptFilenames,
    bool deleteSourceAfter,
    ArchiveCompressionLevel compressionLevel,
    ArchiveCompressionMethod compressionMethod,
    int splitSizeBytes,
  ) async {
    op._runDone = Completer<void>();
    op._setStatus(FileOperationStatus.running);
    op._setActivity(op.l10n.verbArchiving);

    void onProgress(SplitJoinProgress p) {
      if (p.opId != op.id) return;
      op._setArchiveCreateBytesWritten(p.bytesDone, p.bytesTotal);
    }

    _engineEvents.addSplitJoinProgressListener(onProgress);
    final guardedVolIds = <int>{
      if (!source.isLocalStorage) source.volId,
      if (!dest.isLocalStorage) dest.volId,
    };
    // A lock stops the archive at once (the engine's cancel) instead of
    // waiting for it or being refused; the partial output is removed below.
    var cancelSent = false;
    void onOperationChanged() {
      if (op.stopRequest == null || cancelSent) return;
      cancelSent = true;
      unawaited(_cancelNativeOperation(op.id, false, false).catchError((_) {}));
    }

    op.addListener(onOperationChanged);
    final barrier = _lockBarrier;
    if (barrier != null &&
        guardedVolIds.isNotEmpty &&
        (barrier.isLocking(source.uri) || barrier.isLocking(dest.uri))) {
      op._requestStop(TransferStopReason.lock);
    }
    _beginBatches(guardedVolIds, interruptible: true);

    final destVaultPath = destDirPath.isEmpty
        ? archiveName
        : '$destDirPath/$archiveName';
    final split = splitSizeBytes > 0 && format.supportsSplit;
    final manifest = op.manifest;
    TransferJournalWriter? writer;
    _ManifestForwarder? forwarder;
    // True once the output path is ours (whatever was there is deleted just
    // before the archiver starts): only then is a half-written file removed.
    var outputStarted = false;
    var finishedOk = false;
    var partialLeft = false;

    try {
      if (manifest != null) {
        forwarder = _ManifestForwarder(op, manifest)..attach();
        writer = await _startJournal(op, manifest);
        manifest.setPhase(TransferPhase.running);
      }
      onOperationChanged();

      final srcPaths = <String>[];
      final entryNames = <String>[];
      final modifiedSecs = <int>[];
      int totalInputBytes = 0;

      // Every folder goes in as an entry of its own (a name with a trailing
      // '/', which the native side reads as "folder"), ahead of what it holds:
      // that is what keeps its modified time when the archive is extracted,
      // and an empty folder would otherwise vanish from the archive (archiving
      // only empty folders would produce nothing at all).
      Future<void> collect(
        String containerPath,
        String archivePath,
        int folderModifiedSecs,
      ) async {
        if (op.cancelRequested) throw const _CancelledException();
        srcPaths.add(
          source.isRawLocal ? p.join(source.uri, containerPath) : containerPath,
        );
        entryNames.add('$archivePath/');
        modifiedSecs.add(folderModifiedSecs);
        final rawList = await _fileIoApi.listDirectory(source, containerPath);
        final children = RawEntry.parseAll(rawList ?? const []);
        for (final child in children) {
          if (child.name.startsWith('System:')) continue;
          final childContainerPath = '$containerPath/${child.name}';
          final childArchivePath = '$archivePath/${child.name}';
          if (child.isDir) {
            await collect(
              childContainerPath,
              childArchivePath,
              child.modifiedSecs,
            );
          } else {
            srcPaths.add(
              source.isRawLocal
                  ? p.join(source.uri, childContainerPath)
                  : childContainerPath,
            );
            entryNames.add(childArchivePath);
            modifiedSecs.add(child.modifiedSecs);
            totalInputBytes += child.sizeBytes;
          }
        }
      }

      for (final item in items) {
        if (op.cancelRequested) throw const _CancelledException();
        if (item.isDir) {
          await collect(
            item.path,
            item.name,
            await _topLevelModifiedSecs(source, item),
          );
        } else {
          srcPaths.add(
            source.isRawLocal ? p.join(source.uri, item.path) : item.path,
          );
          entryNames.add(item.name);
          modifiedSecs.add(item.modifiedSecs);
          totalInputBytes += item.sizeBytes;
        }
      }

      if (op.cancelRequested) throw const _CancelledException();

      // Never finish silently without an archive: the person pasted one.
      if (srcPaths.isEmpty) {
        op._setError(op.l10n.failedToArchiveGeneric('Nothing to archive'));
        op._setStatus(FileOperationStatus.failed);
        return;
      }

      if (totalInputBytes > 0) {
        op._setArchiveTotalBytes(totalInputBytes);
      }

      if (split) {
        // Parts are never overwritten; refuse up front, with the name that is in the way.
        final rawSiblings = await _fileIoApi.listDirectory(dest, destDirPath);
        final clash = ArchiveService.existingSplitPartName(
          archiveName,
          format,
          RawEntry.parseAll(rawSiblings ?? const []).map((e) => e.name),
        );
        if (clash != null) {
          op._setError(
            op.l10n.failedToArchiveGeneric('"$clash" already exists'),
          );
          op._setStatus(FileOperationStatus.failed);
          return;
        }
      }

      await _fileIoApi.deleteFile(dest, destVaultPath);
      outputStarted = true;

      final ok = await ArchiveService.createArchive(
        format: format,
        srcPaths: srcPaths,
        entryNames: entryNames,
        modifiedSecs: modifiedSecs,
        srcUri: source.isLocalStorage ? source.uri : source.uri,
        destUri: dest.isLocalStorage ? dest.uri : dest.uri,
        destVaultPath: destVaultPath,
        destFilePath: dest.isRawLocal ? p.join(dest.uri, destVaultPath) : null,
        passphrase: passphrase,
        encryptFilenames: encryptFilenames,
        compressionLevel: compressionLevel.level,
        compressionMethod: compressionMethod.code,
        splitSizeBytes: split ? splitSizeBytes : null,
        opId: op.id,
      );

      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else if (ok) {
        // The originals are only removed once the archive is seen to be there
        // with content: the archiver's "ok" is not enough to take the only
        // copies away.
        if (!await _archiveOutputExists(dest, destDirPath, archiveName, split)) {
          op._setError(
            op.l10n.failedToArchiveGeneric('The archive was not written'),
          );
          op._setStatus(FileOperationStatus.failed);
        } else {
          op._setDoneCount(srcPaths.length);
          if (deleteSourceAfter) {
            for (final item in items) {
              await _deleteEntryRecursive(source, item.path, item.isDir);
            }
          }
          finishedOk = true;
          op._setStatus(FileOperationStatus.completed);
        }
      } else if (op.stopRequest == TransferStopReason.lock) {
        // Stopped by a lock: nothing was kept, and it starts from the
        // beginning when run again.
        op._setStatus(FileOperationStatus.interrupted);
      } else {
        op._setError(op.l10n.failedToArchiveGeneric('Create failed'));
        op._setStatus(FileOperationStatus.failed);
      }
    } on _CancelledException {
      op._setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else {
        op._setError(e.toString());
        op._setStatus(FileOperationStatus.failed);
      }
    } finally {
      _engineEvents.removeSplitJoinProgressListener(onProgress);
      op.removeListener(onOperationChanged);
      // Anything but a finished archive leaves a half-written file at the
      // output path: take it away while the vault is still mounted.
      if (outputStarted && !finishedOk) {
        try {
          await _fileIoApi.deleteFile(dest, destVaultPath);
        } catch (_) {
          partialLeft = true;
        }
      }
      await _finishArchiveRecord(
        op,
        manifest,
        writer,
        forwarder,
        finishedOk: finishedOk,
        keep: partialLeft,
      );
      _endBatches(guardedVolIds, interruptible: true);
      _publishVolumeContentChanged(op, dest.volId);
      if (deleteSourceAfter && source.volId != dest.volId) {
        _publishVolumeContentChanged(op, source.volId);
      }
      await _fileIoApi.clearCopyState(op.id);
      _unbindOperationListener(op);
      notifyListeners();
      _syncNotificationProgress();
      final done = op._runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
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

  /// Whether the archive just written is in [destDirPath] with content (see
  /// [archiveOutputPresent]). A listing that cannot be read counts as "not
  /// there": the originals stay.
  Future<bool> _archiveOutputExists(
    MountedContainer dest,
    String destDirPath,
    String archiveName,
    bool split,
  ) async {
    try {
      final raw = await _fileIoApi.listDirectory(dest, destDirPath);
      if (raw == null) return false;
      return archiveOutputPresent(
        archiveName: archiveName,
        split: split,
        siblings: [
          for (final e in RawEntry.parseAll(raw))
            (name: e.name, sizeBytes: e.sizeBytes),
        ],
      );
    } catch (_) {
      return false;
    }
  }

  /// Ends the note kept for an archive run. A finished run clears it; one that
  /// stopped keeps nothing, unless the half-written output could not be
  /// removed (then the note stays, so there is something to act on).
  Future<void> _finishArchiveRecord(
    FileOperation op,
    TransferManifest? manifest,
    TransferJournalWriter? writer,
    _ManifestForwarder? forwarder, {
    required bool finishedOk,
    required bool keep,
  }) async {
    if (manifest != null) {
      try {
        if (finishedOk) {
          for (final item in manifest.items) {
            for (final e in item.entries) {
              manifest.completeEntry(item, e);
            }
          }
          manifest.setPhase(TransferPhase.finished);
        } else {
          final reason = op.cancelRequested
              ? TransferStopReason.cancelled
              : op.stopRequest == TransferStopReason.lock
              ? TransferStopReason.lock
              : TransferStopReason.destinationFailing;
          manifest.setPhase(TransferPhase.stopped, stopReason: reason);
        }
      } catch (e) {
        VeLog.w(
          'FileOperationService',
          'archive record not settled: ${e.runtimeType}',
        );
      }
    }
    forwarder?.detach();
    if (writer != null) {
      try {
        await writer.finish(
          keep: keep && !op.cancelRequested && _operations.contains(op),
        );
      } catch (e) {
        VeLog.w(
          'FileOperationService',
          'journal finish failed: ${e.runtimeType}',
        );
      }
      _writers.remove(op.id);
    }
  }

  // ── Operation runner: Archive Extract ──────────────────────────────────────

  Future<void> _runArchiveExtract(
    FileOperation op,
    MountedContainer source,
    MountedContainer dest,
    String destDirPath,
    String archivePath,
    String archiveName,
    ArchiveContext archiveContext,
    List<String>? selectedEntryPaths,
    int totalEntries,
    String subPath,
    bool deleteArchiveAfter,
  ) async {
    op._runDone = Completer<void>();
    op._setStatus(FileOperationStatus.running);
    op._setActivity(op.l10n.fileOpExtractingArchive);

    void onProgress(SplitJoinProgress p) {
      if (p.opId != op.id) return;
      op._setImportProgress(
        done: p.bytesDone,
        total: totalEntries > 0 ? totalEntries : p.bytesDone,
        currentName: archiveName,
      );
    }

    _engineEvents.addSplitJoinProgressListener(onProgress);
    final guardedVolIds = <int>{
      if (!source.isLocalStorage) source.volId,
      if (!dest.isLocalStorage) dest.volId,
    };
    // A lock stops the extraction at once (the engine's cancel). What was
    // extracted stays: it is merged into a folder that may hold other files,
    // so nothing is removed, and the extraction starts from the beginning
    // when run again.
    var cancelSent = false;
    void onOperationChanged() {
      if (op.stopRequest == null || cancelSent) return;
      cancelSent = true;
      unawaited(_cancelNativeOperation(op.id, false, false).catchError((_) {}));
    }

    op.addListener(onOperationChanged);
    final barrier = _lockBarrier;
    if (barrier != null &&
        guardedVolIds.isNotEmpty &&
        (barrier.isLocking(source.uri) || barrier.isLocking(dest.uri))) {
      op._requestStop(TransferStopReason.lock);
    }
    _beginBatches(guardedVolIds, interruptible: true);

    final manifest = op.manifest;
    TransferJournalWriter? writer;
    _ManifestForwarder? forwarder;
    var finishedOk = false;

    try {
      if (manifest != null) {
        forwarder = _ManifestForwarder(op, manifest)..attach();
        writer = await _startJournal(op, manifest);
        manifest.setPhase(TransferPhase.running);
      }
      onOperationChanged();
      // Not enough room: say so now, instead of extracting until the destination is full and then failing.
      op._setActivity(op.l10n.fileOpCheckingSpace);
      final shortfall = await ArchiveService.extractSpaceShortfall(
        dest,
        archiveContext,
        selectedEntryPaths: selectedEntryPaths,
        subPath: subPath,
      );
      if (shortfall != null) {
        op._setError(
          op.l10n.fileOpNotEnoughSpace(
            formatBytes(shortfall.required),
            formatBytes(shortfall.free),
          ),
        );
        op._setStatus(FileOperationStatus.failed);
        return;
      }
      op._setActivity(op.l10n.fileOpExtractingArchive);
      // On a case-insensitive destination, entries whose names differ only
      // by case ("Notes.txt" / "notes.txt") would replace one another. When
      // that would happen, extract file by file under the renamed paths
      // (the later one becomes "notes (1).txt") instead of the bulk route.
      final caseSafePlan = isDestinationCaseSensitive(dest)
          ? null
          : ArchiveService.caseSafeExtractPlan(
              archiveContext,
              selectedEntryPaths: selectedEntryPaths,
              subPath: subPath,
            );
      if (caseSafePlan != null) {
        VeLog.d(
          'FileOperationService',
          'CASE_COLLISION archive extract: renaming colliding entries '
              '(${caseSafePlan.length} files extracted one by one)',
        );
      }

      final int count;
      if (caseSafePlan != null) {
        count = await ArchiveService.extractMappedToContainer(
          container: dest,
          archiveContext: archiveContext,
          destRelByEntryPath: caseSafePlan,
          targetDirInContainer: destDirPath,
          onProgress: (doneCount, currentPath) {
            op._setImportProgress(
              done: doneCount,
              total: totalEntries > 0 ? totalEntries : doneCount,
              currentName: currentPath,
            );
          },
          opId: op.id,
        );
      } else if (selectedEntryPaths != null && selectedEntryPaths.isNotEmpty) {
        count = await ArchiveService.extractSelectedToContainer(
          container: dest,
          archiveContext: archiveContext,
          entryPaths: selectedEntryPaths,
          targetDirInContainer: destDirPath,
          onProgress: (doneCount, currentPath) {
            op._setImportProgress(
              done: doneCount,
              total: totalEntries > 0 ? totalEntries : doneCount,
              currentName: currentPath,
            );
          },
          opId: op.id,
        );
      } else {
        count = await ArchiveService.extractAllToContainer(
          container: dest,
          archiveContext: archiveContext,
          targetDirInContainer: destDirPath,
          subPath: subPath,
          opId: op.id,
        );
      }

      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else if (count > 0 || totalEntries == 0) {
        op._setDoneCount(count);
        // A nested archive is an entry of another archive, not a file in
        // [source]: there is nothing at [archivePath] to delete.
        if (deleteArchiveAfter && !archiveContext.isNested) {
          await _deleteEntryRecursive(source, archivePath, false);
        }
        finishedOk = true;
        op._setStatus(FileOperationStatus.completed);
      } else if (op.stopRequest == TransferStopReason.lock) {
        op._setStatus(FileOperationStatus.interrupted);
      } else {
        op._setError(op.l10n.failedToExtractGeneric('Extract failed'));
        op._setStatus(FileOperationStatus.failed);
      }
    } on _CancelledException {
      op._setStatus(FileOperationStatus.cancelled);
    } on ArchiveNoSpaceException catch (e) {
      // The destination filled up although the check above passed (sizes are estimates, other writes may have
      // run meanwhile). What was extracted stays; the rest was not attempted.
      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else {
        op._setError('${op.l10n.fileOpDiskFull}: ${e.message}');
        op._setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else {
        op._setError(e.toString());
        op._setStatus(FileOperationStatus.failed);
      }
    } finally {
      archiveContext.releaseSource();
      _engineEvents.removeSplitJoinProgressListener(onProgress);
      op.removeListener(onOperationChanged);
      // A stopped extraction keeps no note: what it wrote is already in the
      // folder, and there is nothing to remove. (After a crash the note that
      // was kept while it ran is what is left.)
      await _finishArchiveRecord(
        op,
        manifest,
        writer,
        forwarder,
        finishedOk: finishedOk,
        keep: false,
      );
      _endBatches(guardedVolIds, interruptible: true);
      _publishVolumeContentChanged(op, dest.volId);
      if (deleteArchiveAfter && source.volId != dest.volId) {
        _publishVolumeContentChanged(op, source.volId);
      }
      await _fileIoApi.clearCopyState(op.id);
      _unbindOperationListener(op);
      notifyListeners();
      _syncNotificationProgress();
      final done = op._runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
  }

  // ── Operation runner: Import ──────────────────────────────────────────────

  Future<void> _runImport(
    FileOperation op,
    MountedContainer dest,
    Future<int> Function(int opId) performImport,
  ) async {
    op._runDone = Completer<void>();
    op._setStatus(FileOperationStatus.running);
    op._setActivity(op.l10n.fileOpImporting);

    // The per-file record: the engine reports the plan and each file's result,
    // the recorder turns them into the manifest.
    final manifest = op.manifest;
    final recorder = manifest == null ? null : TransferImportRecorder(manifest);
    final succeededItems = <int>{};
    TransferJournalWriter? writer;
    _ManifestForwarder? forwarder;

    void onProgress(ImportProgress p) {
      if (p.opId != op.id) return;
      op._setImportProgress(
        done: p.done,
        total: p.total,
        currentName: p.currentName,
        transferredBytes: p.transferredBytes,
        totalBytes: p.totalBytes,
      );
    }

    void onPlan(ImportPlanChunk chunk) {
      if (chunk.opId != op.id) return;
      recorder?.applyPlan(
        chunk.itemIndex,
        [
          for (final e in chunk.entries)
            (path: e.path, isDir: e.isDir, sizeBytes: e.sizeBytes),
        ],
        last: chunk.last,
      );
    }

    void onFiles(ImportFilesFinished results) {
      if (results.opId != op.id) return;
      recorder?.applyResults([
        for (final f in results.files)
          (
            itemIndex: f.itemIndex,
            srcRel: f.srcRel,
            isDir: f.isDir,
            success: f.success,
            errorCode: f.errorCode,
          ),
      ]);
    }

    void onItem(ImportItemFinished item) {
      if (item.opId != op.id || !item.success) return;
      final index = op.items.indexWhere((i) => i.path == item.sourceName);
      if (index >= 0) succeededItems.add(index);
    }

    // A lock stops an import by cancelling it in the engine: the file in
    // flight is given up and every file before it is kept (the engine commits
    // its write batch as it unwinds).
    var cancelSent = false;
    void onOperationChanged() {
      if (op.stopRequest == null || cancelSent) return;
      cancelSent = true;
      unawaited(
        _cancelNativeOperation(
          op.id,
          true,
          false,
        ).catchError((_) {}),
      );
    }

    _engineEvents.addImportProgressListener(onProgress);
    _engineEvents.addImportPlanListener(onPlan);
    _engineEvents.addImportFilesFinishedListener(onFiles);
    _engineEvents.addImportItemFinishedListener(onItem);
    op.addListener(onOperationChanged);

    // A lock of this vault is already under way: nothing is to be started.
    final barrier = _lockBarrier;
    if (barrier != null && !dest.isLocalStorage && barrier.isLocking(dest.uri)) {
      op._requestStop(TransferStopReason.lock);
    }
    final guardedVolIds = dest.isLocalStorage ? <int>{} : <int>{dest.volId};
    _beginBatches(guardedVolIds, interruptible: manifest != null);
    var outcome = ImportRunOutcome.completed;
    try {
      if (manifest != null) {
        forwarder = _ManifestForwarder(op, manifest)..attach();
        writer = await _startJournal(op, manifest);
        manifest.setPhase(TransferPhase.running);
      }
      onOperationChanged();
      final count = await performImport(op.id);
      final hasSuccessfulItem = op._itemStatuses.any(
        (item) => item.result == FileItemResult.success,
      );
      if (count > 0 || hasSuccessfulItem) {
        if (op._itemStatuses.length == 1 &&
            op._itemStatuses[0].result == FileItemResult.pending) {
          op._recordItemResult(0, FileItemResult.success);
        }
        op._setDoneCount(count);
        op._setStatus(
          op._itemStatuses.any((item) => item.result != FileItemResult.success)
              ? FileOperationStatus.completedWithErrors
              : FileOperationStatus.completed,
        );
      } else if (op._itemStatuses.any(
        (item) => item.result == FileItemResult.failed,
      )) {
        op._setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op._setStatus(FileOperationStatus.cancelled);
      }
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        op._setDoneCount(op._importDone);
        if (op.stopRequest == TransferStopReason.lock && !op.cancelRequested) {
          // Stopped by a lock, not by the person: what was imported stays,
          // and the record says what was not.
          outcome = ImportRunOutcome.stoppedForLock;
          op._setStatus(FileOperationStatus.interrupted);
        } else {
          outcome = ImportRunOutcome.cancelled;
          op._setStatus(FileOperationStatus.cancelled);
        }
      } else if (e.code == 'INSUFFICIENT_SPACE') {
        outcome = ImportRunOutcome.diskFull;
        final details = e.details;
        final needed = details is Map ? details['neededBytes'] as int? : null;
        final available = details is Map
            ? details['availableBytes'] as int?
            : null;
        op._setError(
          (needed != null && available != null)
              ? op.l10n.fileOpNotEnoughSpace(
                  formatBytes(needed),
                  formatBytes(available),
                )
              : e.message ?? e.toString(),
        );
        op._setStatus(FileOperationStatus.failed);
      } else {
        outcome = ImportRunOutcome.failed;
        op._setError(e.message ?? e.toString());
        op._setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      outcome = ImportRunOutcome.failed;
      op._setError(e.toString());
      op._setStatus(FileOperationStatus.failed);
    } finally {
      _engineEvents.removeImportProgressListener(onProgress);
      _engineEvents.removeImportPlanListener(onPlan);
      _engineEvents.removeImportFilesFinishedListener(onFiles);
      _engineEvents.removeImportItemFinishedListener(onItem);
      op.removeListener(onOperationChanged);
      // The engine has returned, so its write batch is committed: only now is
      // the record finished from what it reported.
      if (manifest != null) {
        try {
          recorder!.settle(outcome, succeededItems: succeededItems);
        } catch (e) {
          VeLog.w(
            'FileOperationService',
            'import record not settled: ${e.runtimeType}',
          );
        }
      }
      forwarder?.detach();
      if (writer != null && manifest != null) {
        final keep =
            !op.cancelRequested &&
            manifest.hasUnfinishedWork &&
            _operations.contains(op) &&
            _mayPersist(involvesVault: manifest.involvesVault);
        try {
          await writer.finish(keep: keep);
        } catch (e) {
          VeLog.w(
            'FileOperationService',
            'journal finish failed: ${e.runtimeType}',
          );
        }
        _writers.remove(op.id);
      }
      _endBatches(guardedVolIds, interruptible: manifest != null);
      _publishVolumeContentChanged(op, dest.volId);
      _unbindOperationListener(op);
      notifyListeners();
      _syncNotificationProgress();
      // Last: only now has the run fully stopped (record written, batch
      // closed), which is what a waiting lock request needs to know.
      final done = op._runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
  }

  // ── Operation runner: Export ──────────────────────────────────────────────

  Future<void> _runExport(
    FileOperation op,
    MountedContainer source,
    Future<int> Function(int opId) performExport,
  ) async {
    op._setStatus(FileOperationStatus.running);
    op._setActivity(op.l10n.fileOpExporting);

    void onProgress(ExportProgress p) {
      if (p.opId != op.id) return;
      op._setImportProgress(
        done: p.done,
        total: p.total,
        currentName: p.currentName,
        transferredBytes: p.transferredBytes,
        totalBytes: p.totalBytes,
      );
    }

    _engineEvents.addExportProgressListener(onProgress);
    final guardedVolIds = source.isLocalStorage ? <int>{} : <int>{source.volId};
    _beginBatches(guardedVolIds);
    try {
      final count = await performExport(op.id);
      if (count > 0) {
        if (op._itemStatuses.length == 1 &&
            op._itemStatuses[0].result == FileItemResult.pending) {
          op._recordItemResult(0, FileItemResult.success);
        }
        op._setDoneCount(count);
        op._setStatus(
          op.failCount > 0
              ? FileOperationStatus.completedWithErrors
              : FileOperationStatus.completed,
        );
      } else if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else if (op._itemStatuses.isNotEmpty &&
          op._itemStatuses.every((s) => s.result == FileItemResult.failed)) {
        op._setDoneCount(0);
        op._setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op._setStatus(FileOperationStatus.cancelled);
      }
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        op._setDoneCount(op._importDone);
        op._setStatus(FileOperationStatus.cancelled);
      } else {
        op._setError(e.message ?? e.toString());
        op._setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      op._setError(e.toString());
      op._setStatus(FileOperationStatus.failed);
    } finally {
      _engineEvents.removeExportProgressListener(onProgress);
      _endBatches(guardedVolIds);
      _unbindOperationListener(op);
      notifyListeners();
      _syncNotificationProgress();
    }
  }

  // ── Operation runner: Copy / Move ─────────────────────────────────────────

  Future<void> _run(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    ConflictPlan conflictPlan,
  ) async {
    final runnerT0 = PerfTrace.begin();
    PerfTrace.count('transfer.backend.vault_api');
    PerfTrace.count('transfer.items', op.items.length);
    var firstWritePending = true;
    void markFirstWrite() {
      if (!firstWritePending) return;
      firstWritePending = false;
      PerfTrace.end('transfer.time_to_first_write', runnerT0, slowMs: 500);
    }

    await _runTransferSession(op, src, dest, () async {
      op._setActivity(op.l10n.fileOpResolvingConflicts);
      final destListT0 = PerfTrace.begin();
      final existingRaw =
          await _fileIoApi.listDirectory(dest, op.destDirPath) ?? [];
      PerfTrace.end('transfer.runner_dest_list', destListT0, slowMs: 250);
      if (op.cancelRequested) throw const _CancelledException();

      // Names are compared the way the destination's policy says (see
      // namesAreCaseSensitive); the same fold is used for the existing-name
      // sets, the lookups and the ConflictPlan keys the sheet produced.
      final namesCaseSensitive = namesAreCaseSensitive(dest);
      String fold(String n) =>
          foldEntryName(n, caseSensitive: namesCaseSensitive);
      final existingNames = <String>{};
      final existingDirs = <String>{};
      for (final raw in existingRaw) {
        if (raw.startsWith('System:')) continue;
        final e = RawEntry.parse(raw);
        existingNames.add(fold(e.name));
        if (e.isDir) existingDirs.add(fold(e.name));
      }

      final resolved = <_ResolvedItem>[];

      // On a destination that treats "Notes" and "notes" as one name, two
      // selected items that differ only by case would land on the same
      // entry -- and every copy deletes its destination before writing, so
      // the later one would silently replace the earlier one. The second
      // and later such items are kept under a unique name instead
      // ("notes (1)"), the same outcome as choosing "keep both".
      final destCaseSensitive = isDestinationCaseSensitive(dest);
      final claimedDestLeaves = <String>{};

      final linkNamesByDir = <String, Set<String>>{};
      final resolveDestinationsT0 = PerfTrace.begin();
      for (final item in op.items) {
        // A move inside one container renames the link itself and keeps its
        // name; every other transfer writes the target's content as a new
        // file, which needs the target's extension (see [_copyNameFor]).
        final fileName = (op.isCut && src.volId == dest.volId)
            ? item.name
            : await _copyNameFor(src, item, linkNamesByDir);
        String destPath = op.destDirPath.isEmpty
            ? fileName
            : '${op.destDirPath}/$fileName';
        // Same container, same path as the item's current location. For a
        // *cut*, pasting back where the item already lives is a genuine
        // no-op -- nothing moves, so it's skipped outright below. For a
        // *copy*, it is NOT a no-op (the destination already has an entry
        // with this name -- itself), so this only short-circuits the cut
        // case; a same-path copy still goes through the normal conflict
        // handling below, where it needs its own care (see the
        // ConflictResolution.overwrite case).
        //
        // "Same entry" is decided on the real filesystem path when both
        // ends have one (see [_isSameEntry]): the same folder can be
        // mounted twice -- as a SAF storage location and as plain Local
        // Storage -- and then neither the volIds nor the paths match even
        // though both sides are literally the same file.
        final isSelfPath = await _isSameEntry(src, item.path, dest, destPath);

        if (op.isCut && isSelfPath) {
          resolved.add((
            item: item,
            destPath: destPath,
            skip: true,
            mergeOverwrite: false,
            overwrite: false,
            destIsDir: false,
          ));
          continue;
        }
        if (item.isDir &&
            await _isInsideEntry(src, item.path, dest, destPath)) {
          resolved.add((
            item: item,
            destPath: destPath,
            skip: true,
            mergeOverwrite: false,
            overwrite: false,
            destIsDir: false,
          ));
          continue;
        }

        bool mergeOverwrite = false;
        bool overwrite = false;
        bool destIsDir = false;
        if (existingNames.contains(fold(fileName))) {
          final resolution =
              conflictPlan[fold(fileName)] ?? ConflictResolution.keepBoth;
          destIsDir = existingDirs.contains(fold(fileName));

          switch (resolution) {
            case ConflictResolution.skip:
              resolved.add((
                item: item,
                destPath: destPath,
                skip: true,
                mergeOverwrite: false,
                overwrite: false,
                destIsDir: destIsDir,
              ));
              continue;
            case ConflictResolution.overwrite:
              if (isSelfPath) {
                // A same-folder copy "overwriting" the file it was
                // copied from has nothing to overwrite *with* --
                // destPath and the source are the same entry. The usual
                // overwrite path deletes destPath before the copy step
                // runs, which here would delete the only copy of the
                // file before ever reading it. There's nothing
                // meaningful to do to a file with an identical copy of
                // itself, so treat it as a no-op instead.
                resolved.add((
                  item: item,
                  destPath: destPath,
                  skip: true,
                  mergeOverwrite: false,
                  overwrite: false,
                  destIsDir: destIsDir,
                ));
                continue;
              }
              if (op.isCut && item.isDir && destIsDir) {
                mergeOverwrite = true;
              } else {
                overwrite = true;
              }
            case ConflictResolution.keepBoth:
              final unique = makeUniqueName(
                fileName,
                existingNames,
                caseSensitive: namesCaseSensitive,
              );
              existingNames.add(fold(unique));
              destPath = op.destDirPath.isEmpty
                  ? unique
                  : '${op.destDirPath}/$unique';
          }
        }

        if (!destCaseSensitive) {
          final leaf = destPath.split('/').last;
          if (!claimedDestLeaves.add(leaf.toLowerCase())) {
            // Names here are all lowercased: a destination that is
            // case-insensitive in fact is never case-sensitive by policy,
            // so `existingNames` is folded the same way.
            final taken = <String>{...existingNames, ...claimedDestLeaves};
            final unique = makeUniqueName(leaf, taken, caseSensitive: false);
            claimedDestLeaves.add(unique.toLowerCase());
            existingNames.add(unique.toLowerCase());
            destPath = op.destDirPath.isEmpty
                ? unique
                : '${op.destDirPath}/$unique';
            VeLog.d(
              'FileOperationService',
              'CASE_COLLISION top-level item '
                  '${VeLog.censorName(leaf)} differs only by case from an '
                  'earlier item on a case-insensitive destination; kept '
                  'under a unique name',
            );
          }
        }

        resolved.add((
          item: item,
          destPath: destPath,
          skip: false,
          mergeOverwrite: mergeOverwrite,
          overwrite: overwrite,
          destIsDir: destIsDir,
        ));
      }
      PerfTrace.end(
        'transfer.resolve_destinations',
        resolveDestinationsT0,
        slowMs: 500,
      );

      for (int i = 0; i < resolved.length; i++) {
        op._setResolvedDestName(i, resolved[i].destPath.split('/').last);
      }
      notifyListeners();

      if (op.cancelRequested) throw const _CancelledException();
      final sourceCheckT0 = PerfTrace.begin();
      final sourceCheckIndices = <int>[];
      final sourceCheckEntries = <({String path, bool isDir})>[];
      for (var index = 0; index < resolved.length; index++) {
        if (resolved[index].skip) continue;
        sourceCheckIndices.add(index);
        sourceCheckEntries.add((
          path: resolved[index].item.path,
          isDir: resolved[index].item.isDir,
        ));
      }
      final sourceCheckErrors = <int, Object>{};
      final sourceChecks = await _fileIoApi.entryExistsBatch(
        src,
        sourceCheckEntries,
        onError: (checkIndex, error) {
          sourceCheckErrors[sourceCheckIndices[checkIndex]] = error;
        },
      );
      final sourceExistsByIndex = List<bool>.filled(resolved.length, false);
      for (
        var checkIndex = 0;
        checkIndex < sourceCheckIndices.length;
        checkIndex++
      ) {
        sourceExistsByIndex[sourceCheckIndices[checkIndex]] =
            sourceChecks[checkIndex];
      }
      PerfTrace.end('transfer.source_exists', sourceCheckT0, slowMs: 250);
      final built = _buildManifest(
        op,
        src,
        dest,
        resolved,
        sourceExistsByIndex,
        sourceCheckErrors,
      );
      await _transferManifest(
        op,
        src,
        dest,
        built.manifest,
        markFirstWrite: markFirstWrite,
        overwriteFirst: built.overwriteFirst,
        safMoveFirst: built.safMoveFirst,
      );
    });
  }

  /// The shared frame of a copy/move run, fresh or resumed: batch guards (so
  /// a lock waits for, or stops, the transfer), native batch write, progress
  /// events, and tidy-up. [body] does the actual work.
  Future<void> _runTransferSession(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    Future<void> Function() body, {
    bool nativeIo = true,
  }) async {
    op._runDone = Completer<void>();
    op._setStatus(FileOperationStatus.running);
    // A lock of one of these vaults is under way (it has already asked the
    // running transfers to stop, so this one was not among them). Writing into
    // it now would be caught by the unmount: start nothing; the transfer stays
    // resumable, exactly as if the lock had arrived a moment later.
    final barrier = _lockBarrier;
    if (barrier != null &&
        (barrier.isLocking(src.uri) || barrier.isLocking(dest.uri))) {
      op._requestStop(TransferStopReason.lock);
    }

    void onCopyProgress(CopyProgress p) {
      if (p.opId != op.id) return;
      op._addTransferredBytes(p.bytesDelta);
    }

    if (nativeIo) _engineEvents.addCopyProgressListener(onCopyProgress);
    final guardedVolIds = <int>{
      if (!src.isLocalStorage) src.volId,
      if (!dest.isLocalStorage) dest.volId,
    };
    // Interruptible: a lock request is answered by stopping this transfer at
    // a safe boundary (see _quiesceForLock), not by refusing the lock.
    _beginBatches(guardedVolIds, interruptible: true);
    var nativeBatchStarted = false;
    try {
      if (nativeIo) {
        final batchWriteT0 = PerfTrace.begin();
        await _fileIoApi.beginBatchWrite(dest);
        PerfTrace.end('transfer.begin_batch_write', batchWriteT0, slowMs: 250);
        nativeBatchStarted = true;
      }
      await body();
    } on _CancelledException {
      op._setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      op._setError(e.toString());
      op._setStatus(FileOperationStatus.failed);
    } finally {
      _writeFailureStreak.remove(op.id);
      if (nativeIo) _engineEvents.removeCopyProgressListener(onCopyProgress);
      try {
        if (nativeIo) await _fileIoApi.clearCopyState(op.id);
      } finally {
        try {
          if (nativeBatchStarted) await _fileIoApi.endBatchWrite(dest);
          await _applyDirTimes(op, dest, rawLocal: !nativeIo);
        } finally {
          _endBatches(guardedVolIds, interruptible: true);
          _unbindOperationListener(op);
          notifyListeners();
          _syncNotificationProgress();
          // After the native batch is closed, so other views list the final state.
          _publishTransferContentChanged(
            op,
            sourceVolId: src.volId,
            destVolId: dest.volId,
          );
          // Last: only now has the run fully stopped (journal written, native
          // batch closed), which is what a waiting lock request needs to know.
          final done = op._runDone;
          if (done != null && !done.isCompleted) done.complete();
        }
      }
    }
  }

  static TransferEndpoint _endpointOf(MountedContainer c) => TransferEndpoint(
    uri: c.uri,
    displayName: c.displayName,
    isVault: !c.isLocalStorage,
  );

  /// Turns the resolved selection into the manifest: one item per selected
  /// file or folder. Which files are inside a folder is only known once it is
  /// planned (walked); this records what is already certain.
  ({
    TransferManifest manifest,
    Map<int, bool> overwriteFirst,
    Set<int> safMoveFirst,
  })
  _buildManifest(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    List<_ResolvedItem> resolved,
    List<bool> sourceExistsByIndex,
    Map<int, Object> sourceCheckErrors, {
    bool local = false,
  }) {
    final overwriteFirst = <int, bool>{}; // item index -> destination is a folder
    final safMoveFirst = <int>{};
    final items = <TransferItem>[];
    for (var idx = 0; idx < resolved.length; idx++) {
      final r = resolved[idx];
      final sameVolumeMove =
          op.isCut && src.volId == dest.volId && !r.mergeOverwrite;
      final safMove =
          sameVolumeMove &&
          _requiresSafMove(src, r.item.path, dest, r.destPath);
      // Plain device storage always tries a rename first and falls back to
      // copy-and-delete (another drive), so no item is rename-only there.
      final plainRename = !local && sameVolumeMove && !safMove;
      final live = !r.skip && sourceExistsByIndex[idx];
      // The old destination goes only when the item is reached, never up
      // front: a transfer that is cancelled or fails first must not have
      // deleted what it was going to replace.
      if (live && r.overwrite && (sameVolumeMove || local)) {
        overwriteFirst[idx] = r.destIsDir;
      }
      if (live && safMove) safMoveFirst.add(idx);
      items.add(
        TransferItem(
          index: idx,
          sourcePath: r.item.path,
          destPath: r.destPath,
          isDirectory: r.item.isDir,
          strategy: plainRename
              ? TransferStrategy.atomic
              : TransferStrategy.tree,
          removeSource: op.isCut,
          skipped: r.skip,
        ),
      );
    }
    final manifest = TransferManifest.create(
      source: _endpointOf(src),
      destination: _endpointOf(dest),
      destinationDir: op.destDirPath,
      isMove: op.isCut,
      items: items,
      // Journaled when a vault is involved, or when the person keeps records
      // of local copies too; only where recovery has been switched on (never
      // in the decoy shell).
      trackChanges: _mayPersist(
        involvesVault: !src.isLocalStorage || !dest.isLocalStorage,
      ),
    );
    for (var idx = 0; idx < resolved.length; idx++) {
      final r = resolved[idx];
      final item = manifest.item(idx);
      final kind = r.item.isDir
          ? TransferEntryKind.directory
          : TransferEntryKind.file;
      if (r.skip) {
        op._recordItemResult(idx, FileItemResult.skipped);
        continue;
      }
      if (!sourceExistsByIndex[idx]) {
        manifest.setPlan(item, [
          TransferEntry.failedAtPlanning(
            relPath: '',
            kind: kind,
            reason: TransferFailureReason.sourceMissing,
          ),
        ]);
        op._recordItemResult(
          idx,
          FileItemResult.failed,
          errorMessage:
              sourceCheckErrors[idx]?.toString() ??
              op.l10n.bookmarkTargetMissing,
        );
        continue;
      }
      if (item.strategy == TransferStrategy.atomic) {
        manifest.setPlan(item, [
          TransferEntry(
            relPath: '',
            kind: kind,
            modifiedSecs: r.item.modifiedSecs,
          ),
        ]);
      }
    }
    op._manifest = manifest;
    return (
      manifest: manifest,
      overwriteFirst: overwriteFirst,
      safMoveFirst: safMoveFirst,
    );
  }

  /// Walks every item that is not planned yet and records each file in it.
  /// False when a lock request stopped the walk: nothing is lost, the items
  /// left are planned when the transfer is resumed.
  Future<bool> _planManifest(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    TransferManifest manifest,
    TransferBackend backend,
    Set<int> deferred,
  ) async {
    final planner = _plannerFor(op, dest, backend);
    try {
      for (final item in manifest.items) {
        if (item.skipped || item.isPlanned || deferred.contains(item.index)) {
          continue;
        }
        final selected = op.items[item.index];
        await planner.planItem(
          manifest,
          item,
          knownSize: selected.sizeBytes,
          modifiedSecs: await _topLevelModifiedSecs(src, selected),
        );
      }
    } on TransferAbortedException {
      if (op.cancelRequested) throw const _CancelledException();
      return false;
    }
    return true;
  }

  TransferPlanner _plannerFor(
    FileOperation op,
    MountedContainer dest,
    TransferBackend backend,
  ) => TransferPlanner(
    reader: backend,
    names: _VaultNamePolicy(_fileIoApi, dest),
    shouldStop: () =>
        op.cancelRequested || op.stopRequest != null || op._abortInFlight,
  );

  /// Plans (if needed) and runs [manifest], then settles the operation's
  /// status from what the manifest says happened.
  Future<void> _transferManifest(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    TransferManifest manifest, {
    void Function()? markFirstWrite,
    Map<int, bool> overwriteFirst = const {},
    Set<int> safMoveFirst = const {},
  }) async {
    op._manifest = manifest;
    final backend = _backendFor(op, src, dest);
    final control = _OperationRunControl(op);
    // Consumed as items are reached; a resumed run never deletes again.
    final replaceFirst = Map<int, bool>.of(overwriteFirst);
    final forwarder = _ManifestForwarder(op, manifest)..attach();
    TransferJournalWriter? writer;
    try {
      final planned = await _planManifest(
        op,
        src,
        dest,
        manifest,
        backend,
        safMoveFirst,
      );
      op._setTotalBytes(manifest.totalBytes);

      // Plain device storage never had a pre-check; running out of space is
      // still caught as it happens (see LocalTransferBackend.isDiskFullError).
      if (planned && !_rawLocalOps.contains(op.id)) {
        // The space check now comes from the plan, which is exact: the same
        // walk that lists the files measured them. On a resume only what is
        // left has to fit.
        op._setActivity(op.l10n.fileOpCheckingSpace);
        final requiredBytes = max(0, manifest.remainingBytes);
        final freeSpaceT0 = PerfTrace.begin();
        final spaceInfo = await _fileIoApi.getSpaceInfo(dest);
        PerfTrace.end('transfer.free_space_check', freeSpaceT0, slowMs: 250);
        final freeBytes =
            (spaceInfo != null && spaceInfo.length > 1 && spaceInfo[1] >= 0)
            ? spaceInfo[1]
            : null;
        if (freeBytes != null &&
            !fitsWithinSpaceSafetyMargin(requiredBytes, freeBytes)) {
          op._setError(
            op.l10n.fileOpNotEnoughSpace(
              formatBytes(requiredBytes),
              formatBytes(freeBytes),
            ),
          );
          op._setStatus(FileOperationStatus.failed);
          notifyListeners();
          return;
        }
      }

      writer = await _startJournal(op, manifest);

      if (planned) {
        final journal = writer;
        final executor = TransferExecutor(
          manifest: manifest,
          backend: backend,
          control: control,
          // Before the originals of a move go, what has been copied is
          // written to the journal, so a crash right after cannot leave a
          // record that still says the copy was running.
          checkpoint: journal == null ? null : () => journal.flush(),
        );
        final planner = _plannerFor(op, dest, backend);
        try {
          await executor.runAll(
            manifest.items,
            concurrency: _maxConcurrentItems,
            handleItem: (item) => _handleSpecialItem(
              op,
              src,
              dest,
              manifest,
              planner,
              item,
              overwriteFirst: replaceFirst,
              safMoveFirst: safMoveFirst,
              markFirstWrite: markFirstWrite,
            ),
            onItemDone: (item, outcome) {
              op._syncItem(item);
              if (outcome == TransferItemOutcome.cancelled) {
                op._recordItemResult(
                  item.index,
                  FileItemResult.skipped,
                  errorMessage: op.l10n.statusCancelled,
                );
              }
            },
          );
        } catch (e) {
          // One item blowing up must not hide what the others did: the
          // manifest is settled, so the status below is still accurate.
          VeLog.e(
            'FileOperationService',
            'Unexpected exception escaped batch item handling: '
                '${e.runtimeType}',
          );
        }
      } else {
        manifest.setPhase(
          TransferPhase.stopped,
          stopReason: TransferStopReason.lock,
        );
      }

      op._syncItemsFromManifest();
      _applyFinalStatus(op, manifest);
    } finally {
      forwarder.detach();
      if (writer != null) {
        // Keep what a later session could still finish; drop the rest. A
        // cancelled transfer is abandoned on purpose.
        // An operation the person (or a lock) already removed from the list
        // must not leave a journal behind that nothing would ever delete.
        final keep =
            !op.cancelRequested &&
            manifest.hasUnfinishedWork &&
            _operations.contains(op) &&
            _mayPersist(involvesVault: manifest.involvesVault);
        try {
          await writer.finish(keep: keep);
        } catch (e) {
          VeLog.w('FileOperationService', 'journal finish failed: ${e.runtimeType}');
        }
        _writers.remove(op.id);
      }
    }
  }

  /// Items that are not copied file by file: a rename (atomic), a native SAF
  /// move, and the delete-first step of an overwriting rename. Returns null
  /// when the item should go through the normal copy.
  Future<TransferItemOutcome?> _handleSpecialItem(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    TransferManifest manifest,
    TransferPlanner planner,
    TransferItem item, {
    required Map<int, bool> overwriteFirst,
    required Set<int> safMoveFirst,
    void Function()? markFirstWrite,
  }) async {
    markFirstWrite?.call();
    final selected = op.items[item.index];
    final kind = item.isDirectory
        ? TransferEntryKind.directory
        : TransferEntryKind.file;
    final local = _rawLocalOps.contains(op.id);

    // An overwrite replaces the old destination, but only now that the item
    // is actually reached (see _buildManifest). Done once: a map entry is
    // consumed, so a retried item never deletes a second time.
    final destIsDir = overwriteFirst.containsKey(item.index)
        ? overwriteFirst.remove(item.index)
        : null;
    if (destIsDir != null) {
      if (local) {
        await _deleteLocalRecursive(_resolveLocal(dest.uri, item.destPath));
      } else {
        await _deleteEntryRecursive(dest, item.destPath, destIsDir);
      }
    }

    if (item.strategy == TransferStrategy.atomic) {
      final entry = item.entryAt(0);
      op._setActivity(op.l10n.fileOpMovingName(selected.name));
      manifest.beginEntry(item, entry);
      var ok = false;
      try {
        ok = await _fileIoApi.renameFile(src, item.sourcePath, item.destPath);
      } catch (_) {
        ok = false;
      }
      if (ok) {
        manifest.completeEntry(item, entry);
        return TransferItemOutcome.completed;
      }
      manifest.failEntry(item, entry, TransferFailureReason.moveFailed);
      return TransferItemOutcome.failed;
    }

    if (item.isPlanned) {
      // Plain device storage: a move on one drive is a rename (instant, no
      // bytes copied). Only for an item nothing has been done to yet.
      if (local &&
          item.removeSource &&
          item.entries.every((e) => e.state == TransferEntryState.pending) &&
          await _tryLocalRename(src, dest, item)) {
        var moved = 0;
        for (final e in item.entries) {
          manifest.completeEntry(item, e, bytes: e.isFile ? e.sizeBytes : null);
          if (e.isFile) moved += e.sizeBytes;
        }
        manifest.markSourceRemoved(item);
        if (moved > 0) op._addTransferredBytes(moved);
        return TransferItemOutcome.completed;
      }
      return null;
    }

    if (item.removeSource && safMoveFirst.contains(item.index)) {
      op._setActivity(op.l10n.fileOpMovingName(selected.name));
      var ok = false;
      try {
        ok = await _fileIoApi.moveSafEntry(src, item.sourcePath, item.destPath);
      } catch (_) {
        ok = false;
      }
      if (ok) {
        final entry = TransferEntry(
          relPath: '',
          kind: kind,
          modifiedSecs: selected.modifiedSecs,
        );
        manifest.setPlan(item, [entry]);
        manifest.beginEntry(item, entry);
        manifest.completeEntry(item, entry);
        manifest.markSourceRemoved(item);
        return TransferItemOutcome.completed;
      }
    }

    // Not a rename or native move (or that did not work): copy it, which first
    // needs its files listed.
    try {
      await planner.planItem(
        manifest,
        item,
        knownSize: selected.sizeBytes,
        modifiedSecs: await _topLevelModifiedSecs(src, selected),
      );
    } on TransferAbortedException {
      return op.cancelRequested
          ? TransferItemOutcome.cancelled
          : TransferItemOutcome.interrupted;
    }
    op._setTotalBytes(manifest.totalBytes);
    return null;
  }

  /// Settles the operation's status from what the manifest recorded.
  void _applyFinalStatus(FileOperation op, TransferManifest manifest) {
    if (op.cancelRequested ||
        manifest.stopReason == TransferStopReason.cancelled) {
      op._setStatus(FileOperationStatus.cancelled);
      return;
    }
    if (manifest.phase == TransferPhase.stopped) {
      switch (manifest.stopReason) {
        case TransferStopReason.diskFull:
          op._setError(op.l10n.fileOpDiskFullKept);
          op._setStatus(FileOperationStatus.diskFull);
        case TransferStopReason.destinationFailing:
          op._setError(op.l10n.fileOpDestinationFailing);
          op._setStatus(FileOperationStatus.interrupted);
        case TransferStopReason.lock:
        case TransferStopReason.processEnded:
        case TransferStopReason.cancelled:
        case null:
          op._setStatus(FileOperationStatus.interrupted);
      }
      return;
    }
    if (op.failCount > 0 || manifest.failedFiles > 0) {
      op._setStatus(FileOperationStatus.completedWithErrors);
    } else {
      op._setStatus(FileOperationStatus.completed);
    }
  }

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
      op._retargetDestination(uri: dest.uri, displayName: dest.displayName);
    } else if (op.destUri != dest.uri) {
      return false;
    }
    final verify =
        retargetDestination ||
        op.isRestored ||
        op.manifest?.stopReason == TransferStopReason.processEnded;
    op._rebind(sourceVolId: source.volId, destVolId: dest.volId);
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

  Future<void> _resumeRun(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest, {
    required bool verifyCompleted,
  }) => _runTransferSession(
    op,
    src,
    dest,
    // Copies between plain device folders go through dart:io, not the native
    // engine (a restored one is registered as such in _addRestored).
    nativeIo: !_rawLocalOps.contains(op.id),
    () async {
    final manifest = op.manifest!;
    op._setActivity(op.l10n.fileOpCheckingSpace);
    final backend = _backendFor(op, src, dest);
    try {
      await TransferResumePreparer.prepare(
        manifest,
        backend,
        names: _VaultNamePolicy(_fileIoApi, dest),
        verifyCompleted: verifyCompleted,
        shouldStop: () =>
            op.cancelRequested || op.stopRequest != null || op._abortInFlight,
      );
    } on TransferAbortedException {
      if (op.cancelRequested) throw const _CancelledException();
      manifest.setPhase(
        TransferPhase.stopped,
        stopReason: TransferStopReason.lock,
      );
      op._syncItemsFromManifest();
      _applyFinalStatus(op, manifest);
      return;
    }
    op._syncItemsFromManifest();
    await _transferManifest(op, src, dest, manifest);
  });

  // ── Journal ───────────────────────────────────────────────────────────────

  Future<TransferJournalStore?> _openJournalStore() async {
    if (!_recoveryEnabled) return null;
    final opener = _journalStoreOpener;
    if (opener == null) return null;
    return _journalStore ??= await opener();
  }

  Future<TransferJournalWriter?> _startJournal(
    FileOperation op,
    TransferManifest manifest,
  ) async {
    // trackChanges was fixed when the manifest was built; the setting may have
    // been switched off since, so the rule is asked again.
    if (!manifest.trackChanges ||
        !_mayPersist(involvesVault: manifest.involvesVault)) {
      return null;
    }
    final store = await _openJournalStore();
    if (store == null) return null;
    final writer = TransferJournalWriter(store: store, manifest: manifest);
    final ok = await writer.start();
    if (!ok) {
      VeLog.w(
        'FileOperationService',
        'transfer journal unavailable; this transfer cannot be resumed '
            'after the app is closed',
      );
    }
    _writers[op.id] = writer;
    return writer;
  }

  // ── Operation runner: Local Transfer ──────────────────────────────────────

  Future<void> _runLocal(
    FileOperation op,
    MountedContainer source,
    MountedContainer dest,
    ConflictPlan conflictPlan,
  ) async {
    final runnerT0 = PerfTrace.begin();
    PerfTrace.count('transfer.backend.local');
    PerfTrace.count('transfer.items', op.items.length);
    _rawLocalOps.add(op.id);
    var firstWritePending = true;
    void markFirstWrite() {
      if (!firstWritePending) return;
      firstWritePending = false;
      PerfTrace.end('transfer.time_to_first_write', runnerT0, slowMs: 500);
    }

    await _runTransferSession(op, source, dest, nativeIo: false, () async {
      op._setActivity(op.l10n.fileOpResolvingConflicts);
      final destListT0 = PerfTrace.begin();
      final destDirAbs = _resolveLocal(dest.uri, op.destDirPath);
      final destDir = Directory(destDirAbs);
      final existingEntities = await destDir.exists()
          ? await destDir.list(followLinks: false).toList()
          : const <FileSystemEntity>[];
      PerfTrace.end('transfer.local_dest_list', destListT0, slowMs: 250);
      final existingNames = <String>{};
      final existingDirs = <String>{};
      for (final entity in existingEntities) {
        final name = p.basename(entity.path).toLowerCase();
        existingNames.add(name);
        if (entity is Directory) existingDirs.add(name);
      }

      // Destination paths are relative to the destination root, like every
      // path in the manifest; absolute ones are only used for comparisons.
      String relative(String name) =>
          op.destDirPath.isEmpty ? name : '${op.destDirPath}/$name';

      final resolved = <_ResolvedItem>[];
      for (final item in op.items) {
        final fileName = item.name;
        final srcAbs = _resolveLocal(source.uri, item.path);
        String destName = fileName;
        String destAbs = p.join(destDirAbs, fileName);
        // See the matching comment in _run: same-path is only a no-op for
        // a *cut*. A same-path *copy* still needs the normal conflict
        // handling below (and its own care in the overwrite case).
        final isSelfPath = srcAbs == destAbs;

        _ResolvedItem skipped() => (
          item: item,
          destPath: relative(destName),
          skip: true,
          mergeOverwrite: false,
          overwrite: false,
          destIsDir: false,
        );

        if (op.isCut && isSelfPath) {
          resolved.add(skipped());
          continue;
        }
        if (item.isDir && p.isWithin(srcAbs, destAbs)) {
          resolved.add(skipped());
          continue;
        }

        var overwrite = false;
        var destIsDir = false;
        if (existingNames.contains(fileName.toLowerCase())) {
          final resolution =
              conflictPlan[fileName.toLowerCase()] ??
              ConflictResolution.keepBoth;
          switch (resolution) {
            case ConflictResolution.skip:
              resolved.add(skipped());
              continue;
            case ConflictResolution.overwrite:
              if (isSelfPath) {
                // Same self-overwrite hazard as _run: the destination is
                // the source file itself here, so deleting it before the
                // copy step would destroy the only copy before it's
                // ever read. No-op instead.
                resolved.add(skipped());
                continue;
              }
              overwrite = true;
              destIsDir = existingDirs.contains(fileName.toLowerCase());
            case ConflictResolution.keepBoth:
              final unique = makeUniqueName(fileName, existingNames);
              existingNames.add(unique.toLowerCase());
              destName = unique;
              destAbs = p.join(destDirAbs, unique);
          }
        }
        resolved.add((
          item: item,
          destPath: relative(destName),
          skip: false,
          mergeOverwrite: false,
          overwrite: overwrite,
          destIsDir: destIsDir,
        ));
      }

      for (int i = 0; i < resolved.length; i++) {
        op._setResolvedDestName(i, resolved[i].destPath.split('/').last);
      }
      notifyListeners();
      if (op.cancelRequested) throw const _CancelledException();

      // Verify source existence before modifying destination!
      final sourceExists = <bool>[];
      for (final r in resolved) {
        if (r.skip) {
          sourceExists.add(false);
          continue;
        }
        final srcAbs = _resolveLocal(source.uri, r.item.path);
        sourceExists.add(
          r.item.isDir
              ? await Directory(srcAbs).exists()
              : await File(srcAbs).exists(),
        );
      }

      final built = _buildManifest(
        op,
        source,
        dest,
        resolved,
        sourceExists,
        const {},
        local: true,
      );
      await _transferManifest(
        op,
        source,
        dest,
        built.manifest,
        markFirstWrite: markFirstWrite,
        overwriteFirst: built.overwriteFirst,
      );
    });
  }

  String _resolveLocal(String rootPath, String relativePath) =>
      relativePath.isEmpty ? rootPath : p.join(rootPath, relativePath);

  // ── Physical identity of entries ──────────────────────────────────────────
  //
  // Local Storage, a SAF folder added as a storage location, and a second
  // entry for that same folder can all show one set of files while having
  // different volIds / URIs. Everything below answers "is this the same file
  // on disk?" so a copy never deletes or truncates its own source.

  /// Canonical real path of each local/SAF container's root, by container URI.
  /// null = no real path exists (cloud/virtual provider, or a vault).
  final Map<String, String?> _physicalRootCache = {};

  Future<String?> _physicalRoot(MountedContainer c) async {
    if (!c.isLocalStorage) return null;
    if (_physicalRootCache.containsKey(c.uri)) return _physicalRootCache[c.uri];
    final root = await _fileIoApi.getRealPath(c);
    _physicalRootCache[c.uri] = root;
    return root;
  }

  Future<String?> _physicalPath(MountedContainer c, String relPath) async {
    final root = await _physicalRoot(c);
    if (root == null) return null;
    final rel = relPath
        .replaceAll('\\', '/')
        .split('/')
        .where((s) => s.isNotEmpty);
    return rel.isEmpty ? root : p.joinAll([root, ...rel]);
  }

  /// SAF rename only changes an entry's leaf name. Moving it between folders
  /// needs DocumentsContract.moveDocument, with copy-and-delete as fallback.
  bool _requiresSafMove(
    MountedContainer src,
    String srcPath,
    MountedContainer dest,
    String destPath,
  ) {
    if (!src.isSafStorage || !dest.isSafStorage || src.uri != dest.uri) {
      return false;
    }
    String parentOf(String path) {
      final parent = p.posix.dirname(path);
      return parent == '.' ? '' : parent;
    }

    return parentOf(srcPath) != parentOf(destPath);
  }

  /// True when ([a], [aPath]) and ([b], [bPath]) are the same entry.
  Future<bool> _isSameEntry(
    MountedContainer a,
    String aPath,
    MountedContainer b,
    String bPath,
  ) async {
    final pa = await _physicalPath(a, aPath);
    final pb = await _physicalPath(b, bPath);
    // Real paths, when both sides have one, are authoritative.
    if (pa != null && pb != null) return p.equals(pa, pb);
    // Otherwise the container-level identity: same vault slot, or the same
    // tree URI of a provider that has no real path (e.g. a cloud drive added
    // twice). The same Dart-side rule the check used before.
    if (a.volId == b.volId && aPath == bPath) return true;
    if (a.isSafStorage && b.isSafStorage && a.uri == b.uri) {
      String clean(String s) =>
          p.posix.normalize(s).replaceAll(RegExp(r'^/+|/+$'), '');
      return clean(aPath) == clean(bPath);
    }
    return false;
  }

  /// True when ([b], [bPath]) lies strictly inside the folder ([a], [aPath]).
  Future<bool> _isInsideEntry(
    MountedContainer a,
    String aPath,
    MountedContainer b,
    String bPath,
  ) async {
    final pa = await _physicalPath(a, aPath);
    final pb = await _physicalPath(b, bPath);
    if (pa != null && pb != null) return p.isWithin(pa, pb);
    return a.volId == b.volId && bPath.startsWith('$aPath/');
  }

  /// The source time of a top-level item. Files and folders that arrive with
  /// one use it as is; a folder that arrived without one (some entry points
  /// build their clipboard items from a path only) is looked up in its
  /// parent's listing. Only top-level folders are looked up: everything
  /// below them comes with its time from the listing already being read.
  Future<int> _topLevelModifiedSecs(
    MountedContainer src,
    ClipboardItem item,
  ) async {
    if (!item.isDir || item.modifiedSecs > 0) return item.modifiedSecs;
    try {
      final cut = item.path.lastIndexOf('/');
      final parent = cut < 0 ? '' : item.path.substring(0, cut);
      final name = cut < 0 ? item.path : item.path.substring(cut + 1);
      final raw = await _fileIoApi.listDirectory(src, parent);
      for (final line in raw ?? const <String>[]) {
        if (line.startsWith('System:')) continue;
        final entry = RawEntry.parse(line);
        if (entry.name == name) return entry.modifiedSecs;
      }
    } catch (_) {
      // No time to carry over; the folder is still copied.
    }
    return 0;
  }

  /// Stamps the folders [op] has created, deepest first, with the time each had
  /// at the source. They come from the manifest, so a resumed run (or one
  /// restored after a restart) stamps the folders an earlier run created too,
  /// after the files it added to them. Best effort: a backend that cannot set a
  /// folder's time (a storage-access-framework tree, for one) leaves it as it
  /// was written, and never fails the transfer.
  Future<void> _applyDirTimes(
    FileOperation op,
    MountedContainer dest, {
    required bool rawLocal,
  }) async {
    final dirTimes = op.manifest?.createdFolderTimes();
    if (dirTimes == null || dirTimes.isEmpty) return;
    int depth(String path) => '/'.allMatches(path).length;
    final ordered = [...dirTimes]
      ..sort((a, b) => depth(b.path).compareTo(depth(a.path)));
    for (final d in ordered) {
      try {
        if (rawLocal) {
          await setLocalPathLastModified(
            _resolveLocal(dest.uri, d.path),
            DateTime.fromMillisecondsSinceEpoch(d.secs * 1000),
          );
        } else {
          await _fileIoApi.setLastModifiedTime(dest, d.path, d.secs);
        }
      } catch (_) {
        // See above.
      }
    }
  }

  // ── Backends ──────────────────────────────────────────────────────────────

  TransferBackend _backendFor(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
  ) => _rawLocalOps.contains(op.id)
      ? _localBackendFor(op, src, dest)
      : _VaultTransferBackend(this, op, src, dest);

  LocalTransferBackend _localBackendFor(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
  ) => LocalTransferBackend(
    resolveSource: (rel) => _resolveLocal(src.uri, rel),
    resolveDest: (rel) => _resolveLocal(dest.uri, rel),
    control: _OperationRunControl(op),
    onBytes: op._addTransferredBytes,
  );

  /// Renames [item] into place. False when that is not possible (another
  /// drive, a non-empty folder in the way, ...): the caller copies instead.
  Future<bool> _tryLocalRename(
    MountedContainer src,
    MountedContainer dest,
    TransferItem item,
  ) async {
    try {
      final from = _resolveLocal(src.uri, item.sourcePath);
      final to = _resolveLocal(dest.uri, item.destPath);
      await Directory(p.dirname(to)).create(recursive: true);
      DateTime? folderModified;
      if (item.isDirectory) {
        try {
          folderModified = (await Directory(from).stat()).modified;
        } on FileSystemException {
          folderModified = null;
        }
        await Directory(from).rename(to);
      } else {
        await File(from).rename(to);
      }
      // Reapply after the rename, so the folder keeps its time even on
      // filesystems that update a moved directory's metadata.
      if (folderModified != null) {
        try {
          await setLocalPathLastModified(to, folderModified);
        } on FileSystemException {
          // The move itself is fine; only its timestamp is not carried over.
        }
      }
      return true;
    } on FileSystemException {
      return false;
    }
  }

  // ── Lock barrier ──────────────────────────────────────────────────────────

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
      op._requestStop(TransferStopReason.lock);
    }
    if (await _allStopped(running, _lockGrace)) return true;

    // Too slow: give up on the file in flight. It is removed and goes back to
    // pending, to be copied from the beginning when the transfer is resumed.
    for (final op in running) {
      op._requestAbortInFlight();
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

  Future<bool> _allStopped(List<FileOperation> ops, Duration timeout) async {
    final pending = <Future<void>>[
      for (final op in ops)
        if (op._runDone != null && !op._runDone!.isCompleted)
          op._runDone!.future,
    ];
    if (pending.isEmpty) return true;
    try {
      await Future.wait(pending).timeout(timeout);
      return true;
    } on TimeoutException {
      return false;
    }
  }

  // ── Journal ───────────────────────────────────────────────────────────────

  /// Forgets everything kept about [op]: listener, bookkeeping and journal.
  void _forget(FileOperation op) {
    _unbindOperationListener(op);
    _dismissWhenRefreshed.remove(op.id);
    _destRefreshSettled.remove(op.id);
    _rawLocalOps.remove(op.id);
    _writeFailureStreak.remove(op.id);
    _discardJournal(op);
  }

  void _discardJournal(FileOperation op) {
    final id = op.manifest?.id;
    final store = _journalStore;
    if (id == null || store == null) return;
    unawaited(store.delete(id).catchError((_) {}));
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

  void _addRestored(TransferManifest manifest, AppLocalizations l10n) {
    final op = FileOperation._internal(
      id: _nextId++,
      isCut: manifest.isMove,
      sourceVolId: _detachedVolId,
      sourceDisplayName: manifest.source.displayName,
      destVolId: _detachedVolId,
      destDisplayName: manifest.destination.displayName,
      destDirPath: manifest.destinationDir,
      items: [
        for (final item in manifest.items)
          ClipboardItem(
            path: item.sourcePath,
            isDir: item.isDirectory,
            sizeBytes: item.entries
                .where((e) => e.isFile)
                .fold<int>(0, (sum, e) => sum + e.sizeBytes),
          ),
      ],
      sourceUri: manifest.source.uri,
      destUri: manifest.destination.uri,
      manifest: manifest,
      isDelete: manifest.isDelete,
      isImport: manifest.isImport,
      isArchiveCreate: manifest.isArchiveCreate,
      isArchiveExtract: manifest.isArchiveExtract,
      archiveName: manifest.isArchiveCreate
          ? p.basename(manifest.destinationDir)
          : null,
      l10n: l10n,
      cancelNativeOperation: _cancelNativeOperation,
      createdAt: manifest.createdAt,
    );
    op._restored = true;
    // A copy between plain device folders ran through dart:io the first time
    // and does so again; one that touched a vault or a storage-access
    // (content://) location goes through the engine.
    if (!manifest.involvesVault &&
        !manifest.source.uri.startsWith('content://') &&
        !manifest.destination.uri.startsWith('content://')) {
      _rawLocalOps.add(op.id);
    }
    for (final item in manifest.items) {
      op._setResolvedDestName(item.index, item.destPath.split('/').last);
      if (item.skipped) {
        op._recordItemResult(item.index, FileItemResult.skipped);
      }
    }
    op._syncItemsFromManifest();
    if (!manifest.isDelete &&
        !manifest.isImport &&
        !manifest.isArchiveCreate &&
        !manifest.isArchiveExtract) {
      op._setTotalBytes(manifest.totalBytes);
      op._addTransferredBytes(manifest.completedBytes);
    }
    op._setStatus(FileOperationStatus.interrupted);
    _operations.add(op);
  }

  Future<void> _deleteLocalRecursive(String path) async {
    final type = await FileSystemEntity.type(path);
    if (type == FileSystemEntityType.directory) {
      await Directory(path).delete(recursive: true);
    } else if (type != FileSystemEntityType.notFound) {
      await File(path).delete();
    }
  }

  // ── Operation runner: Delete ──────────────────────────────────────────────

  /// Deletes in a vault go through a manifest: every file and folder is listed
  /// first, then removed children-first with each removal recorded, so a lock
  /// (which stops the delete at a safe boundary instead of being refused) or a
  /// crash shows exactly what is gone and what is left, and a resume removes
  /// only what remains.
  Future<void> _runDelete(FileOperation op, MountedContainer container) async {
    if (container.isLocalStorage) {
      return _runDeleteLocal(op, container);
    }
    await _runDeleteSession(op, container, () async {
      op._setActivity(op.l10n.fileOpDeleting);
      final manifest = _buildDeleteManifest(op, container);
      op._manifest = manifest;
      final backend = _VaultTransferBackend(this, op, container, container);
      if (!await _planDelete(op, manifest, backend)) return;
      await _runDeleteManifest(
        op,
        manifest,
        backend,
        verifySizes: false, // the plan was made moments ago
      );
    });
  }

  /// Runs what is left of a stopped or partly failed delete.
  Future<void> _resumeDelete(FileOperation op, MountedContainer container) =>
      _runDeleteSession(op, container, () async {
        op._setActivity(op.l10n.fileOpDeleting);
        final manifest = op.manifest!;
        final backend = _VaultTransferBackend(this, op, container, container);
        final planner = _deletePlannerFor(op, backend);
        try {
          // A folder that could not be listed is looked at again first.
          for (final item in manifest.items) {
            if (item.isPlanned) await planner.replanFailedFolders(manifest, item);
          }
        } on TransferAbortedException {
          if (op.cancelRequested) throw const _CancelledException();
          _stopDeleteForLock(op, manifest);
          return;
        }
        manifest.prepareForRetry();
        op._syncItemsFromManifest();
        if (!await _planDelete(op, manifest, backend)) return;
        await _runDeleteManifest(
          op,
          manifest,
          backend,
          // Time has passed: a file that is not the size that was listed may
          // be something made since, and is left alone.
          verifySizes: true,
        );
      });

  TransferManifest _buildDeleteManifest(
    FileOperation op,
    MountedContainer container,
  ) {
    final endpoint = _endpointOf(container);
    return TransferManifest.create(
      source: endpoint,
      destination: endpoint,
      destinationDir: op.destDirPath,
      isMove: false,
      isDelete: true,
      items: [
        for (var i = 0; i < op.items.length; i++)
          TransferItem(
            index: i,
            sourcePath: op.items[i].path,
            destPath: op.items[i].path,
            isDirectory: op.items[i].isDir,
          ),
      ],
      trackChanges: _mayPersist(involvesVault: true),
    );
  }

  TransferPlanner _deletePlannerFor(
    FileOperation op,
    TransferBackend backend,
  ) => TransferPlanner(
    reader: backend,
    names: const TransferKeepNames(),
    shouldStop: () =>
        op.cancelRequested || op.stopRequest != null || op._abortInFlight,
  );

  /// Lists the items that are not listed yet. False when a lock stopped it
  /// first (nothing was deleted; the record says so and is resumable).
  Future<bool> _planDelete(
    FileOperation op,
    TransferManifest manifest,
    TransferBackend backend,
  ) async {
    final planner = _deletePlannerFor(op, backend);
    try {
      for (final item in manifest.items) {
        if (item.skipped || item.isPlanned) continue;
        final selected = op.items[item.index];
        await planner.planItem(
          manifest,
          item,
          knownSize: selected.sizeBytes,
          modifiedSecs: selected.modifiedSecs,
        );
      }
    } on TransferAbortedException {
      if (op.cancelRequested) throw const _CancelledException();
      _stopDeleteForLock(op, manifest);
      return false;
    }
    return true;
  }

  void _stopDeleteForLock(FileOperation op, TransferManifest manifest) {
    manifest.setPhase(
      TransferPhase.stopped,
      stopReason: TransferStopReason.lock,
    );
    op._syncItemsFromManifest();
    _applyFinalStatus(op, manifest);
  }

  Future<void> _runDeleteManifest(
    FileOperation op,
    TransferManifest manifest,
    TransferBackend backend, {
    required bool verifySizes,
  }) async {
    final forwarder = _ManifestForwarder(op, manifest)..attach();
    TransferJournalWriter? writer;
    try {
      writer = await _startJournal(op, manifest);
      final executor = TransferDeleteExecutor(
        manifest: manifest,
        backend: backend,
        control: _OperationRunControl(op),
        verifySizes: verifySizes,
        onEntryDone: (item, e) => op._recordDeletedEntry(
          (e.relPath.isEmpty ? item.sourcePath : e.relPath).split('/').last,
        ),
      );
      try {
        await executor.runAll(
          manifest.items,
          onItemDone: (item, outcome) {
            op._syncItem(item);
            if (outcome == TransferItemOutcome.cancelled) {
              op._recordItemResult(
                item.index,
                FileItemResult.skipped,
                errorMessage: op.l10n.statusCancelled,
              );
            }
          },
        );
      } catch (e) {
        // The manifest is settled either way, so the status below is accurate.
        VeLog.e(
          'FileOperationService',
          'Unexpected exception escaped delete handling: ${e.runtimeType}',
        );
      }
      op._syncItemsFromManifest();
      _applyFinalStatus(op, manifest);
    } finally {
      forwarder.detach();
      if (writer != null) {
        final keep =
            !op.cancelRequested &&
            manifest.hasUnfinishedWork &&
            _operations.contains(op) &&
            _mayPersist(involvesVault: manifest.involvesVault);
        try {
          await writer.finish(keep: keep);
        } catch (e) {
          VeLog.w('FileOperationService', 'journal finish failed: ${e.runtimeType}');
        }
        _writers.remove(op.id);
      }
    }
  }

  /// The wrapper of a vault delete: a lock does not wait for it or fail
  /// because of it, it stops it at a safe boundary (see [_quiesceForLock]).
  Future<void> _runDeleteSession(
    FileOperation op,
    MountedContainer container,
    Future<void> Function() body,
  ) async {
    op._runDone = Completer<void>();
    op._setStatus(FileOperationStatus.running);
    // A lock of this vault is already under way: start nothing.
    final barrier = _lockBarrier;
    if (barrier != null && barrier.isLocking(container.uri)) {
      op._requestStop(TransferStopReason.lock);
    }
    final guardedVolIds = <int>{container.volId};
    _beginBatches(guardedVolIds, interruptible: true);
    var nativeBatchStarted = false;
    try {
      await _fileIoApi.beginBatchDelete(container);
      nativeBatchStarted = true;
      await body();
    } on _CancelledException {
      op._setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      op._setError(e.toString());
      op._setStatus(FileOperationStatus.failed);
    } finally {
      try {
        if (nativeBatchStarted) await _fileIoApi.endBatchDelete(container);
      } finally {
        _endBatches(guardedVolIds, interruptible: true);
        _unbindOperationListener(op);
        notifyListeners();
        _syncNotificationProgress();
        // After the native batch is closed, so other views list the final state.
        _publishVolumeContentChanged(op, container.volId);
        // Last: only now has the run fully stopped (journal written, batch
        // closed), which is what a waiting lock request needs to know.
        final done = op._runDone;
        if (done != null && !done.isCompleted) done.complete();
      }
    }
  }

  Future<void> _runDeleteLocal(
    FileOperation op,
    MountedContainer container,
  ) async {
    op._setStatus(FileOperationStatus.running);
    op._setActivity(op.l10n.fileOpDeleting);
    try {
      for (int i = 0; i < op.items.length; i++) {
        if (op.cancelRequested) {
          op._recordItemResult(i, FileItemResult.skipped);
          continue;
        }
        final item = op.items[i];
        try {
          final ok = await _fileIoApi.deleteFile(container, item.path);
          if (ok) {
            op._recordItemResult(i, FileItemResult.success);
          } else {
            op._recordItemResult(
              i,
              FileItemResult.failed,
              errorMessage: op.l10n.fileOpDeleteFailed,
            );
          }
        } catch (_) {
          op._recordItemResult(
            i,
            FileItemResult.failed,
            errorMessage: op.l10n.fileOpDeleteFailed,
          );
        }
      }
      if (op.cancelRequested) {
        op._setStatus(FileOperationStatus.cancelled);
      } else if (op.failCount > 0) {
        op._setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op._setStatus(FileOperationStatus.completed);
      }
    } catch (e) {
      op._setError(e.toString());
      op._setStatus(FileOperationStatus.failed);
    } finally {
      _unbindOperationListener(op);
      notifyListeners();
      _syncNotificationProgress();
      _publishVolumeContentChanged(op, container.volId);
    }
  }

  /// Whether [dest] genuinely cannot take [neededBytes] more.
  ///
  /// With readable free space this is a plain comparison. When free space
  /// can't be read (null: unsupported backend, or the volume itself failing
  /// the query) the destination's root is probed instead: a destination that
  /// can't even be listed is a broken volume, not a full one. If it lists
  /// fine, the pre-existing "failed write == disk full" behaviour applies.
  Future<bool> _destinationLacksSpace(
    MountedContainer dest,
    int neededBytes,
  ) async {
    try {
      final info = await _fileIoApi.getSpaceInfo(dest);
      if (info == null || info.length < 2 || info[1] < 0) {
        return await _fileIoApi.canListDirectory(dest, '');
      }
      return !fitsWithinSpaceSafetyMargin(neededBytes, info[1]);
    } catch (_) {
      return true;
    }
  }

  /// Copies one file between containers and returns the number of bytes now
  /// at the destination. Returns only once the file is complete and, for a
  /// vault, committed: nothing here is "done" while still buffered.
  ///
  /// Failures are thrown as [TransferException]s (with a stable reason), a
  /// cancel or forced stop as [TransferAbortedException]. A partial
  /// destination file is left for the executor to remove (it knows whether
  /// that worked), but never reported as copied.
  Future<int> _transferFile(
    FileOperation op,
    MountedContainer src,
    MountedContainer dest,
    TransferFileJob job,
    Map<String, int> written,
  ) async {
    final srcPath = job.sourcePath;
    final destPath = job.destPath;
    final modifiedSecs = job.modifiedSecs;
    bool stopping() => op.cancelRequested || op._abortInFlight;

    final leaf = destPath.split('/').last;
    op._setActivity(
      op.isCut
          ? op.l10n.fileOpMovingName(leaf)
          : op.l10n.fileOpCopyingName(leaf),
    );
    final copyStopwatch = Stopwatch()..start();
    var readMicros = 0;
    var writeMicros = 0;
    var chunkCount = 0;
    // Until the destination is about to be replaced, a failure leaves whatever
    // is at that path as it was; it is then reported as such, so the executor
    // does not "clean up" a file this attempt never wrote (the person's own
    // file, or the source itself).
    var touchedDestination = false;
    try {
      final size = await _fileIoApi.getFileSize(src, srcPath);
      if (size < 0) throw await _sourceUnavailable(src, srcPath);
      if (size == 0) {
        if (!await _fileIoApi.entryExists(src, srcPath, isDir: false)) {
          throw const TransferSourceMissingException();
        }
        // A storage-access provider reports 0 for an empty file and also when
        // it gives no size at all. Treating the second as "empty" would write
        // an empty copy and, for a move, delete the original. Such a file is
        // failed here, before anything at the destination is touched.
        if (src.isSafStorage) {
          final content = await probeSourceContent(
            (offset, length) =>
                _fileIoApi.readFileChunk(src, srcPath, offset, length),
          );
          if (content != SourceContent.empty) {
            throw const TransferException(
              TransferFailureReason.unreadableSource,
            );
          }
        }
      }

      // Last line of defence, right in front of the delete below: if the
      // destination is the source (same real file reached through two
      // different mounts), deleting it first would destroy the only copy
      // before it is ever read. _run already skips such items up front;
      // this covers anything that slips past (e.g. children of a folder).
      if (await _isSameEntry(src, srcPath, dest, destPath)) {
        VeLog.w(
          'FileOperationService',
          'SELF_COPY source and destination are the same file '
              '${VeLog.censorName(srcPath.split('/').last)}; left untouched',
        );
        // A "move" would delete the source next, and it is the only copy.
        if (op.isCut) {
          throw const TransferException(
            TransferFailureReason.copyFailed,
            null,
            true,
          );
        }
        op._addTransferredBytes(size);
        return size;
      }

      touchedDestination = true;
      await _fileIoApi.deleteFile(dest, destPath);

      if (size == 0) {
        final ok = await _fileIoApi.writeFileChunk(
          dest,
          destPath,
          0,
          Uint8List(0),
        );
        if (!ok) throw await _destinationRefused(op, dest, 0);
        await _finalizeWrite(dest, destPath);
        await _stampModified(dest, destPath, modifiedSecs);
        written[destPath] = 0;
        return 0;
      }

      final beforeCredited = op.transferredBytes;
      final directCopied = await _fileIoApi.copyFile(
        src,
        srcPath,
        dest,
        destPath,
        opId: op.id,
      );
      if (directCopied) {
        await _stampModified(dest, destPath, modifiedSecs);
        if (src.isLocalStorage || dest.isLocalStorage) {
          // The Local Storage fast path VaultFileIoApi.copyFile takes here
          // (writeBackFile/decryptFile's single raw-path native call) is
          // supposed to stream real CopyProgressBridge chunk events for
          // this file the same way a vault<->vault copy does, at least
          // for folder-vault formats (gocryptfs/Cryptomator/CryFS) --
          // raw disk-image formats (VeraCrypt/LUKS/BitLocker/VHD) and
          // Local Storage <-> Local Storage have no per-chunk hook at
          // all. Guessing which case applies from the *other* side's
          // format used to decide whether to credit this file's bytes
          // here -- but that guess is exactly the kind of assumption
          // about native internals that's easy to get wrong (or that
          // silently goes stale if a format's progress support changes),
          // and getting it wrong in the "assumed streamed" direction
          // means transferredBytes permanently undershoots totalBytes:
          // the progress bar stalls on this file and never recovers.
          //
          // Measuring instead of guessing sidesteps that entirely: check
          // how much onCopyProgress actually credited *for this specific
          // file* (transferredBytes before vs. after the native call),
          // and top up whatever's still missing against this file's
          // known size.
          final streamedForThisFile = op.transferredBytes - beforeCredited;
          final remaining = size - streamedForThisFile;
          if (remaining > 0) {
            op._addTransferredBytes(remaining);
          }
        }
        return await _confirmWritten(op, dest, destPath, size, written);
      }

      // A native copy that returns false because the person cancelled, or a
      // lock is forcing the transfer to stop, is that stop and not a failure.
      if (stopping()) throw const TransferAbortedException();

      // The native vault-to-SAF path already attempted a sequential stream.
      // Retrying it through offset-based SAF chunks is unsupported by some
      // cloud providers and can turn their generic write failure into a false
      // "disk full" result.
      if (dest.isSafStorage && !src.isLocalStorage) {
        throw const TransferException(TransferFailureReason.copyFailed);
      }

      int offset = 0;
      while (offset < size) {
        if (stopping()) throw const TransferAbortedException();
        final chunkLen = min(size - offset, _chunkSize);
        final readSw = Stopwatch()..start();
        final chunk = await _fileIoApi.readFileChunk(
          src,
          srcPath,
          offset,
          chunkLen,
        );
        readMicros += readSw.elapsedMicroseconds;
        if (chunk == null || chunk.isEmpty) {
          throw const TransferException(TransferFailureReason.unreadableSource);
        }
        final writeSw = Stopwatch()..start();
        final ok = await _fileIoApi.writeFileChunk(
          dest,
          destPath,
          offset,
          chunk,
        );
        writeMicros += writeSw.elapsedMicroseconds;
        if (!ok) {
          if (stopping()) throw const TransferAbortedException();
          throw await _destinationRefused(op, dest, chunk.length, offset);
        }
        offset += chunk.length;
        chunkCount++;
        op._addTransferredBytes(chunk.length);
      }
      await _finalizeWrite(dest, destPath);
      await _stampModified(dest, destPath, modifiedSecs);
      _writeFailureStreak.remove(op.id);
      return await _confirmWritten(op, dest, destPath, size, written);
    } on TransferAbortedException {
      if (touchedDestination) rethrow;
      throw const TransferAbortedException(destinationUntouched: true);
    } on TransferException catch (e) {
      // A plain failure before the destination was touched is flagged so; the
      // specific kinds (source missing, disk full) say what they mean already.
      if (!touchedDestination && e.runtimeType == TransferException) {
        throw TransferException(e.reason, e.detail, true);
      }
      rethrow;
    } catch (e) {
      throw TransferException(
        TransferFailureReason.copyFailed,
        e.runtimeType.toString(),
        !touchedDestination,
      );
    } finally {
      copyStopwatch.stop();
      if (chunkCount > 0) {
        final totalMs = copyStopwatch.elapsedMilliseconds;
        final readMs = readMicros / 1000;
        final writeMs = writeMicros / 1000;
        VeLog.d(
          'FileOperationService',
          'INTRA_VAULT_COPY dest=${VeLog.censorName(destPath.split('/').last)} '
              'chunks=$chunkCount chunkSize=$_chunkSize totalMs=$totalMs '
              'readMs=${readMs.toStringAsFixed(0)} writeMs=${writeMs.toStringAsFixed(0)} '
              'otherMs=${(totalMs - readMs - writeMs).toStringAsFixed(0)}',
        );
      }
    }
  }

  /// Why a source file could not be read: gone, or present but unreadable.
  Future<TransferException> _sourceUnavailable(
    MountedContainer src,
    String srcPath,
  ) async {
    var exists = false;
    try {
      exists = await _fileIoApi.entryExists(src, srcPath, isDir: false);
    } catch (_) {
      exists = false;
    }
    return exists
        ? const TransferException(TransferFailureReason.unreadableSource)
        : const TransferSourceMissingException();
  }

  /// A failed write is not necessarily a full destination: the native layer
  /// only reports success/failure, so an I/O error, a failed close or a volume
  /// in a bad state all arrive here too. Only call it "disk full" (which
  /// stops the whole transfer) when the destination really lacks the space.
  /// Several failures in a row stop the transfer too: continuing would only
  /// create more failed entries.
  Future<TransferException> _destinationRefused(
    FileOperation op,
    MountedContainer dest,
    int chunkLength, [
    int offset = 0,
  ]) async {
    if (await _destinationLacksSpace(dest, chunkLength)) {
      return const TransferDiskFullException();
    }
    VeLog.w(
      'FileOperationService',
      'DEST_WRITE_FAILED with free space available '
          'offset=$offset chunk=$chunkLength',
    );
    final streak = (_writeFailureStreak[op.id] ?? 0) + 1;
    _writeFailureStreak[op.id] = streak;
    if (streak >= _maxWriteFailureStreak) {
      return const TransferDestinationFailingException();
    }
    return const TransferException(TransferFailureReason.destinationWriteFailed);
  }

  /// Commits a buffered write. A vault keeps what it was given in memory until
  /// this succeeds, so a false answer means the file is NOT safely written and
  /// must not count as copied (a move would then delete the only good copy).
  /// Plain device storage writes straight through: nothing to commit.
  Future<void> _finalizeWrite(MountedContainer dest, String destPath) async {
    if (dest.isLocalStorage) return;
    final ok = await _lifecycleApi.finishWrite(dest, destPath);
    if (!ok) {
      throw const TransferException(TransferFailureReason.destinationWriteFailed);
    }
  }

  Future<void> _stampModified(
    MountedContainer dest,
    String destPath,
    int modifiedSecs,
  ) async {
    if (modifiedSecs <= 0) return;
    try {
      await _fileIoApi.setLastModifiedTime(dest, destPath, modifiedSecs);
    } catch (_) {
      // The copy is fine; only its timestamp is not carried over.
    }
  }

  /// The size the destination reports for the finished file (what a later
  /// check compares against), falling back to what was sent where it cannot
  /// say. For a MOVE a file whose size is not the source's is not trusted: the
  /// original is only removed once it is certain the copy is whole, so a short
  /// copy fails the file and the original stays.
  Future<int> _confirmWritten(
    FileOperation op,
    MountedContainer dest,
    String destPath,
    int sourceSize,
    Map<String, int> written,
  ) async {
    var reported = -1;
    try {
      reported = await _fileIoApi.getFileSize(dest, destPath);
    } catch (_) {
      reported = -1;
    }
    // A storage-access provider can report 0 for a file it was just given, with
    // no size recorded yet. Reading the file settles it, so a move is not
    // refused for a copy that is whole.
    if (reported == 0 && sourceSize > 0 && dest.isSafStorage) {
      final whole = await hasExactlyBytes(
        (offset, length) =>
            _fileIoApi.readFileChunk(dest, destPath, offset, length),
        sourceSize,
      );
      if (whole) reported = sourceSize;
    }
    if (op.isCut && reported >= 0 && reported != sourceSize) {
      VeLog.w(
        'FileOperationService',
        'MOVE_SIZE_MISMATCH source=$sourceSize destination=$reported; '
            'the original is kept',
      );
      throw const TransferException(TransferFailureReason.copyFailed);
    }
    final bytes = reported >= 0 ? reported : sourceSize;
    written[destPath] = bytes;
    return bytes;
  }

  // ── Recursive delete ──────────────────────────────────────────────────────

  Future<bool> _deleteEntryRecursive(
    MountedContainer container,
    String path,
    bool isDir, {
    FileOperation? op,
  }) async {
    if (op != null && op.cancelRequested) throw const _CancelledException();
    if (!isDir) {
      try {
        final ok = await _fileIoApi.deleteFile(container, path);
        if (ok) op?._recordDeletedEntry(path.split('/').last);
        return ok;
      } catch (_) {
        return false;
      }
    }

    List<String> children;
    try {
      children = await _fileIoApi.listDirectory(container, path) ?? [];
    } catch (_) {
      try {
        final ok = await _fileIoApi.deleteFile(container, path);
        if (ok) op?._recordDeletedEntry(path.split('/').last);
        return ok;
      } catch (_) {
        return false;
      }
    }

    bool allOk = true;
    for (final entry in children) {
      if (entry.startsWith('System:')) continue;
      final e = RawEntry.parse(entry);
      final ok = await _deleteEntryRecursive(
        container,
        '$path/${e.name}',
        e.isDir,
        op: op,
      );
      if (!ok) allOk = false;
    }

    try {
      final deletedSelf = await _fileIoApi.deleteFile(container, path);
      if (deletedSelf) op?._recordDeletedEntry(path.split('/').last);
      return deletedSelf && allOk;
    } catch (_) {
      return false;
    }
  }
}

// ── Transfer adapters ───────────────────────────────────────────────────────
//
// The transfer logic itself (planning, running, retrying, journaling) lives in
// lib/data/transfer and knows nothing of Flutter or the native layer. These
// classes are the thin glue that lets it work on a mounted container.

/// Reads the operation's cancel / stop / forced-stop flags as the transfer
/// code polls them.
class _OperationRunControl implements TransferRunControl {
  _OperationRunControl(this._op);

  final FileOperation _op;

  @override
  bool get cancelRequested => _op.cancelRequested;

  @override
  TransferStopReason? get stopReason => _op.stopRequest;

  @override
  bool get abortInFlight => _op._abortInFlight;
}

/// Name clashes at the destination, using the destination's own rules (some
/// file systems ignore case, vault formats differ).
class _VaultNamePolicy implements TransferNamePolicy {
  _VaultNamePolicy(this._io, this._dest);

  final VaultFileIoApi _io;
  final MountedContainer _dest;

  @override
  bool get destinationCaseSensitive => isDestinationCaseSensitive(_dest);

  @override
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  ) async {
    // Every name a renamed child must avoid: its siblings in the source
    // (they are about to be written too) and what is already there.
    final caseSensitive = destinationCaseSensitive;
    String fold(String n) => foldEntryName(n, caseSensitive: caseSensitive);
    final taken = <String>{for (final n in sourceChildNames) fold(n)};
    final existing = await _io.listDirectory(_dest, destFolderPath);
    for (final line in existing ?? const <String>[]) {
      if (line.startsWith('System:')) continue;
      taken.add(fold(RawEntry.parse(line).name));
    }
    return taken;
  }

  @override
  String uniqueName(String name, Set<String> takenFolded) =>
      FileOperationService.makeUniqueName(
        name,
        takenFolded,
        caseSensitive: destinationCaseSensitive,
      );
}

/// Hands changes of the manifest on to the operation's listeners, so the
/// progress UI follows every file, at most ten times a second.
class _ManifestForwarder {
  _ManifestForwarder(this._op, this._manifest);

  final FileOperation _op;
  final TransferManifest _manifest;
  static const Duration _minGap = Duration(milliseconds: 100);
  DateTime? _last;
  bool _attached = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    _manifest.addListener(_onChanged);
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    _manifest.removeListener(_onChanged);
    _op._touch(); // whatever the throttle swallowed last
  }

  void _onChanged() {
    final now = DateTime.now();
    final last = _last;
    if (last != null && now.difference(last) < _minGap) return;
    _last = now;
    _op._touch();
  }
}

/// A transfer between mounted containers (vaults, SAF, device storage)
/// through the native file API.
class _VaultTransferBackend implements TransferBackend {
  _VaultTransferBackend(this._service, this._op, this._src, this._dest);

  final FileOperationService _service;
  final FileOperation _op;
  final MountedContainer _src;
  final MountedContainer _dest;

  VaultFileIoApi get _io => _service._fileIoApi;

  /// Bytes written per destination file in this run, for destinations that
  /// cannot report a size afterwards (some SAF providers).
  final Map<String, int> _written = {};

  @override
  Future<List<TransferSourceEntry>?> listSource(String path) async {
    try {
      final raw = await _io.listDirectory(_src, path);
      if (raw == null) return null;
      final out = <TransferSourceEntry>[];
      for (final line in raw) {
        if (line.startsWith('System:')) continue;
        final e = RawEntry.parse(line);
        out.add(
          TransferSourceEntry(
            name: e.name,
            isDirectory: e.isDir,
            sizeBytes: e.sizeBytes,
            modifiedSecs: e.modifiedSecs,
          ),
        );
      }
      return out;
    } catch (_) {
      return null; // reported as an unreadable folder, not a failed transfer
    }
  }

  @override
  Future<void> createDirectory(
    String destPath, {
    required int modifiedSecs,
  }) async {
    var ok = false;
    try {
      ok = await _io.createDirectory(_dest, destPath);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      // Also false when the folder already exists (merging into it): only a
      // folder that is still not there is a failure.
      var exists = false;
      try {
        exists = await _io.entryExists(_dest, destPath, isDir: true);
      } catch (_) {
        exists = false;
      }
      if (!exists) {
        throw const TransferException(
          TransferFailureReason.destinationWriteFailed,
        );
      }
    }
    // Its time is stamped when the run is over (see [_applyDirTimes]): the
    // files written into the folder would move it again.
  }

  @override
  Future<int> copyFile(TransferFileJob job) =>
      _service._transferFile(_op, _src, _dest, job, _written);

  @override
  Future<bool> removeDestination(
    String destPath, {
    required bool isDirectory,
  }) async {
    if (isDirectory) {
      // Never delete a folder at the destination: a backend may remove it
      // with everything inside. Only report whether it is gone already.
      return !await _entryPresent(_dest, destPath, isDir: true);
    }
    try {
      if (await _io.deleteFile(_dest, destPath)) {
        _written.remove(destPath);
        return true;
      }
    } catch (_) {
      // Fall through to the check below.
    }
    return !await _entryPresent(_dest, destPath, isDir: false);
  }

  @override
  Future<int?> destinationSize(String destPath) async {
    try {
      final size = await _io.getFileSize(_dest, destPath);
      // A storage-access provider can report 0 for a file it holds in full,
      // with no size recorded. Where the file is known to have been written at
      // a size, reading it settles which it is, so the size that was confirmed
      // when it was written is the size seen now.
      if (size == 0 && _dest.isSafStorage) {
        final known = _written[destPath];
        if (known != null &&
            known > 0 &&
            await hasExactlyBytes(
              (offset, length) =>
                  _io.readFileChunk(_dest, destPath, offset, length),
              known,
            )) {
          return known;
        }
      }
      if (size >= 0) return size;
      // Some providers cannot report a size. The file counts as there, at the
      // size it was written, if it is listed.
      final known = _written[destPath];
      if (known != null &&
          await _io.entryExists(_dest, destPath, isDir: false)) {
        return known;
      }
    } catch (_) {
      // Unknown: the caller treats the file as not (properly) there.
    }
    return null;
  }

  @override
  Future<bool> sourceExists(String path, {required bool isDirectory}) async {
    // Unknown (an error) counts as "still there": the safe direction, since
    // "gone" lets the caller skip removing something.
    return _entryPresent(_src, path, isDir: isDirectory);
  }

  @override
  Future<bool> deleteSource(
    String sourcePath, {
    required bool isDirectory,
  }) async {
    try {
      if (await _io.deleteFile(_src, sourcePath)) return true;
    } catch (_) {
      // Fall through to the check below.
    }
    return !await _entryPresent(_src, sourcePath, isDir: isDirectory);
  }

  Future<bool> _entryPresent(
    MountedContainer container,
    String path, {
    required bool isDir,
  }) async {
    try {
      return await _io.entryExists(container, path, isDir: isDir);
    } catch (_) {
      return true;
    }
  }
}
