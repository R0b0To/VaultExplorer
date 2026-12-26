part of '../file_operation_service.dart';

/// Transfers within device storage, and telling when two paths are one entry.
extension _LocalTransfer on FileOperationService {
  Future<void> _runLocal(
    FileOperation op,
    MountedContainer source,
    MountedContainer dest,
    ConflictPlan conflictPlan,
  ) async {
    final runnerT0 = PerfTrace.begin();
    PerfTrace.count('transfer.backend.local');
    PerfTrace.count('transfer.items', op.items.length);
    _rawLocalOps.add(op.id);
    var firstWritePending = true;
    void markFirstWrite() {
      if (!firstWritePending) return;
      firstWritePending = false;
      PerfTrace.end('transfer.time_to_first_write', runnerT0, slowMs: 500);
    }

    await _runTransferSession(op, source, dest, nativeIo: false, () async {
      op.mutate.setActivity(op.l10n.fileOpResolvingConflicts);
      final destListT0 = PerfTrace.begin();
      final destDirAbs = _resolveLocal(dest.uri, op.destDirPath);
      final destDir = Directory(destDirAbs);
      final existingEntities = await destDir.exists()
          ? await destDir.list(followLinks: false).toList()
          : const <FileSystemEntity>[];
      PerfTrace.end('transfer.local_dest_list', destListT0, slowMs: 250);
      final existingNames = <String>{};
      final existingDirs = <String>{};
      for (final entity in existingEntities) {
        final name = p.basename(entity.path).toLowerCase();
        existingNames.add(name);
        if (entity is Directory) existingDirs.add(name);
      }

      // Destination paths are relative to the destination root, like every
      // path in the manifest; absolute ones are only used for comparisons.
      String relative(String name) =>
          op.destDirPath.isEmpty ? name : '${op.destDirPath}/$name';

      final resolved = <_ResolvedItem>[];
      for (final item in op.items) {
        final fileName = item.name;
        final srcAbs = _resolveLocal(source.uri, item.path);
        String destName = fileName;
        String destAbs = p.join(destDirAbs, fileName);
        // See the matching comment in _run: same-path is only a no-op for
        // a *cut*. A same-path *copy* still needs the normal conflict
        // handling below (and its own care in the overwrite case).
        final isSelfPath = srcAbs == destAbs;

        _ResolvedItem skipped() => (
          item: item,
          destPath: relative(destName),
          skip: true,
          mergeOverwrite: false,
          overwrite: false,
          destIsDir: false,
        );

        if (op.isCut && isSelfPath) {
          resolved.add(skipped());
          continue;
        }
        if (item.isDir && p.isWithin(srcAbs, destAbs)) {
          resolved.add(skipped());
          continue;
        }

        var overwrite = false;
        var destIsDir = false;
        if (existingNames.contains(fileName.toLowerCase())) {
          final resolution =
              conflictPlan[fileName.toLowerCase()] ??
              ConflictResolution.keepBoth;
          switch (resolution) {
            case ConflictResolution.skip:
              resolved.add(skipped());
              continue;
            case ConflictResolution.overwrite:
              if (isSelfPath) {
                // Same self-overwrite hazard as _run: the destination is
                // the source file itself here, so deleting it before the
                // copy step would destroy the only copy before it's
                // ever read. No-op instead.
                resolved.add(skipped());
                continue;
              }
              overwrite = true;
              destIsDir = existingDirs.contains(fileName.toLowerCase());
            case ConflictResolution.keepBoth:
              final unique = FileOperationService.makeUniqueName(fileName, existingNames);
              existingNames.add(unique.toLowerCase());
              destName = unique;
              destAbs = p.join(destDirAbs, unique);
          }
        }
        resolved.add((
          item: item,
          destPath: relative(destName),
          skip: false,
          mergeOverwrite: false,
          overwrite: overwrite,
          destIsDir: destIsDir,
        ));
      }

      for (int i = 0; i < resolved.length; i++) {
        op.mutate.setResolvedDestName(i, resolved[i].destPath.split('/').last);
      }
      _notify();
      if (op.cancelRequested) throw const _CancelledException();

      // Verify source existence before modifying destination!
      final sourceExists = <bool>[];
      for (final r in resolved) {
        if (r.skip) {
          sourceExists.add(false);
          continue;
        }
        final srcAbs = _resolveLocal(source.uri, r.item.path);
        sourceExists.add(
          r.item.isDir
              ? await Directory(srcAbs).exists()
              : await File(srcAbs).exists(),
        );
      }

      final built = _buildManifest(
        op,
        source,
        dest,
        resolved,
        sourceExists,
        const {},
        local: true,
      );
      await _transferManifest(
        op,
        source,
        dest,
        built.manifest,
        markFirstWrite: markFirstWrite,
        overwriteFirst: built.overwriteFirst,
      );
    });
  }

  String _resolveLocal(String rootPath, String relativePath) =>
      relativePath.isEmpty ? rootPath : p.join(rootPath, relativePath);

  Future<String?> _physicalRoot(MountedContainer c) async {
    if (!c.isLocalStorage) return null;
    if (_physicalRootCache.containsKey(c.uri)) return _physicalRootCache[c.uri];
    final root = await _fileIoApi.getRealPath(c);
    _physicalRootCache[c.uri] = root;
    return root;
  }

  Future<String?> _physicalPath(MountedContainer c, String relPath) async {
    final root = await _physicalRoot(c);
    if (root == null) return null;
    final rel = relPath
        .replaceAll('\\', '/')
        .split('/')
        .where((s) => s.isNotEmpty);
    return rel.isEmpty ? root : p.joinAll([root, ...rel]);
  }

  /// SAF rename only changes an entry's leaf name. Moving it between folders
  /// needs DocumentsContract.moveDocument, with copy-and-delete as fallback.
  bool _requiresSafMove(
    MountedContainer src,
    String srcPath,
    MountedContainer dest,
    String destPath,
  ) {
    if (!src.isSafStorage || !dest.isSafStorage || src.uri != dest.uri) {
      return false;
    }
    String parentOf(String path) {
      final parent = p.posix.dirname(path);
      return parent == '.' ? '' : parent;
    }

    return parentOf(srcPath) != parentOf(destPath);
  }

  /// True when ([a], [aPath]) and ([b], [bPath]) are the same entry.
  Future<bool> _isSameEntry(
    MountedContainer a,
    String aPath,
    MountedContainer b,
    String bPath,
  ) async {
    final pa = await _physicalPath(a, aPath);
    final pb = await _physicalPath(b, bPath);
    // Real paths, when both sides have one, are authoritative.
    if (pa != null && pb != null) return p.equals(pa, pb);
    // Otherwise the container-level identity: same vault slot, or the same
    // tree URI of a provider that has no real path (e.g. a cloud drive added
    // twice). The same Dart-side rule the check used before.
    if (a.volId == b.volId && aPath == bPath) return true;
    if (a.isSafStorage && b.isSafStorage && a.uri == b.uri) {
      String clean(String s) =>
          p.posix.normalize(s).replaceAll(RegExp(r'^/+|/+$'), '');
      return clean(aPath) == clean(bPath);
    }
    return false;
  }

  /// True when ([b], [bPath]) lies strictly inside the folder ([a], [aPath]).
  Future<bool> _isInsideEntry(
    MountedContainer a,
    String aPath,
    MountedContainer b,
    String bPath,
  ) async {
    final pa = await _physicalPath(a, aPath);
    final pb = await _physicalPath(b, bPath);
    if (pa != null && pb != null) return p.isWithin(pa, pb);
    return a.volId == b.volId && bPath.startsWith('$aPath/');
  }

  Future<void> _deleteLocalRecursive(String path) async {
    final type = await FileSystemEntity.type(path);
    if (type == FileSystemEntityType.directory) {
      await Directory(path).delete(recursive: true);
    } else if (type != FileSystemEntityType.notFound) {
      await File(path).delete();
    }
  }
}
