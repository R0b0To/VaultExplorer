part of '../file_operation_service.dart';

/// Importing from the device and exporting to it.
extension _ImportExportRunner on FileOperationService {
  Future<void> _runImport(
    FileOperation op,
    MountedContainer dest,
    Future<int> Function(int opId) performImport,
  ) async {
    op.mutate.runDone = Completer<void>();
    op.mutate.setStatus(FileOperationStatus.running);
    op.mutate.setActivity(op.l10n.fileOpImporting);

    // The per-file record: the engine reports the plan and each file's result,
    // the recorder turns them into the manifest.
    final manifest = op.manifest;
    final recorder = manifest == null ? null : TransferImportRecorder(manifest);
    final succeededItems = <int>{};
    TransferJournalWriter? writer;
    _ManifestForwarder? forwarder;

    void onProgress(ImportProgress p) {
      if (p.opId != op.id) return;
      op.mutate.setImportProgress(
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
      op.mutate.requestStop(TransferStopReason.lock);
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
      final hasSuccessfulItem = op.itemStatuses.any(
        (item) => item.result == FileItemResult.success,
      );
      if (count > 0 || hasSuccessfulItem) {
        if (op.itemStatuses.length == 1 &&
            op.itemStatuses[0].result == FileItemResult.pending) {
          op.mutate.recordItemResult(0, FileItemResult.success);
        }
        op.mutate.setDoneCount(count);
        op.mutate.setStatus(
          op.itemStatuses.any((item) => item.result != FileItemResult.success)
              ? FileOperationStatus.completedWithErrors
              : FileOperationStatus.completed,
        );
      } else if (op.itemStatuses.any(
        (item) => item.result == FileItemResult.failed,
      )) {
        op.mutate.setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      }
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        op.mutate.setDoneCount(op.doneCount);
        if (op.stopRequest == TransferStopReason.lock && !op.cancelRequested) {
          // Stopped by a lock, not by the person: what was imported stays,
          // and the record says what was not.
          outcome = ImportRunOutcome.stoppedForLock;
          op.mutate.setStatus(FileOperationStatus.interrupted);
        } else {
          outcome = ImportRunOutcome.cancelled;
          op.mutate.setStatus(FileOperationStatus.cancelled);
        }
      } else if (e.code == 'INSUFFICIENT_SPACE') {
        outcome = ImportRunOutcome.diskFull;
        final details = e.details;
        final needed = details is Map ? details['neededBytes'] as int? : null;
        final available = details is Map
            ? details['availableBytes'] as int?
            : null;
        op.mutate.setError(
          (needed != null && available != null)
              ? op.l10n.fileOpNotEnoughSpace(
                  formatBytes(needed),
                  formatBytes(available),
                )
              : e.message ?? e.toString(),
        );
        op.mutate.setStatus(FileOperationStatus.failed);
      } else {
        outcome = ImportRunOutcome.failed;
        op.mutate.setError(e.message ?? e.toString());
        op.mutate.setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      outcome = ImportRunOutcome.failed;
      op.mutate.setError(e.toString());
      op.mutate.setStatus(FileOperationStatus.failed);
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
      _notify();
      _syncNotificationProgress();
      // Last: only now has the run fully stopped (record written, batch
      // closed), which is what a waiting lock request needs to know.
      final done = op.mutate.runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
  }

  Future<void> _runExport(
    FileOperation op,
    MountedContainer source,
    Future<int> Function(int opId) performExport,
  ) async {
    op.mutate.setStatus(FileOperationStatus.running);
    op.mutate.setActivity(op.l10n.fileOpExporting);

    void onProgress(ExportProgress p) {
      if (p.opId != op.id) return;
      op.mutate.setImportProgress(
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
        if (op.itemStatuses.length == 1 &&
            op.itemStatuses[0].result == FileItemResult.pending) {
          op.mutate.recordItemResult(0, FileItemResult.success);
        }
        op.mutate.setDoneCount(count);
        op.mutate.setStatus(
          op.failCount > 0
              ? FileOperationStatus.completedWithErrors
              : FileOperationStatus.completed,
        );
      } else if (op.cancelRequested) {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else if (op.itemStatuses.isNotEmpty &&
          op.itemStatuses.every((s) => s.result == FileItemResult.failed)) {
        op.mutate.setDoneCount(0);
        op.mutate.setStatus(FileOperationStatus.completedWithErrors);
      } else {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      }
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        op.mutate.setDoneCount(op.doneCount);
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else {
        op.mutate.setError(e.message ?? e.toString());
        op.mutate.setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      op.mutate.setError(e.toString());
      op.mutate.setStatus(FileOperationStatus.failed);
    } finally {
      _engineEvents.removeExportProgressListener(onProgress);
      _endBatches(guardedVolIds);
      _unbindOperationListener(op);
      _notify();
      _syncNotificationProgress();
    }
  }
}
