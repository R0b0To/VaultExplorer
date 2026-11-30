import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vaultexplorer/core/api/vault_book_api.dart' show BookEntry;
import 'package:vaultexplorer/features/browser/viewer/books/comic_pages.dart' show comicPageNames;

import 'book_zip.dart';

/// An error the channel reports with a code (`NOT_MOUNTED`, `BOOK_CORRUPT`, `NO_SESSION`, ...). The host turns it into
/// a `PlatformException`.
class BookReaderError implements Exception {
  const BookReaderError(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'BookReaderError($code: $message)';
}

/// A thumbnail of one picture and the size of the picture it was made from.
typedef BookThumbnail = ({Uint8List bytes, int width, int height});

/// Makes a thumbnail of a picture held in memory; null when it cannot be decoded. May throw [BookReaderError] with
/// the image codes (`IMAGE_TOO_LARGE`, `OUT_OF_MEMORY`).
typedef BookThumbnailer = Future<BookThumbnail?> Function(Uint8List data, int targetSize, int quality);

/// Opens the file a channel call names (`volId` + `vaultPath`, or `localPathOrUri`). Throws [BookReaderError]
/// (`INVALID_ARGS`, `NOT_MOUNTED`, `FILE_NOT_FOUND`).
typedef BookSourceOpener = Future<BookByteSource> Function(Map<Object?, Object?> args);

class _Session {
  _Session(this.source, this.directory);

  final BookByteSource source;
  final ZipDirectory directory;
}

/// The engine side of the comic (.cbz) reader on desktop: the counterpart of Android's `BookReaderHandlers`.
///
/// `bookOpen` parses the ZIP directory once and answers a session token and the page list; `bookReadEntry` answers one
/// entry per call; `bookClose` ends the session; `bookCover` is one self-contained call that answers a thumbnail of the
/// first page. Entries are decompressed in memory from ranged reads, so nothing is staged on disk.
///
/// E-books (`kind: epub`) are not supported on desktop yet (they need an XML reader and a surface to render the HTML
/// on): `bookOpen` answers the status `unsupported`, which makes the app fall back to the archive browser, and
/// `bookCover` has no cover to give.
class DesktopBooks {
  DesktopBooks({required this.openSource, required this.thumbnailer, this.maxOpen = 6, math.Random? random})
      : _random = random ?? math.Random.secure();

  final BookSourceOpener openSource;
  final BookThumbnailer thumbnailer;

  /// Enough for a reader, a preview and a screen being torn down; bounds the open files.
  final int maxOpen;
  final math.Random _random;

  // Insertion ordered: the eldest is the first.
  final Map<String, _Session> _sessions = {};

  int get openSessions => _sessions.length;

  String _newToken() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
  }

  Future<Map<String, Object?>> open(Map<Object?, Object?> args) async {
    if (args['kind'] == 'epub') return const {'status': 'unsupported'};
    final source = await openSource(args);
    var handedOver = false;
    try {
      final directory = await readZipDirectory(source);
      final token = _newToken();
      final evicted = <_Session>[];
      _sessions[token] = _Session(source, directory);
      handedOver = true;
      while (_sessions.length > maxOpen) {
        evicted.add(_sessions.remove(_sessions.keys.first)!);
      }
      for (final s in evicted) {
        await _closeQuietly(s.source);
      }
      final files = [
        for (final e in directory.entries)
          if (!e.isDirectory && !e.name.startsWith('__MACOSX/')) e,
      ];
      return {
        'status': 'ok',
        'token': token,
        'entries': [
          for (final e in files) {'name': e.name, 'size': e.size},
        ],
        'encrypted': files.any((e) => e.isEncrypted),
      };
    } on BookFormatException catch (e) {
      return {'status': _status(e.error)};
    } finally {
      if (!handedOver) await _closeQuietly(source);
    }
  }

  Future<Uint8List> readEntry(Map<Object?, Object?> args) async {
    final token = args['token'];
    final name = args['name'];
    if (token is! String || token.isEmpty || name is! String || name.isEmpty) {
      throw const BookReaderError('INVALID_ARGS', 'token and name required');
    }
    final session = _sessions[token];
    if (session == null) throw const BookReaderError('NO_SESSION', 'Book is not open');
    final entry = session.directory.find(name);
    if (entry == null) throw const BookReaderError('BOOK_NOT_FOUND', 'No such entry');
    try {
      return await readZipEntry(session.source, entry);
    } on BookFormatException catch (e) {
      throw BookReaderError('BOOK_${_wire(e.error)}', e.message);
    }
  }

  Future<void> close(Map<Object?, Object?> args) async {
    final token = args['token'];
    final session = token is String ? _sessions.remove(token) : null;
    if (session != null) await _closeQuietly(session.source);
  }

  Future<void> closeAll() async {
    final all = _sessions.values.toList();
    _sessions.clear();
    for (final s in all) {
      await _closeQuietly(s.source);
    }
  }

  /// A thumbnail of the book's cover: the first page of a comic, by the reader's own page order. Answers
  /// `{bytes, width, height}` like `getImageThumbnailWithSize`.
  Future<Map<String, Object?>> cover(Map<Object?, Object?> args) async {
    final targetSize = ((args['targetSize'] as num?)?.toInt() ?? 180).clamp(32, 1024);
    final quality = ((args['quality'] as num?)?.toInt() ?? 70).clamp(1, 100);
    if (args['kind'] == 'epub') {
      throw const BookReaderError('BOOK_NO_COVER', 'Book has no cover image');
    }
    final source = await openSource(args);
    try {
      final ZipDirectory directory;
      try {
        directory = await readZipDirectory(source);
      } on BookFormatException catch (e) {
        throw BookReaderError('BOOK_${_wire(e.error)}', e.message);
      }
      final candidates = comicCoverCandidates(directory);
      if (candidates.isEmpty) throw const BookReaderError('BOOK_NO_COVER', 'Book has no cover image');

      // The first candidate that reads and decodes wins: a first page can be unreadable (too large, corrupt) or in a
      // format the decoder does not know while the second page is fine.
      BookReaderError? failure;
      for (final entry in candidates) {
        try {
          final bytes = await readZipEntry(source, entry, maxBytes: maxBookCoverBytes);
          final thumb = await thumbnailer(bytes, targetSize, quality);
          if (thumb == null) {
            failure = const BookReaderError('DECODE_FAILED', 'Could not decode the cover image');
            continue;
          }
          return {'bytes': thumb.bytes, 'width': thumb.width, 'height': thumb.height};
        } on BookFormatException catch (e) {
          failure = BookReaderError('BOOK_${_wire(e.error)}', e.message);
        } on BookReaderError catch (e) {
          failure = e;
        }
      }
      throw failure ?? const BookReaderError('BOOK_NO_COVER', 'Book has no usable cover image');
    } finally {
      await _closeQuietly(source);
    }
  }

  Future<void> _closeQuietly(BookByteSource source) async {
    try {
      await source.close();
    } catch (_) {
      // Closing is best effort: the answer (or the error) the caller is waiting for matters more than a close that fails.
    }
  }
}

/// The first pages of a comic, in reading order, as ZIP entries: the pages are ordered exactly as the reader orders
/// them (`comicPageNames`), so the cover is the page the reader opens on. More than one, so a first page that cannot be
/// decoded does not cost the book its thumbnail.
List<ZipEntryInfo> comicCoverCandidates(ZipDirectory directory, {int limit = 3}) {
  final pages = comicPageNames([
    for (final e in directory.entries)
      if (!e.isDirectory && !e.isEncrypted) BookEntry(e.name, e.size),
  ]);
  final out = <ZipEntryInfo>[];
  for (final name in pages.take(limit)) {
    final entry = directory.find(name);
    if (entry != null) out.add(entry);
  }
  return out;
}

String _status(BookError error) => switch (error) {
      BookError.notZip => 'notZip',
      BookError.encrypted => 'encrypted',
      BookError.unsupported => 'unsupported',
      BookError.tooLarge => 'tooLarge',
      BookError.corrupt => 'corrupt',
      BookError.notFound => 'invalid',
    };

String _wire(BookError error) => switch (error) {
      BookError.notZip => 'NOT_ZIP',
      BookError.encrypted => 'ENCRYPTED',
      BookError.unsupported => 'UNSUPPORTED',
      BookError.tooLarge => 'TOO_LARGE',
      BookError.corrupt => 'CORRUPT',
      BookError.notFound => 'NOT_FOUND',
    };
