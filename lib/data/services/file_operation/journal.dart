part of '../file_operation_service.dart';

/// The on-disk journal that lets a stopped transfer be resumed.
extension _TransferJournalOps on FileOperationService {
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

  Future<bool> _allStopped(List<FileOperation> ops, Duration timeout) async {
    final pending = <Future<void>>[
      for (final op in ops)
        if (op.mutate.runDone != null && !op.mutate.runDone!.isCompleted)
          op.mutate.runDone!.future,
    ];
    if (pending.isEmpty) return true;
    try {
      await Future.wait(pending).timeout(timeout);
      return true;
    } on TimeoutException {
      return false;
    }
  }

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

  void _addRestored(TransferManifest manifest, AppLocalizations l10n) {
    final op = FileOperation.forRunner(
      id: _nextId++,
      isCut: manifest.isMove,
      sourceVolId: FileOperation.detachedVolumeId,
      sourceDisplayName: manifest.source.displayName,
      destVolId: FileOperation.detachedVolumeId,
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
    op.mutate.markRestored();
    // A copy between plain device folders ran through dart:io the first time
    // and does so again; one that touched a vault or a storage-access
    // (content://) location goes through the engine.
    if (!manifest.involvesVault &&
        !manifest.source.uri.startsWith('content://') &&
        !manifest.destination.uri.startsWith('content://')) {
      _rawLocalOps.add(op.id);
    }
    for (final item in manifest.items) {
      op.mutate.setResolvedDestName(item.index, item.destPath.split('/').last);
      if (item.skipped) {
        op.mutate.recordItemResult(item.index, FileItemResult.skipped);
      }
    }
    op.mutate.syncItemsFromManifest();
    if (!manifest.isDelete &&
        !manifest.isImport &&
        !manifest.isArchiveCreate &&
        !manifest.isArchiveExtract) {
      op.mutate.setTotalBytes(manifest.totalBytes);
      op.mutate.addTransferredBytes(manifest.completedBytes);
    }
    op.mutate.setStatus(FileOperationStatus.interrupted);
    _operations.add(op);
  }
}
