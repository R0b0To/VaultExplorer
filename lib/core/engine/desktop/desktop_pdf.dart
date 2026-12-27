// The app side of the desktop PDF renderer: one `ve_pdf_renderer` process per open document. Why it is a process of its
// own, and the protocol, are described in android/app/src/main/cpp/pdf/ve_pdf_renderer.cpp.
//
// The renderer parses an untrusted file, so nothing it sends is believed unchecked: frames are capped, the ranges it
// asks for must lie inside the document, and a picture must be a PNG of exactly the size that was requested.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'book_zip.dart' show BookByteSource;

/// The codes Android's `PdfViewerHandlers` answers, so the viewer treats both alike.
const String kDesktopPdfOpenFailed = 'PDF_OPEN_FAILED';
const String kDesktopPdfPageSizeFailed = 'PDF_PAGE_SIZE_FAILED';
const String kDesktopPdfRenderFailed = 'PDF_RENDER_FAILED';
const String kDesktopPdfCrashed = 'PDF_RENDERER_CRASHED';

/// The document is encrypted and no password, or the wrong one, was given.
const String kDesktopPdfPasswordRequired = 'PDF_PASSWORD_REQUIRED';

class DesktopPdfError implements Exception {
  const DesktopPdfError(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'DesktopPdfError($code: $message)';
}

// Frame types, shared with ve_pdf_renderer.cpp.
const int _open = 0x01;
const int _pageSize = 0x02;
const int _render = 0x03;
const int _data = 0x04;
const int _text = 0x05;
const int _links = 0x06;
const int _ready = 0x80;
const int _read = 0x81;
const int _opened = 0x82;
const int _size = 0x83;
const int _png = 0x84;
const int _error = 0x85;
const int _chars = 0x86;
const int _linkList = 0x87;

// The renderer's ErrorCode for an encrypted document, and RenderFlags.
const int _errorPassword = 2;
const int _renderForPrint = 1;
const int _renderTurned = 2;

const int _maxFrame = 128 * 1024 * 1024;
const int _maxRead = 1024 * 1024;

// Android's PdfRenderLimits.
const int _maxPages = 100000;
const int _maxEdge = 16384;
const int _maxPixels = 24000000;

// The renderer's ceilings on what one page answers with.
const int _maxTextChars = 200000;
const int _maxLinks = 2000;
const int _maxUriBytes = 2048;
const int _maxPasswordBytes = 256;

/// Where the renderer is: next to `$VE_ENGINE_LIBRARY` (development runs), in the bundle's `lib/` (Linux) or beside
/// the executable (Windows). Null when it was not built.
String? findPdfRenderer() {
  final name = Platform.isWindows ? 've_pdf_renderer.exe' : 've_pdf_renderer';
  final sep = Platform.pathSeparator;
  final exeDir = File(Platform.resolvedExecutable).parent.path;
  final engine = Platform.environment['VE_ENGINE_LIBRARY'];
  for (final dir in [
    if (engine != null && File(engine).isAbsolute) File(engine).parent.path,
    '$exeDir${sep}lib',
    exeDir,
  ]) {
    final path = '$dir$sep$name';
    if (File(path).existsSync()) return path;
  }
  return null;
}

class DesktopPdf {
  DesktopPdf({
    String? Function()? locate,
    Future<Process> Function(String path)? start,
    this.replyTimeout = const Duration(seconds: 20),
    this.commandTimeout = const Duration(seconds: 90),
    this.maxOpen = 8,
  }) : _locate = locate ?? findPdfRenderer,
       _start = start ?? _startProcess;

  final String? Function() _locate;
  final Future<Process> Function(String path) _start;

  static Future<Process> _startProcess(String path) => Process.start(path, const []);

  /// The longest the renderer may stay silent, and the longest one request may take in all. Past either it is killed,
  /// so a document that loops PDFium cannot hold a viewer (or a lock) up forever.
  final Duration replyTimeout;
  final Duration commandTimeout;

  /// Processes kept at once; the oldest is closed beyond this.
  final int maxOpen;

  final Map<int, _Session> _sessions = {};
  int _nextHandle = 1;

  // Bumped by closeVolume / closeAll, so an open that was still starting does not survive the lock.
  int _epoch = 0;
  final Map<int, int> _volumeEpoch = {};

  int get openSessions => _sessions.length;

  (int, int?) _epochOf(int? volId) => (_epoch, volId == null ? null : _volumeEpoch[volId]);

  /// Opens the document behind [source], which this takes over and closes. Answers `{handle, pageCount}`.
  Future<Map<String, Object?>> open(BookByteSource source, {int? volId, String? password}) async {
    final epoch = _epochOf(volId);
    int? handle;
    try {
      final path = _locate();
      if (path == null) throw const DesktopPdfError(kDesktopPdfOpenFailed, 'the PDF renderer is not installed');
      final process = await _start(path);
      if (_epochOf(volId) != epoch) {
        process.kill(ProcessSignal.sigkill);
        throw const DesktopPdfError(kDesktopPdfOpenFailed, 'locked while opening');
      }
      final session = _Session(process, source, volId);
      handle = _nextHandle++;
      _sessions[handle] = session;
      while (_sessions.length > maxOpen) {
        await close(_sessions.keys.first);
      }
      // A renderer that cannot even start (PDFium missing, no sandbox) is a failed open, not a crash.
      await _exchange(session, null, null, _ready, kDesktopPdfOpenFailed, crashCode: kDesktopPdfOpenFailed);
      final secret = password == null ? const <int>[] : utf8.encode(password);
      // Longer than any PDF password: it cannot be the right one.
      if (secret.length > _maxPasswordBytes) {
        throw const DesktopPdfError(kDesktopPdfPasswordRequired, 'password too long');
      }
      final request = Uint8List.fromList([..._u64(source.size), ...secret]);
      final reply = await _exchange(session, _open, request, _opened, kDesktopPdfOpenFailed, length: 4);
      final pageCount = _getU32(reply, 0);
      if (pageCount > _maxPages) throw const DesktopPdfError(kDesktopPdfOpenFailed, 'implausible page count');
      return {'handle': handle, 'pageCount': pageCount};
    } catch (e) {
      if (handle == null) {
        await _closeQuietly(source);
      } else {
        await close(handle);
      }
      if (e is DesktopPdfError) rethrow;
      // Only the type: the text of an I/O error carries paths.
      throw DesktopPdfError(kDesktopPdfOpenFailed, '${e.runtimeType}');
    }
  }

  /// `{width, height}` in points.
  Future<Map<String, Object?>> pageSize(int handle, int page) async {
    final session = _session(handle, kDesktopPdfPageSizeFailed);
    final reply = await _exchange(session, _pageSize, _u32s([page]), _size, kDesktopPdfPageSizeFailed, length: 8);
    return {'width': _getU32(reply, 0), 'height': _getU32(reply, 4)};
  }

  /// The page's characters in reading order: `{chars, boxes}`. `chars` holds one code point per character; `boxes`, when
  /// asked for, four numbers per character (left, top, right, bottom as fractions of the page), all zero for one that
  /// has no place on the page.
  Future<Map<String, Object?>> text(int handle, int page, {required bool boxes}) async {
    final session = _session(handle, kDesktopPdfPageSizeFailed);
    final reply = await _exchange(session, _text, _u32s([page, boxes ? 1 : 0]), _chars, kDesktopPdfPageSizeFailed);
    final count = reply.length < 4 ? -1 : _getU32(reply, 0);
    if (count < 0 || count > _maxTextChars || reply.length != 4 + count * (boxes ? 20 : 4)) _reject(session);
    final data = ByteData.sublistView(reply);
    final chars = Int32List(count);
    for (var i = 0; i < count; i++) {
      final c = data.getUint32(4 + i * 4, Endian.little);
      chars[i] = c <= 0x10FFFF ? c : 0xFFFD;
    }
    Float32List? places;
    if (boxes) {
      places = Float32List(count * 4);
      for (var i = 0; i < places.length; i++) {
        final v = data.getFloat32(4 + count * 4 + i * 4, Endian.little);
        places[i] = v.isFinite ? v : 0;
      }
    }
    return {'chars': chars, 'boxes': places};
  }

  /// The page's links: each a box as in [text], and either the index of a `page` to go to or a `uri`.
  Future<List<Map<String, Object?>>> links(int handle, int page) async {
    final session = _session(handle, kDesktopPdfPageSizeFailed);
    final reply = await _exchange(session, _links, _u32s([page]), _linkList, kDesktopPdfPageSizeFailed);
    final data = ByteData.sublistView(reply);
    final count = reply.length < 4 ? -1 : _getU32(reply, 0);
    if (count < 0 || count > _maxLinks) _reject(session);
    final links = <Map<String, Object?>>[];
    var at = 4;
    for (var i = 0; i < count; i++) {
      if (at + 24 > reply.length) _reject(session);
      final box = [for (var k = 0; k < 4; k++) data.getFloat32(at + k * 4, Endian.little)];
      final target = data.getInt32(at + 16, Endian.little);
      final length = data.getUint32(at + 20, Endian.little);
      at += 24;
      if (length > _maxUriBytes || at + length > reply.length || box.any((v) => !v.isFinite)) _reject(session);
      final uri = length == 0 ? null : utf8.decode(reply.sublist(at, at + length), allowMalformed: true);
      at += length;
      links.add({
        'left': box[0],
        'top': box[1],
        'right': box[2],
        'bottom': box[3],
        'page': target < 0 ? null : target,
        'uri': uri,
      });
    }
    return links;
  }

  /// A reply that makes no sense: the renderer is not to be trusted any further.
  Never _reject(_Session session) {
    session.kill();
    throw const DesktopPdfError(kDesktopPdfCrashed, 'unexpected reply');
  }

  /// The page as PNG, at [width] x [height] or, past Android's limits, scaled down with the same shape. [turned] draws
  /// it a quarter turn clockwise, [width] and [height] then being those of the turned picture.
  Future<Uint8List> render(
    int handle,
    int page,
    int width,
    int height, {
    bool forPrint = false,
    bool turned = false,
  }) async {
    final session = _session(handle, kDesktopPdfRenderFailed);
    var w = math.max(width, 1);
    var h = math.max(height, 1);
    final scale = math.min(_maxEdge / math.max(w, h), math.sqrt(_maxPixels / (w.toDouble() * h)));
    if (scale < 1) {
      w = math.max((w * scale).floor(), 1);
      h = math.max((h * scale).floor(), 1);
    }
    final flags = (forPrint ? _renderForPrint : 0) | (turned ? _renderTurned : 0);
    final png = await _exchange(session, _render, _u32s([page, w, h, flags]), _png, kDesktopPdfRenderFailed);
    if (!_isPngOfSize(png, w, h)) {
      session.kill();
      throw const DesktopPdfError(kDesktopPdfCrashed, 'unexpected picture');
    }
    return png;
  }

  Future<void> close(int handle) async {
    final session = _sessions.remove(handle);
    if (session != null) await session.dispose();
  }

  /// Ends every document of vault [volId]. When this returns nothing reads from the vault any more.
  Future<void> closeVolume(int volId) async {
    _volumeEpoch[volId] = (_volumeEpoch[volId] ?? 0) + 1;
    await Future.wait([
      for (final e in _sessions.entries.toList())
        if (e.value.volId == volId) close(e.key),
    ]);
  }

  Future<void> closeAll() async {
    _epoch++;
    await Future.wait([for (final handle in _sessions.keys.toList()) close(handle)]);
  }

  _Session _session(int handle, String code) {
    final session = _sessions[handle];
    if (session == null) throw DesktopPdfError(code, 'not open');
    if (session.dead) throw const DesktopPdfError(kDesktopPdfCrashed, 'the renderer stopped');
    return session;
  }

  /// One request and its answer, serving the renderer's read requests in between. Requests of a session take turns.
  Future<Uint8List> _exchange(
    _Session session,
    int? type,
    Uint8List? payload,
    int expected,
    String failCode, {
    int? length,
    String crashCode = kDesktopPdfCrashed,
  }) {
    final result = session.turn.then((_) async {
      final watch = Stopwatch()..start();
      try {
        if (session.dead) throw const FormatException('closed');
        if (type != null) await _write(session, type, payload!);
        while (true) {
          final (reply, bytes) = await session.frames.next().timeout(replyTimeout);
          if (session.dead || watch.elapsed > commandTimeout) break;
          if (reply == _read && bytes.length == 12) {
            final offset = _getU32(bytes, 0) + _getU32(bytes, 4) * 0x100000000;
            final want = _getU32(bytes, 8);
            if (want == 0 || want > _maxRead || offset < 0 || offset > session.source.size - want) break;
            final data = await session.source.read(offset, want);
            if (session.dead) break;
            await _write(session, _data, data);
            continue;
          }
          if (reply == _error && bytes.length == 1) {
            if (type == _open && bytes[0] == _errorPassword) {
              throw const DesktopPdfError(kDesktopPdfPasswordRequired, 'encrypted');
            }
            throw DesktopPdfError(failCode, 'renderer error ${bytes[0]}');
          }
          if (reply != expected || (length != null && bytes.length != length)) break;
          return bytes;
        }
      } on DesktopPdfError {
        rethrow; // the renderer is fine, this document or page is not
      } catch (_) {
        // Silent too long, a broken pipe, or the vault could not be read: the stream is out of step either way.
      }
      session.kill();
      throw DesktopPdfError(crashCode, 'the renderer stopped');
    });
    session.turn = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _write(_Session session, int type, Uint8List payload) async {
    final header = Uint8List(5);
    header[0] = type;
    ByteData.sublistView(header).setUint32(1, payload.length, Endian.little);
    final sink = session.process.stdin;
    sink.add(header);
    sink.add(payload);
    await sink.flush().timeout(replyTimeout);
  }
}

class _Session {
  _Session(this.process, this.source, this.volId) : frames = _FrameReader(process.stdout) {
    // A write to a renderer that died surfaces here too; the request that was waiting reports it.
    unawaited(process.stdin.done.then<void>((_) {}, onError: (Object _) {}));
    unawaited(process.stderr.drain<void>().catchError((Object _) {}));
  }

  final Process process;
  final BookByteSource source;
  final int? volId;
  final _FrameReader frames;
  Future<void> turn = Future<void>.value();
  bool dead = false;

  void kill() {
    dead = true;
    process.kill(ProcessSignal.sigkill);
  }

  Future<void> dispose() async {
    kill();
    // The request in flight ends on the dead pipe; after that nothing touches the source.
    await turn.timeout(const Duration(seconds: 5), onTimeout: () {});
    await frames.cancel();
    await _closeQuietly(source);
  }
}

/// Splits the renderer's output into `[u8 type][u32 length][payload]` frames.
class _FrameReader {
  _FrameReader(Stream<List<int>> stream) : _chunks = StreamIterator(stream);

  final StreamIterator<List<int>> _chunks;
  Uint8List _pending = Uint8List(0);
  int _offset = 0;

  Future<(int, Uint8List)> next() async {
    final header = await _take(5);
    final length = ByteData.sublistView(header).getUint32(1, Endian.little);
    if (length > _maxFrame) throw const FormatException('oversized frame');
    return (header[0], await _take(length));
  }

  Future<Uint8List> _take(int count) async {
    final out = Uint8List(count);
    var filled = 0;
    while (filled < count) {
      if (_offset == _pending.length) {
        if (!await _chunks.moveNext()) throw const FormatException('the renderer closed the pipe');
        final chunk = _chunks.current;
        _pending = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
        _offset = 0;
      }
      final n = math.min(count - filled, _pending.length - _offset);
      out.setRange(filled, filled + n, _pending, _offset);
      filled += n;
      _offset += n;
    }
    return out;
  }

  Future<void> cancel() async {
    try {
      await _chunks.cancel();
    } catch (_) {
      // The process is gone; there is nothing left to release.
    }
  }
}

Future<void> _closeQuietly(BookByteSource source) async {
  try {
    await source.close();
  } catch (_) {
    // Best effort, as for the book reader.
  }
}

Uint8List _u32s(List<int> values) {
  final out = Uint8List(values.length * 4);
  final data = ByteData.sublistView(out);
  for (var i = 0; i < values.length; i++) {
    data.setUint32(i * 4, values[i], Endian.little);
  }
  return out;
}

Uint8List _u64(int value) => _u32s([value % 0x100000000, value ~/ 0x100000000]);

int _getU32(Uint8List bytes, int offset) => ByteData.sublistView(bytes).getUint32(offset, Endian.little);

bool _isPngOfSize(Uint8List png, int width, int height) {
  if (png.length < 33) return false;
  const signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  for (var i = 0; i < signature.length; i++) {
    if (png[i] != signature[i]) return false;
  }
  final data = ByteData.sublistView(png);
  return data.getUint32(16) == width && data.getUint32(20) == height;
}
