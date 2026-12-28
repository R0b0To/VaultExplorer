/// Desktop vault aliases (`vaultexplorer-cli alias <name> <path>`), stored in `aliases.tsv` inside
/// [cliConfigDir] so short names work across sessions without loading the native engine.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'paths.dart';
import 'protocol.dart';

final _validName = RegExp(r'^[A-Za-z0-9._-]+$');

class AliasStore {
  AliasStore([String? configDir]) : directory = configDir ?? cliConfigDir();

  final String directory;

  String get filePath => p.join(directory, 'aliases.tsv');

  Map<String, String> load() {
    final file = File(filePath);
    if (!file.existsSync()) return {};
    final map = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final tab = line.indexOf('\t');
      if (tab <= 0) continue;
      final name = line.substring(0, tab);
      final target = line.substring(tab + 1);
      if (name.isNotEmpty && target.isNotEmpty) map[name] = target;
    }
    return map;
  }

  void set(String name, String path) {
    _validateName(name);
    if (path.isEmpty || path.contains('\t') || path.contains('\n') || path.contains('\r')) {
      throw ApiError(ResultCode.invalidArgs, 'Alias target cannot be empty or contain tabs/newlines');
    }
    final map = load();
    map[name] = canonicalPath(path);
    _save(map);
  }

  bool remove(String name) {
    _validateName(name);
    final map = load();
    final removed = map.remove(name) != null;
    if (removed) _save(map);
    return removed;
  }

  /// Resolves [nameOrPath] via saved aliases when it matches one, otherwise returns it unchanged.
  String resolve(String nameOrPath) => load()[nameOrPath] ?? nameOrPath;

  void _validateName(String name) {
    if (name.isEmpty || name.startsWith('-') || !_validName.hasMatch(name)) {
      throw ApiError(ResultCode.invalidArgs, 'Alias name may only use letters, digits, ".", "_" and "-"');
    }
  }

  void _save(Map<String, String> map) {
    Directory(directory).createSync(recursive: true);
    if (!Platform.isWindows) {
      Process.runSync('chmod', ['700', directory]);
    }
    final lines = [
      for (final entry in (map.entries.toList()..sort((a, b) => a.key.compareTo(b.key))))
        '${entry.key}\t${entry.value}',
    ];
    final tmp = '$filePath.tmp';
    File(tmp).writeAsStringSync(lines.isEmpty ? '' : '${lines.join('\n')}\n', flush: true);
    if (!Platform.isWindows) Process.runSync('chmod', ['600', tmp]);
    File(tmp).renameSync(filePath);
  }
}
