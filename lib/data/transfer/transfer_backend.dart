// What the transfer planner and executor need from the outside world.
//
// Everything that touches storage (vault native calls, SAF, plain dart:io)
// sits behind these interfaces, so the manifest/retry/checkpoint logic is
// plain Dart that can be tested with an in-memory fake that fails on demand.

import 'transfer_manifest.dart';

/// '/'-separated, container-relative path helpers. Children are built as
/// `'$base/$name'` (no special case for a root), exactly as the file
/// operation code always has.
abstract final class TransferPaths {
  /// [rel] below [base]; '' means [base] itself.
  static String join(String base, String rel) =>
      rel.isEmpty ? base : '$base/$rel';

  /// `parent/name` as a *relative* path ('' parent = top of the item).
  static String child(String parentRel, String name) =>
      parentRel.isEmpty ? name : '$parentRel/$name';

  /// The relative path of the folder containing [rel] ('' for a top-level
  /// child), or null for '' itself.
  static String? parentOf(String rel) {
    if (rel.isEmpty) return null;
    final i = rel.lastIndexOf('/');
    return i < 0 ? '' : rel.substring(0, i);
  }
}

/// One child of a source folder.
class TransferSourceEntry {
  const TransferSourceEntry({
    required this.name,
    required this.isDirectory,
    this.sizeBytes = 0,
    this.modifiedSecs = 0,
  });

  final String name;
  final bool isDirectory;
  final int sizeBytes;
  final int modifiedSecs;
}

abstract interface class TransferSourceReader {
  /// The children of the folder at [path] (system/hidden bookkeeping entries
  /// already filtered out), or null when it cannot be read.
  Future<List<TransferSourceEntry>?> listSource(String path);
}

/// One file to copy.
class TransferFileJob {
  const TransferFileJob({
    required this.sourcePath,
    required this.destPath,
    required this.expectedSize,
    required this.modifiedSecs,
  });

  final String sourcePath;
  final String destPath;

  /// Size measured when the tree was planned. The real size is whatever
  /// [TransferBackend.copyFile] reports back.
  final int expectedSize;
  final int modifiedSecs;
}

/// Storage operations for one transfer.
abstract interface class TransferBackend implements TransferSourceReader {
  /// Creates the destination folder if it is not there. Idempotent.
  Future<void> createDirectory(String destPath, {required int modifiedSecs});

  /// Copies one file and returns the number of bytes now at the destination.
  ///
  /// When this returns normally the file is complete AND finalised (for a
  /// vault: the protected write is flushed and closed). It throws on any
  /// failure, using the exceptions below where a distinction matters.
  Future<int> copyFile(TransferFileJob job);

  /// Best-effort removal of whatever is at [destPath]. True when nothing is
  /// there afterwards (removed, or it was never there).
  Future<bool> removeDestination(String destPath, {required bool isDirectory});

  /// Size of the file at [destPath], or null when it is not there.
  Future<int?> destinationSize(String destPath);

  /// Whether something exists at the source path.
  Future<bool> sourceExists(String path, {required bool isDirectory});

  /// Removes ONE entry at the source (not recursive). True when nothing is
  /// there afterwards. Folders are removed only once they are empty.
  Future<bool> deleteSource(String sourcePath, {required bool isDirectory});
}

/// A file's size and last-modified time (whole seconds), as a storage layer
/// reports them now.
class TransferFileStat {
  const TransferFileStat({required this.sizeBytes, required this.modifiedSecs});

  final int sizeBytes;
  final int modifiedSecs;
}

/// Optional: a backend whose storage reports both size and time reliably (plain
/// device files do; a storage-access provider may not). When a backend offers
/// this, resuming a transfer also notices an original that changed since the
/// plan and a finished copy that was replaced, instead of trusting sizes alone.
abstract interface class TransferStatReader {
  /// The original at [path], or null when it is not there or cannot be read.
  Future<TransferFileStat?> sourceStat(String path);

  /// The file at [destPath], or null when it is not there or cannot be read.
  Future<TransferFileStat?> destinationStat(String destPath);
}

/// Times from two storage layers (or two writes) are compared with this much
/// slack: FAT keeps even seconds, and a copy's time is carried over rounded.
const int kTransferTimeSlackSecs = 2;

/// Controls a running transfer from the outside.
abstract interface class TransferRunControl {
  /// The person cancelled: stop everything now, abandoning the file in flight.
  bool get cancelRequested;

  /// Set when the transfer must stop at the next safe boundary (a lock was
  /// requested, ...): the file being copied is finished, no further file is
  /// started. Null while the transfer may carry on.
  TransferStopReason? get stopReason;

  /// The file in flight must be abandoned now: the grace period for finishing
  /// it ran out, or the vault is already gone. It goes back to pending.
  bool get abortInFlight;
}

/// A [TransferRunControl] that never stops (tests, simple callers).
class NoStopControl implements TransferRunControl {
  const NoStopControl();
  @override
  bool get cancelRequested => false;
  @override
  TransferStopReason? get stopReason => null;
  @override
  bool get abortInFlight => false;
}

/// Naming rules for the destination, needed only while planning a tree.
abstract interface class TransferNamePolicy {
  /// False for destinations (FAT, exFAT, NTFS, SAF...) where two names that
  /// differ only by case are the same entry.
  bool get destinationCaseSensitive;

  /// Lowercased names a renamed child must avoid in the destination folder at
  /// [destFolderPath]: every one of [sourceChildNames] plus whatever the
  /// destination folder already holds.
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  );

  /// [name] changed so that its lowercase form is not in [takenLowercase].
  String uniqueName(String name, Set<String> takenLowercase);
}

// ── exceptions a backend may throw from copyFile / createDirectory ──────────

/// Base class: a failure with a stable reason code.
class TransferException implements Exception {
  const TransferException(
    this.reason, [
    this.detail,
    this.destinationUntouched = false,
  ]);
  final TransferFailureReason reason;

  /// Free text for this session's UI; never persisted (may embed a path).
  final String? detail;

  /// True when the copy was refused before anything at the destination path
  /// was opened, replaced or removed (an unreadable source, a copy onto
  /// itself). Whatever is at that path was not put there by this attempt, so
  /// the executor must not clean it up as a "partial file".
  final bool destinationUntouched;
  @override
  String toString() =>
      'TransferException($reason${detail == null ? '' : ': $detail'})';
}

class TransferSourceMissingException extends TransferException {
  const TransferSourceMissingException([String? detail])
    : super(TransferFailureReason.sourceMissing, detail);
}

/// The destination is out of space. Stops the whole transfer: every later
/// file would fail the same way.
class TransferDiskFullException extends TransferException {
  const TransferDiskFullException([String? detail])
    : super(TransferFailureReason.diskFull, detail);
}

/// The destination keeps refusing writes (several in a row). Stops the whole
/// transfer.
class TransferDestinationFailingException extends TransferException {
  const TransferDestinationFailingException([String? detail])
    : super(TransferFailureReason.destinationWriteFailed, detail);
}

/// Thrown by a backend that noticed [TransferRunControl.cancelRequested] or
/// [TransferRunControl.abortInFlight] mid-file. Not a failure.
class TransferAbortedException implements Exception {
  const TransferAbortedException({this.destinationUntouched = false});

  /// See [TransferException.destinationUntouched].
  final bool destinationUntouched;
  @override
  String toString() => 'TransferAbortedException';
}
