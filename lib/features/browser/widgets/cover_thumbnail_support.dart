import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'package:vaultexplorer/core/tags/vault_byte_source.dart';
import 'package:vaultexplorer/core/api/vault_book_api.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_pdf_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/models/thumbnail_with_size.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/image_preview_exception.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/features/browser/widgets/book_cover_support.dart';
import 'package:vaultexplorer/core/tags/audio_tag_reader.dart';

/// What kind of picture from inside a file can stand in for its type icon.
enum CoverKind { book, audio, pdf }

/// Formats [AudioTagReader.readCover] can find a picture in.
const _audioCoverExtensions = {
  'mp3', 'm4a', 'm4b', 'flac', 'ogg', 'oga', 'opus', //
};

/// Decided from the extension alone, so the file views can pick a tile type
/// without any I/O.
CoverKind? coverKindOf(String fileName) {
  if (isBookWithCover(fileName)) return CoverKind.book;
  final dot = fileName.lastIndexOf('.');
  if (dot < 0) return null;
  final ext = fileName.substring(dot + 1).toLowerCase();
  if (ext == 'pdf') return CoverKind.pdf;
  if (_audioCoverExtensions.contains(ext)) return CoverKind.audio;
  return null;
}

bool hasCoverThumbnail(String fileName) => coverKindOf(fileName) != null;

/// Width / height a masonry cell assumes until the picture's size is known.
double coverAspectRatio(String fileName) => switch (coverKindOf(fileName)) {
  CoverKind.book => 2 / 3,
  CoverKind.pdf => 1 / math.sqrt2,
  CoverKind.audio || null => 1,
};

PriorityTaskQueue coverLimiter(String fileName) =>
    switch (coverKindOf(fileName)) {
      CoverKind.audio => ThumbnailConcurrency.audioCoverLimiter,
      CoverKind.pdf => ThumbnailConcurrency.pdfLimiter,
      CoverKind.book || null => ThumbnailConcurrency.imageLimiter,
    };

/// The engine APIs the three kinds of cover are read with.
typedef CoverApis = ({
  VaultBookApi book,
  VaultFileIoApi fileIo,
  VaultPdfApi pdf,
});

CoverApis readCoverApis(WidgetRef ref) => (
  book: ref.read(vaultBookApiProvider),
  fileIo: ref.read(vaultFileIoApiProvider),
  pdf: ref.read(vaultPdfApiProvider),
);

/// A file with no picture to show. The tile keeps its icon and does not retry.
class CoverUnavailable implements PermanentThumbnailFailure {
  final String reason;
  const CoverUnavailable(this.reason);
  @override
  String toString() => 'Cover unavailable: $reason';
}

const Duration _extractionTimeout = Duration(seconds: 30);

/// Refuse to decode embedded pictures beyond this many pixels.
const int _maxSourcePixels = 50 * 1000 * 1000;

/// The thumbnail for a file [hasCoverThumbnail] accepts, through the shared
/// thumbnail cache.
///
/// Not for files nested inside an open archive: only call this when
/// `archiveContext == null`.
Future<ThumbnailWithSize> loadCoverThumbnail({
  required ThumbnailCacheService thumbnailCache,
  required CoverApis apis,
  required MountedContainer container,
  required String path,
  required ThumbnailCacheMode mode,
  required ThumbnailQuality quality,
}) {
  final kind = coverKindOf(path);
  if (kind == CoverKind.book) {
    return loadBookCoverThumbnail(
      thumbnailCache: thumbnailCache,
      bookApi: apis.book,
      container: container,
      path: path,
      mode: mode,
      quality: quality,
    );
  }
  return loadCachedCover(
    thumbnailCache: thumbnailCache,
    container: container,
    path: path,
    mode: mode,
    quality: quality,
    extract: (targetSize, jpegQuality) {
      final work = switch (kind) {
        CoverKind.audio => _audioCover(
          apis.fileIo,
          container,
          path,
          targetSize,
          jpegQuality,
        ),
        CoverKind.pdf => _pdfFirstPage(
          apis,
          container,
          path,
          targetSize,
          jpegQuality,
        ),
        _ => throw const CoverUnavailable('unsupported'),
      };
      return work.timeout(
        _extractionTimeout,
        onTimeout: () => throw const CoverUnavailable('timed out'),
      );
    },
  );
}

Future<ThumbnailWithSize> _audioCover(
  VaultFileIoApi fileIo,
  MountedContainer container,
  String path,
  int targetSize,
  int quality,
) async {
  final size = await fileIo.getFileSize(container, path);
  if (size <= 0) throw const CoverUnavailable('unreadable');
  final art = await AudioTagReader.readCover(
    VaultChunkByteSource(fileIo, container, path, size),
    fileName: p.basename(path),
  );
  if (art == null) throw const CoverUnavailable('no embedded picture');
  return _shrink(art.bytes, targetSize, quality, fileIo);
}

/// Scales an embedded picture down to thumbnail size. Done in memory: the
/// native thumbnailers only take files.
Future<ThumbnailWithSize> _shrink(
  Uint8List picture,
  int targetSize,
  int quality,
  VaultFileIoApi fileIo,
) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? image;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(picture);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final width = descriptor.width;
    final height = descriptor.height;
    if (width <= 0 || height <= 0 || width * height > _maxSourcePixels) {
      throw const CoverUnavailable('unusable picture');
    }
    final scale = math.min(1.0, targetSize / math.max(width, height));
    codec = await descriptor.instantiateCodec(
      targetWidth: math.max(1, (width * scale).round()),
      targetHeight: math.max(1, (height * scale).round()),
    );
    image = (await codec.getNextFrame()).image;
    return ThumbnailWithSize(
      bytes: await _encode(image, quality, fileIo),
      width: width,
      height: height,
    );
  } on CoverUnavailable {
    rethrow;
  } on Exception {
    throw const CoverUnavailable('could not decode');
  } finally {
    image?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer?.dispose();
  }
}

/// JPEG where the platform can encode it (Android), otherwise PNG.
Future<Uint8List> _encode(
  ui.Image image,
  int quality,
  VaultFileIoApi fileIo,
) async {
  final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (rgba != null) {
    final jpeg = await fileIo.encodeImage(
      rgba: rgba.buffer.asUint8List(rgba.offsetInBytes, rgba.lengthInBytes),
      width: image.width,
      height: image.height,
      format: 'jpeg',
      quality: quality,
    );
    if (jpeg != null) return jpeg;
  }
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  if (png == null) throw const CoverUnavailable('could not encode');
  return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
}

/// Page 1, always rendered out of process: a PDF is untrusted input to a C++
/// parser. Which renderer is chosen by capability only, as for the viewer
/// (docs/architecture.md), never as a fallback after a failure.
Future<ThumbnailWithSize> _pdfFirstPage(
  CoverApis apis,
  MountedContainer container,
  String path,
  int targetSize,
  int quality,
) async {
  final pdf = apis.pdf;
  try {
    String? localUri;
    if (container.isSafStorage) {
      localUri = await apis.fileIo.getSafDocumentUri(container, path);
      if (localUri == null) throw const CoverUnavailable('unreadable');
    } else if (container.isLocalStorage) {
      localUri = Uri.file(container.localPathOrUri(path)).toString();
    }

    final Uint8List bytes;
    if (await pdf.isJetpackPdfViewerSupported()) {
      bytes = await pdf.renderPdfThumbnail(
        container: localUri == null ? container : null,
        fileName: localUri == null ? path : null,
        localUri: localUri,
        targetSize: targetSize,
        quality: quality,
      );
    } else {
      final doc = localUri != null
          ? await pdf.openLocalPdf(localUri)
          : await pdf.openPdf(container, path);
      try {
        if (doc.pageCount < 1) throw const CoverUnavailable('no pages');
        final page = await pdf.getPdfPageSize(doc.handle, 0);
        final longEdge = math.max(page.width, page.height);
        if (longEdge <= 0) throw const CoverUnavailable('empty page');
        bytes = await pdf.renderPdfPage(
          doc.handle,
          0,
          math.max(1, (page.width * targetSize / longEdge).round()),
          math.max(1, (page.height * targetSize / longEdge).round()),
        );
      } finally {
        await pdf.closePdf(doc.handle);
      }
    }
    return await _measured(bytes);
  } on PlatformException catch (e) {
    // Password protected, corrupt, or the renderer gave up: none will pass.
    if (e.code == 'NOT_MOUNTED') rethrow;
    throw CoverUnavailable(e.code);
  }
}

Future<ThumbnailWithSize> _measured(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  try {
    return ThumbnailWithSize(
      bytes: bytes,
      width: descriptor.width,
      height: descriptor.height,
    );
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}
