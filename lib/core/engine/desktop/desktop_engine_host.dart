// The desktop implementation of the engine channel contract.
//
// On Android every call on the engine platform channel is answered by Kotlin handlers
// sitting on top of the native engine. On Linux/Windows there is no Kotlin; this class answers
// the SAME method names with the SAME argument and result shapes, backed by the C ABI through
// worker isolates. Because it speaks the existing contract, the ~7K lines of VaultXxxApi classes
// and everything above them run unchanged (see desktop_engine_binding.dart for how it is
// plugged in underneath `MethodChannel`).
//
// Scope of this first cut (see docs/desktop-port.md): open a VeraCrypt/LUKS/BitLocker/plain
// block container by path, browse, read, write, copy, rename, delete, lock. Everything else
// answers with a harmless default so the rest of the app can start; each unimplemented method
// is logged once in debug builds.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/services/desktop_thumbnail_slots.dart';
import 'package:vaultexplorer/core/services/playback_playing_signal.dart';
import 'package:vaultexplorer/core/utils/numbered_names.dart';
import 'package:vaultexplorer/core/utils/secure_temp_file.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart' show kWindowChannel;
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_generation_strategy.dart';
import 'package:ve_desktop_transfer/ve_desktop_transfer.dart';

import 'book_zip.dart';
import 'desktop_archive.dart';
import 'desktop_books.dart';
import 'desktop_category_index.dart';
import 'desktop_composite.dart';
import 'desktop_crypto.dart';
import 'desktop_external.dart';
import 'desktop_transfer_service.dart';
import 'desktop_hash.dart';
import 'desktop_host_info.dart';
import 'desktop_images.dart';
import 'desktop_image_probe.dart';
import 'desktop_import_policy.dart';
import 'desktop_media_edit.dart';
import 'desktop_media_server.dart';
import 'desktop_method_support.dart';
import 'desktop_mount_preferences.dart';
import 'desktop_cli_agent_client.dart';
import 'desktop_mounts.dart';
import 'desktop_native_thumbnails.dart';
import 'desktop_pdf.dart';
import 'desktop_qr.dart';
import 'desktop_repair.dart';
import 'desktop_secure_store.dart';
import 'desktop_storage.dart';
import 'desktop_split_join.dart';
import 'desktop_transfers.dart';
import 'desktop_video_thumbnails.dart';
import 'desktop_volume_tools.dart';
import 'desktop_window_security.dart';
import 'engine_worker_pool.dart';
import 'mpv_frame_grabber.dart';
import 've_native.dart';
import 'video_frame_decoder.dart';

/// What the app is told about an active session (Android keeps this in ContainerSessionRegistry).
class _SessionMeta {
  _SessionMeta({
    required this.displayName,
    required this.format,
    required this.readOnly,
    this.mountTarget,
  });
  String displayName;
  final String format;
  final bool readOnly;
  DesktopMountTarget? mountTarget;

  /// gocryptfs / Cryptomator / CryFS (a directory vault, not a container file).
  bool get isFolderVault => format == 'gocryptfs' || format == 'cryptomator' || format == 'cryfs';
}

class DesktopEngineHost {
  DesktopEngineHost({
    required this.pool,
    required this.emit,
    DesktopSecureStore? secureStore,
    DesktopNativeThumbnails? nativeThumbnails,
  })  : secureStore = secureStore ?? DesktopSecureStore(),
        _nativeThumbs = nativeThumbnails ?? DesktopNativeThumbnails.withOwnPool();

  final EngineWorkerPool pool;

  /// Image and video-frame thumbnails made by the engine, in a pool of worker isolates of their own (so a screen
  /// full of tiles never queues listings and unlocks behind it). The workers start on the first thumbnail.
  final DesktopNativeThumbnails _nativeThumbs;

  /// Backs readSecure / writeSecure / ... (the OS keyring; see desktop_secure_store.dart).
  final DesktopSecureStore secureStore;

  /// Pushes a native->Dart call (e.g. `onUnlockProgress`) to the Dart side of the channel.
  final void Function(String method, Object? arguments) emit;

  /// Import / export between the host filesystem and a vault (see desktop_transfers.dart).
  late final DesktopTransfers _transfers = DesktopTransfers(
    pool: pool,
    volFor: _vol,
    emit: emit,
    native: () => _nativeLocal,
    withActivity: (body) => _withActivity<Object?>(body),
  );

  /// Archive browsing and extraction over the engine's archive ABI (see desktop_archive.dart).
  late final DesktopArchive _archive = DesktopArchive(
    call: pool.call,
    volFor: _vol,
    volOrNull: (uri) => _volByUri[uri],
    isFolderVault: (vol) => _meta[vol]?.isFolderVault ?? false,
    registerOp: (opId) => _nativeLocal.opRegister(opId, veOpCopy),
    unregisterOp: (opId) => _nativeLocal.opUnregister(opId),
    withActivity: (body) => _withActivity<Object?>(body),
    // Browse staging and the 7z / ISO spool live in the app's hardened staging area (owner-only, lock-protected,
    // purged at startup), the same one drag-and-drop and the clipboard use.
    staging: ManagedArchiveStaging(DesktopTransferService.instance.staging, () async {
      await DesktopTransferService.instance.ensureInitialized();
    }),
  );

  /// Check & Repair and the header backup tool (see desktop_repair.dart).
  late final DesktopRepair _repair = DesktopRepair(
    call: pool.call,
    folderVaultStateDir: _folderVaultStateDir,
    tempDir: Directory.systemTemp.path,
    withActivity: (body) => _withActivity<Object?>(body),
  );

  /// Expand volume, grow the file system, hidden volume in an existing volume (see desktop_volume_tools.dart).
  late final DesktopVolumeTools _volumeTools = DesktopVolumeTools(call: pool.call);

  /// Composite containers: one volume spread over several ordinary files (see desktop_composite.dart).
  late final DesktopComposite _composite = DesktopComposite(
    call: pool.call,
    slotFor: _compositeSlot,
    releaseSlot: _compositeBusy.remove,
    register: (vol, key, displayName, format, readOnly, args) {
      _volByUri[key] = vol;
      _uriByVol[vol] = key;
      _meta[vol] = _SessionMeta(
        displayName: displayName,
        format: format,
        readOnly: readOnly,
        mountTarget: DesktopMountTarget.fromMap(args['mountTarget']),
      );
      _exposeAfterUnlock(vol, key, args);
    },
    emit: emit,
    withActivity: (body) => _withActivity<Object?>(body),
  );

  /// Container splitter tool: the engine's shared xfer/ code (see desktop_split_join.dart).
  late final DesktopSplitJoin _splitJoin = DesktopSplitJoin(
    call: pool.call,
    registerOp: (opId) => _nativeLocal.opRegister(opId, veOpCopy),
    unregisterOp: (opId) => _nativeLocal.opUnregister(opId),
    withActivity: (body) => _withActivity<Object?>(body),
  );

  /// Checksum tool + digest sessions (see desktop_hash.dart).
  late final DesktopHash _hash = DesktopHash(pool);
  late final DesktopQr _qr = DesktopQr(pool);

  /// The audio and video editors (see desktop_media_edit.dart). Vault exports that spill use the same hardened staging
  /// area as the archive spool.
  late final DesktopMediaEdit _mediaEdit = DesktopMediaEdit(
    pool: pool,
    emit: emit,
    isMounted: _meta.containsKey,
    registerOp: (opId) => _nativeLocal.opRegister(opId, veOpCopy),
    unregisterOp: (opId) => _nativeLocal.opUnregister(opId),
    cancelOp: (opId) => _nativeLocal.opCancel(opId),
    withActivity: <T>(Future<T> Function() body) => _withActivity<T>(body),
    staging: ManagedArchiveStaging(DesktopTransferService.instance.staging, () async {
      await DesktopTransferService.instance.ensureInitialized();
    }),
  );

  /// Every file of a kind under a storage root, for the category and gallery views: the native tree scan answers what
  /// Android's MediaStore answers (see desktop_category_index.dart).
  late final DesktopCategoryIndex _categoryIndex = DesktopCategoryIndex(
    pool: pool,
    registerOp: (opId) => _nativeLocal.opRegister(opId, veOpCopy),
    unregisterOp: (opId) => _nativeLocal.opUnregister(opId),
    cancelOp: (opId) => _nativeLocal.opCancel(opId),
  );

  /// Hashing / KDF / AEAD primitives backed by the native engine (see desktop_crypto.dart).
  late final DesktopCrypto _crypto = DesktopCrypto(pool);

  /// Thumbnails (the engine's own decoder, Flutter's codecs for what it does not handle) and image export (see
  /// desktop_images.dart).
  late final DesktopImages _images = DesktopImages(readWhole: _readWholeVaultFile, native: _nativeThumbs);

  /// The comic reader's engine side: `bookOpen` / `bookReadEntry` / `bookClose` / `bookCover` (desktop_books.dart).
  late final DesktopBooks _books = DesktopBooks(openSource: _openBookSource, thumbnailer: _bookThumbnail);

  /// The PDF viewer's renderer processes, one per open document (see desktop_pdf.dart).
  final DesktopPdf _pdf = DesktopPdf();

  /// Video thumbnails: one frame, decoded by the engine itself where it can (FFmpeg, in the thumbnail pool) and out
  /// of libmpv, read through the loopback media server like playback is, where it cannot (see
  /// desktop_video_thumbnails.dart). Nothing is started until the first request.
  late final DesktopVideoThumbnails _videoThumbs = DesktopVideoThumbnails(
    openVaultFile: (vol, path) async {
      final size = await pool.call('fileSize', [vol, path]) as int;
      if (size <= 0) return null; // missing, unreadable or empty: no point starting a player
      final session = await mediaServer.open(volId: vol, filePath: path);
      return VideoSource(url: session.url, close: session.close);
    },
    // The engine decodes the picture itself (FFmpeg, one keyframe, no player). libmpv below stays for what it cannot
    // open: AV1, exotic containers and codecs, or an engine built without FFmpeg.
    maxNativeConcurrent: desktopVideoThumbnailSlots(),
    isPlaybackPlaying: () => playbackPlayingSignal.value,
    native: (r) {
      final strategy = r.strategy.index; // firstFrame, frameAtPercentage, hybrid: the order ve_video_thumbnail takes
      const timeout = Duration(seconds: 20);
      return r.isLocalFile
          ? _nativeThumbs.videoHostFile(r.path,
              targetSize: r.targetSize,
              quality: kNativeVideoFrameQuality,
              strategy: strategy,
              framePosition: r.framePosition,
              explicitTimeUs: r.explicitTimeUs,
              timeout: timeout)
          : _nativeThumbs.videoVaultFile(r.volId!, r.path,
              targetSize: r.targetSize,
              quality: kNativeVideoFrameQuality,
              strategy: strategy,
              framePosition: r.framePosition,
              explicitTimeUs: r.explicitTimeUs,
              timeout: timeout);
    },
    grab: grabFrameWithMpv,
    decode: nativeFrameDecoder(_nativeThumbs),
    log: (message) => debugPrint('[desktop-thumbnail] $message'),
  );

  /// One picture of a video for the player's scrub preview (what the seekbar shows while it is dragged; see
  /// desktop_scrub_preview.dart): the keyframe at or before [position], at most [maxSize] px on its longest edge,
  /// as a JPEG of [quality]. It is the engine's own FFmpeg decoder in the thumbnail pool -- no player, no media-server
  /// session, nothing on the UI isolate -- and there is no libmpv fallback: a video the engine cannot decode answers
  /// [NativeImageUnsupported] and simply gets no preview, because a libmpv player per tick of a drag would be far too
  /// slow to be of use. [isLocalFile] says [path] is a file on this machine rather than one inside vault [volId].
  Future<NativeImageOutcome> scrubPreviewFrame({
    required int volId,
    required String path,
    required bool isLocalFile,
    required Duration position,
    required int maxSize,
    required int quality,
  }) {
    // A drag is only worth following while it is current: a frame that takes this long is for a place the thumb has
    // long left, and the viewer asks for the next one as soon as this one is back.
    const timeout = Duration(seconds: 5);
    // The engine reads a negative time as "no explicit time" (it would pick a frame by strategy), so never pass one.
    final timeUs = position.isNegative ? 0 : position.inMicroseconds;
    // The strategy is ignored once a time is given; firstFrame is the one that cannot surprise.
    final strategy = ThumbnailGenerationStrategy.firstFrame.index;
    return isLocalFile
        ? _nativeThumbs.videoHostFile(path,
            targetSize: maxSize,
            quality: quality,
            strategy: strategy,
            framePosition: 0,
            explicitTimeUs: timeUs,
            timeout: timeout)
        : _nativeThumbs.videoVaultFile(volId, path,
            targetSize: maxSize,
            quality: quality,
            strategy: strategy,
            framePosition: 0,
            explicitTimeUs: timeUs,
            timeout: timeout);
  }

  /// Handing files to other apps + a few host-file helpers (see desktop_external.dart).
  final DesktopExternal _external = DesktopExternal();
  final DesktopStorage _storage = const DesktopStorage();

  /// `setSecureScreen`: keeps the app's windows out of screenshots and screen recordings (Windows; see
  /// desktop_window_security.dart).
  final DesktopWindowSecurity _windowSecurity = DesktopWindowSecurity(
    isWindows: defaultTargetPlatform == TargetPlatform.windows,
    call: (method, arguments) => kWindowChannel.invokeMethod<Object?>(method, arguments),
    onError: (message, error) => debugPrint('[desktop-window] $message: $error'),
  );

  /// "Expose this folder" as a real directory in the OS (FUSE on Linux; see desktop_mounts.dart) -- the
  /// desktop counterpart of Android's DocumentsProvider.
  late final DesktopMounts _mounts = DesktopMounts(pool: pool);

  /// Read-only inspection and opt-in lock helper for the local `vaultexplorer-cli` agent.
  late final DesktopCliAgentClient _cliAgent = DesktopCliAgentClient(
    hmacSha256: (key, data) async {
      final r = await pool.call('hmac', [veHashSha256, key, data]) as List<Object?>;
      return r[0] == veOk ? r[1] as Uint8List? : null;
    },
  );

  DesktopMediaServer? _mediaServer;

  /// Streams decrypted vault files to the desktop video player over loopback HTTP (see
  /// desktop_media_server.dart). Created on first use; its socket only listens while a video is open.
  /// Sessions of a vault end when it is locked, and all of them at shutdown.
  DesktopMediaServer get mediaServer => _mediaServer ??= DesktopMediaServer(
        sizeOf: (vol, path) async => await pool.call('fileSize', [vol, path]) as int,
        readRange: (vol, path, offset, length) async {
          final r = await pool.call('read', [vol, path, offset, length]) as List<Object?>;
          return r[0] == veOk ? r[1] as Uint8List : null;
        },
      );

  final Map<String, int> _volByUri = {};
  final Map<int, String> _uriByVol = {};
  final Map<int, _SessionMeta> _meta = {};
  /// Slots a composite create / unlock is working in right now, so two of them never pick the same free slot.
  final Set<int> _compositeBusy = {};
  final Set<String> _warned = {};
  int? _maxVolumes;

  // Event pump: the native event queue is polled (cheaply, on this isolate) only while an
  // operation that produces progress is in flight.
  VeNative? _native;
  Timer? _pump;
  int _activity = 0;

  VeNative get _nativeLocal => _native ??= VeNative.open();

  // Methods that exist only for Android integration; answered with the value a "nothing to do /
  // already granted" device would give, so callers that expect a reply keep working.
  static const Map<String, Object?> _androidOnlyDefaults = {
    'syncBackgroundService': null,
    'scheduleContainerAutoClose': null,
    'scheduleVaultSync': null,
    'canScheduleExactAlarms': true,
    'requestExactAlarmAccess': true,
    'isHeadlessSyncActive': false,
    'setNotificationLocale': null,
    'updateBackgroundServiceProgress': null,
    'hasAllFilesAccess': true,
    'requestAllFilesAccess': true,
    'requestOverlayPermission': true,
    'hasUnrestrictedBattery': true,
    'openBatterySettings': true,
    'requestNotificationPermission': true,
    'openAppSettings': true,
    'isShareTargetEnabled': false,
    'setShareTargetEnabled': null,
    'isUsbAttachPromptEnabled': false,
    'setUsbAttachPromptEnabled': null,
    'isExternalReadCompatEnabled': false,
    'setExternalReadCompatEnabled': null,
    'prepareExternalReadCopy': 'skipped',
    'cancelExternalReadCopy': null,
    'getExternalReadCopyCacheInfo': null,
    'clearExternalReadCopyCache': 0,
    'getAndroidSdkInt': 0,
    'setPlaybackActive': null,
    'finishWrite': true,
    'beginBatchWrite': true,
    'endBatchWrite': true,
    'beginBatchDelete': true,
    'endBatchDelete': true,
    'detectsAsPlainDiskImage': false,
    // Cached derived keys and biometric sentinel keys are Android Keystore features; on desktop
    // there is never one to clear, which is the success case of these idempotent calls.
    'clearDerivedKey': true,
    'storeDerivedKey': false,
    'loadDerivedKey': null,
    'setDerivedKeyExpiry': false,
    'getDerivedKeyExpiry': null,
    'deriveDerivedKey': null,
    'biometricKeyCreate': false,
    'clearCopyState': null,
    // Android window/OS integration with no desktop equivalent (or nothing to do): quiet no-ops.
    'setRecentsSnapshotBlocked': null,
    'setCoverWhileAway': null,
    'setDebugLogging': null,
    'checkPendingShareRequest': null,
    'checkPendingQuickCaptureRequest': null,
    'notifyResumedFramePainted': null,
    'warmContainer': null,
    'biometricKeyDelete': true,
    // Explicit "not supported" answer (false), so the caller's fallback runs:
    // the keep-screen-on request is fire-and-forget and desktop has no
    // wake-lock API without a plugin.
    'setKeepScreenOn': false,
  };

  Future<Object?> handle(MethodCall call) async {
    final args = call.arguments is Map ? Map<Object?, Object?>.from(call.arguments as Map) : const <Object?, Object?>{};
    switch (call.method) {
      case ChannelMethods.archiveScanVault:
        return _archive.scanVault(args);
      case ChannelMethods.archiveScanLocal:
        return _archive.scanLocal(args);
      case ChannelMethods.archiveExtractVaultEntry:
        return _archive.extractVaultEntry(args);
      case ChannelMethods.archiveExtractLocalEntry:
        return _archive.extractLocalEntry(args);
      case ChannelMethods.archiveStageBrowseEntry:
        return _archive.stageBrowseEntry(args);
      case ChannelMethods.archiveDiscardBrowseFile:
        return _archive.discardBrowseFile(args['path']);
      case ChannelMethods.archiveExtractVaultAll:
        return _archive.extractAll(args);
      case ChannelMethods.archiveCreate:
        return _archive.createArchive(args);
      case ChannelMethods.diagnoseUnmountedContainerFile:
        return _repair.diagnoseUnmounted(args);
      case ChannelMethods.diagnoseMountedVolumeFilesystem:
        return _repair.diagnoseMounted(args);
      case ChannelMethods.restoreBackupHeaderUnmounted:
        return _repair.restoreBackupHeaderUnmounted(args);
      case ChannelMethods.runMountedVolumeFilesystemCheck:
        return _repair.runMountedCheck(args);
      case ChannelMethods.checkFolderVault:
        return _repair.checkFolderVault(args);
      case ChannelMethods.repairFolderVault:
        return _repair.repairFolderVault(args);
      case ChannelMethods.pickFolderVaultForRepair:
        return _repair.pickFolderVaultForRepair();
      case ChannelMethods.exportContainerHeader:
        return _repair.exportContainerHeader(args);
      case ChannelMethods.restoreContainerHeaderRegion:
        return _repair.restoreContainerHeaderRegion(args);
      case ChannelMethods.resolveFolderVaultConfigFile:
        return _repair.resolveFolderVaultConfigFile(args);
      case ChannelMethods.restoreFolderVaultConfig:
        await _repair.restoreFolderVaultConfig(args);
        return null;
      case ChannelMethods.expandVeraCryptContainer:
        return _volumeTools.expand(VolumeToolKind.veracrypt, args);
      case ChannelMethods.expandLuksContainer:
        return _volumeTools.expand(VolumeToolKind.luks, args);
      case ChannelMethods.expandBitLockerContainer:
        return _volumeTools.expand(VolumeToolKind.bitlocker, args);
      case ChannelMethods.growVeraCryptFileSystem:
        return _volumeTools.growFileSystem(VolumeToolKind.veracrypt, args);
      case ChannelMethods.growLuksFileSystem:
        return _volumeTools.growFileSystem(VolumeToolKind.luks, args);
      case ChannelMethods.growBitLockerFileSystem:
        return _volumeTools.growFileSystem(VolumeToolKind.bitlocker, args);
      case ChannelMethods.analyzeHiddenVolumeHost:
        return _volumeTools.analyzeHiddenHost(args);
      case ChannelMethods.createHiddenVolumeInExisting:
        return _volumeTools.createHiddenInExisting(args);
      case ChannelMethods.profileCarriers:
        return _composite.profileCarriers(args);
      case ChannelMethods.createCompositeContainer:
        return _composite.create(args);
      case ChannelMethods.unlockCompositeContainer:
        return _composite.unlock(args);
      case ChannelMethods.pickArchiveFile:
        return _archive.pickArchiveFile();
      case ChannelMethods.pickExtractFolder:
        return _archive.pickExtractFolder();
      case ChannelMethods.pickContainer:
        return _pickContainer();
      case ChannelMethods.pickCryptoFiles: // the "add a vault" picker (multi-select, composite-aware)
      case ChannelMethods.pickKeyfiles:
        return _pickFiles();
      case ChannelMethods.createContainer:
        return _createContainer(args);
      case ChannelMethods.documentExists:
        {
          final path = args['filePath'] as String?;
          // Any entry, not just a file: a folder vault is a directory, and File.exists() is false for it -- every
          // saved folder vault then looked "missing" and the unlock sheet asked for the folder again.
          return path != null && await FileSystemEntity.type(path) != FileSystemEntityType.notFound;
        }
      case ChannelMethods.getVaultInfo:
        {
          final r = await pool.call('vaultInfo', [_vol(args['filePath'])]) as List<Object?>;
          final rc = r[0] as int;
          if (rc != veOk) {
            _throwFor(rc);
            return null;
          }
          return r[1];
        }

      // ── secret store (OS keyring) ──
      case ChannelMethods.readSecure:
        return secureStore.read(args['key'] as String);
      case ChannelMethods.writeSecure:
        {
          final key = args['key'] as String;
          final value = args['value'] as String?;
          return value == null ? secureStore.delete(key) : secureStore.write(key, value);
        }
      case ChannelMethods.deleteSecure:
        return secureStore.delete(args['key'] as String);
      case ChannelMethods.deleteAllSecure:
        return secureStore.deleteAll();
      case ChannelMethods.readAllSecure:
        return secureStore.readAll(
          prefixes: (args['prefixes'] as List<Object?>?)?.cast<String>(),
          excludePrefixes: (args['excludePrefixes'] as List<Object?>?)?.cast<String>(),
        );
      case ChannelMethods.containsKeySecure:
        return secureStore.containsKey(args['key'] as String);

      // ── import / export ──
      case ChannelMethods.pickImportFiles:
        return _transfers.pickImportFiles(args);
      case ChannelMethods.pickImportFolder:
        return _transfers.pickImportFolder(args);
      case ChannelMethods.prepareDropImport:
        return _transfers.prepareDropImport(args);
      case ChannelMethods.cancelPickedImport:
        _transfers.cancelPickedImport(args['pickToken']);
        return null;
      case ChannelMethods.importFile:
      case ChannelMethods.importFolder:
        return _transfers.importPicked(args);
      case ChannelMethods.cancelImport:
        _transfers.cancel((args['opId'] as num?)?.toInt() ?? 0);
        return true;
      case ChannelMethods.cancelExport:
        _transfers.cancel((args['opId'] as num?)?.toInt() ?? 0);
        return null;
      case ChannelMethods.deleteImportSources:
        return _transfers.deleteImportSources((args['opId'] as num?)?.toInt() ?? 0);
      case ChannelMethods.clearImportSources:
        _transfers.clearImportSources((args['opId'] as num?)?.toInt() ?? 0);
        return true;
      case ChannelMethods.exportFilesToFolder:
        return _transfers.exportToFolder(args);
      case ChannelMethods.decryptFile:
        return _transfers.decryptFile(args);

      case ChannelMethods.getActiveContainerSessions:
        return _activeSessions();
      case ChannelMethods.updateContainerSettings:
        {
          final vol = _volByUri[args['filePath']];
          final meta = vol == null ? null : _meta[vol];
          if (meta == null) return false;
          meta.displayName = (args['displayName'] as String?) ?? meta.displayName;
          final hasMountTargetArg = args.containsKey('mountTarget');
          final nextMountTarget = hasMountTargetArg
              ? DesktopMountTarget.fromMap(args['mountTarget'])
              : meta.mountTarget;
          final targetChanged =
              hasMountTargetArg &&
              DesktopMountPreferences.resolve(meta.mountTarget) !=
                  DesktopMountPreferences.resolve(nextMountTarget);
          meta.mountTarget = nextMountTarget;
          // The per-container "document provider" setting: on Android it registers the container as a
          // DocumentsProvider root; here it is an OS mount of the whole vault, following the setting live.
          final dp = args['documentProvider'];
          if (dp is bool) {
            final uri = args['filePath'] as String;
            final containerName = uri.startsWith('usb:')
                ? meta.displayName
                : p.basenameWithoutExtension(uri);
            final alreadyMounted = _mounts.mountPointOf(vol!, '') != null;
            if (!dp) {
              return _mounts.unmount(vol: vol, path: '');
            } else if (alreadyMounted && targetChanged) {
              final unmounted = await _mounts.unmount(vol: vol, path: '');
              if (!unmounted) return false;
              final ok = await _mounts.mount(
                vol: vol,
                path: '',
                displayName: meta.displayName,
                containerName: containerName,
                readOnly: meta.readOnly,
                mountTarget: nextMountTarget,
              );
              if (ok) _reveal(vol, '');
              return ok;
            } else if (!alreadyMounted) {
              final ok = await _mounts.mount(
                vol: vol,
                path: '',
                displayName: meta.displayName,
                containerName: containerName,
                readOnly: meta.readOnly,
                mountTarget: nextMountTarget,
              );
              if (ok) _reveal(vol, '');
              return ok;
            }
          }
          return true;
        }
      case ChannelMethods.getStorageVolumes:
        return _storage.volumes(); // the computer's drives, listed like Android's SD cards
      case ChannelMethods.getDeviceCapabilityProfile:
        return _capabilityProfile();
      case ChannelMethods.getAppVersion:
        return desktopAppVersion;
      case ChannelMethods.getContainerSizeInfo:
        return desktopContainerSizeInfo(args['uri']);
      case ChannelMethods.resolveRawStoragePath:
        return desktopRawStoragePath(args['uri']);
      case ChannelMethods.exportAppSettingsFile:
        return desktopExportSettingsFile(args['contents'], args['fileName']);
      case ChannelMethods.importAppSettingsFile:
        return desktopImportSettingsFile();
      case ChannelMethods.writeBackFile:
        return _transfers.writeBackFile(args);
      case ChannelMethods.getMirrorPushActivity:
        return {'activeCount': 0}; // no mirror proxy on desktop
      case ChannelMethods.purgeExpiredDerivedKeys:
        return <String>[]; // no cached derived keys on desktop

      // ── images ──
      case ChannelMethods.getImageThumbnail:
        return (await _imageThumbnail(args))?.bytes;
      case ChannelMethods.getImageThumbnailWithSize:
        {
          final t = await _imageThumbnail(args);
          return t == null ? null : {'bytes': t.bytes, 'width': t.width, 'height': t.height};
        }
      case ChannelMethods.encodeImage:
        return _images.encode(args);
      case ChannelMethods.probeImageDimensions:
        return _probeImageDimensions(args);

      // ── video thumbnails ── (null on any failure: the callers treat that as "no thumbnail for this video")
      case ChannelMethods.getVideoThumbnail:
        return (await _videoThumbnail(args))?.bytes;
      case ChannelMethods.getVideoThumbnailWithSize:
        {
          final t = await _videoThumbnail(args);
          return t == null ? null : {'bytes': t.bytes, 'width': t.width, 'height': t.height};
        }

      // ── window security ──
      case ChannelMethods.setSecureScreen:
        return _windowSecurity.setProtected(args['enabled'] as bool? ?? false);

      // ── other applications ──
      case ChannelMethods.launchUrl:
        return _external.launchUrl(args['url'] as String? ?? '');
      case ChannelMethods.openLocalFileWithApp:
        return _external.openLocalFile(args['filePath'] as String? ?? '');
      case ChannelMethods.getLocalFileUri:
        return args['filePath'] is String ? Uri.file(args['filePath'] as String).toString() : null;
      case ChannelMethods.openWithApp:
        return _openVaultFileWithApp(args);
      case ChannelMethods.shareFile:
        return _shareVaultFiles(args);
      case ChannelMethods.shareLocalFile:
        return _shareLocalFiles(args);
      case ChannelMethods.setSensitiveClipboardText:
        return DesktopTransferService.instance.setSensitiveClipboardText(
          (args['text'] as String?) ?? '',
        );
      case ChannelMethods.clearSensitiveClipboardText:
        return DesktopTransferService.instance.clearSensitiveClipboardText(
          expectedText: args['expectedText'] as String?,
        );
      case ChannelMethods.readExternalFileBytes:
        return _external.readFileBytes(
          args['uri'] as String? ?? '',
          maxBytes: args['maxBytes'] as int?,
        );
      case ChannelMethods.writeExternalFileBytes:
        await _external.writeFileBytes(
          (args['destinationPath'] ?? args['destinationTreeUri']) as String,
          args['fileName'] as String,
          args['bytes'] as Uint8List,
        );
        return null;

      // ── AVIF pictures ──
      case ChannelMethods.getAvifInfo:
        return _avifInfo(args);
      case ChannelMethods.decodeAvifFrame:
        return _avifFrame(args);
      case ChannelMethods.decodeAvif:
        return _avifAll(args);

      // ── Audio and video editing (mediaedit/) ──
      case ChannelMethods.videoEditProbe:
        return _mediaEdit.probeVideo(args);
      case ChannelMethods.videoEditExport:
        return _mediaEdit.exportVideo(args);
      case ChannelMethods.audioEditProbe:
        return _mediaEdit.probeAudio(args);
      case ChannelMethods.audioEditWaveform:
        return _mediaEdit.waveform(args);
      case ChannelMethods.audioEditExport:
        return _mediaEdit.exportAudio(args);
      case ChannelMethods.cancelVideoEdit:
      case ChannelMethods.cancelAudioEdit:
        _mediaEdit.cancel(args['opId']);
        return null;

      // ── QR codes in pictures (the desktop has no camera scan) ──
      case ChannelMethods.queryCategoryIndex:
        return _categoryIndex.query(args);
      case ChannelMethods.decodeQrImage:
        return _qr.decode(args);
      case ChannelMethods.isQrImageImportAvailable:
        return _qr.isAvailable();
      case ChannelMethods.encodeQrCode:
        return _qr.encode(args);

      // ── comic reader (.cbz) ──
      case ChannelMethods.bookOpen:
        return _book(() => _books.open(args));
      case ChannelMethods.bookReadEntry:
        return _book(() => _books.readEntry(args));
      case ChannelMethods.bookClose:
        await _books.close(args);
        return null;
      case ChannelMethods.bookCover:
        return _book(() => _books.cover(args));

      // ── PDF viewer ──
      case ChannelMethods.openPdf:
        return _pdfCall(() => _openPdf(args));
      case ChannelMethods.getPdfPageSize:
        return _pdfCall(() => _pdf.pageSize((args['handle'] as num).toInt(), (args['pageIndex'] as num).toInt()));
      case ChannelMethods.getPdfPageText:
        return _pdfCall(
          () => _pdf.text(
            (args['handle'] as num).toInt(),
            (args['pageIndex'] as num).toInt(),
            boxes: args['boxes'] == true,
          ),
        );
      case ChannelMethods.getPdfPageLinks:
        return _pdfCall(() => _pdf.links((args['handle'] as num).toInt(), (args['pageIndex'] as num).toInt()));
      case ChannelMethods.renderPdfPage:
        return _pdfCall(
          () => _pdf.render(
            (args['handle'] as num).toInt(),
            (args['pageIndex'] as num).toInt(),
            (args['width'] as num).toInt(),
            (args['height'] as num).toInt(),
            forPrint: args['forPrint'] == true,
            turned: args['turned'] == true,
          ),
        );
      case ChannelMethods.closePdf:
        await _pdf.close((args['handle'] as num).toInt());
        return null;

      // ── digests ──
      case ChannelMethods.hashBytesSha256:
        return _hash.bytesHex(veHashSha256, args['bytes'] as Uint8List);
      case ChannelMethods.hashBytesMd5:
        return _hash.bytesHex(veHashMd5, args['bytes'] as Uint8List);
      case ChannelMethods.beginHashSession:
        await _hash.begin((args['opId'] as num).toInt(), (args['algorithms'] as List<Object?>).cast<String>());
        return null;
      case ChannelMethods.updateHashSession:
        await _hash.update((args['opId'] as num).toInt(), args['bytes'] as Uint8List);
        return null;
      case ChannelMethods.finishHashSession:
        return _hash.finish((args['opId'] as num).toInt());
      case ChannelMethods.discardHashSession:
        await _hash.discard((args['opId'] as num).toInt());
        return null;
      case ChannelMethods.cancelHashCompute:
        _hash.cancel((args['opId'] as num).toInt());
        return null;
      case ChannelMethods.computeExternalFileHash:
        return _hash.computeExternalFile(
          args['uri'] as String,
          (args['algorithms'] as List<Object?>).cast<String>(),
          (args['opId'] as num?)?.toInt() ?? 0,
        );

      // ── single-file encryption tool ──
      case ChannelMethods.encryptSingleFile:
        return _singleFileCrypt(args, encrypt: true);
      case ChannelMethods.encryptSingleFileFromMemory:
        return _singleFileFromMemory(args);
      case ChannelMethods.decryptSingleFile:
        return _singleFileCrypt(args, encrypt: false);
      case ChannelMethods.decryptSingleFileToMemory:
        return _singleFileToMemory(args);
      case ChannelMethods.splitContainer:
        await _splitJoin.split(args);
        return null;
      case ChannelMethods.joinContainer:
        await _splitJoin.join(args);
        return null;
      case ChannelMethods.cancelSplitJoin:
        if (args['opId'] is num) {
          // split / join and single-file encryption both run in the engine
          _nativeLocal.opCancel((args['opId'] as num).toInt());
        }
        return true; // Android answers true here

      // ── change a container's password ──
      case ChannelMethods.changeContainerPassword:
        return _changePassword(args, luks: false);
      case ChannelMethods.changeLuksContainerPassword:
        return _changePassword(args, luks: true);

      case ChannelMethods.probeContainerFormat:
        return await pool.call('probe', [args['filePath']]) as String;
      case ChannelMethods.unlockContainer:
        return _unlock(args);
      case ChannelMethods.cancelUnlock:
        _nativeLocal.requestCancelUnlock(args['volId'] as int);
        return null;
      case ChannelMethods.lockContainer:
        return _lock(args['filePath'] as String);

      // ── raw drives (Android: USB mass storage over OTG) ──
      // A disk or partition holding a BitLocker / VeraCrypt / LUKS volume, addressed as `usb:<device path>` like the
      // Android USB sources so the rest of the app (cards, re-unlock, lock) treats it the same way.
      case ChannelMethods.listUsbDevices:
        return _listDrives();
      case ChannelMethods.requestUsbPermission:
        return _driveAccessible(args['deviceName'] as String);
      case ChannelMethods.unlockUsbContainer:
        return _unlockDrive(args);

      // ── OS mounts (Android: the folder DocumentsProvider) ──
      case ChannelMethods.mountContainerFolder:
        {
          final uri = args['filePath'] as String;
          final vol = _vol(uri);
          final path = (args['path'] as String?) ?? '';
          final meta = _meta[vol];
          final ok = await _mounts.mount(
            vol: vol,
            path: path,
            displayName: args['displayName'] as String?,
            containerName: p.basenameWithoutExtension(uri),
            readOnly: meta?.readOnly ?? false,
            mountTarget: meta?.mountTarget,
          );
          if (ok) _reveal(vol, path);
          return ok;
        }
      case ChannelMethods.unmountContainerFolder:
        return _mounts.unmount(vol: _vol(args['filePath']), path: (args['path'] as String?) ?? '');
      case ChannelMethods.getMountedContainerFolders:
        {
          final vol = _volByUri[args['filePath']];
          return vol == null ? <Object?>[] : _mounts.paths(vol);
        }
      case ChannelMethods.getOsMountStatus:
        {
          final vol = _volByUri[args['filePath']];
          final path = (args['path'] as String?) ?? '';
          final reason = await _mounts.unsupportedReason();
          final err = vol == null ? null : _mounts.lastErrorFor(vol, path);
          return <String, Object?>{
            'supported': reason == null,
            'unsupportedReason': ?reason,
            'mountPoint': vol == null ? null : _mounts.mountPointOf(vol, path),
            'lastError': ?err,
          };
        }
      case ChannelMethods.revealOsMountPoint:
        {
          final vol = _volByUri[args['filePath']];
          if (vol == null) return false;
          final path = (args['path'] as String?) ?? '';
          if (_mounts.mountPointOf(vol, path) == null) return false;
          _reveal(vol, path);
          return true;
        }
      case ChannelMethods.lockCliVault:
        {
          final name = args['name'];
          if (name is! String || name.isEmpty) {
            throw PlatformException(code: 'INVALID_ARGS', message: 'name required');
          }
          final result = await _cliAgent.lockVault(
            name: name,
            containerPath: args['containerPath'] as String?,
            force: args['force'] == true,
          );
          return <String, Object?>{'ok': result.ok, 'code': result.code, 'message': result.message};
        }

      case ChannelMethods.listDirectory:
        {
          final r = await pool.call('list', [_vol(args['filePath']), (args['dirPath'] as String?) ?? '']) as List<Object?>;
          _throwFor(r[0] as int);
          // null = the listing failed (an I/O error the filesystem backend reported), as on Android; callers of
          // listDirectory already treat null as a failed listing. An empty folder is an empty list.
          if (r[0] != veOk) return null;
          return (r[1] as List<Object?>).cast<String>();
        }
      // The `...Media...` pair is what the viewers use (full-resolution images, prefetch, players). On Android
      // they run on their own executor so a long media read cannot starve browsing; the engine here is already
      // reached through worker isolates, so they are the same calls. Leaving them unanswered made every image
      // open with "size 0" and never get past its thumbnail.
      case ChannelMethods.getFileSize:
      case ChannelMethods.getMediaFileSize:
        return _size(await pool.call('fileSize', [_vol(args['filePath']), args['fileName']]) as int);
      case ChannelMethods.getFolderSize:
        return _size(await pool.call('folderSize', [_vol(args['filePath']), args['dirPath']]) as int);
      case ChannelMethods.readFileChunk:
      case ChannelMethods.readMediaFileChunk:
        {
          final r = await pool.call('read', [
            _vol(args['filePath']),
            args['fileName'],
            (args['offset'] as num).toInt(),
            (args['length'] as num).toInt(),
          ]) as List<Object?>;
          final rc = r[0] as int;
          if (rc == veOk) {
            // The engine answers OK with no bytes at the end of a file (every kind of slot); the channel contract
            // is null there, as on Android, so no caller has to tell an empty chunk from a failed read.
            final bytes = r[1] as Uint8List;
            return bytes.isEmpty ? null : bytes;
          }
          _throwFor(rc);
          return null; // failure, same as the native side
        }
      case ChannelMethods.writeFileChunk:
        return _ok(await pool.call('write', [
          _vol(args['filePath']),
          args['fileName'],
          (args['offset'] as num).toInt(),
          args['data'] as Uint8List,
        ]) as int);
      case ChannelMethods.createDirectory:
        return _ok(await pool.call('mkdir', [_vol(args['filePath']), args['dirPath']]) as int);
      case ChannelMethods.renameFile:
        return _ok(await pool.call('rename', [_vol(args['filePath']), args['oldPath'], args['newPath']]) as int);
      case ChannelMethods.deleteFile:
        return _ok(await pool.call('delete', [_vol(args['filePath']), args['fileName']]) as int);
      case ChannelMethods.setLastModifiedTime:
        return _ok(await pool.call('setMtime', [
          _vol(args['filePath']),
          args['fileName'],
          (args['epochSeconds'] as num).toInt(),
        ]) as int);
      case ChannelMethods.copyFile:
        return _withActivity(() async => _ok(await pool.call('copy', [
              _vol(args['srcUri']),
              args['srcPath'],
              _vol(args['destUri']),
              args['destPath'],
              (args['opId'] as num?)?.toInt() ?? 0,
            ]) as int));
      case ChannelMethods.cancelCopy:
        if (args['opId'] is num) _nativeLocal.opCancel((args['opId'] as num).toInt());
        return null;
      case ChannelMethods.getSpaceInfo:
        {
          final r = await pool.call('space', [_vol(args['filePath'])]) as List<Object?>;
          if (r[0] != veOk) return null;
          return (r[1] as List<Object?>).cast<int>();
        }

      // ── folder vaults (gocryptfs / Cryptomator / CryFS) ──
      case ChannelMethods.probeDroppedPaths:
        return _probeDroppedPaths(args);
      case ChannelMethods.pickCryptomatorVault:
        return _pickFolderVault(veFvCryptomator);
      case ChannelMethods.pickGocryptfsVault:
        return _pickFolderVault(veFvGocryptfs);
      case ChannelMethods.pickCryfsVault:
        return _pickFolderVault(veFvCryfs);
      case ChannelMethods.unlockCryptomatorVault:
        return _unlockFolderVault(args, veFvCryptomator);
      case ChannelMethods.unlockGocryptfsVault:
        return _unlockFolderVault(args, veFvGocryptfs);
      case ChannelMethods.unlockCryfsVault:
        return _unlockFolderVault(args, veFvCryfs);
      case ChannelMethods.createCryptomatorVault:
        return _createFolderVault(args, veFvCryptomator);
      case ChannelMethods.createGocryptfsVault:
        return _createFolderVault(args, veFvGocryptfs);
      case ChannelMethods.createCryfsVault:
        return _createFolderVault(args, veFvCryfs);
      case ChannelMethods.changeCryptomatorVaultPassword:
        return _changeFolderVaultPassword(args, veFvCryptomator);
      case ChannelMethods.changeGocryptfsVaultPassword:
        return _changeFolderVaultPassword(args, veFvGocryptfs);
      case ChannelMethods.changeCryfsVaultPassword:
        return _changeFolderVaultPassword(args, veFvCryfs);
      case ChannelMethods.migrateCryptomatorVault:
        return _migrateCryptomatorVault(args);
      case ChannelMethods.probeCryptomatorVault:
        return _probeCryptomatorVault(args);
      case ChannelMethods.getCryptomatorKeyFileBackup:
        return _vaultOpenPrefs.getBackupKeyFiles(args['uri'] as String);
      case ChannelMethods.setCryptomatorKeyFileBackup:
        return _vaultOpenPrefs.setBackupKeyFiles(args['uri'] as String, args['enabled'] == true);
      case ChannelMethods.clearVaultOpenPreferences:
        return _vaultOpenPrefs.clear(args['uri'] as String);
      case ChannelMethods.listVaultSymlinks:
        return _listVaultSymlinks(args);
      case ChannelMethods.readVaultSymlink:
        return _readVaultSymlink(args);
      case ChannelMethods.createVaultSymlink:
        return _createVaultSymlink(args);
      case ChannelMethods.getHiddenEntryCount:
        return _hiddenEntryCount(args);
      // Block-device volumes have nothing to flush or batch; a folder vault does.
      case ChannelMethods.finishWrite:
        return _folderVaultFinishWrite(args);
      case ChannelMethods.beginBatchWrite:
        return _folderVaultBatch(args, kind: 0, begin: true);
      case ChannelMethods.endBatchWrite:
        return _folderVaultBatch(args, kind: 0, begin: false);
      case ChannelMethods.beginBatchDelete:
        return _folderVaultBatch(args, kind: 1, begin: true);
      case ChannelMethods.endBatchDelete:
        return _folderVaultBatch(args, kind: 1, begin: false);
    }

    final (handledByCrypto, cryptoResult) = await _crypto.handle(call.method, args);
    if (handledByCrypto) return cryptoResult;

    if (_androidOnlyDefaults.containsKey(call.method)) return _androidOnlyDefaults[call.method];

    // Android-only features answer null quietly (see desktop_method_support.dart); anything else is a gap.
    if (desktopAndroidOnlyMethods.contains(call.method)) return null;

    if (kDebugMode && _warned.add(call.method)) {
      debugPrint('[desktop-engine] not implemented yet: ${call.method} (replying null)');
    }
    return null;
  }

  // ── folder vaults (gocryptfs / Cryptomator / CryFS) ────────────────────
  //
  // A vault is an ordinary directory. Unlocking parks it in a volume slot (same allocator as
  // containers), after which every file call (list, read, write, copy, import, export, ...) goes
  // through the usual slot-addressed path -- the engine routes it to the vault. Only the
  // format-specific entry points live here.

  static const Map<int, String> _fvWireNames = {
    veFvGocryptfs: 'gocryptfs',
    veFvCryptomator: 'cryptomator',
    veFvCryfs: 'cryfs',
  };

  String? _fvStateDir;
  late final _VaultOpenPrefs _vaultOpenPrefs = _VaultOpenPrefs(_folderVaultPrefsFile);

  Future<File> _folderVaultPrefsFile() async {
    final support = await getApplicationSupportDirectory();
    return File(p.join(support.path, 'vault_open_prefs.json'));
  }

  /// CryFS keeps per-vault integrity state outside the vault; it has to survive restarts.
  Future<String> _folderVaultStateDir() async {
    final cached = _fvStateDir;
    if (cached != null) return cached;
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'cryfs-state'));
    await dir.create(recursive: true);
    return _fvStateDir = dir.path;
  }

  /// Folder picker. `looksLikeVault` says whether the chosen directory is a vault of the format the
  /// caller asked for; `format` is whatever format it actually looks like (null = none).
  Future<Object?> _pickFolderVault(int expected) async {
    final dir = await getDirectoryPath();
    if (dir == null) return null;
    final detected = await pool.call('fvProbe', [dir]) as int;
    return {
      'uri': dir,
      'displayName': p.basename(dir),
      'looksLikeVault': detected == expected,
      'format': _fvWireNames[detected],
    };
  }

  /// Describes paths dropped on the dashboard for the "add a vault" flow: a file is a candidate container
  /// (its real format is probed once it is selected), a folder is probed for a gocryptfs / Cryptomator /
  /// CryFS vault (`format` null = a folder that is no vault). Paths that no longer exist are left out.
  Future<Object?> _probeDroppedPaths(Map<Object?, Object?> args) async {
    final out = <Map<String, Object?>>[];
    for (final path in ((args['paths'] as List<Object?>?) ?? const []).whereType<String>()) {
      final type = await FileSystemEntity.type(path);
      if (type == FileSystemEntityType.file) {
        out.add({'uri': path, 'displayName': p.basename(path), 'isDirectory': false, 'format': null});
      } else if (type == FileSystemEntityType.directory) {
        final detected = await pool.call('fvProbe', [path]) as int;
        out.add({
          'uri': path,
          'displayName': p.basename(path),
          'isDirectory': true,
          'format': _fvWireNames[detected],
        });
      }
    }
    return out;
  }

  /// Slot for [uri]: the one it already holds, else the first free one.
  Future<int> _claimSlot(String uri) async {
    final existing = _volByUri[uri];
    if (existing != null) return existing;
    final slots = await _slotCount();
    for (var i = 0; i < slots; i++) {
      if (!_uriByVol.containsKey(i)) return i;
    }
    throw PlatformException(code: 'MAX_CONTAINERS', message: 'Maximum $slots containers already mounted');
  }

  Future<Never> _busyException(String path, {required String kind}) async {
    final cli = await _cliAgent.findVault(path);
    if (cli != null) {
      throw PlatformException(
        code: 'VAULT_BUSY_CLI',
        message: cli.describeConflict(),
        details: cli.toDetails(),
      );
    }
    throw PlatformException(
      code: 'C++_ERROR',
      message: 'This $kind is already open in another VaultExplorer process (for example the command-line tool)',
    );
  }

  Never _fvFail(int rc, String? message, {String wrongPassword = 'Incorrect password'}) {
    if (rc == veErrAuthFailed) {
      throw PlatformException(code: 'AUTH_FAIL', message: wrongPassword, details: 'INCORRECT_PASSWORD');
    }
    if (rc == veErrInvalidArg) {
      throw PlatformException(code: 'C++_ERROR', message: 'Invalid arguments');
    }
    if (rc == veErrBusy) {
      throw PlatformException(
          code: 'C++_ERROR',
          message: 'This vault is already open in another VaultExplorer process (for example the command-line tool)');
    }
    throw PlatformException(code: 'INVALID_VAULT', message: message ?? 'Not a valid vault (code $rc)');
  }

  Future<Object?> _unlockFolderVault(Map<Object?, Object?> args, int format) async {
    final root = args['filePath'] as String;

    // Already unlocked: hand back the live session rather than failing on the occupied slot.
    final live = _volByUri[root];
    if (live != null && (_meta[live]?.isFolderVault ?? false)) {
      final r = await pool.call('list', [live, '']) as List<Object?>;
      if (r[0] == veOk) {
        return {
          'volId': live,
          'files': (r[1] as List<Object?>).cast<String>(),
          'matchedCipherId': 255,
          'matchedHashId': 255,
          'containerFormat': _meta[live]!.format,
        };
      }
      _forget(live); // the engine no longer has it; unlock afresh
    }

    final vol = await _claimSlot(root);
    emit('onUnlockStarted', {'volId': vol});

    final password = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    final preserved = args['preservedKey'] is String ? base64Decode(args['preservedKey'] as String) : null;
    final Map<Object?, Object?> result;
    try {
      result = await _withActivity(() async => await pool.call('fvUnlock', [
            {
              'path': root,
              'volId': vol,
              'format': format,
              'password': password,
              'combinedKey': preserved,
              'readOnly': args['readOnly'] == true,
              'backupKeyFiles': await _vaultOpenPrefs.getBackupKeyFiles(root),
              'localStateDir': await _folderVaultStateDir(),
              'tempDir': Directory.systemTemp.path,
            },
          ])) as Map<Object?, Object?>;
    } finally {
      password.fillRange(0, password.length, 0);
    }

    final rc = result['rc'] as int;
    if (rc == veErrBusy) await _busyException(root, kind: 'vault');
    if (rc != veOk) _fvFail(rc, result['message'] as String?);

    final wire = result['format'] as String;
    _volByUri[root] = vol;
    _uriByVol[vol] = root;
    _meta[vol] = _SessionMeta(
      displayName: (args['displayName'] as String?) ?? p.basename(root),
      format: wire,
      readOnly: args['readOnly'] == true,
      mountTarget: DesktopMountTarget.fromMap(args['mountTarget']),
    );
    // CryFS hands back a derived key for the Android "remember" fast path; desktop has no keystore
    // to hold it, so it is not surfaced.
    final derived = result['derivedKey'];
    if (derived is Uint8List) derived.fillRange(0, derived.length, 0);
    _exposeAfterUnlock(vol, root, args);
    return {
      'volId': vol,
      'files': (result['files'] as List<Object?>).cast<String>(),
      'matchedCipherId': 255,
      'matchedHashId': 255,
      'containerFormat': wire,
    };
  }

  Future<bool> _createFolderVault(Map<Object?, Object?> args, int format) async {
    final root = args['filePath'] as String;
    await Directory(root).create(recursive: true);
    final password = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    final cipherName = (args['cipher'] as String?) ?? '';
    try {
      final r = await _withActivity(() async => await pool.call('fvCreate', [
            {
              'path': root,
              'format': format,
              'password': password,
              // gocryptfs: AES-256-GCM / XChaCha20-Poly1305 / AES-SIV; CryFS takes the name as is.
              'cipher': switch (cipherName) { 'xchacha20-poly1305' => 1, 'aes-siv' => 2, _ => 0 },
              'plaintextNames': false,
              'deterministicNames': args['deterministicNames'] == true,
              'longNameMax': (args['longNameMax'] as num?)?.toInt() ?? 0,
              'blockSize': (args['blockSize'] as num?)?.toInt() ?? 0,
              'cipherName': format == veFvCryfs ? cipherName : '',
              'userEntropy': args['userEntropy'] as Uint8List?,
              'localStateDir': await _folderVaultStateDir(),
              'tempDir': Directory.systemTemp.path,
            },
          ])) as Map<Object?, Object?>;
      if (r['rc'] != veOk && kDebugMode) debugPrint('[desktop-engine] folder vault create failed: ${r['message']}');
      return r['rc'] == veOk;
    } finally {
      password.fillRange(0, password.length, 0);
    }
  }

  Future<bool> _changeFolderVaultPassword(Map<Object?, Object?> args, int format) async {
    final oldPw = Uint8List.fromList(utf8.encode((args['oldPassword'] as String?) ?? ''));
    final newPw = Uint8List.fromList(utf8.encode((args['newPassword'] as String?) ?? ''));
    try {
      final r = await _withActivity(() async => await pool.call('fvChangePassword', [
            {'path': args['filePath'], 'format': format, 'oldPassword': oldPw, 'newPassword': newPw},
          ])) as Map<Object?, Object?>;
      final rc = r['rc'] as int;
      if (rc != veOk) _fvFail(rc, r['message'] as String?);
      return true;
    } finally {
      oldPw.fillRange(0, oldPw.length, 0);
      newPw.fillRange(0, newPw.length, 0);
    }
  }

  Future<bool> _migrateCryptomatorVault(Map<Object?, Object?> args) async {
    // The native side refuses whatever the UI showed: a vault open in this app must not be rewritten under it.
    if (_volByUri.containsKey(args['filePath'])) {
      throw PlatformException(code: 'VAULT_UNLOCKED', message: 'The vault is unlocked in this app. Lock it first.');
    }
    final pw = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    try {
      final r = await _withActivity(() async => await pool.call('fvMigrate', [
            {'path': args['filePath'], 'password': pw},
          ])) as Map<Object?, Object?>;
      final rc = r['rc'] as int;
      if (rc != veOk) _fvFail(rc, r['message'] as String?);
      return true;
    } finally {
      pw.fillRange(0, pw.length, 0);
    }
  }

  /// Password-free Cryptomator format check (0 unknown, 7 migratable, 8 current, -8 config not synced yet,
  /// 6 too old); never throws.
  Future<int> _probeCryptomatorVault(Map<Object?, Object?> args) async {
    final path = args['filePath'];
    if (path is! String) return 0;
    try {
      return await pool.call('fvProbeCryptomator', [path]) as int;
    } catch (_) {
      return 0;
    }
  }

  /// Symlinks work on any unlocked slot (ext/NTFS containers and Cryptomator vaults), so these look the
  /// slot up by path rather than requiring a folder vault.
  Future<Object?> _listVaultSymlinks(Map<Object?, Object?> args) async {
    final vol = _volByUri[args['filePath']];
    if (vol == null) return <Object?>[];
    final r = await pool.call('listSymlinks', [vol, (args['dirPath'] as String?) ?? '']) as List<Object?>;
    return r[0] == veOk ? r[1] : <Object?>[];
  }

  Future<Object?> _readVaultSymlink(Map<Object?, Object?> args) async {
    final vol = _volByUri[args['filePath']];
    if (vol == null) return null;
    final r = await pool.call('readSymlink', [vol, args['path'] as String]) as List<Object?>;
    return r[0] == veOk ? r[1] : null;
  }

  /// False when the filesystem/vault refuses the link; session and read-only problems throw like the other writes.
  Future<bool> _createVaultSymlink(Map<Object?, Object?> args) async {
    final vol = _volByUri[args['filePath']];
    if (vol == null) throw PlatformException(code: 'NOT_UNLOCKED', message: 'NOT_UNLOCKED');
    final rc = await pool.call('createSymlink', [vol, args['path'] as String, args['target'] as String]) as int;
    return _ok(rc);
  }

  Future<int> _hiddenEntryCount(Map<Object?, Object?> args) async {
    final vol = _volByUri[args['filePath']];
    if (vol == null || !(_meta[vol]?.isFolderVault ?? false)) return -1;
    final n = await pool.call('fvHidden', [vol, (args['dirPath'] as String?) ?? '']) as int;
    return n < 0 ? -1 : n;
  }

  /// The slot a call names, but only if it is a folder vault (finishWrite carries a volId, the batch
  /// calls a vault path).
  int? _folderVaultSlot(Map<Object?, Object?> args) {
    final vol = args['volId'] is num ? (args['volId'] as num).toInt() : _volByUri[args['filePath']];
    if (vol == null) return null;
    return (_meta[vol]?.isFolderVault ?? false) ? vol : null;
  }

  Future<bool> _folderVaultFinishWrite(Map<Object?, Object?> args) async {
    final vol = _folderVaultSlot(args);
    if (vol == null) return true; // containers have nothing to finish
    final path = (args['path'] ?? args['fileName']) as String?;
    if (path == null) return true;
    return await pool.call('fvFinishWrite', [vol, path]) == veOk;
  }

  Future<bool> _folderVaultBatch(Map<Object?, Object?> args, {required int kind, required bool begin}) async {
    final vol = _folderVaultSlot(args);
    if (vol == null) return true;
    return await pool.call('fvBatch', [vol, kind, begin]) == veOk;
  }

  // ── picking ────────────────────────────────────────────────────────────

  Future<Object?> _pickContainer() async {
    final file = await openFile();
    if (file == null) return null;
    // On desktop the container "URI" is simply its filesystem path.
    return {'uri': file.path, 'displayName': p.basename(file.path)};
  }

  /// Multi-select picker shared by "add a vault" and keyfile selection. A file's `uri` is simply its
  /// filesystem path on desktop (keyfile "paths" handed back to unlock/create are the same value).
  Future<Object?> _pickFiles() async {
    final files = await openFiles();
    return [
      for (final f in files) {'uri': f.path, 'displayName': p.basename(f.path)},
    ];
  }

  // ── creation ───────────────────────────────────────────────────────────

  /// Android shows ACTION_CREATE_DOCUMENT, builds the container in a staging file, then copies it to
  /// the chosen document. Here: a save dialog, then the container is built next to the destination
  /// under a temporary name and renamed into place only once it is complete, so a failed or
  /// cancelled creation never leaves a half-written file at the chosen path.
  Future<Object?> _createContainer(Map<Object?, Object?> args) async {
    final location = await getSaveLocation(suggestedName: args['displayName'] as String?);
    if (location == null) return {'success': false, 'uri': null};
    final destination = location.path;
    final staging = '$destination.vaultexplorer-part';

    final password = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    final createHidden = args['createHiddenVolume'] == true && ((args['containerFormat'] as num?)?.toInt() ?? 0) == 0;
    final hiddenPassword = createHidden
        ? Uint8List.fromList(utf8.encode((args['hiddenPassword'] as String?) ?? ''))
        : null;
    final entropy = args['userEntropy'] is Uint8List ? args['userEntropy'] as Uint8List : null;

    int rc;
    try {
      rc = await _withActivity(() async => await pool.call('createContainer', [
            {
              'path': staging,
              'password': password,
              'pim': (args['pim'] as num?)?.toInt() ?? 0,
              'sizeBytes': (args['sizeBytes'] as num).toInt(),
              'fileSystem': (args['fileSystem'] as String?) ?? 'fat',
              'containerFormat': (args['containerFormat'] as num?)?.toInt() ?? 0,
              'cipherId': (args['cipherId'] as num?)?.toInt() ?? 255,
              'hashId': (args['hashId'] as num?)?.toInt() ?? 255,
              'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
              'quickFormat': args['quickFormat'] == true,
              'userEntropy': entropy,
              'hiddenPassword': hiddenPassword,
              'hiddenFileSystem': args['hiddenFileSystem'] as String?,
              'hiddenSizeBytes': (args['hiddenSizeBytes'] as num?)?.toInt() ?? 0,
              'hiddenPim': (args['hiddenPim'] as num?)?.toInt() ?? 0,
              'hiddenCipherId': (args['hiddenCipherId'] as num?)?.toInt() ?? 255,
              'hiddenHashId': (args['hiddenHashId'] as num?)?.toInt() ?? 255,
              'hiddenKeyfilePaths':
                  (args['hiddenKeyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
            },
          ]) as int);
    } finally {
      password.fillRange(0, password.length, 0);
      hiddenPassword?.fillRange(0, hiddenPassword.length, 0);
      entropy?.fillRange(0, entropy.length, 0);
    }

    if (rc != veOk) {
      try {
        await File(staging).delete();
      } on FileSystemException {
        // nothing was created
      }
      throw PlatformException(
        code: 'C++_ERROR',
        message: rc == -1
            ? 'Could not create the container file (or open a keyfile) at $destination'
            : 'Container creation failed (code $rc)',
      );
    }

    try {
      await File(staging).rename(destination);
    } on FileSystemException catch (e) {
      try {
        await File(staging).delete();
      } on FileSystemException {
        // best effort
      }
      throw PlatformException(code: 'C++_ERROR', message: 'Could not save the container to $destination: ${e.message}');
    }
    return {'success': true, 'uri': destination};
  }

  // ── lifecycle ──────────────────────────────────────────────────────────

  Future<int> _slotCount() async {
    return _maxVolumes ??= ((await pool.call('init') as Map)['maxVolumes'] as int);
  }

  /// The slot a composite call works in: [key]'s live session when there is one, else the first slot that is neither
  /// in a session nor held by another composite call. The caller releases it through [_compositeBusy].
  Future<int> _compositeSlot(String? key) async {
    final slots = await _slotCount();
    final live = key == null ? null : _volByUri[key];
    if (live != null) {
      _compositeBusy.add(live);
      return live;
    }
    for (var i = 0; i < slots; i++) {
      if (!_uriByVol.containsKey(i) && !_compositeBusy.contains(i)) {
        _compositeBusy.add(i);
        return i;
      }
    }
    throw PlatformException(code: 'MAX_CONTAINERS', message: 'No free volume slots available');
  }

  Future<Object?> _unlock(Map<Object?, Object?> args) async {
    final uri = args['filePath'] as String;
    final protectHidden = args['protectHiddenVolume'] == true;

    int? vol = _volByUri[uri];
    if (vol == null) {
      final slots = await _slotCount();
      for (var i = 0; i < slots; i++) {
        if (!_uriByVol.containsKey(i)) {
          vol = i;
          break;
        }
      }
      if (vol == null) {
        throw PlatformException(code: 'MAX_CONTAINERS', message: 'Maximum $slots containers already mounted');
      }
    }

    emit('onUnlockStarted', {'volId': vol});

    final password = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    final hidden = protectHidden
        ? Uint8List.fromList(utf8.encode((args['hiddenVolumePassword'] as String?) ?? ''))
        : null;
    final preserved = args['preservedKey'] is String ? base64Decode(args['preservedKey'] as String) : null;

    final result = await _withActivity(() => pool.call('unlock', [
          {
            'path': uri,
            'volId': vol,
            'password': password,
            'pim': (args['pim'] as num?)?.toInt() ?? 0,
            'cipherId': (args['cipherId'] as num?)?.toInt() ?? 255,
            'hashId': (args['hashId'] as num?)?.toInt() ?? 255,
            'preservedKey': preserved,
            'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
            'readOnly': args['readOnly'] == true,
            'hiddenPassword': hidden,
            'hiddenPim': (args['hiddenVolumePim'] as num?)?.toInt() ?? 0,
            'hiddenCipherId': (args['hiddenVolumeCipherId'] as num?)?.toInt() ?? 255,
            'hiddenHashId': (args['hiddenVolumeHashId'] as num?)?.toInt() ?? 255,
            'hiddenKeyfilePaths':
                (args['hiddenVolumeKeyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
          },
        ])) as Map;
    password.fillRange(0, password.length, 0);
    hidden?.fillRange(0, hidden.length, 0);

    final rc = result['rc'] as int;
    switch (rc) {
      case veOk:
        _volByUri[uri] = vol;
        _uriByVol[vol] = uri;
        _meta[vol] = _SessionMeta(
          displayName: (args['displayName'] as String?) ?? p.basename(uri),
          format: result['format'] as String,
          readOnly: args['readOnly'] == true,
          mountTarget: DesktopMountTarget.fromMap(args['mountTarget']),
        );
        _exposeAfterUnlock(vol, uri, args);
        return {
          'volId': vol,
          'files': (result['files'] as List<Object?>).cast<String>(),
          'matchedCipherId': result['cipherId'],
          'matchedHashId': result['hashId'],
          'containerFormat': result['format'],
        };
      case veErrFailed:
        final code = protectHidden
            ? 'INCORRECT_HIDDEN_VOLUME_CREDENTIALS'
            : 'INCORRECT_PASSWORD_OR_INVALID_CONTAINER';
        throw PlatformException(code: 'AUTH_FAIL', message: code, details: code);
      case veErrCancelled:
        throw PlatformException(code: 'CANCELLED', message: 'Unlock cancelled');
      case -1:
        throw PlatformException(code: 'C++_ERROR', message: 'Could not open the container file (or a keyfile)');
      case veErrMountFailed:
        throw PlatformException(code: 'C++_ERROR', message: 'Container decrypted but its filesystem could not be mounted');
      case veErrBusy:
        await _busyException(uri, kind: 'container');
      default:
        throw PlatformException(code: 'C++_ERROR', message: 'Native unlock failed (code $rc)');
    }
  }

  // ── raw drives ─────────────────────────────────────────────────────────

  /// The disks the OS lists, in the shape the USB sheet reads (`deviceName`, `productName`, `hasPermission`) plus the
  /// extra keys the desktop list shows (`detail`, `bus`, `sizeBytes`, `inUse`, `system`, `formats`).
  Future<List<Map<String, Object?>>> _listDrives() async {
    final rows = (await pool.call('listBlockDevices', const [])) as List<Object?>;
    return [
      for (final r in rows)
        () {
          final d = Map<String, Object?>.from(r as Map);
          final path = d['path'] as String;
          final name = (d['name'] as String?) ?? '';
          final bus = (d['bus'] as String?) ?? '';
          final size = (d['sizeBytes'] as num?)?.toInt() ?? 0;
          return <String, Object?>{
            'deviceName': path,
            'productName': name.isNotEmpty ? name : p.basename(path),
            'hasPermission': d['readable'] == true,
            'detail': [
              if (size > 0) _formatDriveSize(size),
              if (bus.isNotEmpty) bus.toUpperCase(),
              path,
            ].join(' · '),
            'bus': bus,
            'sizeBytes': size,
            'inUse': d['inUse'] == true,
            'system': d['system'] == true,
            'formats': d['formats'],
          };
        }(),
    ];
  }

  /// "Request permission" has no dialog on desktop: the OS either lets this process open the disk or it does not.
  /// Re-checks, which also covers a user who has just added themselves to the `disk` group and restarted.
  Future<bool> _driveAccessible(String device) async {
    final rows = (await pool.call('listBlockDevices', const [])) as List<Object?>;
    for (final r in rows) {
      final d = r as Map;
      if (d['path'] == device) return d['readable'] == true;
    }
    return false;
  }

  /// Drive sizes the way drive vendors print them (decimal units): "931.5 GB".
  static String _formatDriveSize(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    var v = bytes.toDouble();
    var i = 0;
    while (v >= 1000 && i < units.length - 1) {
      v /= 1000;
      i++;
    }
    return '${v.toStringAsFixed(i == 0 || v >= 100 ? 0 : 1)} ${units[i]}';
  }

  /// Why the OS would not open the drive, in words a person can act on (the unlock sheet shows the message as is).
  String _driveOpenError(int rc, int osError, String device) {
    final os = osError != 0 ? ' (system error $osError)' : '';
    switch (rc) {
      case veErrDeviceNotFound:
        return 'This drive is no longer available. It may have been unplugged or renumbered by the system. '
            'Refresh the list and select it again.';
      case veErrDevicePermission:
        return Platform.isWindows
            ? 'Windows only lets administrators open a disk directly. Restart VaultExplorer with "Run as administrator" and try again.$os'
            : 'Permission denied opening $device. Reading a disk directly needs root, membership of the "disk" group, '
                'or a udev rule that gives your user access to it.$os';
      case veErrDeviceBusy:
        return 'The system is using this drive or one of its partitions (it is mounted). Unmount it first, '
            'or mount it read-only.$os';
      default:
        return 'Could not open this drive. It may already be open, may not be a disk, or reported a read error.$os';
    }
  }

  Future<Object?> _unlockDrive(Map<Object?, Object?> args) async {
    final device = args['deviceName'] as String;
    final uri = 'usb:$device';
    final protectHidden = args['protectHiddenVolume'] == true;

    int? vol = _volByUri[uri];
    if (vol == null) {
      final slots = await _slotCount();
      for (var i = 0; i < slots; i++) {
        if (!_uriByVol.containsKey(i)) {
          vol = i;
          break;
        }
      }
      if (vol == null) {
        throw PlatformException(code: 'MAX_CONTAINERS', message: 'Maximum $slots containers already mounted');
      }
    }

    emit('onUnlockStarted', {'volId': vol});

    final password = Uint8List.fromList(utf8.encode((args['password'] as String?) ?? ''));
    final hidden = protectHidden
        ? Uint8List.fromList(utf8.encode((args['hiddenVolumePassword'] as String?) ?? ''))
        : null;
    final preserved = args['preservedKey'] is String ? base64Decode(args['preservedKey'] as String) : null;

    final result = await _withActivity(() => pool.call('unlockDevice', [
          {
            'path': device,
            'volId': vol,
            'password': password,
            'pim': (args['pim'] as num?)?.toInt() ?? 0,
            'cipherId': (args['cipherId'] as num?)?.toInt() ?? 255,
            'hashId': (args['hashId'] as num?)?.toInt() ?? 255,
            'preservedKey': preserved,
            'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
            'readOnly': args['readOnly'] == true,
            'hiddenPassword': hidden,
            'hiddenPim': (args['hiddenVolumePim'] as num?)?.toInt() ?? 0,
            'hiddenCipherId': (args['hiddenVolumeCipherId'] as num?)?.toInt() ?? 255,
            'hiddenHashId': (args['hiddenVolumeHashId'] as num?)?.toInt() ?? 255,
            'hiddenKeyfilePaths':
                (args['hiddenVolumeKeyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
          },
        ])) as Map;
    password.fillRange(0, password.length, 0);
    hidden?.fillRange(0, hidden.length, 0);

    final rc = result['rc'] as int;
    switch (rc) {
      case veOk:
        _volByUri[uri] = vol;
        _uriByVol[vol] = uri;
        _meta[vol] = _SessionMeta(
          displayName: (args['displayName'] as String?) ?? p.basename(device),
          format: result['format'] as String,
          readOnly: args['readOnly'] == true,
          mountTarget: DesktopMountTarget.fromMap(args['mountTarget']),
        );
        _exposeAfterUnlock(vol, uri, args);
        return {
          'volId': vol,
          'files': (result['files'] as List<Object?>).cast<String>(),
          'matchedCipherId': result['cipherId'],
          'matchedHashId': result['hashId'],
          'containerFormat': result['format'],
        };
      case veErrFailed:
        // The same answer the Android USB path gives for "no volume on this device opened with these credentials":
        // null, which the sheet reports as incorrect credentials.
        return null;
      case veErrCancelled:
        throw PlatformException(code: 'CANCELLED', message: 'Unlock cancelled');
      case -1:
        throw PlatformException(code: 'C++_ERROR', message: 'Could not open a keyfile');
      case veErrMountFailed:
        throw PlatformException(code: 'C++_ERROR', message: 'Drive decrypted but its filesystem could not be mounted');
      case veErrDeviceNotFound:
      case veErrDevicePermission:
      case veErrDeviceBusy:
      case veErrDeviceOpen:
        throw PlatformException(
          code: switch (rc) {
            veErrDeviceNotFound => 'DEVICE_NOT_FOUND',
            veErrDevicePermission => 'DEVICE_PERMISSION',
            veErrDeviceBusy => 'DEVICE_BUSY',
            _ => 'DEVICE_OPEN',
          },
          message: _driveOpenError(rc, (result['osError'] as num?)?.toInt() ?? 0, device),
        );
      default:
        throw PlatformException(code: 'C++_ERROR', message: 'Native unlock failed (code $rc)');
    }
  }

  /// Opens a mounted folder in the OS file manager. There is no sidebar entry for it yet and the mounts
  /// live under a hidden ~/.local path, so without this an explicit "expose" would look like nothing happened.
  void _reveal(int vol, String path) {
    final mp = _mounts.mountPointOf(vol, path);
    if (mp == null) return;
    // A bare drive letter ("Z:") means "the current directory on Z:"; Explorer needs "Z:\\".
    final target = (Platform.isWindows && mp.length == 2 && mp[1] == ':') ? '$mp\\' : mp;
    unawaited(_external.launch(target));
  }

  /// Android registers a container as a DocumentsProvider root at unlock (the per-container "document
  /// provider" setting) and re-exposes the folders the user had exposed before (`autoMountFolders`). The
  /// desktop equivalent is an OS mount of the whole vault / of those folders. Fire-and-forget: unlocking
  /// must not wait on (or fail because of) a mount; a failure is logged with its reason.
  void _exposeAfterUnlock(int vol, String uri, Map<Object?, Object?> args) {
    final whole = args['documentProvider'] == true;
    final folders = <String>[
      for (final f in (args['autoMountFolders'] as List?) ?? const <Object?>[])
        if (f is String && f.isNotEmpty) f,
    ];
    if (!whole && folders.isEmpty) return;
    final meta = _meta[vol];
    // A drive's URI is a device path ("usb:/dev/disk/by-id/usb-Vendor_3.2Gen1_0123"); its extension-less base name
    // would cut at a dot in the model name, so name the mount after the label the person sees instead.
    final container = uri.startsWith('usb:') ? (meta?.displayName ?? p.basename(uri)) : p.basenameWithoutExtension(uri);
    unawaited(() async {
      if (whole) {
        final ok = await _mounts.mount(
          vol: vol,
          path: '',
          displayName: meta?.displayName,
          containerName: container,
          readOnly: meta?.readOnly ?? false,
          mountTarget: meta?.mountTarget,
        );
        if (ok) {
          _reveal(vol, '');
        } else {
          debugPrint('[desktop-mounts] could not expose "$container": ${_mounts.lastError}');
        }
      }
      for (final f in folders) {
        final ok = await _mounts.mount(
          vol: vol,
          path: f,
          displayName: p.basename(f),
          containerName: container,
          readOnly: meta?.readOnly ?? false,
          mountTarget: meta?.mountTarget,
        );
        if (!ok) debugPrint('[desktop-mounts] could not expose "$f": ${_mounts.lastError}');
      }
    }());
  }

  Future<bool> _lock(String uri) async {
    final vol = _volByUri[uri];
    if (vol == null) return true; // already locked
    await _mediaServer?.closeVolume(vol); // stop streaming before the keys go
    await _pdf.closeVolume(vol); // and no renderer keeps pages of it
    await pool.call('lock', [vol]);
    _forget(vol);
    await _external.cleanupVolume(vol);
    await _archive.cleanupVolume(vol);
    await DesktopTransferService.instance.onVolumeLocked(vol);
    return true;
  }

  // ── sessions ───────────────────────────────────────────────────────────

  void _forget(int vol) {
    _videoThumbs.cancelVolume(vol);
    unawaited(_mediaServer?.closeVolume(vol));
    unawaited(_pdf.closeVolume(vol));
    _mounts.forgetVolume(vol); // the engine unmounts a slot's mounts when it locks it
    final uri = _uriByVol.remove(vol);
    if (uri != null) _volByUri.remove(uri);
    _meta.remove(vol);
  }

  /// The ground truth the dashboard reconciles against (on start-up and every resume): every session
  /// that is REALLY active in the engine right now. A session the engine no longer has (wiped, e.g.
  /// by a panic lock) is dropped here too. Replying `null`/empty makes the app conclude nothing is
  /// mounted and lock everything -- so this must be accurate.
  Future<Object?> _activeSessions() async {
    final sessions = <Map<String, Object?>>[];
    for (final entry in _uriByVol.entries.toList()) {
      final vol = entry.key;
      final r = await pool.call('list', [vol, '']) as List<Object?>;
      if (r[0] == veErrNotUnlocked) {
        _forget(vol);
        await _external.cleanupVolume(vol);
        await _archive.cleanupVolume(vol);
        continue;
      }
      final meta = _meta[vol];
      sessions.add({
        'volId': vol,
        'uri': entry.value,
        'displayName': meta?.displayName ?? p.basename(entry.value),
        'containerFormat': meta?.format ?? 'unknown',
        'readOnly': meta?.readOnly ?? false,
        'files': (r[1] as List<Object?>).cast<String>(),
      });
    }
    return {'sessions': sessions};
  }

  /// Same tiering rule as the Android DeviceCapabilityProfiler (cores + memory class), with a fixed
  /// desktop memory class: it only decides thumbnail concurrency and cache budgets.
  Map<String, Object?> _capabilityProfile() {
    final cores = Platform.numberOfProcessors;
    const memoryClassMb = 512;
    // A computer is not a phone: thumbnails are decoded natively now (a few MiB each) and the machine has the RAM,
    // so only a 1-2 thread machine is "low". (The tier sizes the Dart-side thumbnail concurrency and caches.)
    final tier = cores <= 2 ? 'LOW' : (cores >= 6 ? 'HIGH' : 'MEDIUM');
    return {'tier': tier, 'cores': cores, 'memoryClassMb': memoryClassMb, 'isLowRamDevice': false};
  }

  /// Reads a whole vault file in 8 MiB steps. Null on failure; IMAGE_TOO_LARGE above [maxBytes].
  Future<Uint8List?> _readWholeVaultFile(int vol, String path, int maxBytes) async {
    final size = await pool.call('fileSize', [vol, path]) as int;
    if (size < 0) {
      _throwFor(-size);
      return null;
    }
    if (size == 0) return Uint8List(0);
    if (size > maxBytes) {
      throw PlatformException(
        code: 'IMAGE_TOO_LARGE',
        message: 'File is $size bytes; the limit for in-memory decoding is $maxBytes',
      );
    }
    final out = Uint8List(size);
    var offset = 0;
    while (offset < size) {
      final r = await pool.call('read', [vol, path, offset, math.min(8 << 20, size - offset)]) as List<Object?>;
      if (r[0] != veOk) return null;
      final chunk = r[1] as Uint8List;
      if (chunk.isEmpty) return null;
      out.setAll(offset, chunk);
      offset += chunk.length;
    }
    return out;
  }

  /// "Open with": a desktop app needs a real file, so one decrypted copy is made in a contained
  /// temp directory (see desktop_external.dart) and removed when the vault is locked.
  Future<bool> _openVaultFileWithApp(Map<Object?, Object?> args) async {
    final vol = _vol(args['filePath']);
    final fileName = args['fileName'] as String;
    final dest = await _external.reserveTempCopy(vol, fileName);
    final rc = await _withActivity(() => pool.call('export', [vol, fileName, dest, 0])) as int;
    if (rc != veOk) {
      await _external.cleanupVolume(vol);
      return false;
    }
    final opened = await _external.launch(dest);
    if (!opened) await _external.cleanupVolume(vol);
    return opened;
  }

  /// Shares vault files and/or folders via the native desktop share UI
  /// (`ve_desktop_transfer`).
  ///
  /// Matches Android: whenever folders are included, they are zipped straight
  /// from the vault (omitting [skipExtensions]) into a hardened share batch so
  /// both Windows' Share Sheet and Linux share targets receive `<name>.zip`
  /// files rather than raw directories.
  Future<bool> _shareVaultFiles(Map<Object?, Object?> args) async {
    final uri = args['filePath'] as String?;
    final rawNames = args['fileNames'];
    if (uri == null || uri.isEmpty || rawNames is! List) return false;
    final fileNames = [
      for (final item in rawNames)
        if (item is String && item.isNotEmpty) item,
    ];
    if (fileNames.isEmpty) return false;
    final directoryPaths = <String>{
      for (final d in (args['directoryPaths'] as List<Object?>?) ?? const [])
        if (d is String && d.isNotEmpty) d,
    };
    final skipExtensions = <String>[
      for (final ext in (args['skipExtensions'] as List<Object?>?) ?? const [])
        if (ext is String && ext.isNotEmpty) ext.toLowerCase(),
    ];

    final vol = _vol(uri);
    final meta = _meta[vol];
    final hasDirs = fileNames.any(directoryPaths.contains);

    if (hasDirs) {
      return _shareVaultItemsAsZips(
        vol: vol,
        fileNames: fileNames,
        directoryPaths: directoryPaths,
        skipExtensions: skipExtensions.toSet(),
      );
    }

    final container = MountedContainer(
      uri: uri,
      displayName: meta?.displayName ?? p.basename(uri),
      volId: vol,
      rootFiles: const <String>[],
      mountedAt: DateTime.fromMillisecondsSinceEpoch(0),
      totalSpace: 0,
      freeSpace: 0,
    );
    final entries = <DesktopTransferEntry>[
      for (final rel in fileNames)
        DesktopTransferEntry(
          container: container,
          vaultPath: rel,
          name: p.posix.basename(rel),
          isDir: directoryPaths.contains(rel),
          sizeBytes: 0,
          modifiedSecs: 0,
        ),
    ];
    return DesktopTransferService.instance.shareFiles(
      items: entries,
      skipExtensions: skipExtensions,
    );
  }

  /// Shares plain on-disk files and/or folders via the native desktop share UI.
  /// Folders are zipped into a hardened share batch so both Windows' Share
  /// Sheet and Linux share targets receive `<name>.zip` files.
  Future<bool> _shareLocalFiles(Map<Object?, Object?> args) async {
    final rawPaths = args['filePaths'];
    if (rawPaths is! List) return false;
    final filePaths = [
      for (final item in rawPaths)
        if (item is String && item.isNotEmpty) item,
    ];
    if (filePaths.isEmpty) return false;
    final directoryPaths = <String>{
      for (final d in (args['directoryPaths'] as List<Object?>?) ?? const [])
        if (d is String && d.isNotEmpty) d,
    };

    final hasDirs = filePaths.any(directoryPaths.contains);
    if (hasDirs) {
      return _shareLocalItemsAsZips(
        filePaths: filePaths,
        directoryPaths: directoryPaths,
      );
    }

    return DesktopTransferService.instance.shareLocalFiles(
      filePaths: filePaths,
      directoryPaths: directoryPaths,
    );
  }

  Future<bool> _shareVaultItemsAsZips({
    required int vol,
    required List<String> fileNames,
    required Set<String> directoryPaths,
    required Set<String> skipExtensions,
  }) async {
    final staging = DesktopTransferService.instance.staging;
    await DesktopTransferService.instance.ensureInitialized();
    final batch = await staging.createBatch(
      volId: vol,
      isClipboard: false,
      isShare: true,
    );
    final usedNames = <String>{};
    final items = <TransferManifestItem>[];
    try {
      for (final rel in fileNames) {
        final rawBase = p.posix.basename(rel);
        final zipPrefix = _safePosixSegment(rawBase);
        if (directoryPaths.contains(rel)) {
          final srcPaths = <String>[];
          final entryNames = <String>[];
          final modifiedSecs = <int>[];
          await _collectVaultZipEntries(
            vol: vol,
            vaultDir: rel,
            zipPrefix: zipPrefix,
            skipExtensions: skipExtensions,
            srcPaths: srcPaths,
            entryNames: entryNames,
            modifiedSecs: modifiedSecs,
          );
          if (srcPaths.isEmpty) {
            srcPaths.add(rel);
            entryNames.add('$zipPrefix/');
            modifiedSecs.add(0);
          }
          final zipName = uniqueNameAgainst(
            usedNames,
            _safeHostShareName('$zipPrefix.zip'),
          );
          usedNames.add(zipName.toLowerCase());
          final zipPath = p.join(batch.dirPath, zipName);
          final ok = await _createShareZip(
            srcVol: vol,
            srcPaths: srcPaths,
            entryNames: entryNames,
            modifiedSecs: modifiedSecs,
            zipPath: zipPath,
          );
          if (!ok) {
            await staging.cleanupBatch(batch.batchId);
            return false;
          }
          items.add(TransferManifestItem(
            vaultPath: '',
            name: zipName,
            isDir: false,
            sizeBytes: 0,
            modifiedSecs: 0,
            localPath: zipPath,
          ));
        } else {
          final outName = uniqueNameAgainst(
            usedNames,
            _safeHostShareName(rawBase),
          );
          usedNames.add(outName.toLowerCase());
          final destPath = p.join(batch.dirPath, outName);
          final rc = await _withActivity(
            () => pool.call('export', [vol, rel, destPath, 0]),
          ) as int;
          if (rc != veOk) {
            await staging.cleanupBatch(batch.batchId);
            return false;
          }
          items.add(TransferManifestItem(
            vaultPath: '',
            name: outName,
            isDir: false,
            sizeBytes: 0,
            modifiedSecs: 0,
            localPath: destPath,
          ));
        }
      }
      staging.markRealized(batch.batchId, isDrag: false);
      final manifest = TransferManifest(
        batchId: batch.batchId,
        volId: -1,
        stagingDir: '',
        items: items,
        preferVirtualStream: false,
        isSensitive: true,
      );
      return await DesktopTransferService.instance.sharePreparedBatch(
        manifest: manifest,
        batch: batch,
      );
    } catch (_) {
      await staging.cleanupBatch(batch.batchId);
      return false;
    }
  }

  Future<bool> _shareLocalItemsAsZips({
    required List<String> filePaths,
    required Set<String> directoryPaths,
  }) async {
    final staging = DesktopTransferService.instance.staging;
    await DesktopTransferService.instance.ensureInitialized();
    final batch = await staging.createBatch(
      volId: null,
      isClipboard: false,
      isShare: true,
    );
    final usedNames = <String>{};
    final items = <TransferManifestItem>[];
    try {
      for (final raw in filePaths) {
        final rawBase = p.basename(raw);
        final zipPrefix = _safePosixSegment(rawBase);
        if (directoryPaths.contains(raw)) {
          final srcPaths = <String>[];
          final entryNames = <String>[];
          final modifiedSecs = <int>[];
          await _collectLocalZipEntries(
            dir: Directory(raw),
            zipPrefix: zipPrefix,
            srcPaths: srcPaths,
            entryNames: entryNames,
            modifiedSecs: modifiedSecs,
          );
          if (srcPaths.isEmpty) {
            srcPaths.add(raw);
            entryNames.add('$zipPrefix/');
            modifiedSecs.add(0);
          }
          final zipName = uniqueNameAgainst(
            usedNames,
            _safeHostShareName('$zipPrefix.zip'),
          );
          usedNames.add(zipName.toLowerCase());
          final zipPath = p.join(batch.dirPath, zipName);
          final ok = await _createShareZip(
            srcVol: -1,
            srcPaths: srcPaths,
            entryNames: entryNames,
            modifiedSecs: modifiedSecs,
            zipPath: zipPath,
          );
          if (!ok) {
            await staging.cleanupBatch(batch.batchId);
            return false;
          }
          items.add(TransferManifestItem(
            vaultPath: '',
            name: zipName,
            isDir: false,
            sizeBytes: 0,
            modifiedSecs: 0,
            localPath: zipPath,
          ));
        } else {
          items.add(TransferManifestItem(
            vaultPath: '',
            name: p.basename(raw),
            isDir: false,
            sizeBytes: 0,
            modifiedSecs: 0,
            localPath: p.normalize(raw),
          ));
        }
      }
      staging.markRealized(batch.batchId, isDrag: false);
      final manifest = TransferManifest(
        batchId: batch.batchId,
        volId: -1,
        stagingDir: '',
        items: items,
        preferVirtualStream: false,
        isSensitive: false,
      );
      return await DesktopTransferService.instance.sharePreparedBatch(
        manifest: manifest,
        batch: batch,
      );
    } catch (_) {
      await staging.cleanupBatch(batch.batchId);
      return false;
    }
  }

  Future<bool> _createShareZip({
    required int srcVol,
    required List<String> srcPaths,
    required List<String> entryNames,
    required List<int> modifiedSecs,
    required String zipPath,
  }) async {
    final raw = await _withActivity(
      () => pool.call('archiveCreate', [
        srcVol,
        srcPaths,
        entryNames,
        modifiedSecs,
        -1,
        zipPath,
        0, // ArchiveFormatType.zip.code
        null,
        false,
        -1,
        0,
        0,
        null,
        0,
      ]),
    );
    if (raw is! List || raw.length < 2 || raw[0] != veOk || raw[1] is! Uint8List) {
      return false;
    }
    return ArchiveRecord.tryParse(raw[1] as Uint8List)?.status == 0;
  }

  Future<void> _collectVaultZipEntries({
    required int vol,
    required String vaultDir,
    required String zipPrefix,
    required Set<String> skipExtensions,
    required List<String> srcPaths,
    required List<String> entryNames,
    required List<int> modifiedSecs,
  }) async {
    final raw = await pool.call('list', [vol, vaultDir]) as List<Object?>;
    if (raw[0] != veOk) {
      throw StateError('Could not list vault folder for sharing');
    }
    final rows = (raw[1] as List<Object?>).cast<String>();
    var hasChild = false;
    for (final wire in rows) {
      if (wire.isEmpty || wire.startsWith('System:')) continue;
      final a = wire.indexOf('|');
      final b = a < 0 ? -1 : wire.indexOf('|', a + 1);
      final c = b < 0 ? -1 : wire.indexOf('|', b + 1);
      if (c < 0) continue;
      final isDir = wire[0] == 'D';
      final mtime = int.tryParse(wire.substring(b + 1, c)) ?? 0;
      final name = wire.substring(c + 1);
      if (name.isEmpty || name == '.' || name == '..' || name.contains('/')) {
        continue;
      }
      final childVault = vaultDir.isEmpty ? name : '$vaultDir/$name';
      final childEntry = '$zipPrefix/$name';
      if (isDir) {
        hasChild = true;
        await _collectVaultZipEntries(
          vol: vol,
          vaultDir: childVault,
          zipPrefix: childEntry,
          skipExtensions: skipExtensions,
          srcPaths: srcPaths,
          entryNames: entryNames,
          modifiedSecs: modifiedSecs,
        );
      } else {
        if (skipExtensions.isNotEmpty) {
          final dot = name.lastIndexOf('.');
          if (dot >= 0 && dot + 1 < name.length) {
            final ext = name.substring(dot + 1).toLowerCase();
            if (skipExtensions.contains(ext)) continue;
          }
        }
        hasChild = true;
        srcPaths.add(childVault);
        entryNames.add(childEntry);
        modifiedSecs.add(mtime);
      }
    }
    if (!hasChild) {
      srcPaths.add(vaultDir);
      entryNames.add('$zipPrefix/');
      modifiedSecs.add(0);
    }
  }

  Future<void> _collectLocalZipEntries({
    required Directory dir,
    required String zipPrefix,
    required List<String> srcPaths,
    required List<String> entryNames,
    required List<int> modifiedSecs,
  }) async {
    var hasChild = false;
    await for (final entity in dir.list(followLinks: false)) {
      final name = p.basename(entity.path);
      if (name.isEmpty || name == '.' || name == '..') continue;
      final childEntry = '$zipPrefix/$name';
      if (entity is Directory) {
        hasChild = true;
        await _collectLocalZipEntries(
          dir: entity,
          zipPrefix: childEntry,
          srcPaths: srcPaths,
          entryNames: entryNames,
          modifiedSecs: modifiedSecs,
        );
      } else if (entity is File) {
        hasChild = true;
        final stat = await entity.stat();
        srcPaths.add(entity.path);
        entryNames.add(childEntry);
        modifiedSecs.add(stat.modified.millisecondsSinceEpoch ~/ 1000);
      }
    }
    if (!hasChild) {
      srcPaths.add(dir.path);
      entryNames.add('$zipPrefix/');
      modifiedSecs.add(0);
    }
  }

  static String _safePosixSegment(String name) {
    final cleaned = name.replaceAll('/', '_').replaceAll('\u0000', '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') return 'item';
    return cleaned;
  }

  static String _safeHostShareName(String name) {
    if (Platform.isWindows) return hostSafeExportName(name);
    return _safePosixSegment(name);
  }

  // ── single-file encryption ─────────────────────────────────────────────

  /// Output file name rules, identical to the Android handler: encrypt appends .vxenc (.aes for
  /// cipher index 2, .age from 100 up); decrypt strips .vxenc / .aes / .enc / .age, otherwise adds
  /// .decrypted.
  static String _singleFileOutName(String source, bool encrypt, int cipherIndex) {
    final name = p.basename(source);
    final lower = name.toLowerCase();
    if (encrypt) {
      if (cipherIndex >= 100) return '$name.age';
      if (cipherIndex == 2) return lower.endsWith('.aes') ? name : '$name.aes';
      return lower.endsWith('.vxenc') ? name : '$name.vxenc';
    }
    final stripped = lower.endsWith('.vxenc')
        ? name.substring(0, name.length - 6)
        : (lower.endsWith('.aes') || lower.endsWith('.enc') || lower.endsWith('.age'))
            ? name.substring(0, name.length - 4)
            : '$name.decrypted';
    return stripped.isEmpty ? 'decrypted_file' : stripped;
  }

  /// View-only decrypt: nothing is created on any file system.
  Future<Object?> _singleFileToMemory(Map<Object?, Object?> args) async {
    final sourceUri = args['sourceUri'] as String?;
    final maxBytes = (args['maxBytes'] as num?)?.toInt() ?? 0;
    if (sourceUri == null || sourceUri.isEmpty || maxBytes <= 0) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'sourceUri and maxBytes are required');
    }
    final source = desktopRawStoragePath(sourceUri) ?? sourceUri;
    // Armored age is about a third larger than its plaintext.
    if (await File(source).length() > maxBytes * 2) {
      throw PlatformException(code: 'TOO_LARGE', message: 'Too large to view');
    }
    final password = Uint8List.fromList(utf8.encode((args['passphrase'] as String?) ?? ''));
    final List<Object?> reply;
    try {
      reply = await _withActivity(() async => await pool.call('singleFileToMemory', [
            {
              'src': source,
              'password': password,
              'maxBytes': maxBytes,
              'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
            },
          ]) as List<Object?>);
    } finally {
      password.fillRange(0, password.length, 0);
    }
    final rc = reply[0] as int;
    if (rc == veOk) return (reply[1] as TransferableTypedData).materialize().asUint8List();
    throw switch (rc) {
      -1 => PlatformException(code: 'C++_ERROR', message: 'Could not open the source file or a keyfile'),
      veErrNoMemory => PlatformException(code: 'TOO_LARGE', message: 'Too large to view'),
      veErrUnsupported =>
        PlatformException(code: 'AGE_NOT_PASSPHRASE', message: 'Encrypted to a public key, not a passphrase'),
      veErrTooLarge => PlatformException(code: 'AGE_WORK_FACTOR', message: 'Unsupported scrypt work factor'),
      _ => PlatformException(code: 'AUTH_FAIL', message: 'Incorrect password or keyfiles, or corrupted file'),
    };
  }

  /// The first of [wanted], "name (1)" and so on that nothing in [dir] has.
  static Future<String> _freeOutputPath(String dir, String wanted, {required String appended}) async {
    var dest = '';
    for (final name in numberedNames(wanted, appended: appended)) {
      dest = p.join(dir, name);
      if (await FileSystemEntity.type(dest, followLinks: false) == FileSystemEntityType.notFound) break;
    }
    return dest;
  }

  static Future<void> _dropStaging(String staging) async {
    try {
      await File(staging).delete();
    } on FileSystemException {
      // nothing was created
    }
  }

  static Future<void> _publishStaging(String staging, String dest) async {
    try {
      await File(staging).rename(dest);
    } on FileSystemException catch (e) {
      await _dropStaging(staging);
      throw PlatformException(code: 'C++_ERROR', message: 'Could not save the result to $dest: ${e.message}');
    }
  }

  /// Encrypts typed text. There is no source file, so a destination folder is required, and the plaintext
  /// reaches the engine in memory only.
  Future<Object?> _singleFileFromMemory(Map<Object?, Object?> args) async {
    final data = args['data'] as Uint8List?;
    final destArg = args['destinationPath'] as String?;
    // A bare file name: the text's name is typed by the user and must not leave the destination folder.
    final fileName = p.basename((args['fileName'] as String?) ?? '');
    if (data == null || fileName.isEmpty || fileName == '.' || fileName == '..' ||
        destArg == null || destArg.isEmpty || destArg.startsWith('content:')) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'data, fileName and destinationPath are required');
    }
    final opId = (args['opId'] as num?)?.toInt() ?? 0;
    final cipher = (args['cipherIndex'] as num?)?.toInt() ?? 0;
    if (cipher == 102 && data.length > 1948) {
      throw PlatformException(code: 'QR_TOO_LARGE', message: 'Too large for a QR code');
    }
    await Directory(destArg).create(recursive: true);
    final wanted = _singleFileOutName(fileName, true, cipher);
    final dest = await _freeOutputPath(destArg, wanted, appended: p.extension(wanted));
    final staging = '$dest.vaultexplorer-part';

    final password = Uint8List.fromList(utf8.encode((args['passphrase'] as String?) ?? ''));
    if (opId > 0) _nativeLocal.opRegister(opId, veOpCopy);
    int rc;
    try {
      rc = await _withActivity(() async => await pool.call('singleFileFromMemory', [
            {
              'data': data,
              'dest': staging,
              'cipher': cipher,
              'password': password,
              'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
              'opId': opId,
            },
          ]) as int);
    } finally {
      password.fillRange(0, password.length, 0);
      if (opId > 0) _nativeLocal.opUnregister(opId);
    }

    if (rc != veOk) {
      await _dropStaging(staging);
      if (rc == veErrCancelled) throw PlatformException(code: 'CANCELLED', message: 'Encryption cancelled');
      if (rc == -1) {
        throw PlatformException(code: 'C++_ERROR', message: 'Could not open a keyfile or create the output file');
      }
      throw PlatformException(code: 'CRYPTO_ERROR', message: 'Encryption failed');
    }
    await _publishStaging(staging, dest);
    return true;
  }

  /// The output is built under a temporary name beside its destination and renamed into place only
  /// when complete, so a wrong password, a cancel or a crash never leaves a partial file. Nothing is
  /// replaced: a taken name gets a number ("backup (1)").
  Future<Object?> _singleFileCrypt(Map<Object?, Object?> args, {required bool encrypt}) async {
    final sourceUri = args['sourceUri'] as String?;
    if (sourceUri == null || sourceUri.isEmpty) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'sourceUri is required');
    }
    // A picked file arrives as a path, a staged vault file or scanned QR backup as a file: URI.
    final source = desktopRawStoragePath(sourceUri) ?? sourceUri;
    final opId = (args['opId'] as num?)?.toInt() ?? 0;
    final cipher = encrypt ? ((args['cipherIndex'] as num?)?.toInt() ?? 0) : 0;
    // 102 is armored age for a QR code, which holds a source of 1,948 bytes at most.
    if (cipher == 102 && await File(source).length() > 1948) {
      throw PlatformException(code: 'QR_TOO_LARGE', message: 'Too large for a QR code');
    }
    final destArg = args['destinationPath'] as String?;
    final dir = (destArg != null && destArg.isNotEmpty && !destArg.startsWith('content:'))
        ? destArg
        : p.dirname(source);
    await Directory(dir).create(recursive: true);
    final wanted = _singleFileOutName(source, encrypt, cipher);
    final dest = await _freeOutputPath(dir, wanted, appended: encrypt ? p.extension(wanted) : '');
    final staging = '$dest.vaultexplorer-part';

    final password = Uint8List.fromList(utf8.encode((args['passphrase'] as String?) ?? ''));
    if (opId > 0) _nativeLocal.opRegister(opId, veOpCopy);
    int rc;
    try {
      rc = await _withActivity(() async => await pool.call('singleFile', [
            {
              'src': source,
              'dest': staging,
              'encrypt': encrypt,
              'cipher': cipher,
              'password': password,
              'keyfilePaths': (args['keyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
              'opId': opId,
            },
          ]) as int);
    } finally {
      password.fillRange(0, password.length, 0);
      if (opId > 0) _nativeLocal.opUnregister(opId);
    }

    if (rc != veOk) {
      await _dropStaging(staging);
      if (rc == veErrCancelled) {
        throw PlatformException(code: 'CANCELLED', message: encrypt ? 'Encryption cancelled' : 'Decryption cancelled');
      }
      if (rc == -1) {
        throw PlatformException(code: 'C++_ERROR', message: 'Could not open the source file, a keyfile, or create the output file');
      }
      if (encrypt) throw PlatformException(code: 'CRYPTO_ERROR', message: 'Encryption failed');
      // The engine answers these two for age files only.
      if (rc == veErrUnsupported) {
        throw PlatformException(code: 'AGE_NOT_PASSPHRASE', message: 'Encrypted to a public key, not a passphrase');
      }
      if (rc == veErrTooLarge) {
        throw PlatformException(code: 'AGE_WORK_FACTOR', message: 'Unsupported scrypt work factor');
      }
      throw PlatformException(code: 'AUTH_FAIL', message: 'Incorrect password or keyfiles, or corrupted file');
    }

    await _publishStaging(staging, dest);
    // The encrypted copy exists by now. Failing to remove the original is not a failure of the tool, but it is
    // reported (false) so the caller can tell the user the original is still there.
    if (encrypt && args['deleteOriginalAfter'] == true) {
      return SecureTempFile.wipeAndDelete(File(source));
    }
    return true;
  }

  // ── password change ────────────────────────────────────────────────────

  /// VeraCrypt answers a bool (like Android); LUKS reports a wrong old password as AUTH_FAIL and any
  /// other failure as INVALID_VAULT, which the dialog turns into specific messages.
  Future<Object?> _changePassword(Map<Object?, Object?> args, {required bool luks}) async {
    final uri = args['uri'] as String?;
    final newPassword = (args['newPassword'] as String?) ?? '';
    final newKeyfiles = (args['newKeyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[];
    if (uri == null || uri.isEmpty || (newPassword.isEmpty && newKeyfiles.isEmpty)) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'uri and newPassword required');
    }
    final oldBytes = Uint8List.fromList(utf8.encode((args['oldPassword'] as String?) ?? ''));
    final newBytes = Uint8List.fromList(utf8.encode(newPassword));
    int rc;
    try {
      rc = await _withActivity(() async => await pool.call('changePassword', [
            {
              'path': uri,
              'containerFormat': luks ? 1 : 0,
              'oldPassword': oldBytes,
              'newPassword': newBytes,
              'oldPim': (args['oldPim'] as num?)?.toInt() ?? 0,
              'newPim': (args['newPim'] as num?)?.toInt() ?? 0,
              'cipherId': (args['cipherId'] as num?)?.toInt() ?? 255,
              'hashId': (args['hashId'] as num?)?.toInt() ?? 255,
              'oldKeyfilePaths': (args['oldKeyfilePaths'] as List<Object?>?)?.cast<String>() ?? const <String>[],
              'newKeyfilePaths': newKeyfiles,
            },
          ]) as int);
    } finally {
      oldBytes.fillRange(0, oldBytes.length, 0);
      newBytes.fillRange(0, newBytes.length, 0);
    }
    if (rc == -1) {
      throw PlatformException(code: 'C++_ERROR', message: 'Could not open the container file (or a keyfile)');
    }
    if (luks) {
      if (rc == veOk) return true;
      if (rc == veErrAuthFailed) throw PlatformException(code: 'AUTH_FAIL', message: 'Incorrect password');
      throw PlatformException(code: 'INVALID_VAULT', message: "Could not change the LUKS container's password");
    }
    return rc == veOk;
  }

  // ── helpers ────────────────────────────────────────────────────────────

  /// Parses the arguments shared by `getImageThumbnail` and `getImageThumbnailWithSize` (the names Android's handler
  /// reads) and runs the request. A vault file belongs to a mounted volume (NOT_MOUNTED otherwise, as for every other
  /// call); a local one is a path on this machine: absolute already (archive previews), or relative to the folder
  /// that was added.
  Future<ThumbnailResult?> _imageThumbnail(Map<Object?, Object?> args) {
    final fileName = args['fileName'] as String;
    final isLocal = args['isLocalStorage'] == true;
    return _images.thumbnail(
      isLocal ? null : _vol(args['filePath']),
      !isLocal ? fileName : (p.isAbsolute(fileName) ? fileName : p.join(args['filePath'] as String, fileName)),
      targetSize: (args['targetSize'] as num?)?.toInt() ?? 180,
      quality: (args['quality'] as num?)?.toInt() ?? 70,
      preserveAlpha: args['preserveAlpha'] == true,
      hostFile: isLocal,
    );
  }

  /// `probeImageDimensions` (the names Android's handler reads): the upright size of each file from its header alone, as
  /// one flat list [w0, h0, w1, h1, ...] with 0, 0 where it could not be read. A vault file belongs to a mounted volume
  /// (NOT_MOUNTED otherwise); a local one is a path on this machine, absolute already or relative to the folder that
  /// was added.
  Future<List<int>> _probeImageDimensions(Map<Object?, Object?> args) {
    final root = args['filePath'];
    final names = args['fileNames'];
    if (root is! String || names is! List) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'filePath and fileNames required');
    }
    final files = names.cast<String>();
    if (args['isLocalStorage'] == true) {
      return DesktopImageProbe(
        readRange: readHostRange,
      ).probeAll([for (final f in files) p.isAbsolute(f) ? f : p.join(root, f)]);
    }
    final vol = _vol(root);
    return DesktopImageProbe(
      readRange: (path, offset, length) async {
        final r = await pool.call('read', [vol, path, offset, length]) as List<Object?>;
        return r[0] == veOk ? r[1] as Uint8List : null;
      },
    ).probeAll(files);
  }

  /// Parses the arguments shared by `getVideoThumbnail` and `getVideoThumbnailWithSize` (same names Android's
  /// handler reads) and runs the request.
  Future<VideoThumbnail?> _videoThumbnail(Map<Object?, Object?> args) {
    final fileName = args['fileName'] as String;
    final isLocal = args['isLocalStorage'] == true;
    final timeUs = (args['timeUs'] as num?)?.toInt();
    return _videoThumbs.thumbnail(
      VideoThumbnailRequest(
        // A vault file belongs to a mounted volume (NOT_MOUNTED otherwise, as for every other call). A local one
        // is a path on this machine: absolute already (archive previews), or relative to the folder that was added.
        volId: isLocal ? null : _vol(args['filePath']),
        path: !isLocal
            ? fileName
            : (p.isAbsolute(fileName) ? fileName : p.join(args['filePath'] as String, fileName)),
        isLocalFile: isLocal,
        targetSize: (args['targetSize'] as num?)?.toInt() ?? 180,
        strategy: ThumbnailGenerationStrategy.fromJson(args['strategy'] as String?),
        framePosition: (args['framePosition'] as num?)?.toDouble() ?? 0.12,
        explicitTimeUs: timeUs != null && timeUs >= 0 ? timeUs : null,
      ),
    );
  }

  int _vol(Object? uri) {
    final vol = _volByUri[uri];
    if (vol == null) {
      // Same code + message the Android side uses for a path with no mounted session (the Dart
      // callers test for NOT_MOUNTED, e.g. the vault-info and settings screens).
      throw PlatformException(code: 'NOT_MOUNTED', message: 'Container not mounted');
    }
    return vol;
  }

  // The three AVIF calls answer what Android's bridge answers (vault_crypto_api.dart reads them): null when the
  // picture cannot be decoded. The decoding runs in the media pool (a decode can take a while), never in the vault
  // pool. An engine built without libavif answers null as well.

  Uint8List? _avifBytes(Map<Object?, Object?> args) {
    final bytes = args['avifBytes'];
    return bytes is Uint8List && bytes.isNotEmpty ? bytes : null;
  }

  Future<List<int>?> _avifInfo(Map<Object?, Object?> args) async {
    final bytes = _avifBytes(args);
    return bytes == null ? null : _nativeThumbs.avifInfo(bytes);
  }

  Future<Map<String, Object?>?> _avifFrame(Map<Object?, Object?> args) async {
    final bytes = _avifBytes(args);
    final index = args['frameIndex'];
    if (bytes == null || index is! num || index < 0) return null;
    final decoded = await _nativeThumbs.avifDecode(bytes, frameIndex: index.toInt());
    if (decoded == null || decoded.frames.isEmpty) return null;
    final frame = decoded.frames.single;
    return {'rgbaBytes': frame.rgba, 'durationMs': frame.durationMs};
  }

  Future<Map<String, Object?>?> _avifAll(Map<Object?, Object?> args) async {
    final bytes = _avifBytes(args);
    if (bytes == null) return null;
    final decoded = await _nativeThumbs.avifDecode(bytes);
    if (decoded == null) return null;
    return {
      'width': decoded.width,
      'height': decoded.height,
      'totalDurationMs': decoded.totalDurationMs,
      'frames': [
        for (final f in decoded.frames) {'rgbaBytes': f.rgba, 'durationMs': f.durationMs},
      ],
    };
  }

  /// Runs a reader call and turns its errors into the PlatformExceptions the reader screens expect.
  Future<T> _book<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on BookReaderError catch (e) {
      throw PlatformException(code: e.code, message: e.message);
    }
  }

  /// Runs a PDF viewer call and turns its errors into the PlatformExceptions the viewer expects.
  Future<T> _pdfCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DesktopPdfError catch (e) {
      throw PlatformException(code: e.code, message: e.message);
    } on BookReaderError catch (e) {
      throw PlatformException(code: e.code, message: e.message);
    }
  }

  /// `openPdf` names either a file on this machine (`localUri`) or one in an unlocked vault (`filePath` +
  /// `fileName`). Either way the renderer is handed ranged reads, so nothing is staged on disk.
  Future<Map<String, Object?>> _openPdf(Map<Object?, Object?> args) async {
    final password = args['password'] as String?;
    final local = args['localUri'];
    if (local is String && local.isNotEmpty) {
      final path = local.startsWith('file:') ? Uri.parse(local).toFilePath() : local;
      return _pdf.open(await _openBookSource({'localPathOrUri': path}), password: password);
    }
    final vol = _vol(args['filePath']);
    final source = await _openBookSource({'volId': vol, 'vaultPath': args['fileName']});
    return _pdf.open(source, volId: vol, password: password);
  }

  /// The file a `bookOpen` / `bookCover` call names: `localPathOrUri` is a path on this machine, otherwise `volId` +
  /// `vaultPath` is a file of an unlocked slot (read through the engine, nothing is staged on disk).
  Future<BookByteSource> _openBookSource(Map<Object?, Object?> args) async {
    final local = args['localPathOrUri'];
    if (local is String && local.isNotEmpty) {
      final source = await HostFileByteSource.open(local);
      if (source == null) throw const BookReaderError('FILE_NOT_FOUND', 'Could not open file');
      return source;
    }
    final volId = args['volId'];
    final path = args['vaultPath'];
    if (volId is! num || path is! String || path.isEmpty) {
      throw const BookReaderError('INVALID_ARGS', 'volId+vaultPath or localPathOrUri required');
    }
    final vol = volId.toInt();
    final size = await pool.call('fileSize', [vol, path]) as int;
    if (size < 0) {
      // A negative size is minus the error: a slot that is not unlocked is "not mounted", as on Android.
      throw size == -veErrNotUnlocked
          ? const BookReaderError('NOT_MOUNTED', 'Container not mounted')
          : const BookReaderError('FILE_NOT_FOUND', 'Could not open file');
    }
    return FunctionByteSource(
      size: size,
      read: (offset, length) async {
        final r = await pool.call('read', [vol, path, offset, length]) as List<Object?>;
        return r[0] == veOk ? r[1] as Uint8List : Uint8List(0);
      },
    );
  }

  Future<BookThumbnail?> _bookThumbnail(Uint8List data, int targetSize, int quality) async {
    try {
      return await _images.thumbnailFromBytes(data, targetSize: targetSize, quality: quality);
    } on PlatformException catch (e) {
      throw BookReaderError(e.code, e.message ?? e.code);
    }
  }

  void _throwFor(int rc) {
    if (rc == veErrNotUnlocked) {
      throw PlatformException(code: 'NOT_UNLOCKED', message: 'NOT_UNLOCKED');
    }
    if (rc == veErrReadOnly) {
      throw PlatformException(code: 'READ_ONLY', message: 'READ_ONLY: container is mounted read-only');
    }
  }

  bool _ok(int rc) {
    _throwFor(rc);
    return rc == veOk;
  }

  /// Engine sizes are >= 0, -1 for a path that does not exist (what the Dart layer already treats as
  /// "missing", as on Android), or -veErr* for a session problem.
  int _size(int v) {
    if (v >= 0) return v;
    if (v == -veErrFailed) return -1;
    _throwFor(-v);
    return -1;
  }

  Future<T> _withActivity<T>(Future<T> Function() body) async {
    _activity++;
    _pump ??= Timer.periodic(const Duration(milliseconds: 100), (_) => _drainEvents());
    try {
      return await body();
    } finally {
      _activity--;
      _drainEvents();
      if (_activity == 0) {
        _pump?.cancel();
        _pump = null;
      }
    }
  }

  void _drainEvents() {
    for (final e in _nativeLocal.pollEvents()) {
      if (e.kind == veEventUnlockProgress) {
        emit('onUnlockProgress', {
          'volId': e.volId,
          'attempted': e.i[0],
          'total': e.i[1],
          'hashId': e.i[2],
          'cipherId': e.i[3],
          'containerFormat': veFormatWireName(e.i[4]),
          'slot': e.n0,
        });
      }
      if (e.kind == veEventSplitJoinProgress) {
        emit('onSplitJoinProgress', {'opId': e.opId, 'bytesDone': e.n0, 'bytesTotal': e.n1});
      }
      if (e.kind == veEventRepairLog) {
        emit('onRepairLog', {'opId': e.opId, 'message': e.text});
      }
      if (e.kind == veEventMediaProgress) {
        _mediaEdit.onProgress(e.opId, e.i[0], e.n0);
      }
      _transfers.onNativeEvent(e); // copy / import / export byte progress
    }
  }

  Future<void> dispose() async {
    _pump?.cancel();
    _videoThumbs.dispose();
    await _mediaServer?.closeAll();
    await _pdf.closeAll();
    for (final vol in _uriByVol.keys.toList()) {
      await pool.call('lock', [vol]);
    }
    _uriByVol.clear();
    _volByUri.clear();
    _meta.clear();
    await _mounts.dispose();
    await _external.cleanupAll();
    await _archive.cleanupAll();
    await DesktopTransferService.instance.dispose();
    await _hash.dispose();
    await _nativeThumbs.dispose();
    await pool.dispose();
  }
}

/// Per-vault open options that must survive restarts (what Android keeps in a Kotlin preference file).
/// Plain JSON in the app-support folder: nothing in it is secret.
class _VaultOpenPrefs {
  _VaultOpenPrefs(this._file);

  final Future<File> Function() _file;
  Map<String, Map<String, Object?>>? _cache;

  Future<Map<String, Map<String, Object?>>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final loaded = <String, Map<String, Object?>>{};
    try {
      final f = await _file();
      if (await f.exists()) {
        final decoded = jsonDecode(await f.readAsString());
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (k is String && v is Map) loaded[k] = Map<String, Object?>.from(v);
          });
        }
      }
    } catch (_) {
      // unreadable or corrupt: start from defaults
    }
    return _cache = loaded;
  }

  Future<void> _save() async {
    try {
      final f = await _file();
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(_cache ?? const {}));
    } catch (_) {
      // best effort: the option just reverts to its default next launch
    }
  }

  /// Keep `.bkup` copies of Cryptomator's key files on read-write unlocks. Defaults to true.
  Future<bool> getBackupKeyFiles(String uri) async => (await _load())[uri]?['backupKeyFiles'] != false;

  Future<bool> setBackupKeyFiles(String uri, bool enabled) async {
    final all = await _load();
    all.putIfAbsent(uri, () => <String, Object?>{})['backupKeyFiles'] = enabled;
    await _save();
    return true;
  }

  Future<bool> clear(String uri) async {
    final all = await _load();
    if (all.remove(uri) != null) await _save();
    return true;
  }
}
