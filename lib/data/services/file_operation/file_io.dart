part of '../file_operation_service.dart';

/// What a run does to one file or folder.
extension _FileIo on FileOperationService {
  /// The name to give the copy of [item] made from [src]. Only a symbolic link
  /// to a file is renamed (see [FileOperationService.nameWithTargetExtension]); everything else,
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
      return FileOperationService.nameWithTargetExtension(name, p.posix.basename(target));
    } catch (e) {
      VeLog.w(
        'FileOperationService',
        'link target lookup failed for ${VeLog.censorName(name)}; copy keeps its name',
        e,
      );
      return name;
    }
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
    onBytes: op.mutate.addTransferredBytes,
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
      // A destination that cannot even be asked is treated as full, which
      // stops the run at a point it can be resumed from.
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
    bool stopping() => op.cancelRequested || op.mutate.abortInFlight;

    final leaf = destPath.split('/').last;
    op.mutate.setActivity(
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
        op.mutate.addTransferredBytes(size);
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
            op.mutate.addTransferredBytes(remaining);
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
        final chunkLen = min(size - offset, FileOperationService._chunkSize);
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
        op.mutate.addTransferredBytes(chunk.length);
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
              'chunks=$chunkCount chunkSize=${FileOperationService._chunkSize} totalMs=$totalMs '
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
    if (streak >= FileOperationService._maxWriteFailureStreak) {
      return const TransferDestinationFailingException();
    }
    return TransferException(
      await _fileIoApi.isRootDirectoryFull(dest)
          ? TransferFailureReason.rootFolderFull
          : TransferFailureReason.destinationWriteFailed,
    );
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
        if (ok) op?.mutate.recordDeletedEntry(path.split('/').last);
        return ok;
      } catch (_) {
        // Counts as not deleted, so the operation reports a failure.
        return false;
      }
    }

    List<String> children;
    try {
      children = await _fileIoApi.listDirectory(container, path) ?? [];
    } catch (_) {
      try {
        final ok = await _fileIoApi.deleteFile(container, path);
        if (ok) op?.mutate.recordDeletedEntry(path.split('/').last);
        return ok;
      } catch (_) {
        // Neither listable nor deletable: counts as not deleted.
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
      if (deletedSelf) op?.mutate.recordDeletedEntry(path.split('/').last);
      return deletedSelf && allOk;
    } catch (_) {
      // The folder may still be there, so it counts as not deleted.
      return false;
    }
  }
}
