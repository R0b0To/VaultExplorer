// Read/lock client for the desktop `vaultexplorer-cli` background agent (Option C).
//
// When the GUI hits `VE_ERR_BUSY` opening a container or folder vault, it uses this helper to check
// whether the local CLI agent is holding the vault (and whether it has OS mounts), and lets the user
// lock it in the CLI without leaving the app. It never starts the agent, never creates runtime files,
// and never exposes GUI-unlocked vaults over IPC.
//
// Protocol and runtime-directory lookup mirror `packages/ve_cli/lib/src/{paths,transport,protocol}.dart`.
import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

const _cliProtocolName = 'vaultexplorer-cli';
const _cliProtocolVersion = 1;
const _maxSocketPath = 100;

/// One OS mount reported by the CLI agent for a vault session.
class CliVaultMount {
  const CliVaultMount({
    required this.id,
    required this.mountPoint,
    required this.subPath,
    required this.readOnly,
  });

  final int id;
  final String mountPoint;
  final String subPath;
  final bool readOnly;

  Map<String, Object?> toMap() => {
        'id': id,
        'mountPoint': mountPoint,
        'subPath': subPath,
        'readOnly': readOnly,
      };
}

/// One unlocked vault reported by the CLI agent's `STATUS` reply.
class CliVaultSession {
  const CliVaultSession({
    required this.name,
    required this.path,
    required this.format,
    required this.readOnly,
    required this.busy,
    this.mounts = const [],
  });

  final String name;
  final String path;
  final String format;
  final bool readOnly;
  final bool busy;
  final List<CliVaultMount> mounts;

  static CliVaultSession? fromJson(Map<Object?, Object?> map) {
    final name = map['name'];
    final path = map['path'];
    if (name is! String || path is! String) return null;
    final rawMounts = map['mounts'];
    final mounts = <CliVaultMount>[];
    if (rawMounts is List) {
      for (final raw in rawMounts) {
        if (raw is! Map) continue;
        final mp = raw['mount_point'];
        if (mp is! String || mp.isEmpty) continue;
        mounts.add(CliVaultMount(
          id: (raw['id'] as num?)?.toInt() ?? 0,
          mountPoint: mp,
          subPath: (raw['subpath'] as String?) ?? '',
          readOnly: raw['read_only'] == true,
        ));
      }
    }
    return CliVaultSession(
      name: name,
      path: path,
      format: (map['format'] as String?) ?? 'unknown',
      readOnly: map['read_only'] == true,
      busy: map['busy'] == true,
      mounts: mounts,
    );
  }

  Map<String, Object?> toDetails() => {
        'name': name,
        'path': path,
        'format': format,
        'readOnly': readOnly,
        'busy': busy,
        'mounts': [for (final m in mounts) m.toMap()],
      };

  /// Concise, user-facing description shown when the GUI cannot claim the vault.
  String describeConflict() {
    final parts = <String>[readOnly ? 'read-only' : 'read-write'];
    if (mounts.isNotEmpty) {
      final list = mounts.map((m) => m.mountPoint).join(', ');
      parts.add('mounted at $list');
    }
    if (busy) {
      parts.add('operation in progress');
    }
    return 'This vault is open in vaultexplorer-cli (${parts.join(', ')}).';
  }
}

typedef HmacSha256Fn = Future<Uint8List?> Function(Uint8List key, Uint8List data);

/// Resolves the CLI agent's runtime directory without creating it (same rules as `ve_cli`).
String cliAgentRuntimeDir([Map<String, String>? env]) {
  final e = env ?? Platform.environment;
  final override = e['VE_CLI_RUNTIME_DIR'] ?? '';
  if (override.isNotEmpty) return p.absolute(override);
  if (Platform.isWindows) {
    final local = e['LOCALAPPDATA'] ?? '';
    final home = e['USERPROFILE'] ?? Directory.current.path;
    return p.join(local.isEmpty ? p.join(home, 'AppData', 'Local') : local, 'VaultExplorer', 'cli');
  }
  var runtime = e['XDG_RUNTIME_DIR'] ?? '';
  if (runtime.isEmpty) {
    final uid = _linuxUid();
    if (uid != null && Directory('/run/user/$uid').existsSync()) runtime = '/run/user/$uid';
  }
  final home = e['HOME'] ?? Directory.current.path;
  return runtime.isEmpty ? p.join(home, '.cache', 'vaultexplorer-cli') : p.join(runtime, 'vaultexplorer-cli');
}

String? _linuxUid() {
  try {
    for (final line in File('/proc/self/status').readAsLinesSync()) {
      if (line.startsWith('Uid:')) return line.split(RegExp(r'\s+'))[1];
    }
  } on FileSystemException {
    // Not Linux, or /proc is unavailable.
  }
  return null;
}

String _canonicalForCompare(String path) {
  final abs = p.normalize(p.absolute(path));
  try {
    return switch (FileSystemEntity.typeSync(abs)) {
      FileSystemEntityType.directory => Directory(abs).resolveSymbolicLinksSync(),
      FileSystemEntityType.notFound => abs,
      _ => File(abs).resolveSymbolicLinksSync(),
    };
  } on FileSystemException {
    return abs;
  }
}

class DesktopCliAgentClient {
  DesktopCliAgentClient({
    required this.hmacSha256,
    String? Function()? runtimeDirProvider,
    this.timeout = const Duration(milliseconds: 1500),
  }) : _runtimeDirProvider = runtimeDirProvider ?? cliAgentRuntimeDir;

  final HmacSha256Fn hmacSha256;
  final String? Function() _runtimeDirProvider;
  final Duration timeout;

  /// Returns the matching CLI session holding [vaultPath], or null if no agent is running,
  /// authentication fails, or the vault is not open in the CLI.
  Future<CliVaultSession?> findVault(String vaultPath) async {
    final target = _canonicalForCompare(vaultPath);
    final reply = await _send('STATUS', const {}, timeout: timeout);
    if (reply == null || reply['result_code'] != 'OK') return null;
    final rawVaults = reply['vaults'];
    if (rawVaults is! List) return null;
    for (final raw in rawVaults) {
      if (raw is! Map) continue;
      final session = CliVaultSession.fromJson(raw);
      if (session == null) continue;
      if (p.equals(_canonicalForCompare(session.path), target)) return session;
    }
    return null;
  }

  /// Asks the running CLI agent to lock [name] (optionally force-unmounting busy mounts / cancelling ops).
  Future<({bool ok, String code, String message})> lockVault({
    required String name,
    String? containerPath,
    bool force = false,
  }) async {
    final reply = await _send(
      'LOCK_VAULT',
      {
        'vault': name,
        if (containerPath != null && containerPath.isNotEmpty) 'container_path': containerPath,
        'force': force,
      },
      // Give the agent extra time when flushing or unmounting cleanly.
      timeout: const Duration(seconds: 15),
    );
    if (reply == null) {
      return (ok: false, code: 'ERROR', message: 'Could not reach vaultexplorer-cli');
    }
    final code = (reply['result_code'] as String?) ?? 'ERROR';
    final message = (reply['result_message'] as String?) ?? (code == 'OK' ? 'Locked' : 'Lock failed');
    return (ok: code == 'OK', code: code, message: message);
  }

  Future<Map<String, Object?>?> _send(
    String command,
    Map<String, Object?> args, {
    required Duration timeout,
  }) async {
    final dir = _runtimeDirProvider();
    if (dir == null || dir.isEmpty) return null;
    final keyFile = File(p.join(dir, 'agent.key'));
    final Uint8List key;
    try {
      key = _unhex(keyFile.readAsStringSync().trim());
      if (key.isEmpty) return null;
    } on Object {
      return null;
    }

    final socket = await _connect(dir);
    if (socket == null) return null;
    final lines = _LineReader(socket);
    try {
      return await () async {
        final hello = await lines.next();
        final serverNonce = hello?['nonce'];
        if (hello?['proto'] != _cliProtocolName ||
            hello?['version'] != _cliProtocolVersion ||
            serverNonce is! String) {
          return null;
        }
        final clientNonce = _randomNonce();
        final clientProof = await _macHex(key, 'client|$serverNonce|$clientNonce');
        if (clientProof == null) return null;
        lines.send({'nonce': clientNonce, 'proof': clientProof});
        final auth = await lines.next();
        final expected = await _macHex(key, 'agent|$clientNonce|$serverNonce');
        if (expected == null || auth?['proof'] is! String || !_constantTimeEquals(auth!['proof'] as String, expected)) {
          return null;
        }
        lines.send({'id': 1, 'command': command, 'args': args});
        while (true) {
          final msg = await lines.next();
          if (msg == null) return null;
          if (!msg.containsKey('event')) return msg;
        }
      }()
          .timeout(timeout);
    } on Object {
      return null;
    } finally {
      key.fillRange(0, key.length, 0);
      await lines.close();
    }
  }

  Future<Socket?> _connect(String dir) async {
    final sockPath = p.join(dir, 'agent.sock');
    final portPath = p.join(dir, 'agent.port');
    final useTcp = Platform.isWindows ||
        Platform.environment['VE_CLI_TRANSPORT'] == 'tcp' ||
        utf8.encode(sockPath).length > _maxSocketPath;
    try {
      if (!useTcp) {
        if (FileSystemEntity.typeSync(sockPath) == FileSystemEntityType.notFound) return null;
        return await Socket.connect(
          InternetAddress(sockPath, type: InternetAddressType.unix),
          0,
          timeout: timeout,
        );
      }
      final portFile = File(portPath);
      if (!portFile.existsSync()) return null;
      final port = int.tryParse(portFile.readAsStringSync().trim());
      if (port == null || port <= 0 || port > 65535) return null;
      return await Socket.connect(InternetAddress.loopbackIPv4, port, timeout: timeout);
    } on Object {
      return null;
    }
  }

  Future<String?> _macHex(Uint8List key, String message) async {
    final digest = await hmacSha256(key, Uint8List.fromList(utf8.encode(message)));
    if (digest == null) return null;
    return _hex(digest);
  }
}

class _LineReader {
  _LineReader(this.socket) {
    socket.done.then<void>((_) {}, onError: (_) {});
    socket.listen(_onData, onError: (_) => _finish(), onDone: _finish, cancelOnError: true);
  }

  static const _maxLineBytes = 4 << 20;

  final Socket socket;
  final _closed = Completer<void>();
  final _inbox = Queue<Map<String, Object?>>();
  final _partial = BytesBuilder(copy: false);
  Completer<void>? _waiter;

  void _onData(Uint8List chunk) {
    var start = 0;
    while (start < chunk.length) {
      final nl = chunk.indexOf(10, start);
      if (nl < 0) break;
      _partial.add(Uint8List.sublistView(chunk, start, nl));
      start = nl + 1;
      if (_partial.length > _maxLineBytes) {
        _finish();
        socket.destroy();
        return;
      }
      try {
        final decoded = jsonDecode(utf8.decode(_partial.takeBytes()));
        if (decoded is! Map<String, Object?>) {
          _finish();
          socket.destroy();
          return;
        }
        _inbox.add(decoded);
      } on FormatException {
        _finish();
        socket.destroy();
        return;
      }
    }
    _partial.add(Uint8List.sublistView(chunk, start));
    if (_partial.length > _maxLineBytes) {
      _finish();
      socket.destroy();
      return;
    }
    _wake();
  }

  void _finish() {
    if (!_closed.isCompleted) _closed.complete();
    _wake();
  }

  void _wake() {
    final w = _waiter;
    _waiter = null;
    w?.complete();
  }

  Future<Map<String, Object?>?> next() async {
    while (_inbox.isEmpty) {
      if (_closed.isCompleted) return null;
      await (_waiter ??= Completer<void>()).future;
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

  Future<void> close() async {
    try {
      await socket.flush();
      await socket.close();
    } on Object {
      // Peer already gone.
    }
    socket.destroy();
    _finish();
  }
}

String _randomNonce() {
  final random = Random.secure();
  return _hex(List.generate(16, (_) => random.nextInt(256)));
}

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List _unhex(String text) {
  if (text.length.isOdd) return Uint8List(0);
  return Uint8List.fromList([
    for (var i = 0; i < text.length; i += 2) int.parse(text.substring(i, i + 2), radix: 16),
  ]);
}

bool _constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}
