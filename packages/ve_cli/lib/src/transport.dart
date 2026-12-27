/// The local connection between client and agent: a Unix socket (Linux) or loopback TCP (Windows), and a
/// mutual HMAC-SHA256 handshake over a random key that only this user can read. The client proves it may
/// command the agent, and the agent proves it is the agent before any password is sent to it.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'protocol.dart';
import 'windows_acl.dart';

/// Linux limits a socket path to 107 bytes.
const _maxSocketPath = 100;

class Endpoint {
  Endpoint(this.directory);

  final String directory;

  String get socketPath => p.join(directory, 'agent.sock');
  String get portFile => p.join(directory, 'agent.port');
  String get keyFile => p.join(directory, 'agent.key');
  String get lockFile => p.join(directory, 'agent.lock');

  /// VE_CLI_TRANSPORT=tcp runs the Windows transport on Linux.
  bool get usesTcp =>
      Platform.isWindows ||
      Platform.environment['VE_CLI_TRANSPORT'] == 'tcp' ||
      utf8.encode(socketPath).length > _maxSocketPath;

  /// Creates the directory, readable by this user only; refuses one it cannot make so.
  void prepare() {
    Directory(directory).createSync(recursive: true);
    if (Platform.isWindows) {
      ensurePrivateWindowsDirectory(directory);
      return;
    }
    // chmod fails on a directory someone else owns, which is exactly when it must not be used.
    final result = Process.runSync('chmod', ['700', directory]);
    if (result.exitCode != 0 || Directory(directory).statSync().mode & 0x3F != 0) {
      throw ApiError(ResultCode.error, 'Cannot make $directory private to this user');
    }
  }

  /// Writes a new session key. Call after [prepare].
  Uint8List createKey() {
    final random = Random.secure();
    final key = Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)));
    _delete(keyFile);
    if (Platform.isWindows) {
      // Inherits the protected user-only DACL enforced on [directory] by [prepare].
      File(keyFile).writeAsStringSync(_hex(key), flush: true);
      return key;
    }
    // Create the inode with mode 0600 from the start (no window between create and chmod) and refuse
    // to overwrite or follow a pre-existing entry. No secret bytes pass through shell arguments.
    final created = Process.runSync('sh', ['-c', r'umask 077 && set -C && : > "$1"', '--', keyFile]);
    if (created.exitCode != 0 ||
        FileSystemEntity.typeSync(keyFile, followLinks: false) != FileSystemEntityType.file ||
        File(keyFile).statSync().mode & 0x3F != 0) {
      _delete(keyFile);
      throw ApiError(ResultCode.error, 'Cannot create a private key file at $keyFile');
    }
    final raf = File(keyFile).openSync(mode: FileMode.writeOnly);
    try {
      raf.writeStringSync(_hex(key));
      raf.flushSync();
    } finally {
      raf.closeSync();
    }
    return key;
  }

  Future<ServerSocket> listen() async {
    _delete(socketPath);
    _delete(portFile);
    if (!usesTcp) return ServerSocket.bind(InternetAddress(socketPath, type: InternetAddressType.unix), 0);
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    // Written aside and renamed, so a client never reads half a number.
    File('$portFile.tmp').writeAsStringSync('${server.port}', flush: true);
    File('$portFile.tmp').renameSync(portFile);
    return server;
  }

  /// A connected socket, or null when no agent is listening.
  Future<Socket?> connect() async {
    try {
      if (!usesTcp) {
        if (FileSystemEntity.typeSync(socketPath) == FileSystemEntityType.notFound) return null;
        return await Socket.connect(InternetAddress(socketPath, type: InternetAddressType.unix), 0,
            timeout: const Duration(seconds: 5));
      }
      final port = int.tryParse(File(portFile).readAsStringSync().trim());
      if (port == null) return null;
      return await Socket.connect(InternetAddress.loopbackIPv4, port, timeout: const Duration(seconds: 5));
    } on SocketException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  void removeFiles() {
    _delete(socketPath);
    _delete(portFile);
    _delete(keyFile);
  }

  static void _delete(String path) {
    try {
      // typeSync, not File.existsSync: a socket is not a "file".
      if (FileSystemEntity.typeSync(path, followLinks: false) != FileSystemEntityType.notFound) {
        File(path).deleteSync();
      }
    } on FileSystemException {
      // Gone already.
    }
  }
}

/// The agent's side of the handshake. False means the peer does not hold the key.
Future<bool> authenticateClient(MessageChannel channel, Uint8List key) async {
  final serverNonce = _nonce();
  channel.send({'proto': protocolName, 'version': protocolVersion, 'nonce': serverNonce});
  final reply = await channel.next();
  final clientNonce = reply?['nonce'];
  final proof = reply?['proof'];
  if (clientNonce is! String || proof is! String || clientNonce.length > 128) return false;
  if (!_equal(proof, _mac(key, 'client|$serverNonce|$clientNonce'))) return false;
  channel.send({'proof': _mac(key, 'agent|$clientNonce|$serverNonce')});
  return true;
}

/// The client's side of the handshake. Throws when the peer is not the agent.
Future<void> authenticateAgent(MessageChannel channel, Endpoint endpoint) async {
  ApiError refused([String why = 'it did not prove that it is the agent']) =>
      ApiError(ResultCode.error, 'Not talking to the agent: $why');

  final hello = await channel.next();
  final serverNonce = hello?['nonce'];
  if (hello?['proto'] != protocolName || serverNonce is! String) throw refused();
  if (hello?['version'] != protocolVersion) {
    throw refused('it speaks another protocol version; run "vaultexplorer-cli agent stop"');
  }
  final Uint8List key;
  try {
    key = _unhex(File(endpoint.keyFile).readAsStringSync().trim());
  } on FileSystemException {
    throw refused('its key is missing');
  }
  final clientNonce = _nonce();
  channel.send({'nonce': clientNonce, 'proof': _mac(key, 'client|$serverNonce|$clientNonce')});
  final reply = await channel.next();
  final proof = reply?['proof'];
  if (proof is! String || !_equal(proof, _mac(key, 'agent|$clientNonce|$serverNonce'))) throw refused();
}

String _nonce() {
  final random = Random.secure();
  return _hex(List.generate(16, (_) => random.nextInt(256)));
}

String _mac(Uint8List key, String message) =>
    _hex(Hmac(sha256, key).convert(utf8.encode(message)).bytes);

/// Compares in time that does not depend on where the strings differ.
bool _equal(String a, String b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return difference == 0;
}

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List _unhex(String text) => Uint8List.fromList(
    [for (var i = 0; i + 1 < text.length; i += 2) int.parse(text.substring(i, i + 2), radix: 16)]);
