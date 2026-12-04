// Transfer backend for plain files on the device (no vault involved), built on
// dart:io only so it can be exercised against a real temporary directory.
//
// Paths in the manifest are container-relative; [resolveSource] and
// [resolveDest] turn them into absolute paths (the service passes the storage
// root joined with the relative path).

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'transfer_backend.dart';
import 'transfer_manifest.dart';

class LocalTransferBackend implements TransferBackend, TransferStatReader {
  LocalTransferBackend({
    required this.resolveSource,
    required this.resolveDest,
    this.control = const NoStopControl(),
    this.onBytes,
    this.chunkBytes = 4 * 1024 * 1024,
  });

  final String Function(String path) resolveSource;
  final String Function(String path) resolveDest;

  /// Polled between chunks: a cancel, or a forced stop, abandons the file and
  /// removes the partial copy. (A plain lock request is *not* acted on here:
  /// the file in flight is allowed to finish.)
  final TransferRunControl control;

  /// Told how many bytes each chunk wrote, for progress.
  final void Function(int bytes)? onBytes;

  final int chunkBytes;

  /// POSIX `ENOSPC` (also what Android reports) and Windows
  /// `ERROR_DISK_FULL` / `ERROR_HANDLE_DISK_FULL`.
  static bool isDiskFullError(FileSystemException e) {
    final code = e.osError?.errorCode;
    return code == 28 || code == 112 || code == 39;
  }

  /// POSIX `EPERM` / `EACCES` and Windows `ERROR_ACCESS_DENIED`: the folder
  /// is there, but the app may no longer use it (a permission was revoked).
  static bool isAccessDeniedError(FileSystemException e) {
    final code = e.osError?.errorCode;
    return code == 1 || code == 13 || code == 5;
  }

  @override
  Future<List<TransferSourceEntry>?> listSource(String path) async {
    try {
      final out = <TransferSourceEntry>[];
      await for (final entity in Directory(
        resolveSource(path),
      ).list(followLinks: false)) {
        final name = _leafOf(entity.path);
        if (name.isEmpty) continue;
        if (entity is Directory) {
          out.add(
            TransferSourceEntry(
              name: name,
              isDirectory: true,
              modifiedSecs: await _modifiedSecs(entity),
            ),
          );
        } else if (entity is File) {
          int size = 0;
          try {
            size = await entity.length();
          } on FileSystemException {
            // Reported when the copy is attempted.
          }
          out.add(
            TransferSourceEntry(
              name: name,
              isDirectory: false,
              sizeBytes: size,
              modifiedSecs: await _modifiedSecs(entity),
            ),
          );
        }
        // Links and other special entries are not followed or copied.
      }
      // File systems list in no particular order. A stable one makes the
      // report and a resumed run predictable.
      out.sort((a, b) => a.name.compareTo(b.name));
      return out;
    } on FileSystemException {
      return null;
    }
  }

  static String _leafOf(String path) {
    var end = path.length;
    while (end > 0 && (path[end - 1] == '/' || path[end - 1] == '\\')) {
      end--;
    }
    var start = end;
    while (start > 0 && path[start - 1] != '/' && path[start - 1] != '\\') {
      start--;
    }
    return path.substring(start, end);
  }

  Future<int> _modifiedSecs(FileSystemEntity entity) async {
    try {
      return (await entity.stat()).modified.millisecondsSinceEpoch ~/ 1000;
    } on FileSystemException {
      return 0;
    }
  }

  @override
  Future<void> createDirectory(
    String destPath, {
    required int modifiedSecs,
  }) async {
    try {
      await Directory(resolveDest(destPath)).create(recursive: true);
    } on FileSystemException catch (e) {
      if (isDiskFullError(e)) throw const TransferDiskFullException();
      throw TransferException(
        isAccessDeniedError(e)
            ? TransferFailureReason.accessDenied
            : TransferFailureReason.copyFailed,
      );
    }
  }

  @override
  Future<int> copyFile(TransferFileJob job) async {
    final sourcePath = resolveSource(job.sourcePath);
    final destPath = resolveDest(job.destPath);
    final source = File(sourcePath);

    // Opening the destination for writing empties it: never let that be the
    // source. Reporting a self-copy as done would let a move delete the only
    // copy, so it is a failure.
    if (File(destPath).absolute.path == source.absolute.path) {
      throw const TransferException(
        TransferFailureReason.copyFailed,
        null,
        true,
      );
    }
    if (!await source.exists()) throw const TransferSourceMissingException();

    RandomAccessFile? input;
    RandomAccessFile? output;
    var finished = false;
    var written = 0;
    try {
      input = await source.open();
      await Directory(File(destPath).parent.path).create(recursive: true);
      output = await File(destPath).open(mode: FileMode.write);
      var current = await input.read(chunkBytes);
      while (current.isNotEmpty) {
        if (control.cancelRequested || control.abortInFlight) {
          throw const TransferAbortedException();
        }
        // The next piece is read while this one is written.
        final Future<Uint8List> next = input.read(chunkBytes);
        try {
          await output.writeFrom(current);
        } catch (_) {
          // The read in flight must finish before the file is closed.
          await next.then<void>((_) {}, onError: (_) {});
          rethrow;
        }
        written += current.length;
        onBytes?.call(current.length);
        current = await next;
      }
      await output.flush();
      finished = true;
    } on FileSystemException catch (e) {
      if (isDiskFullError(e)) throw const TransferDiskFullException();
      // Failing before the destination was opened (an unreadable source) left
      // whatever is at that path exactly as it was.
      throw TransferException(
        isAccessDeniedError(e)
            ? TransferFailureReason.accessDenied
            : TransferFailureReason.copyFailed,
        null,
        output == null,
      );
    } finally {
      await _closeQuietly(input);
      await _closeQuietly(output);
      // Only a destination this call opened (and so emptied) is ours to
      // delete; before that it may be a file the person already had there.
      if (!finished && output != null) {
        try {
          await File(destPath).delete();
        } on FileSystemException {
          // Nothing was created, or it will be cleaned up before a retry.
        }
      }
    }
    try {
      await File(destPath).setLastModified(await source.lastModified());
    } on FileSystemException {
      // The copy is fine; only its timestamp is not carried over.
    }
    return written;
  }

  Future<void> _closeQuietly(RandomAccessFile? f) async {
    try {
      await f?.close();
    } on FileSystemException {
      // Already closed or the volume is gone.
    }
  }

  @override
  Future<bool> removeDestination(
    String destPath, {
    required bool isDirectory,
  }) async {
    final path = resolveDest(destPath);
    try {
      final type = await FileSystemEntity.type(path, followLinks: false);
      if (type == FileSystemEntityType.notFound) return true;
      if (isDirectory) {
        if (type != FileSystemEntityType.directory) return false;
        await Directory(path).delete(); // empty folders only, never recursive
      } else {
        if (type == FileSystemEntityType.directory) return false;
        await File(path).delete();
      }
      return true;
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<int?> destinationSize(String destPath) async {
    try {
      final path = resolveDest(destPath);
      if (await FileSystemEntity.type(path, followLinks: false) !=
          FileSystemEntityType.file) {
        return null;
      }
      return await File(path).length();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<TransferFileStat?> sourceStat(String path) =>
      _fileStat(resolveSource(path));

  @override
  Future<TransferFileStat?> destinationStat(String destPath) =>
      _fileStat(resolveDest(destPath));

  Future<TransferFileStat?> _fileStat(String path) async {
    try {
      if (await FileSystemEntity.type(path, followLinks: false) !=
          FileSystemEntityType.file) {
        return null;
      }
      final stat = await File(path).stat();
      return TransferFileStat(
        sizeBytes: stat.size,
        modifiedSecs: stat.modified.millisecondsSinceEpoch ~/ 1000,
      );
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<bool> sourceExists(String path, {required bool isDirectory}) async {
    final resolved = resolveSource(path);
    try {
      final type = await FileSystemEntity.type(resolved, followLinks: false);
      return isDirectory
          ? type == FileSystemEntityType.directory
          : type == FileSystemEntityType.file;
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<bool> deleteSource(
    String sourcePath, {
    required bool isDirectory,
  }) async {
    final path = resolveSource(sourcePath);
    try {
      final type = await FileSystemEntity.type(path, followLinks: false);
      if (type == FileSystemEntityType.notFound) return true;
      if (isDirectory) {
        if (type != FileSystemEntityType.directory) return false;
        await Directory(path).delete(); // fails while anything is inside
      } else {
        if (type == FileSystemEntityType.directory) return false;
        await File(path).delete();
      }
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
