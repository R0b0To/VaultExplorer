part of '../file_operation_service.dart';

/// Copying and moving: planning the manifest, running it and resuming it.
extension _TransferRunner on FileOperationService {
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
      op.mutate.setActivity(op.l10n.fileOpResolvingConflicts);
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
              final unique = FileOperationService.makeUniqueName(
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
            final unique = FileOperationService.makeUniqueName(leaf, taken, caseSensitive: false);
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
        op.mutate.setResolvedDestName(i, resolved[i].destPath.split('/').last);
      }
      _notify();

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
    op.mutate.runDone = Completer<void>();
    op.mutate.setStatus(FileOperationStatus.running);
    // A lock of one of these vaults is under way (it has already asked the
    // running transfers to stop, so this one was not among them). Writing into
    // it now would be caught by the unmount: start nothing; the transfer stays
    // resumable, exactly as if the lock had arrived a moment later.
    final barrier = _lockBarrier;
    if (barrier != null &&
        (barrier.isLocking(src.uri) || barrier.isLocking(dest.uri))) {
      op.mutate.requestStop(TransferStopReason.lock);
    }

    void onCopyProgress(CopyProgress p) {
      if (p.opId != op.id) return;
      op.mutate.addTransferredBytes(p.bytesDelta);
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
      op.mutate.setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      op.mutate.setError(e.toString());
      op.mutate.setStatus(FileOperationStatus.failed);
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
          _notify();
          _syncNotificationProgress();
          // After the native batch is closed, so other views list the final state.
          _publishTransferContentChanged(
            op,
            sourceVolId: src.volId,
            destVolId: dest.volId,
          );
          // Last: only now has the run fully stopped (journal written, native
          // batch closed), which is what a waiting lock request needs to know.
          final done = op.mutate.runDone;
          if (done != null && !done.isCompleted) done.complete();
        }
      }
    }
  }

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
      source: FileOperationService._endpointOf(src),
      destination: FileOperationService._endpointOf(dest),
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
        op.mutate.recordItemResult(idx, FileItemResult.skipped);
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
        op.mutate.recordItemResult(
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
    op.mutate.manifest = manifest;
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
        op.cancelRequested || op.stopRequest != null || op.mutate.abortInFlight,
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
    op.mutate.manifest = manifest;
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
      op.mutate.setTotalBytes(manifest.totalBytes);

      // Plain device storage never had a pre-check; running out of space is
      // still caught as it happens (see LocalTransferBackend.isDiskFullError).
      if (planned && !_rawLocalOps.contains(op.id)) {
        // The space check now comes from the plan, which is exact: the same
        // walk that lists the files measured them. On a resume only what is
        // left has to fit.
        op.mutate.setActivity(op.l10n.fileOpCheckingSpace);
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
          op.mutate.setError(
            op.l10n.fileOpNotEnoughSpace(
              formatBytes(requiredBytes),
              formatBytes(freeBytes),
            ),
          );
          op.mutate.setStatus(FileOperationStatus.failed);
          _notify();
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
            concurrency: FileOperationService._maxConcurrentItems,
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

      op.mutate.syncItemsFromManifest();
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
      op.mutate.setActivity(op.l10n.fileOpMovingName(selected.name));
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
        if (moved > 0) op.mutate.addTransferredBytes(moved);
        return TransferItemOutcome.completed;
      }
      return null;
    }

    if (item.removeSource && safMoveFirst.contains(item.index)) {
      op.mutate.setActivity(op.l10n.fileOpMovingName(selected.name));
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
    op.mutate.setTotalBytes(manifest.totalBytes);
    return null;
  }

  /// Settles the operation's status from what the manifest recorded.
  void _applyFinalStatus(FileOperation op, TransferManifest manifest) {
    if (op.cancelRequested ||
        manifest.stopReason == TransferStopReason.cancelled) {
      op.mutate.setStatus(FileOperationStatus.cancelled);
      return;
    }
    if (manifest.phase == TransferPhase.stopped) {
      switch (manifest.stopReason) {
        case TransferStopReason.diskFull:
          op.mutate.setError(op.l10n.fileOpDiskFullKept);
          op.mutate.setStatus(FileOperationStatus.diskFull);
        case TransferStopReason.destinationFailing:
          op.mutate.setError(op.l10n.fileOpDestinationFailing);
          op.mutate.setStatus(FileOperationStatus.interrupted);
        case TransferStopReason.lock:
        case TransferStopReason.processEnded:
        case TransferStopReason.cancelled:
        case null:
          op.mutate.setStatus(FileOperationStatus.interrupted);
      }
      return;
    }
    if (op.failCount > 0 || manifest.failedFiles > 0) {
      op.mutate.setStatus(FileOperationStatus.completedWithErrors);
    } else {
      op.mutate.setStatus(FileOperationStatus.completed);
    }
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
    op.mutate.setActivity(op.l10n.fileOpCheckingSpace);
    final backend = _backendFor(op, src, dest);
    try {
      await TransferResumePreparer.prepare(
        manifest,
        backend,
        names: _VaultNamePolicy(_fileIoApi, dest),
        verifyCompleted: verifyCompleted,
        shouldStop: () =>
            op.cancelRequested || op.stopRequest != null || op.mutate.abortInFlight,
      );
    } on TransferAbortedException {
      if (op.cancelRequested) throw const _CancelledException();
      manifest.setPhase(
        TransferPhase.stopped,
        stopReason: TransferStopReason.lock,
      );
      op.mutate.syncItemsFromManifest();
      _applyFinalStatus(op, manifest);
      return;
    }
    op.mutate.syncItemsFromManifest();
    await _transferManifest(op, src, dest, manifest);
  });
}
