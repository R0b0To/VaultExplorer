// Local-storage counterpart to the native-channel calls in
// [VaultFileIoApi] (vault_file_io_api.dart). Every method here operates on
// a real, plain, already-decrypted absolute path via dart:io/dart:ui --
// there is no container, no session, and nothing to decrypt. [VaultFileIoApi]
// delegates to this class for any call whose [MountedContainer] is
// [kDecoyLocalVolId] (see local_storage_container.dart), the same split
// already established for delete/copy/move in
// [FileOperationService.enqueueLocalTransfer] and for open/share in
// [VaultLocalShareApi].
//
// Paths handed in by callers (file_browser_screen.dart, browser_dialogs.dart,
// etc.) are always relative to the container root -- '' at the root, or a
// slash-joined relative path like 'DCIM/Camera/photo.jpg', never with a
// leading slash (see browser_dialogs.dart's `'$currentDirPath/$name'`
// construction). [_resolve] joins that onto the container's real root path.
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/filesystem/local_path_metadata.dart';
import 'package:vaultexplorer/core/utils/listing_job.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/features/decoy/local/decoy_local_repository.dart';

class LocalFileIoBackend {
  const LocalFileIoBackend();

  static const DecoyLocalRepository _repo = DecoyLocalRepository();

  String _resolve(String rootPath, String relativePath) =>
      relativePath.isEmpty ? rootPath : p.join(rootPath, relativePath);

  /// Public alias of [_resolve] for callers outside this class that need
  /// to turn a (rootPath, relativePath) pair into the real absolute path
  /// themselves -- currently just [VaultFileIoApi.copyFile], which needs
  /// an absolute path for whichever side of a cross-container copy is
  /// Local Storage (the other side is a container-relative fatPath, not
  /// a real filesystem path, so that side is left alone).
  String resolve(String rootPath, String relativePath) =>
      _resolve(rootPath, relativePath);

  Future<bool> entryExists(
    String rootPath,
    String relativePath, {
    required bool isDir,
  }) async {
    try {
      final path = _resolve(rootPath, relativePath);
      return isDir
          ? await Directory(path).exists()
          : await File(path).exists();
    } catch (_) {
      return false;
    }
  }

  Future<bool> canListDirectory(String rootPath, String dirPath) async {
    try {
      final directory = Directory(_resolve(rootPath, dirPath));
      if (!await directory.exists()) return false;
      await for (final _ in directory.list(followLinks: false)) {}
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> listDirectory(
    String rootPath,
    String dirPath, {
    bool refresh = false,
  }) async {
    final entries = await listDirectoryEntries(
      rootPath,
      dirPath,
      refresh: refresh,
    );
    return entries.map((e) => e.raw).toList();
  }

  /// The same listing as [listDirectory], as the [RawEntry] values the
  /// repository already produced -- for callers (the interactive browser)
  /// that want entries, not wire strings, so nothing is formatted only to be
  /// parsed straight back.
  Future<List<RawEntry>> listDirectoryEntries(
    String rootPath,
    String dirPath, {
    bool refresh = false,
  }) {
    return _repo.listDirectory(
      _resolve(rootPath, dirPath),
      refresh: refresh,
    );
  }

  /// [listDirectoryEntries] for a folder that may be huge: while it is still
  /// being read, [onPartial] receives growing name-sorted snapshots, and the
  /// returned job completes with the finished listing. See
  /// [DecoyLocalRepository.listDirectoryProgressive].
  ListingJob<List<RawEntry>> listDirectoryProgressive(
    String rootPath,
    String dirPath, {
    bool refresh = false,
    void Function(List<RawEntry> partial)? onPartial,
  }) {
    return _repo.listDirectoryProgressive(
      _resolve(rootPath, dirPath),
      refresh: refresh,
      onPartial: onPartial,
    );
  }

  Future<bool> decryptFile(
    String rootPath,
    String fileName,
    String destPath,
  ) async {
    try {
      final srcFile = File(_resolve(rootPath, fileName));
      if (!await srcFile.exists()) return false;
      final destFile = File(destPath);
      await destFile.parent.create(recursive: true);
      await srcFile.copy(destPath);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> writeBackFile(
    String rootPath,
    String fileName,
    String sourcePath,
  ) async {
    try {
      final srcFile = File(sourcePath);
      if (!await srcFile.exists()) return false;
      final destFile = File(_resolve(rootPath, fileName));
      await destFile.parent.create(recursive: true);
         await srcFile.copy(destFile.path);
      DecoyLocalRepository.invalidatePathAndParent(destFile.path);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<int> getFileSize(String rootPath, String fileName) async {
    try {
      final file = File(_resolve(rootPath, fileName));
      if (!await file.exists()) return -1;
      return await file.length();
    } catch (_) {
      return -1;
    }
  }

  Future<int> getFolderSize(String rootPath, String dirPath) =>
      _repo.folderSize(_resolve(rootPath, dirPath));

  /// [getFolderSize] as a job that can be abandoned: the walk stops when it is
  /// cancelled instead of reading the rest of the tree for nobody. See
  /// [DecoyLocalRepository.folderSizeJob].
  ListingJob<int> getFolderSizeJob(String rootPath, String dirPath) =>
      _repo.folderSizeJob(_resolve(rootPath, dirPath));

  Future<Uint8List?> readFileChunk(
    String rootPath,
    String fileName,
    int offset,
    int length,
  ) async {
    RandomAccessFile? raf;
    try {
      raf = await File(_resolve(rootPath, fileName)).open(mode: FileMode.read);
      await raf.setPosition(offset);
      return await raf.read(length);
    } catch (_) {
      return null;
    } finally {
      await raf?.close();
    }
  }

  /// Writes [data] at [offset]. `offset == 0` (re)creates/truncates the
  /// file -- matching the semantics [VaultFileIoApi.writeWholeFile]'s
  /// chunk loop and [VaultFileIoApi.createEmptyFile] already rely on for
  /// every other backend -- any later offset opens without truncating and
  /// explicitly seeks, so out-of-order or sparse writes still land
  /// correctly rather than merely appending.
  Future<bool> writeFileChunk(
    String rootPath,
    String fileName,
    int offset,
    Uint8List data,
  ) async {
    RandomAccessFile? raf;
    try {
      final file = File(_resolve(rootPath, fileName));
      await file.parent.create(recursive: true);
      raf = await file.open(
        mode: offset == 0 ? FileMode.write : FileMode.append,
      );
      await raf.setPosition(offset);
      await raf.writeFrom(data);
      await raf.flush();
       if (offset == 0) {
        DecoyLocalRepository.invalidatePathAndParent(file.path);
      }      return true;
    } catch (_) {
      return false;
    } finally {
      await raf?.close();
    }
  }

  Future<bool> createDirectory(String rootPath, String dirPath) async {
    try {
      final path = _resolve(rootPath, dirPath);
      if (await FileSystemEntity.type(path) != FileSystemEntityType.notFound) {
        return false;
      }
        await Directory(path).create(recursive: false);
      DecoyLocalRepository.invalidatePathAndParent(path);      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> renameFile(
    String rootPath,
    String oldPath,
    String newPath,
  ) async {
    try {
      final from = _resolve(rootPath, oldPath);
      final to = _resolve(rootPath, newPath);
      if (await FileSystemEntity.type(to) != FileSystemEntityType.notFound) {
        return false;
      }
      final isDir = await FileSystemEntity.isDirectory(from);
      if (isDir) {
        await Directory(from).rename(to);
      } else {
        await File(from).rename(to);
      }
      DecoyLocalRepository.invalidatePathAndParent(from);
      DecoyLocalRepository.invalidatePathAndParent(to);      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteFile(String rootPath, String fileName) async {
    try {
      await _repo.delete(_resolve(rootPath, fileName));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setLastModifiedTime(
    String rootPath,
    String fileName,
    int epochSeconds,
  ) async {
    try {
      await setLocalPathLastModified(
        _resolve(rootPath, fileName),
        DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
