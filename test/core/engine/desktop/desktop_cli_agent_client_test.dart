import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_cli_agent_client.dart';

Future<Uint8List?> _hmacSha256(Uint8List key, Uint8List data) async =>
    Uint8List.fromList(Hmac(sha256, key).convert(data).bytes);

String _macHex(List<int> key, String message) =>
    Hmac(sha256, key).convert(utf8.encode(message)).bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

class _FakeCliAgent {
  _FakeCliAgent._(this.dir, this.server, this.key, this.onCommand, {required this.spoofProof});

  final Directory dir;
  final ServerSocket server;
  final List<int> key;
  final Map<String, Object?> Function(String command, Map<String, Object?> args) onCommand;
  final bool spoofProof;

  static Future<_FakeCliAgent> start(
    Directory dir,
    Map<String, Object?> Function(String command, Map<String, Object?> args) onCommand, {
    bool spoofProof = false,
  }) async {
    final key = List<int>.generate(32, (i) => i + 1);
    File(p.join(dir.path, 'agent.key')).writeAsStringSync(_hex(key));
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    File(p.join(dir.path, 'agent.port')).writeAsStringSync('${server.port}');
    final agent = _FakeCliAgent._(dir, server, key, onCommand, spoofProof: spoofProof);
    server.listen(agent._handle);
    return agent;
  }

  void _handle(Socket socket) {
    const serverNonce = '11223344556677889900aabbccddeeff';
    socket.write('${jsonEncode({'proto': 'vaultexplorer-cli', 'version': 1, 'nonce': serverNonce})}\n');
    var authed = false;
    final buf = StringBuffer();
    socket.cast<List<int>>().transform(utf8.decoder).listen(
      (chunk) {
        buf.write(chunk);
        while (true) {
          final text = buf.toString();
          final nl = text.indexOf('\n');
          if (nl < 0) break;
          final line = text.substring(0, nl);
          buf
            ..clear()
            ..write(text.substring(nl + 1));
          final msg = jsonDecode(line) as Map<String, Object?>;
          if (!authed) {
            final clientNonce = msg['nonce'] as String;
            final proof = msg['proof'] as String;
            if (proof != _macHex(key, 'client|$serverNonce|$clientNonce')) {
              socket.destroy();
              return;
            }
            authed = true;
            final replyProof = spoofProof ? '00' * 32 : _macHex(key, 'agent|$clientNonce|$serverNonce');
            socket.write('${jsonEncode({'proof': replyProof})}\n');
            continue;
          }
          final reply = onCommand(msg['command'] as String, (msg['args'] as Map<String, Object?>?) ?? const {});
          socket.write('${jsonEncode({'id': msg['id'], ...reply})}\n');
        }
      },
      onError: (_) {},
    );
  }

  Future<void> close() => server.close();
}

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('ve_cli_probe_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('returns null without creating a missing runtime dir', () async {
    final missing = p.join(tmp.path, 'absent');
    final client = DesktopCliAgentClient(
      hmacSha256: _hmacSha256,
      runtimeDirProvider: () => missing,
    );
    expect(await client.findVault(p.join(tmp.path, 'vault.hc')), isNull);
    expect(Directory(missing).existsSync(), isFalse);
  });

  test('finds matching CLI vault with mounts and locks it', () async {
    final vaultPath = p.join(tmp.path, 'secret.hc');
    File(vaultPath).writeAsBytesSync(const []);
    final seen = <(String, Map<String, Object?>)>[];
    final previousTransport = Platform.environment['VE_CLI_TRANSPORT'];
    expect(previousTransport, anyOf(isNull, isA<String>()));

    final agent = await _FakeCliAgent.start(tmp, (cmd, args) {
      seen.add((cmd, args));
      if (cmd == 'STATUS') {
        return {
          'result_code': 'OK',
          'vaults': [
            {
              'name': 'secret',
              'path': vaultPath,
              'format': 'veracrypt',
              'read_only': false,
              'busy': false,
              'mounts': [
                {'id': 1, 'mount_point': 'Z:', 'subpath': '', 'read_only': false},
              ],
            },
          ],
        };
      }
      if (cmd == 'LOCK_VAULT') {
        return args['force'] == true
            ? {'result_code': 'OK', 'result_message': 'Locked "secret"'}
            : {'result_code': 'BUSY', 'result_message': 'Files are open at Z: (use --force)'};
      }
      return {'result_code': 'INVALID_ARGS', 'result_message': 'unexpected'};
    });
    addTearDown(agent.close);

    final client = DesktopCliAgentClient(hmacSha256: _hmacSha256, runtimeDirProvider: () => tmp.path);
    final found = await client.findVault(vaultPath);
    expect(found, isNotNull);
    expect(found!.name, 'secret');
    expect(found.describeConflict(), 'This vault is open in vaultexplorer-cli (read-write, mounted at Z:).');

    final conflict = CliVaultConflict.fromDetails(found.toDetails());
    expect(conflict, isNotNull);
    expect(conflict!.mounts, ['Z:']);
    expect(conflict.readOnly, isFalse);

    final polite = await client.lockVault(name: 'secret', containerPath: vaultPath);
    expect(polite.ok, isFalse);
    expect(polite.code, 'BUSY');

    final forced = await client.lockVault(name: 'secret', containerPath: vaultPath, force: true);
    expect(forced.ok, isTrue);
    expect(forced.code, 'OK');
  }, skip: !Platform.isWindows && Platform.environment['VE_CLI_TRANSPORT'] != 'tcp' ? 'uses TCP fake server' : false);

  test('refuses spoofed agent proof before sending STATUS', () async {
    var sawStatus = false;
    final agent = await _FakeCliAgent.start(
      tmp,
      (cmd, _) {
        if (cmd == 'STATUS') sawStatus = true;
        return {'result_code': 'OK', 'vaults': const []};
      },
      spoofProof: true,
    );
    addTearDown(agent.close);

    final client = DesktopCliAgentClient(hmacSha256: _hmacSha256, runtimeDirProvider: () => tmp.path);
    expect(await client.findVault(p.join(tmp.path, 'vault.hc')), isNull);
    expect(sawStatus, isFalse);
  }, skip: !Platform.isWindows && Platform.environment['VE_CLI_TRANSPORT'] != 'tcp' ? 'uses TCP fake server' : false);

  test('describeConflict formats read-only and busy states', () {
    const s = CliVaultSession(
      name: 'docs',
      path: r'C:\vaults\docs.hc',
      format: 'veracrypt',
      readOnly: true,
      busy: true,
    );
    expect(s.describeConflict(), 'This vault is open in vaultexplorer-cli (read-only, operation in progress).');
  });
}
