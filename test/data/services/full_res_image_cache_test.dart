import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/utils/image_preview_exception.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/full_res_image_cache.dart';

class _FakeFileIoApi extends VaultFileIoApi {
  final Uint8List bytes;
  int sizeRequests = 0;
  int readRequests = 0;

  _FakeFileIoApi(this.bytes) : super(const MethodChannel('test'));

  @override
  Future<int> getMediaFileSize(
    MountedContainer container,
    String fileName,
  ) async {
    sizeRequests++;
    return bytes.length;
  }

  @override
  Future<Uint8List?> readMediaFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    int length,
  ) async {
    readRequests++;
    return bytes;
  }
}

/// A 100 MB image whose native preview is always refused for [reason].
class _RefusingFileIoApi extends VaultFileIoApi {
  final ImagePreviewUnavailableReason reason;
  int previewRequests = 0;

  _RefusingFileIoApi(this.reason) : super(const MethodChannel('test'));

  @override
  Future<int> getMediaFileSize(
    MountedContainer container,
    String fileName,
  ) async => 100 * 1024 * 1024;

  @override
  Future<Uint8List?> getImageThumbnailOrThrow(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
    bool preserveAlpha = false,
  }) async {
    previewRequests++;
    throw ImagePreviewUnavailableException(reason);
  }
}

/// Minimal PNG prefix (signature + IHDR) declaring [width] x [height]; the
/// file itself is tiny, which is exactly the shape of the crash: a few dozen
/// bytes on disk, gigabytes once a codec expands it.
Uint8List _pngHeader(int width, int height) {
  final b = BytesBuilder();
  b.add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  b.add([0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52]);
  b.add([
    (width >> 24) & 0xFF, (width >> 16) & 0xFF, (width >> 8) & 0xFF, width & 0xFF,
    (height >> 24) & 0xFF, (height >> 16) & 0xFF, (height >> 8) & 0xFF, height & 0xFF,
  ]);
  b.add([8, 6, 0, 0, 0, 0, 0, 0, 0]);
  return b.toBytes();
}

/// A file far below the 8 MB inline limit whose header declares [bytes]'s
/// pixel size. Records whether the raw bytes were ever handed out (i.e. would
/// have been decoded by Flutter) versus the guarded native preview.
class _SmallFileApi extends VaultFileIoApi {
  final Uint8List bytes;
  final ImagePreviewUnavailableReason? refuseWith;
  int rawReads = 0;
  int previewRequests = 0;

  _SmallFileApi(this.bytes, {this.refuseWith})
    : super(const MethodChannel('test'));

  @override
  Future<int> getMediaFileSize(MountedContainer container, String fileName) async =>
      bytes.length;

  @override
  Future<Uint8List?> readMediaFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    int length,
  ) async {
    rawReads++;
    return bytes;
  }

  @override
  Future<Uint8List?> getImageThumbnailOrThrow(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
    bool preserveAlpha = false,
  }) async {
    previewRequests++;
    if (refuseWith != null) throw ImagePreviewUnavailableException(refuseWith!);
    return Uint8List.fromList([9, 9, 9]);
  }
}

/// Holds the first getMediaFileSize call until [firstSizeGate] completes, so a
/// test can change the world while the first fetch is mid-flight.
class _GatedSizeApi extends _FakeFileIoApi {
  final Completer<void> firstSizeGate = Completer<void>();

  _GatedSizeApi(super.bytes);

  @override
  Future<int> getMediaFileSize(
    MountedContainer container,
    String fileName,
  ) async {
    final first = sizeRequests == 0;
    sizeRequests++;
    if (first) await firstSizeGate.future;
    return bytes.length;
  }
}

/// A file of [bytes] that honours offset/length the way the native read does,
/// and records every raw read and every sampled-preview request.
/// [declaredSize] reports a size without needing a buffer that big (for files
/// that must be refused before a single byte is read).
class _ChunkedFileApi extends VaultFileIoApi {
  final Uint8List bytes;
  final int? declaredSize;
  final List<(int offset, int length)> reads = [];
  int previewRequests = 0;

  _ChunkedFileApi(this.bytes, {this.declaredSize})
    : super(const MethodChannel('test'));

  @override
  Future<int> getMediaFileSize(MountedContainer container, String fileName) async =>
      declaredSize ?? bytes.length;

  @override
  Future<Uint8List?> readMediaFileChunk(
    MountedContainer container,
    String fileName,
    int offset,
    int length,
  ) async {
    reads.add((offset, length));
    final end = offset + length > bytes.length ? bytes.length : offset + length;
    return Uint8List.sublistView(bytes, offset, end);
  }

  @override
  Future<Uint8List?> getImageThumbnailOrThrow(
    MountedContainer container,
    String fileName, {
    int targetSize = 180,
    int quality = 70,
    bool preserveAlpha = false,
  }) async {
    previewRequests++;
    return Uint8List.fromList([9, 9, 9]);
  }
}

/// [size] bytes that start with a GIF header ([magic], then the logical
/// screen size [width] x [height]); the rest varies so that a chunk read at
/// the wrong offset, or reassembled in the wrong order, is detectable.
Uint8List _gifBytes(
  int size, {
  int width = 480,
  int height = 270,
  String magic = 'GIF89a',
}) {
  final b = Uint8List(size);
  for (var i = 10; i < size; i++) {
    b[i] = i % 251;
  }
  b.setRange(0, 6, magic.codeUnits);
  b[6] = width & 0xFF;
  b[7] = (width >> 8) & 0xFF;
  b[8] = height & 0xFF;
  b[9] = (height >> 8) & 0xFF;
  return b;
}

/// [size] bytes that start like a WebP: `RIFF`, the RIFF size, `WEBP`, then
/// [fourcc] as the first chunk. For `VP8X` the flags byte carries
/// [animated] and the canvas is [width] x [height]. The rest varies so that a
/// chunk read at the wrong offset, or reassembled in the wrong order, is
/// detectable.
Uint8List _webpBytes(
  int size, {
  bool animated = true,
  int width = 480,
  int height = 270,
  String fourcc = 'VP8X',
  String riff = 'RIFF',
}) {
  final b = Uint8List(size);
  for (var i = 30; i < size; i++) {
    b[i] = i % 251;
  }
  void le32(int at, int v) {
    b[at] = v & 0xFF;
    b[at + 1] = (v >> 8) & 0xFF;
    b[at + 2] = (v >> 16) & 0xFF;
    b[at + 3] = (v >> 24) & 0xFF;
  }

  b.setRange(0, 4, riff.codeUnits);
  le32(4, size - 8);
  b.setRange(8, 12, 'WEBP'.codeUnits);
  b.setRange(12, 16, fourcc.codeUnits);
  le32(16, 10);
  b[20] = animated ? 0x02 : 0x10; // animation flag, or just the alpha flag
  b[21] = b[22] = b[23] = 0;
  final w = width - 1;
  final h = height - 1;
  b[24] = w & 0xFF;
  b[25] = (w >> 8) & 0xFF;
  b[26] = (w >> 16) & 0xFF;
  b[27] = h & 0xFF;
  b[28] = (h >> 8) & 0xFF;
  b[29] = (h >> 16) & 0xFF;
  return b;
}

final _container = MountedContainer(
  uri: 'test-vault',
  displayName: 'Test vault',
  volId: 1,
  rootFiles: [],
  mountedAt: DateTime(2026, 1, 1),
  totalSpace: 1000,
  freeSpace: 500,
);

void main() {
  setUp(FullResImageCache.clear);
  tearDown(FullResImageCache.clear);

  test(
    'fetches through the injected file I/O API and caches the result',
    () async {
      final fileIoApi = _FakeFileIoApi(Uint8List.fromList([1, 2, 3]));

      final first = await FullResImageCache.fetch(
        fileIoApi: fileIoApi,
        container: _container,
        filePath: 'photo.jpg',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );
      final second = await FullResImageCache.fetch(
        fileIoApi: fileIoApi,
        container: _container,
        filePath: 'photo.jpg',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );

      expect(first, Uint8List.fromList([1, 2, 3]));
      expect(second, Uint8List.fromList([1, 2, 3]));
      expect(fileIoApi.sizeRequests, 1);
      expect(fileIoApi.readRequests, 1);
    },
  );

  test(
    'a too-large image is refused once, not retried, and remembered',
    () async {
      final fileIoApi = _RefusingFileIoApi(
        ImagePreviewUnavailableReason.tooLarge,
      );
      Future<Uint8List?> fetch() => FullResImageCache.fetch(
        fileIoApi: fileIoApi,
        container: _container,
        filePath: 'huge.jpg',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );

      await expectLater(
        fetch(),
        throwsA(isA<ImagePreviewUnavailableException>()),
      );
      expect(fileIoApi.previewRequests, 1);
      expect(FullResImageCache.isKnownTooLarge(_container, 'huge.jpg'), isTrue);

      // Fails fast: no second native decode attempt.
      await expectLater(
        fetch(),
        throwsA(isA<ImagePreviewUnavailableException>()),
      );
      expect(fileIoApi.previewRequests, 1);

      FullResImageCache.clear();
      expect(FullResImageCache.isKnownTooLarge(_container, 'huge.jpg'), isFalse);
    },
  );

  test('an out-of-memory refusal is not remembered, so it can be retried', () async {
    final fileIoApi = _RefusingFileIoApi(
      ImagePreviewUnavailableReason.outOfMemory,
    );
    Future<Uint8List?> fetch() => FullResImageCache.fetch(
      fileIoApi: fileIoApi,
      container: _container,
      filePath: 'huge.jpg',
      completer: Completer<void>(),
      isStillWanted: () => true,
    );

    await expectLater(fetch(), throwsA(isA<ImagePreviewUnavailableException>()));
    expect(FullResImageCache.isKnownTooLarge(_container, 'huge.jpg'), isFalse);

    await expectLater(fetch(), throwsA(isA<ImagePreviewUnavailableException>()));
    // One native attempt per fetch -- never the 3x backoff retry.
    expect(fileIoApi.previewRequests, 2);
  });

  test(
    'a tiny file declaring 857 MP is never decoded inline: refused natively, remembered',
    () async {
      // 47770 x 17949 is the image from the LMK crash report.
      final api = _SmallFileApi(
        _pngHeader(47770, 17949),
        refuseWith: ImagePreviewUnavailableReason.tooLarge,
      );
      Future<Uint8List?> fetch() => FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'bomb.png',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );

      await expectLater(fetch(), throwsA(isA<ImagePreviewUnavailableException>()));
      expect(api.previewRequests, 1);
      expect(FullResImageCache.isKnownTooLarge(_container, 'bomb.png'), isTrue);
      // The raw bytes must never be cached, or the widget would hand them
      // to Flutter's codec on the next build.
      expect(FullResImageCache.get(_container, 'bomb.png'), isNull);
    },
  );

  test(
    'a small file declaring many megapixels gets the bounded native preview, not raw bytes',
    () async {
      // 10000 x 8000 = 80 MP: below the native 512 MP refusal, above the
      // inline budget.
      final api = _SmallFileApi(_pngHeader(10000, 8000));
      final out = await FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'big.png',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(FullResImageCache.isLargeImagePreview(_container, 'big.png'), isTrue);
      // Preview bytes live in the separate preview cache, never as "original".
      expect(FullResImageCache.get(_container, 'big.png'), isNull);
    },
  );

  test('an ordinary small image is still served inline from its raw bytes', () async {
    final bytes = _pngHeader(1920, 1080); // ~2 MP
    final api = _SmallFileApi(bytes);
    final out = await FullResImageCache.fetch(
      fileIoApi: api,
      container: _container,
      filePath: 'normal.png',
      completer: Completer<void>(),
      isStillWanted: () => true,
    );

    expect(out, bytes);
    expect(api.previewRequests, 0);
    expect(FullResImageCache.get(_container, 'normal.png'), bytes);
  });

  test(
    'a request that joined an in-flight fetch still gets the image when the '
    "fetch's original caller goes stale",
    () async {
      final bytes = Uint8List.fromList(List<int>.filled(32, 7));
      final api = _GatedSizeApi(bytes);
      var ownerWanted = true;

      final owner = FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'joined.png',
        completer: Completer<void>(),
        isStillWanted: () => ownerWanted,
      );
      await Future<void>.delayed(Duration.zero); // owner is now mid-flight
      final joiner = FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'joined.png',
        completer: Completer<void>(),
        isStillWanted: () => true,
      );

      // The owner's widget is disposed / scrolled away while the file size
      // is still being read.
      ownerWanted = false;
      api.firstSizeGate.complete();

      expect(await owner, isNull);
      expect(
        await joiner,
        bytes,
        reason:
            'before the fix the joiner inherited the stale owner\'s null and '
            'the viewer showed "Failed to load encrypted image"',
      );
    },
  );

  test(
    'a fetch cancelled while queued does not fail a request that joined it',
    () async {
      final bytes = Uint8List.fromList(List<int>.filled(32, 9));
      final api = _FakeFileIoApi(bytes);
      final hold1 = Completer<void>();
      final hold2 = Completer<void>();
      var hold1Released = false;
      // Occupy both turns so the owner has to wait in the queue.
      await FullResImageCache.limiter.acquire(hold1);
      await FullResImageCache.limiter.acquire(hold2);
      try {
        final ownerTicket = Completer<void>();
        final owner = FullResImageCache.fetch(
          fileIoApi: api,
          container: _container,
          filePath: 'queued.png',
          completer: ownerTicket,
          isStillWanted: () => true,
        );
        final joiner = FullResImageCache.fetch(
          fileIoApi: api,
          container: _container,
          filePath: 'queued.png',
          completer: Completer<void>(),
          isStillWanted: () => true,
        );

        // The owner's widget is disposed while it still waits for a turn.
        FullResImageCache.limiter.cancel(ownerTicket);
        expect(await owner, isNull);

        FullResImageCache.limiter.release(hold1);
        hold1Released = true;
        expect(await joiner, bytes);
      } finally {
        if (!hold1Released) FullResImageCache.limiter.release(hold1);
        FullResImageCache.limiter.release(hold2);
      }
    },
  );
  group('animated GIFs larger than the inline limit', () {
    const mb = 1024 * 1024;

    Future<Uint8List?> fetch(
      _ChunkedFileApi api,
      String path, {
      TaskPriority priority = TaskPriority.visible,
    }) => FullResImageCache.fetch(
      fileIoApi: api,
      container: _container,
      filePath: path,
      completer: Completer<void>(),
      isStillWanted: () => true,
      priority: priority,
    );

    test(
      'a 20 MB GIF stays raw bytes (so it can animate), read in bounded pieces',
      () async {
        // Not a multiple of the chunk size, so the last piece is short.
        final gif = _gifBytes(20 * mb + 123);
        final api = _ChunkedFileApi(gif);

        final out = await fetch(api, 'big.gif');

        expect(out, isNotNull);
        expect(listEquals(out, gif), isTrue);
        expect(api.previewRequests, 0, reason: 'a sampled preview is a still');
        expect(FullResImageCache.isLargeImagePreview(_container, 'big.gif'), isFalse);
        expect(FullResImageCache.get(_container, 'big.gif'), isNotNull);

        // Never one giant platform-channel message, and the pieces tile the
        // file exactly: contiguous, in order, no gaps or overlaps.
        expect(api.reads.length, greaterThan(1));
        expect(api.reads.every((r) => r.$2 <= 8 * mb), isTrue);
        var expectedOffset = 0;
        for (final r in api.reads) {
          expect(r.$1, expectedOffset);
          expectedOffset += r.$2;
        }
        expect(expectedOffset, gif.length);
      },
    );

    test('a big GIF is matched by extension case-insensitively', () async {
      final gif = _gifBytes(9 * mb);
      final api = _ChunkedFileApi(gif);

      final out = await fetch(api, 'LOUD.GIF');

      expect(listEquals(out, gif), isTrue);
      expect(api.previewRequests, 0);
    });

    test(
      'a big file named .gif that is not a GIF falls back to the sampled preview '
      'after reading only its first piece',
      () async {
        final api = _ChunkedFileApi(_gifBytes(20 * mb, magic: 'NOTGIF'));

        final out = await fetch(api, 'liar.gif');

        expect(out, Uint8List.fromList([9, 9, 9]));
        expect(api.previewRequests, 1);
        expect(api.reads.length, 1, reason: 'must not read 20 MB to find out');
        expect(FullResImageCache.isLargeImagePreview(_container, 'liar.gif'), isTrue);
      },
    );

    test('a big GIF declaring more than 48 MP is not handed to the codec', () async {
      // 8000 x 8000 = 64 MP per frame.
      final api = _ChunkedFileApi(_gifBytes(20 * mb, width: 8000, height: 8000));

      final out = await fetch(api, 'huge-canvas.gif');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads.length, 1);
      expect(FullResImageCache.get(_container, 'huge-canvas.gif'), isNull);
    });

    test('a GIF past the 64 MB ceiling gets the still preview without being read', () async {
      final api = _ChunkedFileApi(Uint8List(0), declaredSize: 64 * mb + 1);

      final out = await fetch(api, 'enormous.gif');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads, isEmpty);
    });

    test('a big non-GIF image still takes the sampled preview path', () async {
      final api = _ChunkedFileApi(Uint8List(0), declaredSize: 20 * mb);

      final out = await fetch(api, 'photo.jpg');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads, isEmpty);
    });

    test(
      'a neighbour prefetch of a big GIF reads nothing; opening it later does',
      () async {
        final gif = _gifBytes(20 * mb);
        final api = _ChunkedFileApi(gif);

        final prefetched = await fetch(
          api,
          'next.gif',
          priority: TaskPriority.adjacent,
        );
        expect(prefetched, isNull, reason: 'abandoned, not an error');
        expect(api.reads, isEmpty);
        expect(api.previewRequests, 0);
        expect(FullResImageCache.contains(_container, 'next.gif'), isFalse);

        final opened = await fetch(api, 'next.gif');
        expect(listEquals(opened, gif), isTrue);
      },
    );

    test('a big GIF whose request goes stale mid-read is abandoned, not failed', () async {
      final api = _ChunkedFileApi(_gifBytes(20 * mb));
      var reads = 0;
      final out = await FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'swiped-past.gif',
        completer: Completer<void>(),
        // Wanted for the size probe and first piece, gone before the second.
        isStillWanted: () => ++reads < 4,
      );

      expect(out, isNull);
      expect(FullResImageCache.get(_container, 'swiped-past.gif'), isNull);
    });
  });

  group('animated WebPs larger than the inline limit', () {
    const mb = 1024 * 1024;

    Future<Uint8List?> fetch(
      _ChunkedFileApi api,
      String path, {
      TaskPriority priority = TaskPriority.visible,
    }) => FullResImageCache.fetch(
      fileIoApi: api,
      container: _container,
      filePath: path,
      completer: Completer<void>(),
      isStillWanted: () => true,
      priority: priority,
    );

    test(
      'a 20 MB animated WebP stays raw bytes (so it can play), read in bounded pieces',
      () async {
        // Not a multiple of the chunk size, so the last piece is short.
        final webp = _webpBytes(20 * mb + 123);
        final api = _ChunkedFileApi(webp);

        final out = await fetch(api, 'big.webp');

        expect(out, isNotNull);
        expect(listEquals(out, webp), isTrue);
        expect(api.previewRequests, 0, reason: 'a sampled preview is a still');
        expect(FullResImageCache.isLargeImagePreview(_container, 'big.webp'), isFalse);
        expect(FullResImageCache.get(_container, 'big.webp'), isNotNull);

        // First a 32-byte look at the header (is it animated?), then pieces
        // that tile the file exactly: contiguous, in order, none above 8 MB.
        expect(api.reads.first, (0, 32));
        final pieces = api.reads.skip(1).toList();
        expect(pieces.length, greaterThan(1));
        expect(pieces.every((r) => r.$2 <= 8 * mb), isTrue);
        var expectedOffset = 0;
        for (final r in pieces) {
          expect(r.$1, expectedOffset);
          expectedOffset += r.$2;
        }
        expect(expectedOffset, webp.length);
      },
    );

    test('an animated WebP of exactly 8 MB is already past the inline limit and still plays', () async {
      final webp = _webpBytes(8 * mb);
      final api = _ChunkedFileApi(webp);

      final out = await fetch(api, 'edge.webp');

      expect(listEquals(out, webp), isTrue);
      expect(api.previewRequests, 0);
    });

    test('a big WebP is matched by extension case-insensitively', () async {
      final webp = _webpBytes(9 * mb);
      final api = _ChunkedFileApi(webp);

      final out = await fetch(api, 'LOUD.WEBP');

      expect(listEquals(out, webp), isTrue);
      expect(api.previewRequests, 0);
    });

    test('a big still WebP (extended, no animation flag) takes the sampled preview', () async {
      final api = _ChunkedFileApi(_webpBytes(20 * mb, animated: false));

      final out = await fetch(api, 'photo.webp');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads, [(0, 32)], reason: 'only the header sniff, never the file');
      expect(FullResImageCache.isLargeImagePreview(_container, 'photo.webp'), isTrue);
    });

    test('a big plain lossy or lossless WebP takes the sampled preview', () async {
      for (final fourcc in ['VP8 ', 'VP8L']) {
        final api = _ChunkedFileApi(_webpBytes(20 * mb, fourcc: fourcc));

        final out = await fetch(api, 'plain-$fourcc.webp');

        expect(out, Uint8List.fromList([9, 9, 9]), reason: fourcc);
        expect(api.previewRequests, 1, reason: fourcc);
        expect(api.reads, [(0, 32)], reason: fourcc);
      }
    });

    test('a big file named .webp that is not a WebP takes the sampled preview', () async {
      final api = _ChunkedFileApi(_webpBytes(20 * mb, riff: 'NOPE'));

      final out = await fetch(api, 'liar.webp');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads, [(0, 32)]);
    });

    test('a big animated WebP declaring more than 48 MP is not handed to the codec', () async {
      // 8000 x 8000 = 64 MP per frame.
      final api = _ChunkedFileApi(_webpBytes(20 * mb, width: 8000, height: 8000));

      final out = await fetch(api, 'huge-canvas.webp');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads.length, 2, reason: 'the sniff and the first piece, no more');
      expect(FullResImageCache.get(_container, 'huge-canvas.webp'), isNull);
    });

    test('a WebP past the 64 MB ceiling gets the still preview without being read', () async {
      final api = _ChunkedFileApi(Uint8List(0), declaredSize: 64 * mb + 1);

      final out = await fetch(api, 'enormous.webp');

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(api.reads, isEmpty);
    });

    test(
      'a neighbour prefetch of a big animated WebP pulls only the header; opening it later reads it',
      () async {
        final webp = _webpBytes(20 * mb);
        final api = _ChunkedFileApi(webp);

        final prefetched = await fetch(
          api,
          'next.webp',
          priority: TaskPriority.adjacent,
        );
        expect(prefetched, isNull, reason: 'abandoned, not an error');
        expect(api.reads, [(0, 32)]);
        expect(api.previewRequests, 0);
        expect(FullResImageCache.contains(_container, 'next.webp'), isFalse);

        final opened = await fetch(api, 'next.webp');
        expect(listEquals(opened, webp), isTrue);
      },
    );

    test('a neighbour prefetch of a big still WebP still warms its sampled preview', () async {
      final api = _ChunkedFileApi(_webpBytes(20 * mb, animated: false));

      final out = await fetch(api, 'next-still.webp', priority: TaskPriority.adjacent);

      expect(out, Uint8List.fromList([9, 9, 9]));
      expect(api.previewRequests, 1);
      expect(FullResImageCache.isLargeImagePreview(_container, 'next-still.webp'), isTrue);
    });

    test('a big animated WebP whose request goes stale mid-read is abandoned, not failed', () async {
      final api = _ChunkedFileApi(_webpBytes(20 * mb));
      var checks = 0;
      final out = await FullResImageCache.fetch(
        fileIoApi: api,
        container: _container,
        filePath: 'swiped-past.webp',
        completer: Completer<void>(),
        // Wanted for the size probe, the header sniff and the first piece,
        // gone before the second.
        isStillWanted: () => ++checks < 5,
      );

      expect(out, isNull);
      expect(FullResImageCache.get(_container, 'swiped-past.webp'), isNull);
    });
  });
}
