import 'package:flutter_test/flutter_test.dart';

// ---------------------------------------------------------------------------
// WARNING: the groups below test INLINE COPIES / a PROTOTYPE, not lib/ itself.
//
// resolveDestPath and isSelfDescendantMove were written as pure stand-ins for paste
// logic that used to live in a widget. Production never adopted them: conflicts are
// resolved in FileOperationService (ConflictPlan + makeUniqueName) and descendants are
// checked in FileOperationService._isInsideEntry. These tests therefore pass or fail
// independently of the real behaviour. Extract the real logic into pure functions, test
// those, and delete this file.
//
// Removed from this file: a copy of CrossContainerClipboard in an old singleton design.
// Production's CrossContainerClipboard is now a Riverpod notifier
// (lib/data/services/cross_container_clipboard.dart); test/data/services/
// cross_container_clipboard_test.dart covers only removeDeletedPaths. setArchiveCreate,
// setArchiveExtract, isFromVolume and isPartialExtract are not tested anywhere.
//
// makeUniqueName is tested for real in test/data/services/
// file_operation_service_make_unique_name_test.dart; the local copy below exists only
// because the resolveDestPath copy calls it.
// ---------------------------------------------------------------------------

// ── makeUniqueName (from file_browser_screen.dart) ───────────────────────────

String makeUniqueName(String fileName, Set<String> existingNames) {
  if (!existingNames.contains(fileName.toLowerCase())) return fileName;
  final dotIdx = fileName.lastIndexOf('.');
  final name   = dotIdx != -1 ? fileName.substring(0, dotIdx) : fileName;
  final ext    = dotIdx != -1 ? fileName.substring(dotIdx) : '';
  for (int i = 1; i < 9999; i++) {
    final candidate = '$name ($i)$ext';
    if (!existingNames.contains(candidate.toLowerCase())) return candidate;
  }
  return '$fileName-${DateTime.now().millisecondsSinceEpoch}';
}

// ── _ConflictResolution (from file_browser_screen.dart) ──────────────────────

enum ConflictResolution { skip, overwrite, keepBoth }

// ---------------------------------------------------------------------------
// Pure helper that encodes the paste conflict logic tested below.
//
// The real implementation lives in _FileBrowserScreenState._paste(), which
// is tightly coupled to async widget state and cannot be unit-tested directly.
// This pure function extracts the decision-making kernel so it *can* be tested.
//
// Once the codebase is structured as a library, this should be the actual
// implementation; the widget calls it rather than inlining the logic.
// ---------------------------------------------------------------------------

/// Returns the final destination path for a paste operation given:
///   [srcPath]         — the source FAT path
///   [destDir]         — the current destination directory path (may be empty)
///   [existingNames]   — lower-cased names already present in [destDir]
///   [resolution]      — how to handle a conflict if one is detected
///
/// Returns null when [resolution] is [ConflictResolution.skip] and a conflict
/// exists (caller should skip this item).
String? resolveDestPath({
  required String srcPath,
  required String destDir,
  required Set<String> existingNames,
  required ConflictResolution resolution,
}) {
  final fileName = srcPath.split('/').last;
  final baseDest = destDir.isEmpty ? fileName : '$destDir/$fileName';

  final hasConflict = existingNames.contains(fileName.toLowerCase());
  if (!hasConflict) return baseDest;

  switch (resolution) {
    case ConflictResolution.skip:
      return null;
    case ConflictResolution.overwrite:
      return baseDest;
    case ConflictResolution.keepBoth:
      final uniqueName = makeUniqueName(fileName, existingNames);
      return destDir.isEmpty ? uniqueName : '$destDir/$uniqueName';
  }
}

/// Returns true when a same-container move would make a path a descendant of
/// itself (e.g. moving /a/b into /a/b/sub).  Mirrors the guard in _paste().
bool isSelfDescendantMove({
  required String srcPath,
  required String destPath,
  required bool isDir,
}) {
  if (srcPath == destPath) return true;
  if (isDir && destPath.startsWith('$srcPath/')) return true;
  return false;
}

// ===========================================================================
// Tests
// ===========================================================================

void main() {
  // ── resolveDestPath ───────────────────────────────────────────────────────

  group('[inline copy] resolveDestPath — no conflict', () {
    test('returns dest path when no conflict', () {
      expect(
        resolveDestPath(
          srcPath: 'photos/IMG_001.jpg',
          destDir: 'backup',
          existingNames: {'other.jpg'},
          resolution: ConflictResolution.skip,
        ),
        'backup/IMG_001.jpg',
      );
    });

    test('works with empty destDir (root paste)', () {
      expect(
        resolveDestPath(
          srcPath: 'report.pdf',
          destDir: '',
          existingNames: {},
          resolution: ConflictResolution.overwrite,
        ),
        'report.pdf',
      );
    });
  });

  group('[inline copy] resolveDestPath — skip resolution', () {
    test('returns null when conflict and skip', () {
      expect(
        resolveDestPath(
          srcPath: 'docs/report.pdf',
          destDir: 'archive',
          existingNames: {'report.pdf'},
          resolution: ConflictResolution.skip,
        ),
        isNull,
      );
    });

    test('returns path when no conflict even with skip resolution', () {
      expect(
        resolveDestPath(
          srcPath: 'docs/new.pdf',
          destDir: 'archive',
          existingNames: {'other.pdf'},
          resolution: ConflictResolution.skip,
        ),
        'archive/new.pdf',
      );
    });
  });

  group('[inline copy] resolveDestPath — overwrite resolution', () {
    test('returns the original dest path (overwrite in place)', () {
      expect(
        resolveDestPath(
          srcPath: 'data/file.txt',
          destDir: 'backup',
          existingNames: {'file.txt'},
          resolution: ConflictResolution.overwrite,
        ),
        'backup/file.txt',
      );
    });
  });

  group('[inline copy] resolveDestPath — keepBoth resolution', () {
    test('appends (1) on first conflict', () {
      expect(
        resolveDestPath(
          srcPath: 'docs/report.pdf',
          destDir: 'archive',
          existingNames: {'report.pdf'},
          resolution: ConflictResolution.keepBoth,
        ),
        'archive/report (1).pdf',
      );
    });

    test('increments until unique', () {
      expect(
        resolveDestPath(
          srcPath: 'docs/report.pdf',
          destDir: 'archive',
          existingNames: {'report.pdf', 'report (1).pdf', 'report (2).pdf'},
          resolution: ConflictResolution.keepBoth,
        ),
        'archive/report (3).pdf',
      );
    });

    test('works with empty destDir (root paste)', () {
      expect(
        resolveDestPath(
          srcPath: 'photo.jpg',
          destDir: '',
          existingNames: {'photo.jpg'},
          resolution: ConflictResolution.keepBoth,
        ),
        'photo (1).jpg',
      );
    });

    test('conflict detection is case-insensitive', () {
      expect(
        resolveDestPath(
          srcPath: 'Report.PDF',
          destDir: 'out',
          existingNames: {'report.pdf'},
          resolution: ConflictResolution.keepBoth,
        ),
        'out/Report (1).PDF',
      );
    });
  });

  // ── isSelfDescendantMove ──────────────────────────────────────────────────

  group('[inline copy] isSelfDescendantMove', () {
    test('same path is a self-move', () {
      expect(
        isSelfDescendantMove(
            srcPath: 'docs', destPath: 'docs', isDir: true),
        isTrue,
      );
    });

    test('moving directory into itself is a descendant move', () {
      expect(
        isSelfDescendantMove(
            srcPath: 'docs', destPath: 'docs/sub', isDir: true),
        isTrue,
      );
    });

    test('moving file into a subdirectory of itself is not blocked', () {
      // Files can't contain directories, so this is a valid move.
      expect(
        isSelfDescendantMove(
            srcPath: 'docs/file.txt',
            destPath: 'docs/file.txt/sub', // nonsensical but tested for safety
            isDir: false),
        isFalse,
      );
    });

    test('moving to a sibling directory is valid', () {
      expect(
        isSelfDescendantMove(
            srcPath: 'docs', destPath: 'archive/docs', isDir: true),
        isFalse,
      );
    });

    test('path prefix match requires slash separator', () {
      // "docs2" should NOT be considered a descendant of "docs"
      expect(
        isSelfDescendantMove(
            srcPath: 'docs', destPath: 'docs2', isDir: true),
        isFalse,
      );
    });

    test('file moving to different path is valid', () {
      expect(
        isSelfDescendantMove(
            srcPath: 'images/photo.jpg',
            destPath: 'backup/photo.jpg',
            isDir: false),
        isFalse,
      );
    });
  });
}