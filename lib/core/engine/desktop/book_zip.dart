import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Random-access ZIP reading for the comic (.cbz) reader: the desktop port of `reader/BookZip.kt`.
///
/// The central directory is parsed once, and every entry is then read with a few ranged reads straight from the
/// (decrypted) file; nothing is written to disk, which matters for folder vaults, whose archives would otherwise be
/// copied out in plaintext first. Scope is the two methods books use in practice (stored and deflate). An encrypted
/// entry or an exotic method raises [BookFormatException] so the caller can fall back to the full archive browser.
enum BookError { notZip, encrypted, unsupported, tooLarge, corrupt, notFound }

class BookFormatException implements Exception {
  const BookFormatException(this.error, this.message);

  final BookError error;
  final String message;

  @override
  String toString() => 'BookFormatException(${error.name}: $message)';
}

/// Ranged reads over the bytes of one file.
abstract class BookByteSource {
  int get size;

  /// Reads up to [length] bytes at [offset]; shorter only at the end of the file.
  Future<Uint8List> read(int offset, int length);

  Future<void> close();
}

/// A [BookByteSource] over a read function, for a file inside an unlocked vault.
class FunctionByteSource implements BookByteSource {
  FunctionByteSource({required this.size, required Future<Uint8List> Function(int offset, int length) read, Future<void> Function()? onClose})
      : _read = read,
        _onClose = onClose;

  @override
  final int size;
  final Future<Uint8List> Function(int offset, int length) _read;
  final Future<void> Function()? _onClose;

  @override
  Future<Uint8List> read(int offset, int length) async {
    if (length <= 0 || offset < 0 || offset >= size) return Uint8List(0);
    final want = length < size - offset ? length : size - offset;
    final out = Uint8List(want);
    var filled = 0;
    while (filled < want) {
      final chunk = await _read(offset + filled, want - filled);
      if (chunk.isEmpty) break;
      final n = chunk.length < want - filled ? chunk.length : want - filled;
      out.setRange(filled, filled + n, chunk);
      filled += n;
    }
    return filled == want ? out : Uint8List.sublistView(out, 0, filled);
  }

  @override
  Future<void> close() async => _onClose?.call();
}

/// A plain file on this machine. One read at a time: a [RandomAccessFile] does not allow two in flight.
class HostFileByteSource implements BookByteSource {
  HostFileByteSource._(this._file, this.size);

  /// Opens [path]; null when it cannot be opened.
  static Future<HostFileByteSource?> open(String path) async {
    try {
      final file = await File(path).open();
      return HostFileByteSource._(file, await file.length());
    } on FileSystemException {
      return null;
    }
  }

  final RandomAccessFile _file;
  @override
  final int size;
  Future<void> _turn = Future<void>.value();

  @override
  Future<Uint8List> read(int offset, int length) {
    if (length <= 0 || offset < 0 || offset >= size) return Future.value(Uint8List(0));
    final want = length < size - offset ? length : size - offset;
    final result = _turn.then((_) async {
      await _file.setPosition(offset);
      return _file.read(want);
    });
    _turn = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<void> close() async {
    try {
      await _turn;
      await _file.close();
    } catch (_) {
      // Closing is best effort: a file that cannot be closed (the drive was removed, say) has nothing left to release.
    }
  }
}

class ZipEntryInfo {
  const ZipEntryInfo(this.name, this.method, this.flags, this.compressedSize, this.size, this.localHeaderOffset);

  final String name;
  final int method;
  final int flags;
  final int compressedSize;
  final int size;
  final int localHeaderOffset;

  bool get isDirectory => name.endsWith('/');
  bool get isEncrypted => (flags & 0x1) != 0;
}

class ZipDirectory {
  ZipDirectory(this.entries) {
    for (final e in entries) {
      _byName.putIfAbsent(e.name, () => e);
      _byLowerName.putIfAbsent(e.name.toLowerCase(), () => e);
    }
  }

  final List<ZipEntryInfo> entries;
  final Map<String, ZipEntryInfo> _byName = {};
  final Map<String, ZipEntryInfo> _byLowerName = {};

  /// Exact match first, then case-insensitive (publishers get the case of a reference wrong).
  ZipEntryInfo? find(String name) => _byName[name] ?? _byLowerName[name.toLowerCase()];
}

const int _sigEocd = 0x06054b50;
const int _sigZip64Locator = 0x07064b50;
const int _sigZip64Eocd = 0x06064b50;
const int _sigCentral = 0x02014b50;
const int _sigLocal = 0x04034b50;

const int _maxComment = 65535;
const int _eocdMin = 22;
const int _zip64LocatorSize = 20;
const int _zip64EocdSize = 56;
const int _localHeaderSize = 30;

/// A central directory above this is not a book, it is something hostile.
const int maxZipDirectoryBytes = 64 * 1024 * 1024;

/// Largest single entry handed out (a page image or a chapter resource).
const int maxZipEntryBytes = 48 * 1024 * 1024;

/// Largest cover entry read for a thumbnail: a tile preview is not worth holding a 40 MB page in memory for.
const int maxBookCoverBytes = 24 * 1024 * 1024;

const int _readChunk = 256 * 1024;

int _u16(ByteData b, int at) => b.getUint16(at, Endian.little);
int _u32(ByteData b, int at) => b.getUint32(at, Endian.little);

ByteData _view(Uint8List b) => ByteData.sublistView(b);

/// Parses the central directory of [src]. Throws [BookFormatException].
Future<ZipDirectory> readZipDirectory(BookByteSource src) async {
  final size = src.size;
  if (size < _eocdMin) throw const BookFormatException(BookError.notZip, 'File too small to be a ZIP');

  final tailLen = size < _eocdMin + _maxComment ? size : _eocdMin + _maxComment;
  final tailStart = size - tailLen;
  final tail = await src.read(tailStart, tailLen);
  if (tail.length < _eocdMin) throw const BookFormatException(BookError.corrupt, 'Short read at end of file');
  final tb = _view(tail);

  var eocd = -1;
  for (var i = tail.length - _eocdMin; i >= 0; i--) {
    if (_u32(tb, i) == _sigEocd && i + _eocdMin + _u16(tb, i + 20) <= tail.length) {
      eocd = i;
      break;
    }
  }
  if (eocd < 0) throw const BookFormatException(BookError.notZip, 'No end-of-central-directory record');

  var entryCount = _u16(tb, eocd + 10);
  var cdSize = _u32(tb, eocd + 12);
  var cdOffset = _u32(tb, eocd + 16);

  if (entryCount == 0xFFFF || cdSize == 0xFFFFFFFF || cdOffset == 0xFFFFFFFF) {
    final locatorAt = tailStart + eocd - _zip64LocatorSize;
    if (locatorAt >= 0) {
      final loc = await src.read(locatorAt, _zip64LocatorSize);
      if (loc.length == _zip64LocatorSize) {
        final lb = _view(loc);
        if (_u32(lb, 0) == _sigZip64Locator) {
          final z64 = await src.read(lb.getInt64(8, Endian.little), _zip64EocdSize);
          if (z64.length == _zip64EocdSize) {
            final zb = _view(z64);
            if (_u32(zb, 0) == _sigZip64Eocd) {
              entryCount = zb.getInt64(32, Endian.little);
              cdSize = zb.getInt64(40, Endian.little);
              cdOffset = zb.getInt64(48, Endian.little);
            }
          }
        }
      }
    }
  }

  if (cdOffset < 0 || cdSize < 0 || cdOffset > size || cdSize > size - cdOffset) {
    throw const BookFormatException(BookError.corrupt, 'Central directory is out of range');
  }
  if (cdSize > maxZipDirectoryBytes) {
    throw const BookFormatException(BookError.tooLarge, 'Central directory is too large');
  }

  final cd = await _readFully(src, cdOffset, cdSize);
  final cb = _view(cd);
  final out = <ZipEntryInfo>[];
  var p = 0;
  while (p + 46 <= cd.length && _u32(cb, p) == _sigCentral) {
    final flags = _u16(cb, p + 8);
    final method = _u16(cb, p + 10);
    var comp = _u32(cb, p + 20);
    var usize = _u32(cb, p + 24);
    final nameLen = _u16(cb, p + 28);
    final extraLen = _u16(cb, p + 30);
    final commentLen = _u16(cb, p + 32);
    var localOffset = _u32(cb, p + 42);
    final nameStart = p + 46;
    final extraStart = nameStart + nameLen;
    final next = extraStart + extraLen + commentLen;
    if (next > cd.length) throw const BookFormatException(BookError.corrupt, 'Truncated central directory');

    // Always UTF-8: it is what every current EPUB / CBZ tool writes, and the legacy CP437 default only differs for
    // non-ASCII names.
    final name = utf8.decode(Uint8List.sublistView(cd, nameStart, nameStart + nameLen), allowMalformed: true);

    var ep = extraStart;
    final extraEnd = extraStart + extraLen;
    while (ep + 4 <= extraEnd) {
      final id = _u16(cb, ep);
      final len = _u16(cb, ep + 2);
      if (id == 0x0001) {
        var q = ep + 4;
        final end = ep + 4 + len < extraEnd ? ep + 4 + len : extraEnd;
        if (usize == 0xFFFFFFFF && q + 8 <= end) {
          usize = cb.getInt64(q, Endian.little);
          q += 8;
        }
        if (comp == 0xFFFFFFFF && q + 8 <= end) {
          comp = cb.getInt64(q, Endian.little);
          q += 8;
        }
        if (localOffset == 0xFFFFFFFF && q + 8 <= end) {
          localOffset = cb.getInt64(q, Endian.little);
        }
      }
      ep += 4 + len;
    }

    out.add(ZipEntryInfo(name, method, flags, comp, usize, localOffset));
    p = next;
  }
  if (out.isEmpty && entryCount > 0) {
    throw const BookFormatException(BookError.corrupt, 'Central directory has no readable entries');
  }
  return ZipDirectory(out);
}

/// The whole content of [entry], decompressed. Throws [BookFormatException].
Future<Uint8List> readZipEntry(BookByteSource src, ZipEntryInfo entry, {int maxBytes = maxZipEntryBytes}) async {
  if (entry.isEncrypted) throw const BookFormatException(BookError.encrypted, 'Entry is encrypted');
  if (entry.size < 0 || entry.compressedSize < 0 || entry.size > maxBytes || entry.compressedSize > maxBytes) {
    throw const BookFormatException(BookError.tooLarge, 'Entry is too large to open');
  }

  final head = await src.read(entry.localHeaderOffset, _localHeaderSize);
  if (head.length < _localHeaderSize) throw const BookFormatException(BookError.corrupt, 'Truncated local header');
  final hb = _view(head);
  if (_u32(hb, 0) != _sigLocal) throw const BookFormatException(BookError.corrupt, 'Bad local header');
  final dataStart = entry.localHeaderOffset + _localHeaderSize + _u16(hb, 26) + _u16(hb, 28);

  switch (entry.method) {
    case 0:
      return _readFully(src, dataStart, entry.compressedSize);
    case 8:
      return _inflate(src, dataStart, entry.compressedSize, maxBytes);
    default:
      throw BookFormatException(BookError.unsupported, 'Unsupported compression method ${entry.method}');
  }
}

/// Collects what the inflater produces and stops as soon as it is more than [max] (a decompression bomb).
class _CappedSink implements Sink<List<int>> {
  _CappedSink(this.max);

  final int max;
  final BytesBuilder bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> data) {
    bytes.add(data);
    if (bytes.length > max) throw const BookFormatException(BookError.tooLarge, 'Entry is too large to open');
  }

  @override
  void close() {}
}

Future<Uint8List> _inflate(BookByteSource src, int start, int compressed, int maxBytes) async {
  final sink = _CappedSink(maxBytes);
  final conversion = ZLibDecoder(raw: true).startChunkedConversion(sink);
  try {
    var pos = start;
    var remaining = compressed;
    while (remaining > 0) {
      final chunk = await src.read(pos, remaining < _readChunk ? remaining : _readChunk);
      if (chunk.isEmpty) throw const BookFormatException(BookError.corrupt, 'Truncated entry data');
      conversion.add(chunk);
      pos += chunk.length;
      remaining -= chunk.length;
    }
    conversion.close();
  } on BookFormatException {
    rethrow;
  } catch (_) {
    // The decoder reports damaged or incomplete data as a FormatException / filter error.
    throw const BookFormatException(BookError.corrupt, 'Corrupt compressed data');
  }
  return sink.bytes.takeBytes();
}

Future<Uint8List> _readFully(BookByteSource src, int offset, int length) async {
  if (length == 0) return Uint8List(0);
  final out = Uint8List(length);
  var filled = 0;
  while (filled < length) {
    final want = length - filled;
    final chunk = await src.read(offset + filled, want < _readChunk * 4 ? want : _readChunk * 4);
    if (chunk.isEmpty) throw const BookFormatException(BookError.corrupt, 'Unexpected end of file');
    out.setRange(filled, filled + chunk.length, chunk);
    filled += chunk.length;
  }
  return out;
}
