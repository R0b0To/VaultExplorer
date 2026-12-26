part of '../file_operation_service.dart';

/// Creating and extracting archives.
extension _ArchiveRunner on FileOperationService {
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
    op.mutate.runDone = Completer<void>();
    op.mutate.setStatus(FileOperationStatus.running);
    op.mutate.setActivity(op.l10n.verbArchiving);

    void onProgress(SplitJoinProgress p) {
      if (p.opId != op.id) return;
      op.mutate.setArchiveCreateBytesWritten(p.bytesDone, p.bytesTotal);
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
      op.mutate.requestStop(TransferStopReason.lock);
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
        op.mutate.setError(op.l10n.failedToArchiveGeneric('Nothing to archive'));
        op.mutate.setStatus(FileOperationStatus.failed);
        return;
      }

      if (totalInputBytes > 0) {
        op.mutate.setArchiveTotalBytes(totalInputBytes);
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
          op.mutate.setError(
            op.l10n.failedToArchiveGeneric('"$clash" already exists'),
          );
          op.mutate.setStatus(FileOperationStatus.failed);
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
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else if (ok) {
        // The originals are only removed once the archive is seen to be there
        // with content: the archiver's "ok" is not enough to take the only
        // copies away.
        if (!await _archiveOutputExists(dest, destDirPath, archiveName, split)) {
          op.mutate.setError(
            op.l10n.failedToArchiveGeneric('The archive was not written'),
          );
          op.mutate.setStatus(FileOperationStatus.failed);
        } else {
          op.mutate.setDoneCount(srcPaths.length);
          if (deleteSourceAfter) {
            for (final item in items) {
              await _deleteEntryRecursive(source, item.path, item.isDir);
            }
          }
          finishedOk = true;
          op.mutate.setStatus(FileOperationStatus.completed);
        }
      } else if (op.stopRequest == TransferStopReason.lock) {
        // Stopped by a lock: nothing was kept, and it starts from the
        // beginning when run again.
        op.mutate.setStatus(FileOperationStatus.interrupted);
      } else {
        op.mutate.setError(op.l10n.failedToArchiveGeneric('Create failed'));
        op.mutate.setStatus(FileOperationStatus.failed);
      }
    } on _CancelledException {
      op.mutate.setStatus(FileOperationStatus.cancelled);
    } catch (e) {
      if (op.cancelRequested) {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else {
        op.mutate.setError(e.toString());
        op.mutate.setStatus(FileOperationStatus.failed);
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
      _notify();
      _syncNotificationProgress();
      final done = op.mutate.runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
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
      // Not there, as far as can be known, so the originals stay.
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
    op.mutate.runDone = Completer<void>();
    op.mutate.setStatus(FileOperationStatus.running);
    op.mutate.setActivity(op.l10n.fileOpExtractingArchive);

    void onProgress(SplitJoinProgress p) {
      if (p.opId != op.id) return;
      op.mutate.setImportProgress(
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
      op.mutate.requestStop(TransferStopReason.lock);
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
      op.mutate.setActivity(op.l10n.fileOpCheckingSpace);
      final shortfall = await ArchiveService.extractSpaceShortfall(
        dest,
        archiveContext,
        selectedEntryPaths: selectedEntryPaths,
        subPath: subPath,
      );
      if (shortfall != null) {
        op.mutate.setError(
          op.l10n.fileOpNotEnoughSpace(
            formatBytes(shortfall.required),
            formatBytes(shortfall.free),
          ),
        );
        op.mutate.setStatus(FileOperationStatus.failed);
        return;
      }
      op.mutate.setActivity(op.l10n.fileOpExtractingArchive);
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
            op.mutate.setImportProgress(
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
            op.mutate.setImportProgress(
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
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else if (count > 0 || totalEntries == 0) {
        op.mutate.setDoneCount(count);
        // A nested archive is an entry of another archive, not a file in
        // [source]: there is nothing at [archivePath] to delete.
        if (deleteArchiveAfter && !archiveContext.isNested) {
          await _deleteEntryRecursive(source, archivePath, false);
        }
        finishedOk = true;
        op.mutate.setStatus(FileOperationStatus.completed);
      } else if (op.stopRequest == TransferStopReason.lock) {
        op.mutate.setStatus(FileOperationStatus.interrupted);
      } else {
        op.mutate.setError(op.l10n.failedToExtractGeneric('Extract failed'));
        op.mutate.setStatus(FileOperationStatus.failed);
      }
    } on _CancelledException {
      op.mutate.setStatus(FileOperationStatus.cancelled);
    } on ArchiveNoSpaceException catch (e) {
      // The destination filled up although the check above passed (sizes are estimates, other writes may have
      // run meanwhile). What was extracted stays; the rest was not attempted.
      if (op.cancelRequested) {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else {
        op.mutate.setError('${op.l10n.fileOpDiskFull}: ${e.message}');
        op.mutate.setStatus(FileOperationStatus.failed);
      }
    } catch (e) {
      if (op.cancelRequested) {
        op.mutate.setStatus(FileOperationStatus.cancelled);
      } else {
        op.mutate.setError(e.toString());
        op.mutate.setStatus(FileOperationStatus.failed);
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
      _notify();
      _syncNotificationProgress();
      final done = op.mutate.runDone;
      if (done != null && !done.isCompleted) done.complete();
    }
  }
}
