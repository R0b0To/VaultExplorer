/// The work behind each command. [runUnlock] and [runJob] block in native code, so the agent runs them on
/// worker isolates; everything they take and return is plain data.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:ve_engine/ve_native.dart';

import 'algorithms.dart';
import 'glob.dart';
import 'paths.dart';
import 'protocol.dart';
import 'records.dart';
import 'vault_fs.dart';

const _maxDepth = 256;
const _chunk = 1 << 20;

// ── unlock ──────────────────────────────────────────────────────────────────

class UnlockJob {
  UnlockJob({
    required this.enginePath,
    required this.path,
    required this.isFolder,
    required this.volume,
    required this.password,
    required this.pim,
    required this.keyfiles,
    required this.readOnly,
    required this.stateDir,
    this.isDevice = false,
    this.partitionOffsetHint = -1,
    this.cipherId = 255,
    this.hashId = 255,
    this.hiddenPassword,
    this.hiddenPim = 0,
    this.hiddenCipherId = 255,
    this.hiddenHashId = 255,
    this.hiddenKeyfiles = const [],
    this.compositeCarriers = const [],
  });

  final String enginePath;
  final String path;
  final bool isFolder;
  final bool isDevice;
  final int partitionOffsetHint;
  final int volume;
  final Uint8List password;
  final int pim;
  final int cipherId;
  final int hashId;
  final List<String> keyfiles;
  final bool readOnly;
  final String stateDir;
  final Uint8List? hiddenPassword;
  final int hiddenPim;
  final int hiddenCipherId;
  final int hiddenHashId;
  final List<String> hiddenKeyfiles;
  final List<String> compositeCarriers;
}

/// The reply: `format` and `case_insensitive` on success.
Map<String, Object?> runUnlock(UnlockJob job) {
  try {
    final ve = VeNative.open(job.enginePath);
    if (job.compositeCarriers.isNotEmpty) {
      _unlockComposite(ve, job);
    } else if (job.isDevice) {
      _unlockDevice(ve, job);
    } else if (job.isFolder) {
      _unlockFolder(ve, job);
    } else {
      _unlockContainer(ve, job);
    }
    final info = ve.vaultInfo(job.volume).$2;
    final fileSystem = (info?['fileSystem'] as String?)?.toLowerCase() ?? '';
    return {
      'result_code': ResultCode.ok.wire,
      'result_message': 'Unlocked',
      'format': veFormatWireName(ve.containerFormat(job.volume)),
      // FatFs: "FAT12/16/32" and "exFAT".
      'case_insensitive': fileSystem.contains('fat'),
    };
  } on ApiError catch (error) {
    return error.toMap();
  } finally {
    job.password.fillRange(0, job.password.length, 0);
    job.hiddenPassword?.fillRange(0, job.hiddenPassword!.length, 0);
  }
}

void _checkKeyfiles(List<String> keyfiles) {
  for (final keyfile in keyfiles) {
    if (FileSystemEntity.typeSync(keyfile) != FileSystemEntityType.file) {
      throw ApiError(ResultCode.invalidArgs, 'Keyfile not found: $keyfile');
    }
  }
}

void _unlockContainer(VeNative ve, UnlockJob job) {
  _checkKeyfiles(job.keyfiles);
  _checkKeyfiles(job.hiddenKeyfiles);
  final rc = ve.unlock(
    containerPath: job.path,
    password: job.password,
    pim: job.pim,
    volId: job.volume,
    cipherId: job.cipherId,
    hashId: job.hashId,
    keyfilePaths: job.keyfiles,
    readOnly: job.readOnly,
    hiddenPassword: job.hiddenPassword,
    hiddenPim: job.hiddenPim,
    hiddenCipherId: job.hiddenCipherId,
    hiddenHashId: job.hiddenHashId,
    hiddenKeyfilePaths: job.hiddenKeyfiles,
  );
  _throwForUnlockRc(rc, readOnly: job.readOnly);
}

void _unlockDevice(VeNative ve, UnlockJob job) {
  _checkKeyfiles(job.keyfiles);
  _checkKeyfiles(job.hiddenKeyfiles);
  final (rc, osError) = ve.unlockDevice(
    devicePath: job.path,
    password: job.password,
    pim: job.pim,
    volId: job.volume,
    cipherId: job.cipherId,
    hashId: job.hashId,
    keyfilePaths: job.keyfiles,
    readOnly: job.readOnly,
    partitionOffsetHint: job.partitionOffsetHint,
    hiddenPassword: job.hiddenPassword,
    hiddenPim: job.hiddenPim,
    hiddenCipherId: job.hiddenCipherId,
    hiddenHashId: job.hiddenHashId,
    hiddenKeyfilePaths: job.hiddenKeyfiles,
  );
  switch (rc) {
    case veOk:
      return;
    case veErrDeviceNotFound:
      throw ApiError(ResultCode.invalidArgs, 'Device not found: ${job.path}');
    case veErrDevicePermission:
      throw ApiError(ResultCode.forbidden,
          'Permission denied opening ${job.path} (run elevated / as administrator, or check disk group)');
    case veErrDeviceBusy:
      throw ApiError(ResultCode.busy, 'Device is busy or in use: ${job.path}');
    case veErrDeviceOpen:
      throw ApiError(ResultCode.error, 'Cannot open device ${job.path} (OS error $osError)');
    default:
      _throwForUnlockRc(rc, readOnly: job.readOnly);
  }
}

void _unlockComposite(VeNative ve, UnlockJob job) {
  _checkKeyfiles(job.keyfiles);
  final kfFds = <int>[];
  for (final path in job.keyfiles) {
    final fd = ve.openFile(path);
    if (fd < 0) {
      for (final opened in kfFds) {
        ve.closeFd(opened);
      }
      throw ApiError(ResultCode.error, 'Cannot open keyfile: $path');
    }
    kfFds.add(fd);
  }
  final (rc, err) = ve.compositeUnlock(
    carrierPaths: job.compositeCarriers,
    volId: job.volume,
    password: job.password,
    pim: job.pim,
    cipherId: job.cipherId,
    hashId: job.hashId,
    keyfileFds: kfFds,
    readOnly: job.readOnly,
  );
  if (rc == veOk) return;
  if (rc == veErrCancelled) throw ApiError(ResultCode.error, 'Unlock cancelled');
  if (err == 'INCORRECT_PASSWORD_OR_INVALID_CONTAINER') {
    throw ApiError(ResultCode.authFail, 'Wrong password, PIM or keyfiles, or not a composite container');
  }
  throw ApiError(ResultCode.error, err ?? 'Composite unlock failed (engine code $rc)');
}

void _throwForUnlockRc(int rc, {required bool readOnly}) {
  switch (rc) {
    case veOk:
      return;
    case veErrFailed || veErrAuthFailed:
      throw ApiError(ResultCode.authFail, 'Wrong password, PIM or keyfiles, or not an encrypted container');
    case veErrBusy:
      throw ApiError(ResultCode.busy, 'This container is already open in another VaultExplorer process');
    case veErrMountFailed:
      throw ApiError(ResultCode.error, 'The container was decrypted but its filesystem could not be mounted');
    case -1:
      throw ApiError(ResultCode.error,
          'Cannot open the container or a keyfile (permissions?${readOnly ? '' : ' Try --read-only.'})');
    default:
      throw ApiError(ResultCode.error, 'Unlock failed (engine code $rc)');
  }
}

void _unlockFolder(VeNative ve, UnlockJob job) {
  if (!ve.fvSupported) throw ApiError(ResultCode.error, 'This engine build has no folder-vault support');
  final format = ve.fvProbe(job.path);
  if (format < 0) {
    throw ApiError(ResultCode.invalidArgs, 'Not a gocryptfs, Cryptomator or CryFS vault folder: ${job.path}');
  }
  final result = ve.fvUnlock(
    volId: job.volume,
    format: format,
    root: job.path,
    password: job.password,
    readOnly: job.readOnly,
    localStateDir: job.stateDir,
    tempDir: Directory.systemTemp.path,
  );
  switch (result.rc) {
    case veOk:
      return;
    case veErrAuthFailed:
      throw ApiError(ResultCode.authFail, 'Wrong password');
    case veErrBusy:
      throw ApiError(ResultCode.busy, 'This vault is already open in another VaultExplorer process');
    default:
      throw ApiError(ResultCode.error, result.message ?? 'Unlock failed (engine code ${result.rc})');
  }
}

// ── file operations ─────────────────────────────────────────────────────────

class Job {
  Job({
    required this.enginePath,
    required this.command,
    required this.args,
    required this.volume,
    required this.caseInsensitive,
    required this.opId,
    required this.openContainers,
    required this.openFolders,
  });

  final String enginePath;
  final String command;
  final Map<String, Object?> args;
  final int volume;
  final bool caseInsensitive;

  /// Cancellation id for the engine's import / export.
  final int opId;

  /// Host paths of every unlocked vault: imports must not wipe them, exports must not overwrite them.
  final List<String> openContainers;
  final List<String> openFolders;
}

/// Runs [job] and returns the reply. [events] receives `{'cancel_port': SendPort}` once, then
/// `{'event': 'progress', ...}` messages (or `raw_start` / `raw_chunk` + `ack_port` for raw reads).
Future<Map<String, Object?>> runJob(Job job, SendPort events) async {
  final run = _Run(job, events);
  final cancelPort = ReceivePort();
  final ackPort = ReceivePort();
  Completer<bool>? pendingAck;
  cancelPort.listen((_) {
    run.cancelled = true;
    final waiter = pendingAck;
    if (waiter != null && !waiter.isCompleted) waiter.complete(false);
  });
  ackPort.listen((_) {
    final waiter = pendingAck;
    if (waiter != null && !waiter.isCompleted) waiter.complete(true);
  });
  run.waitForAck = () async {
    if (run.cancelled) return false;
    final waiter = pendingAck = Completer<bool>();
    final ok = await waiter.future;
    if (identical(pendingAck, waiter)) pendingAck = null;
    return ok && !run.cancelled;
  };
  events.send({'cancel_port': cancelPort.sendPort, 'ack_port': ackPort.sendPort});
  try {
    return await run.dispatch();
  } on ApiError catch (error) {
    return error.toMap();
  } on FileSystemException catch (error) {
    final reason = error.osError?.message ?? error.message;
    return ApiError(ResultCode.error, '$reason: ${error.path ?? ''}').toMap();
  } finally {
    cancelPort.close();
    ackPort.close();
  }
}

class _Tally {
  int matched = 0, succeeded = 0, failed = 0, skipped = 0;
  final failures = <Map<String, String>>[];
  final notes = <String>[];

  void fail(String path, String reason) {
    failed++;
    if (failures.length < 50) failures.add({'path': path, 'reason': reason});
  }

  Map<String, Object?> reply(String verb) {
    final code = failed == 0 ? ResultCode.ok : (succeeded == 0 ? ResultCode.error : ResultCode.partial);
    return {
      'result_code': code.wire,
      'result_message': '$succeeded $verb, $skipped skipped, $failed failed',
      'matched_count': matched,
      'succeeded_count': succeeded,
      'failed_count': failed,
      'skipped_count': skipped,
      if (failures.isNotEmpty) 'failures': failures,
      if (notes.isNotEmpty) 'notes': notes,
    };
  }
}

/// One file to copy: host side, vault side, and the path the patterns and messages use.
typedef _Transfer = ({String host, String vault, String relative});

Map<String, Object?> _done(String message) => {'result_code': ResultCode.ok.wire, 'result_message': message};

class _Run {
  _Run(this.job, this.events)
      : ve = VeNative.open(job.enginePath),
        args = job.args {
    fs = VaultFs(ve, job.volume, caseInsensitive: job.caseInsensitive);
  }

  final Job job;
  final SendPort events;
  final VeNative ve;
  final Map<String, Object?> args;
  late final VaultFs fs;
  final _random = Random.secure();
  bool cancelled = false;
  late Future<bool> Function() waitForAck;

  late final GlobPattern? pattern = _glob('pattern');
  late final GlobPattern? exclude = _glob('exclude');
  late final bool recursive = args['recursive'] != false;

  GlobPattern? _glob(String name) {
    final raw = args[name];
    if (raw is! String || raw.trim().isEmpty) return null;
    try {
      return GlobPattern.compile(raw);
    } on FormatException {
      throw ApiError(ResultCode.invalidArgs, 'Bad $name pattern: $raw');
    }
  }

  bool _excluded(String relative) => exclude?.matchesPathOrAncestor(relative) ?? false;
  bool _matches(String relative) => pattern?.matches(relative) ?? true;

  Future<Map<String, Object?>> dispatch() async => switch (job.command) {
        Commands.listDir => _listDir(),
        Commands.stat => _stat(),
        Commands.vaultInfo => _vaultInfo(),
        Commands.readFile => args['raw'] == true ? await _readFileRaw() : _readFile(),
        Commands.makeDir => _makeDir(),
        Commands.delete => _delete(),
        Commands.rename => _rename(),
        Commands.copy => _copy(),
        Commands.createSymlink => _createSymlink(),
        Commands.readSymlink => _readSymlink(),
        Commands.setMtime => _setMtime(),
        Commands.importFile => await _import(),
        Commands.exportFile => await _export(),
        Commands.checkMounted => _checkMounted(),
        Commands.archiveScan => _archiveScan(),
        Commands.archiveExtract => _archiveExtract(),
        Commands.archiveCreate => _archiveCreate(),
        _ => throw ApiError(ResultCode.invalidArgs, 'Unknown command: ${job.command}'),
      };

  /// Lets a pending cancel arrive, then honours it.
  Future<void> _checkpoint() async {
    await Future<void>.delayed(Duration.zero);
    if (cancelled) throw ApiError(ResultCode.error, 'Cancelled');
  }

  void _progress(int done, int total, String name) =>
      events.send({'event': 'progress', 'done': done, 'total': total, 'name': name});

  String _tempName() => '.ve-part-${List.generate(8, (_) => _random.nextInt(16).toRadixString(16)).join()}';

  VaultEntry _existing(String path) =>
      fs.stat(path) ?? (throw ApiError(ResultCode.error, 'No such file or folder in the vault: "/$path"'));

  // ── browsing ──

  Map<String, Object?> _describeEntry(VaultEntry e, String shown) => {
        'name': shown,
        'type': e.isSymlink ? 'symlink' : (e.isDir ? 'dir' : 'file'),
        'size': e.isDir ? 0 : e.size,
        'modified': e.modified,
        if (e.target != null) 'target': e.target,
      };

  Map<String, Object?> _listDir() {
    final path = vaultPath(args['path']);
    final entry = fs.statIncludingLinks(path) ??
        (throw ApiError(ResultCode.error, 'No such file or folder in the vault: "/$path"'));
    final deep = args['recursive'] == true;
    final entries = <Map<String, Object?>>[];
    var truncated = false;

    void walk(String dir, String prefix, int depth) {
      final listing = fs.listWithLinks(dir);
      truncated |= listing.truncated;
      for (final child in listing.entries) {
        final shown = joinVault(prefix, child.name);
        entries.add(_describeEntry(child, shown));
        if (deep && child.isDir && depth < _maxDepth) walk(joinVault(dir, child.name), shown, depth + 1);
      }
    }

    entry.isDir ? walk(path, '', 0) : entries.add(_describeEntry(entry, entry.name));
    return {..._done('${entries.length} entries'), 'entries': entries, 'truncated': truncated};
  }

  Map<String, Object?> _stat() {
    final path = vaultPath(args['path']);
    final entry = fs.statIncludingLinks(path) ??
        (throw ApiError(ResultCode.error, 'No such file or folder in the vault: "/$path"'));
    final hidden = entry.isDir && ve.containerFormat(job.volume) >= 10 ? ve.fvHiddenEntryCount(job.volume, path) : -1;
    return {
      ..._done(entry.name.isEmpty ? '/' : entry.name),
      ..._describeEntry(entry, path.isEmpty ? '/' : path),
      if (hidden >= 0) 'hidden_entries': hidden,
    };
  }

  Map<String, Object?> _vaultInfo() {
    final format = veFormatWireName(ve.containerFormat(job.volume));
    final (infoRc, rawInfo) = ve.vaultInfo(job.volume);
    final info = <String, Object?>{...?rawInfo};
    if (info['cipherId'] case final int cid) info['cipher'] = cipherName(cid);
    if (info['hashId'] case final int hid) info['hash'] = hashName(hid);
    final (spaceRc, space) = ve.spaceInfo(job.volume);
    final total = spaceRc == veOk && space.length >= 2 ? space[0] : null;
    final free = spaceRc == veOk && space.length >= 2 ? space[1] : null;
    return {
      ..._done('$format${info['fileSystem'] != null ? ' (${info['fileSystem']})' : ''}'),
      'format': format,
      'info': infoRc == veOk ? info : const <String, Object?>{},
      if (total != null) 'total_bytes': total,
      if (free != null) 'free_bytes': free,
      if (total != null && free != null) 'used_bytes': total - free,
    };
  }

  Map<String, Object?> _readFile() {
    final path = vaultPath(args['path']);
    final offset = args['offset'] as int? ?? 0;
    final length = min(args['length'] as int? ?? maxReadLength, maxReadLength);
    if (offset < 0 || length <= 0) throw ApiError(ResultCode.invalidArgs, 'Bad offset or length');
    if (offset == 0 && _existing(path).isDir) throw ApiError(ResultCode.invalidArgs, '"/$path" is a folder');
    final size = ve.fileSize(job.volume, path);
    if (size < 0) throw ApiError(ResultCode.error, 'Cannot read "/$path"');
    var data = Uint8List(0);
    if (offset < size) {
      final (rc, bytes) = ve.readFileChunk(job.volume, path, offset, min(length, size - offset));
      if (rc != veOk || bytes == null || bytes.isEmpty) throw ApiError(ResultCode.error, 'Read failed: "/$path"');
      data = bytes;
    }
    return {..._done('OK'), 'data': base64Encode(data), 'eof': offset + data.length >= size};
  }

  Future<Map<String, Object?>> _readFileRaw() async {
    final path = vaultPath(args['path']);
    final offset = args['offset'] as int? ?? 0;
    final requestedLength = args['length'] as int?;
    if (offset < 0 || (requestedLength != null && requestedLength < 0)) {
      throw ApiError(ResultCode.invalidArgs, 'Bad offset or length');
    }
    if (offset == 0 && _existing(path).isDir) throw ApiError(ResultCode.invalidArgs, '"/$path" is a folder');
    final size = ve.fileSize(job.volume, path);
    if (size < 0) throw ApiError(ResultCode.error, 'Cannot read "/$path"');

    // Lockstep ack keeps at most one chunk in flight across isolates and guarantees ordering before the end marker.
    events.send({'raw_start': size});
    if (!await waitForAck()) return ApiError(ResultCode.error, 'Cancelled').toMap();

    var sent = 0;
    var pos = offset;
    final limit = requestedLength ?? (size > offset ? size - offset : 0);
    while (pos < size && sent < limit) {
      if (cancelled) return ApiError(ResultCode.error, 'Cancelled').toMap();
      final want = min(_chunk, min(size - pos, limit - sent));
      final (rc, bytes) = ve.readFileChunk(job.volume, path, pos, want);
      if (rc != veOk || bytes == null || bytes.isEmpty) {
        return ApiError(ResultCode.error, 'Read failed: "/$path"').toMap();
      }
      final length = bytes.length;
      events.send({'raw_chunk': TransferableTypedData.fromList([bytes])});
      if (!await waitForAck()) return ApiError(ResultCode.error, 'Cancelled').toMap();
      pos += length;
      sent += length;
    }
    return {..._done('OK'), 'bytes': sent};
  }

  // ── changes inside the vault ──

  Map<String, Object?> _makeDir() {
    final path = vaultPath(args['path']);
    if (args['parents'] == true) {
      fs.makeDirs(path);
    } else {
      if (fs.stat(path) != null) throw ApiError(ResultCode.error, '"/$path" already exists');
      if (fs.stat(parentOfVault(path))?.isDir != true) {
        throw ApiError(ResultCode.error, 'No such folder: "/${parentOfVault(path)}" (use -p)');
      }
      if (ve.createDirectory(job.volume, path) != veOk) throw ApiError(ResultCode.error, 'Cannot create "/$path"');
    }
    return _done('Created "/$path"');
  }

  Map<String, Object?> _delete() {
    final path = vaultPath(args['path']);
    if (path.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Refusing to delete the whole vault');
    final entry = fs.statIncludingLinks(path) ??
        (throw ApiError(ResultCode.error, 'No such file or folder in the vault: "/$path"'));
    final recurse = args['recursive'] == true;

    void remove(String target, bool isDir, int depth) {
      if (isDir) {
        if (depth > _maxDepth) throw ApiError(ResultCode.error, 'Folders are nested too deeply at "/$target"');
        final children = fs.list(target).entries;
        final links = fs.links(target);
        if (!recurse && (children.isNotEmpty || links.isNotEmpty)) {
          throw ApiError(ResultCode.error, '"/$target" is not empty (use -r)');
        }
        for (final child in children) {
          remove(joinVault(target, child.name), child.isDir, depth + 1);
        }
        for (final link in links) {
          remove(joinVault(target, link), false, depth + 1);
        }
      }
      if (ve.deleteFile(job.volume, target) != veOk) throw ApiError(ResultCode.error, 'Cannot delete "/$target"');
    }

    remove(path, entry.isDir, 0);
    return _done('Deleted "/$path"');
  }

  Map<String, Object?> _rename() {
    final from = vaultPath(args['from']);
    var to = vaultPath(args['to']);
    if (from.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Cannot move the vault root');
    final source = _existing(from);
    bool same(String a, String b) => fs.key(a) == fs.key(b);

    final asFolder = (args['to'] as String).endsWith('/');
    var target = fs.stat(to);
    // "mv x folder" moves into the folder; a change of letter case on FAT is a rename of x itself.
    if (target != null && target.isDir && !same(from, to)) {
      to = joinVault(to, source.name);
      target = fs.stat(to);
    } else if (asFolder && !same(from, to)) {
      throw ApiError(ResultCode.error, 'No such folder: "/$to"');
    }
    if (to == from) return _done('Nothing to do');
    if (source.isDir && fs.key(to).startsWith('${fs.key(from)}/')) {
      throw ApiError(ResultCode.invalidArgs, 'Cannot move a folder inside itself');
    }
    // Folder vaults would silently replace an existing destination.
    if (target != null && !same(from, to)) throw ApiError(ResultCode.error, '"/$to" already exists');
    if (fs.stat(parentOfVault(to))?.isDir != true) {
      throw ApiError(ResultCode.error, 'No such folder: "/${parentOfVault(to)}"');
    }
    if (ve.renameFile(job.volume, from, to) != veOk) {
      throw ApiError(ResultCode.error, 'Cannot move "/$from" to "/$to"');
    }
    return _done('Moved "/$from" to "/$to"');
  }

  Map<String, Object?> _copy() {
    final from = vaultPath(args['from']);
    var to = vaultPath(args['to']);
    if (from.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Cannot copy the vault root');
    final source = _existing(from);
    if (source.isDir) throw ApiError(ResultCode.invalidArgs, '"/$from" is a folder (copy works on files)');
    final asFolder = (args['to'] as String).endsWith('/');
    var target = fs.stat(to);
    if (target != null && target.isDir) {
      to = joinVault(to, source.name);
      target = fs.stat(to);
    } else if (asFolder) {
      throw ApiError(ResultCode.error, 'No such folder: "/$to"');
    }
    if (fs.key(to) == fs.key(from)) return _done('Nothing to do');
    if (target != null) {
      if (args['skip_existing'] == true) return _done('Skipped "/$to" (already exists)');
      if (args['overwrite'] != true) throw ApiError(ResultCode.error, '"/$to" already exists (use --force to replace)');
      if (target.isDir) throw ApiError(ResultCode.error, '"/$to" is a folder');
    }
    if (fs.stat(parentOfVault(to))?.isDir != true) {
      throw ApiError(ResultCode.error, 'No such folder: "/${parentOfVault(to)}"');
    }
    final writeTo = target == null ? to : joinVault(parentOfVault(to), _tempName());
    ve.opRegister(job.opId, veOpCopy);
    try {
      if (ve.copyFile(job.volume, from, job.volume, writeTo, job.opId) != veOk) {
        if (writeTo != to && fs.stat(writeTo)?.isDir == false) ve.deleteFile(job.volume, writeTo);
        throw ApiError(ResultCode.error, 'Cannot copy "/$from" to "/$to"');
      }
      if (writeTo != to) {
        final old = joinVault(parentOfVault(to), target!.name);
        if (ve.deleteFile(job.volume, old) != veOk || ve.renameFile(job.volume, writeTo, to) != veOk) {
          throw ApiError(ResultCode.error, 'Copied as "${nameOfVault(writeTo)}" but could not replace "/$to"');
        }
      }
    } finally {
      ve.opUnregister(job.opId);
    }
    return _done('Copied "/$from" to "/$to"');
  }

  Map<String, Object?> _createSymlink() {
    final target = args['target'];
    if (target is! String || target.isEmpty || target.contains('\x00')) {
      throw ApiError(ResultCode.invalidArgs, 'Invalid symlink target');
    }
    final path = vaultPath(args['path']);
    if (path.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Cannot replace the vault root with a symlink');
    if (fs.statIncludingLinks(path) != null) throw ApiError(ResultCode.error, '"/$path" already exists');
    if (fs.stat(parentOfVault(path))?.isDir != true) {
      throw ApiError(ResultCode.error, 'No such folder: "/${parentOfVault(path)}"');
    }
    final rc = ve.createSymlink(job.volume, path, target);
    if (rc == veErrUnsupported) {
      throw ApiError(ResultCode.forbidden, 'This vault format does not support symbolic links');
    }
    if (rc != veOk) throw ApiError(ResultCode.error, 'Cannot create symlink "/$path" (code $rc)');
    return _done('Linked "/$path" -> "$target"');
  }

  Map<String, Object?> _readSymlink() {
    final path = vaultPath(args['path']);
    final (rc, target) = ve.readSymlink(job.volume, path);
    if (rc != veOk || target == null) {
      throw ApiError(ResultCode.error, 'Not a readable symlink: "/$path"');
    }
    return {..._done(target), 'target': target};
  }

  Map<String, Object?> _setMtime() {
    final path = vaultPath(args['path']);
    final seconds = args['time'] as int? ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
    if (seconds < 0) throw ApiError(ResultCode.invalidArgs, 'Timestamp must be >= 0');
    _existing(path);
    final rc = ve.setLastModified(job.volume, path, seconds);
    if (rc == veErrUnsupported) {
      throw ApiError(ResultCode.forbidden, 'This vault format does not support setting modification times');
    }
    if (rc != veOk) throw ApiError(ResultCode.error, 'Cannot set modification time on "/$path" (code $rc)');
    return {..._done('Updated modification time of "/$path"'), 'modified': seconds};
  }

  Map<String, Object?> _checkMounted() {
    final format = ve.containerFormat(job.volume);
    if (format >= 10) {
      final fvFormat = format == 10 ? veFvGocryptfs : (format == 11 ? veFvCryptomator : veFvCryfs);
      final repair = args['repair'] == true;
      final (rc, raw) = ve.fvCheckOrRepair(
        repair: repair,
        format: fvFormat,
        root: args['container_path'] as String? ?? '',
        sessionVol: job.volume,
        localStateDir: folderVaultStateDir(),
        tempDir: Directory.systemTemp.path,
        opId: job.opId,
      );
      if (rc != veOk || raw == null) {
        throw ApiError(ResultCode.error, 'Folder vault check failed (code $rc)');
      }
      final report = parseFolderVaultReport(raw, repair: repair) ??
          (throw ApiError(ResultCode.error, 'Malformed folder vault check report'));
      return {
        ..._done(report['message'] as String? ?? 'Done'),
        'report': report,
      };
    }
    final repair = args['repair'] == true;
    if (repair) {
      final (rc, ok) = ve.repairCheckMounted(job.volume, job.opId);
      if (rc != veOk) throw ApiError(ResultCode.error, 'Filesystem check/repair failed (code $rc)');
      return {
        'result_code': (ok ? ResultCode.ok : ResultCode.error).wire,
        'result_message': ok ? 'Filesystem is clean or repaired' : 'Filesystem has unfixed errors',
        'healthy': ok,
      };
    }
    final (rc, code) = ve.repairDiagnoseMounted(job.volume, job.opId);
    if (rc != veOk) throw ApiError(ResultCode.error, 'Filesystem diagnosis failed (code $rc)');
    final healthy = code == 0;
    return {
      'result_code': (healthy ? ResultCode.ok : ResultCode.error).wire,
      'result_message': switch (code) {
        0 => 'Filesystem is healthy',
        2 => 'Filesystem is dirty (run check --repair)',
        _ => 'Diagnosis code $code',
      },
      'diagnosis_code': code,
      'healthy': healthy,
    };
  }

  Map<String, Object?> _archiveScan() {
    final path = vaultPath(args['path']);
    _existing(path);
    final passphrase = args['passphrase'] as String?;
    final (rc, raw) = ve.archiveScan(job.volume, path, passphrase);
    if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive scan failed (code $rc)');
    final record = parseArchiveRecord(raw, withEntries: true) ??
        (throw ApiError(ResultCode.error, 'Malformed archive record'));
    if (record['status'] != 0) {
      throw ApiError(
        record['status'] == 2 || record['status'] == 3 ? ResultCode.authFail : ResultCode.error,
        (record['message'] as String).isNotEmpty ? record['message'] as String : 'Archive error (status ${record['status']})',
      );
    }
    return {..._done('${record['count']} entries'), ...record};
  }

  Map<String, Object?> _archiveExtract() {
    final path = vaultPath(args['path']);
    _existing(path);
    final dest = args['dest'] as String? ?? '';
    final toHost = args['dest_is_host'] == true;
    final subPath = args['sub_path'] as String?;
    final passphrase = args['passphrase'] as String?;
    final destVol = toHost ? -1 : job.volume;
    final destPath = toHost ? dest : vaultPath(dest);
    if (toHost && !p.isAbsolute(destPath)) {
      throw ApiError(ResultCode.invalidArgs, 'Host destination must be absolute');
    }
    ve.opRegister(job.opId, veOpExport);
    try {
      final (rc, raw) = ve.archiveExtractAll(
        srcVol: job.volume,
        srcPath: path,
        passphrase: passphrase,
        subPath: subPath,
        destVol: destVol,
        destDir: destPath,
        opId: job.opId,
      );
      if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive extract failed (code $rc)');
      final record = parseArchiveRecord(raw) ??
          (throw ApiError(ResultCode.error, 'Malformed archive record'));
      if (record['status'] != 0) {
        throw ApiError(
          record['status'] == 2 || record['status'] == 3 ? ResultCode.authFail : ResultCode.error,
          (record['message'] as String).isNotEmpty ? record['message'] as String : 'Extract error (status ${record['status']})',
        );
      }
      return {..._done('Extracted ${record['count']} files'), ...record};
    } finally {
      ve.opUnregister(job.opId);
    }
  }

  Map<String, Object?> _archiveCreate() {
    final rawSources = (args['sources'] as List<Object?>? ?? const []).cast<String>();
    if (rawSources.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Give at least one vault source');
    final dest = args['dest'] as String? ?? '';
    final toHost = args['dest_is_host'] == true;
    final format = args['format'] as int? ?? inferArchiveFormatFromPath(dest) ?? 0;
    final passphrase = args['passphrase'] as String?;
    final encryptNames = args['encrypt_filenames'] == true;
    final level = args['compression_level'] as int? ?? -1;
    final splitSize = args['split_size'] as int? ?? 0;

    final srcPaths = <String>[];
    final entryNames = <String>[];
    final mtimes = <int>[];
    void addVaultEntry(String vpath, String relName, int depth) {
      final e = _existing(vpath);
      if (e.isDir) {
        if (depth > _maxDepth) return;
        for (final child in fs.list(vpath).entries) {
          addVaultEntry(joinVault(vpath, child.name), joinVault(relName, child.name), depth + 1);
        }
      } else {
        srcPaths.add(vpath);
        entryNames.add(relName);
        mtimes.add(e.modified);
      }
    }

    for (final s in rawSources) {
      final vp = vaultPath(s);
      addVaultEntry(vp, nameOfVault(vp), 0);
    }
    if (srcPaths.isEmpty) throw ApiError(ResultCode.invalidArgs, 'No files matched in the given vault paths');
    ve.opRegister(job.opId, veOpImport);
    try {
      final (rc, raw) = ve.archiveCreate(
        srcVol: job.volume,
        srcPaths: srcPaths,
        entryNames: entryNames,
        modifiedSecs: mtimes,
        destVol: toHost ? -1 : job.volume,
        destPath: toHost ? dest : vaultPath(dest),
        format: format,
        passphrase: passphrase,
        encryptFilenames: encryptNames,
        compressionLevel: level,
        splitSize: splitSize,
        tempDir: Directory.systemTemp.path,
        opId: job.opId,
      );
      if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive create failed (code $rc)');
      final record = parseArchiveRecord(raw) ??
          (throw ApiError(ResultCode.error, 'Malformed archive record'));
      if (record['status'] != 0) {
        throw ApiError(
          ResultCode.error,
          (record['message'] as String).isNotEmpty ? record['message'] as String : 'Create error (status ${record['status']})',
        );
      }
      return {..._done('Created archive (${record['count']} file(s))'), ...record};
    } finally {
      ve.opUnregister(job.opId);
    }
  }

  // ── import ──

  Future<Map<String, Object?>> _import() async {
    final sources = (args['sources'] as List<Object?>? ?? const []).cast<String>();
    if (sources.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Nothing to import');
    final rawDest = args['dest'];
    final dest = vaultPath(rawDest);
    final asFolder = dest.isEmpty || (rawDest as String).endsWith('/');
    final deleteSource = args['delete_source'] == true;
    final skipExisting = args['skip_existing'] == true;
    final dryRun = args['dry_run'] == true;
    final verify = args['verify'] == true;
    final single = sources.length == 1;
    final tally = _Tally();
    final files = <_Transfer>[];
    final emptyDirs = <String>[];

    final types = <String, FileSystemEntityType>{};
    for (final source in sources) {
      final type = types[source] = FileSystemEntity.typeSync(source);
      if (type == FileSystemEntityType.notFound) {
        throw ApiError(ResultCode.invalidArgs, 'No such file or folder: $source');
      }
      if (type != FileSystemEntityType.file && type != FileSystemEntityType.directory) {
        throw ApiError(ResultCode.invalidArgs, 'Not a regular file or folder: $source');
      }
    }
    final destEntry = fs.stat(dest);
    final destIsFile = destEntry != null && !destEntry.isDir;
    if (destIsFile && (!single || asFolder || types.values.single == FileSystemEntityType.directory)) {
      throw ApiError(ResultCode.invalidArgs, '"/$dest" is a file, not a folder');
    }

    void walk(String hostDir, String target, String relative, int depth) {
      final List<FileSystemEntity> children;
      try {
        children = Directory(hostDir).listSync(followLinks: false)..sort((a, b) => a.path.compareTo(b.path));
      } on FileSystemException catch (error) {
        tally.fail(hostDir, 'Cannot read the folder: ${error.osError?.message ?? error.message}');
        return;
      }
      if (children.isEmpty && pattern == null && relative.isNotEmpty) emptyDirs.add(target);
      for (final child in children) {
        final name = p.basename(child.path);
        final rel = joinVault(relative, name);
        if (_excluded(rel)) {
          if (child is! Directory) tally.skipped++;
        } else if (child is Link) {
          tally.skipped++;
        } else if (name.contains('\\') && fs.caseInsensitive) {
          tally.fail(rel, 'FAT does not allow "\\" in names');
        } else if (child is Directory) {
          if (recursive && depth < _maxDepth) walk(child.path, joinVault(target, name), rel, depth + 1);
        } else if (FileStat.statSync(child.path).type != FileSystemEntityType.file || !_matches(rel)) {
          // Sockets, pipes and devices are not files: reading a pipe would block forever.
          tally.skipped++;
        } else {
          files.add((host: child.path, vault: joinVault(target, name), relative: rel));
        }
      }
    }

    for (final source in sources) {
      final name = p.basename(source);
      if (types[source] == FileSystemEntityType.file) {
        final target = single && !asFolder && destEntry?.isDir != true ? dest : joinVault(dest, name);
        if (_excluded(name) || !_matches(name)) {
          tally.skipped++;
        } else {
          files.add((host: source, vault: vaultPath(target), relative: name));
        }
      } else {
        // One folder: its contents go into the destination. Several: each keeps its name.
        walk(source, single ? dest : vaultPath(joinVault(dest, name)), '', 0);
      }
    }

    tally.matched = files.length;
    // Two host names can be one name on FAT.
    final claimed = <String>{};
    final wiped = <String>[];
    final planned = <Map<String, String>>[];
    ve.opRegister(job.opId, veOpImport);
    try {
      var done = 0;
      for (final file in files) {
        await _checkpoint();
        var target = file.vault;
        if (claimed.contains(fs.key(target))) {
          final parent = parentOfVault(target);
          final taken = {for (final other in claimed) nameOfVault(other)};
          target = joinVault(parent, uniqueName(nameOfVault(target), taken, fs.key));
          tally.notes.add('${file.relative} was renamed to ${nameOfVault(target)} (same name but for letter case)');
        }
        claimed.add(fs.key(target));
        if (dryRun) {
          final existing = fs.lookup(target);
          if (existing != null && existing.isDir) {
            tally.fail(file.relative, 'A folder is in the way');
          } else if (existing != null && skipExisting) {
            tally.skipped++;
            planned.add({'action': 'skip', 'source': file.relative, 'dest': '/$target'});
          } else {
            tally.succeeded++;
            planned.add({
              'action': existing == null ? 'import' : 'replace',
              'source': file.relative,
              'dest': '/$target',
              if (deleteSource) 'delete_source': 'true',
            });
          }
          continue;
        }
        _progress(done++, files.length, file.relative);
        try {
          _importOne(
            file,
            target,
            deleteSource: deleteSource,
            skipExisting: skipExisting,
            verify: verify,
            tally: tally,
            wiped: wiped,
          );
        } on ApiError catch (error) {
          if (error.code == ResultCode.notMounted) rethrow;
          tally.fail(file.relative, error.message);
        } on FileSystemException catch (error) {
          tally.fail(file.relative, error.osError?.message ?? error.message);
        }
      }
      if (!dryRun) {
        for (final dir in emptyDirs) {
          try {
            fs.makeDirs(dir);
          } on ApiError catch (error) {
            tally.fail(dir, error.message);
          }
        }
      }
    } finally {
      ve.opUnregister(job.opId);
    }
    return {
      ...tally.reply(dryRun ? 'would be imported' : 'imported'),
      if (dryRun) 'dry_run': true,
      if (dryRun) 'plan': planned,
    };
  }

  void _importOne(
    _Transfer file,
    String target, {
    required bool deleteSource,
    required bool skipExisting,
    required bool verify,
    required _Tally tally,
    required List<String> wiped,
  }) {
    if (target.isEmpty) throw ApiError(ResultCode.invalidArgs, 'No file name');
    final existing = fs.lookup(target);
    if (existing != null && existing.isDir) throw ApiError(ResultCode.error, 'A folder is in the way');
    if (existing != null && skipExisting) {
      tally.skipped++;
      return;
    }
    fs.makeDirs(parentOfVault(target));

    final before = FileStat.statSync(file.host);
    final expected = (deleteSource || verify) ? _digestHost(file.host) : null;

    // Over an existing file, write next to it first: a failed import must not destroy the old version.
    final writeTo = existing == null ? target : joinVault(parentOfVault(target), _tempName());
    if (ve.importFile(job.volume, writeTo, file.host, job.opId) != veOk) {
      // ext4 and NTFS leave the truncated file behind when the volume fills up. It is ours: nothing was there.
      if (fs.stat(writeTo)?.isDir == false) ve.deleteFile(job.volume, writeTo);
      if (cancelled) throw ApiError(ResultCode.error, 'Cancelled');
      throw ApiError(ResultCode.error, 'Could not write it (name not allowed here, or the vault is full?)');
    }
    if (writeTo != target) {
      final old = joinVault(parentOfVault(target), existing!.name);
      if (ve.deleteFile(job.volume, old) != veOk || ve.renameFile(job.volume, writeTo, target) != veOk) {
        throw ApiError(ResultCode.error, 'Imported as "${nameOfVault(writeTo)}" but could not replace the old file');
      }
    }
    fs.remember(target, VaultEntry(nameOfVault(target), isDir: false, size: before.size));
    final matches = (deleteSource || verify) ? _sameBytes(expected, _digestVault(target)) : true;
    if (verify && !matches) {
      tally.fail(file.relative, 'Verification failed: the copy in the vault does not match the source');
      return;
    }
    tally.succeeded++;

    if (!deleteSource) return;
    final reason = _whyKeep(file.host);
    if (reason != null) {
      tally.notes.add('${file.relative} was not deleted: $reason');
    } else if (!matches) {
      tally.notes.add('${file.relative} was not deleted: the copy in the vault does not match it');
    } else {
      final after = FileStat.statSync(file.host);
      if (after.size != before.size || after.modified != before.modified) {
        tally.notes.add('${file.relative} was not deleted: it changed while being imported');
      } else {
        _wipe(file.host);
      }
    }
  }

  /// Why a source file must survive `delete_source`, or null.
  String? _whyKeep(String host) {
    if (FileSystemEntity.typeSync(host, followLinks: false) == FileSystemEntityType.link) {
      return 'it is a symbolic link';
    }
    return _openVaultHolding(host) == null ? null : 'it is part of an open vault';
  }

  /// The unlocked vault that the host path [path] is, or lies inside; null if none.
  String? _openVaultHolding(String path) {
    if (FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound) {
      for (final container in job.openContainers) {
        if (FileSystemEntity.identicalSync(container, path)) return container;
      }
    }
    // Compare through resolved links: resolve the closest ancestor that exists.
    var existing = p.normalize(p.absolute(path));
    final missing = <String>[];
    while (FileSystemEntity.typeSync(existing) == FileSystemEntityType.notFound && p.dirname(existing) != existing) {
      missing.insert(0, p.basename(existing));
      existing = p.dirname(existing);
    }
    try {
      existing = FileSystemEntity.typeSync(existing) == FileSystemEntityType.directory
          ? Directory(existing).resolveSymbolicLinksSync()
          : File(existing).resolveSymbolicLinksSync();
    } on FileSystemException {
      // Keep the unresolved form.
    }
    final resolved = p.joinAll([existing, ...missing]);
    for (final folder in job.openFolders) {
      if (p.equals(folder, resolved) || p.isWithin(folder, resolved)) return folder;
    }
    return null;
  }

  Uint8List _digestHost(String path) {
    final handle = ve.hashBegin(1 << veHashSha256);
    final file = File(path).openSync();
    try {
      final buffer = Uint8List(_chunk);
      while (true) {
        final read = file.readIntoSync(buffer);
        if (read <= 0) break;
        ve.hashUpdate(handle, Uint8List.sublistView(buffer, 0, read));
      }
      return ve.hashFinish(handle, veHashSha256).$2 ?? (throw ApiError(ResultCode.error, 'Hashing failed'));
    } finally {
      ve.hashFree(handle);
      file.closeSync();
    }
  }

  Uint8List? _digestVault(String path) {
    final size = ve.fileSize(job.volume, path);
    if (size < 0) return null;
    final handle = ve.hashBegin(1 << veHashSha256);
    try {
      var offset = 0;
      while (offset < size) {
        final (rc, bytes) = ve.readFileChunk(job.volume, path, offset, min(_chunk, size - offset));
        if (rc != veOk || bytes == null || bytes.isEmpty) return null;
        ve.hashUpdate(handle, bytes);
        offset += bytes.length;
      }
      return ve.hashFinish(handle, veHashSha256).$2;
    } finally {
      ve.hashFree(handle);
    }
  }

  static bool _sameBytes(Uint8List? a, Uint8List? b) {
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Overwrites with zeros, then deletes (as Android's SecureFileWipe).
  void _wipe(String path) {
    final file = File(path).openSync(mode: FileMode.writeOnlyAppend);
    try {
      var left = file.lengthSync();
      file.setPositionSync(0);
      final zeros = Uint8List(64 * 1024);
      while (left > 0) {
        final count = min(left, zeros.length);
        file.writeFromSync(zeros, 0, count);
        left -= count;
      }
      file.flushSync();
    } finally {
      file.closeSync();
    }
    File(path).deleteSync();
  }

  // ── export ──

  Future<Map<String, Object?>> _export() async {
    final source = vaultPath(args['source']);
    final dest = args['dest'] as String? ?? '';
    if (!p.isAbsolute(dest)) throw ApiError(ResultCode.invalidArgs, 'The destination must be an absolute path');
    final asFolder = args['dest_is_dir'] == true;
    final skipExisting = args['skip_existing'] == true;
    final dryRun = args['dry_run'] == true;
    final verify = args['verify'] == true;
    final entry = _existing(source);
    final tally = _Tally();
    final files = <({String host, String vault, String relative, int modified})>[];
    final emptyDirs = <String>[];
    var truncated = false;
    final windows = Platform.isWindows;
    String hostKey(String name) => windows ? name.toLowerCase() : name;

    if (!entry.isDir) {
      var target = dest;
      if (asFolder || Directory(dest).existsSync()) {
        final safe = safeHostName(entry.name, windows: windows) ??
            (throw ApiError(ResultCode.error, 'The name "${entry.name}" cannot be used on this system'));
        target = p.join(dest, safe);
      }
      if (_excluded(entry.name) || !_matches(entry.name)) {
        tally.skipped++;
      } else {
        files.add((host: target, vault: source, relative: entry.name, modified: entry.modified));
      }
    } else {
      if (FileSystemEntity.typeSync(dest) == FileSystemEntityType.file) {
        throw ApiError(ResultCode.invalidArgs, 'The destination is a file: $dest');
      }
      void walk(String dir, String hostDir, String relative, int depth) {
        final listing = fs.list(dir);
        truncated |= listing.truncated;
        tally.skipped += fs.links(dir).length;
        // mkfs puts an empty lost+found on ext volumes; recreating it on the host would be noise.
        if (listing.entries.isEmpty && pattern == null && relative.isNotEmpty && relative != 'lost+found') {
          emptyDirs.add(hostDir);
        }
        final taken = <String>{};
        for (final child in listing.entries) {
          final rel = joinVault(relative, child.name);
          if (_excluded(rel)) {
            if (!child.isDir) tally.skipped++;
            continue;
          }
          var name = safeHostName(child.name, windows: windows);
          if (name == null) {
            tally.fail(rel, 'The name cannot be used on this system');
            continue;
          }
          name = uniqueName(name, taken, hostKey);
          taken.add(hostKey(name));
          final host = p.join(hostDir, name);
          if (child.isDir) {
            if (recursive && depth < _maxDepth) walk(joinVault(dir, child.name), host, rel, depth + 1);
          } else if (_matches(rel)) {
            files.add((host: host, vault: joinVault(dir, child.name), relative: rel, modified: child.modified));
          } else {
            tally.skipped++;
          }
        }
      }

      walk(source, dest, '', 0);
    }

    tally.matched = files.length;
    if (truncated) tally.notes.add('A folder holds more entries than the engine lists; some were not exported');
    final planned = <Map<String, String>>[];
    ve.opRegister(job.opId, veOpExport);
    try {
      var done = 0;
      for (final file in files) {
        await _checkpoint();
        if (dryRun) {
          if (_openVaultHolding(file.host) != null) {
            tally.fail(file.relative, 'Refusing to write into an open vault');
          } else if (FileSystemEntity.typeSync(file.host) == FileSystemEntityType.directory) {
            tally.fail(file.relative, 'A folder is in the way');
          } else if (skipExisting && FileSystemEntity.typeSync(file.host) != FileSystemEntityType.notFound) {
            tally.skipped++;
            planned.add({'action': 'skip', 'source': '/${file.vault}', 'dest': file.host});
          } else {
            tally.succeeded++;
            planned.add({
              'action': FileSystemEntity.typeSync(file.host) == FileSystemEntityType.notFound ? 'export' : 'replace',
              'source': '/${file.vault}',
              'dest': file.host,
            });
          }
          continue;
        }
        _progress(done++, files.length, file.relative);
        try {
          if (_openVaultHolding(file.host) != null) {
            tally.fail(file.relative, 'Refusing to write into an open vault');
          } else if (FileSystemEntity.typeSync(file.host) == FileSystemEntityType.directory) {
            tally.fail(file.relative, 'A folder is in the way');
          } else if (skipExisting && FileSystemEntity.typeSync(file.host) != FileSystemEntityType.notFound) {
            tally.skipped++;
          } else {
            final expected = verify ? _digestVault(file.vault) : null;
            _exportOne(file.vault, file.host, file.modified);
            if (verify && !_sameBytes(expected, _digestHost(file.host))) {
              tally.fail(file.relative, 'Verification failed: exported file does not match the vault copy');
            } else {
              tally.succeeded++;
            }
          }
        } on ApiError catch (error) {
          tally.fail(file.relative, error.message);
        } on FileSystemException catch (error) {
          tally.fail(file.relative, error.osError?.message ?? error.message);
        }
      }
      if (!dryRun) {
        for (final dir in emptyDirs) {
          if (_openVaultHolding(dir) == null) Directory(dir).createSync(recursive: true);
        }
        if (entry.isDir && files.isEmpty && pattern == null && _openVaultHolding(dest) == null) {
          Directory(dest).createSync(recursive: true);
        }
      }
    } finally {
      ve.opUnregister(job.opId);
    }
    return {
      ...tally.reply(dryRun ? 'would be exported' : 'exported'),
      if (dryRun) 'dry_run': true,
      if (dryRun) 'plan': planned,
    };
  }

  void _exportOne(String vaultFile, String host, int modified) {
    final parent = p.dirname(host);
    Directory(parent).createSync(recursive: true);
    final temp = p.join(parent, _tempName());
    try {
      if (ve.exportFile(job.volume, vaultFile, temp, job.opId) != veOk) {
        throw ApiError(ResultCode.error, cancelled ? 'Cancelled' : 'Could not export it');
      }
      if (modified > 0) {
        try {
          File(temp).setLastModifiedSync(DateTime.fromMillisecondsSinceEpoch(modified * 1000));
        } on FileSystemException {
          // Some filesystems do not allow it.
        }
      }
      File(temp).renameSync(host);
    } finally {
      final leftover = File(temp);
      if (leftover.existsSync()) leftover.deleteSync();
    }
  }
}

/// A vault entry's name as a host file name, or null when it cannot be used safely. Names inside a vault are
/// not trusted: a crafted volume can hold "..", separators or (on Windows) device names.
String? safeHostName(String name, {required bool windows}) {
  if (name.isEmpty || name == '.' || name == '..' || name.contains('/') || name.contains('\x00')) return null;
  if (!windows) return name;
  if (name.contains('\\')) return null;
  var safe = name.replaceAll(RegExp(r'[<>:"|?*\x00-\x1f]'), '_');
  safe = safe.replaceFirstMapped(RegExp(r'[. ]+$'), (m) => '_' * m[0]!.length);
  final device = RegExp(r'^(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³])\s*(\..*)?$', caseSensitive: false);
  return device.hasMatch(safe) ? '_$safe' : safe;
}
