import 'package:path/path.dart' as p;

/// File-name suffixes the engine uses for its own in-progress writes.
const String kSyncTempSuffix = '.vexp_tmp';
const String kSyncBackupSuffix = '.vexp_old';

/// The vault folder that holds `sync_config.json` / `sync_ledger.json`.
/// Never synced, whatever the rule's ignore patterns say.
const String kVaultMetaDir = '.vaultexplorer';

/// Paths that must never be synchronized, even if a rule's editable ignore
/// list is cleared. These cover operating-system trees and metadata commonly
/// found under a whole-device storage root. Folder-vault ciphertext is also
/// detected from its format markers while scanning.
const List<String> kSyncProtectedPatterns = [
  'Android',
  '.nomedia',
  '.thumbnails',
  'LOST.DIR',
  'System Volume Information',
  '\$RECYCLE.BIN',
  '.Trash-*',
  '.fseventsd',
  '@eaDir',
];

/// Decides which relative paths a rule skips.
///
/// Patterns are simple globs (`*` = any run of characters except `/`,
/// `?` = one character except `/`), matched case-insensitively:
///
/// * A pattern **without** `/` (`*.tmp`, `.*`) is tested against every
///   path segment, so ignoring `.git` also ignores everything beneath it.
/// * A pattern **with** `/` (`cache/*.bin`) is anchored at the sync root
///   and also covers everything beneath a matching folder.
///
/// A rule may also carry an **include** list written in the same syntax.
/// When it is non-empty only paths matching one of its patterns are kept;
/// the skip patterns (and the always-protected paths) still win over it.
/// Because a folder's own name says nothing about the files inside it,
/// include patterns are only ever applied to *files* ([skipsFile]); folders
/// are decided by the skip rules alone ([isIgnored]).
class SyncIgnoreMatcher {
  final List<RegExp> _segmentGlobs;
  final List<RegExp> _pathGlobs;
  final List<RegExp> _includeSegmentGlobs;
  final List<RegExp> _includePathGlobs;
  final Set<String> _protectedPaths;

  SyncIgnoreMatcher._(
    this._segmentGlobs,
    this._pathGlobs,
    this._includeSegmentGlobs,
    this._includePathGlobs,
    this._protectedPaths,
  );

  factory SyncIgnoreMatcher(
    Iterable<String> userPatterns, {
    Iterable<String> protectedPaths = const [],
    Iterable<String> includePatterns = const [],
  }) {
    final skip = _compile([
      '*$kSyncTempSuffix',
      '*$kSyncBackupSuffix',
      kVaultMetaDir,
      ...kSyncProtectedPatterns,
      ...userPatterns,
    ]);
    final include = _compile(includePatterns);
    return SyncIgnoreMatcher._(
      skip.segment,
      skip.path,
      include.segment,
      include.path,
      protectedPaths
          .map(
            (path) =>
                p.posix.normalize(path.replaceAll('\\', '/')).toLowerCase(),
          )
          .where((path) => path.isNotEmpty && path != '.')
          .toSet(),
    );
  }

  /// Returns the vault's own ciphertext path relative to a selected local
  /// sync root, when both sides have raw filesystem paths.
  static String? vaultCiphertextPathRelativeToTarget({
    required String vaultUri,
    required String targetUri,
    required String targetSubPath,
  }) {
    try {
      final vault = Uri.parse(vaultUri);
      final vaultPath = vault.scheme == 'file' ? vault.toFilePath() : vaultUri;
      if (!p.isAbsolute(vaultPath) || !p.isAbsolute(targetUri)) return null;
      final root = p.normalize(p.join(targetUri, targetSubPath));
      final candidate = p.normalize(vaultPath);
      if (candidate == root || !p.isWithin(root, candidate)) return null;
      return p.relative(candidate, from: root).replaceAll('\\', '/');
    } catch (_) {
      return null;
    }
  }

  static ({List<RegExp> segment, List<RegExp> path}) _compile(
    Iterable<String> patterns,
  ) {
    final segment = <RegExp>[];
    final path = <RegExp>[];
    for (final raw in patterns) {
      final pattern = raw.trim();
      if (pattern.isEmpty) continue;
      if (pattern.contains('/')) {
        final anchored = pattern.startsWith('/')
            ? pattern.substring(1)
            : pattern;
        path.add(
          RegExp('^${_globBody(anchored)}(?:/.*)?\$', caseSensitive: false),
        );
      } else {
        segment.add(RegExp('^${_globBody(pattern)}\$', caseSensitive: false));
      }
    }
    return (segment: segment, path: path);
  }

  static bool _anyMatch(
    String relPath,
    List<RegExp> segmentGlobs,
    List<RegExp> pathGlobs,
  ) {
    if (segmentGlobs.isNotEmpty) {
      for (final segment in relPath.split('/')) {
        for (final glob in segmentGlobs) {
          if (glob.hasMatch(segment)) return true;
        }
      }
    }
    for (final glob in pathGlobs) {
      if (glob.hasMatch(relPath)) return true;
    }
    return false;
  }

  static String _globBody(String glob) {
    final out = StringBuffer();
    for (final rune in glob.runes) {
      final ch = String.fromCharCode(rune);
      switch (ch) {
        case '*':
          out.write('[^/]*');
        case '?':
          out.write('[^/]');
        default:
          out.write(RegExp.escape(ch));
      }
    }
    return out.toString();
  }

  /// True if [relPath] (relative to the sync root, `/`-separated) is skipped.
  bool isIgnored(String relPath) {
    if (relPath.isEmpty) return false;
    final normalized = p.posix
        .normalize(relPath.replaceAll('\\', '/'))
        .toLowerCase();
    if (_protectedPaths.any(
      (protected) =>
          normalized == protected || normalized.startsWith('$protected/'),
    )) {
      return true;
    }
    return _anyMatch(relPath, _segmentGlobs, _pathGlobs);
  }

  /// True when the rule only syncs paths that match its include list.
  bool get hasIncludeFilter =>
      _includeSegmentGlobs.isNotEmpty || _includePathGlobs.isNotEmpty;

  /// True if [relPath] passes the include list (always true without one).
  /// Says nothing about the skip patterns -- see [isIgnored].
  bool isIncluded(String relPath) =>
      !hasIncludeFilter ||
      _anyMatch(relPath, _includeSegmentGlobs, _includePathGlobs);

  /// True if the *file* at [relPath] must be left out of a sync: skipped by
  /// a skip pattern, or not matched by the include list.
  bool skipsFile(String relPath) => isIgnored(relPath) || !isIncluded(relPath);
}

/// True for the engine's own leftovers (`x.vexp_tmp`, `x.vexp_old`).
bool isSyncArtifact(String relPath) =>
    relPath.endsWith(kSyncTempSuffix) || relPath.endsWith(kSyncBackupSuffix);
