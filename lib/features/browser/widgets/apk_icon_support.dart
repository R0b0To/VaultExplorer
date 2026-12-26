
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'package:vaultexplorer/core/tags/vault_byte_source.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/image_preview_exception.dart';
import 'package:vaultexplorer/core/utils/android_manifest_icon_parser.dart';
import 'package:vaultexplorer/core/utils/android_resource_table_parser.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/core/models/archive_models.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/features/browser/widgets/pe_icon_reader.dart';

/// Thrown when an APK's launcher icon can't be resolved or extracted by
/// either the native or the manual-parsing route -- see
/// [fetchApkIconForThumbnail]'s doc comment.
///
/// Same handling contract as [ArchiveThumbnailUnavailable]: callers don't
/// need to catch this specifically -- [AsyncThumbnail] already falls back
/// to the plain file-type icon on any thrown error from a `fetchFn`.
class ApkIconUnavailable implements Exception {
  final String reason;
  const ApkIconUnavailable(this.reason);
  @override
  String toString() => 'APK icon unavailable: $reason';
}

/// A Windows program with no icon to show. Permanent, so the tile does not
/// keep reopening the file.
class ProgramIconUnavailable implements PermanentThumbnailFailure {
  final String reason;
  const ProgramIconUnavailable(this.reason);
  @override
  String toString() => 'Program icon unavailable: $reason';
}

/// The icon stored inside a Windows program (see [PeIconReader]), as a PNG:
/// the thumbnail cache does not accept `.ico` data.
Future<Uint8List> _fetchProgramIcon({
  required MountedContainer container,
  required String filePath,
  required VaultFileIoApi fileIoApi,
}) async {
  final size = await fileIoApi.getFileSize(container, filePath);
  if (size <= 0) throw const ProgramIconUnavailable('unreadable');
  final icon = await PeIconReader.read(
    VaultChunkByteSource(fileIoApi, container, filePath, size),
  );
  if (icon == null) throw const ProgramIconUnavailable('no icon resource');
  try {
    final codec = await ui.instantiateImageCodec(icon);
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) {
          throw const ProgramIconUnavailable('could not encode');
        }
        return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } on ProgramIconUnavailable {
    rethrow;
  } on Exception {
    throw const ProgramIconUnavailable('could not decode');
  }
}

/// Extracts an APK's launcher icon for use as a file-manager thumbnail --
/// the same icon Android itself would show for the app once installed.
///
/// Tries the real thing first: [VaultFileIoApi.getApkIcon] calls
/// `PackageManager.getPackageArchiveInfo` + `ApplicationInfo.loadIcon` on
/// the native side, which resolves resources (including full
/// adaptive-icon compositing) exactly the way Android itself does --
/// see `ThumbnailHandlers.handleGetApkIcon`'s doc comment for how that
/// works even for vault content, which has no on-disk file for
/// `PackageManager` to open directly.
///
/// Falls back to manual parsing only if that fails -- a defensive second
/// layer, not the primary path, kept around for whatever the native route
/// doesn't cover (older/unusual OS behavior, a future regression there):
///
///  1. Open the APK as a plain archive -- it's a ZIP file, and the native
///     engine detects format by content, not extension, so no different
///     from opening any other archive ([ArchiveService.open]/[openLocal]).
///  2. Extract `AndroidManifest.xml` and binary-XML-parse it to find the
///     resource id `android:icon` points at
///     ([findApplicationIconResourceId]).
///  3. Extract `resources.arsc` and resolve that id to an actual raster
///     icon file path inside the APK ([resolveIconResourcePath] -- see its
///     doc comment for what's *not* handled: full adaptive-icon
///     compositing, resource-reference chains, "compact" resource-table
///     entries -- exactly the gaps the native route above doesn't have).
///  4. Extract that one entry's bytes, exactly like
///     [fetchArchiveEntryForThumbnail] does for an image inside an
///     ordinary archive.
///
/// Neither route is attempted from inside an already-open archive (i.e.
/// browsing a `.zip` that happens to contain a `.apk`) -- same reasoning
/// and restriction as video thumbnails in `file_tile.dart`: there's no
/// real container/local path for a nested entry, which both
/// `VaultFileIoApi.getApkIcon` and [ArchiveService.open]/[openLocal] need.
/// Callers should only reach this when `archiveContext == null`.
///
/// Throws [ApkIconUnavailable] if both routes fail -- including if the
/// whole attempt outruns [_extractionTimeout]; callers should let
/// [AsyncThumbnail]'s existing error handling fall back to the plain
/// file-type icon, same as [fetchArchiveEntryForThumbnail].
Future<Uint8List> fetchApkIconForThumbnail({
  required MountedContainer container,
  required String filePath,
  required VaultFileIoApi fileIoApi,
}) {
  if (isWindowsProgramFile(filePath)) {
    return _fetchProgramIcon(
      container: container,
      filePath: filePath,
      fileIoApi: fileIoApi,
    ).timeout(
      _extractionTimeout,
      onTimeout: () => throw const ProgramIconUnavailable('timed out'),
    );
  }
  return _fetchApkIcon(
    container: container,
    filePath: filePath,
    fileIoApi: fileIoApi,
  ).timeout(
    _extractionTimeout,
    onTimeout: () => throw const ApkIconUnavailable(
      'Icon extraction timed out',
    ),
  );
}

/// Upper bound on a single icon extraction, after which the tile gives
/// up and shows the plain file-type icon.
///
/// Neither route below is cancellable once it has reached native code (a
/// `MethodChannel` call can't be interrupted, and neither can a
/// `PackageManager` parse of a file descriptor into the container), so
/// without a deadline a wedged extraction leaves its tile spinning for
/// as long as the screen stays alive -- there is no failure for
/// [AsyncThumbnail] to fall back from, only an absence of a result.
/// Deliberately generous: even a large APK on slow storage resolves its
/// icon in well under a second, since only the archive's directory and
/// the icon resource itself are ever read, never the whole file.
const _extractionTimeout = Duration(seconds: 20);

Future<Uint8List> _fetchApkIcon({
  required MountedContainer container,
  required String filePath,
  required VaultFileIoApi fileIoApi,
}) async {
  final nativeIcon = await fileIoApi.getApkIcon(container, filePath);
  if (nativeIcon != null && nativeIcon.isNotEmpty) return nativeIcon;

  return _fetchApkIconByManualParse(container: container, filePath: filePath);
}

/// The manual-parsing fallback described in [fetchApkIconForThumbnail]'s
/// doc comment. Split out into its own function purely so that doc
/// comment can describe the two routes in one place.
Future<Uint8List> _fetchApkIconByManualParse({
  required MountedContainer container,
  required String filePath,
}) async {
  final ArchiveContext archive;
  try {
    archive = container.isLocalStorage
        ? await ArchiveService.openLocal(
            pathOrUri: container.localPathOrUri(filePath),
            archiveName: p.basename(filePath),
            archivePathInContainer: filePath,
          )
        : await ArchiveService.open(
            container: container,
            archivePathInContainer: filePath,
            // No real archive-browsing UI session backs this call -- see
            // this function's doc comment -- so there's no path-stack
            // position to record. 0 is never read for anything other
            // callers of ArchiveContext use it for.
            pathStackEntryIndex: 0,
          );
  } catch (e) {
    throw ApkIconUnavailable('Failed to open APK as archive: $e');
  }
  if (archive.status != ArchiveOpenStatus.ok) {
    throw ApkIconUnavailable('Failed to scan APK (status: ${archive.status})');
  }

  final manifestBytes = await archive.extractEntry('AndroidManifest.xml');
  if (manifestBytes == null || manifestBytes.isEmpty) {
    throw const ApkIconUnavailable('No AndroidManifest.xml in APK');
  }
  final iconResId = findApplicationIconResourceId(manifestBytes);
  if (iconResId == null) {
    throw const ApkIconUnavailable('No android:icon on <application>');
  }

  final arscBytes = await archive.extractEntry('resources.arsc');
  if (arscBytes == null || arscBytes.isEmpty) {
    throw const ApkIconUnavailable('No resources.arsc in APK');
  }
  // resources.arsc can run into the tens of MB on a large app -- offload
  // the scan to a background isolate rather than blocking the isolate
  // driving the file browser's scroll, mirroring the >500KB threshold
  // ThumbnailCacheService already uses for its own encrypt/decrypt work.
  final iconPath = arscBytes.length > 500 * 1024
      ? await compute(_resolveIconPath, _ResolveIconArgs(arscBytes, iconResId))
      : resolveIconResourcePath(arscBytes, iconResId);
  if (iconPath == null) {
    throw const ApkIconUnavailable(
      'Icon resource has no raster (PNG/WebP/JPEG) variant -- likely an '
      'adaptive icon with no legacy fallback',
    );
  }

  final iconBytes = await archive.extractEntry(iconPath);
  if (iconBytes == null || iconBytes.isEmpty) {
    throw ApkIconUnavailable('Failed to extract icon entry "$iconPath"');
  }
  return iconBytes;
}

class _ResolveIconArgs {
  final Uint8List arscBytes;
  final int resourceId;
  const _ResolveIconArgs(this.arscBytes, this.resourceId);
}

String? _resolveIconPath(_ResolveIconArgs args) =>
    resolveIconResourcePath(args.arscBytes, args.resourceId);