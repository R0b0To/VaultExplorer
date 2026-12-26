part of '../file_operation_service.dart';

/// Deleting, with the same resumable manifest a transfer has.
extension _DeleteRunner on FileOperationService {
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
      op.mutate.setActivity(op.l10n.fileOpDeleting);
      final manifest = _buildDeleteManifest(op, container);
      op.mutate.manifest = manifest;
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
        op.mutate.setActivity(op.l10n.fileOpDeleting);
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
        op.mutate.syncItemsFromManifest();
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
    final endpoint = FileOperationService._endpointOf(container);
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
        op.cancelRequested || op.stopRequest != null || op.mutate.abortInFlight,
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
    op.mutate.syncItemsFromManifest();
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
        onEntryDone: (item, e) => op.mutate.recordDeletedEntry(
          (e.relPath.isEmpty ? item.sourcePath : e.relPath).split('/').last,
        ),
      );
      try {
        await executor.runAll(
          manifest.items,
          onItemDone: (item, outcome) {
            op.mutate.syncItem(item);
            if (outcome == TransferItemOutcome.cancelled) {
              op.mutate.recordItemResult(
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
      op.mutate.syncItemsFromManifest();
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
    op.mutate.runDone = Completer<void>();
    op.mutate.setStatus(FileOperationStatus.running);
    // A lock of this vault is already under way: start nothing.
    final barrier = _lockBarrier;
    if (barrier != null && barrier.isLocking(container.uri)) {
      op.mutate.requestStop(TransferStopReason.lock);
    }
    final guardedVolIds = <int>{container.volId};
    _beginBatches(guardedVolIds, interruptible: true);
    var nativeBatchStarted = false;
    try {
      await _fileIoApi.beginBatchDelete(container);
      nativeBatchStarted = true;
      await body();
    } on _CancelledException {
      op.mutate.setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      op.mutate.setError(e.toString());
      op.mutate.setStatus(FileOperationStatus.failed);
    } finally {
      try {
        if (nativeBatchStarted) await _fileIoApi.endBatchDelete(container);
      } finally {
        _endBatches(guardedVolIds, interruptible: true);
        _unbindOperationListener(op);
        _notify();
        _syncNotificationProgress();
        // After the native batch is closed, so other views list the final state.
        _publishVolumeContentChanged(op, container.volId);
        // Last: only now has the run fully stopped (journal written, batch
        // closed), which is what a waiting lock request needs to know.
        final done = op.mutate.runDone;
        if (done != null && !done.isCompleted) done.complete();
      }
    }
  }

  Future<void> _runDeleteLocal(
    FileOperation op,
    MountedContainer container,
  ) async {
    op.mutate.setStatus(FileOperationStatus.running);
    op.mutate.setActivity(op.l10n.fileOpDeleting);
    try {
      for (int i = 0; i < op.items.length; i++) {
        if (op.cancelRequested) {
          op.mutate.recordItemResult(i, FileItemResult.skipped);
          continue;
        }
        final item = op.items[i];
        try {
          final ok = await _fileIoApi.deleteFile(container, item.path);
          if (ok) {
            op.mutate.recordItemResult(i, FileItemResult.success);
          } else {
            op.mutate.recordItemResult(
              i,
              FileItemResult.failed,
              errorMessage: op.l10n.fileOpDeleteFailed,
            );
          }
        } catch (_) {
          op.mutate.recordItemResult(
            i,
            FileItemResult.failed,
            errorMessage: op.l10n.fileOpDeleteFailed,
          );
        }
      }
      if (op.cancelRequested) {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else if (op.failCount > 0) {
        op.mutate.setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op.mutate.setStatus(FileOperationStatus.completed);
      }
    } catch (e) {
      op.mutate.setError(e.toString());
      op.mutate.setStatus(FileOperationStatus.failed);
    } finally {
      _unbindOperationListener(op);
      _notify();
      _syncNotificationProgress();
      _publishVolumeContentChanged(op, container.volId);
    }
  }
}
