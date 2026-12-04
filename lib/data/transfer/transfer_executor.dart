// Runs a planned manifest: copies the files one by one, keeps every entry's
// state current, stops at safe boundaries, and only removes the originals of
// a move once every file is verified at the destination.
//
// Guarantees (each covered by tests):
//   * An entry is `completed` only after [TransferBackend.copyFile] returned,
//     i.e. after any vault finalisation. Nothing is "completed" half-written.
//   * A file that fails or is aborted has its partial destination removed, or
//     is flagged `destinationDirty` if that removal did not work, so it is
//     never mistaken for a finished copy.
//   * A stop request (vault lock, disk full, ...) lets the file in flight
//     finish, starts no further file, and leaves the rest `pending`.
//   * The original of a move is removed only after EVERY file of the item is
//     completed and re-checked at the destination, and only the files that
//     were copied are removed (a folder is removed only when it is empty), so
//     a file added to the source meanwhile is never deleted.
//   * Retrying skips completed files.

import 'dart:async';
import 'dart:collection';

import 'transfer_backend.dart';
import 'transfer_manifest.dart';
import 'transfer_planner.dart';

/// How one item ended in this run.
enum TransferItemOutcome {
  /// Every file is at the destination (and, for a move, the original is gone).
  completed,

  /// Ran to the end but some entries failed, or the original could not be
  /// removed.
  failed,

  /// Stopped at a safe boundary (lock, disk full, ...): files remain pending.
  interrupted,

  /// The person cancelled.
  cancelled,
}

enum _EntryResult { ok, failed, aborted }

enum _Finalize { done, needsRecopy, failed, deferred }

class TransferExecutor {
  TransferExecutor({
    required this.manifest,
    required this.backend,
    required this.control,
    this.checkpoint,
  });

  final TransferManifest manifest;
  final TransferBackend backend;
  final TransferRunControl control;

  /// Called, and awaited, right before the originals of a move are removed.
  /// The caller persists the manifest there (the recovery journal flushes),
  /// so a crash after the first deletion can never leave a record that still
  /// says the files were being copied.
  final Future<void> Function()? checkpoint;

  TransferStopReason? _fatal;

  /// Why no further file is started, or null while the transfer may go on.
  TransferStopReason? get stopReason {
    if (control.cancelRequested) return TransferStopReason.cancelled;
    return _fatal ?? _controlStop;
  }

  /// A stop asked for from outside. Forcing the file in flight to give up
  /// (the grace period ran out, the vault is gone) is a stop even if nobody
  /// also set a reason.
  TransferStopReason? get _controlStop =>
      control.stopReason ??
      (control.abortInFlight ? TransferStopReason.lock : null);

  /// Runs [items] with at most [concurrency] in flight at once, then settles
  /// the manifest's phase.
  ///
  /// [handleItem] may take an item over (the caller's rename fast path, say):
  /// a non-null result is that item's outcome and the executor does not touch
  /// it. [onItemDone] is told how each item ended.
  Future<void> runAll(
    Iterable<TransferItem> items, {
    int concurrency = 4,
    Future<TransferItemOutcome?> Function(TransferItem item)? handleItem,
    void Function(TransferItem item, TransferItemOutcome outcome)? onItemDone,
  }) async {
    manifest.setPhase(TransferPhase.running);
    final queue = Queue<TransferItem>.of(items);
    Object? firstError;
    StackTrace? firstStack;

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final item = queue.removeFirst();
        TransferItemOutcome outcome;
        try {
          outcome = await _runOne(item, handleItem);
        } catch (e, st) {
          // One item blowing up must not strand the others half-started.
          firstError ??= e;
          firstStack ??= st;
          outcome = TransferItemOutcome.failed;
        }
        onItemDone?.call(item, outcome);
      }
    }

    final workers = concurrency < 1 ? 1 : concurrency;
    await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    settle();
    if (firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStack ?? StackTrace.current);
    }
  }

  Future<TransferItemOutcome> _runOne(
    TransferItem item,
    Future<TransferItemOutcome?> Function(TransferItem item)? handleItem,
  ) async {
    if (_isItemDone(item)) return TransferItemOutcome.completed;
    final stop = stopReason;
    if (stop != null) {
      return stop == TransferStopReason.cancelled
          ? TransferItemOutcome.cancelled
          : TransferItemOutcome.interrupted;
    }
    if (handleItem != null) {
      final taken = await handleItem(item);
      if (taken != null) return taken;
    }
    return runItem(item);
  }

  bool _isItemDone(TransferItem item) {
    if (item.skipped) return true;
    if (!item.isPlanned || !item.allEntriesCompleted) return false;
    if (item.strategy == TransferStrategy.tree && item.removeSource) {
      return item.sourceRemoved;
    }
    return true;
  }

  /// Copies everything in [item] that is not completed yet, then (for a move)
  /// removes the original. The item must be planned.
  Future<TransferItemOutcome> runItem(TransferItem item) async {
    if (!item.isPlanned) {
      throw StateError('Item ${item.index} was not planned');
    }
    if (_isItemDone(item)) return TransferItemOutcome.completed;

    // A second pass is only for files that vanished from the destination
    // between being copied and the source being removed.
    for (var pass = 0; pass < 2; pass++) {
      final stopped = await _copyEntries(item);
      if (stopped != null) return stopped;
      if (item.entries.any((e) => e.state == TransferEntryState.failed)) {
        return TransferItemOutcome.failed;
      }
      if (!(item.strategy == TransferStrategy.tree && item.removeSource) ||
          item.sourceRemoved) {
        return TransferItemOutcome.completed;
      }
      switch (await _finalizeSource(item, allowRecopy: pass == 0)) {
        case _Finalize.done:
          return TransferItemOutcome.completed;
        case _Finalize.failed:
          return TransferItemOutcome.failed;
        case _Finalize.deferred:
          return control.cancelRequested
              ? TransferItemOutcome.cancelled
              : TransferItemOutcome.interrupted;
        case _Finalize.needsRecopy:
          continue;
      }
    }
    return TransferItemOutcome.failed;
  }

  // ── copying ──────────────────────────────────────────────────────────────

  /// Returns null when every entry was attempted; otherwise how the item
  /// stopped early.
  Future<TransferItemOutcome?> _copyEntries(TransferItem item) async {
    final failedFolders = <String>{};
    for (final entry in item.entries) {
      if (entry.state == TransferEntryState.completed) continue;
      if (entry.state == TransferEntryState.failed) {
        if (entry.isDirectory) failedFolders.add(entry.relPath);
        continue;
      }
      if (control.cancelRequested) return TransferItemOutcome.cancelled;
      if (stopReason != null) return TransferItemOutcome.interrupted;

      if (_hasFailedAncestor(entry.relPath, failedFolders)) {
        manifest.failEntry(
          item,
          entry,
          TransferFailureReason.parentFolderFailed,
        );
        if (entry.isDirectory) failedFolders.add(entry.relPath);
        continue;
      }

      switch (await _runEntry(item, entry)) {
        case _EntryResult.ok:
          break;
        case _EntryResult.failed:
          if (entry.isDirectory) failedFolders.add(entry.relPath);
        case _EntryResult.aborted:
          return control.cancelRequested
              ? TransferItemOutcome.cancelled
              : TransferItemOutcome.interrupted;
      }
    }
    return null;
  }

  bool _hasFailedAncestor(String relPath, Set<String> failedFolders) {
    if (failedFolders.isEmpty) return false;
    String? p = TransferPaths.parentOf(relPath);
    while (p != null) {
      if (failedFolders.contains(p)) return true;
      p = TransferPaths.parentOf(p);
    }
    return false;
  }

  Future<_EntryResult> _runEntry(TransferItem item, TransferEntry entry) async {
    final destPath = TransferPaths.join(item.destPath, entry.destRelPath);
    // A partial or stale file from an earlier attempt must not be mistaken for
    // (or silently extended into) this copy: clear it out first. If it will
    // not go, the copy overwrites it and the entry stays flagged until then.
    if (entry.isFile && entry.destinationDirty) {
      final srcPath = TransferPaths.join(item.sourcePath, entry.relPath);
      final there = await _sourceStillThere(backend, srcPath);
      if (there == false) {
        // The original is gone (a move got as far as removing it before the
        // app stopped), so what is at the destination may be the only copy.
        await _keepSoleCopy(manifest, backend, item, entry, destPath);
        return entry.state == TransferEntryState.completed
            ? _EntryResult.ok
            : _EntryResult.failed;
      }
      // Removed only when the original is confirmed to be there to copy
      // again; if that cannot be told, the copy below overwrites it.
      if (there == true && await _removeQuietly(destPath)) {
        manifest.clearDirty(item, entry);
      }
    }
    manifest.beginEntry(item, entry);
    try {
      if (entry.isDirectory) {
        await backend.createDirectory(
          destPath,
          modifiedSecs: entry.modifiedSecs,
        );
        manifest.completeEntry(item, entry);
      } else {
        final bytes = await backend.copyFile(
          TransferFileJob(
            sourcePath: TransferPaths.join(item.sourcePath, entry.relPath),
            destPath: destPath,
            expectedSize: entry.sizeBytes,
            modifiedSecs: entry.modifiedSecs,
          ),
        );
        manifest.completeEntry(item, entry, bytes: bytes);
      }
      return _EntryResult.ok;
    } on TransferAbortedException catch (e) {
      await _rollback(
        item,
        entry,
        destPath,
        untouched: e.destinationUntouched,
      );
      return _EntryResult.aborted;
    } on TransferException catch (e) {
      // A copy that fails because the person cancelled it, or because the
      // vault is being forced shut, is that stop and not a failed file.
      if (control.cancelRequested || control.abortInFlight) {
        await _rollback(
          item,
          entry,
          destPath,
          untouched: e.destinationUntouched,
        );
        return _EntryResult.aborted;
      }
      if (e is TransferSourceMissingException || e.destinationUntouched) {
        // Nothing was written, so there is nothing of ours to clean up: what
        // is at the destination path (a file the person already had there, or
        // even the source itself) is not ours to remove.
        manifest.failEntry(
          item,
          entry,
          e.reason,
          detail: e.detail,
          destinationDirty: entry.destinationDirty,
        );
        return _EntryResult.failed;
      }
      await _fail(item, entry, destPath, e.reason, e.detail);
      if (e is TransferDiskFullException) {
        _fatal ??= TransferStopReason.diskFull;
      } else if (e is TransferDestinationFailingException) {
        _fatal ??= TransferStopReason.destinationFailing;
      }
      return _EntryResult.failed;
    } catch (e) {
      // An unexpected error while the transfer is being stopped (the vault
      // vanished under it, say) is the stop, not a failure of this file.
      if (control.cancelRequested || control.abortInFlight) {
        await _rollback(item, entry, destPath);
        return _EntryResult.aborted;
      }
      await _fail(
        item,
        entry,
        destPath,
        TransferFailureReason.unexpected,
        e.runtimeType.toString(),
      );
      return _EntryResult.failed;
    }
  }

  /// Back to pending, with the partial destination file removed.
  Future<void> _rollback(
    TransferItem item,
    TransferEntry entry,
    String destPath, {
    bool untouched = false,
  }) async {
    if (untouched) {
      manifest.resetEntry(item, entry, destinationDirty: entry.destinationDirty);
      return;
    }
    final gone = entry.isDirectory ? true : await _removeQuietly(destPath);
    manifest.resetEntry(item, entry, destinationDirty: !gone);
  }

  Future<void> _fail(
    TransferItem item,
    TransferEntry entry,
    String destPath,
    TransferFailureReason reason,
    String? detail,
  ) async {
    final gone = entry.isDirectory ? true : await _removeQuietly(destPath);
    manifest.failEntry(
      item,
      entry,
      reason,
      detail: detail,
      destinationDirty: !gone,
    );
  }

  Future<bool> _removeQuietly(String destPath) async {
    try {
      return await backend.removeDestination(destPath, isDirectory: false);
    } catch (_) {
      return false;
    }
  }

  // ── removing the original of a move ──────────────────────────────────────

  Future<_Finalize> _finalizeSource(
    TransferItem item, {
    required bool allowRecopy,
  }) async {
    // A lock/cancel is pending: leave the original alone; it is removed when
    // the transfer is resumed.
    if (control.cancelRequested || _controlStop != null) {
      return _Finalize.deferred;
    }

    // 1. Re-check that every copied file is really at the destination.
    var vanished = false;
    for (final e in item.entries) {
      if (!e.isFile) continue;
      int? size;
      try {
        size = await backend.destinationSize(
          TransferPaths.join(item.destPath, e.destRelPath),
        );
      } catch (_) {
        size = null;
      }
      if (size != null && size == e.transferredBytes) continue;
      vanished = true;
      if (allowRecopy) {
        manifest.resetEntry(item, e, destinationDirty: size != null);
      } else {
        manifest.failEntry(
          item,
          e,
          TransferFailureReason.copyFailed,
          detail: 'destination changed',
          destinationDirty: size != null,
        );
      }
    }
    if (vanished) {
      if (!allowRecopy) return _Finalize.failed;
      // The destination changed under us, so its folders may be gone too.
      // Creating a folder is idempotent: do them again before the files.
      for (final e in item.entries) {
        if (e.isDirectory && e.state == TransferEntryState.completed) {
          manifest.resetEntry(item, e);
        }
      }
      return _Finalize.needsRecopy;
    }

    // 2. Persist "every file is copied" BEFORE the first original goes: if
    //    the app dies after that, a record that still said "copying" would
    //    send the next run after a destination whose original no longer
    //    exists.
    try {
      await checkpoint?.call();
    } catch (_) {
      // Best effort; the resume path also refuses to remove a destination
      // whose original is gone.
    }

    //    Then remove the copied files, then the folders (deepest first, and
    //    only when empty). One that is already gone counts as removed.
    final entries = item.entries;
    var allGone = true;
    for (var i = entries.length - 1; i >= 0; i--) {
      final e = entries[i];
      if (!e.isFile) continue;
      final path = TransferPaths.join(item.sourcePath, e.relPath);
      if (await _sourceStillThere(backend, path) == false) continue;
      if (!await _deleteSourceQuietly(path, isDirectory: false)) {
        allGone = false;
      }
    }
    for (var i = entries.length - 1; i >= 0; i--) {
      final e = entries[i];
      if (!e.isDirectory) continue;
      final path = TransferPaths.join(item.sourcePath, e.relPath);
      if (!await _removeEmptySourceFolder(path)) allGone = false;
    }

    if (allGone) {
      manifest.markSourceRemoved(item);
      return _Finalize.done;
    }
    manifest.markSourceRemovalFailed(item);
    return _Finalize.failed;
  }

  Future<bool> _removeEmptySourceFolder(String path) async {
    try {
      if (!await backend.sourceExists(path, isDirectory: true)) return true;
      final left = await backend.listSource(path);
      // Unreadable or not empty: something we did not copy may be in there.
      if (left == null || left.isNotEmpty) return false;
    } catch (_) {
      return false;
    }
    return _deleteSourceQuietly(path, isDirectory: true);
  }

  Future<bool> _deleteSourceQuietly(
    String path, {
    required bool isDirectory,
  }) async {
    try {
      return await backend.deleteSource(path, isDirectory: isDirectory);
    } catch (_) {
      return false;
    }
  }

  // ── settling ─────────────────────────────────────────────────────────────

  /// Sets the manifest's phase from what happened: stopped (with the reason)
  /// when work was left because of a stop, finished otherwise.
  void settle({DateTime? now}) {
    if (control.cancelRequested) {
      manifest.setPhase(
        TransferPhase.stopped,
        stopReason: TransferStopReason.cancelled,
        now: now,
      );
      return;
    }
    final reason = _fatal ?? _controlStop;
    if (reason != null && manifest.hasWorkLeft) {
      manifest.setPhase(TransferPhase.stopped, stopReason: reason, now: now);
    } else {
      manifest.setPhase(TransferPhase.finished, now: now);
    }
  }
}

/// True or false when the backend can tell whether the original at [path]
/// exists; null when it cannot (the call failed).
Future<bool?> _sourceStillThere(TransferBackend backend, String path) async {
  try {
    return await backend.sourceExists(path, isDirectory: false);
  } catch (_) {
    return null;
  }
}

/// The original of [e] no longer exists but a destination file may: it is the
/// only copy, so it is never removed. When its size is what the plan expected
/// it is taken as the finished copy; otherwise the entry fails as "source
/// missing" with the file left exactly where it is.
Future<void> _keepSoleCopy(
  TransferManifest manifest,
  TransferBackend backend,
  TransferItem item,
  TransferEntry e,
  String destPath,
) async {
  int? size;
  try {
    size = await backend.destinationSize(destPath);
  } catch (_) {
    size = null;
  }
  if (size != null && size == e.sizeBytes) {
    manifest.beginEntry(item, e);
    manifest.completeEntry(item, e, bytes: size);
  } else {
    manifest.failEntry(item, e, TransferFailureReason.sourceMissing);
  }
}

// ── preparing a retry ───────────────────────────────────────────────────────

class TransferResumeReport {
  const TransferResumeReport({
    required this.toDo,
    required this.missingAtDestination,
    required this.partialsRemoved,
    required this.partialsLeft,
    this.changedAtSource = 0,
  });

  /// Files and folders that will be (re)done.
  final int toDo;

  /// Files marked completed that were gone (or the wrong size) at the
  /// destination and will be copied again.
  final int missingAtDestination;

  /// Partial destination files removed before the retry.
  final int partialsRemoved;

  /// Partial files that could not be removed; the retry overwrites them.
  final int partialsLeft;

  /// Files whose original changed after the plan and that were stopped as
  /// failed (`sourceChanged`) instead of being copied from their new state.
  final int changedAtSource;
}

abstract final class TransferResumePreparer {
  /// Makes an incomplete [manifest] ready to run again.
  ///
  ///  0. Folders that could not be read when planning are walked again.
  ///  1. Unfinished entries go back to pending ([TransferManifest.prepareForRetry]).
  ///  2. Completed files are re-checked at the destination; one that is gone or
  ///     the wrong size is copied again (when [verifyCompleted]). Where the
  ///     backend also reports times ([TransferStatReader]), one whose time no
  ///     longer matches the original's is copied again too.
  ///  2b. Where the backend reports sizes and times, an unfinished file whose
  ///     original changed since the plan is stopped as `sourceChanged`, never
  ///     copied from its new state into a half-finished tree. A file the
  ///     person retries after that stop is taken as the original is now.
  ///  3. Partial destination files left by an interrupted copy are removed
  ///     BEFORE anything is copied, so a half-written file is never taken for a
  ///     finished one. Only files this transfer was writing are touched.
  ///
  /// Completed files are never copied again.
  static Future<TransferResumeReport> prepare(
    TransferManifest manifest,
    TransferBackend backend, {
    bool verifyCompleted = true,
    bool Function()? shouldStop,
    TransferNamePolicy? names,
  }) async {
    // Folders that could not be listed when planning must be walked again NOW,
    // while they are still recognisable as such: once reset to pending they
    // would be "created" empty and their contents never copied.
    final planner = TransferPlanner(
      reader: backend,
      names: names ?? const _CaseSensitiveNames(),
      shouldStop: shouldStop,
    );
    for (final item in manifest.items) {
      await planner.replanFailedFolders(manifest, item);
    }
    final TransferStatReader? stats = switch (backend) {
      final TransferStatReader s => s,
      _ => null,
    };
    // Entries stopped earlier for a changed original: retrying one means the
    // person accepts the original as it is now (otherwise it would stop again
    // every time).
    final acceptChanged = <TransferEntry>{};
    for (final item in manifest.items) {
      for (final e in item.entries) {
        if (e.failure == TransferFailureReason.sourceChanged) {
          acceptChanged.add(e);
        }
      }
    }
    manifest.prepareForRetry();
    var missing = 0;
    var removed = 0;
    var left = 0;
    var changed = 0;

    for (final item in manifest.items) {
      if (item.skipped || !item.isPlanned) continue;
      // An item whose original is already gone must not be touched at all:
      // the destination is now the person's only copy and they may well have
      // edited it since, and there would be nothing to copy it again from.
      if (item.sourceRemoved) continue;
      final verify = verifyCompleted && item.strategy == TransferStrategy.tree;
      for (final e in item.entries) {
        if (shouldStop?.call() ?? false) throw const TransferAbortedException();
        if (!e.isFile) continue;
        final destPath = TransferPaths.join(item.destPath, e.destRelPath);

        if (verify && e.state == TransferEntryState.completed) {
          int? size;
          try {
            size = await backend.destinationSize(destPath);
          } catch (_) {
            size = null;
          }
          if (size == null || size != e.transferredBytes) {
            missing++;
            manifest.resetEntry(item, e, destinationDirty: size != null);
          } else if (stats != null && e.modifiedSecs > 0) {
            // Same size, but replaced or edited since? Plain files report a
            // time, and a copy carries the original's over.
            final there = await _statOrNull(() => stats.destinationStat(destPath));
            if (there != null &&
                there.modifiedSecs > 0 &&
                _timesDiffer(there.modifiedSecs, e.modifiedSecs)) {
              missing++;
              manifest.resetEntry(item, e, destinationDirty: true);
            }
          }
        }

        if (stats != null && e.state == TransferEntryState.pending) {
          final sourcePath = TransferPaths.join(item.sourcePath, e.relPath);
          final now = await _statOrNull(() => stats.sourceStat(sourcePath));
          if (now != null && _sourceChanged(e, now)) {
            if (acceptChanged.contains(e)) {
              manifest.refreshSource(
                item,
                e,
                sizeBytes: now.sizeBytes,
                modifiedSecs: now.modifiedSecs,
              );
            } else {
              // Kept dirty if a partial copy may be there, so the retry still
              // cleans it up before copying again.
              manifest.failEntry(
                item,
                e,
                TransferFailureReason.sourceChanged,
                destinationDirty: e.destinationDirty,
              );
              changed++;
              continue;
            }
          }
        }

        if (e.state == TransferEntryState.pending && e.destinationDirty) {
          final there = await _sourceStillThere(
            backend,
            TransferPaths.join(item.sourcePath, e.relPath),
          );
          if (there == false) {
            await _keepSoleCopy(manifest, backend, item, e, destPath);
            continue;
          }
          if (there == null) {
            // Cannot tell whether the original is there: leave the file; the
            // copy overwrites it if the original turns out to exist.
            left++;
            continue;
          }
          bool gone;
          try {
            gone = await backend.removeDestination(
              destPath,
              isDirectory: false,
            );
          } catch (_) {
            gone = false;
          }
          if (gone) {
            manifest.clearDirty(item, e);
            removed++;
          } else {
            left++;
          }
        }
      }
    }
    return TransferResumeReport(
      toDo: _toDo(manifest),
      missingAtDestination: missing,
      partialsRemoved: removed,
      partialsLeft: left,
      changedAtSource: changed,
    );
  }

  static Future<TransferFileStat?> _statOrNull(
    Future<TransferFileStat?> Function() read,
  ) async {
    try {
      return await read();
    } catch (_) {
      return null; // cannot tell: trust what is recorded
    }
  }

  static bool _timesDiffer(int a, int b) => (a - b).abs() > kTransferTimeSlackSecs;

  /// Whether the original is no longer what the plan measured. A plan that
  /// could not measure it (size and time both 0) has nothing to compare.
  static bool _sourceChanged(TransferEntry e, TransferFileStat now) {
    if (e.sizeBytes == 0 && e.modifiedSecs == 0) return false;
    if (now.sizeBytes != e.sizeBytes) return true;
    return e.modifiedSecs > 0 &&
        now.modifiedSecs > 0 &&
        _timesDiffer(now.modifiedSecs, e.modifiedSecs);
  }

  static int _toDo(TransferManifest m) {
    var n = 0;
    for (final item in m.items) {
      if (item.skipped) continue;
      for (final e in item.entries) {
        if (e.state != TransferEntryState.completed) n++;
      }
    }
    return n;
  }
}

/// Used when the caller does not supply the destination's naming rules: names
/// are taken as distinct, so no clash handling (and no renaming) happens.
class _CaseSensitiveNames implements TransferNamePolicy {
  const _CaseSensitiveNames();

  @override
  bool get destinationCaseSensitive => true;

  @override
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  ) async => {for (final n in sourceChildNames) n.toLowerCase()};

  @override
  String uniqueName(String name, Set<String> takenLowercase) => name;
}
