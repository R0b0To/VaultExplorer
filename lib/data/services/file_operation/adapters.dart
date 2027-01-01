part of '../file_operation_service.dart';

// ── Transfer adapters ───────────────────────────────────────────────────────
//
// The transfer logic itself (planning, running, retrying, journaling) lives in
// lib/data/transfer and knows nothing of Flutter or the native layer. These
// classes are the thin glue that lets it work on a mounted container.

/// Reads the operation's cancel / stop / forced-stop flags as the transfer
/// code polls them.
class _OperationRunControl implements TransferRunControl {
  _OperationRunControl(this._op);

  final FileOperation _op;

  @override
  bool get cancelRequested => _op.cancelRequested;

  @override
  TransferStopReason? get stopReason => _op.stopRequest;

  @override
  bool get abortInFlight => _op.mutate.abortInFlight;
}

/// Name clashes at the destination, using the destination's own rules (some
/// file systems ignore case, vault formats differ).
class _VaultNamePolicy implements TransferNamePolicy {
  _VaultNamePolicy(this._io, this._dest);

  final VaultFileIoApi _io;
  final MountedContainer _dest;

  @override
  bool get destinationCaseSensitive => isDestinationCaseSensitive(_dest);

  @override
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  ) async {
    // Every name a renamed child must avoid: its siblings in the source
    // (they are about to be written too) and what is already there.
    final caseSensitive = destinationCaseSensitive;
    String fold(String n) => foldEntryName(n, caseSensitive: caseSensitive);
    final taken = <String>{for (final n in sourceChildNames) fold(n)};
    final existing = await _io.listDirectory(_dest, destFolderPath);
    for (final line in existing ?? const <String>[]) {
      if (line.startsWith('System:')) continue;
      taken.add(fold(RawEntry.parse(line).name));
    }
    return taken;
  }

  @override
  String uniqueName(String name, Set<String> takenFolded) =>
      FileOperationService.makeUniqueName(
        name,
        takenFolded,
        caseSensitive: destinationCaseSensitive,
      );
}

/// Hands changes of the manifest on to the operation's listeners, so the
/// progress UI follows every file, at most ten times a second.
class _ManifestForwarder {
  _ManifestForwarder(this._op, this._manifest);

  final FileOperation _op;
  final TransferManifest _manifest;
  static const Duration _minGap = Duration(milliseconds: 100);
  DateTime? _last;
  bool _attached = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    _manifest.addListener(_onChanged);
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    _manifest.removeListener(_onChanged);
    _op.mutate.touch(); // whatever the throttle swallowed last
  }

  void _onChanged() {
    final now = DateTime.now();
    final last = _last;
    if (last != null && now.difference(last) < _minGap) return;
    _last = now;
    _op.mutate.touch();
  }
}

/// A transfer between mounted containers (vaults, SAF, device storage)
/// through the native file API.
class _VaultTransferBackend implements TransferBackend {
  _VaultTransferBackend(this._service, this._op, this._src, this._dest);

  final FileOperationService _service;
  final FileOperation _op;
  final MountedContainer _src;
  final MountedContainer _dest;

  VaultFileIoApi get _io => _service._fileIoApi;

  /// Bytes written per destination file in this run, for destinations that
  /// cannot report a size afterwards (some SAF providers).
  final Map<String, int> _written = {};

  @override
  Future<List<TransferSourceEntry>?> listSource(String path) async {
    try {
      final raw = await _io.listDirectory(_src, path);
      if (raw == null) return null;
      final out = <TransferSourceEntry>[];
      for (final line in raw) {
        if (line.startsWith('System:')) continue;
        final e = RawEntry.parse(line);
        out.add(
          TransferSourceEntry(
            name: e.name,
            isDirectory: e.isDir,
            sizeBytes: e.sizeBytes,
            modifiedSecs: e.modifiedSecs,
          ),
        );
      }
      return out;
    } catch (_) {
      return null; // reported as an unreadable folder, not a failed transfer
    }
  }

  @override
  Future<void> createDirectory(
    String destPath, {
    required int modifiedSecs,
  }) async {
    var ok = false;
    try {
      ok = await _io.createDirectory(_dest, destPath);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      // Also false when the folder already exists (merging into it): only a
      // folder that is still not there is a failure.
      var exists = false;
      try {
        exists = await _io.entryExists(_dest, destPath, isDir: true);
      } catch (_) {
        exists = false;
      }
      if (!exists) {
        throw TransferException(
          await _io.isRootDirectoryFull(_dest)
              ? TransferFailureReason.rootFolderFull
              : TransferFailureReason.destinationWriteFailed,
        );
      }
    }
    // Its time is stamped when the run is over (see [_applyDirTimes]): the
    // files written into the folder would move it again.
  }

  @override
  Future<int> copyFile(TransferFileJob job) =>
      _service._transferFile(_op, _src, _dest, job, _written);

  @override
  Future<bool> removeDestination(
    String destPath, {
    required bool isDirectory,
  }) async {
    if (isDirectory) {
      // Never delete a folder at the destination: a backend may remove it
      // with everything inside. Only report whether it is gone already.
      return !await _entryPresent(_dest, destPath, isDir: true);
    }
    try {
      if (await _io.deleteFile(_dest, destPath)) {
        _written.remove(destPath);
        return true;
      }
    } catch (_) {
      // Fall through to the check below.
    }
    return !await _entryPresent(_dest, destPath, isDir: false);
  }

  @override
  Future<int?> destinationSize(String destPath) async {
    try {
      final size = await _io.getFileSize(_dest, destPath);
      // A storage-access provider can report 0 for a file it holds in full,
      // with no size recorded. Where the file is known to have been written at
      // a size, reading it settles which it is, so the size that was confirmed
      // when it was written is the size seen now.
      if (size == 0 && _dest.isSafStorage) {
        final known = _written[destPath];
        if (known != null &&
            known > 0 &&
            await hasExactlyBytes(
              (offset, length) =>
                  _io.readFileChunk(_dest, destPath, offset, length),
              known,
            )) {
          return known;
        }
      }
      if (size >= 0) return size;
      // Some providers cannot report a size. The file counts as there, at the
      // size it was written, if it is listed.
      final known = _written[destPath];
      if (known != null &&
          await _io.entryExists(_dest, destPath, isDir: false)) {
        return known;
      }
    } catch (_) {
      // Unknown: the caller treats the file as not (properly) there.
    }
    return null;
  }

  @override
  Future<bool> sourceExists(String path, {required bool isDirectory}) async {
    // Unknown (an error) counts as "still there": the safe direction, since
    // "gone" lets the caller skip removing something.
    return _entryPresent(_src, path, isDir: isDirectory);
  }

  @override
  Future<bool> deleteSource(
    String sourcePath, {
    required bool isDirectory,
  }) async {
    try {
      if (await _io.deleteFile(_src, sourcePath)) return true;
    } catch (_) {
      // Fall through to the check below.
    }
    return !await _entryPresent(_src, sourcePath, isDir: isDirectory);
  }

  Future<bool> _entryPresent(
    MountedContainer container,
    String path, {
    required bool isDir,
  }) async {
    try {
      return await _io.entryExists(container, path, isDir: isDir);
    } catch (_) {
      // Cannot tell, so say it is there: nothing is then reported as removed.
      return true;
    }
  }
}
