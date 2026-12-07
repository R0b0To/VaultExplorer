import 'dart:io';
import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/ve_log.dart';

/// Best-effort secure deletion for plaintext staging files that a native
/// crypto/vault engine required to be real files on host disk.
class SecureTempFile {
  SecureTempFile._();

  static const _wipeChunkSize = 4 * 1024 * 1024; // 4 MB
  static const _tag = 'SecureTempFile';

  /// Zero-fills [file] in place, then deletes it. Returns true when no plaintext is left under the path: the
  /// file was already gone, or it was overwritten and removed. Returns false when the overwrite did not
  /// complete or the file could not be removed. A plain delete is still attempted then, but the old content
  /// may be recoverable, so a caller that promised a secure delete has to say so.
  static Future<bool> wipeAndDelete(File file) async {
    try {
      if (!await file.exists()) return true;
      final length = await file.length();
      if (length > 0) {
        // FileMode.write truncates to zero first, which frees the old blocks instead of overwriting them.
        // FileMode.append keeps the file as it is and starts at the end, so rewind and write over the content.
        final raf = await file.open(mode: FileMode.append);
        try {
          await raf.setPosition(0);
          final zeros = Uint8List(_wipeChunkSize);
          var remaining = length;
          while (remaining > 0) {
            final n = remaining > _wipeChunkSize ? _wipeChunkSize : remaining;
            await raf.writeFrom(zeros, 0, n);
            remaining -= n;
          }
          await raf.flush();
          if (await raf.length() != length) {
            // The zeros went to the end of the file instead of over its content.
            throw const FileSystemException('Overwrite changed the file length');
          }
        } finally {
          await raf.close();
        }
      }
      await file.delete();
      return true;
    } catch (e) {
      // Best-effort: if the zero-fill pass failed partway through (disk
      // full, permission race, etc.) still try a plain delete so we
      // don't leave the directory entry behind. Logged because a failed
      // wipe means plaintext may still be recoverable on disk even after
      // the fallback delete succeeds.
      VeLog.w(
        _tag,
        'wipeAndDelete: zero-fill pass failed for ${VeLog.censorUri(file.path)}, '
        'falling back to plain delete',
        e,
      );
      try {
        if (await file.exists()) await file.delete();
      } catch (e2) {
        VeLog.e(
          _tag,
          'wipeAndDelete: fallback delete also failed for ${VeLog.censorUri(file.path)} '
          '-- plaintext temp file may remain on disk',
          e2,
        );
      }
      return false;
    }
  }

  /// Recursively [wipeAndDelete]s every regular file under [dir], then
  /// removes the (now-empty) directory tree. Use for whole-directory
  /// staging areas, e.g. a `Directory.systemTemp.createTemp(...)` used as
  /// a scratch dir for a single crypto operation.
  ///
  /// Returns true when no plaintext is left under [dir]: it was already gone, or every file in it was
  /// overwritten and the tree was removed. Returns false when any file could not be overwritten or the
  /// tree could not be removed; a plain recursive delete is still attempted then.
  static Future<bool> wipeAndDeleteDir(Directory dir) async {
    try {
      if (!await dir.exists()) return true;
      // List everything before touching anything, so the wipe does not depend on how a live directory
      // listing behaves while its entries are being deleted. A file the listing missed would otherwise be
      // removed by the recursive delete below without ever having been overwritten.
      final files = <File>[];
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) files.add(entity);
      }
      var allWiped = true;
      for (final file in files) {
        if (!await wipeAndDelete(file)) allWiped = false;
      }
      await dir.delete(recursive: true);
      return allWiped;
    } catch (e) {
      VeLog.w(
        _tag,
        'wipeAndDeleteDir: recursive wipe failed for ${VeLog.censorUri(dir.path)}, '
        'falling back to plain recursive delete',
        e,
      );
      try {
        if (await dir.exists()) await dir.delete(recursive: true);
      } catch (e2) {
        VeLog.e(
          _tag,
          'wipeAndDeleteDir: fallback delete also failed for ${VeLog.censorUri(dir.path)} '
          '-- plaintext temp files may remain on disk',
          e2,
        );
      }
      return false;
    }
  }
}
