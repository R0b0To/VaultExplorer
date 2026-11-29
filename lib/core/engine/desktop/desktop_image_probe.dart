import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'image_header_probe.dart';

/// Reads up to [length] bytes of [path] from [offset]; null when the file cannot be read. Fewer bytes than asked
/// for means the end of the file was reached.
typedef RangeReader = Future<Uint8List?> Function(String path, int offset, int length);

/// `probeImageDimensions` on desktop: the upright pixel size of pictures from their headers alone, so the gallery can
/// lay a folder out with the right tile shapes before any thumbnail exists (see `VaultFileIoApi.probeImageDimensions`).
///
/// Only the start of each file is read: [firstRead] bytes, then more for the few files whose header lies further in
/// (a JPEG with a large color profile before its frame), up to [maxRead], the limit Android's probe uses too.
class DesktopImageProbe {
  DesktopImageProbe({required this.readRange});

  final RangeReader readRange;

  static const int firstRead = 32 * 1024;
  static const int maxRead = 1024 * 1024;

  /// The pixel size of [path] as it is shown (EXIF orientation applied), or null when it is not a picture this
  /// reader knows, cannot be read, or has its header beyond [maxRead] bytes.
  Future<({int width, int height})?> probe(String path) async {
    var want = firstRead;
    while (true) {
      final Uint8List? bytes;
      try {
        bytes = await readRange(path, 0, want);
      } catch (_) {
        return null;
      }
      if (bytes == null || bytes.isEmpty) return null;
      switch (probeImageHeader(bytes, atEnd: bytes.length < want)) {
        case ImageSizeKnown(:final width, :final height):
          return (width: width, height: height);
        case ImageNotRecognised():
          return null;
        case ImageNeedMore(bytes: final needed):
          if (want >= maxRead || needed > maxRead) return null;
          want = math.min(maxRead, math.max(needed, want * 4));
      }
    }
  }

  /// The answer of the channel call: width and height of each of [paths] one after the other in one flat list, and
  /// 0, 0 for a file whose size could not be read (the shape Android answers with).
  Future<List<int>> probeAll(List<String> paths) async {
    final out = <int>[];
    for (final path in paths) {
      final size = await probe(path);
      out
        ..add(size?.width ?? 0)
        ..add(size?.height ?? 0);
    }
    return out;
  }
}

/// A [RangeReader] for files on this machine.
Future<Uint8List?> readHostRange(String path, int offset, int length) async {
  final file = File(path);
  RandomAccessFile? handle;
  try {
    handle = await file.open();
    await handle.setPosition(offset);
    return await handle.read(length);
  } on FileSystemException {
    return null;
  } finally {
    await handle?.close();
  }
}
