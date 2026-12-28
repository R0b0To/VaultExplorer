/// Where the command-line tool keeps its files, and the app files it shares.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

String _env(String name) => Platform.environment[name] ?? '';

String _home() {
  final home = _env(Platform.isWindows ? 'USERPROFILE' : 'HOME');
  return home.isEmpty ? Directory.current.path : home;
}

/// The agent's socket (or port file), key and lock. Private to the user.
String runtimeDir() {
  final override = _env('VE_CLI_RUNTIME_DIR');
  if (override.isNotEmpty) return p.absolute(override);
  if (Platform.isWindows) {
    final local = _env('LOCALAPPDATA');
    return p.join(local.isEmpty ? p.join(_home(), 'AppData', 'Local') : local, 'VaultExplorer', 'cli');
  }
  var runtime = _env('XDG_RUNTIME_DIR');
  if (runtime.isEmpty) {
    // cron and some SSH sessions leave it unset; finding the same agent as the desktop session matters.
    final uid = _linuxUid();
    if (uid != null && Directory('/run/user/$uid').existsSync()) runtime = '/run/user/$uid';
  }
  return runtime.isEmpty ? p.join(_home(), '.cache', 'vaultexplorer-cli') : p.join(runtime, 'vaultexplorer-cli');
}

String? _linuxUid() {
  try {
    for (final line in File('/proc/self/status').readAsLinesSync()) {
      if (line.startsWith('Uid:')) return line.split(RegExp(r'\s+'))[1];
    }
  } on FileSystemException {
    // Not Linux, or /proc is not mounted.
  }
  return null;
}

/// The app's support directory (what path_provider returns for the Flutter build), so that CryFS integrity
/// state and folder-vault locks are shared with the app.
String appSupportDir() {
  if (Platform.isWindows) {
    final roaming = _env('APPDATA');
    return p.join(roaming.isEmpty ? p.join(_home(), 'AppData', 'Roaming') : roaming, 'com.aeidolon', 'vaultexplorer');
  }
  final data = _env('XDG_DATA_HOME');
  return p.join(data.isEmpty ? p.join(_home(), '.local', 'share') : data, 'com.aeidolon.vaultexplorer');
}

String folderVaultStateDir() => p.join(appSupportDir(), 'cryfs-state');

/// Where desktop CLI aliases live (`aliases.tsv`). Overridable with `VE_CLI_CONFIG_DIR`.
String cliConfigDir() {
  final override = _env('VE_CLI_CONFIG_DIR');
  if (override.isNotEmpty) return p.absolute(override);
  if (Platform.isWindows) {
    final roaming = _env('APPDATA');
    return p.join(roaming.isEmpty ? p.join(_home(), 'AppData', 'Roaming') : roaming, 'VaultExplorer', 'cli');
  }
  final config = _env('XDG_CONFIG_HOME');
  return p.join(config.isEmpty ? p.join(_home(), '.config') : config, 'vaultexplorer');
}

/// Default parent folder for OS mounts when no mount point is specified (same location as the desktop app).
String defaultMountsRoot() {
  if (Platform.isWindows) {
    final local = _env('LOCALAPPDATA');
    return p.join(local.isEmpty ? p.join(_home(), 'AppData', 'Local') : local, 'VaultExplorer', 'mnt');
  }
  final data = _env('XDG_DATA_HOME');
  return p.join(data.isEmpty ? p.join(_home(), '.local', 'share') : data, 'VaultExplorer', 'mnt');
}

/// [path] made absolute with symbolic links resolved, so one vault has one spelling. Falls back to the
/// absolute form when it cannot be resolved.
String canonicalPath(String path) {
  final absolute = p.normalize(p.absolute(path));
  try {
    return switch (FileSystemEntity.typeSync(absolute)) {
      FileSystemEntityType.directory => Directory(absolute).resolveSymbolicLinksSync(),
      FileSystemEntityType.notFound => absolute,
      _ => File(absolute).resolveSymbolicLinksSync(),
    };
  } on FileSystemException {
    return absolute;
  }
}
