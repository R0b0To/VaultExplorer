import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/utils/secure_temp_file.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';

/// Scratch folders for the encrypt/decrypt tool, which hands the engine plaintext as real files.
///
/// The tool wipes its folder when it finishes. A process that is killed first leaves it behind, so each launch
/// calls [sweepStale]. A folder is left alone while its owner is alive: the name carries the owner's pid (every
/// engine in one process shares it, and a file lock would not keep those apart), and the owner holds a lock that
/// another process can see (desktop allows several instances).
class CryptoScratch {
  CryptoScratch._(this.directory, this._root, this._lock);

  static const prefix = 'vx_crypto_';
  static const _lockName = 'owner.lock';
  static const _tag = 'CryptoScratch';

  /// Where the caller's files go. Holds nothing but what the caller puts there.
  final Directory directory;
  final Directory _root;
  final RandomAccessFile _lock;

  static Future<CryptoScratch> create({Directory? base}) async {
    final root = await (base ?? Directory.systemTemp).createTemp('$prefix${pid}_');
    final lock = await File(p.join(root.path, _lockName)).open(mode: FileMode.write);
    await lock.lock(FileLock.exclusive);
    final data = await Directory(p.join(root.path, 'data')).create();
    return CryptoScratch._(data, root, lock);
  }

  /// Wipes everything in the folder and removes it.
  Future<void> dispose() async {
    // The plaintext goes while the lock is still held. The lock file has to be closed before Windows lets it go.
    await SecureTempFile.wipeAndDeleteDir(directory);
    try {
      await _lock.close();
    } on FileSystemException catch (e) {
      VeLog.w(_tag, 'Could not close a scratch lock file', e);
    }
    await SecureTempFile.wipeAndDeleteDir(_root);
  }

  /// Wipes folders left by a process that ended mid-operation. Returns how many were removed.
  static Future<int> sweepStale({Directory? base}) async {
    var removed = 0;
    try {
      final entries = await (base ?? Directory.systemTemp).list(followLinks: false).toList();
      for (final dir in entries.whereType<Directory>()) {
        final name = p.basename(dir.path);
        if (!name.startsWith(prefix) || name.startsWith('$prefix${pid}_')) continue;
        try {
          // A folder with no files yet may be one another instance is creating right now.
          if (!await _holdsFiles(dir) || await _isLocked(dir)) continue;
          if (await SecureTempFile.wipeAndDeleteDir(dir)) removed++;
        } on FileSystemException catch (e) {
          // Another user's folder in a shared temp directory, for one.
          VeLog.w(_tag, 'Could not sweep a scratch folder', e);
        }
      }
    } on FileSystemException catch (e) {
      VeLog.w(_tag, 'Could not list the temp directory', e);
    }
    return removed;
  }

  static Future<bool> _holdsFiles(Directory dir) => dir
      .list(recursive: true, followLinks: false)
      .any((e) => e is File && p.basename(e.path) != _lockName);

  static Future<bool> _isLocked(Directory dir) async {
    final file = File(p.join(dir.path, _lockName));
    // Folders written by earlier versions have no lock file.
    if (!await file.exists()) return false;
    RandomAccessFile? handle;
    try {
      handle = await file.open(mode: FileMode.append);
      await handle.lock(FileLock.exclusive);
      await handle.unlock();
      return false;
    } on FileSystemException {
      return true;
    } finally {
      await handle?.close();
    }
  }
}
