import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/models/thumbnail_generation_strategy.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';
import 'package:vaultexplorer/core/services/thumbnail_refresh_signal.dart';
import 'package:vaultexplorer/core/services/thumbnail_stamp_registry.dart';
import 'package:vaultexplorer/core/utils/image_preview_exception.dart';
import 'package:vaultexplorer/core/utils/listing_job.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/utils/vault_symlink.dart';
import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_with_size.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/widgets/feedback/external_read_prepare_dialog.dart';

import 'local_file_io_backend.dart';
import 'vault_engine_types.dart';

/// File CRUD, thumbnails, import/export, and system-level calls.
///
/// Any call whose [MountedContainer] is [kDecoyLocalVolId] (real phone
/// storage, standing in via [buildLocalStorageContainer]) is diverted to
/// [_local] instead of the native channel: there's no vault session
/// registered for that sentinel volId, so a channel call would just fail.
/// [readWholeFile]/[writeWholeFile]/[createEmptyFile] are composed from
/// the primitives below, so patching those primitives is enough to make
/// them work for local storage too, with no changes of their own.
class VaultFileIoApi {
  final MethodChannel _channel;
  final VaultEngineEvents? _events;

  /// Told when this API is about to start another app that reads from an
  /// unlocked vault while the main app is in the background, and when that
  /// launch turned out not to have started. Wired to the session lock so an
  /// "Immediately" container, which locks the moment the app is left, is not
  /// locked under the app that was just opened.
  final void Function(ExternalHandoff event)? _onExternalHandoff;
  static const LocalFileIoBackend _local = LocalFileIoBackend();
  static int _archiveWriteSequence = 0;
  static int _replaceWriteSequence = 0;
  static const int _localSourceChunkSize = 4 * 1024 * 1024;
  const VaultFileIoApi(
    this._channel, {
    this._events,
    this._onExternalHandoff,
  });

  Future<bool> _prepareExternalReadCopy(
    MountedContainer container,
    String fileName,
  ) => prepareExternalReadCopyWithDialog(
    channel: _channel,
    vaultUri: container.uri,
    fileName: fileName,
    events: _events,
  );

  /// A request id for a chooser nobody asked to remember a pick from. Handing
  /// one to the native launch makes the system report the picked app, which is
  /// how the session lock tells "picked an app" from "went home".
  static String _handoffRequestId() =>
      'handoff-${DateTime.now().microsecondsSinceEpoch}';

  /// Runs [launch], a call that starts another app which will read from the
  /// vault, around the hand-off notification (see [_onExternalHandoff]).
  Future<bool> _launchExternal(
    ExternalHandoff kind,
    Future<bool?> Function() launch,
  ) async {
    final hook = _onExternalHandoff;
    hook?.call(kind);
    var started = false;
    try {
      started = await launch() ?? false;
      return started;
    } finally {
      if (!started) hook?.call(ExternalHandoff.withdrawn);
    }
  }

  // ── File I/O ──────────────────────────────────────────────────────────────

  /// Opens [fileName] in another app: [packageName] directly when given (and
  /// able to take the file), otherwise through the system chooser.
  ///
  /// A non-null [requestId] makes the chooser report the app the person picks
  /// back to Dart as `onAppSelected` under that id (see
  /// `VaultEngineEvents.expectAppSelection`), so the pick can be remembered.
  Future<bool> openWithApp(
    MountedContainer container,
    String fileName, {
    String? packageName,
    String? mimeType,
    String? requestId,
  }) async {
    if (_isSaf(container)) {
      final result = await _channel
          .invokeMethod<bool>(ChannelMethods.safOpenWithApp, {
            'treeUri': container.uri,
            'filePath': fileName,
            'packageName': packageName,
            'mimeType': mimeType,
            'requestId': requestId,
          });
      return result ?? false;
    }
    if (container.isLocalStorage) {
      // Plain on-device storage has no vault session to stream from, so
      // the vault `openWithApp` channel can't serve it. Hand the real path
      // to the FileProvider-backed local handler instead (same route the
      // file browser uses).
      try {
        final result = await _channel
            .invokeMethod<bool>(ChannelMethods.openLocalFileWithApp, {
              'filePath': p.join(container.uri, fileName),
              'mimeType': ?mimeType,
              'packageName': ?packageName,
              'requestId': ?requestId,
            });
        return result ?? false;
      } catch (e) {
        logSwallowed('openWithApp(local)', e);
        return false;
      }
    }
    if (!await _prepareExternalReadCopy(container, fileName)) return false;
    // A remembered app is started directly; otherwise the chooser opens and
    // the session lock needs its pick reported, so it always gets a request id.
    final viaChooser = packageName == null || packageName.isEmpty;
    final launchRequestId = requestId ?? (viaChooser ? _handoffRequestId() : null);
    return _launchExternal(
      viaChooser ? ExternalHandoff.chooser : ExternalHandoff.direct,
      () => _channel.invokeMethod<bool>(ChannelMethods.openWithApp, {
        'filePath': container.uri,
        'fileName': fileName,
        'packageName': packageName,
        'mimeType': mimeType,
        'requestId': launchRequestId,
      }),
    );
  }

  /// Hands an APK to the system package installer.
  ///
  /// Streams the archive out of the container exactly the way
  /// [openWithApp] does, so nothing is written to disk here either -- the
  /// difference is that the installer is targeted directly rather than
  /// offered as one option in a chooser, since "open" on an APK only
  /// really means one thing.
  ///
  /// Returns what actually happened, so the caller can tell an install
  /// that's under way from one that hasn't started yet:
  ///  * `'started'` -- the installer is up.
  ///  * `'permissionRequired'` -- the user hasn't allowed this app to
  ///    install apps; the relevant settings page has been opened for
  ///    them, and tapping the APK again after granting it will work.
  ///  * `'noInstaller'` -- nothing on the device handles APKs (a managed
  ///    or stripped-down device).
  ///  * `null` -- the call itself failed; treat as "couldn't open".
  Future<String?> installApk(
    MountedContainer container,
    String fileName,
  ) async {
    if (!container.isLocalStorage &&
        !await _prepareExternalReadCopy(container, fileName)) {
      return null;
    }
    // A vault-backed APK is streamed to the installer while this app is in
    // the background; a plain local file needs no vault session.
    final hook = container.isLocalStorage ? null : _onExternalHandoff;
    hook?.call(ExternalHandoff.direct);
    String? result;
    try {
      result = await _channel.invokeMethod<String>(ChannelMethods.installApk, {
        'filePath': container.uri,
        'fileName': fileName,
        'isLocalStorage': container.isLocalStorage,
      });
      return result;
    } catch (e) {
      logSwallowed('installApk', e, expected: true);
      return null;
    } finally {
      if (result != 'started') hook?.call(ExternalHandoff.withdrawn);
    }
  }

  /// Shares one or more files and/or folders with another app via the system
  /// share sheet.
  ///
  /// Like [openWithApp], this streams decrypted bytes straight from the
  /// container -- no temp files are written to disk.
  /// [fileNames] are container-relative paths; a single entry fires
  /// `ACTION_SEND`, multiple entries fire `ACTION_SEND_MULTIPLE`.
  ///
  /// [directoryPaths] names which of [fileNames] are folders (an entry's type
  /// is always explicit, never guessed from its name). The share sheet can't
  /// carry a directory, so each one is shared as a single `<name>.zip`
  /// generated while the receiving app reads it -- for vault containers and
  /// for SAF trees alike.
  ///
  /// [skipExtensions] are lower-case extensions (no dot) left out of any
  /// shared *vault* folder -- callers pass the Item Vault pseudo-file
  /// extensions so a folder zip never carries passwords/notes that
  /// multi-select share already refuses to hand out as loose files. Ignored
  /// for SAF trees, which never hold Item Vault entries.
  Future<bool> shareFiles(
    MountedContainer container,
    List<String> fileNames, {
    List<String> directoryPaths = const [],
    List<String> skipExtensions = const [],
  }) async {
    if (fileNames.isEmpty) return false;
    if (_isSaf(container)) {
      final result = await _channel
          .invokeMethod<bool>(ChannelMethods.safShareFiles, {
            'treeUri': container.uri,
            'filePaths': fileNames,
            if (directoryPaths.isNotEmpty) 'directoryPaths': directoryPaths,
          });
      return result ?? false;
    }
    if (!container.isLocalStorage &&
        fileNames.length == 1 &&
        !directoryPaths.contains(fileNames.single) &&
        !await _prepareExternalReadCopy(container, fileNames.single)) {
      return false;
    }
    final shareRequestId = _handoffRequestId();
    return _launchExternal(
      ExternalHandoff.chooser,
      () => _channel.invokeMethod<bool>(ChannelMethods.shareFile, {
        'filePath': container.uri,
        'fileNames': fileNames,
        'requestId': shareRequestId,
        if (directoryPaths.isNotEmpty) 'directoryPaths': directoryPaths,
        if (directoryPaths.isNotEmpty && skipExtensions.isNotEmpty)
          'skipExtensions': skipExtensions,
      }),
    );
  }

  Future<bool> decryptFile(
    MountedContainer container,
    String fileName,
    String destPath, {
    int opId = 0,
  }) async {
    if (container.isLocalStorage) {
      return _local.decryptFile(container.uri, fileName, destPath);
    }
    final result = await _channel
        .invokeMethod<bool>(ChannelMethods.decryptFile, {
          'filePath': container.uri,
          'fileName': fileName,
          'destPath': destPath,
          'opId': opId,
        });
    return result ?? false;
  }

  Future<bool> exportAppSettingsFile(String contents, String fileName) async {
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.exportAppSettingsFile,
      {'contents': contents, 'fileName': fileName},
    );
    return result ?? false;
  }

  Future<String?> importAppSettingsFile() async {
    return _channel.invokeMethod<String>(ChannelMethods.importAppSettingsFile);
  }

  // A vault always has volId >= 0 and must ALWAYS route to the C++ engine.
  // Only non-vault external storages (volId < 0) with a content:// URI are SAF.
  bool _isSaf(MountedContainer container) => container.isSafStorage;

  Future<int> getFileSize(MountedContainer container, String fileName) async {
    if (_isSaf(container)) {
      final res = await _channel.invokeMethod<int>(
        ChannelMethods.safGetFileSize,
        {'treeUri': container.uri, 'filePath': fileName},
      );
      return res ?? -1;
    }
    if (container.isLocalStorage) {
      return _local.getFileSize(container.uri, fileName);
    }
    final result = await _channel.invokeMethod<int>(
      ChannelMethods.getFileSize,
      {'filePath': container.uri, 'fileName': fileName},
    );
    return result ?? -1;
  }

  /// Whether [path] exists in plain device storage, from one stat of the entry
  /// itself. [entryExists] answers the same question for a folder by opening
  /// and reading all of it (its strict readability probe), which for a big
  /// folder costs far more than the question is worth. Only for containers
  /// where [MountedContainer.isRawLocal] holds.
  Future<bool> rawLocalEntryExists(
    MountedContainer container,
    String path, {
    required bool isDir,
  }) {
    assert(container.isRawLocal);
    return _local.entryExists(container.uri, path, isDir: isDir);
  }

  /// Returns whether an entry (file or folder) exists at [path] within [container].
  Future<bool> entryExists(
    MountedContainer container,
    String path, {
    required bool isDir,
  }) async {
    if (isDir) {
      return canListDirectory(container, path);
    }
    // SAF must be tested BEFORE isLocalStorage: added storage locations are
    // volId < 0 too, and their uri is a content:// tree, not a filesystem path,
    // so File(uri/path).exists() is always false and every file looked missing.
    if (_isSaf(container)) {
      final size = await getFileSize(container, path);
      return size >= 0;
    }
    if (container.isLocalStorage) {
      return _local.entryExists(container.uri, path, isDir: false);
    }
    // Vault file. Deliberately NOT a getFileSize probe: on folder vaults whose
    // storage is mirrored from a remote/cloud provider, the native getFileSize
    // runs ensureContentReady, i.e. it pulls the WHOLE file just to answer
    // "does it exist", and any pull failure/timeout comes back as -1 -- which
    // callers read as "source missing" (bookmarkTargetMissing) for files that
    // are plainly there. Directories never hit this because they are checked
    // through a listing. The parent listing is metadata-only and is the same
    // data the browser showed the user, so use it for files too.
    final parentDir = p.posix.dirname(path);
    final dirToQuery = (parentDir == '.' || parentDir == '/') ? '' : parentDir;
    final targetName = p.posix.basename(path);
    final caseSensitive = namesAreCaseSensitive(container);
    List<String>? rawList;
    try {
      rawList = await listDirectoryForBrowser(container, dirToQuery);
    } catch (_) {
      rawList = null;
    }
    if (rawList != null) {
      for (final raw in rawList) {
        if (raw.startsWith('System:')) continue;
        final RawEntry e;
        try {
          e = RawEntry.parse(raw);
        } on FormatException {
          continue;
        }
        if (e.isDir) continue;
        final matches = caseSensitive
            ? e.name == targetName
            : e.name.toLowerCase() == targetName.toLowerCase();
        if (matches) return true;
      }
      return false;
    }
    // The listing itself failed, so it says nothing about the file. Only now
    // fall back to the size probe.
    return await getFileSize(container, path) >= 0;
  }

  /// Checks several entries while listing each vault file's parent directory
  /// only once. SAF and local-storage entries retain their existing probes.
  Future<List<bool>> entryExistsBatch(
    MountedContainer container,
    List<({String path, bool isDir})> entries, {
    void Function(int index, Object error)? onError,
  }) async {
    if (entries.isEmpty) return const <bool>[];

    if (_isSaf(container) || container.isLocalStorage) {
      final results = <bool>[];
      for (var index = 0; index < entries.length; index++) {
        final entry = entries[index];
        try {
          results.add(
            await entryExists(container, entry.path, isDir: entry.isDir),
          );
        } catch (error) {
          if (onError == null) rethrow;
          onError(index, error);
          results.add(false);
        }
      }
      return results;
    }

    final results = List<bool>.filled(entries.length, false);
    final filesByParent = <String, List<int>>{};
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      if (entry.isDir) {
        results[index] = await canListDirectory(container, entry.path);
        continue;
      }
      final parent = p.posix.dirname(entry.path);
      final parentDir = (parent == '.' || parent == '/') ? '' : parent;
      filesByParent.putIfAbsent(parentDir, () => <int>[]).add(index);
    }

    if (filesByParent.isEmpty) return results;
    final caseSensitive = namesAreCaseSensitive(container);
    for (final group in filesByParent.entries) {
      List<String>? rawList;
      try {
        rawList = await listDirectoryForBrowser(container, group.key);
      } catch (_) {
        rawList = null;
      }
      if (rawList == null) {
        for (final index in group.value) {
          try {
            results[index] =
                await getFileSize(container, entries[index].path) >= 0;
          } catch (error) {
            if (onError == null) rethrow;
            onError(index, error);
          }
        }
        continue;
      }

      final names = <String>{};
      for (final raw in rawList) {
        if (raw.startsWith('System:')) continue;
        final RawEntry entry;
        try {
          entry = RawEntry.parse(raw);
        } on FormatException {
          continue;
        }
        if (entry.isDir) continue;
        names.add(caseSensitive ? entry.name : entry.name.toLowerCase());
      }
      for (final index in group.value) {
        final name = p.posix.basename(entries[index].path);
        results[index] = names.contains(
          caseSensitive ? name : name.toLowerCase(),
        );
      }
    }
    return results;
  }

  Future<int> getMediaFileSize(
    MountedContainer container,
    String fileName,
  ) async {
    if (_isSaf(container)) {
      return getFileSize(container, fileName);
    }
    if (container.isLocalStorage) {
      return _local.getFileSize(container.uri, fileName);
    }
    final result = await _channel.invokeMethod<int>(
      ChannelMethods.getMediaFileSize,
      {'filePath': container.uri, 'fileName': fileName},
    );
    return result ?? 0;
  }

  Future<int> getFolderSize(MountedContainer container, String dirPath) async {
    // SAF trees have no native folder-size call, and the raw file-system
    // backend can't read a content:// URI (it would silently report 0), so
    // sum the listing recursively instead.
    if (_isSaf(container)) return _safFolderSize(container, dirPath);
    if (container.isLocalStorage) {
      return _local.getFolderSize(container.uri, dirPath);
    }
    final result = await _channel.invokeMethod<int>(
      ChannelMethods.getFolderSize,
      {'filePath': container.uri, 'dirPath': dirPath},
    );
    return result ?? 0;
  }

  /// [getFolderSize] as a job the caller can abandon. Plain device storage is
  /// read on a worker isolate and the walk stops when the job is cancelled, so
  /// a scan of a big tree does not keep running after the user has moved on.
  /// Every other source is a single call that cannot be interrupted: cancelling
  /// then only means nobody is waiting for the answer any more.
  ListingJob<int> startFolderSize(MountedContainer container, String dirPath) {
    if (container.isRawLocal) {
      return _local.getFolderSizeJob(container.uri, dirPath);
    }
    return ListingJob<int>.uninterruptible(getFolderSize(container, dirPath));
  }

  Future<int> _safFolderSize(MountedContainer container, String dirPath) async {
    var total = 0;
    final raw = await listDirectory(container, dirPath) ?? const <String>[];
    for (final entry in RawEntry.parseAll(raw)) {
      if (entry.isDir) {
        total += await _safFolderSize(
          container,
          dirPath.isEmpty ? entry.name : '$dirPath/${entry.name}',
        );
      } else {
        total += entry.sizeBytes;
      }
    }
    return total;
  }

  Future<Uint8List?> readFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    int length,
  ) async {
    if (_isSaf(container)) {
      return _channel.invokeMethod<Uint8List>(ChannelMethods.safReadFileChunk, {
        'treeUri': container.uri,
        'filePath': fileName,
        'offset': offset,
        'length': length,
      });
    }
    if (container.isLocalStorage) {
      return _local.readFileChunk(container.uri, fileName, offset, length);
    }
    final result = await _channel
        .invokeMethod<Uint8List>(ChannelMethods.readFileChunk, {
          'filePath': container.uri,
          'fileName': fileName,
          'offset': offset,
          'length': length,
        });
    return result;
  }

  Future<Uint8List?> readMediaFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    int length,
  ) async {
    if (_isSaf(container)) {
      const maxChunk = 4 * 1024 * 1024; // 4 MB chunk ceiling
      if (length <= maxChunk) {
        return readFileChunk(container, fileName, offset, length);
      }

      // Stream large media in safe 4 MB chunks to avoid JVM heap spikes
      final builder = BytesBuilder(copy: false);
      var curOffset = offset;
      final endOffset = offset + length;
      while (curOffset < endOffset) {
        final toRead = (endOffset - curOffset > maxChunk)
            ? maxChunk
            : endOffset - curOffset;
        final chunk = await readFileChunk(
          container,
          fileName,
          curOffset,
          toRead,
        );
        if (chunk == null || chunk.isEmpty) break;
        builder.add(chunk);
        curOffset += chunk.length;
      }
      final bytes = builder.takeBytes();
      return bytes.isNotEmpty ? bytes : null;
    }
    if (container.isLocalStorage) {
      return _local.readFileChunk(container.uri, fileName, offset, length);
    }
    final result = await _channel
        .invokeMethod<Uint8List>(ChannelMethods.readMediaFileChunk, {
          'filePath': container.uri,
          'fileName': fileName,
          'offset': offset,
          'length': length,
        });
    return result;
  }

  /// For local storage, the native handler reads the real file directly
  /// instead of going through a vault session -- the same `isLocalStorage`
  /// bypass [getVideoThumbnail] already relies on (see
  /// `ThumbnailHandlers.runImageThumbnail` on the Kotlin side). This keeps
  /// the returned bytes real, small JPEGs either way. Full-screen callers
  /// may request an alpha-preserving WebP; previously local
  /// storage was decoded via `dart:ui` instead, which can only emit PNG
  /// and silently failed `ThumbnailCacheService`'s JPEG-only validation,
  /// so local thumbnails were never actually cached at any tier.
  Future<Uint8List?> getImageThumbnail(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
    bool preserveAlpha = false,
  }) async {
    try {
      final Uint8List? bytes = await _channel
          .invokeMethod<Uint8List>(ChannelMethods.getImageThumbnail, {
            'filePath': container.uri,
            'fileName': fileName,
            'targetSize': targetSize,
            'quality': quality,
            'preserveAlpha': preserveAlpha,
            'isLocalStorage': container.isLocalStorage,
          });
      return bytes;
    } catch (e) {
      logSwallowed('getImageThumbnail', e, expected: true);
      return null;
    }
  }

  /// Same native call as [getImageThumbnail], but for the two failures a
  /// caller can do something about it reports them instead of folding them
  /// into `null`: [ImagePreviewUnavailableReason.tooLarge] (the source is too
  /// big to decode at all) and [ImagePreviewUnavailableReason.outOfMemory].
  /// Every other failure still returns `null`, exactly like
  /// [getImageThumbnail].
  Future<Uint8List?> getImageThumbnailOrThrow(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
    bool preserveAlpha = false,
  }) async {
    final sentAtMs = PerfTrace.enabled
        ? DateTime.now().millisecondsSinceEpoch
        : 0;
    final t0 = PerfTrace.begin();
    try {
      final bytes = await _channel
          .invokeMethod<Uint8List>(ChannelMethods.getImageThumbnail, {
            'filePath': container.uri,
            'fileName': fileName,
            'targetSize': targetSize,
            'quality': quality,
            'preserveAlpha': preserveAlpha,
            'isLocalStorage': container.isLocalStorage,
            if (sentAtMs != 0) 'sentAtMs': sentAtMs,
          });
      if (t0 != 0) {
        final done = PerfTrace.begin();
        if (done - t0 >= 250000) {
          final dot = fileName.lastIndexOf('.');
          final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
          PerfTrace.sink('SLOW thumb.channel_img ext=$ext us=${done - t0}');
        }
      }
      return bytes;
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'IMAGE_TOO_LARGE':
          throw const ImagePreviewUnavailableException(
            ImagePreviewUnavailableReason.tooLarge,
          );
        case 'OUT_OF_MEMORY':
          throw const ImagePreviewUnavailableException(
            ImagePreviewUnavailableReason.outOfMemory,
          );
      }
      logSwallowed('getImageThumbnailOrThrow', e, expected: true);
      return null;
    } catch (e) {
      logSwallowed('getImageThumbnailOrThrow', e, expected: true);
      return null;
    }
  }

  /// Generates a size-limited thumbnail from an app-private local file.
  /// Used for archive entries after native extraction has streamed them to a
  /// temporary file, so a large source image never crosses the method channel
  /// as a full byte array.
  Future<Uint8List?> getImageThumbnailFromLocalPath(
    String sourcePath, {
    int targetSize = 180,
    int quality = 70,
  }) async {
    try {
      return await _channel
          .invokeMethod<Uint8List>(ChannelMethods.getImageThumbnail, {
            'filePath': sourcePath,
            'fileName': sourcePath,
            'targetSize': targetSize,
            'quality': quality,
            'isLocalStorage': true,
          });
    } catch (e) {
      logSwallowed('getImageThumbnailFromLocalPath', e, expected: true);
      return null;
    }
  }

  /// Generates a size-limited video thumbnail from an app-private local file.
  /// Used for archive entries after native extraction has streamed them to a
  /// temporary file.
  Future<Uint8List?> getVideoThumbnailFromLocalPath(
    String sourcePath, {
    int quality = 60,
    int targetSize = 180,
    int? timeUs,
    String? strategy,
    double? framePosition,
  }) async {
    try {
      final Uint8List? bytes = await _channel
          .invokeMethod<Uint8List>(ChannelMethods.getVideoThumbnail, {
            'filePath': sourcePath,
            'fileName': sourcePath,
            'quality': quality,
            'targetSize': targetSize,
            'isLocalStorage': true,
            'strategy':
                strategy ?? VideoThumbnailDefaults.strategy.name,
            'framePosition':
                framePosition ??
                VideoThumbnailDefaults.framePosition,
            'timeUs': ?timeUs,
          });
      return bytes;
    } catch (e) {
      logSwallowed('getVideoThumbnailFromLocalPath', e, expected: true);
      return null;
    }
  }

  /// Same as [getVideoThumbnailFromLocalPath], but also returns the source
  /// frame's pre-downscale width/height.
  Future<ThumbnailWithSize?> getVideoThumbnailFromLocalPathWithSize(
    String sourcePath, {
    int quality = 60,
    int targetSize = 180,
    String? strategy,
    double? framePosition,
  }) async {
    try {
      final result = await _channel
          .invokeMethod(ChannelMethods.getVideoThumbnailWithSize, {
            'filePath': sourcePath,
            'fileName': sourcePath,
            'quality': quality,
            'targetSize': targetSize,
            'isLocalStorage': true,
            'strategy':
                strategy ?? VideoThumbnailDefaults.strategy.name,
            'framePosition':
                framePosition ??
                VideoThumbnailDefaults.framePosition,
          });
      return ThumbnailWithSize.fromChannelResult(result);
    } catch (e) {
      logSwallowed('getVideoThumbnailFromLocalPathWithSize', e, expected: true);
      return null;
    }
  }

  /// See [getImageThumbnail]'s doc comment re: the `isLocalStorage`
  /// bypass. Still reports the real decoded pixel size for local storage,
  /// same as it always has for vault content, so masonry-layout tiles
  /// size correctly before the image itself has loaded.
  Future<ThumbnailWithSize?> getImageThumbnailWithSize(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
  }) async {
    try {
      final result = await _channel
          .invokeMethod(ChannelMethods.getImageThumbnailWithSize, {
            'filePath': container.uri,
            'fileName': fileName,
            'targetSize': targetSize,
            'quality': quality,
            'isLocalStorage': container.isLocalStorage,
          });
      return ThumbnailWithSize.fromChannelResult(result);
    } on PlatformException catch (e) {
      // Same contract as [getImageThumbnailOrThrow]: a deliberate refusal is
      // reported, not folded into `null`, so callers don't go and decode the
      // image some other, unguarded way.
      switch (e.code) {
        case 'IMAGE_TOO_LARGE':
          throw const ImagePreviewUnavailableException(
            ImagePreviewUnavailableReason.tooLarge,
          );
        case 'OUT_OF_MEMORY':
          throw const ImagePreviewUnavailableException(
            ImagePreviewUnavailableReason.outOfMemory,
          );
      }
      logSwallowed('getImageThumbnailWithSize', e, expected: true);
      return null;
    } catch (e) {
      logSwallowed('getImageThumbnailWithSize', e, expected: true);
      return null;
    }
  }

  /// Upright pixel size of each of [fileNames] (paths inside [container]) from
  /// the image headers alone -- no thumbnail is decoded or cached. One entry
  /// per requested name, in order; null where the size could not be read (not
  /// an image the device can parse, unreadable, SAF-backed browsing).
  ///
  /// This is what lets the gallery lay a folder out with the right tile shapes
  /// before any thumbnail exists. Keep batches modest: the native side runs one
  /// batch as a single task on the thumbnail executor.
  Future<List<({int width, int height})?>> probeImageDimensions(
    MountedContainer container,
    List<String> fileNames,
  ) async {
    if (fileNames.isEmpty) return const [];
    try {
      final result = await _channel
          .invokeMethod<Object?>(ChannelMethods.probeImageDimensions, {
            'filePath': container.uri,
            'fileNames': fileNames,
            'isLocalStorage': container.isLocalStorage,
          });
      if (result is! List || result.length < fileNames.length * 2) {
        return List.filled(fileNames.length, null);
      }
      return [
        for (var i = 0; i < fileNames.length; i++)
          () {
            final w = result[i * 2];
            final h = result[i * 2 + 1];
            if (w is int && h is int && w > 0 && h > 0) {
              return (width: w, height: h);
            }
            return null;
          }(),
      ];
    } catch (e) {
      logSwallowed('probeImageDimensions', e, expected: true);
      return List.filled(fileNames.length, null);
    }
  }

  /// Extracts an APK's own launcher icon via `PackageManager` on the
  /// native side -- full adaptive-icon compositing included, since it's
  /// the OS's own icon-resolution code doing the work, not a hand-rolled
  /// parser. See `ThumbnailHandlers.handleGetApkIcon`'s doc comment for
  /// why that's necessary (and how it still works for a real vault, which
  /// has no on-disk file for `PackageManager` to open directly) and
  /// `apk_icon_support.dart` for the manual-parsing fallback this is
  /// preferred over.
  ///
  /// Returns `null` on any failure -- no `android:icon` on the APK, a
  /// corrupt/unreadable archive, or any other native-side error -- so
  /// callers should treat `null` exactly like a thrown
  /// `ApkIconUnavailable`.
  Future<Uint8List?> getApkIcon(
    MountedContainer container,
    String fileName, {
    int targetSize = 192,
  }) async {
    try {
      return await _channel.invokeMethod<Uint8List>(ChannelMethods.getApkIcon, {
        'filePath': container.uri,
        'fileName': fileName,
        'targetSize': targetSize,
        'isLocalStorage': container.isLocalStorage,
      });
    } catch (e) {
      logSwallowed('getApkIcon', e, expected: true);
      return null;
    }
  }

  /// Encodes raw pixels as a lossy image file (`'jpeg'` or `'webp'`) with the
  /// platform's own encoder. `dart:ui` can only produce PNG, which is several
  /// times larger than the JPEG/WebP photo an edit started from.
  ///
  /// [rgba] must be `width * height * 4` bytes of premultiplied RGBA - what
  /// `ui.Image.toByteData(format: ui.ImageByteFormat.rawRgba)` returns.
  /// [quality] is the starting quality (1-100). If [maxBytes] is positive the
  /// native side lowers the quality step by step until the result fits (down
  /// to a floor), so an image that lost pixels cannot come out larger than
  /// the share of the original it kept; it is best effort, not a hard limit.
  ///
  /// Returns `null` on any failure so the caller can surface a save error
  /// rather than write something in a different format than the file name
  /// promises.
  Future<Uint8List?> encodeImage({
    required Uint8List rgba,
    required int width,
    required int height,
    required String format,
    int quality = 92,
    int maxBytes = 0,
  }) async {
    try {
      return await _channel
          .invokeMethod<Uint8List>(ChannelMethods.encodeImage, {
            'rgba': rgba,
            'width': width,
            'height': height,
            'format': format,
            'quality': quality,
            'maxBytes': maxBytes,
          });
    } catch (e) {
      logSwallowed('encodeImage', e);
      return null;
    }
  }

  /// Every listing passes through here, so this is where each file's size and
  /// modified time are noted for the thumbnail cache (see
  /// [ThumbnailStampRegistry]). Tiles, category and gallery views all get their
  /// files from a listing, so a thumbnail is always looked up after its file's
  /// stamp was recorded.
  Future<List<String>?> listDirectory(
    MountedContainer container,
    String dirPath, {
    bool refresh = false,
  }) async {
    final raw = await _listDirectoryRaw(container, dirPath, refresh: refresh);
    if (raw != null && raw.isNotEmpty) {
      _noteChangedFiles(
        container,
        ThumbnailStampRegistry.recordWire(container.uri, dirPath, raw),
      );
    }
    return raw;
  }

  /// A file whose size or modified time differs from what the last listing
  /// reported has new content: tell live thumbnail tiles to fetch it again
  /// (the cache itself already treats the new stamp as a miss). Bounded, so
  /// a folder where everything changed at once cannot flood the listeners.
  void _noteChangedFiles(MountedContainer container, List<String> changed) {
    const maxSignals = 256;
    final n = changed.length < maxSignals ? changed.length : maxSignals;
    for (var i = 0; i < n; i++) {
      ThumbnailRefreshSignal.invalidate(container, changed[i]);
    }
  }

  Future<List<String>?> _listDirectoryRaw(
    MountedContainer container,
    String dirPath, {
    bool refresh = false,
  }) async {
    final isSaf = _isSaf(container);
    VeLog.d(
      'VaultFileIoApi',
      'listDirectory: volId=${container.volId}, isSaf=$isSaf, isLocalStorage=${container.isLocalStorage}, uri=${container.uri}, dirPath="$dirPath"',
    );

    if (isSaf) {
      try {
        final safT0 = PerfTrace.begin();
        final rawList = await _channel.invokeMethod(
          ChannelMethods.safListDirectory,
          {'treeUri': container.uri, 'dirPath': dirPath, 'refresh': refresh},
        );
        PerfTrace.end('io.list.saf.channel', safT0, slowMs: 150);
        VeLog.d(
          'VaultFileIoApi',
          'safListDirectory response item count: ${rawList?.length}',
        );
        if (rawList == null) return const [];
        final list = rawList as List;
        if (list.isEmpty) return const [];
        if (list.first is String) {
          return list.cast<String>();
        }
        final items = list.map((it) {
          final m = it as Map;
          final name = m['name'] as String? ?? '';
          final isDir = m['isDir'] as bool? ?? false;
          final size = (m['size'] as num?)?.toInt() ?? 0;
          final mod = (m['lastModified'] as num?)?.toInt() ?? 0;
          return RawEntry(
            name: name,
            isDir: isDir,
            sizeBytes: size,
            modifiedSecs: mod,
          ).raw;
        }).toList();
        return items;
      } catch (e) {
        VeLog.w('VaultFileIoApi', 'safListDirectory error: $e', e);
        return const [];
      }
    }
    if (container.isLocalStorage) {
      return _local.listDirectory(container.uri, dirPath, refresh: refresh);
    }
    final perfT0 = PerfTrace.begin();
    final result = await _channel.invokeMethod<List<Object?>>(
      ChannelMethods.listDirectory,
      {'filePath': container.uri, 'dirPath': dirPath, 'refresh': refresh},
    );
    PerfTrace.end('io.list.vault.channel', perfT0, slowMs: 150);
    return result?.cast<String>();
  }

  /// Directory entries for the interactive browser. Unlike [listDirectory],
  /// this merges supported symbolic links into the visible listing. It is not
  /// used by scanners, sync or export code, which must keep links as separate
  /// nodes and must not recurse through them.
  Future<List<String>?> listDirectoryForBrowser(
    MountedContainer container,
    String dirPath, {
    bool refresh = false,
  }) async {
    if (!mayHaveVaultSymbolicLinks(container)) {
      return listDirectory(container, dirPath, refresh: refresh);
    }

    // The symlink lookup does not depend on the listing, so start both at
    // once instead of paying a second channel round trip (and a second
    // executor hop) after the first one returns. [listVaultSymlinks] never
    // throws, so a failing listing cannot leave an unhandled error behind.
    //
    // A refresh is the exception: that listing first drops the native
    // directory cache (under the volume's write lock), and the symlink read
    // should see the state after that, so it stays sequential.
    final Future<List<VaultSymlink>>? linksInFlight = refresh
        ? null
        : listVaultSymlinks(container, dirPath);
    final entries = await listDirectory(container, dirPath, refresh: refresh);
    if (entries == null) return entries;
    final perfT0 = PerfTrace.begin();
    final links =
        await (linksInFlight ?? listVaultSymlinks(container, dirPath));
    PerfTrace.end('io.list.vault.symlinks_wait', perfT0, slowMs: 100);
    if (links.isEmpty) return entries;
    final merged = List<String>.of(entries);
    for (final link in links) {
      final isDirectory = link.isDir;
      merged.add(
        '${isDirectory ? 'LD' : 'L'}|${isDirectory ? 0 : link.targetBytes}|${link.modifiedSecs}|${link.name}',
      );
    }
    return merged;
  }

  /// [listDirectoryForBrowser], already parsed into entries.
  ///
  /// Plain device storage hands back the entries it already built, so it skips
  /// formatting each one into a wire string and parsing it again; every other
  /// source is parsed here in one pass that also notes `System:TRUNCATED`.
  /// Null means the listing failed (same as [listDirectoryForBrowser]).
  Future<ParsedDirectoryListing?> listDirectoryEntriesForBrowser(
    MountedContainer container,
    String dirPath, {
    bool refresh = false,
  }) async {
    if (!_isSaf(container) && container.isLocalStorage) {
      final localT0 = PerfTrace.begin();
      final entries = await _local.listDirectoryEntries(
        container.uri,
        dirPath,
        refresh: refresh,
      );
      PerfTrace.end('io.list.local', localT0, slowMs: 150);
      _noteChangedFiles(
        container,
        ThumbnailStampRegistry.recordEntries(container.uri, dirPath, entries),
      );
      // The repository returns an UnmodifiableListView replaced on refresh,
      // avoiding a 40k-element array copy on the UI thread.
      return ParsedDirectoryListing(entries, preSortedByNameAsc: true);
    }
    final raw = await listDirectoryForBrowser(
      container,
      dirPath,
      refresh: refresh,
    );
    if (raw == null) return null;
    final perfT0 = PerfTrace.begin();
    final listing = ParsedDirectoryListing.fromWire(raw);
    PerfTrace.end('io.list.parse', perfT0, slowMs: 30);
    return listing;
  }

  /// [listDirectoryEntriesForBrowser] as a job the caller can abandon, with
  /// progress for folders that take long to read.
  ///
  /// Plain device storage reads big folders slowly (Android's storage layer
  /// costs about 0.1 ms per entry, so 40,000 files take several seconds), so
  /// there [onPartial] receives a few growing, name-sorted snapshots while the
  /// folder is still being read, and the job's result is the finished listing.
  /// Every other source is a single native call that cannot be interrupted or
  /// reported on part-way: its job just completes with the listing, and
  /// [onPartial] is never called. Null means the listing failed or the job was
  /// cancelled; the caller tells them apart by whether it still wanted it.
  ListingJob<ParsedDirectoryListing> startDirectoryListingForBrowser(
    MountedContainer container,
    String dirPath, {
    bool refresh = false,
    void Function(List<RawEntry> partial)? onPartial,
  }) {
    if (!_isSaf(container) && container.isLocalStorage) {
      final localT0 = PerfTrace.begin();
      return _local
          .listDirectoryProgressive(
            container.uri,
            dirPath,
            refresh: refresh,
            onPartial: onPartial,
          )
          // The worker already pre-sorted in natural-name order; the repository
          // list is unmodifiable and the browser only ever reads it.
          .map((entries) {
            PerfTrace.end('io.list.local', localT0, slowMs: 150);
            _noteChangedFiles(
              container,
              ThumbnailStampRegistry.recordEntries(
                container.uri,
                dirPath,
                entries,
              ),
            );
            return ParsedDirectoryListing(entries, preSortedByNameAsc: true);
          });
    }
    return ListingJob<ParsedDirectoryListing>.uninterruptible(
      listDirectoryEntriesForBrowser(container, dirPath, refresh: refresh),
    );
  }

  /// The symbolic links of one folder in a supported vault/container.
  /// Deliberately separate from [listDirectory] so generic scanners, sync and
  /// export never mistake link targets for regular file content.
  Future<List<VaultSymlink>> listVaultSymlinks(
    MountedContainer container,
    String dirPath,
  ) async {
    if (_isSaf(container) ||
        container.isLocalStorage ||
        !mayHaveVaultSymbolicLinks(container)) {
      return const [];
    }
    try {
      final result = await _channel.invokeMethod<List<Object?>>(
        ChannelMethods.listVaultSymlinks,
        {'filePath': container.uri, 'dirPath': dirPath},
      );
      return (result ?? const <Object?>[])
          .whereType<String>()
          .map(VaultSymlink.tryParse)
          .whereType<VaultSymlink>()
          .toList(growable: false);
    } catch (e) {
      logSwallowed('listVaultSymlinks', e, expected: true);
      return const [];
    }
  }

  /// Creates a symbolic link at [path] pointing to [target] in a supported
  /// vault/container. Cryptomator keeps its encrypted target representation;
  /// native ext/NTFS targets must be relative and remain inside the container.
  /// Unsupported filesystems, SAF and local storage return false without a
  /// platform call. Like [createDirectory], channel failures are not swallowed.
  Future<bool> createVaultSymlink(
    MountedContainer container,
    String path,
    String target,
  ) async {
    if (_isSaf(container) ||
        container.isLocalStorage ||
        !supportsVaultSymbolicLinks(container)) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.createVaultSymlink,
      {'filePath': container.uri, 'path': path, 'target': target},
    );
    return result ?? false;
  }

  /// Where the link at [path] points (never followed), or null if it is not a readable link.
  Future<String?> readVaultSymlink(
    MountedContainer container,
    String path,
  ) async {
    if (_isSaf(container) ||
        container.isLocalStorage ||
        !mayHaveVaultSymbolicLinks(container)) {
      return null;
    }
    try {
      return await _channel.invokeMethod<String>(
        ChannelMethods.readVaultSymlink,
        {'filePath': container.uri, 'path': path},
      );
    } catch (e) {
      logSwallowed('readVaultSymlink', e, expected: true);
      return null;
    }
  }

  /// Same no-follow query as [readVaultSymlink], but preserves channel errors.
  /// Atomic writes use this form so an unreadable link is never mistaken for
  /// an ordinary file and accidentally replaced.
  Future<String?> readVaultSymlinkStrict(
    MountedContainer container,
    String path,
  ) {
    if (_isSaf(container) ||
        container.isLocalStorage ||
        !mayHaveVaultSymbolicLinks(container)) {
      return Future<String?>.value(null);
    }
    return _channel.invokeMethod<String>(ChannelMethods.readVaultSymlink, {
      'filePath': container.uri,
      'path': path,
    });
  }

  /// Where [path] really is: every link in it is followed, whether it sits in the middle of the path or (with
  /// [followLast]) is its last name, so the result is a chain of ordinary folders. A relative link target is
  /// applied from the folder the link physically lives in, so a target built from the path as the browser shows
  /// it (which may pass through a folder link of a different depth) can point somewhere else, or past the
  /// container root; this gives the path to build it from.
  ///
  /// Fails closed: null when the answer is not certain: an absolute, empty or Windows-style target, a `..` that
  /// would leave the container, a loop or a chain over 40 hops, or a link that cannot be read. (The native
  /// engines resolve some of those differently, e.g. Cryptomator clamps `..` at the root, so null here only
  /// means "do not build a target from this".) Containers that cannot hold links are answered without asking
  /// the platform anything.
  Future<String?> resolveVaultPhysicalPath(
    MountedContainer container,
    String path, {
    bool followLast = true,
  }) async {
    final canHaveLinks =
        !_isSaf(container) &&
        !container.isLocalStorage &&
        supportsVaultSymbolicLinks(container);
    final pending = path.split('/').where((s) => s.isNotEmpty).toList();
    final resolved = <String>[];
    var hops = 0;
    while (pending.isNotEmpty) {
      final segment = pending.removeAt(0);
      if (segment == '.') continue;
      if (segment == '..') {
        if (resolved.isEmpty) return null;
        resolved.removeLast();
        continue;
      }
      final isLast = pending.every((s) => s == '.');
      if (!canHaveLinks || (isLast && !followLast)) {
        resolved.add(segment);
        continue;
      }
      final String? target;
      try {
        target = await readVaultSymlinkStrict(
          container,
          [...resolved, segment].join('/'),
        );
      } catch (_) {
        return null;
      }
      if (target == null) {
        resolved.add(segment);
        continue;
      }
      if (++hops > 40) return null;
      if (target.isEmpty ||
          target.startsWith('/') ||
          target.contains('\\') ||
          target.contains('\u0000')) {
        return null;
      }
      // Relative to the link's own parent folder, which is exactly [resolved] right now.
      pending.insertAll(0, target.split('/').where((s) => s.isNotEmpty));
    }
    return resolved.join('/');
  }

  /// Resolves [path] through any chain of symbolic links and returns the final
  /// container-relative target path. Returns null when [path] is not a link,
  /// a link is unreadable, a target is absolute/outside the container, or a
  /// loop/overlong chain is encountered. A dangling final target is returned
  /// after at least one link was followed, matching normal open-with-create
  /// semantics (the caller may create that target if its parent exists).
  Future<String?> resolveVaultSymlinkTargetPath(
    MountedContainer container,
    String path, {
    String? firstTarget,
    bool strict = false,
  }) async {
    var currentPath = p.posix.normalize(path);
    final visited = <String>{};
    var followedLink = false;

    for (var hop = 0; hop < 40; hop++) {
      if (!visited.add(currentPath)) return null;
      final String? target;
      if (hop == 0 && firstTarget != null) {
        target = firstTarget;
      } else if (strict) {
        target = await readVaultSymlinkStrict(container, currentPath);
      } else {
        target = await readVaultSymlink(container, currentPath);
      }
      if (target == null || target.isEmpty) {
        return followedLink ? currentPath : null;
      }
      followedLink = true;
      if (p.posix.isAbsolute(target)) return null;
      final resolved = p.posix.normalize(
        p.posix.join(p.posix.dirname(currentPath), target),
      );
      if (resolved == '..' ||
          resolved.startsWith('../') ||
          p.posix.isAbsolute(resolved)) {
        return null;
      }
      currentPath = resolved;
    }
    return null;
  }

  /// How many entries of [dirPath] exist on disk but are not listed (sync-conflict copies, names that no
  /// longer decrypt). -1 when unknown (not a Cryptomator vault, or the call failed).
  Future<int> hiddenEntryCount(
    MountedContainer container,
    String dirPath,
  ) async {
    if (_isSaf(container) || container.isLocalStorage) return -1;
    try {
      return await _channel.invokeMethod<int>(
            ChannelMethods.getHiddenEntryCount,
            {'filePath': container.uri, 'dirPath': dirPath},
          ) ??
          -1;
    } catch (e) {
      logSwallowed('getHiddenEntryCount', e, expected: true);
      return -1;
    }
  }

  /// Strict readability probe used by scheduled sync before an empty
  /// listing is allowed to influence deletion decisions.
  Future<bool> canListDirectory(
    MountedContainer container,
    String dirPath,
  ) async {
    if (_isSaf(container)) {
      try {
        return await _channel.invokeMethod<bool>(
              ChannelMethods.safCanListDirectory,
              {'treeUri': container.uri, 'dirPath': dirPath},
            ) ??
            false;
      } catch (_) {
        return false;
      }
    }
    if (container.isLocalStorage) {
      return _local.canListDirectory(container.uri, dirPath);
    }
    try {
      return await listDirectory(container, dirPath, refresh: true) != null;
    } catch (_) {
      return false;
    }
  }

  /// Resolves standard Android file/tree document URIs to their backing
  /// storage path. Used only to exclude a selected vault's ciphertext when
  /// syncing a wider local-storage root.
  Future<String?> resolveRawStoragePath(String uri) async {
    if (uri.startsWith('/')) return uri;
    try {
      return await _channel.invokeMethod<String>(
        ChannelMethods.resolveRawStoragePath,
        {'uri': uri},
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> createDirectory(
    MountedContainer container,
    String dirPath,
  ) async {
    if (_isSaf(container)) {
      final segments = dirPath.split('/').where((s) => s.isNotEmpty).toList();
      final dirName = segments.isEmpty ? 'New Folder' : segments.last;
      final parentPath = segments.length > 1
          ? segments.sublist(0, segments.length - 1).join('/')
          : '';
      final res = await _channel.invokeMethod<bool>(
        ChannelMethods.safCreateDirectory,
        {
          'treeUri': container.uri,
          'parentPath': parentPath,
          'dirName': dirName,
        },
      );
      return res ?? false;
    }
    if (container.isLocalStorage) {
      return _local.createDirectory(container.uri, dirPath);
    }
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.createDirectory,
      {'filePath': container.uri, 'dirPath': dirPath},
    );
    return result ?? false;
  }

  Future<bool> renameFile(
    MountedContainer container,
    String oldPath,
    String newPath,
  ) async {
    if (_isSaf(container)) {
      final newName = newPath.contains('/') ? newPath.split('/').last : newPath;
      final res = await _channel.invokeMethod<bool>(
        ChannelMethods.safRenameFile,
        {'treeUri': container.uri, 'filePath': oldPath, 'newName': newName},
      );
      return res ?? false;
    }
    if (container.isLocalStorage) {
      return _local.renameFile(container.uri, oldPath, newPath);
    }
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.renameFile,
      {'filePath': container.uri, 'oldPath': oldPath, 'newPath': newPath},
    );
    return result ?? false;
  }

  /// Moves an entry to another folder in the same SAF tree. Returns false
  /// when the document provider cannot move it, so callers can copy and delete.
  Future<bool> moveSafEntry(
    MountedContainer container,
    String oldPath,
    String newPath,
  ) async {
    if (!_isSaf(container)) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.safMoveFile,
        {'treeUri': container.uri, 'sourcePath': oldPath, 'destPath': newPath},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('safMoveFile', e, expected: true);
      return false;
    }
  }

  /// Unlike every other method in this class, this one used to skip the
  /// `isLocalStorage` check entirely and always hit the native channel --
  /// which has no session for Local Storage's sentinel volId, so the call
  /// silently failed (caught below) whenever either side was Local
  /// Storage. That sent every such transfer down
  /// `FileOperationService._copyFile`'s slow fallback: a
  /// readFileChunk+writeFileChunk round trip per chunk, each of which also
  /// reopens/seeks/closes the file on the Local Storage side (see
  /// [LocalFileIoBackend]) -- versus the single native call "import via
  /// the picker" uses for the same raw-file-into-vault case
  /// (writeBackFile, below), which is why that felt so much faster.
  ///
  /// Fixed by reusing those same raw-absolute-path primitives whenever a
  /// real absolute path is available on one side: [writeBackFile] handles
  /// Local Storage -> vault *and* Local Storage -> Local Storage in one
  /// call (it already special-cases a Local Storage destination itself),
  /// and [decryptFile] handles vault -> Local Storage. Both are still a
  /// single native/OS-level call instead of a chunked loop.
  ///
  /// [opId] is threaded through to both so folder-vault formats
  /// (gocryptfs/Cryptomator/CryFS) still get smooth CopyProgressBridge
  /// progress here, same as a real vault<->vault copy -- their native
  /// writeBackFile/extractFile already support opId-based chunk progress
  /// (used by the copyFileViaBackend extract+writeback path), just not
  /// with the right byte-accounting for a single-pass call until now (see
  /// their `singlePass` param). Raw disk-image formats (VeraCrypt/LUKS/
  /// BitLocker/VHD) are a partial exception: writeBackFile there reports
  /// through ImportProgressBridge instead (nothing here listens to it, so
  /// no visible progress, though it's harmless), and extractFile has no
  /// per-chunk hook at all. Either way the file itself still transfers via
  /// one fast native/OS call -- only the progress *bar*, not the *speed*,
  /// is coarser for those two raw-disk-image cases. Callers that care
  /// (see `FileOperationService._copyFile`) should credit the file's
  /// bytes in one shot on success for exactly those cases, since nothing
  /// will stream in via CopyProgressBridge for them.
  Future<bool> copyFile(
    MountedContainer src,
    String srcPath,
    MountedContainer dest,
    String destPath, {
    int opId = 0,
  }) async {
    // Vault bytes must be streamed sequentially into cloud SAF providers.
    // Their document descriptors often do not support the random-access
    // `rw` writes used by writeFileChunk.
    if (dest.isSafStorage && !src.isLocalStorage) {
      try {
        final copied = await _channel
            .invokeMethod<bool>(ChannelMethods.safCopyVaultFile, {
              'srcVolId': src.volId,
              'srcPath': srcPath,
              'destTreeUri': dest.uri,
              'destPath': destPath,
              'opId': opId,
            });
        return copied ?? false;
      } catch (e) {
        logSwallowed('safCopyVaultFile', e, expected: true);
        return false;
      }
    }

    // Fast native SAF copy
    if (src.isSafStorage || dest.isSafStorage) {
      // The native copy only understands SAF trees and plain file-system
      // paths. Given a vault on the other side it would treat the vault's URI
      // as a file path, so report "not handled" and let the caller stream the
      // file in chunks instead.
      final other = src.isSafStorage ? dest : src;
      if (!other.isLocalStorage) return false;
      try {
        final res = await _channel
            .invokeMethod<bool>(ChannelMethods.safCopyFile, {
              'srcTreeUri': src.isSafStorage ? src.uri : null,
              'srcPath': src.isSafStorage
                  ? srcPath
                  : _local.resolve(src.uri, srcPath),
              'destTreeUri': dest.isSafStorage ? dest.uri : null,
              'destPath': dest.isSafStorage
                  ? destPath
                  : _local.resolve(dest.uri, destPath),
            });
        return res ?? false;
      } catch (e) {
        logSwallowed('safCopyFile', e, expected: true);
        return false;
      }
    }
    if (src.isLocalStorage) {
      return writeBackFile(
        dest,
        destPath,
        _local.resolve(src.uri, srcPath),
        opId: opId,
      );
    }
    if (dest.isLocalStorage) {
      return decryptFile(
        src,
        srcPath,
        _local.resolve(dest.uri, destPath),
        opId: opId,
      );
    }
    try {
      final ok = await _channel.invokeMethod<bool>(ChannelMethods.copyFile, {
        'srcUri': src.uri,
        'srcPath': srcPath,
        'destUri': dest.uri,
        'destPath': destPath,
        'opId': opId,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Canonical absolute path of [path] inside [container] on the device's
  /// real filesystem, or null when there is none (a vault, or a cloud /
  /// virtual Document Provider).
  ///
  /// This is how two *different* mounts of one physical folder -- e.g. a
  /// folder added as a SAF storage location while the same folder is also
  /// reachable through plain Local Storage -- are recognised as the same
  /// place. Comparing volIds or URIs can't: they differ by construction.
  Future<String?> getRealPath(
    MountedContainer container, [
    String path = '',
  ]) async {
    if (!container.isLocalStorage) return null;
    try {
      return await _channel
          .invokeMethod<String>(ChannelMethods.safGetRealPath, {
            'treeUri': container.isSafStorage ? container.uri : null,
            'path': container.isSafStorage
                ? path
                : _local.resolve(container.uri, path),
          });
    } catch (e) {
      logSwallowed('getRealPath', e, expected: true);
      return null;
    }
  }

  Future<void> cancelCopy(int opId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelCopy, {'opId': opId});
    } catch (e) {
      logSwallowed('cancelCopy', e, expected: true);
    }
  }

  /// Called once a whole copy/move [FileOperation] finishes (success,
  /// failure, or cancellation) -- NOT per file. Clears CopyCancellation
  /// and CopyProgressBridge's native-side state for this opId; clearing
  /// mid-operation would incorrectly "un-cancel" other items still
  /// copying under the same shared opId (see CopyProgressBridge.flushPending
  /// for the per-file equivalent, which copyFile already triggers on its
  /// own after each native call returns).
  Future<void> clearCopyState(int opId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.clearCopyState, {
        'opId': opId,
      });
    } catch (e) {
      logSwallowed('clearCopyState', e, expected: true);
    }
  }

  Future<bool> writeFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    Uint8List data,
  ) async {
    if (_isSaf(container)) {
      final res = await _channel
          .invokeMethod<bool>(ChannelMethods.safWriteFileChunk, {
            'treeUri': container.uri,
            'filePath': fileName,
            'offset': offset,
            'data': data,
          });
      return res ?? false;
    }
    if (container.isLocalStorage) {
      return _local.writeFileChunk(container.uri, fileName, offset, data);
    }
    final result = await _channel
        .invokeMethod<bool>(ChannelMethods.writeFileChunk, {
          'filePath': container.uri,
          'fileName': fileName,
          'offset': offset,
          'data': data,
        });
    return result ?? false;
  }

  /// Commits a completed write sequence. Folder-based vault engines need
  /// this explicit flush; block-based engines treat it as a no-op -- so
  /// does plain local storage, which has nothing to flush either.
  Future<bool> finishWrite(MountedContainer container, String fileName) async {
    if (container.isLocalStorage) return true;
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.finishWrite,
        {'volId': container.volId, 'path': fileName},
      );
      return success ?? true;
    } catch (e) {
      logSwallowed('finishWrite', e);
      return true;
    }
  }

  Future<bool> deleteFile(MountedContainer container, String fileName) async {
    if (_isSaf(container)) {
      final res = await _channel.invokeMethod<bool>(
        ChannelMethods.safDeleteFile,
        {'treeUri': container.uri, 'filePath': fileName},
      );
      return res ?? false;
    }
    if (container.isLocalStorage) {
      return _local.deleteFile(container.uri, fileName);
    }
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.deleteFile,
      {'filePath': container.uri, 'fileName': fileName},
    );
    return result ?? false;
  }

  Future<bool> setLastModifiedTime(
    MountedContainer container,
    String fileName,
    int epochSeconds,
  ) async {
    if (container.isLocalStorage) {
      return _local.setLastModifiedTime(container.uri, fileName, epochSeconds);
    }
    final result = await _channel.invokeMethod<bool>(
      ChannelMethods.setLastModifiedTime,
      {
        'filePath': container.uri,
        'fileName': fileName,
        'epochSeconds': epochSeconds,
      },
    );
    return result ?? false;
  }

  Future<bool> writeBackFile(
    MountedContainer container,
    String fileName,
    String sourcePath, {
    int opId = 0,
  }) async {
    if (container.isLocalStorage) {
      return _local.writeBackFile(container.uri, fileName, sourcePath);
    }
    final result = await _channel
        .invokeMethod<bool>(ChannelMethods.writeBackFile, {
          'filePath': container.uri,
          'fileName': fileName,
          'sourcePath': sourcePath,
          'opId': opId,
        });
    return result ?? false;
  }

  /// Streams a local file into a container without loading its full contents
  /// into Dart memory. The destination is written to a unique sibling first,
  /// then renamed into place after the write completes.
  ///
  /// Non-SAF destinations use the existing native write-back path. SAF
  /// destinations are written in bounded chunks because writeBackFile expects
  /// a mounted vault session.
  Future<bool> writeFileFromLocalPath(
    MountedContainer container,
    String fileName,
    String sourcePath, {
    int opId = 0,
  }) async {
    final sequence = _archiveWriteSequence++;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final parentSeparator = fileName.lastIndexOf('/');
    final parent = parentSeparator < 0
        ? ''
        : fileName.substring(0, parentSeparator + 1);
    final tempPath = '$parent.archive_extract_${stamp}_$sequence.tmp';
    var committed = false;

    try {
      final written = _isSaf(container)
          ? await _writeLocalSourceInChunks(container, tempPath, sourcePath)
          : await writeBackFile(container, tempPath, sourcePath, opId: opId);
      if (!written) return false;

      if (!_isSaf(container) && !await finishWrite(container, tempPath)) {
        return false;
      }

      await deleteFile(container, fileName);
      committed = await renameFile(container, tempPath, fileName);
      return committed;
    } finally {
      if (!committed) {
        await deleteFile(container, tempPath);
      }
    }
  }

  Future<bool> _writeLocalSourceInChunks(
    MountedContainer container,
    String targetPath,
    String sourcePath,
  ) async {
    RandomAccessFile? source;
    try {
      source = await File(sourcePath).open(mode: FileMode.read);
      final length = await source.length();
      var offset = 0;

      do {
        final remaining = length - offset;
        final chunkLength = remaining > _localSourceChunkSize
            ? _localSourceChunkSize
            : remaining;
        final chunk = chunkLength == 0
            ? Uint8List(0)
            : await source.read(chunkLength);
        if (chunk.length != chunkLength) return false;
        if (!await writeFileChunk(container, targetPath, offset, chunk)) {
          return false;
        }
        offset += chunk.length;
      } while (offset < length);

      return true;
    } catch (e) {
      logSwallowed('writeFileFromLocalPath', e);
      return false;
    } finally {
      await source?.close();
    }
  }

  Future<bool> createEmptyFile(
    MountedContainer container,
    String fileName,
  ) async {
    if (_isSaf(container)) {
      final res = await _channel.invokeMethod<bool>(
        ChannelMethods.safCreateFile,
        {'treeUri': container.uri, 'filePath': fileName},
      );
      return res ?? false;
    }
    final ok = await writeFileChunk(container, fileName, 0, Uint8List(0));
    if (!ok) return false;
    return finishWrite(container, fileName);
  }

  static const int _wholeFileChunkSize = 8 * 1024 * 1024; // 8 MB

  Future<Uint8List?> readWholeFile(
    MountedContainer container,
    String fileName,
  ) async {
    final size = await getFileSize(container, fileName);
    if (size < 0) return null;
    if (size == 0) return Uint8List(0);

    final builder = BytesBuilder(copy: false);
    var offset = 0;
    while (offset < size) {
      final remaining = size - offset;
      final len = remaining > _wholeFileChunkSize
          ? _wholeFileChunkSize
          : remaining;
      final chunk = await readFileChunk(container, fileName, offset, len);
      if (chunk == null || chunk.isEmpty) return null;
      builder.add(chunk);
      offset += chunk.length;
    }
    return builder.takeBytes();
  }

  Future<bool> writeWholeFile(
    MountedContainer container,
    String fileName,
    Uint8List bytes,
  ) {
    Stream<Uint8List> chunks() async* {
      var offset = 0;
      do {
        final remaining = bytes.length - offset;
        final len = remaining > _wholeFileChunkSize
            ? _wholeFileChunkSize
            : remaining;
        yield Uint8List.sublistView(bytes, offset, offset + len);
        offset += len;
      } while (offset < bytes.length);
    }

    return replaceFileFromChunks(container, fileName, chunks());
  }

  /// Replaces [fileName] with the bytes [chunks] yields, without ever holding
  /// the whole file in memory.
  ///
  /// Writes to a sibling temp file first, then keeps the old file under a
  /// sibling backup until the replacement is in place. If installing the new
  /// file fails, it restores the old one. Deleting [fileName] directly would
  /// also destroy a symlink, so resolve it first and commit against its final
  /// target instead. This applies to Cryptomator's virtual links and native
  /// ext/NTFS links inside LUKS/VeraCrypt containers.
  Future<bool> replaceFileFromChunks(
    MountedContainer container,
    String fileName,
    Stream<Uint8List> chunks,
  ) async {
    var writePath = fileName;
    if (mayHaveVaultSymbolicLinks(container)) {
      try {
        final firstTarget = await readVaultSymlinkStrict(container, fileName);
        if (firstTarget != null) {
          final resolved = await resolveVaultSymlinkTargetPath(
            container,
            fileName,
            firstTarget: firstTarget,
            strict: true,
          );
          // Never fall back to replacing the link when it is broken in an
          // unsafe way (absolute target, escape, unreadable chain or loop).
          if (resolved == null) return false;
          writePath = resolved;
        }
      } catch (e) {
        // If the no-follow probe itself failed, do not risk deleting a link
        // that we could not identify. The caller can retry after the I/O
        // error is resolved.
        logSwallowed('replaceFileFromChunks.resolveSymlink', e, expected: true);
        return false;
      }
    }

    final transactionId =
        '${DateTime.now().microsecondsSinceEpoch}.${_replaceWriteSequence++}';
    final parent = p.posix.dirname(writePath);
    String sibling(String name) =>
        parent == '.' ? name : p.posix.join(parent, name);
    final tmpPath = sibling('.ve-$transactionId.tmp');
    final backupPath = sibling('.ve-$transactionId.backup');

    var offset = 0;
    var wroteAny = false;
    try {
      await for (final chunk in chunks) {
        if (chunk.isEmpty && wroteAny) continue;
        final ok = await writeFileChunk(container, tmpPath, offset, chunk);
        if (!ok) {
          await deleteFile(container, tmpPath);
          return false;
        }
        wroteAny = true;
        offset += chunk.length;
      }
      if (!wroteAny) {
        // An empty file still has to be created.
        final ok = await writeFileChunk(container, tmpPath, 0, Uint8List(0));
        if (!ok) {
          await deleteFile(container, tmpPath);
          return false;
        }
      }
    } catch (e) {
      await deleteFile(container, tmpPath);
      logSwallowed('replaceFileFromChunks.stream', e);
      return false;
    }

    final finished = await finishWrite(container, tmpPath);
    if (!finished) {
      await deleteFile(container, tmpPath);
      return false;
    }

    final hadOriginal = await entryExists(container, writePath, isDir: false);
    if (hadOriginal && !await renameFile(container, writePath, backupPath)) {
      await deleteFile(container, tmpPath);
      return false;
    }

    final installed = await renameFile(container, tmpPath, writePath);
    if (!installed) {
      final restored =
          !hadOriginal || await renameFile(container, backupPath, writePath);
      await deleteFile(container, tmpPath);
      if (!restored) {
        logSwallowed(
          'replaceFileFromChunks.rollback',
          StateError('Original file remains at $backupPath'),
        );
      }
      return false;
    }

    if (hadOriginal && !await deleteFile(container, backupPath)) {
      logSwallowed(
        'replaceFileFromChunks.cleanupBackup',
        StateError('Replacement committed; original remains at $backupPath'),
      );
    }
    return true;
  }

  /// Returns capacity and available bytes for this storage. Raw local paths
  /// use the native SAF space query with a file URI so Android can read the
  /// backing filesystem's StatFs values.
  Future<List<int>?> getSpaceInfo(MountedContainer container) async {
    if (_isSaf(container)) {
      final res = await _channel.invokeMethod<List<Object?>>(
        ChannelMethods.safGetSpaceInfo,
        {'treeUri': container.uri},
      );
      return res?.cast<int>();
    }
    if (container.isLocalStorage) {
      final res = await _channel.invokeMethod<List<Object?>>(
        ChannelMethods.safGetSpaceInfo,
        {'treeUri': Uri.file(container.uri).toString()},
      );
      return res?.cast<int>();
    }
    final result = await _channel.invokeMethod<List<Object?>>(
      ChannelMethods.getSpaceInfo,
      {'filePath': container.uri},
    );
    return result?.cast<int>();
  }

  Future<String?> getSafDocumentUri(
    MountedContainer container,
    String filePath,
  ) async {
    if (!_isSaf(container)) return null;
    return _channel.invokeMethod<String>(ChannelMethods.safGetDocumentUri, {
      'treeUri': container.uri,
      'filePath': filePath,
    });
  }

  Future<Map<String, dynamic>?> getVaultInfo(String uri) async {
    return _channel.invokeMapMethod<String, dynamic>(
      ChannelMethods.getVaultInfo,
      {'filePath': uri},
    );
  }

  /// True when the last create or rename in [container] failed because the top
  /// folder of its FAT12/16 volume is out of entries, although there is free
  /// space. Ask only after such a failure: it costs a native round trip.
  Future<bool> isRootDirectoryFull(MountedContainer container) async {
    if (container.isLocalStorage) return false;
    try {
      final info = await getVaultInfo(container.uri);
      return info?['rootDirectoryFull'] == true;
    } catch (e) {
      // Only picks the wording of a failure that is already being reported.
      VeLog.d('VaultFileIoApi', 'root-full query failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Launches the system multi-file picker and reports back any picked
  /// names that already exist in [targetPath] -- nothing is imported yet.
  /// Returns `null` if the user backed out of the picker without
  /// choosing anything.
  ///
  /// Follow up with [importFiles], passing the returned
  /// [ImportPickResult.pickToken] and a resolution for every conflict, to
  /// actually copy the picked files. If the caller decides not to
  /// proceed (e.g. the person cancels the conflict-resolution sheet),
  /// call [cancelPickedImport] with the same token so native can release
  /// the picked documents instead of holding them until the app process
  /// ends.
  Future<ImportPickResult?> pickFilesForImport(
    MountedContainer container,
    String targetPath,
  ) async {
    final result = await _channel
        .invokeMapMethod<String, dynamic>(ChannelMethods.pickImportFiles, {
          'filePath': container.uri,
          'targetPath': targetPath,
          'caseSensitive': namesAreCaseSensitive(container),
        });
    return _importPickResultFromChannel(result);
  }

  /// Same idea as [pickFilesForImport] but for a single folder chosen via
  /// the system tree picker -- [ImportPickResult.conflicts] has at most
  /// one entry (the folder's own name).
  Future<ImportPickResult?> pickFolderForImport(
    MountedContainer container,
    String targetPath,
  ) async {
    final result = await _channel
        .invokeMapMethod<String, dynamic>(ChannelMethods.pickImportFolder, {
          'filePath': container.uri,
          'targetPath': targetPath,
          'caseSensitive': namesAreCaseSensitive(container),
        });
    return _importPickResultFromChannel(result);
  }

  /// Phase 1 of importing files and folders that were dragged in from the OS
  /// file manager and dropped on the window (desktop only) -- the
  /// drag-and-drop counterpart of [pickFilesForImport] and
  /// [pickFolderForImport], returning the identical [ImportPickResult].
  /// There is no picker: [hostPaths] are the dropped paths themselves, and
  /// files and folders may be mixed. Follow up with [importFiles] (it also
  /// imports the folders of a mixed drop), or [cancelPickedImport] if the
  /// person backs out.
  ///
  /// Returns `null` when none of [hostPaths] can be imported (gone, not a
  /// file or folder, or the vault itself); when only some can, the result
  /// has fewer [ImportPickResult.items] than [hostPaths] has entries.
  Future<ImportPickResult?> prepareDropImport(
    MountedContainer container,
    String targetPath,
    List<String> hostPaths,
  ) async {
    try {
      final result = await _channel
          .invokeMapMethod<String, dynamic>(ChannelMethods.prepareDropImport, {
            'filePath': container.uri,
            'targetPath': targetPath,
            'caseSensitive': namesAreCaseSensitive(container),
            'paths': hostPaths,
          });
      return _importPickResultFromChannel(result);
    } catch (e) {
      logSwallowed('prepareDropImport', e);
      return null;
    }
  }

  ImportPickResult? _importPickResultFromChannel(Map<String, dynamic>? result) {
    if (result == null) return null;
    final pickToken = result['pickToken'] as int?;
    if (pickToken == null) return null;
    final rawConflicts = (result['conflicts'] as List?) ?? const [];
    final rawItems = (result['items'] as List?) ?? const [];
    return (
      pickToken: pickToken,
      conflicts: rawConflicts.map((c) {
        final map = c as Map<Object?, Object?>;
        return (
          name: map['name'] as String,
          destIsDir: map['destIsDir'] as bool? ?? false,
        );
      }).toList(),
      items: rawItems.map((item) {
        final map = item as Map<Object?, Object?>;
        return ClipboardItem(
          path: map['name'] as String? ?? '',
          isDir: map['isDir'] as bool? ?? false,
          sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
        );
      }).toList(),
    );
  }

  /// Releases a pick from [pickFilesForImport]/[pickFolderForImport] that
  /// will never be completed by [importFiles]/[importFolder] -- e.g. the
  /// person dismissed the conflict-resolution sheet instead of
  /// continuing. Safe to call with an already-completed or unknown
  /// [pickToken]; native just no-ops.
  Future<void> cancelPickedImport(int pickToken) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelPickedImport, {
        'pickToken': pickToken,
      });
    } catch (e) {
      logSwallowed('cancelPickedImport', e, expected: true);
    }
  }

  /// Copies the files picked by an earlier [pickFilesForImport] call
  /// (identified by [pickToken]) into [targetPath]. [conflictPlan] maps
  /// each folded colliding name (lowercased unless the pick was made with
  /// `caseSensitive`; as reported in that call's
  /// [ImportPickResult.conflicts]) to "skip" / "overwrite" / "keepBoth";
  /// any picked name *not* in [conflictPlan] didn't collide with
  /// anything and is imported as-is (auto-uniquified only if it
  /// happens to collide with another file in the same picked batch).
  Future<int> importFiles(
    MountedContainer container,
    String targetPath,
    int opId,
    int pickToken, {
    Map<String, String> conflictPlan = const {},
  }) async {
    final result = await _channel.invokeMethod<int>(ChannelMethods.importFile, {
      'filePath': container.uri,
      'targetPath': targetPath,
      'opId': opId,
      'pickToken': pickToken,
      'conflictPlan': conflictPlan,
    });
    return result ?? 0;
  }

  Future<int> exportSelectedToFolder(
    MountedContainer container,
    List<Map<String, dynamic>> items, {
    int opId = 0,
  }) async {
    final result = await _channel.invokeMethod<int>(
      ChannelMethods.exportFilesToFolder,
      {'filePath': container.uri, 'items': items, 'opId': opId},
    );
    return result ?? 0;
  }

  Future<void> cancelExport(int opId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelExport, {'opId': opId});
    } catch (e) {
      logSwallowed('cancelExport', e, expected: true);
    }
  }

  /// Copies the folder picked by an earlier [pickFolderForImport] call
  /// (identified by [pickToken]) into [targetPath]. See [importFiles] for
  /// what [conflictPlan] means -- here it has at most one entry, for the
  /// folder's own name.
  Future<int> importFolder(
    MountedContainer container,
    String targetPath,
    int opId,
    int pickToken, {
    Map<String, String> conflictPlan = const {},
  }) async {
    final result = await _channel
        .invokeMethod<int>(ChannelMethods.importFolder, {
          'filePath': container.uri,
          'targetPath': targetPath,
          'opId': opId,
          'pickToken': pickToken,
          'conflictPlan': conflictPlan,
        });
    return result ?? 0;
  }

  Future<void> cancelImport(int opId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelImport, {'opId': opId});
    } catch (e) {
      logSwallowed('cancelImport', e, expected: true);
    }
  }

  /// Deletes the originals of the import [opId]. `deleted` counts the items that were overwritten and removed;
  /// `failed` counts those not securely deleted: still there, or removed without having been overwritten.
  Future<({int deleted, int failed})> deleteImportSources(int opId) async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        ChannelMethods.deleteImportSources,
        {'opId': opId},
      );
      return (
        deleted: result?['deleted'] as int? ?? 0,
        failed: result?['failed'] as int? ?? 0,
      );
    } catch (e) {
      logSwallowed('deleteImportSources', e, expected: true);
      return (deleted: 0, failed: 0);
    }
  }

  /// Releases the source documents retained for an import that was kept,
  /// cancelled, or otherwise did not qualify for deletion.
  Future<void> clearImportSources(int opId) async {
    try {
      await _channel.invokeMethod<bool>(ChannelMethods.clearImportSources, {
        'opId': opId,
      });
    } catch (e) {
      logSwallowed('clearImportSources', e, expected: true);
    }
  }

  // ── Android Share Sheet integration ─────────────────────────────────────
  // See ShareIntentHandlers.kt/IncomingShareBridge.kt and
  // lib/features/share_import/ for the Flutter-side flow these back. The
  // opt-in toggle itself (isShareTargetEnabled/setShareTargetEnabled) is on
  // [VaultLifecycleApi] instead, alongside hasAllFilesAccess/
  // requestNotificationPermission -- an OS-level permission/component
  // setting, not file I/O.

  /// Non-destructive peek at whatever share request is currently buffered
  /// natively (see `IncomingShareBridge.peekPending`) -- used for the
  /// cold-start case, where the person was still at the app-lock screen
  /// (or the app wasn't running at all) when the share arrived, so there
  /// was nobody listening for `VaultEngineEvents`'s
  /// `onIncomingShareRequest` push yet. Called from `MainShell.initState`,
  /// which by construction only runs once `LockGateScreen` has already
  /// let the person through -- see ShareIntentHandlers.kt's class doc
  /// comment for why that ordering is what actually enforces this
  /// feature's app-lock gating, rather than any check here.
  ///
  /// Returns `null` if nothing is pending. Safe to call more than once;
  /// unlike a queue, it doesn't drain what it reads (only
  /// [prepareShareImport] or [cancelPendingShareRequest] actually clear
  /// it), so re-reading after e.g. a hot restart during development is
  /// harmless.
  Future<IncomingShareRequest?> checkPendingShareRequest() async {
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>(
        ChannelMethods.checkPendingShareRequest,
      );
      if (result == null) return null;
      final rawItems = (result['items'] as List?) ?? const [];
      final items = rawItems
          .map((it) => incomingShareItemFromWire(it as Map<Object?, Object?>))
          .whereType<IncomingShareItem>()
          .toList();
      if (items.isEmpty) return null;
      return (items: items);
    } catch (e) {
      logSwallowed('checkPendingShareRequest', e);
      return null;
    }
  }

  /// Drops a buffered share request without importing it -- call when the
  /// person backs out of the destination-picker flow
  /// (`lib/features/share_import/`) before choosing a vault/folder. (If
  /// they back out *after* [prepareShareImport] already succeeded --
  /// i.e. during conflict resolution -- the request is no longer sitting
  /// in the native pending buffer at all; use [cancelPickedImport] with
  /// the returned pickToken instead, exactly as the regular import-picker
  /// flow does.)
  Future<void> cancelPendingShareRequest() async {
    try {
      await _channel.invokeMethod<void>(
        ChannelMethods.cancelPendingShareRequest,
      );
    } catch (e) {
      logSwallowed('cancelPendingShareRequest', e, expected: true);
    }
  }

  /// Best-effort "return to sender": asks native to bring whichever app
  /// referred the share that opened this cold-started instance back to
  /// the foreground, ahead of the `SystemNavigator.pop()` call that
  /// follows it in `share_import_flow.dart` -- see
  /// `presentIncomingShareImport`'s isColdStart doc comment. A silent
  /// no-op, same as [cancelPendingShareRequest], when there's nothing to
  /// return to (no referrer was captured, or it can no longer be
  /// launched) -- `SystemNavigator.pop()` still runs regardless of
  /// whether this succeeds.
  Future<void> returnToSharingApp() async {
    try {
      await _channel.invokeMethod<void>(ChannelMethods.returnToSharingApp);
    } catch (e) {
      logSwallowed('returnToSharingApp', e, expected: true);
    }
  }

  /// Phase 1 of importing a pending share request into [container] at
  /// [targetPath] -- the share-sheet counterpart to [pickFilesForImport],
  /// returning the identical [ImportPickResult] shape. There's no system
  /// picker to launch here (the files already arrived via the Android
  /// Share Sheet and are sitting in native's pending buffer), so unlike
  /// [pickFilesForImport] this resolves immediately rather than waiting on
  /// an [ActivityResult]. Follow up with [importFiles] exactly as
  /// [pickFilesForImport]'s own doc comment describes.
  ///
  /// Returns `null` if nothing was pending (e.g. the request was
  /// superseded by a newer share, or the app process was killed before
  /// the person finished picking a destination) -- callers should treat
  /// this the same as [pickFilesForImport] returning `null`.
  Future<ImportPickResult?> prepareShareImport(
    MountedContainer container,
    String targetPath,
  ) async {
    try {
      final result = await _channel
          .invokeMapMethod<String, dynamic>(ChannelMethods.prepareShareImport, {
            'filePath': container.uri,
            'targetPath': targetPath,
            'caseSensitive': namesAreCaseSensitive(container),
          });
      return _importPickResultFromChannel(result);
    } catch (e) {
      logSwallowed('prepareShareImport', e);
      return null;
    }
  }

  /// No local-storage branch: extracting a video frame needs either a
  /// codec plugin or native decode support, neither of which is wired up
  /// for local storage (see the doc comment on
  /// [LocalStorageContainerX.isLocalStorage] call sites in this file for
  Future<Uint8List?> getVideoThumbnail(
    MountedContainer container,
    String fileName, {
    int quality = 60,
    int targetSize = 180,
    int? timeUs,
    String? strategy,
    double? framePosition,
  }) async {
    try {
      final Uint8List? bytes = await _channel
          .invokeMethod<Uint8List>(ChannelMethods.getVideoThumbnail, {
            'filePath': container.uri,
            'fileName': fileName,
            'quality': quality,
            'targetSize': targetSize,
            'isLocalStorage': container.isLocalStorage,
            'strategy':
                strategy ?? VideoThumbnailDefaults.strategy.name,
            'framePosition':
                framePosition ??
                VideoThumbnailDefaults.framePosition,
            'timeUs': ?timeUs,
          });
      return bytes;
    } catch (e) {
      logSwallowed('getVideoThumbnail', e, expected: true);
      return null;
    }
  }

  Future<ThumbnailWithSize?> getVideoThumbnailWithSize(
    MountedContainer container,
    String fileName, {
    int quality = 60,
    int targetSize = 180,
    String? strategy,
    double? framePosition,
  }) async {
    try {
      final result = await _channel
          .invokeMethod(ChannelMethods.getVideoThumbnailWithSize, {
            'filePath': container.uri,
            'fileName': fileName,
            'quality': quality,
            'targetSize': targetSize,
            'isLocalStorage': container.isLocalStorage,
            'strategy':
                strategy ?? VideoThumbnailDefaults.strategy.name,
            'framePosition':
                framePosition ??
                VideoThumbnailDefaults.framePosition,
          });
      return ThumbnailWithSize.fromChannelResult(result);
    } catch (e) {
      logSwallowed('getVideoThumbnailWithSize', e, expected: true);
      return null;
    }
  }

  Future<void> setPlaybackActive(bool active) async {
    try {
      await _channel.invokeMethod(ChannelMethods.setPlaybackActive, {
        'active': active,
      });
    } catch (e) {
      logSwallowed('setPlaybackActive', e, expected: true);
    }
  }

  Future<bool> setSecureScreen(bool enabled) async {
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        ChannelMethods.setSecureScreen,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setSecureScreen', e);
      return false;
    }
  }

  Future<void> setRecentsSnapshotBlocked(bool blocked) async {
    try {
      await _channel.invokeMethod(ChannelMethods.setRecentsSnapshotBlocked, {
        'blocked': blocked,
      });
    } catch (e) {
      logSwallowed('setRecentsSnapshotBlocked', e, expected: true);
    }
  }

  /// Mask Mode keeps the revealed vault view in front while the app is away
  /// (its "Hide vault after leaving" setting). While [enabled], the window is
  /// covered whenever the app is left and the recents preview is blocked,
  /// whatever the screenshot setting says; see `SystemPermissionHandlers`.
  Future<void> setCoverWhileAway(bool enabled) async {
    try {
      await _channel.invokeMethod(ChannelMethods.setCoverWhileAway, {
        'enabled': enabled,
      });
    } catch (e) {
      logSwallowed('setCoverWhileAway', e, expected: true);
    }
  }

  Future<void> notifyResumedFramePainted() async {
    try {
      await _channel.invokeMethod(ChannelMethods.notifyResumedFramePainted);
    } catch (e) {
      logSwallowed('notifyResumedFramePainted', e, expected: true);
    }
  }

  Future<bool> setSensitiveClipboardText(String text) async {
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        ChannelMethods.setSensitiveClipboardText,
        {'text': text},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setSensitiveClipboardText', e);
      return false;
    }
  }

  /// Removes the clipboard's primary clip via `clearPrimaryClip()` on the
  /// native side, rather than replacing it with an empty clip, so Android
  /// 13+'s clipboard preview overlay doesn't fire on clear.
  ///
  /// If [expectedText] is given, the native side only clears when the
  /// clipboard still holds exactly that text, so it never clobbers
  /// something the user copied afterward from elsewhere. Returns `false`
  /// (without throwing) if the platform call isn't available (older
  /// Android, or a channel failure) so the caller can fall back.
  Future<bool> clearSensitiveClipboardText({String? expectedText}) async {
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        ChannelMethods.clearSensitiveClipboardText,
        {'expectedText': expectedText},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('clearSensitiveClipboardText', e);
      return false;
    }
  }

  Future<bool> setKeepScreenOn(bool enabled) async {
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        ChannelMethods.setKeepScreenOn,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setKeepScreenOn', e);
      return false;
    }
  }

  /// Starts VaultCameraRecordingService: the foreground service (typed
  /// camera|microphone) that keeps an in-progress video recording alive
  /// after the screen turns off / the app is backgrounded, rather than
  /// the OS tearing down the camera/mic connection. Only called by
  /// CameraCaptureScreen, and only when "lock vaults on screen lock" is
  /// off for the container being recorded into. See that service for the
  /// full rationale. [audioOnly] makes it declare only the microphone type
  /// (used by AudioCaptureScreen, which has no camera in play).
  ///
  /// Returns whether the service really started. It cannot be started once the
  /// app is already in the background, and a recording that is not covered by
  /// it will not survive the app leaving the screen, so a caller that wants to
  /// keep recording in the background needs to know.
  ///
  /// [containerName] may be empty (Quick Capture records before a vault is
  /// chosen); the notification then has no "saving to" line.
  Future<bool> startBackgroundRecording({
    required int volId,
    required String containerName,
    bool audioOnly = false,
  }) async {
    try {
      final started = await _channel.invokeMethod<bool>(
        ChannelMethods.startBackgroundRecording,
        {
          'volId': volId,
          'containerName': containerName,
          'audioOnly': audioOnly,
        },
      );
      return started ?? false;
    } catch (e) {
      logSwallowed('startBackgroundRecording', e);
      return false;
    }
  }

  /// Stops VaultCameraRecordingService (and releases its wake lock).
  /// Safe to call even if it isn't running.
  Future<void> stopBackgroundRecording() async {
    try {
      await _channel.invokeMethod(ChannelMethods.stopBackgroundRecording);
    } catch (e) {
      logSwallowed('stopBackgroundRecording', e);
    }
  }

  /// Mirrors the current "Debug logging" settings toggle to the native
  /// side, so the VeLog-gated verbose logs down in the engine (chunk
  /// read/write path selection, WRITE_BACK_STREAM profiling, etc.) only
  /// fire when explicitly enabled. Call this whenever the toggle changes
  /// and once at startup -- see VaultExplorerApp._resolveMode.
  Future<void> setDebugLogging(bool enabled) async {
    try {
      await _channel.invokeMethod(ChannelMethods.setDebugLogging, {
        'enabled': enabled,
      });
    } catch (e) {
      logSwallowed('setDebugLogging', e, expected: true);
    }
  }

  Future<bool> launchUrl(String url) async {
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        ChannelMethods.launchUrl,
        {'url': url},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('launchUrl', e);
      return false;
    }
  }

  Future<String> getAppVersion() async {
    try {
      final String? version = await _channel.invokeMethod<String>(
        ChannelMethods.getAppVersion,
      );
      return version ?? '1.0.0';
    } catch (e) {
      logSwallowed('getAppVersion', e);
      return '1.0.0';
    }
  }

  Future<void> beginBatchWrite(MountedContainer container) async {
    try {
      await _channel.invokeMethod<bool>(ChannelMethods.beginBatchWrite, {
        'filePath': container.uri,
      });
    } catch (e) {
      logSwallowed('beginBatchWrite', e);
    }
  }

  Future<void> endBatchWrite(MountedContainer container) async {
    try {
      await _channel.invokeMethod<bool>(ChannelMethods.endBatchWrite, {
        'filePath': container.uri,
      });
    } catch (e) {
      logSwallowed('endBatchWrite', e);
    }
  }

  Future<void> beginBatchDelete(MountedContainer container) async {
    try {
      await _channel.invokeMethod<bool>(ChannelMethods.beginBatchDelete, {
        'filePath': container.uri,
      });
    } catch (e) {
      logSwallowed('beginBatchDelete', e);
    }
  }

  Future<void> endBatchDelete(MountedContainer container) async {
    try {
      await _channel.invokeMethod<bool>(ChannelMethods.endBatchDelete, {
        'filePath': container.uri,
      });
    } catch (e) {
      logSwallowed('endBatchDelete', e);
    }
  }
}