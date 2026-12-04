// Runs a planned delete: removes the files and folders of a manifest one by
// one, children before the folder that holds them, and keeps every entry's
// state current so that a stop, a lock or a crash shows exactly what is gone
// and what is left.
//
// Guarantees (each covered by tests):
//   * An entry is `completed` only after the storage layer confirmed it is
//     gone. One that was already gone counts as done: a resume never fails
//     because an earlier run got further than its record said.
//   * Only what the plan listed is removed. A folder is removed only when it
//     is empty, so something added to it since the plan is never deleted.
//   * With [verifySizes] (a resume, when time has passed) a file whose size is
//     no longer the recorded one is left alone and fails as `sourceChanged`:
//     it may be something the person recreated under the same name.
//   * A stop request (vault lock) lets the entry in flight finish, starts no
//     further entry, and leaves the rest `pending`.
//
// Pure Dart: the storage layer is the same [TransferBackend] that copies use
// (`listSource`, `sourceExists`, `deleteSource`).

import 'transfer_backend.dart';
import 'transfer_executor.dart' show TransferItemOutcome;
import 'transfer_manifest.dart';

class TransferDeleteExecutor {
  TransferDeleteExecutor({
    required this.manifest,
    required this.backend,
    required this.control,
    this.verifySizes = false,
    this.onEntryDone,
  });

  final TransferManifest manifest;
  final TransferBackend backend;
  final TransferRunControl control;

  /// Compare each file's size with the recorded one before removing it.
  final bool verifySizes;

  /// Told after each entry is removed (or found already gone), so the caller
  /// can show a running count.
  final void Function(TransferItem item, TransferEntry entry)? onEntryDone;

  /// Names and sizes of folders listed for the size check, until the folder
  /// itself has been dealt with.
  final Map<String, Map<String, int>?> _listings = {};

  /// Why no further entry is started, or null while the delete may go on.
  TransferStopReason? get stopReason {
    if (control.cancelRequested) return TransferStopReason.cancelled;
    return control.stopReason ??
        (control.abortInFlight ? TransferStopReason.lock : null);
  }

  /// Runs [items] in order, then settles the manifest's phase. An item reached
  /// after a stop is reported as interrupted (or cancelled) without being
  /// touched.
  Future<void> runAll(
    Iterable<TransferItem> items, {
    void Function(TransferItem item, TransferItemOutcome outcome)? onItemDone,
  }) async {
    manifest.setPhase(TransferPhase.running);
    try {
      for (final item in items) {
        if (item.skipped || !item.isPlanned) continue;
        final stop = stopReason;
        final TransferItemOutcome outcome;
        if (stop != null) {
          outcome = stop == TransferStopReason.cancelled
              ? TransferItemOutcome.cancelled
              : TransferItemOutcome.interrupted;
        } else {
          outcome = await runItem(item);
        }
        onItemDone?.call(item, outcome);
      }
    } finally {
      settle();
    }
  }

  /// Removes everything in [item] that is not completed yet.
  Future<TransferItemOutcome> runItem(TransferItem item) async {
    final entries = item.entries;
    try {
      // The plan lists a folder before what is in it; backwards, every folder
      // comes after its contents.
      for (var i = entries.length - 1; i >= 0; i--) {
        final e = entries[i];
        if (e.state == TransferEntryState.completed ||
            e.state == TransferEntryState.failed) {
          continue;
        }
        if (control.cancelRequested) return TransferItemOutcome.cancelled;
        if (stopReason != null) return TransferItemOutcome.interrupted;
        await _remove(item, e);
      }
    } finally {
      _listings.clear();
    }
    return entries.any((e) => e.state == TransferEntryState.failed)
        ? TransferItemOutcome.failed
        : TransferItemOutcome.completed;
  }

  Future<void> _remove(TransferItem item, TransferEntry e) async {
    final path = TransferPaths.join(item.sourcePath, e.relPath);
    try {
      if (await _isGone(path, e.isDirectory)) {
        manifest.completeEntry(item, e);
        onEntryDone?.call(item, e);
        return;
      }
      if (e.isDirectory) {
        // Only an empty folder goes: the storage layer may remove a folder
        // with everything in it, and the plan did not list what was added
        // since.
        final children = await backend.listSource(path);
        if (children == null || children.isNotEmpty) {
          manifest.failEntry(item, e, TransferFailureReason.deleteFailed);
          return;
        }
        _listings.remove(path);
      } else if (verifySizes && !(e.sizeBytes == 0 && e.modifiedSecs == 0)) {
        // (A plan that could not measure the file has nothing to compare.)
        final slash = path.lastIndexOf('/');
        final listing = await _listingOf(slash < 0 ? '' : path.substring(0, slash));
        if (listing == null) {
          // Cannot tell what is there now: leave it.
          manifest.failEntry(item, e, TransferFailureReason.deleteFailed);
          return;
        }
        final size = listing[slash < 0 ? path : path.substring(slash + 1)];
        if (size == null) {
          // Not in its folder any more.
          manifest.completeEntry(item, e);
          onEntryDone?.call(item, e);
          return;
        }
        if (size != e.sizeBytes) {
          manifest.failEntry(item, e, TransferFailureReason.sourceChanged);
          return;
        }
      }
      final ok = await backend.deleteSource(path, isDirectory: e.isDirectory);
      if (ok) {
        manifest.completeEntry(item, e);
        onEntryDone?.call(item, e);
      } else {
        manifest.failEntry(item, e, TransferFailureReason.deleteFailed);
      }
    } catch (error) {
      // Forced to stop (the vault is going away): not a failed entry. It stays
      // pending, and a resume finds it gone or deletes it then.
      if (control.cancelRequested || control.abortInFlight) return;
      manifest.failEntry(
        item,
        e,
        TransferFailureReason.unexpected,
        detail: error.runtimeType.toString(),
      );
    }
  }

  /// True only when the storage layer says the entry is not there; a failed
  /// check is "do not know", and the delete is then attempted.
  Future<bool> _isGone(String path, bool isDirectory) async {
    try {
      return !await backend.sourceExists(path, isDirectory: isDirectory);
    } catch (_) {
      return false;
    }
  }

  /// Names and sizes in the folder at [path] as it lists now, or null when it
  /// cannot be listed. Kept until the folder itself has been dealt with.
  Future<Map<String, int>?> _listingOf(String path) async {
    if (_listings.containsKey(path)) return _listings[path];
    return _listings[path] = await _list(path);
  }

  Future<Map<String, int>?> _list(String path) async {
    try {
      final children = await backend.listSource(path);
      if (children == null) return null;
      return {for (final c in children) c.name: c.sizeBytes};
    } catch (_) {
      return null;
    }
  }

  /// Settles the manifest's phase from what happened: stopped when a stop
  /// left work behind, finished otherwise (entries that failed are recorded
  /// on their own).
  void settle({DateTime? now}) {
    if (control.cancelRequested) {
      manifest.setPhase(
        TransferPhase.stopped,
        stopReason: TransferStopReason.cancelled,
        now: now,
      );
      return;
    }
    final reason = stopReason;
    if (reason != null && manifest.hasWorkLeft) {
      manifest.setPhase(TransferPhase.stopped, stopReason: reason, now: now);
    } else {
      manifest.setPhase(TransferPhase.finished, now: now);
    }
  }
}

/// The name policy for planning a delete: nothing is placed anywhere, so no
/// name is ever changed.
class TransferKeepNames implements TransferNamePolicy {
  const TransferKeepNames();

  @override
  bool get destinationCaseSensitive => true;

  @override
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  ) async => const <String>{};

  @override
  String uniqueName(String name, Set<String> takenLowercase) => name;
}
