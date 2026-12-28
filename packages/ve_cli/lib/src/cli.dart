/// The command line: parsing, passwords, aliases, and printing.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'agent.dart';
import 'algorithms.dart';
import 'aliases.dart';
import 'client.dart';
import 'completions.dart';
import 'local_tools.dart';
import 'paths.dart';
import 'protocol.dart';
import 'secrets.dart';
import 'transport.dart';

const _program = 'vaultexplorer-cli';

const _usage = '''
Usage: $_program [--json] <command> [arguments]

Vaults
  unlock <container|folder|device>
      --name NAME             Name to refer to it by (default: file/folder name)
      --read-only, -r         Refuse every change
      --device                Open a raw block device/partition (e.g. \\\\.\\PhysicalDrive1, /dev/sdX)
      --partition-offset N    Byte offset hint for --device
      --pim N                 VeraCrypt PIM
      --cipher NAME           Cipher hint (aes, serpent, twofish, ..., auto)
      --hash NAME             Hash hint (sha512, sha256, whirlpool, streebog, blake2s-256, argon2id)
      --keyfile FILE          Keyfile; repeat for several
      --protect-hidden        Protect a VeraCrypt hidden volume (asks for hidden password)
      --hidden-pim N          PIM for the protected hidden volume
      --hidden-cipher NAME    Cipher hint for the protected hidden volume
      --hidden-hash NAME      Hash hint for the protected hidden volume
      --hidden-keyfile FILE   Keyfile for the protected hidden volume; repeat for several
      --hidden-password-stdin | --hidden-password-env NAME | --hidden-password-file FILE
      --auto-lock TIME        Lock after idle time: 90s, 15m, 2h, never (default 15m)
      --password-stdin | --password-env NAME | --password-file FILE | --no-password
  lock <vault> | --all        Lock; refuses busy mounts / waits for ops unless --force
  status                      List unlocked vaults and active OS mounts
  info <vault>                Show vault format, cipher/hash and free space

OS mounts (Linux: FUSE 3, Windows: WinFsp)
  mount <vault> [mountpoint|X:]
      --subpath PATH          Mount only a folder inside the vault
      --read-only, -r         Mount read-only
      --label NAME            Volume/folder label
  unmount <mountpoint|vault> | --all [--force]
  mounts                      List active OS mounts

Files (<vault> is a name, alias or path; vault paths use "/")
  ls <vault> [path] [-R]      List files, folders and symlinks
  stat <vault> <path>         Show metadata for one vault entry
  cat <vault> <path>          Stream a vault file to standard output
  put <vault> <path> [--skip-existing]
                              Stream standard input into a vault file
  cp <vault> <from> <to> [--force] [--skip-existing]
  mkdir <vault> <path> [-p]
  rm <vault> <path> [-r]
  mv <vault> <from> <to>
  ln <vault> <target> <link>  Create a symbolic link inside the vault
  readlink <vault> <path>     Show a symbolic link's target
  touch <vault> <path> [--time EPOCH|ISO8601]
  import <vault> <host file or folder>... <vault destination>
      --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
      --verify                Read each copy back and verify SHA-256
      --dry-run               Show what would happen without changing the vault
      --delete-source         Wipe each source after verifying its copy in the vault
  export <vault> <vault path> <host destination>
      --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
      --verify                Verify SHA-256 of each exported file
      --dry-run               Show what would happen without writing to the host

Aliases & devices
  alias                       List saved aliases
  alias <name> <path>         Save a short name for a vault path
  alias --remove <name>       Remove a saved alias
  devices                     List raw block devices and partitions

Creation & maintenance (offline unless noted)
  create <path> --format veracrypt|luks1|luks2|gocryptfs|cryptomator|cryfs
      --size SIZE             Container size (e.g. 64M, 1GiB; required for containers)
      --fs fat|exfat|ntfs|ext2|ext3|ext4  (default fat)
      --pim N  --cipher NAME  --hash NAME  --keyfile FILE  --quick
      --hidden-size SIZE  --hidden-fs FS  --hidden-pim N  --hidden-cipher NAME  --hidden-hash NAME
      --hidden-keyfile FILE  --hidden-password-stdin | --hidden-password-env NAME | --hidden-password-file FILE
      --gocryptfs-cipher aes-256-gcm|xchacha20-poly1305|aes-siv
      --plaintext-names  --deterministic-names  --long-name-max N
      --block-size N  --cryfs-cipher NAME
      --password-stdin | --password-env NAME | --password-file FILE | --no-password
  passwd <path>               Change password, PIM or keyfiles
      --old-pim N  --new-pim N  --cipher NAME  --hash NAME
      --old-keyfile FILE  --new-keyfile FILE
      --old-password-stdin | --old-password-env NAME | --old-password-file FILE | --no-old-password
      --new-password-stdin | --new-password-env NAME | --new-password-file FILE | --no-new-password
  check <path|vault> [--mounted] [--password-stdin|--password-env NAME|--password-file FILE]
  repair <path|vault> [--mounted] [--pim N] [--cipher NAME] [--hash NAME]
      [--password-stdin|--password-env NAME|--password-file FILE]
  header backup <container> <output>
  header restore <container> <backup> [--format veracrypt|luks1|luks2] [--pim N]
      [--cipher NAME] [--hash NAME] [--keyfile FILE]
      [--password-stdin|--password-env NAME|--password-file FILE]
  expand <container> --size SIZE [--pim N] [--cipher NAME] [--hash NAME] [--keyfile FILE]
      [--init-free-space] [--no-grow-fs]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  grow-fs <container> [--pim N] [--cipher NAME] [--hash NAME] [--keyfile FILE]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  hidden analyze <container> [--pim N] [--cipher NAME] [--hash NAME] [--keyfile FILE]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  hidden add <container> --size SIZE [--fs fat|exfat|ntfs] [--pim N] [--cipher NAME] [--hash NAME]
      [--keyfile FILE] [--hidden-pim N] [--hidden-cipher NAME] [--hidden-hash NAME] [--hidden-keyfile FILE]
      [--full-format]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
      [--hidden-password-stdin|--hidden-password-env NAME|--hidden-password-file FILE]
  migrate-cryptomator <folder> [--password-stdin|--password-env NAME|--password-file FILE]

Host & vault tools
  crypt encrypt|decrypt <src> <dest> [--cipher NAME] [--keyfile FILE]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  archive list <archive> [--vault V] [--passphrase-stdin|--passphrase-env NAME]
  archive extract <archive> <dest-dir> [--vault V] [--to-vault] [--subpath PATH]
      [--passphrase-stdin|--passphrase-env NAME]
  archive create <dest> <src>... [--vault V] [--to-vault] [--format FMT] [--level N]
      [--split-size SIZE] [--encrypt-names] [--passphrase-stdin|--passphrase-env NAME]
  split <file> <dest-dir> --chunk-size SIZE
  join <first-part> <output>
  composite profile <carrier>... [--margin PCT]
  composite create <carrier>... [--size SIZE] [--margin PCT] [--fs FS] [--pim N]
      [--cipher NAME] [--hash NAME] [--keyfile FILE] [--full-format]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  composite unlock <carrier>... [--name NAME] [--read-only] [--pim N] [--cipher NAME] [--hash NAME]
      [--keyfile FILE] [--auto-lock TIME]
      [--password-stdin|--password-env NAME|--password-file FILE|--no-password]
  wipe <file>...              Zero-fill and delete host files

Agent & shell
  agent status | stop | run
  completions bash | zsh | fish | powershell

Exit status: 0 OK, 1 error, 2 invalid arguments, 3 wrong password, 4 not unlocked, 5 forbidden/read-only,
6 partial failure, 7 busy (open in another process or mount).
''';

/// Which options each command takes.
const _commands = <String, ({Set<String> flags, Set<String> options})>{
  'unlock': (
    flags: {'read-only', 'device', 'protect-hidden', 'password-stdin', 'no-password', 'hidden-password-stdin'},
    options: {
      'name',
      'partition-offset',
      'pim',
      'cipher',
      'hash',
      'keyfile',
      'hidden-pim',
      'hidden-cipher',
      'hidden-hash',
      'hidden-keyfile',
      'password-env',
      'password-file',
      'hidden-password-env',
      'hidden-password-file',
      'auto-lock',
    },
  ),
  'lock': (flags: {'all', 'force'}, options: {}),
  'status': (flags: {}, options: {}),
  'info': (flags: {}, options: {}),
  'mount': (flags: {'read-only'}, options: {'subpath', 'label'}),
  'unmount': (flags: {'all', 'force'}, options: {}),
  'mounts': (flags: {}, options: {}),
  'ls': (flags: {'recursive'}, options: {}),
  'stat': (flags: {}, options: {}),
  'cat': (flags: {}, options: {}),
  'put': (flags: {'skip-existing'}, options: {}),
  'cp': (flags: {'force', 'skip-existing'}, options: {}),
  'mkdir': (flags: {'parents'}, options: {}),
  'rm': (flags: {'recursive'}, options: {}),
  'mv': (flags: {}, options: {}),
  'ln': (flags: {}, options: {}),
  'readlink': (flags: {}, options: {}),
  'touch': (flags: {}, options: {'time'}),
  'import': (
    flags: {'no-recursive', 'skip-existing', 'delete-source', 'verify', 'dry-run'},
    options: {'pattern', 'exclude'},
  ),
  'export': (
    flags: {'no-recursive', 'skip-existing', 'verify', 'dry-run'},
    options: {'pattern', 'exclude'},
  ),
  'alias': (flags: {}, options: {'remove'}),
  'devices': (flags: {}, options: {}),
  'create': (
    flags: {
      'quick',
      'plaintext-names',
      'deterministic-names',
      'password-stdin',
      'no-password',
      'hidden-password-stdin',
    },
    options: {
      'format',
      'size',
      'fs',
      'pim',
      'cipher',
      'hash',
      'keyfile',
      'hidden-size',
      'hidden-fs',
      'hidden-pim',
      'hidden-cipher',
      'hidden-hash',
      'hidden-keyfile',
      'gocryptfs-cipher',
      'long-name-max',
      'block-size',
      'cryfs-cipher',
      'password-env',
      'password-file',
      'hidden-password-env',
      'hidden-password-file',
    },
  ),
  'passwd': (
    flags: {'old-password-stdin', 'new-password-stdin', 'no-old-password', 'no-new-password'},
    options: {
      'old-pim',
      'new-pim',
      'cipher',
      'hash',
      'old-keyfile',
      'new-keyfile',
      'old-password-env',
      'old-password-file',
      'new-password-env',
      'new-password-file',
    },
  ),
  'check': (flags: {'mounted', 'password-stdin'}, options: {'password-env', 'password-file'}),
  'repair': (
    flags: {'mounted', 'password-stdin'},
    options: {'pim', 'cipher', 'hash', 'password-env', 'password-file'},
  ),
  'header': (
    flags: {'password-stdin'},
    options: {'format', 'pim', 'cipher', 'hash', 'keyfile', 'password-env', 'password-file'},
  ),
  'expand': (
    flags: {'init-free-space', 'no-grow-fs', 'password-stdin', 'no-password'},
    options: {'size', 'pim', 'cipher', 'hash', 'keyfile', 'password-env', 'password-file'},
  ),
  'grow-fs': (
    flags: {'password-stdin', 'no-password'},
    options: {'pim', 'cipher', 'hash', 'keyfile', 'password-env', 'password-file'},
  ),
  'hidden': (
    flags: {'full-format', 'password-stdin', 'no-password', 'hidden-password-stdin'},
    options: {
      'size',
      'fs',
      'pim',
      'cipher',
      'hash',
      'keyfile',
      'hidden-pim',
      'hidden-cipher',
      'hidden-hash',
      'hidden-keyfile',
      'password-env',
      'password-file',
      'hidden-password-env',
      'hidden-password-file',
    },
  ),
  'migrate-cryptomator': (flags: {'password-stdin'}, options: {'password-env', 'password-file'}),
  'crypt': (
    flags: {'password-stdin', 'no-password'},
    options: {'cipher', 'keyfile', 'password-env', 'password-file'},
  ),
  'archive': (
    flags: {'to-vault', 'encrypt-names', 'passphrase-stdin'},
    options: {'vault', 'subpath', 'format', 'level', 'split-size', 'passphrase-env'},
  ),
  'split': (flags: {}, options: {'chunk-size'}),
  'join': (flags: {}, options: {}),
  'composite': (
    flags: {'read-only', 'full-format', 'password-stdin', 'no-password'},
    options: {'size', 'margin', 'fs', 'name', 'pim', 'cipher', 'hash', 'keyfile', 'auto-lock', 'password-env', 'password-file'},
  ),
  'wipe': (flags: {}, options: {}),
  'agent': (flags: {}, options: {}),
  'completions': (flags: {}, options: {}),
};

const _short = {
  'unlock': {'-r': 'read-only'},
  'mount': {'-r': 'read-only'},
  'ls': {'-R': 'recursive', '-r': 'recursive'},
  'mkdir': {'-p': 'parents'},
  'rm': {'-r': 'recursive', '-R': 'recursive'},
  'cp': {'-f': 'force'},
};

class _Arguments {
  final positional = <String>[];
  final flags = <String>{};
  final options = <String, List<String>>{};

  String? option(String name) => options[name]?.last;
  List<String> optionAll(String name) => options[name] ?? const [];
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
    stderr.writeln('$_program: ${error.message}');
    return ResultCode.error.exitCode;
  }
}

class _Cli {
  _Cli({required this.json});

  final bool json;
  late final Endpoint endpoint = Endpoint(runtimeDir());
  late final AliasStore aliases = AliasStore();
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
      case 'completions':
        expect(1, 1);
        stdout.write(generateCompletions(args.positional.single));
        return 0;
      case 'alias':
        return _alias(args);
      case 'devices':
        expect(0, 0);
        return _finish(listDevicesLocal(), _printDevices);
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
      case 'mount':
        expect(1, 2);
        return _mount(args);
      case 'unmount':
        final all = args.flags.contains('all');
        expect(all ? 0 : 1, all ? 0 : 1);
        return _unmount(args);
      case 'mounts':
        expect(0, 0);
        return _mounts();
      case 'create':
        expect(1, 1);
        return _create(args);
      case 'passwd':
        expect(1, 1);
        return _passwd(args);
      case 'check':
        expect(1, 1);
        return _checkOrRepair(args, repair: false);
      case 'repair':
        expect(1, 1);
        return _checkOrRepair(args, repair: true);
      case 'header':
        return _header(args);
      case 'expand':
        expect(1, 1);
        return _expand(args, growOnly: false);
      case 'grow-fs':
        expect(1, 1);
        return _expand(args, growOnly: true);
      case 'hidden':
        return _hidden(args);
      case 'migrate-cryptomator':
        expect(1, 1);
        return _migrateCryptomator(args);
      case 'crypt':
        expect(3, 3);
        return _crypt(args);
      case 'archive':
        return _archive(args);
      case 'split':
        expect(2, 2);
        return _split(args);
      case 'join':
        expect(2, 2);
        return _finish(joinLocal(args.positional[0], args.positional[1]));
      case 'composite':
        return _composite(args);
      case 'wipe':
        expect(1);
        return _finish(wipeHostFiles(args.positional), _printTransfer);
    }

    final paths = args.positional;
    switch (command) {
      case 'info':
        expect(1, 1);
        return _vaultCommand(Commands.vaultInfo, paths.first, const {}, _printInfo);
      case 'ls':
        expect(1, 2);
        return _vaultCommand(Commands.listDir, paths.first, {
          'path': paths.length > 1 ? paths[1] : '',
          'recursive': args.flags.contains('recursive'),
        }, _printListing);
      case 'stat':
        expect(2, 2);
        return _vaultCommand(Commands.stat, paths[0], {'path': paths[1]}, _printStat);
      case 'cat':
        expect(2, 2);
        return _cat(paths[0], paths[1]);
      case 'put':
        expect(2, 2);
        return _put(paths[0], paths[1], skipExisting: args.flags.contains('skip-existing'));
      case 'cp':
        expect(3, 3);
        return _vaultCommand(Commands.copy, paths[0], {
          'from': paths[1],
          'to': paths[2],
          'overwrite': args.flags.contains('force'),
          'skip_existing': args.flags.contains('skip-existing'),
        });
      case 'mkdir':
        expect(2, 2);
        return _vaultCommand(Commands.makeDir, paths[0], {'path': paths[1], 'parents': args.flags.contains('parents')});
      case 'rm':
        expect(2, 2);
        return _vaultCommand(Commands.delete, paths[0], {'path': paths[1], 'recursive': args.flags.contains('recursive')});
      case 'mv':
        expect(3, 3);
        return _vaultCommand(Commands.rename, paths[0], {'from': paths[1], 'to': paths[2]});
      case 'ln':
        expect(3, 3);
        return _vaultCommand(Commands.createSymlink, paths[0], {'target': paths[1], 'path': paths[2]});
      case 'readlink':
        expect(2, 2);
        return _vaultCommand(Commands.readSymlink, paths[0], {'path': paths[1]}, (r) => stdout.writeln(r['target']));
      case 'touch':
        expect(2, 2);
        final rawTime = args.option('time');
        return _vaultCommand(Commands.setMtime, paths[0], {
          'path': paths[1],
          if (rawTime != null) 'time': parseEpochSeconds(rawTime),
        });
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
        'verify': args.flags.contains('verify'),
        'dry_run': args.flags.contains('dry-run'),
      };

  int? _intOption(_Arguments args, String name) {
    final raw = args.option(name);
    if (raw == null) return null;
    final value = int.tryParse(raw);
    if (value == null || value < 0) throw _usageError('--$name must be a non-negative integer');
    return value;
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

  String _resolveVaultTarget(String raw) => aliases.resolve(raw);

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

  Map<String, Object?> _vaultArgs(String vault) {
    final resolved = _resolveVaultTarget(vault);
    return {'vault': vault, 'container_path': canonicalPath(resolved)};
  }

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

  // ── vault lifecycle ──

  Future<int> _unlock(_Arguments args) async {
    final isDevice = args.flags.contains('device');
    final rawTarget = args.positional.single;
    final resolved = isDevice ? rawTarget : _resolveVaultTarget(rawTarget);
    final path = isDevice ? resolved : canonicalPath(resolved);
    if (!isDevice && FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound) {
      throw ApiError(ResultCode.invalidArgs, 'No such file or folder: $rawTarget');
    }
    final request = <String, Object?>{
      'path': path,
      'device': isDevice,
      if (_intOption(args, 'partition-offset') case final int off) 'partition_offset_hint': off,
      'name': ?args.option('name'),
      'read_only': args.flags.contains('read-only'),
      'pim': _intOption(args, 'pim') ?? 0,
      'cipher_id': parseCipherId(args.option('cipher')),
      'hash_id': parseHashId(args.option('hash')),
      'keyfiles': [for (final file in args.optionAll('keyfile')) _hostPath(file)],
      'auto_lock': _duration(args.option('auto-lock')),
    };
    final password = await readPassword(
      label: 'Password for ${isDevice ? path : p.basename(path)}',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
    );
    Uint8List? hiddenPassword;
    if (args.flags.contains('protect-hidden') ||
        args.flags.contains('hidden-password-stdin') ||
        args.option('hidden-password-env') != null ||
        args.option('hidden-password-file') != null) {
      hiddenPassword = await readPassword(
        label: 'Hidden volume password',
        envName: args.option('hidden-password-env'),
        filePath: args.option('hidden-password-file'),
        fromStdin: args.flags.contains('hidden-password-stdin'),
      );
      request['hidden_password'] = base64Encode(hiddenPassword);
      request['hidden_pim'] = _intOption(args, 'hidden-pim') ?? 0;
      request['hidden_cipher_id'] = parseCipherId(args.option('hidden-cipher'));
      request['hidden_hash_id'] = parseHashId(args.option('hidden-hash'));
      request['hidden_keyfiles'] = [for (final file in args.optionAll('hidden-keyfile')) _hostPath(file)];
    }
    final client = await AgentClient.connectOrStart(endpoint);
    try {
      request['password'] = base64Encode(password);
      return _finish(await client.request(Commands.unlock, request), _printUnlock);
    } finally {
      wipeBytes(password);
      if (hiddenPassword != null) wipeBytes(hiddenPassword);
      await client.close();
    }
  }

  void _printUnlock(Map<String, Object?> reply) {
    final seconds = reply['auto_lock_seconds'] as int? ?? 0;
    final notes = [
      reply['format'],
      if (reply['read_only'] == true) 'read-only',
      if (seconds > 0) 'locks after ${_span(seconds)} idle',
    ];
    stdout.writeln('${reply['result_message']} (${notes.join(', ')})');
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
        ['NAME', 'FORMAT', 'MODE', 'AUTO-LOCK', 'MOUNTS', 'PATH'],
        for (final v in vaults)
          [
            _printable('${v['name']}'),
            '${v['format']}',
            v['read_only'] == true ? 'read-only' : 'read-write',
            _autoLockText(v),
            ((v['mounts'] as List<Object?>? ?? const [])
                .cast<Map<String, Object?>>()
                .map((m) => '${m['mount_point']}')
                .join(',')),
            _printable('${v['path']}'),
          ],
      ];
      final widths = [
        for (var c = 0; c < 5; c++) rows.map((r) => r[c].length).reduce((a, b) => a > b ? a : b),
      ];
      for (final row in rows) {
        stdout.writeln([for (var c = 0; c < 5; c++) row[c].padRight(widths[c]), row[5]].join('  '));
      }
    });
  }

  String _autoLockText(Map<String, Object?> v) {
    final mounts = v['mounts'] as List<Object?>? ?? const [];
    if (mounts.isNotEmpty) return 'pinned';
    if (v['busy'] == true) return 'busy';
    if (v['auto_lock_seconds'] == 0) return 'never';
    return 'in ${_span((v['auto_lock_seconds'] as int) - (v['idle_seconds'] as int))}';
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

  // ── OS mounts ──

  Future<int> _mount(_Arguments args) async {
    final vault = args.positional[0];
    final mountPoint = args.positional.length > 1 ? args.positional[1] : null;
    final client = await _running();
    try {
      return _finish(await client.request(Commands.mount, {
        ..._vaultArgs(vault),
        if (mountPoint != null) 'mount_point': mountPoint,
        if (args.option('subpath') case final String s) 'subpath': s,
        if (args.option('label') case final String l) 'label': l,
        'read_only': args.flags.contains('read-only'),
      }));
    } finally {
      await client.close();
    }
  }

  Future<int> _unmount(_Arguments args) async {
    final all = args.flags.contains('all');
    final force = args.flags.contains('force');
    final client = await AgentClient.connect(endpoint);
    if (client == null) {
      if (!all) throw ApiError(ResultCode.notMounted, 'No active mounts');
      return _finish({'result_code': ResultCode.ok.wire, 'result_message': 'No active mounts'});
    }
    try {
      final raw = all ? '' : _resolveVaultTarget(args.positional.single);
      return _finish(await client.request(Commands.unmount, {
        'all': all,
        'force': force,
        if (!all) 'target': raw,
      }));
    } finally {
      await client.close();
    }
  }

  Future<int> _mounts() async {
    final client = await AgentClient.connect(endpoint);
    final reply = client == null
        ? <String, Object?>{'result_code': ResultCode.ok.wire, 'result_message': '0 active mount(s)', 'mounts': const <Object>[]}
        : await client.request(Commands.listMounts);
    await client?.close();
    return _finish(reply, (reply) {
      final mounts = (reply['mounts'] as List<Object?>).cast<Map<String, Object?>>();
      if (mounts.isEmpty) return stdout.writeln('No active mounts.');
      for (final m in mounts) {
        final sub = (m['subpath'] as String? ?? '').isEmpty ? '/' : '/${m['subpath']}';
        final ro = m['read_only'] == true ? ' (read-only)' : '';
        stdout.writeln('${_printable('${m['mount_point']}')}  <-  ${_printable('${m['vault']}')}:$sub$ro');
      }
    });
  }

  // ── aliases ──

  int _alias(_Arguments args) {
    final remove = args.option('remove');
    if (remove != null) {
      if (args.positional.isNotEmpty) throw _usageError('alias --remove takes no extra arguments');
      final removed = aliases.remove(remove);
      return _finish({
        'result_code': (removed ? ResultCode.ok : ResultCode.error).wire,
        'result_message': removed ? 'Removed alias "$remove"' : 'No such alias: "$remove"',
      });
    }
    if (args.positional.isEmpty) {
      final all = aliases.load();
      return _finish({
        'result_code': ResultCode.ok.wire,
        'result_message': '${all.length} alias(es)',
        'aliases': all,
      }, (_) {
        if (all.isEmpty) return stdout.writeln('No aliases saved.');
        final keys = all.keys.toList()..sort();
        for (final k in keys) {
          stdout.writeln('$k\t${_printable(all[k]!)}');
        }
      });
    }
    if (args.positional.length != 2) throw _usageError('Use: alias <name> <path>');
    final [name, target] = args.positional;
    aliases.set(name, target);
    return _finish({'result_code': ResultCode.ok.wire, 'result_message': 'Saved alias "$name"'});
  }

  // ── offline / maintenance commands ──

  Future<int> _create(_Arguments args) async {
    final path = args.positional.single;
    final format = args.option('format') ?? 'veracrypt';
    final password = await readPassword(
      label: 'Password for new vault',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
      confirm: true,
    );
    Uint8List? hiddenPassword;
    final hiddenSize = args.option('hidden-size') != null ? parseSizeBytes(args.option('hidden-size')!, option: 'hidden-size') : 0;
    if (hiddenSize > 0 ||
        args.flags.contains('hidden-password-stdin') ||
        args.option('hidden-password-env') != null ||
        args.option('hidden-password-file') != null) {
      if (hiddenSize <= 0) throw _usageError('--hidden-size is required for hidden volumes');
      hiddenPassword = await readPassword(
        label: 'Hidden volume password',
        envName: args.option('hidden-password-env'),
        filePath: args.option('hidden-password-file'),
        fromStdin: args.flags.contains('hidden-password-stdin'),
        confirm: true,
      );
    }
    final size = args.option('size') != null ? parseSizeBytes(args.option('size')!) : 0;
    final reply = createVaultLocal(
      path: path,
      format: format,
      password: password,
      pim: _intOption(args, 'pim') ?? 0,
      sizeBytes: size,
      fileSystem: args.option('fs') ?? 'fat',
      cipherId: parseCipherId(args.option('cipher')),
      hashId: parseHashId(args.option('hash')),
      keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
      quick: args.flags.contains('quick'),
      hiddenPassword: hiddenPassword,
      hiddenFileSystem: args.option('hidden-fs') ?? 'fat',
      hiddenSizeBytes: hiddenSize,
      hiddenPim: _intOption(args, 'hidden-pim') ?? 0,
      hiddenCipherId: parseCipherId(args.option('hidden-cipher')),
      hiddenHashId: parseHashId(args.option('hidden-hash')),
      hiddenKeyfiles: [for (final f in args.optionAll('hidden-keyfile')) _hostPath(f)],
      gocryptfsCipher: args.option('gocryptfs-cipher'),
      plaintextNames: args.flags.contains('plaintext-names'),
      deterministicNames: args.flags.contains('deterministic-names'),
      longNameMax: _intOption(args, 'long-name-max') ?? 0,
      blockSize: _intOption(args, 'block-size') ?? 0,
      cryfsCipher: args.option('cryfs-cipher'),
    );
    return _finish(reply);
  }

  Future<int> _passwd(_Arguments args) async {
    final path = _resolveVaultTarget(args.positional.single);
    final oldPw = await readPassword(
      label: 'Current password',
      envName: args.option('old-password-env'),
      filePath: args.option('old-password-file'),
      fromStdin: args.flags.contains('old-password-stdin'),
      none: args.flags.contains('no-old-password'),
    );
    final newPw = await readPassword(
      label: 'New password',
      envName: args.option('new-password-env'),
      filePath: args.option('new-password-file'),
      fromStdin: args.flags.contains('new-password-stdin'),
      none: args.flags.contains('no-new-password'),
      confirm: true,
    );
    return _finish(changePasswordLocal(
      path: path,
      oldPassword: oldPw,
      newPassword: newPw,
      oldPim: _intOption(args, 'old-pim') ?? 0,
      newPim: _intOption(args, 'new-pim') ?? 0,
      cipherId: parseCipherId(args.option('cipher')),
      hashId: parseHashId(args.option('hash')),
      oldKeyfiles: [for (final f in args.optionAll('old-keyfile')) _hostPath(f)],
      newKeyfiles: [for (final f in args.optionAll('new-keyfile')) _hostPath(f)],
    ));
  }

  Future<int> _checkOrRepair(_Arguments args, {required bool repair}) async {
    final target = args.positional.single;
    if (args.flags.contains('mounted')) {
      return _vaultCommand(Commands.checkMounted, target, {'repair': repair});
    }
    Uint8List? password;
    final wantsPw = args.flags.contains('password-stdin') ||
        args.option('password-env') != null ||
        args.option('password-file') != null;
    if (wantsPw || (repair && FileSystemEntity.typeSync(canonicalPath(_resolveVaultTarget(target))) == FileSystemEntityType.file)) {
      password = await readPassword(
        label: 'Password',
        envName: args.option('password-env'),
        filePath: args.option('password-file'),
        fromStdin: args.flags.contains('password-stdin'),
      );
    }
    return _finish(checkOrRepairLocal(
      path: _resolveVaultTarget(target),
      repair: repair,
      password: password,
      pim: _intOption(args, 'pim') ?? 0,
      cipherId: parseCipherId(args.option('cipher')),
      hashId: parseHashId(args.option('hash')),
    ));
  }

  Future<int> _header(_Arguments args) async {
    if (args.positional.length != 3) throw _usageError('Use: header backup <container> <out> | header restore <container> <backup>');
    final [action, container, file] = args.positional;
    if (action == 'backup') {
      return _finish(headerBackupLocal(path: _resolveVaultTarget(container), outputPath: file));
    }
    if (action == 'restore') {
      Uint8List? password;
      if (args.flags.contains('password-stdin') ||
          args.option('password-env') != null ||
          args.option('password-file') != null) {
        password = await readPassword(
          label: 'Container password',
          envName: args.option('password-env'),
          filePath: args.option('password-file'),
          fromStdin: args.flags.contains('password-stdin'),
        );
      }
      return _finish(headerRestoreLocal(
        path: _resolveVaultTarget(container),
        backupPath: file,
        formatOverride: args.option('format'),
        password: password,
        pim: _intOption(args, 'pim') ?? 0,
        cipherId: parseCipherId(args.option('cipher')),
        hashId: parseHashId(args.option('hash')),
        keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
      ));
    }
    throw _usageError('header takes backup or restore');
  }

  Future<int> _expand(_Arguments args, {required bool growOnly}) async {
    final path = _resolveVaultTarget(args.positional.single);
    final password = await readPassword(
      label: 'Password',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
    );
    final newSize = growOnly ? 0 : parseSizeBytes(args.option('size') ?? (throw _usageError('--size is required')));
    return _finish(expandLocal(
      path: path,
      password: password,
      growOnly: growOnly,
      newSizeBytes: newSize,
      pim: _intOption(args, 'pim') ?? 0,
      cipherId: parseCipherId(args.option('cipher')),
      hashId: parseHashId(args.option('hash')),
      keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
      initFreeSpace: args.flags.contains('init-free-space'),
      growFileSystem: !args.flags.contains('no-grow-fs'),
    ));
  }

  Future<int> _hidden(_Arguments args) async {
    if (args.positional.length != 2) throw _usageError('Use: hidden analyze <container> | hidden add <container> --size SIZE');
    final [action, container] = args.positional;
    final path = _resolveVaultTarget(container);
    final password = await readPassword(
      label: 'Outer volume password',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
    );
    if (action == 'analyze') {
      return _finish(hiddenAnalyzeLocal(
        path: path,
        password: password,
        pim: _intOption(args, 'pim') ?? 0,
        cipherId: parseCipherId(args.option('cipher')),
        hashId: parseHashId(args.option('hash')),
        keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
      ));
    }
    if (action == 'add') {
      final size = parseSizeBytes(args.option('size') ?? (throw _usageError('--size is required for hidden add')));
      final hiddenPw = await readPassword(
        label: 'Hidden volume password',
        envName: args.option('hidden-password-env'),
        filePath: args.option('hidden-password-file'),
        fromStdin: args.flags.contains('hidden-password-stdin'),
        confirm: true,
      );
      final hCipher = args.option('hidden-cipher');
      final hHash = args.option('hidden-hash');
      return _finish(hiddenAddLocal(
        path: path,
        outerPassword: password,
        hiddenPassword: hiddenPw,
        hiddenSizeBytes: size,
        hiddenFileSystem: args.option('fs') ?? 'fat',
        outerPim: _intOption(args, 'pim') ?? 0,
        outerCipherId: parseCipherId(args.option('cipher')),
        outerHashId: parseHashId(args.option('hash')),
        outerKeyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
        hiddenPim: _intOption(args, 'hidden-pim') ?? 0,
        hiddenCipherId: hCipher == null ? 0 : parseCipherId(hCipher, allowAuto: false),
        hiddenHashId: hHash == null ? 0 : parseHashId(hHash, allowAuto: false),
        hiddenKeyfiles: [for (final f in args.optionAll('hidden-keyfile')) _hostPath(f)],
        quickFormat: !args.flags.contains('full-format'),
      ));
    }
    throw _usageError('hidden takes analyze or add');
  }

  Future<int> _migrateCryptomator(_Arguments args) async {
    final password = await readPassword(
      label: 'Cryptomator vault password',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
    );
    return _finish(migrateCryptomatorLocal(_resolveVaultTarget(args.positional.single), password));
  }

  Future<int> _crypt(_Arguments args) async {
    final [action, src, dest] = args.positional;
    if (action != 'encrypt' && action != 'decrypt') throw _usageError('crypt takes encrypt or decrypt');
    final password = await readPassword(
      label: 'Password',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
      confirm: action == 'encrypt',
    );
    return _finish(cryptFileLocal(
      encrypt: action == 'encrypt',
      srcPath: src,
      destPath: dest,
      password: password,
      cipherIndex: parseStandaloneCipher(args.option('cipher')),
      keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
    ));
  }

  Future<String?> _readPassphrase(_Arguments args) async {
    final env = args.option('passphrase-env');
    if (env != null) {
      final value = Platform.environment[env];
      if (value == null) throw ApiError(ResultCode.invalidArgs, 'Environment variable $env is not set');
      return value;
    }
    if (args.flags.contains('passphrase-stdin')) {
      final bytes = await readFirstLine(stdin);
      try {
        return utf8.decode(bytes);
      } finally {
        wipeBytes(bytes);
      }
    }
    return null;
  }

  Future<int> _archive(_Arguments args) async {
    if (args.positional.length < 2) throw _usageError('archive takes list, extract or create');
    final action = args.positional.first;
    final rest = args.positional.sublist(1);
    final vault = args.option('vault');
    final passphrase = await _readPassphrase(args);

    switch (action) {
      case 'list':
        if (rest.length != 1) throw _usageError('Use: archive list <archive>');
        if (vault != null) {
          return _vaultCommand(Commands.archiveScan, vault, {
            'path': rest.single,
            if (passphrase != null) 'passphrase': passphrase,
          }, _printArchiveEntries);
        }
        return _finish(archiveListHost(rest.single, passphrase: passphrase), _printArchiveEntries);
      case 'extract':
        if (rest.length != 2) throw _usageError('Use: archive extract <archive> <dest-dir>');
        final toVault = args.flags.contains('to-vault');
        if (vault != null) {
          return _vaultCommand(Commands.archiveExtract, vault, {
            'path': rest[0],
            'dest': toVault ? rest[1] : _hostPath(rest[1]),
            'dest_is_host': !toVault,
            if (args.option('subpath') case final String s) 'sub_path': s,
            if (passphrase != null) 'passphrase': passphrase,
          });
        }
        return _finish(archiveExtractHost(rest[0], rest[1], passphrase: passphrase, subPath: args.option('subpath')));
      case 'create':
        if (rest.length < 2) throw _usageError('Use: archive create <dest> <src>...');
        final dest = rest.first;
        final sources = rest.sublist(1);
        final format = args.option('format') != null ? parseArchiveFormat(args.option('format')!) : null;
        final level = args.option('level') != null ? int.tryParse(args.option('level')!) ?? -1 : -1;
        final splitSize = args.option('split-size') != null ? parseSizeBytes(args.option('split-size')!, option: 'split-size') : 0;
        if (vault != null) {
          final toVault = args.flags.contains('to-vault');
          return _vaultCommand(Commands.archiveCreate, vault, {
            'dest': toVault ? dest : _hostPath(dest),
            'dest_is_host': !toVault,
            'sources': sources,
            if (format != null) 'format': format,
            if (passphrase != null) 'passphrase': passphrase,
            'encrypt_filenames': args.flags.contains('encrypt-names'),
            'compression_level': level,
            'split_size': splitSize,
          });
        }
        return _finish(archiveCreateHost(
          sources,
          dest,
          format: format,
          passphrase: passphrase,
          encryptFilenames: args.flags.contains('encrypt-names'),
          compressionLevel: level,
          splitSize: splitSize,
        ));
      default:
        throw _usageError('archive takes list, extract or create');
    }
  }

  Future<int> _split(_Arguments args) async {
    final chunk = args.option('chunk-size') ?? (throw _usageError('--chunk-size is required'));
    return _finish(splitLocal(args.positional[0], args.positional[1], parseSizeBytes(chunk, option: 'chunk-size')));
  }

  Future<int> _composite(_Arguments args) async {
    if (args.positional.length < 2) throw _usageError('composite takes profile, create or unlock followed by carrier files');
    final action = args.positional.first;
    final carriers = args.positional.sublist(1);
    final margin = _intOption(args, 'margin') ?? 10;
    if (action == 'profile') {
      return _finish(compositeProfileLocal(carriers, safetyMarginPct: margin), _printCompositeProfile);
    }
    final password = await readPassword(
      label: 'Composite volume password',
      envName: args.option('password-env'),
      filePath: args.option('password-file'),
      fromStdin: args.flags.contains('password-stdin'),
      none: args.flags.contains('no-password'),
      confirm: action == 'create',
    );
    if (action == 'create') {
      final size = args.option('size') != null ? parseSizeBytes(args.option('size')!) : 0;
      return _finish(compositeCreateLocal(
        carriers: carriers,
        password: password,
        requestedBytes: size,
        safetyMarginPct: margin,
        pim: _intOption(args, 'pim') ?? 0,
        fileSystem: args.option('fs') ?? 'fat',
        cipherId: parseCipherId(args.option('cipher')),
        hashId: parseHashId(args.option('hash')),
        keyfiles: [for (final f in args.optionAll('keyfile')) _hostPath(f)],
        quickFormat: !args.flags.contains('full-format'),
      ));
    }
    if (action == 'unlock') {
      final absCarriers = [for (final c in carriers) canonicalPath(c)];
      final client = await AgentClient.connectOrStart(endpoint);
      try {
        return _finish(await client.request(Commands.unlock, {
          'composite_carriers': absCarriers,
          'password': base64Encode(password),
          'name': ?args.option('name'),
          'read_only': args.flags.contains('read-only'),
          'pim': _intOption(args, 'pim') ?? 0,
          'cipher_id': parseCipherId(args.option('cipher')),
          'hash_id': parseHashId(args.option('hash')),
          'keyfiles': [for (final f in args.optionAll('keyfile')) _hostPath(f)],
          'auto_lock': _duration(args.option('auto-lock')),
        }), _printUnlock);
      } finally {
        wipeBytes(password);
        await client.close();
      }
    }
    throw _usageError('composite takes profile, create or unlock');
  }

  // ── streaming I/O ──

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
      return ResultCode.error.exitCode;
    } finally {
      await client.close();
    }
  }

  Future<int> _put(String vault, String path, {required bool skipExisting}) async {
    final client = await _running();
    try {
      final reply = await client.writeFileRaw({
        ..._vaultArgs(vault),
        'path': path,
        'skip_existing': skipExisting,
      }, stdin);
      return _finish(reply);
    } finally {
      await client.close();
    }
  }

  // ── printers ──

  void _printListing(Map<String, Object?> reply) {
    for (final raw in (reply['entries'] as List<Object?>).cast<Map<String, Object?>>()) {
      final type = raw['type'];
      final folder = type == 'dir';
      final link = type == 'symlink';
      final seconds = raw['modified'] as int;
      final date = seconds <= 0
          ? ''
          : DateTime.fromMillisecondsSinceEpoch(seconds * 1000).toString().substring(0, 16);
      final target = link && raw['target'] != null ? ' -> ${_printable('${raw['target']}')}' : '';
      stdout.writeln('${(folder ? '-' : '${raw['size']}').padLeft(12)}  ${date.padRight(16)}  '
          '${_printable('${raw['name']}')}${folder ? '/' : ''}$target');
    }
    if (reply['truncated'] == true) stderr.writeln('$_program: a folder has too many entries; some are not listed');
  }

  void _printStat(Map<String, Object?> reply) {
    stdout.writeln('Name:     ${_printable('${reply['name']}')}');
    stdout.writeln('Type:     ${reply['type']}');
    stdout.writeln('Size:     ${reply['size']}');
    final mod = reply['modified'] as int? ?? 0;
    if (mod > 0) stdout.writeln('Modified: ${DateTime.fromMillisecondsSinceEpoch(mod * 1000).toUtc().toIso8601String()}');
    if (reply['target'] != null) stdout.writeln('Target:   ${_printable('${reply['target']}')}');
    if (reply['hidden_entries'] != null) stdout.writeln('Hidden:   ${reply['hidden_entries']}');
  }

  void _printInfo(Map<String, Object?> reply) {
    stdout.writeln('Format: ${reply['format']}');
    final info = (reply['info'] as Map<Object?, Object?>?)?.cast<String, Object?>() ?? const {};
    for (final entry in info.entries) {
      stdout.writeln('${entry.key}: ${entry.value}');
    }
    if (reply['total_bytes'] case final int total) {
      final free = reply['free_bytes'] as int? ?? 0;
      stdout.writeln('Space: ${formatBytes(total - free)} used / ${formatBytes(total)} total (${formatBytes(free)} free)');
    }
  }

  void _printTransfer(Map<String, Object?> reply) {
    if (reply['dry_run'] == true) {
      for (final step in (reply['plan'] as List<Object?>? ?? const []).cast<Map<String, Object?>>()) {
        stdout.writeln('${step['action']}: ${_printable('${step['source']}')} -> ${_printable('${step['dest']}')}');
      }
    }
    for (final note in (reply['notes'] as List<Object?>? ?? const [])) {
      stderr.writeln('note: ${_printable('$note')}');
    }
    for (final failure in (reply['failures'] as List<Object?>? ?? const []).cast<Map<String, Object?>>()) {
      stderr.writeln('failed: ${_printable('${failure['path']}')}: ${failure['reason']}');
    }
    stdout.writeln(reply['result_message']);
  }

  void _printDevices(Map<String, Object?> reply) {
    final devices = (reply['devices'] as List<Object?>).cast<Map<String, Object?>>();
    if (devices.isEmpty) return stdout.writeln('No block devices found.');
    for (final d in devices) {
      final flags = [
        if (d['removable'] == true) 'removable',
        if (d['system'] == true) 'system',
        if (d['in_use'] == true) 'in-use',
        if (d['readable'] != true) 'unreadable',
      ].join(',');
      final fmts = (d['formats'] as List<Object?>).join(',');
      stdout.writeln('${d['path']}  ${formatBytes(d['size_bytes'] as int)}  ${d['name']}'
          '${fmts.isNotEmpty ? '  [$fmts]' : ''}${flags.isNotEmpty ? '  ($flags)' : ''}');
    }
  }

  void _printArchiveEntries(Map<String, Object?> reply) {
    for (final e in (reply['entries'] as List<Object?>).cast<Map<String, Object?>>()) {
      final enc = e['encrypted'] == true ? '*' : ' ';
      final dir = e['type'] == 'dir' ? '/' : '';
      stdout.writeln('${'${e['size']}'.padLeft(12)} $enc ${_printable('${e['path']}')}$dir');
    }
  }

  void _printCompositeProfile(Map<String, Object?> reply) {
    stdout.writeln(reply['result_message']);
    for (final c in (reply['carriers'] as List<Object?>).cast<Map<String, Object?>>()) {
      stdout.writeln('  [${c['file_index']}] ${c['detected_format']}  '
          'alloc=${formatBytes(c['allocatable_bytes'] as int)}  ${_printable('${c['path']}')}');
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
