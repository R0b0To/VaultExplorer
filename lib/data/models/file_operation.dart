library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/bounded_semaphore.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/listener_registry.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/archive_models.dart';
import 'package:vaultexplorer/data/models/clipboard_item.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/data/services/transfer_journal_app.dart';
import 'package:vaultexplorer/data/transfer/local_transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_executor.dart';
import 'package:vaultexplorer/data/transfer/transfer_delete_executor.dart';
import 'package:vaultexplorer/data/transfer/archive_output_check.dart';
import 'package:vaultexplorer/data/transfer/transfer_import_recorder.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';
import 'package:vaultexplorer/data/transfer/transfer_lock_barrier.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/data/transfer/transfer_persist_policy.dart';
import 'package:vaultexplorer/data/transfer/transfer_planner.dart';
import 'package:vaultexplorer/data/transfer/transfer_size_probe.dart';
import 'package:vaultexplorer/core/providers/transfer_lock_barrier_provider.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part '../services/file_operation_service.dart';
part 'file_operation.g.dart';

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

// ── Operation status ──────────────────────────────────────────────────────────

enum FileOperationStatus {
  /// Queued but not yet running (space check / conflict resolution pending).
  pending,

  /// Actively copying/moving items.
  running,

  /// Finished with no errors.
  completed,

  /// Finished but some items failed.
  completedWithErrors,

  /// Aborted by the user before it started.
  cancelled,

  /// Stopped mid-operation because the destination ran out of space. Files
  /// already copied are kept; the rest can be resumed once space is freed.
  diskFull,

  /// Stopped part-way on purpose or by circumstance: a vault was locked, the
  /// destination kept refusing writes, or the app was closed. Files already
  /// copied stay where they are and the originals are untouched; the rest can
  /// be resumed.
  interrupted,

  /// Unexpected error that prevented the operation from starting.
  failed,
}

// ── Per-item result ───────────────────────────────────────────────────────────

enum FileItemResult { pending, success, skipped, failed }

@immutable
class FileItemStatus {
  final ClipboardItem item;
  final FileItemResult result;
  final String? errorMessage;

  const FileItemStatus({
    required this.item,
    this.result = FileItemResult.pending,
    this.errorMessage,
  });

  FileItemStatus copyWith({FileItemResult? result, String? errorMessage}) =>
      FileItemStatus(
        item: item,
        result: result ?? this.result,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

// ── Conflict resolution plan ──────────────────────────────────────────────────

enum ConflictResolution { skip, overwrite, keepBoth }

/// Maps a destination leaf-name (lowercased) to the chosen resolution.
/// Built by the conflict-resolution UI before the operation starts.
typedef ConflictPlan = Map<String, ConflictResolution>;

// ── FileOperation ─────────────────────────────────────────────────────────────

class FileOperation extends ChangeNotifier {
  // ── Identity ───────────────────────────────────────────────────────────────

  final int id;
  final bool isCut;

  /// Native volume ids. They are recycled every time a vault is mounted, so
  /// an operation that outlives a lock is identified by [sourceUri] /
  /// [destUri] and these are re-pointed when it is resumed.
  int _sourceVolId;
  int get sourceVolId => _sourceVolId;
  int _destVolId;
  int get destVolId => _destVolId;
  final String sourceDisplayName;
  String _destDisplayName;
  String get destDisplayName => _destDisplayName;
  final String destDirPath;
  final List<ClipboardItem> items;
  final bool isImport;
  final bool isExport;
  final bool isDelete;
  final bool isArchiveCreate;
  final bool isArchiveExtract;
  final String? archiveName;
  final AppLocalizations l10n;
  final DateTime createdAt;

  /// Stable identity of both ends (see [_sourceVolId]). Null for operations
  /// that are not file-by-file transfers.
  final String? sourceUri;
  String? _destUri;
  String? get destUri => _destUri;
  FileOperationStatus _status = FileOperationStatus.pending;
  FileOperationStatus get status => _status;

  DateTime? _runStartTime;
  DateTime? get runStartTime => _runStartTime;

  DateTime? _completedAt;
  DateTime? get completedAt => _completedAt;

  int _doneCount = 0;
  int get doneCount =>
      (isImport || isExport || isArchiveExtract) ? _importDone : _doneCount;

  int _failCount = 0;
  int get failCount => _failCount;

  int _skipCount = 0;
  int get skipCount => _skipCount;

  int get totalCount => (isImport || isExport || isArchiveExtract)
      ? _importTotal
      : _itemStatuses.length;

  int _importDone = 0;
  int _importTotal = 0;

  int _transferredBytes = 0;
  int get transferredBytes => (isImport || isExport)
      ? _importTransferredBytes
      : isArchiveCreate
      ? _archiveBytesWritten
      : _transferredBytes;

  int _totalBytes = 0;
  int get totalBytes => (isImport || isExport)
      ? _importTotalBytes
      : isArchiveCreate
      ? _archiveTotalBytes
      : _totalBytes;

  int _archiveBytesWritten = 0;
  int get archiveBytesWritten => _archiveBytesWritten;

  int _archiveTotalBytes = 0;

  int _removedCount = 0;
  int get removedCount => _removedCount;

  int _importTransferredBytes = 0;
  int _importTotalBytes = 0;

  final List<FileItemStatus> _itemStatuses;
  final Future<void> Function(int operationId, bool isImport, bool isExport)?
  _cancelNativeOperation;
  List<FileItemStatus> get itemStatuses => List.unmodifiable(_itemStatuses);

  String _currentActivity = '';
  String get currentActivity => namesHidden ? '' : _currentActivity;

  String? _errorSummary;
  /// What went wrong, in words. Nothing is said while [namesHidden]: a failure
  /// text from the platform can quote a path from inside the locked vault.
  String? get errorSummary => namesHidden ? null : _errorSummary;

  bool _cancelRequested = false;
  bool get cancelRequested => _cancelRequested;

  // ── Public API ────────────────────────────────────────────────────────────

  void requestCancel() {
    if (_status == FileOperationStatus.pending ||
        _status == FileOperationStatus.running) {
      _cancelRequested = true;
      if (isImport ||
          isExport ||
          isArchiveCreate ||
          isArchiveExtract ||
          !isDelete) {
        final cancelNativeOperation = _cancelNativeOperation;
        if (cancelNativeOperation != null) {
          unawaited(cancelNativeOperation(id, isImport, isExport));
        }
      }
      notifyListeners();
    }
  }

  // ── Derived display helpers ───────────────────────────────────────────────

  double? get progressFraction {
    if (isImport || isExport || isArchiveExtract) {
      if (_importTotalBytes > 0) {
        return (_importTransferredBytes / _importTotalBytes).clamp(0.0, 1.0);
      }
      if (_importTotal > 0) {
        return (_importDone / _importTotal).clamp(0.0, 1.0);
      }
      return null;
    }
    if (isArchiveCreate) {
      if (_archiveTotalBytes > 0) {
        return (_archiveBytesWritten / _archiveTotalBytes).clamp(0.0, 1.0);
      }
      return null;
    }
    if (_totalBytes > 0) {
      return (_transferredBytes / _totalBytes).clamp(0.0, 1.0);
    }
    if (isDelete && _itemStatuses.length <= 1) {
      return null;
    }
    if (_itemStatuses.isNotEmpty) {
      final done = _doneCount + _failCount + _skipCount;
      return done / _itemStatuses.length;
    }
    return null;
  }

  double? get bytesPerSecond {
    if (_status != FileOperationStatus.running || transferredBytes == 0) {
      return null;
    }
    final start = _runStartTime;
    if (start == null) return null;
    final elapsed = DateTime.now().difference(start);
    if (elapsed.inMilliseconds < 500) return null;
    final seconds = elapsed.inMicroseconds / 1000000.0;
    if (seconds <= 0) return null;
    // A resumed run starts from what was already copied; only what moved since
    // then says how fast this run is.
    final moved = transferredBytes - _speedBaseBytes;
    if (moved <= 0) return null;
    return moved / seconds;
  }

  Duration? get estimatedTimeRemaining {
    final speed = bytesPerSecond;
    if (speed == null || speed < 1) return null;
    final remaining = totalBytes - transferredBytes;
    if (remaining <= 0) return null;
    return Duration(seconds: (remaining / speed).ceil());
  }

  /// Bytes already across when the current run began (non-zero when resumed).
  int _speedBaseBytes = 0;

  void _setTotalBytes(int bytes) {
    _totalBytes = bytes;
    notifyListeners();
  }

  void _addTransferredBytes(int bytes) {
    _transferredBytes += bytes;
    notifyListeners();
  }

  /// A plain copy or move between folders, as opposed to an import, export,
  /// delete or archive operation.
  bool get isTransfer =>
      !isImport &&
      !isExport &&
      !isDelete &&
      !isArchiveCreate &&
      !isArchiveExtract;

  bool get isCrossContainer => isTransfer && sourceVolId != destVolId;

  String get verb => isImport
      ? l10n.verbImport
      : isExport
      ? l10n.verbExport
      : isArchiveCreate
      ? l10n.verbArchive
      : isArchiveExtract
      ? l10n.verbExtract
      : isDelete
      ? l10n.verbDelete
      : (isCut ? l10n.verbMove : l10n.verbCopy);

  String get verbPast => isImport
      ? l10n.verbImported
      : isExport
      ? l10n.verbExported
      : isArchiveCreate
      ? l10n.verbArchived
      : isArchiveExtract
      ? l10n.verbExtracted
      : isDelete
      ? l10n.verbDeleted
      : (isCut ? l10n.verbMoved : l10n.verbCopied);

  String get verbIng => isImport
      ? l10n.verbImporting
      : isExport
      ? l10n.verbExporting
      : isArchiveCreate
      ? l10n.verbArchiving
      : isArchiveExtract
      ? l10n.verbExtracting
      : isDelete
      ? l10n.verbDeleting
      : (isCut ? l10n.verbMoving : l10n.verbCopying);

  /// True while a vault this transfer reads from or writes to is locked (or
  /// not unlocked yet after a restart). The names of what was being copied
  /// are then not shown anywhere: they are file names from inside the vault.
  bool get namesHidden => lockedEndpointName != null;

  /// The display name of the vault this transfer needs that is not mounted
  /// right now, or null when every vault it uses is available.
  String? get lockedEndpointName {
    final m = _manifest;
    if (m == null) return null;
    if (m.source.isVault && _sourceVolId == _detachedVolId) {
      return sourceDisplayName;
    }
    if (m.destination.isVault && _destVolId == _detachedVolId) {
      return destDisplayName;
    }
    return null;
  }

  String get shortSummary {
    final n = items.length;
    final label = n == 1 && !namesHidden
        ? items.first.name
        : l10n.fileOpItemsCount(n);
    final isActive =
        _status == FileOperationStatus.pending ||
        _status == FileOperationStatus.running;
    // "Copied Photos" would be wrong for a transfer that stopped part-way.
    if (_stoppedUnfinished) return l10n.fileOpUnfinishedName(label);
    return '${isActive ? verbIng : verbPast} $label';
  }

  /// A copy or move that stopped (lock, app closed, disk full, failing
  /// destination) before every file was done, and can be resumed.
  bool get _stoppedUnfinished =>
      _manifest != null &&
      (_status == FileOperationStatus.interrupted ||
          _status == FileOperationStatus.diskFull);

  /// Why the transfer stopped, in words, when that is not already in
  /// [errorSummary]. Null for a transfer that was not stopped.
  String? get stopReasonText {
    switch (_manifest?.stopReason) {
      case TransferStopReason.lock:
        return l10n.transferStopLock;
      case TransferStopReason.processEnded:
        return l10n.transferStopProcessEnded;
      case TransferStopReason.diskFull:
        return l10n.fileOpDiskFullKept;
      case TransferStopReason.destinationFailing:
        return l10n.fileOpDestinationFailing;
      case TransferStopReason.cancelled:
      case null:
        return null;
    }
  }

  String get completionSummary {
    final m = _manifest;
    if (m != null && _stoppedUnfinished) {
      return l10n.fileOpFilesDoneOfTotal(m.completedFiles, m.totalFiles);
    }
    final parts = <String>[];
    if (_doneCount > 0) {
      parts.add(l10n.fileOpSummaryCount(_doneCount, verbPast.toLowerCase()));
    }
    if (_skipCount > 0) parts.add(l10n.fileOpSummarySkipped(_skipCount));
    if (_failCount > 0) parts.add(l10n.fileOpSummaryFailed(_failCount));
    if (parts.isEmpty) {
      if (_status == FileOperationStatus.cancelled) return l10n.statusCancelled;
      if (_status == FileOperationStatus.failed) return l10n.statusFailed;
      return l10n.statusCompleted;
    }
    return parts.join(' · ');
  }

  FileOperation._internal({
    required this.id,
    required this.isCut,
    required int sourceVolId,
    required this.sourceDisplayName,
    required int destVolId,
    required String destDisplayName,
    required this.destDirPath,
    required this.items,
    this.sourceUri,
    String? destUri,
    TransferManifest? manifest,
    this.isImport = false,
    this.isExport = false,
    this.isDelete = false,
    this.isArchiveCreate = false,
    this.isArchiveExtract = false,
    this.archiveName,
    required this.l10n,
    this._cancelNativeOperation,
    DateTime? createdAt,
  }) : _sourceVolId = sourceVolId,
       _destVolId = destVolId,
       _destDisplayName = destDisplayName,
       _destUri = destUri,
       _manifest = manifest,
       createdAt = createdAt ?? DateTime.now(),
       _itemStatuses = items
           .map((i) => FileItemStatus(item: i))
           .toList(growable: false);

  void _setImportProgress({
    required int done,
    required int total,
    required String currentName,
    int transferredBytes = 0,
    int totalBytes = 0,
  }) {
    _importDone = done;
    _importTotal = total;
    _importTransferredBytes = transferredBytes;
    _importTotalBytes = totalBytes;
    _currentActivity = currentName.isNotEmpty
        ? (isArchiveExtract
              ? l10n.fileOpExtractingArchiveName(currentName)
              : isExport
              ? l10n.fileOpExportingName(currentName)
              : l10n.fileOpImportingName(currentName))
        : (isArchiveExtract
              ? l10n.fileOpExtractingArchive
              : isExport
              ? l10n.fileOpExporting
              : l10n.fileOpImporting);
    notifyListeners();
  }

  void _setArchiveTotalBytes(int bytesTotal) {
    if (bytesTotal > 0) {
      _archiveTotalBytes = bytesTotal;
      notifyListeners();
    }
  }

  void _setArchiveCreateBytesWritten(int bytesWritten, [int? bytesTotal]) {
    _archiveBytesWritten = bytesWritten;
    if (bytesTotal != null && bytesTotal > 0) {
      _archiveTotalBytes = bytesTotal;
    }
    _currentActivity = l10n.fileOpArchivingBytes(formatBytes(bytesWritten));
    notifyListeners();
  }

  void _setStatus(FileOperationStatus s) {
    if (_status != FileOperationStatus.running &&
        s == FileOperationStatus.running) {
      _runStartTime = DateTime.now();
    }
    if (s != FileOperationStatus.pending &&
        s != FileOperationStatus.running &&
        _completedAt == null) {
      _completedAt = DateTime.now();
    }
    _status = s;
    notifyListeners();
  }

  void _setActivity(String msg) {
    _currentActivity = msg;
    notifyListeners();
  }

  /// Lets the service (same library) tell listeners something changed in the
  /// manifest, without calling the protected [notifyListeners] from outside.
  void _touch() => notifyListeners();

  void _setError(String summary) {
    _errorSummary = summary;
    notifyListeners();
  }

  void _setDoneCount(int count) {
    _doneCount = count;
    notifyListeners();
  }

  void _recordDeletedEntry(String name) {
    _removedCount++;
    _currentActivity = l10n.fileOpDeletingName(name);
    notifyListeners();
  }

  final Map<int, String> _resolvedDestNames = {};
  String? resolvedDestName(int index) => _resolvedDestNames[index];
  void _setResolvedDestName(int index, String name) {
    _resolvedDestNames[index] = name;
  }

  void _recordImportItemFinished({
    required String sourceName,
    required String resolvedName,
    required bool isDir,
    required bool success,
  }) {
    final idx = _itemStatuses.indexWhere(
      (s) =>
          s.item.name.toLowerCase() == sourceName.toLowerCase() ||
          s.item.name.toLowerCase() == resolvedName.toLowerCase(),
    );
    if (idx != -1) {
      _resolvedDestNames[idx] = resolvedName;
      _recordItemResult(
        idx,
        success ? FileItemResult.success : FileItemResult.failed,
      );
    } else {
      notifyListeners();
    }
  }

  void _recordExportItemFinished({
    required String sourceName,
    required bool success,
  }) {
    // Exact name first: with case-distinct siblings ("Notes" and "notes")
    // a case-insensitive match would always land on the first of the two.
    // The case-insensitive fallback keeps the old behaviour for events whose
    // name was normalised on the way back from native.
    var idx = _itemStatuses.indexWhere((s) => s.item.name == sourceName);
    if (idx == -1) {
      idx = _itemStatuses.indexWhere(
        (s) => s.item.name.toLowerCase() == sourceName.toLowerCase(),
      );
    }
    if (idx != -1) {
      _recordItemResult(
        idx,
        success ? FileItemResult.success : FileItemResult.failed,
      );
    } else {
      notifyListeners();
    }
  }

  void _recordItemResult(
    int index,
    FileItemResult result, {
    String? errorMessage,
  }) {
    assert(index >= 0 && index < _itemStatuses.length);
    final previous = _itemStatuses[index].result;
    if (previous != result) {
      _countItemResult(previous, -1);
      _countItemResult(result, 1);
    }
    _itemStatuses[index] = FileItemStatus(
      item: _itemStatuses[index].item,
      result: result,
      errorMessage: errorMessage,
    );
    notifyListeners();
  }

  void _countItemResult(FileItemResult result, int delta) {
    switch (result) {
      case FileItemResult.success:
        _doneCount += delta;
      case FileItemResult.skipped:
        _skipCount += delta;
      case FileItemResult.failed:
        _failCount += delta;
      case FileItemResult.pending:
        break;
    }
  }

  // ── Transfer manifest, stop requests and resuming ────────────────────────

  /// The complete, per-file record of this copy or move: every file and folder
  /// inside every selected item, with its own state, size and failure reason.
  /// Null for imports, exports, archive operations and deletes on plain device
  /// storage. A delete in a vault has one (every file and folder to remove).
  TransferManifest? _manifest;
  TransferManifest? get manifest => _manifest;

  /// A stop requested from outside (a vault is about to lock): the file being
  /// copied is finished, no further file is started.
  TransferStopReason? _stopRequest;
  TransferStopReason? get stopRequest => _stopRequest;

  /// The file in flight must be abandoned now (the grace period for finishing
  /// it ran out). It goes back to pending.
  bool _abortInFlight = false;

  /// Loaded from the journal after the app was closed, not run in this
  /// session.
  bool _restored = false;
  bool get isRestored => _restored;

  /// Completes when the current run has fully stopped (its journal written,
  /// its batches closed). Used by the lock path to wait for a safe boundary.
  Completer<void>? _runDone;
  bool get isRunning => _runDone != null && !_runDone!.isCompleted;

  void _requestStop(TransferStopReason reason) {
    _stopRequest ??= reason;
    notifyListeners();
  }

  void _requestAbortInFlight() {
    _abortInFlight = true;
    notifyListeners();
  }

  void _clearStopRequests() {
    _stopRequest = null;
    _abortInFlight = false;
  }

  /// Whether a stopped or partly failed transfer still has work that a retry
  /// would do: files not yet copied, files that failed, or originals of a move
  /// still in place. Completed files are never done again.
  bool get canResume {
    final m = _manifest;
    if (m == null || !(isTransfer || isDelete)) return false;
    switch (_status) {
      case FileOperationStatus.interrupted:
      case FileOperationStatus.diskFull:
      case FileOperationStatus.completedWithErrors:
      case FileOperationStatus.failed:
        return m.hasUnfinishedWork;
      case FileOperationStatus.pending:
      case FileOperationStatus.running:
      case FileOperationStatus.completed:
      case FileOperationStatus.cancelled:
        return false;
    }
  }

  /// Re-derives one top-level item's result from the manifest, so the item
  /// list the UI shows always agrees with the per-file record.
  void _syncItem(TransferItem item) {
    final m = _manifest;
    if (m == null) return;
    final i = item.index;
    if (i < 0 || i >= _itemStatuses.length) return;
    if (item.skipped) return; // recorded by the runner
    final previous = _itemStatuses[i];
    if (previous.result == FileItemResult.skipped &&
        previous.errorMessage != null) {
      // Cancelled earlier in this run; the person abandoned it.
      return;
    }
    var failed = item.sourceRemovalFailed;
    var diskFull = false;
    var rootMissing = false;
    var finished = item.isPlanned && item.entryCount > 0;
    for (final e in item.entries) {
      if (e.state == TransferEntryState.failed) {
        failed = true;
        if (e.failure == TransferFailureReason.diskFull) diskFull = true;
        if (e.relPath.isEmpty &&
            e.failure == TransferFailureReason.sourceMissing) {
          rootMissing = true;
        }
      }
      if (e.state != TransferEntryState.completed) finished = false;
    }
    if (finished &&
        item.removeSource &&
        item.strategy == TransferStrategy.tree) {
      finished = item.sourceRemoved;
    }
    final result = failed
        ? FileItemResult.failed
        : finished
        ? FileItemResult.success
        : FileItemResult.pending;
    final message = !failed
        ? null
        : diskFull
        ? l10n.fileOpDiskFull
        // The selected item itself is gone: keep the wording recorded when it
        // was found missing (it can carry the storage layer's own message).
        : rootMissing
        ? (previous.result == FileItemResult.failed &&
                  previous.errorMessage != null
              ? previous.errorMessage
              : l10n.bookmarkTargetMissing)
        : m.isDelete
        ? l10n.fileOpDeleteFailed
        : (item.strategy == TransferStrategy.atomic ||
              item.sourceRemovalFailed)
        ? l10n.fileOpMoveFailed
        : l10n.fileOpCopyFailed;
    if (previous.result != result || previous.errorMessage != message) {
      _recordItemResult(i, result, errorMessage: message);
    }
  }

  void _syncItemsFromManifest() {
    final m = _manifest;
    if (m == null) return;
    for (final item in m.items) {
      _syncItem(item);
    }
  }

  /// The destination folder was picked again: the transfer now refers to it
  /// (see [TransferManifest.retargetDestination]).
  void _retargetDestination({
    required String uri,
    required String displayName,
  }) {
    _destUri = uri;
    _destDisplayName = displayName;
    notifyListeners();
  }

  /// Points a stopped transfer at the containers it is resumed on and resets
  /// what describes the previous run.
  void _rebind({required int sourceVolId, required int destVolId}) {
    _sourceVolId = sourceVolId;
    _destVolId = destVolId;
    _clearStopRequests();
    _restored = false;
    _errorSummary = null;
    _completedAt = null;
    _currentActivity = '';
    final m = _manifest;
    // A delete counts items, not bytes: its progress is the removed count.
    if (m != null && !isDelete) {
      _totalBytes = m.totalBytes;
      _transferredBytes = m.completedBytes;
      _speedBaseBytes = _transferredBytes;
    }
    notifyListeners();
  }

  /// A mounted volume went away: it no longer refers to the same mount.
  void _detachVolume(int volId, int detachedId) {
    if (_sourceVolId == volId) _sourceVolId = detachedId;
    if (_destVolId == volId) _destVolId = detachedId;
    notifyListeners();
  }
}
