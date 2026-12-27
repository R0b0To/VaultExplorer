/// The command line: parsing, passwords, and printing.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'agent.dart';
import 'client.dart';
import 'paths.dart';
import 'protocol.dart';
import 'transport.dart';

const _program = 'vaultexplorer-cli';

const _usage = '''
Usage: $_program [--json] <command> [arguments]

Vaults
  unlock <container|folder>   Unlock a container file or a vault folder
      --name NAME             Name to refer to it by (default: the file name)
      --read-only, -r         Refuse every change
      --pim N                 VeraCrypt PIM
      --keyfile FILE          Keyfile; repeat for several
      --auto-lock TIME        Lock after this much idle time: 90s, 15m, 2h, never (default 15m)
      --password-stdin        Read the password from the first line of standard input
      --password-env NAME     Read it from an environment variable
      --password-file FILE    Read it from the first line of a file
      --no-password           Keyfiles only
  lock <vault> | --all        Lock; waits for running operations unless --force
  status                      List unlocked vaults

Files (<vault> is a name or the path it was unlocked from; vault paths use "/")
  ls <vault> [path] [-R]
  import <vault> <host file or folder>... <vault destination>
      --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
      --delete-source         Wipe each source after verifying its copy in the vault
  export <vault> <vault path> <host destination>
      --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
  cat <vault> <path>          Write a file to standard output
  mkdir <vault> <path> [-p]
  rm <vault> <path> [-r]
  mv <vault> <from> <to>

Agent (holds unlocked vaults; starts and stops by itself)
  agent status | stop | run

Exit status: 0 OK, 1 error, 2 invalid arguments, 3 wrong password, 4 not unlocked, 5 read-only,
6 partial failure, 7 busy (open in another process).
''';

/// Which options each command takes.
const _commands = <String, ({Set<String> flags, Set<String> options})>{
  'unlock': (
    flags: {'read-only', 'password-stdin', 'no-password'},
    options: {'name', 'pim', 'keyfile', 'password-env', 'password-file', 'auto-lock'},
  ),
  'lock': (flags: {'all', 'force'}, options: {}),
  'status': (flags: {}, options: {}),
  'ls': (flags: {'recursive'}, options: {}),
  'import': (flags: {'no-recursive', 'skip-existing', 'delete-source'}, options: {'pattern', 'exclude'}),
  'export': (flags: {'no-recursive', 'skip-existing'}, options: {'pattern', 'exclude'}),
  'cat': (flags: {}, options: {}),
  'mkdir': (flags: {'parents'}, options: {}),
  'rm': (flags: {'recursive'}, options: {}),
  'mv': (flags: {}, options: {}),
  'agent': (flags: {}, options: {}),
};

const _short = {
  'unlock': {'-r': 'read-only'},
  'ls': {'-R': 'recursive', '-r': 'recursive'},
  'mkdir': {'-p': 'parents'},
  'rm': {'-r': 'recursive', '-R': 'recursive'},
};

class _Arguments {
  final positional = <String>[];
  final flags = <String>{};
  final options = <String, List<String>>{};

  String? option(String name) => options[name]?.last;
}

ApiError _usageError(String message) => ApiError(ResultCode.invalidArgs, '$message\nTry "$_program --help".');

_Arguments _parse(String command, List<String> argv) {
  final spec = _commands[command]!;
  final parsed = _Arguments();
  var optionsDone = false;
  for (var i = 0; i < argv.length; i++) {
    var word = argv[i];
    if (optionsDone || word == '-' || !word.startsWith('-')) {
      parsed.positional.add(word);
      continue;
    }
    if (word == '--') {
      optionsDone = true;
      continue;
    }
    final short = _short[command]?[word];
    if (short != null) word = '--$short';
    final equals = word.indexOf('=');
    final name = word.substring(word.startsWith('--') ? 2 : 1, equals < 0 ? word.length : equals);
    if (spec.flags.contains(name) && equals < 0) {
      parsed.flags.add(name);
    } else if (spec.options.contains(name)) {
      if (equals < 0 && i + 1 >= argv.length) throw _usageError('--$name needs a value');
      (parsed.options[name] ??= []).add(equals < 0 ? argv[++i] : word.substring(equals + 1));
    } else {
      throw _usageError('Unknown option for $command: ${argv[i]}');
    }
  }
  return parsed;
}

/// Runs one invocation and returns the exit status.
Future<int> runCli(List<String> argv) async {
  final words = [...argv];
  var json = false;
  var help = false;
  var version = false;
  final end = words.indexOf('--');
  for (var i = (end < 0 ? words.length : end) - 1; i >= 0; i--) {
    switch (words[i]) {
      case '--json':
        json = true;
      case '--help' || '-h':
        help = true;
      case '--version':
        version = true;
      default:
        continue;
    }
    words.removeAt(i);
  }
  if (version) {
    stdout.writeln('$_program $cliVersion (protocol $protocolVersion)');
    return 0;
  }
  if (help || words.isEmpty || words.first == 'help') {
    stdout.write(_usage);
    return words.isEmpty && !help ? ResultCode.invalidArgs.exitCode : 0;
  }

  try {
    final command = words.removeAt(0);
    if (!_commands.containsKey(command)) throw _usageError('Unknown command: $command');
    return await _Cli(json: json).run(command, _parse(command, words));
  } on ApiError catch (error) {
    if (json) {
      stdout.writeln(jsonEncode(error.toMap()));
    } else {
      stderr.writeln('$_program: ${error.message}');
    }
    return error.code.exitCode;
  } on FileSystemException catch (error) {
    stderr.writeln('$_program: ${error.message}: ${error.path ?? ''} ${error.osError?.message ?? ''}');
    return ResultCode.error.exitCode;
  } on StateError catch (error) {
    // VeNative.open: the engine library is missing or too old.
    stderr.writeln('$_program: ${error.message}');
    return ResultCode.error.exitCode;
  }
}

class _Cli {
  _Cli({required this.json});

  final bool json;
  late final Endpoint endpoint = Endpoint(runtimeDir());
  bool _progressShown = false;

  Future<int> run(String command, _Arguments args) async {
    void expect(int min, [int? max]) {
      final count = args.positional.length;
      if (count < min || (max != null && count > max)) throw _usageError('Wrong number of arguments for $command');
    }

    switch (command) {
      case 'agent':
        expect(1, 1);
        return _agent(args.positional.first);
      case 'unlock':
        expect(1, 1);
        return _unlock(args);
      case 'status':
        expect(0, 0);
        return _status();
      case 'lock':
        final all = args.flags.contains('all');
        expect(all ? 0 : 1, all ? 0 : 1);
        return _lock(args);
    }

    final paths = args.positional;
    switch (command) {
      case 'ls':
        expect(1, 2);
        return _vaultCommand(Commands.listDir, paths.first, {
          'path': paths.length > 1 ? paths[1] : '',
          'recursive': args.flags.contains('recursive'),
        }, _printListing);
      case 'cat':
        expect(2, 2);
        return _cat(paths[0], paths[1]);
      case 'mkdir':
        expect(2, 2);
        return _vaultCommand(Commands.makeDir, paths[0], {'path': paths[1], 'parents': args.flags.contains('parents')});
      case 'rm':
        expect(2, 2);
        return _vaultCommand(Commands.delete, paths[0], {'path': paths[1], 'recursive': args.flags.contains('recursive')});
      case 'mv':
        expect(3, 3);
        return _vaultCommand(Commands.rename, paths[0], {'from': paths[1], 'to': paths[2]});
      case 'import':
        expect(3);
        return _vaultCommand(Commands.importFile, paths.first, {
          'sources': [for (final source in paths.sublist(1, paths.length - 1)) _hostPath(source)],
          'dest': paths.last,
          'delete_source': args.flags.contains('delete-source'),
          ..._transferOptions(args),
        }, _printTransfer);
      case 'export':
        expect(3, 3);
        final dest = paths[2];
        return _vaultCommand(Commands.exportFile, paths.first, {
          'source': paths[1],
          'dest': _hostPath(dest),
          'dest_is_dir': dest.endsWith('/') || dest.endsWith(p.separator),
          ..._transferOptions(args),
        }, _printTransfer);
    }
    throw _usageError('Unknown command: $command');
  }

  /// Absolute, because the agent has its own working directory.
  String _hostPath(String path) {
    if (path.isEmpty) throw _usageError('Empty path');
    return p.normalize(p.absolute(path));
  }

  Map<String, Object?> _transferOptions(_Arguments args) => {
        'pattern': ?args.option('pattern'),
        'exclude': ?args.option('exclude'),
        'recursive': !args.flags.contains('no-recursive'),
        'skip_existing': args.flags.contains('skip-existing'),
      };

  /// Prints a reply and turns its result code into the exit status.
  int _finish(Map<String, Object?> reply, [void Function(Map<String, Object?>)? print]) {
    _clearProgress();
    final code = ResultCode.fromWire(reply['result_code']);
    if (json) {
      stdout.writeln(jsonEncode(reply));
    } else if (code == ResultCode.ok || code == ResultCode.partial || reply.containsKey('matched_count')) {
      print != null ? print(reply) : stdout.writeln(reply['result_message']);
    } else {
      stderr.writeln('$_program: ${reply['result_message']}');
    }
    return code.exitCode;
  }

  void _showProgress(Map<String, Object?> event) {
    if (json || !stderr.hasTerminal || !stderr.supportsAnsiEscapes) return;
    _progressShown = true;
    final name = '${event['name']}';
    final shown = name.length > 60 ? '...${name.substring(name.length - 57)}' : name;
    stderr.write('\r\x1b[K[${(event['done'] as int) + 1}/${event['total']}] ${_printable(shown)}');
  }

  void _clearProgress() {
    if (_progressShown) stderr.write('\r\x1b[K');
    _progressShown = false;
  }

  /// Names come from inside a vault: keep control characters from reaching the terminal.
  String _printable(String text) => text.replaceAll(RegExp(r'[\x00-\x1f\x7f-\x9f]'), '?');

  Future<AgentClient> _running() async =>
      await AgentClient.connect(endpoint) ??
      (throw ApiError(ResultCode.notMounted, 'No vaults are unlocked. Start with: $_program unlock <container>'));

  Map<String, Object?> _vaultArgs(String vault) => {'vault': vault, 'container_path': canonicalPath(vault)};

  Future<int> _vaultCommand(
    String command,
    String vault,
    Map<String, Object?> args, [
    void Function(Map<String, Object?>)? print,
  ]) async {
    final client = await _running();
    try {
      return _finish(await client.request(command, {..._vaultArgs(vault), ...args}, _showProgress), print);
    } finally {
      await client.close();
    }
  }

  // ── commands ──

  Future<int> _unlock(_Arguments args) async {
    final path = canonicalPath(args.positional.single);
    if (FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound) {
      throw ApiError(ResultCode.invalidArgs, 'No such file or folder: ${args.positional.single}');
    }
    int? number(String name) {
      final raw = args.option(name);
      if (raw == null) return null;
      final value = int.tryParse(raw);
      if (value == null || value < 0) throw _usageError('--$name must be a number');
      return value;
    }

    final request = <String, Object?>{
      'path': path,
      'name': ?args.option('name'),
      'read_only': args.flags.contains('read-only'),
      'pim': number('pim') ?? 0,
      'keyfiles': [for (final file in args.options['keyfile'] ?? const <String>[]) _hostPath(file)],
      'auto_lock': _duration(args.option('auto-lock')),
    };
    final password = await _password(args, p.basename(path));
    final client = await AgentClient.connectOrStart(endpoint);
    try {
      request['password'] = base64Encode(password);
      password.fillRange(0, password.length, 0);
      return _finish(await client.request(Commands.unlock, request), (reply) {
        final seconds = reply['auto_lock_seconds'] as int? ?? 0;
        final notes = [
          reply['format'],
          if (reply['read_only'] == true) 'read-only',
          if (seconds > 0) 'locks after ${_span(seconds)} idle',
        ];
        stdout.writeln('${reply['result_message']} (${notes.join(', ')})');
      });
    } finally {
      await client.close();
    }
  }

  int? _duration(String? text) {
    if (text == null) return null;
    if (text == 'never' || text == '0') return 0;
    final match = RegExp(r'^(\d{1,6})([smhd])$').firstMatch(text);
    if (match == null) throw _usageError('--auto-lock takes a time such as 90s, 15m, 2h, or "never"');
    return int.parse(match[1]!) * const {'s': 1, 'm': 60, 'h': 3600, 'd': 86400}[match[2]]!;
  }

  String _span(int seconds) => seconds % 3600 == 0
      ? '${seconds ~/ 3600}h'
      : seconds % 60 == 0
          ? '${seconds ~/ 60}m'
          : '${seconds}s';

  Future<Uint8List> _password(_Arguments args, String label) async {
    final env = args.option('password-env');
    final file = args.option('password-file');
    final fromStdin = args.flags.contains('password-stdin');
    final none = args.flags.contains('no-password');
    if ([env != null, file != null, fromStdin, none].where((b) => b).length > 1) {
      throw _usageError('Choose one way to give the password');
    }
    if (none) return Uint8List(0);
    if (env != null) {
      final value = Platform.environment[env];
      if (value == null) throw ApiError(ResultCode.invalidArgs, 'Environment variable $env is not set');
      return utf8.encode(value);
    }
    if (file != null) return _firstLine(File(file).openRead());
    if (fromStdin) return _firstLine(stdin);

    if (!stdin.hasTerminal) {
      throw _usageError('No terminal to ask on: use --password-stdin, --password-env or --password-file');
    }
    stderr.write('Password for $label: ');
    stdin.echoMode = false;
    // Ctrl-C at the prompt must not leave the terminal mute.
    final interrupt = ProcessSignal.sigint.watch().listen((_) {
      stdin.echoMode = true;
      stderr.writeln();
      exit(130);
    });
    try {
      return await _firstLine(stdin);
    } finally {
      stdin.echoMode = true;
      stderr.writeln();
      await interrupt.cancel();
    }
  }

  Future<Uint8List> _firstLine(Stream<List<int>> input) async {
    final collected = BytesBuilder();
    await for (final chunk in input) {
      final newline = chunk.indexOf(10);
      if (newline < 0) {
        collected.add(chunk);
        if (collected.length > 1 << 16) throw ApiError(ResultCode.invalidArgs, 'The password is too long');
        continue;
      }
      collected.add(chunk.sublist(0, newline));
      break;
    }
    final line = collected.takeBytes();
    return line.isNotEmpty && line.last == 13 ? line.sublist(0, line.length - 1) : line;
  }

  Future<int> _status() async {
    final client = await AgentClient.connect(endpoint);
    final reply = client == null
        ? <String, Object?>{'result_code': ResultCode.ok.wire, 'vaults': const <Object>[]}
        : await client.request(Commands.status);
    await client?.close();
    return _finish(reply, (reply) {
      final vaults = (reply['vaults'] as List<Object?>).cast<Map<String, Object?>>();
      if (vaults.isEmpty) return stdout.writeln('No vaults unlocked.');
      final rows = [
        ['NAME', 'FORMAT', 'MODE', 'AUTO-LOCK', 'PATH'],
        for (final v in vaults)
          [
            _printable('${v['name']}'),
            '${v['format']}',
            v['read_only'] == true ? 'read-only' : 'read-write',
            v['busy'] == true
                ? 'busy'
                : v['auto_lock_seconds'] == 0
                    ? 'never'
                    : 'in ${_span((v['auto_lock_seconds'] as int) - (v['idle_seconds'] as int))}',
            _printable('${v['path']}'),
          ],
      ];
      final widths = [
        for (var c = 0; c < 4; c++) rows.map((r) => r[c].length).reduce((a, b) => a > b ? a : b),
      ];
      for (final row in rows) {
        stdout.writeln([for (var c = 0; c < 4; c++) row[c].padRight(widths[c]), row[4]].join('  '));
      }
    });
  }

  Future<int> _lock(_Arguments args) async {
    final all = args.flags.contains('all');
    final force = args.flags.contains('force');
    final client = await AgentClient.connect(endpoint);
    if (client == null) {
      if (!all) throw ApiError(ResultCode.notMounted, 'No vaults are unlocked');
      return _finish({'result_code': ResultCode.ok.wire, 'result_message': 'No vaults are unlocked'});
    }
    try {
      return _finish(await client.request(Commands.lock, {
        'all': all,
        'force': force,
        if (!all) ..._vaultArgs(args.positional.single),
      }));
    } finally {
      await client.close();
    }
  }

  void _printListing(Map<String, Object?> reply) {
    for (final raw in (reply['entries'] as List<Object?>).cast<Map<String, Object?>>()) {
      final folder = raw['type'] == 'dir';
      final seconds = raw['modified'] as int;
      final date = seconds <= 0
          ? ''
          : DateTime.fromMillisecondsSinceEpoch(seconds * 1000).toString().substring(0, 16);
      stdout.writeln('${(folder ? '-' : '${raw['size']}').padLeft(12)}  ${date.padRight(16)}  '
          '${_printable('${raw['name']}')}${folder ? '/' : ''}');
    }
    if (reply['truncated'] == true) stderr.writeln('$_program: a folder has too many entries; some are not listed');
  }

  void _printTransfer(Map<String, Object?> reply) {
    for (final note in (reply['notes'] as List<Object?>? ?? const [])) {
      stderr.writeln('note: ${_printable('$note')}');
    }
    for (final failure in (reply['failures'] as List<Object?>? ?? const []).cast<Map<String, Object?>>()) {
      stderr.writeln('failed: ${_printable('${failure['path']}')}: ${failure['reason']}');
    }
    stdout.writeln(reply['result_message']);
  }

  Future<int> _cat(String vault, String path) async {
    final client = await _running();
    try {
      final reply = await client.readFileRaw({..._vaultArgs(vault), 'path': path}, (chunk) async {
        stdout.add(chunk);
        await stdout.flush();
      });
      if (reply['result_code'] != ResultCode.ok.wire) return _finish(reply);
      return 0;
    } on StdoutException {
      return ResultCode.error.exitCode; // the reader went away (`| head`)
    } finally {
      await client.close();
    }
  }

  Future<int> _agent(String action) async {
    switch (action) {
      case 'run':
        await runAgent();
        return 0;
      case 'status' || 'stop':
        final client = await AgentClient.connect(endpoint);
        if (client == null) {
          return _finish({'result_code': ResultCode.ok.wire, 'result_message': 'The agent is not running'});
        }
        try {
          if (action == 'stop') return _finish(await client.request(Commands.shutdown));
          final reply = await client.request(Commands.status);
          return _finish(reply, (r) => stdout.writeln('The agent is running (pid ${r['agent_pid']}), '
              '${r['result_message']}'));
        } finally {
          await client.close();
        }
      default:
        throw _usageError('agent takes run, status or stop');
    }
  }
}
