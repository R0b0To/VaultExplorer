/// The protocol between the command-line client and the agent: one JSON object per line over a local socket.
/// Command names, argument meanings and result codes follow the Android automation API
/// (docs/vaultexplorer-automation-setup.md). The full description is in docs/cli.md.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const cliVersion = '1.0.0';
const protocolName = 'vaultexplorer-cli';
const protocolVersion = 1;

/// The largest slice READ_FILE returns at once in JSON mode (and each chunk in raw streaming mode).
const maxReadLength = 1 << 20;

/// Upper bound accepted for a single length-prefixed chunk in raw streaming mode.
const maxRawChunkLength = 16 << 20;

abstract final class Commands {
  static const status = 'STATUS';
  static const unlock = 'UNLOCK_VAULT';
  static const lock = 'LOCK_VAULT';
  static const emergencyLock = 'EMERGENCY_LOCK';
  static const vaultInfo = 'VAULT_INFO';
  static const mount = 'MOUNT';
  static const unmount = 'UNMOUNT';
  static const listMounts = 'LIST_MOUNTS';
  static const listDir = 'LIST_DIR';
  static const stat = 'STAT';
  static const makeDir = 'MAKE_DIR';
  static const delete = 'DELETE';
  static const rename = 'RENAME';
  static const copy = 'COPY';
  static const createSymlink = 'CREATE_SYMLINK';
  static const readSymlink = 'READ_SYMLINK';
  static const setMtime = 'SET_MTIME';
  static const importFile = 'IMPORT_FILE';
  static const importFolder = 'IMPORT_FOLDER'; // same operation as IMPORT_FILE
  static const exportFile = 'EXPORT_FILE';
  static const exportFolder = 'EXPORT_FOLDER'; // same operation as EXPORT_FILE
  static const readFile = 'READ_FILE';
  static const writeFile = 'WRITE_FILE';
  static const checkMounted = 'CHECK_MOUNTED';
  static const archiveScan = 'ARCHIVE_SCAN';
  static const archiveExtract = 'ARCHIVE_EXTRACT';
  static const archiveCreate = 'ARCHIVE_CREATE';
  static const shutdown = 'SHUTDOWN';
}

/// `result_code` of a reply, and the exit status the command-line client ends with.
enum ResultCode {
  ok('OK', 0),
  error('ERROR', 1),
  invalidArgs('INVALID_ARGS', 2),
  authFail('AUTH_FAIL', 3),
  notMounted('NOT_MOUNTED', 4),
  forbidden('FORBIDDEN', 5),
  partial('PARTIAL', 6),
  busy('BUSY', 7);

  const ResultCode(this.wire, this.exitCode);

  final String wire;
  final int exitCode;

  static ResultCode fromWire(Object? wire) =>
      values.firstWhere((code) => code.wire == wire, orElse: () => ResultCode.error);
}

/// A request that cannot be carried out; becomes the reply's result code and message.
class ApiError implements Exception {
  ApiError(this.code, this.message);

  /// From the map form that crosses isolates (see [toMap]).
  ApiError.fromMap(Map<Object?, Object?> map)
      : code = ResultCode.fromWire(map['result_code']),
        message = map['result_message'] as String? ?? 'Unknown error';

  final ResultCode code;
  final String message;

  Map<String, Object?> toMap() => {'result_code': code.wire, 'result_message': message};

  @override
  String toString() => message;
}

/// One end of a connection: queued incoming JSON lines, optional length-prefixed raw streaming, and [send].
class MessageChannel {
  MessageChannel(this.socket, {this.maxLineBytes = 4 << 20}) {
    // Without a listener, a write after the peer went away surfaces as an unhandled error.
    socket.done.then<void>((_) {}, onError: (_) {});
    _subscription = socket.listen(_onData, onError: (_) => _finish(), onDone: _finish, cancelOnError: true);
  }

  final Socket socket;
  late final StreamSubscription<Uint8List> _subscription;

  /// Longest line accepted from the peer; the agent keeps it small until the peer has authenticated.
  int maxLineBytes;

  static const _rawPauseHighWater = 2 << 20;
  static const _rawResumeLowWater = 1 << 20;

  final _closed = Completer<void>();
  final _inbox = Queue<Map<String, Object?>>();
  final _partial = BytesBuilder(copy: false);
  Completer<void>? _arrival;

  bool _expectRawHeader = false;
  bool _inRawMode = false;
  final _rawQueue = Queue<Uint8List>();
  int _rawHeadOffset = 0;
  int _rawBufferedBytes = 0;
  bool _rawPaused = false;
  Completer<void>? _rawArrival;

  /// Completes when the peer disconnects (or the connection is dropped for misbehaving).
  Future<void> get closed => _closed.future;
  bool get isClosed => _closed.isCompleted;

  /// Tells the reader that if the next decoded JSON line has `"raw": true`, all bytes immediately
  /// following its newline belong to a length-prefixed binary stream until a zero-length marker.
  void expectRawAfterNextLine() {
    _expectRawHeader = true;
  }

  /// Switches the reader directly into length-prefixed raw binary mode (used by the agent before
  /// sending a `raw_upload: true` acknowledgement to a client).
  void enterRawMode() {
    _expectRawHeader = false;
    _inRawMode = true;
  }

  void _onData(Uint8List chunk) {
    if (_inRawMode) {
      _enqueueRaw(chunk);
      return;
    }
    _consumeJson(chunk);
  }

  void _consumeJson(Uint8List chunk) {
    var start = 0;
    while (start < chunk.length) {
      final newline = chunk.indexOf(10, start);
      if (newline < 0) break;
      _partial.add(Uint8List.sublistView(chunk, start, newline));
      start = newline + 1;
      if (_partial.length > maxLineBytes) return _drop();
      final Map<String, Object?> decoded;
      try {
        final raw = jsonDecode(utf8.decode(_partial.takeBytes()));
        if (raw is! Map<String, Object?>) return _drop();
        decoded = raw;
      } on FormatException {
        return _drop();
      }
      _inbox.add(decoded);
      if (_expectRawHeader) {
        _expectRawHeader = false;
        if (decoded['raw'] == true) {
          _inRawMode = true;
          if (start < chunk.length) _enqueueRaw(Uint8List.sublistView(chunk, start));
          _wake();
          return;
        }
      }
    }
    _partial.add(Uint8List.sublistView(chunk, start));
    if (_partial.length > maxLineBytes) return _drop();
    _wake();
  }

  void _enqueueRaw(Uint8List bytes) {
    if (bytes.isEmpty) return;
    _rawQueue.add(bytes);
    _rawBufferedBytes += bytes.length;
    if (!_rawPaused && _rawBufferedBytes >= _rawPauseHighWater) {
      _rawPaused = true;
      _subscription.pause();
    }
    _wakeRaw();
  }

  void _drainRawUpdate(int consumed) {
    _rawBufferedBytes -= consumed;
    if (_rawPaused && _rawBufferedBytes <= _rawResumeLowWater) {
      _rawPaused = false;
      _subscription.resume();
    }
  }

  Future<bool> _waitRaw() async {
    while (_rawBufferedBytes == 0) {
      if (_closed.isCompleted) return false;
      await (_rawArrival ??= Completer<void>()).future;
    }
    return true;
  }

  Future<Uint8List?> _readRawExact(int count) async {
    final out = Uint8List(count);
    var filled = 0;
    while (filled < count) {
      if (!await _waitRaw()) return null;
      final head = _rawQueue.first;
      final available = head.length - _rawHeadOffset;
      final take = available < (count - filled) ? available : (count - filled);
      out.setRange(filled, filled + take, head, _rawHeadOffset);
      filled += take;
      _rawHeadOffset += take;
      if (_rawHeadOffset == head.length) {
        _rawQueue.removeFirst();
        _rawHeadOffset = 0;
      }
      _drainRawUpdate(take);
    }
    return out;
  }

  Future<Uint8List?> _readRawUpTo(int maxBytes) async {
    if (!await _waitRaw()) return null;
    final head = _rawQueue.first;
    final available = head.length - _rawHeadOffset;
    final take = available < maxBytes ? available : maxBytes;
    final slice = (_rawHeadOffset == 0 && take == head.length)
        ? head
        : Uint8List.sublistView(head, _rawHeadOffset, _rawHeadOffset + take);
    _rawHeadOffset += take;
    if (_rawHeadOffset == head.length) {
      _rawQueue.removeFirst();
      _rawHeadOffset = 0;
    }
    _drainRawUpdate(take);
    return slice;
  }

  void _exitRawMode() {
    _inRawMode = false;
    final leftovers = <Uint8List>[];
    while (_rawQueue.isNotEmpty) {
      final head = _rawQueue.removeFirst();
      if (_rawHeadOffset < head.length) {
        leftovers.add(_rawHeadOffset == 0 ? head : Uint8List.sublistView(head, _rawHeadOffset));
      }
      _rawHeadOffset = 0;
    }
    _rawBufferedBytes = 0;
    if (_rawPaused) {
      _rawPaused = false;
      _subscription.resume();
    }
    for (final leftover in leftovers) {
      if (_closed.isCompleted) break;
      _consumeJson(leftover);
    }
  }

  /// Reads length-prefixed binary chunks until the zero-length end marker, invoking [onChunk] for each
  /// piece, then switches back to JSON-line mode so the trailing reply can be read via [next].
  Future<void> readRawStream(Future<void> Function(Uint8List chunk) onChunk) async {
    try {
      while (true) {
        final header = await _readRawExact(4);
        if (header == null) throw ApiError(ResultCode.error, 'The agent went away');
        final chunkLen = ByteData.sublistView(header).getUint32(0, Endian.big);
        if (chunkLen == 0) {
          _exitRawMode();
          return;
        }
        if (chunkLen > maxRawChunkLength) {
          _drop();
          throw ApiError(ResultCode.error, 'Malformed raw stream from the agent');
        }
        var remaining = chunkLen;
        while (remaining > 0) {
          final slice = await _readRawUpTo(remaining);
          if (slice == null) throw ApiError(ResultCode.error, 'The agent went away');
          remaining -= slice.length;
          await onChunk(slice);
        }
      }
    } finally {
      if (_inRawMode) _exitRawMode();
    }
  }

  void _drop() {
    _partial.clear();
    _rawQueue.clear();
    _rawHeadOffset = 0;
    _rawBufferedBytes = 0;
    _finish();
    socket.destroy();
  }

  void _finish() {
    if (!_closed.isCompleted) _closed.complete();
    _wake();
    _wakeRaw();
  }

  void _wake() {
    final waiter = _arrival;
    _arrival = null;
    waiter?.complete();
  }

  void _wakeRaw() {
    final waiter = _rawArrival;
    _rawArrival = null;
    waiter?.complete();
  }

  /// The next message, or null once the connection is closed and drained.
  Future<Map<String, Object?>?> next() async {
    while (_inbox.isEmpty) {
      if (_closed.isCompleted) return null;
      await (_arrival ??= Completer<void>()).future;
    }
    return _inbox.removeFirst();
  }

  void send(Map<String, Object?> message) {
    if (_closed.isCompleted) return;
    try {
      socket.add(utf8.encode('${jsonEncode(message)}\n'));
    } on Object {
      _finish();
    }
  }

  Future<void> sendAndFlush(Map<String, Object?> message) async {
    if (_closed.isCompleted) return;
    try {
      socket.add(utf8.encode('${jsonEncode(message)}\n'));
      await socket.flush();
    } on Object {
      _finish();
    }
  }

  Future<void> sendRawChunk(Uint8List data) async {
    if (_closed.isCompleted || data.isEmpty) return;
    try {
      final header = Uint8List(4);
      ByteData.sublistView(header).setUint32(0, data.length, Endian.big);
      socket.add(header);
      socket.add(data);
      await socket.flush();
    } on Object {
      _finish();
    }
  }

  Future<void> sendRawEnd() async {
    if (_closed.isCompleted) return;
    try {
      socket.add(const [0, 0, 0, 0]);
      await socket.flush();
    } on Object {
      _finish();
    }
  }

  Future<void> close() async {
    try {
      await socket.flush();
      await socket.close();
    } on Object {
      // The peer is already gone.
    }
    socket.destroy();
    _finish();
  }
}
