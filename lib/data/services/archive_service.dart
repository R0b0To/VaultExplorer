import 'package:vaultexplorer/core/filesystem/case_collision.dart';
import 'package:vaultexplorer/core/filesystem/file_size.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'package:vaultexplorer/core/api/vault_archive_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/archive_models.dart';

/// Stateless service for opening, listing, extracting, and creating archive files
/// backed by native C++ libarchive engine.
class ArchiveService {
  ArchiveService._();

  static const int _maxEntryBytesInMemory = 4 * 1024 * 1024;

  static VaultArchiveApi? _archiveApi;
  static VaultFileIoApi? _fileIoApi;

  static void configure(
    VaultFileIoApi fileIoApi, [
    VaultArchiveApi? archiveApi,
  ]) {
    _fileIoApi = fileIoApi;
    if (archiveApi != null) {
      _archiveApi = archiveApi;
    }
  }

  static void configureWithArchiveApi({
    required VaultArchiveApi archiveApi,
    required VaultFileIoApi fileIoApi,
  }) {
    _archiveApi = archiveApi;
    _fileIoApi = fileIoApi;
  }

  static VaultArchiveApi get _archive =>
      _archiveApi ??
      (throw StateError(
        'ArchiveService must be configured with VaultArchiveApi during app startup.',
      ));

  static VaultFileIoApi get _fileIo =>
      _fileIoApi ??
      (throw StateError(
        'ArchiveService must be configured with VaultFileIoApi during app startup.',
      ));

  static const allArchiveExtensions = {
    'zip',
    '7z',
    'rar',
    'tar',
    'gz',
    'bz2',
    'xz',
    'zst',
    'zstd',
    'lzma',
  };

  static bool isSupported(String ext) =>
      allArchiveExtensions.contains(ext.toLowerCase());

  // ── Split archives ──────────────────────────────────────────────────────

  static final RegExp _numberedPartName = RegExp(
    r'^.+\.(7z|zip)\.\d{3,}$',
    caseSensitive: false,
  );
  static final RegExp _spannedPartName = RegExp(
    r'^.+\.z\d{2,}$',
    caseSensitive: false,
  );

  /// True for a file named like one part of a split archive:
  /// `name.7z.001`, `name.zip.001` or `name.z01` (the last ZIP part is a plain
  /// `name.zip`; the native engine finds the other parts from it).
  static bool isSplitArchivePart(String fileName) =>
      _numberedPartName.hasMatch(fileName) ||
      _spannedPartName.hasMatch(fileName);

  /// The extension to route a file by, when it is a split archive part
  /// (`'7z'` / `'zip'`), else null. A part's real extension (`001`, `z01`) is
  /// not an archive extension on its own; `001` in particular is also what
  /// the file splitter writes for arbitrary files.
  static String? splitPartExtension(String fileName) {
    if (!isSplitArchivePart(fileName)) return null;
    return fileName.toLowerCase().contains('.7z.') ? '7z' : 'zip';
  }

  /// The first existing name that would collide with the parts of a split
  /// archive called [archiveName] ("name.zip" -> name.z01, name.z02, ...;
  /// "name.7z" -> name.7z.001, ...), or null. Parts are never overwritten.
  static String? existingSplitPartName(
    String archiveName,
    ArchiveFormatType format,
    Iterable<String> existingNames,
  ) {
    final lower = archiveName.toLowerCase();
    final String pattern;
    if (format == ArchiveFormatType.zip) {
      final stem = lower.endsWith('.zip')
          ? lower.substring(0, lower.length - 4)
          : lower;
      pattern = '^${RegExp.escape(stem)}\\.z\\d{2,}\$';
    } else {
      pattern = '^${RegExp.escape(lower)}\\.\\d{3,}\$';
    }
    final re = RegExp(pattern);
    for (final name in existingNames) {
      if (re.hasMatch(name.toLowerCase())) return name;
    }
    return null;
  }

  static bool isUnsupported(String ext) => false;

  static bool isArchive(String ext) =>
      allArchiveExtensions.contains(ext.toLowerCase());

  /// Extensions that are really ZIP containers under a different name.
  ///
  /// The native engine sniffs the format from the bytes (libarchive's
  /// `archive_read_support_format_all`), so these already scan, list and
  /// extract correctly -- they just must not be *auto-routed* to the archive
  /// browser on tap the way [isArchive] extensions are, because tapping one
  /// means something else first (an `.apk` is installed).
  ///
  /// Deliberately kept out of [allArchiveExtensions]: [isArchive] is also
  /// what `isUnsupportedArchiveCarrierName` uses to reject a file as a
  /// composite-container carrier, and an APK is a perfectly valid carrier.
  static const zipLikePackageExtensions = {'apk'};

  static bool isZipLikePackage(String ext) =>
      zipLikePackageExtensions.contains(ext.toLowerCase());

  /// Formats the app can create and the native engine reads (libarchive
  /// detects them from their bytes) that are opened on tap like any archive,
  /// but are deliberately kept out of [allArchiveExtensions] for the same
  /// reason as the APK: [isArchive] also decides which files are rejected as
  /// composite-container carriers, and ISO images are valid carriers.
  static const isoCpioExtensions = {'iso', 'cpio'};

  static bool isIsoOrCpio(String ext) =>
      isoCpioExtensions.contains(ext.toLowerCase());

  /// True when tapping a file with this extension should open the archive
  /// browser: every [isArchive] extension plus ISO and cpio. (Not `.apk`: a
  /// tap installs it; see [zipLikePackageExtensions].)
  static bool opensOnTap(String ext) => isArchive(ext) || isIsoOrCpio(ext);

  /// True when the file can be opened in the archive browser and extracted,
  /// whether or not a tap does that by default: everything that [opensOnTap]
  /// plus the [zipLikePackageExtensions].
  static bool isOpenableAsArchive(String ext) =>
      opensOnTap(ext) || isZipLikePackage(ext);

  static Future<ArchiveContext> open({
    required MountedContainer container,
    required String archivePathInContainer,
    required int pathStackEntryIndex,
    String? passphrase,
  }) async {
    final result = await _archive.scanVaultArchive(
      filePath: container.uri,
      vaultPath: archivePathInContainer,
      passphrase: passphrase,
    );

    if (result.status != ArchiveOpenStatus.ok &&
        result.status != ArchiveOpenStatus.passphraseRequired &&
        result.status != ArchiveOpenStatus.wrongPassphrase) {
      throw Exception(
        result.errorMessage.isNotEmpty
            ? result.errorMessage
            : 'Failed to scan archive',
      );
    }

    return ArchiveContext.fromScanResult(
      archivePathInContainer: archivePathInContainer,
      indexResult: result,
      pathStackEntryIndex: pathStackEntryIndex,
      api: _archive,
      vaultFilePath: container.uri,
      vaultPath: archivePathInContainer,
      passphrase: passphrase,
    );
  }

  static Future<ArchiveContext> openLocal({
    required String pathOrUri,
    required String archiveName,
    String? archivePathInContainer,
    int pathStackEntryIndex = 0,
    String? passphrase,
    ArchiveContext? parent,
    StagedArchiveSource? stagedSource,
  }) async {
    final result = await _archive.scanLocalArchive(
      pathOrUri: pathOrUri,
      passphrase: passphrase,
    );

    if (result.status != ArchiveOpenStatus.ok &&
        result.status != ArchiveOpenStatus.passphraseRequired &&
        result.status != ArchiveOpenStatus.wrongPassphrase) {
      throw Exception(
        result.errorMessage.isNotEmpty
            ? result.errorMessage
            : 'Failed to scan local archive',
      );
    }

    return ArchiveContext.fromScanResult(
      archivePathInContainer: archivePathInContainer ?? archiveName,
      indexResult: result,
      pathStackEntryIndex: pathStackEntryIndex,
      api: _archive,
      localPathOrUri: pathOrUri,
      passphrase: passphrase,
      parent: parent,
      stagedSource: stagedSource,
    );
  }

  /// Whether a file tapped inside an open archive should be opened as an
  /// archive of its own. Split archive parts are left out: the native engine
  /// finds the other parts as sibling files, and inside an archive there are
  /// none to find, so a part could only ever open as a truncated archive.
  static bool canOpenNested(String fileName, String ext) =>
      opensOnTap(ext) && !isSplitArchivePart(fileName);

  /// Takes ownership of an archive entry that was just staged to [path] (see
  /// [ArchiveContext.stageEntryForBrowse]) so it can be opened as a nested
  /// archive. The caller owns the returned source until [openNested] succeeds
  /// -- after that the opened context does -- and must `release()` it when
  /// the open fails or is abandoned, which wipes the temporary file.
  static StagedArchiveSource adoptStagedArchive(String path) =>
      StagedArchiveSource(path, _archive);

  /// Opens the archive that was staged in [source] (an entry of [parent]) as
  /// a nested archive. [ArchiveContext.dispose] on the result releases the
  /// copy; closing the result returns to [parent].
  ///
  /// Throws [StateError] if that would nest deeper than
  /// [ArchiveContext.maxNestingDepth].
  static Future<ArchiveContext> openNested({
    required ArchiveContext parent,
    required StagedArchiveSource source,
    required String archiveName,
    required int pathStackEntryIndex,
    String? passphrase,
  }) async {
    if (parent.nestingDepth + 1 > ArchiveContext.maxNestingDepth) {
      throw StateError('Archive nesting is too deep');
    }
    return openLocal(
      pathOrUri: source.path,
      archiveName: archiveName,
      pathStackEntryIndex: pathStackEntryIndex,
      passphrase: passphrase,
      parent: parent,
      stagedSource: source,
    );
  }

  static Future<int> extractToContainer({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required List<String> entryPaths,
    required String targetDirInContainer,
  }) async {
    int count = 0;
    final trace = _ExtractBatchTrace.start('to-container', entryPaths.length);

    for (final entryPath in entryPaths) {
      final baseName = p.basename(entryPath);
      final destPath = targetDirInContainer.isEmpty
          ? baseName
          : '$targetDirInContainer/$baseName';

      final ok = await _extractEntryToContainer(
        container: container,
        archiveContext: archiveContext,
        entryPath: entryPath,
        destPath: destPath,
        trace: trace,
      );
      if (ok) count++;
    }

    trace?.finish(extracted: count);
    return count;
  }

  static Future<int> extractAllToContainer({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required String targetDirInContainer,
    String subPath = '',
    ValueChanged<String>? onProgress,
    int? opId,
  }) async {
    // The native bulk extractor writes to a regular filesystem path or a
    // mounted vault, but it cannot address a SAF tree URI as a destination.
    // Sidebar storage locations can be SAF-backed even though they represent
    // ordinary local folders, so use the per-entry file-IO path for them.
    if (_nativeBulkAvailable(container, archiveContext)) {
      final bulkRes = await _nativeBulkExtract(
        container: container,
        archiveContext: archiveContext,
        targetDirInContainer: targetDirInContainer,
        subPath: subPath,
        opId: opId,
      );
      if (bulkRes.status == ArchiveOpenStatus.ok) {
        return bulkRes.extractedCount;
      }
      // A full destination, or a pass that had started writing, is final: the per-entry route below would redo
      // every file (see _throwUnlessNothingWasWritten).
      _throwUnlessNothingWasWritten(bulkRes);
    }

    int count = 0;
    final ensuredDirs = <String>{};
    // Reached when the destination is SAF-backed, the archive has no backing source, or the native bulk call
    // above failed before it wrote anything: one native call per entry from here on (see
    // `[archive-native] extract-entry`).
    final trace = _ExtractBatchTrace.start(
      container.isSafStorage ? 'all(per-entry, saf destination)' : 'all(per-entry, after native bulk)',
      PerfTrace.enabled
          ? archiveContext.allEntries.where((e) => !e.isDirectory).length
          : 0,
    );

    final subDirs = archiveContext.getSubDirectories(subPath);
    final folderDestinations = <String, String>{};
    for (final dirPath in subDirs) {
      final relativePath = subPath.isEmpty
          ? dirPath
          : dirPath.substring(subPath.length + 1);
      if (relativePath.isEmpty) continue;

      final destDir = targetDirInContainer.isEmpty
          ? relativePath
          : '$targetDirInContainer/$relativePath';

      await _ensureDirectory(container, destDir, ensuredDirs);
      folderDestinations[_cleanArchiveEntryPath(dirPath)] = destDir;
    }

    final allFiles = archiveContext.allEntries.where((e) => !e.isDirectory);
    for (final entry in allFiles) {
      final name = entry.path.replaceAll('\\', '/');
      if (subPath.isNotEmpty &&
          !name.startsWith('$subPath/') &&
          name != subPath) {
        continue;
      }

      final relativePath = subPath.isEmpty
          ? name
          : name.substring(subPath.length + 1);

      final destPath = targetDirInContainer.isEmpty
          ? relativePath
          : '$targetDirInContainer/$relativePath';

      onProgress?.call(p.basename(name));

      await _ensureDirectory(container, p.posix.dirname(destPath), ensuredDirs);

      final ok = await _extractEntryToContainer(
        container: container,
        archiveContext: archiveContext,
        entryPath: name,
        destPath: destPath,
        opId: opId,
        trace: trace,
      );
      if (ok) count++;
    }

    await _restoreFolderTimes(container, archiveContext, folderDestinations);
    trace?.finish(extracted: count);
    return count;
  }

  /// Extract specific entries (and any children if directories) from an open archive
  /// into the target directory.
  static Future<int> extractSelectedToContainer({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required List<String> entryPaths,
    required String targetDirInContainer,
    void Function(int count, String currentPath)? onProgress,
    int? opId,
  }) async {
    int count = 0;
    final selectedDestinations = _selectedExtractDestinations(
      archiveContext.allEntries
          .where((entry) => !entry.isDirectory)
          .map((entry) => _cleanArchiveEntryPath(entry.path)),
      entryPaths,
    );

    // One pass over the archive for the whole selection when the native route can take it; otherwise (or if it
    // fails for a reason other than a full destination) file by file, as before.
    final nativeCount = await _extractFilesNative(
      container: container,
      archiveContext: archiveContext,
      destRelByEntryPath: selectedDestinations,
      targetDirInContainer: targetDirInContainer,
      opId: opId,
    );
    if (nativeCount != null) {
      count = nativeCount;
    } else {
      final ensuredDirs = <String>{};
      final trace = _ExtractBatchTrace.start('selected', selectedDestinations.length);
      for (final mapping in selectedDestinations.entries) {
        final destPath = targetDirInContainer.isEmpty
            ? mapping.value
            : '$targetDirInContainer/${mapping.value}';

        await _ensureDirectory(container, p.posix.dirname(destPath), ensuredDirs);

        final ok = await _extractEntryToContainer(
          container: container,
          archiveContext: archiveContext,
          entryPath: mapping.key,
          destPath: destPath,
          opId: opId,
          trace: trace,
        );
        if (ok) {
          count++;
          onProgress?.call(count, p.basename(destPath));
        }
      }
      trace?.finish(extracted: count);
    }

    final folderDestinations = {
      for (final mapping in _selectedExtractDestinations(
        archiveContext.allEntries
            .where((entry) => entry.isDirectory)
            .map((entry) => _cleanArchiveEntryPath(entry.path)),
        entryPaths,
      ).entries)
        mapping.key: targetDirInContainer.isEmpty
            ? mapping.value
            : '$targetDirInContainer/${mapping.value}',
    };
    await _restoreFolderTimes(container, archiveContext, folderDestinations);
    return count;
  }

  /// Maps each selected archive entry path to its copy destination path.
  /// Archive paths are rooted at the archive root, while a copied selection
  /// should retain only the selected item's name and its descendants. For
  /// example, selecting `sub/sub1/sub2` maps
  /// `sub/sub1/sub2/file.txt` to `sub2/file.txt`.
  static Map<String, String> _selectedExtractDestinations(
    Iterable<String> entryPaths,
    List<String> selectedEntryPaths,
  ) {
    final files = entryPaths.toList();
    final destinations = <String, String>{};

    for (final rawSelectedPath in selectedEntryPaths) {
      final selectedPath = _cleanArchiveEntryPath(rawSelectedPath);
      if (selectedPath.isEmpty) continue;

      final matches = files.where(
        (filePath) =>
            filePath == selectedPath || filePath.startsWith('$selectedPath/'),
      );
      final selectedName = p.posix.basename(selectedPath);

      for (final filePath in matches) {
        final relativePath = filePath == selectedPath
            ? ''
            : filePath.substring(selectedPath.length + 1);
        final destinationPath = relativePath.isEmpty
            ? selectedName
            : p.posix.join(selectedName, relativePath);
        destinations.putIfAbsent(filePath, () => destinationPath);
      }
    }

    // Keep the previous best-effort behavior when a selected path doesn't
    // match the scan result; ArchiveContext will report the missing entry.
    if (destinations.isEmpty) {
      for (final rawSelectedPath in selectedEntryPaths) {
        final selectedPath = _cleanArchiveEntryPath(rawSelectedPath);
        if (selectedPath.isNotEmpty) {
          destinations.putIfAbsent(
            selectedPath,
            () => p.posix.basename(selectedPath),
          );
        }
      }
    }

    return destinations;
  }

  static String _cleanArchiveEntryPath(String path) {
    var clean = path.replaceAll('\\', '/');
    while (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  /// Where extracting [archiveContext] would write each file: archive entry
  /// path -> destination path relative to the target folder. It applies the
  /// same selection and `subPath` stripping [extractSelectedToContainer] /
  /// [extractAllToContainer] do, so a case-collision plan covers exactly
  /// what would land on disk.
  static Map<String, String> extractDestinations(
    ArchiveContext archiveContext, {
    List<String>? selectedEntryPaths,
    String subPath = '',
  }) {
    final files = archiveContext.allEntries
        .where((e) => !e.isDirectory)
        .map((e) => _cleanArchiveEntryPath(e.path))
        .toList();

    if (selectedEntryPaths != null && selectedEntryPaths.isNotEmpty) {
      return _selectedExtractDestinations(files, selectedEntryPaths);
    }

    if (subPath.isEmpty) return {for (final f in files) f: f};
    return {
      for (final f in files)
        if (f.startsWith('$subPath/')) f: f.substring(subPath.length + 1),
    };
  }

  /// The destinations for extracting [archiveContext] onto a
  /// case-insensitive filesystem when some of them would replace one
  /// another ("Notes.txt" and "notes.txt"): archive entry path -> the
  /// destination path to use, with the later of each colliding group renamed
  /// to a unique "name (1).ext". Returns `null` when nothing collides, in
  /// which case the extraction can go ahead unchanged (including the fast
  /// native bulk route). Callers check
  /// `isDestinationCaseSensitive(destination)` first -- on a case-sensitive
  /// destination those entries are legitimately different files.
  static Map<String, String>? caseSafeExtractPlan(
    ArchiveContext archiveContext, {
    List<String>? selectedEntryPaths,
    String subPath = '',
  }) {
    final destinations = extractDestinations(
      archiveContext,
      selectedEntryPaths: selectedEntryPaths,
      subPath: subPath,
    );
    final original = destinations.values.toList();
    final resolved = resolveCaseCollisionPaths(original);
    var changed = false;
    for (var i = 0; i < original.length; i++) {
      if (resolved[i] != original[i]) {
        changed = true;
        break;
      }
    }
    if (!changed) return null;
    final keys = destinations.keys.toList();
    return {for (var i = 0; i < keys.length; i++) keys[i]: resolved[i]};
  }

  /// Extracts exactly the files in [destRelByEntryPath] (archive entry path
  /// -> destination path relative to [targetDirInContainer]) one at a time.
  /// Used instead of the bulk native route when destination names have to
  /// differ from the archive's, i.e. for a [caseSafeExtractPlan]. Empty
  /// folders that the archive lists are not recreated on this route.
  static Future<int> extractMappedToContainer({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required Map<String, String> destRelByEntryPath,
    required String targetDirInContainer,
    void Function(int count, String currentPath)? onProgress,
    int? opId,
  }) async {
    final nativeCount = await _extractFilesNative(
      container: container,
      archiveContext: archiveContext,
      destRelByEntryPath: destRelByEntryPath,
      targetDirInContainer: targetDirInContainer,
      opId: opId,
    );
    if (nativeCount != null) return nativeCount;

    int count = 0;
    final ensuredDirs = <String>{};
    final trace = _ExtractBatchTrace.start('mapped', destRelByEntryPath.length);
    for (final mapping in destRelByEntryPath.entries) {
      final destPath = targetDirInContainer.isEmpty
          ? mapping.value
          : '$targetDirInContainer/${mapping.value}';

      await _ensureDirectory(container, p.posix.dirname(destPath), ensuredDirs);

      final ok = await _extractEntryToContainer(
        container: container,
        archiveContext: archiveContext,
        entryPath: mapping.key,
        destPath: destPath,
        opId: opId,
        trace: trace,
      );
      if (ok) {
        count++;
        onProgress?.call(count, p.basename(destPath));
      }
    }
    trace?.finish(extracted: count);
    return count;
  }

  // ── Native single-pass routes ──────────────────────────────────────────────

  /// Whether the native bulk extractor can write to [container] from this archive: it cannot address a SAF tree
  /// as a destination, and it needs a source it can open itself.
  static bool _nativeBulkAvailable(
    MountedContainer container,
    ArchiveContext archiveContext,
  ) =>
      !container.isSafStorage &&
      ((archiveContext.vaultFilePath != null && archiveContext.vaultPath != null) ||
          archiveContext.localPathOrUri != null);

  /// One native call for the whole job (see `VaultArchiveApi.extractVaultArchiveAll`): the archive is opened and
  /// read once, instead of once per file.
  static Future<ArchiveBulkExtractResult> _nativeBulkExtract({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required String targetDirInContainer,
    String subPath = '',
    List<int>? entryIndices,
    List<String>? destRelPaths,
    int? opId,
  }) async {
    final inVault =
        archiveContext.vaultFilePath != null && archiveContext.vaultPath != null;
    final bulkClock = PerfTrace.enabled ? (Stopwatch()..start()) : null;
    final res = await _archive.extractVaultArchiveAll(
      filePath: inVault
          ? archiveContext.vaultFilePath!
          : archiveContext.localPathOrUri!,
      vaultPath: inVault ? archiveContext.vaultPath : null,
      destUri: container.uri,
      destDirPath: targetDirInContainer,
      subPath: subPath.isNotEmpty ? subPath : null,
      passphrase: archiveContext.passphrase,
      entryIndices: entryIndices,
      destRelPaths: destRelPaths,
      opId: opId,
    );
    _traceBulk(
      entryIndices == null
          ? (inVault ? 'vault-archive' : 'device-archive')
          : (inVault ? 'vault-archive-selection' : 'device-archive-selection'),
      bulkClock,
      res,
    );
    return res;
  }

  static void _throwIfNoSpace(ArchiveBulkExtractResult res) {
    if (res.status != ArchiveOpenStatus.noSpace) return;
    throw ArchiveNoSpaceException(
      res.errorMessage.isEmpty
          ? 'not enough space at the destination'
          : res.errorMessage,
      extractedCount: res.extractedCount,
    );
  }

  /// Decides what a failed native bulk pass means for the caller. Returns normally only when the per-entry route
  /// is a fair second try: the pass failed before it wrote a single file (it may not have been able to start at all,
  /// which the per-entry route can still do). Otherwise it throws:
  ///  - a full destination: [ArchiveNoSpaceException];
  ///  - a wrong or missing passphrase or an unsupported format, which every entry would hit again;
  ///  - a pass that had written files and then failed. The per-entry route reopens the archive and the destination
  ///    for each file, so on a vault that is the difference between seconds and many minutes (a 250 MB archive with
  ///    ~340 files took over ten minutes this way), and it would most likely meet the same failure again.
  static void _throwUnlessNothingWasWritten(ArchiveBulkExtractResult res) {
    if (res.status == ArchiveOpenStatus.ok) return;
    _throwIfNoSpace(res);
    final String reason;
    switch (res.status) {
      case ArchiveOpenStatus.passphraseRequired:
        reason = 'the archive needs a passphrase';
      case ArchiveOpenStatus.wrongPassphrase:
        reason = 'wrong passphrase';
      case ArchiveOpenStatus.unsupportedFormat:
        reason = 'unsupported archive format';
      default:
        if (res.extractedCount == 0) return;
        reason = res.errorMessage.isEmpty ? 'I/O error' : res.errorMessage;
    }
    throw ArchiveExtractException(
      res.extractedCount == 0
          ? 'Extraction failed: $reason'
          : 'Extraction stopped after ${res.extractedCount} file(s): $reason',
      extractedCount: res.extractedCount,
    );
  }

  /// Extracts [destRelByEntryPath] (archive entry path -> destination path relative to [targetDirInContainer])
  /// in one native pass. Returns the number of files written, or `null` when this route cannot do the job and
  /// the caller should go file by file: a SAF destination, an archive with no backing source, an entry the scan
  /// does not list, or a native pass that failed before writing anything. A full destination throws
  /// [ArchiveNoSpaceException]; a pass that failed after writing files, or on the passphrase, throws
  /// [ArchiveExtractException].
  static Future<int?> _extractFilesNative({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required Map<String, String> destRelByEntryPath,
    required String targetDirInContainer,
    int? opId,
  }) async {
    if (destRelByEntryPath.isEmpty ||
        !_nativeBulkAvailable(container, archiveContext)) {
      return null;
    }
    final indices = <int>[];
    final destinations = <String>[];
    for (final mapping in destRelByEntryPath.entries) {
      final entry = archiveContext.findEntry(mapping.key);
      if (entry == null || entry.isDirectory || entry.index < 0) return null;
      indices.add(entry.index);
      destinations.add(mapping.value);
    }
    final res = await _nativeBulkExtract(
      container: container,
      archiveContext: archiveContext,
      targetDirInContainer: targetDirInContainer,
      entryIndices: indices,
      destRelPaths: destinations,
      opId: opId,
    );
    if (res.status == ArchiveOpenStatus.ok) return res.extractedCount;
    _throwUnlessNothingWasWritten(res);
    return null;
  }

  // ── Free space ─────────────────────────────────────────────────────────────

  /// Uncompressed bytes extracting would write: the files [extractDestinations] selects, by their recorded size.
  static int extractTotalBytes(
    ArchiveContext archiveContext, {
    List<String>? selectedEntryPaths,
    String subPath = '',
  }) {
    final wanted = extractDestinations(
      archiveContext,
      selectedEntryPaths: selectedEntryPaths,
      subPath: subPath,
    ).keys.toSet();
    var total = 0;
    for (final entry in archiveContext.allEntries) {
      if (entry.isDirectory) continue;
      if (wanted.contains(_cleanArchiveEntryPath(entry.path))) {
        total += entry.uncompressedSize;
      }
    }
    return total;
  }

  /// `null` when extracting fits in [container] (or its free space cannot be read, in which case a full
  /// destination is still caught while writing); otherwise how much is needed and how much is free. Asked before
  /// extracting, so a volume that cannot hold the archive is reported at once instead of being filled until it
  /// runs out.
  static Future<({int required, int free})?> extractSpaceShortfall(
    MountedContainer container,
    ArchiveContext archiveContext, {
    List<String>? selectedEntryPaths,
    String subPath = '',
  }) async {
    final requiredBytes = extractTotalBytes(
      archiveContext,
      selectedEntryPaths: selectedEntryPaths,
      subPath: subPath,
    );
    if (requiredBytes <= 0) return null;
    try {
      final info = await _fileIo.getSpaceInfo(container);
      if (info == null || info.length < 2 || info[1] < 0) return null;
      if (fitsWithinSpaceSafetyMargin(requiredBytes, info[1])) return null;
      return (required: requiredBytes, free: info[1]);
    } catch (e) {
      // Not being able to read the free space is not a reason to refuse the extraction: a full destination is
      // still caught (and reported) while writing.
      logSwallowed('extractSpaceShortfall', e, expected: true);
      return null;
    }
  }

  /// Creates [dirPath] and every missing ancestor inside [container],
  /// parents first.
  ///
  /// `createDirectory` is **not** recursive on vaults (Cryptomator, gocryptfs,
  /// CryFS), disk-image volumes or SAF folders: it fails when the parent
  /// folder doesn't exist yet. Plain device storage only appears to be
  /// recursive because its file writes create missing parents themselves.
  /// So extracting `sub1/sub2/a.txt` has to create `sub1` before `sub1/sub2`
  /// (and the destination folder itself, e.g. when "extract into subfolder"
  /// targets a folder that doesn't exist yet), rather than only the file's
  /// immediate parent.
  ///
  /// [ensured] remembers the folders already handled during one extraction,
  /// so each folder costs a single call instead of one per file inside it.
  /// The result of `createDirectory` is deliberately ignored: "already
  /// exists" reports failure on some backends, and a folder that really
  /// couldn't be created surfaces as the file write failing right after.
  static Future<void> _ensureDirectory(
    MountedContainer container,
    String dirPath,
    Set<String> ensured,
  ) async {
    var current = '';
    for (final segment in dirPath.split('/')) {
      if (segment.isEmpty || segment == '.') continue;
      current = current.isEmpty ? segment : '$current/$segment';
      if (!ensured.add(current)) continue;
      final t0 = PerfTrace.begin();
      await _fileIo.createDirectory(container, current);
      PerfTrace.end('archive.batch.create_dir', t0);
    }
  }

  static Future<bool> _extractEntryToContainer({
    required MountedContainer container,
    required ArchiveContext archiveContext,
    required String entryPath,
    required String destPath,
    int? opId,
    _ExtractBatchTrace? trace,
  }) async {
    final entry = archiveContext.findEntry(entryPath);
    if (entry != null &&
        entry.uncompressedSize > 0 &&
        entry.uncompressedSize <= _maxEntryBytesInMemory) {
      // Three channel round trips per entry on this route: extract, write, set the time.
      final t0 = PerfTrace.begin();
      final bytes = await archiveContext.extractEntry(entryPath);
      PerfTrace.end('archive.entry.extract', t0);
      final t1 = PerfTrace.begin();
      final written =
          bytes != null &&
          await _fileIo.writeWholeFile(container, destPath, bytes);
      PerfTrace.end('archive.entry.write_whole', t1);
      if (written) {
        final t2 = PerfTrace.begin();
        await _restoreEntryModifiedTime(container, destPath, entry);
        PerfTrace.end('archive.entry.set_mtime', t2);
      }
      trace?.noteInMemory(bytes?.length ?? 0, written);
      return written;
    }

    // Everything else is staged through a cache file: an empty file (size 0) takes this route too, and each
    // one is its own native call that opens the archive again.
    trace?.noteStaged(entry);
    final t3 = PerfTrace.begin();
    final staged = await archiveContext.stageEntryForBrowse(entryPath);
    PerfTrace.end('archive.entry.stage', t3);
    final stagedPath = staged.path;
    if (staged.status != ArchiveOpenStatus.ok || stagedPath == null) {
      trace?.noteFailed();
      return false;
    }

    try {
      final t4 = PerfTrace.begin();
      final written = await _fileIo.writeFileFromLocalPath(
        container,
        destPath,
        stagedPath,
        opId: opId ?? 0,
      );
      PerfTrace.end('archive.entry.write_staged', t4);
      if (written) {
        final t5 = PerfTrace.begin();
        await _restoreEntryModifiedTime(container, destPath, entry);
        PerfTrace.end('archive.entry.set_mtime', t5);
      } else {
        trace?.noteFailed();
      }
      return written;
    } finally {
      final t6 = PerfTrace.begin();
      await _archive.discardBrowseFile(stagedPath);
      PerfTrace.end('archive.entry.discard_staged', t6);
    }
  }

  /// Debug logging only ([clock] is null otherwise): one line for a bulk native extraction, which is a single
  /// channel call for the whole batch. The native side prints the breakdown (`[archive-native]` and
  /// `[archive-kt]` lines).
  static void _traceBulk(
    String route,
    Stopwatch? clock,
    ArchiveBulkExtractResult res,
  ) {
    if (clock == null) return;
    PerfTrace.record('archive.batch.bulk_native', clock.elapsedMicroseconds);
    final error = scrubForLog(res.errorMessage);
    PerfTrace.sink(
      '[archive-dart] extract-all route=$route native-bulk '
      'status=${res.status} extracted=${res.extractedCount} '
      'wall=${clock.elapsedMilliseconds}ms'
      '${error.isEmpty ? '' : ' error="$error"'}',
    );
  }

  /// A native error message fit for the debug log: quoted names, anything path-shaped and anything that looks like
  /// a file name (`name.ext`) are replaced, whitespace is collapsed and the length is capped. Best effort: it keeps
  /// the words that say what went wrong ("No space left on device", "Truncated input"), and drops what names the
  /// user's files.
  @visibleForTesting
  static String scrubForLog(String message) {
    var text = message.replaceAll(RegExp(r'''(?<![A-Za-z0-9])(['"`]).*?\1'''), '<name>');
    text = text.replaceAll(RegExp(r'\S*[/\\]\S*'), '<path>');
    text = text.replaceAll(RegExp(r'\S+\.\S+'), '<file>');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length > 160 ? '${text.substring(0, 160)}...' : text;
  }

  /// Gives the extracted folders the modified time their archive records for
  /// them. [destByArchiveDir] maps an archive folder's path to where it was
  /// extracted. Only folders the archive lists as entries of their own have a
  /// time to restore. Done once everything is extracted, deepest first,
  /// because writing files into a folder moves its own time. Best effort,
  /// like [_restoreEntryModifiedTime].
  static Future<void> _restoreFolderTimes(
    MountedContainer container,
    ArchiveContext archiveContext,
    Map<String, String> destByArchiveDir,
  ) async {
    if (destByArchiveDir.isEmpty) return;
    final secsByArchiveDir = <String, int>{
      for (final entry in archiveContext.allEntries)
        if (entry.isDirectory)
          _cleanArchiveEntryPath(entry.path):
              entry.modTime.millisecondsSinceEpoch ~/ 1000,
    };
    final stamps = <({String path, int secs})>[
      for (final mapping in destByArchiveDir.entries)
        if ((secsByArchiveDir[mapping.key] ?? 0) > 0)
          (path: mapping.value, secs: secsByArchiveDir[mapping.key]!),
    ];
    int depth(String path) => '/'.allMatches(path).length;
    stamps.sort((a, b) => depth(b.path).compareTo(depth(a.path)));
    for (final stamp in stamps) {
      final t0 = PerfTrace.begin();
      try {
        await _fileIo.setLastModifiedTime(container, stamp.path, stamp.secs);
      } catch (_) {
        // The extraction already succeeded.
      }
      PerfTrace.end('archive.batch.set_folder_time', t0);
    }
  }

  /// Gives an extracted file the modified time its archive records, rather
  /// than the time it was written. A destination that cannot hold the time
  /// (a SAF-backed storage has no way to set it) leaves the file as written:
  /// that never fails the extraction.
  static Future<void> _restoreEntryModifiedTime(
    MountedContainer container,
    String destPath,
    ArchiveEntryInfo? entry,
  ) async {
    if (entry == null) return;
    final epochSecs = entry.modTime.millisecondsSinceEpoch ~/ 1000;
    if (epochSecs <= 0) return;
    try {
      await _fileIo.setLastModifiedTime(container, destPath, epochSecs);
    } catch (_) {
      // Some storage providers (including SAF) cannot set timestamps. Extraction
      // already succeeded, so keeping the destination's default time is safe.
    }
  }

  /// Directly calls the archive creation API.
  static Future<bool> createArchive({
    required ArchiveFormatType format,
    required List<String> srcPaths,
    List<String>? entryNames,
    List<int>? modifiedSecs,
    String? srcUri,
    String? destUri,
    String? destVaultPath,
    String? destFilePath,
    String? passphrase,
    bool encryptFilenames = false,
    int? compressionLevel,
    int? compressionMethod,
    int? splitSizeBytes,
    int? opId,
  }) {
    return _archive.createArchive(
      format: format,
      srcPaths: srcPaths,
      entryNames: entryNames,
      modifiedSecs: modifiedSecs,
      srcUri: srcUri,
      destUri: destUri,
      destVaultPath: destVaultPath,
      destFilePath: destFilePath,
      passphrase: passphrase,
      encryptFilenames: encryptFilenames,
      compressionLevel: compressionLevel,
      compressionMethod: compressionMethod,
      splitSizeBytes: splitSizeBytes,
      opId: opId,
    );
  }
}

/// Totals for one multi-entry extraction, printed as a single `[archive-dart]` line when it ends. It exists only
/// while Debug logging is on ([start] returns null otherwise), so the normal path allocates nothing. Counts and
/// durations only: no entry names, no paths.
///
/// Read it with the `archive.entry.*` rows of the `[VE_PERF]` summary: `per_entry` is what one file costs end to
/// end, the rows say which channel call it went to.
class _ExtractBatchTrace {
  _ExtractBatchTrace._(this.kind, this.entries);

  static _ExtractBatchTrace? start(String kind, int entries) =>
      PerfTrace.enabled ? _ExtractBatchTrace._(kind, entries) : null;

  final String kind;
  final int entries;
  final Stopwatch _clock = Stopwatch()..start();
  int _inMemory = 0;
  int _inMemoryBytes = 0;
  int _stagedLarge = 0;
  int _stagedEmpty = 0;
  int _stagedUnknown = 0;
  int _failed = 0;

  void noteInMemory(int bytes, bool ok) {
    _inMemory++;
    _inMemoryBytes += bytes;
    if (!ok) _failed++;
  }

  void noteStaged(ArchiveEntryInfo? entry) {
    if (entry == null) {
      _stagedUnknown++;
    } else if (entry.uncompressedSize <= 0) {
      _stagedEmpty++;
    } else {
      _stagedLarge++;
    }
  }

  void noteFailed() => _failed++;

  void finish({required int extracted}) {
    final wallUs = _clock.elapsedMicroseconds;
    PerfTrace.record('archive.batch.$kind', wallUs);
    final perEntry = entries > 0
        ? (wallUs / entries / 1000).toStringAsFixed(2)
        : '-';
    PerfTrace.sink(
      '[archive-dart] extract-$kind entries=$entries extracted=$extracted '
      'failed=$_failed wall=${wallUs ~/ 1000}ms per_entry=${perEntry}ms '
      'in_memory=$_inMemory in_memory_bytes=$_inMemoryBytes '
      'staged_large=$_stagedLarge staged_empty=$_stagedEmpty '
      'staged_unknown=$_stagedUnknown',
    );
  }
}
