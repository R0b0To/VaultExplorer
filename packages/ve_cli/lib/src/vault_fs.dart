/// The filesystem of one unlocked slot, as the operations use it.
library;

import 'package:ve_engine/ve_native.dart';

import 'protocol.dart';

class VaultEntry {
  const VaultEntry(
    this.name, {
    required this.isDir,
    this.isSymlink = false,
    this.size = 0,
    this.modified = 0,
    this.target,
  });

  final String name;
  final bool isDir;
  final bool isSymlink;
  final int size;

  /// Seconds since the Unix epoch; 0 when the filesystem has none.
  final int modified;

  /// Link target for symlinks when known.
  final String? target;

  /// Parses the engine's `<F|D|L|LD>|<size>|<mtime>|<name>`; the name is everything after the third bar.
  static VaultEntry? parse(String wire) {
    final first = wire.indexOf('|');
    final second = first < 0 ? -1 : wire.indexOf('|', first + 1);
    final third = second < 0 ? -1 : wire.indexOf('|', second + 1);
    if (third < 0) return null;
    final kind = wire.substring(0, first);
    final isLink = kind == 'L' || kind == 'LD';
    return VaultEntry(
      wire.substring(third + 1),
      isDir: !isLink && kind.endsWith('D'),
      isSymlink: isLink,
      size: int.tryParse(wire.substring(first + 1, second)) ?? 0,
      modified: int.tryParse(wire.substring(second + 1, third)) ?? 0,
    );
  }
}

/// A vault path: `/`-separated, no leading slash, '' is the root.
String vaultPath(Object? raw) {
  if (raw is! String) throw ApiError(ResultCode.invalidArgs, 'Missing path in the vault');
  final parts = <String>[];
  for (final part in raw.split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..' || part.contains('\x00')) {
      throw ApiError(ResultCode.invalidArgs, 'Not allowed in a vault path: "$raw"');
    }
    parts.add(part);
  }
  return parts.join('/');
}

String joinVault(String dir, String name) => dir.isEmpty ? name : '$dir/$name';

String parentOfVault(String path) {
  final slash = path.lastIndexOf('/');
  return slash < 0 ? '' : path.substring(0, slash);
}

String nameOfVault(String path) => path.substring(path.lastIndexOf('/') + 1);

/// [name], or "name (1).ext", "name (2).ext", ... whichever is not in [taken] (compared through [key]).
String uniqueName(String name, Set<String> taken, String Function(String) key) {
  if (!taken.contains(key(name))) return name;
  final dot = name.lastIndexOf('.');
  final stem = dot > 0 ? name.substring(0, dot) : name;
  final extension = dot > 0 ? name.substring(dot) : '';
  for (var n = 1;; n++) {
    final candidate = '$stem ($n)$extension';
    if (!taken.contains(key(candidate))) return candidate;
  }
}

class VaultFs {
  VaultFs(this.ve, this.volume, {required this.caseInsensitive});

  final VeNative ve;
  final int volume;

  /// FAT and exFAT match names without regard to case.
  final bool caseInsensitive;

  /// Folder listings cached for bulk work, keyed like the entries in them.
  final _cache = <String, Map<String, VaultEntry>>{};

  String key(String name) => caseInsensitive ? name.toLowerCase() : name;

  (int, List<String>) _rawList(String dir) {
    final (rc, raw) = ve.listDirectory(volume, dir);
    if (rc == veErrNotUnlocked) throw ApiError(ResultCode.notMounted, 'The vault was locked');
    return (rc, raw);
  }

  /// The entries of folder [dir]. The engine marks a listing it had to cut short with a `System:` entry.
  ({List<VaultEntry> entries, bool truncated}) list(String dir) {
    final (rc, raw) = _rawList(dir);
    if (rc != veOk) throw ApiError(ResultCode.error, 'Cannot list "/$dir"');
    final entries = <VaultEntry>[];
    var truncated = false;
    for (final line in raw) {
      if (line.startsWith('System:')) {
        truncated = true;
        continue;
      }
      final entry = VaultEntry.parse(line);
      if (entry != null) entries.add(entry);
    }
    entries.sort((a, b) => a.name.compareTo(b.name));
    return (entries: entries, truncated: truncated);
  }

  /// Entries of folder [dir] including symbolic links (with resolved targets).
  ({List<VaultEntry> entries, bool truncated}) listWithLinks(String dir) {
    final base = list(dir);
    final (rc, rawLinks) = ve.listSymlinks(volume, dir);
    if (rc != veOk || rawLinks.isEmpty) return base;
    final combined = [...base.entries];
    for (final line in rawLinks) {
      final entry = VaultEntry.parse(line);
      if (entry == null) continue;
      final (_, target) = ve.readSymlink(volume, joinVault(dir, entry.name));
      combined.add(VaultEntry(
        entry.name,
        isDir: false,
        isSymlink: true,
        size: entry.size,
        modified: entry.modified,
        target: target,
      ));
    }
    combined.sort((a, b) => a.name.compareTo(b.name));
    return (entries: combined, truncated: base.truncated);
  }

  /// Symbolic links in [dir]; [list] leaves them out.
  List<String> links(String dir) {
    final (rc, raw) = ve.listSymlinks(volume, dir);
    if (rc != veOk) return const [];
    return [for (final line in raw) ?VaultEntry.parse(line)?.name];
  }

  /// What is at [path] (including symbolic links), or null.
  VaultEntry? statIncludingLinks(String path) {
    final found = stat(path);
    if (found != null) return found;
    if (path.isEmpty) return null;
    final (rc, rawLinks) = ve.listSymlinks(volume, parentOfVault(path));
    if (rc != veOk) return null;
    final name = nameOfVault(path);
    for (final line in rawLinks) {
      final entry = VaultEntry.parse(line);
      if (entry == null) continue;
      if (entry.name == name || (caseInsensitive && key(entry.name) == key(name))) {
        final (_, target) = ve.readSymlink(volume, joinVault(parentOfVault(path), entry.name));
        return VaultEntry(
          entry.name,
          isDir: false,
          isSymlink: true,
          size: entry.size,
          modified: entry.modified,
          target: target,
        );
      }
    }
    return null;
  }

  /// What is at [path], or null.
  VaultEntry? stat(String path) {
    if (path.isEmpty) return const VaultEntry('', isDir: true);
    final (rc, raw) = _rawList(parentOfVault(path));
    if (rc != veOk) return null;
    final name = nameOfVault(path);
    VaultEntry? otherCase;
    var truncated = false;
    for (final line in raw) {
      if (line.startsWith('System:')) truncated = true;
      final entry = VaultEntry.parse(line);
      if (entry == null) continue;
      if (entry.name == name) return entry;
      if (caseInsensitive && key(entry.name) == key(name)) otherCase = entry;
    }
    if (otherCase == null && truncated) {
      // Past the listing's cap: ask about the path itself.
      final size = ve.fileSize(volume, path);
      if (size >= 0) return VaultEntry(name, isDir: false, size: size);
    }
    return otherCase;
  }

  Map<String, VaultEntry> _children(String dir) => _cache[key(dir)] ??= () {
        final (rc, raw) = _rawList(dir);
        return <String, VaultEntry>{
          if (rc == veOk)
            for (final line in raw)
              if (VaultEntry.parse(line) case final entry?) key(entry.name): entry,
        };
      }();

  /// Like [stat], from the cache. Keep it current with [remember].
  VaultEntry? lookup(String path) =>
      path.isEmpty ? const VaultEntry('', isDir: true) : _children(parentOfVault(path))[key(nameOfVault(path))];

  void remember(String path, VaultEntry entry) => _children(parentOfVault(path))[key(entry.name)] = entry;

  /// Creates [path] and any missing parents.
  void makeDirs(String path) {
    if (path.isEmpty) return;
    var prefix = '';
    for (final part in path.split('/')) {
      prefix = joinVault(prefix, part);
      final existing = lookup(prefix);
      if (existing == null) {
        if (ve.createDirectory(volume, prefix) != veOk) {
          throw ApiError(ResultCode.error, 'Cannot create the folder "/$prefix"');
        }
        remember(prefix, VaultEntry(part, isDir: true));
      } else if (!existing.isDir) {
        throw ApiError(ResultCode.error, '"/$prefix" is a file, not a folder');
      }
    }
  }
}
