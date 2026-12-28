/// The background process that holds unlocked vaults. Keys live in the engine inside this process; every
/// command-line invocation is a short-lived client of it.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:ve_engine/ve_native.dart';

import 'operations.dart';
import 'paths.dart';
import 'protocol.dart';
import 'transport.dart';
import 'vault_fs.dart';

const defaultAutoLock = Duration(minutes: 15);

/// Runs the agent until it is told to stop, a signal arrives, or it has been empty for a while.
/// Returns at once when another agent already runs.
Future<void> runAgent() async {
  final endpoint = Endpoint(runtimeDir())..prepare();
  final lockFile = File(endpoint.lockFile).openSync(mode: FileMode.append);
  try {
    lockFile.lockSync(FileLock.exclusive);
  } on FileSystemException {
    lockFile.closeSync();
    stderr.writeln('An agent is already running');
    return;
  }
  try {
    final ve = VeNative.open();
    _reserveStandardDescriptors(ve);
    await _Agent(endpoint, ve).serve();
  } finally {
    lockFile.closeSync();
  }
}

/// A detached process may have no descriptors 0-2. A container opened afterwards would get one of them, and
/// anything in a native library that prints would then write into the container. Fill them with the null device.
void _reserveStandardDescriptors(VeNative ve) {
  final nullDevice = Platform.isWindows ? 'NUL' : '/dev/null';
  while (true) {
    final fd = ve.openFile(nullDevice, writable: true);
    if (fd < 0) return;
    if (fd > 2) {
      ve.closeFd(fd);
      return;
    }
  }
}

// Top level, so that what the isolate captures is exactly what is passed in.
Future<Map<String, Object?>> _unlockInWorker(UnlockJob job) => Isolate.run(() => runUnlock(job));
Future<Map<String, Object?>> _runInWorker(Job job, SendPort events) => Isolate.run(() => runJob(job, events));
Future<void> _lockInWorker(String enginePath, int volume) => Isolate.run(() => VeNative.open(enginePath).lock(volume));
Future<(int, int, String)> _mountInWorker(
  String enginePath,
  int volume,
  String mountPoint,
  bool readOnly,
  String label,
  String? subPath,
) =>
    Isolate.run(() {
      final ve = VeNative.open(enginePath);
      final (rc, id) = ve.mount(volume, mountPoint, readOnly: readOnly, volumeName: label, subPath: subPath);
      return (rc, id, rc == veOk ? '' : ve.mountLastError());
    });
Future<(int, String)> _unmountInWorker(String enginePath, int mountId, bool force) => Isolate.run(() {
      final ve = VeNative.open(enginePath);
      final rc = ve.unmount(mountId, force: force);
      return (rc, rc == veOk ? '' : ve.mountLastError());
    });
Future<int> _writeChunkInWorker(String enginePath, int volume, String path, int offset, Uint8List data) =>
    Isolate.run(() => VeNative.open(enginePath).writeFileChunk(volume, path, offset, data));
Future<int> _finishWriteInWorker(String enginePath, int volume, String path, bool isFolder) => Isolate.run(() {
      final ve = VeNative.open(enginePath);
      return isFolder ? ve.fvFinishWrite(volume, path) : veOk;
    });
Future<void> _deleteTempInWorker(String enginePath, int volume, String path) => Isolate.run(() {
      final ve = VeNative.open(enginePath);
      if (ve.fileSize(volume, path) >= 0) ve.deleteFile(volume, path);
    });

class _RunningJob {
  _RunningJob(this.opId);

  final int opId;
  SendPort? cancelPort;
  bool cancelled = false;

  void cancel(VeNative ve) {
    cancelled = true;
    cancelPort?.send(true);
    ve.opCancel(opId);
  }
}

class _Session {
  _Session({
    required this.name,
    required this.path,
    required this.isFolder,
    required this.volume,
    required this.format,
    required this.readOnly,
    required this.caseInsensitive,
    required this.autoLock,
  });

  final String name;
  final String path;
  final bool isFolder;
  final int volume;
  final String format;
  final bool readOnly;
  final bool caseInsensitive;
  final Duration? autoLock;

  DateTime lastUsed = DateTime.now();
  final jobs = <_RunningJob>{};

  /// Changes run one at a time: the queue's tail.
  Future<void> writeQueue = Future.value();

  /// Set once locking starts; completes when the vault is locked.
  Completer<void>? locking;
  Completer<void>? _idle;

  /// Active OS mounts backed by this session: mountId -> metadata.
  final mounts = <int, ({String subPath, String mountPoint, bool readOnly})>{};

  Future<void> get idle => jobs.isEmpty ? Future.value() : (_idle ??= Completer<void>()).future;

  void finished(_RunningJob job) {
    jobs.remove(job);
    lastUsed = DateTime.now();
    if (jobs.isEmpty) {
      _idle?.complete();
      _idle = null;
    }
  }
}

class _Agent {
  _Agent(this.endpoint, this.ve);

  final Endpoint endpoint;
  final VeNative ve;
  late final Uint8List key;

  final sessions = <int, _Session>{};

  /// Unlocks in progress: slot -> the path and name it will take.
  final pending = <int, ({String path, String name})>{};
  final _stopped = Completer<void>();
  ServerSocket? server;
  Timer? ticker;
  int connections = 0;
  int nextOpId = 1;
  DateTime lastActivity = DateTime.now();
  bool stopping = false;

  Duration get _idleExit =>
      Duration(seconds: int.tryParse(Platform.environment['VE_CLI_IDLE_SECONDS'] ?? '') ?? 30);

  Future<void> serve() async {
    key = endpoint.createKey();
    final listening = server = await endpoint.listen();
    listening.listen((socket) => unawaited(_serve(socket)));
    for (final signal in [ProcessSignal.sigint, ProcessSignal.sigterm, ProcessSignal.sighup]) {
      try {
        signal.watch().listen((_) => unawaited(stop()), onError: (_) {});
      } on Object {
        // Windows delivers only some of these.
      }
    }
    ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    await _stopped.future;
  }

  void _tick() {
    _reapEndedMounts();
    final now = DateTime.now();
    for (final session in sessions.values.toList()) {
      final limit = session.autoLock;
      // Never auto-lock out from under a live OS mount.
      if (limit != null &&
          session.jobs.isEmpty &&
          session.mounts.isEmpty &&
          now.difference(session.lastUsed) >= limit) {
        unawaited(_lock(session, force: false));
      }
    }
    if (sessions.isEmpty && pending.isEmpty && connections == 0 && now.difference(lastActivity) >= _idleExit) {
      unawaited(stop());
    }
  }

  void _reapEndedMounts() {
    if (sessions.values.every((s) => s.mounts.isEmpty)) return;
    final live = <int, bool>{for (final m in ve.listMounts()) m.id: m.ended};
    for (final session in sessions.values) {
      for (final entry in session.mounts.entries.toList()) {
        final ended = live[entry.key];
        if (ended == null || ended) {
          if (ended == true) unawaited(_unmountInWorker(ve.libraryPath, entry.key, true));
          session.mounts.remove(entry.key);
          session.lastUsed = DateTime.now();
          _removeEmptyMountDir(entry.value.mountPoint);
        }
      }
    }
  }

  /// Locks everything and ends [serve].
  Future<void> stop() async {
    if (stopping) return;
    stopping = true;
    ticker?.cancel();
    await server?.close();
    for (final slot in pending.keys) {
      ve.requestCancelUnlock(slot);
    }
    try {
      await Future.wait([for (final session in sessions.values.toList()) _lock(session, force: true)]);
    } finally {
      endpoint.removeFiles();
      _stopped.complete();
    }
  }

  Future<void> _serve(Socket socket) async {
    connections++;
    final channel = MessageChannel(socket, maxLineBytes: 4096);
    try {
      final trusted = await authenticateClient(channel, key).timeout(const Duration(seconds: 10));
      if (!trusted) return;
      channel.maxLineBytes = 4 << 20;
      while (true) {
        final request = await channel.next();
        if (request == null) break;
        lastActivity = DateTime.now();
        final reply = await _answer(request, channel);
        channel.send({'id': request['id'], ...reply});
        if (request['command'] == Commands.shutdown) {
          await channel.close();
          await stop();
          break;
        }
      }
    } on TimeoutException {
      // The peer never authenticated.
    } finally {
      connections--;
      lastActivity = DateTime.now();
      await channel.close();
    }
  }

  Future<Map<String, Object?>> _answer(Map<String, Object?> request, MessageChannel channel) async {
    try {
      final command = request['command'];
      final args = request['args'] as Map<String, Object?>? ?? const {};
      if (stopping && command != Commands.shutdown) {
        throw ApiError(ResultCode.error, 'The agent is shutting down; try again');
      }
      switch (command) {
        case Commands.status:
          return _status();
        case Commands.unlock:
          return await _unlock(args, channel);
        case Commands.lock:
          return args['all'] == true
              ? await _lockAll(force: args['force'] == true)
              : await _lockOne(args);
        case Commands.emergencyLock || Commands.shutdown:
          return await _lockAll(force: true);
        case Commands.mount:
          return await _mount(args);
        case Commands.unmount:
          return await _unmount(args);
        case Commands.listMounts:
          return _listMounts();
        case Commands.writeFile:
          return await _writeFileRaw(_find(args), {...args, '_request_id': request['id']}, channel);
        case Commands.listDir ||
            Commands.stat ||
            Commands.vaultInfo ||
            Commands.readFile ||
            Commands.exportFile ||
            Commands.readSymlink ||
            Commands.archiveScan:
          return await _operate(
            _find(args),
            command as String,
            args,
            channel,
            writes: false,
            requestId: request['id'],
          );
        case Commands.exportFolder:
          return await _operate(_find(args), Commands.exportFile, args, channel, writes: false);
        case Commands.importFile || Commands.importFolder:
          return await _operate(_find(args), Commands.importFile, args, channel, writes: true);
        case Commands.makeDir ||
            Commands.delete ||
            Commands.rename ||
            Commands.copy ||
            Commands.createSymlink ||
            Commands.setMtime ||
            Commands.checkMounted ||
            Commands.archiveExtract ||
            Commands.archiveCreate:
          return await _operate(
            _find(args),
            command as String,
            args,
            channel,
            writes: command != Commands.checkMounted &&
                !(command == Commands.archiveExtract && args['dest_is_host'] == true) &&
                !(command == Commands.archiveCreate && args['dest_is_host'] == true),
          );
        default:
          throw ApiError(ResultCode.invalidArgs, 'Unknown command: $command');
      }
    } on ApiError catch (error) {
      return error.toMap();
    } on TypeError {
      return ApiError(ResultCode.invalidArgs, 'An argument has the wrong type or is missing').toMap();
    } on Object catch (error) {
      return ApiError(ResultCode.error, '$error').toMap();
    }
  }

  Map<String, Object?> _status() {
    _reapEndedMounts();
    final now = DateTime.now();
    final list = sessions.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    return {
      'result_code': ResultCode.ok.wire,
      'result_message': '${list.length} unlocked',
      'agent_pid': pid,
      'version': cliVersion,
      'vaults': [
        for (final s in list)
          {
            'name': s.name,
            'path': s.path,
            'format': s.format,
            'read_only': s.readOnly,
            'auto_lock_seconds': s.autoLock?.inSeconds ?? 0,
            'idle_seconds': s.jobs.isEmpty ? now.difference(s.lastUsed).inSeconds : 0,
            'busy': s.jobs.isNotEmpty,
            'mounts': [
              for (final m in s.mounts.entries)
                {'id': m.key, 'subpath': m.value.subPath, 'mount_point': m.value.mountPoint, 'read_only': m.value.readOnly},
            ],
          },
      ],
    };
  }

  /// A vault by its name, else by its path.
  _Session _find(Map<String, Object?> args) {
    final wanted = args['vault'];
    if (wanted is! String || wanted.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Which vault?');
    final open = sessions.values.where((s) => s.locking == null);
    for (final session in open) {
      if (session.name == wanted) return session;
    }
    final path = args['container_path'] as String? ?? (p.isAbsolute(wanted) ? wanted : null);
    if (path != null) {
      final canonical = canonicalPath(path);
      for (final session in open) {
        if (p.equals(session.path, canonical)) return session;
      }
    }
    throw ApiError(ResultCode.notMounted, 'Not unlocked: $wanted');
  }

  Future<Map<String, Object?>> _unlock(Map<String, Object?> args, MessageChannel channel) async {
    final isDevice = args['device'] == true;
    final compositeCarriers = (args['composite_carriers'] as List<Object?>? ?? const []).cast<String>();
    final isComposite = compositeCarriers.isNotEmpty;
    final requested = isComposite ? compositeCarriers.first : args['path'];
    if (requested is! String || requested.isEmpty) {
      throw ApiError(ResultCode.invalidArgs, 'A vault path or device is required');
    }
    if (!isDevice && !p.isAbsolute(requested)) {
      throw ApiError(ResultCode.invalidArgs, 'The vault path must be absolute');
    }
    final path = isDevice ? requested : canonicalPath(requested);
    var isFolder = false;
    if (!isDevice && !isComposite) {
      final type = FileSystemEntity.typeSync(path);
      if (type == FileSystemEntityType.notFound) throw ApiError(ResultCode.invalidArgs, 'No such file: $path');
      if (type != FileSystemEntityType.file && type != FileSystemEntityType.directory) {
        throw ApiError(ResultCode.invalidArgs, 'Only container files and vault folders can be unlocked here');
      }
      isFolder = type == FileSystemEntityType.directory;
    }
    final readOnly = args['read_only'] == true;
    final password = base64Decode(args['password'] as String? ?? '');
    final keyfiles = (args['keyfiles'] as List<Object?>? ?? const []).cast<String>();
    final hiddenPwRaw = args['hidden_password'] as String?;
    final hiddenPassword = hiddenPwRaw != null ? base64Decode(hiddenPwRaw) : null;
    final hiddenKeyfiles = (args['hidden_keyfiles'] as List<Object?>? ?? const []).cast<String>();
    final seconds = args['auto_lock'] as int? ?? defaultAutoLock.inSeconds;
    if (seconds < 0) throw ApiError(ResultCode.invalidArgs, 'auto_lock must be 0 (never) or positive');

    for (final session in sessions.values) {
      if (!p.equals(session.path, path)) continue;
      password.fillRange(0, password.length, 0);
      hiddenPassword?.fillRange(0, hiddenPassword.length, 0);
      if (session.locking != null) throw ApiError(ResultCode.busy, 'That vault is being locked; try again');
      if (session.readOnly && !readOnly) {
        throw ApiError(ResultCode.error, 'Already unlocked read-only as "${session.name}"; lock it first');
      }
      return {
        'result_code': ResultCode.ok.wire,
        'result_message': 'Already unlocked as "${session.name}"',
        'name': session.name,
        'format': session.format,
        'read_only': session.readOnly,
        'already_unlocked': true,
      };
    }
    if (pending.values.any((u) => p.equals(u.path, path))) {
      throw ApiError(ResultCode.busy, 'That vault is being unlocked already');
    }

    final name = _chooseName(args['name'] as String?, path, isFolder);
    var slot = 0;
    while (sessions.containsKey(slot) || pending.containsKey(slot)) {
      slot++;
    }
    if (slot >= ve.maxVolumes) {
      throw ApiError(ResultCode.error, 'Already ${ve.maxVolumes} vaults unlocked; lock one first');
    }

    final stateDir = folderVaultStateDir();
    if (isFolder) Directory(stateDir).createSync(recursive: true);
    final job = UnlockJob(
      enginePath: ve.libraryPath,
      path: path,
      isFolder: isFolder,
      isDevice: isDevice,
      partitionOffsetHint: args['partition_offset_hint'] as int? ?? -1,
      volume: slot,
      password: password,
      pim: args['pim'] as int? ?? 0,
      cipherId: args['cipher_id'] as int? ?? 255,
      hashId: args['hash_id'] as int? ?? 255,
      keyfiles: keyfiles,
      readOnly: readOnly,
      stateDir: stateDir,
      hiddenPassword: hiddenPassword,
      hiddenPim: args['hidden_pim'] as int? ?? 0,
      hiddenCipherId: args['hidden_cipher_id'] as int? ?? 255,
      hiddenHashId: args['hidden_hash_id'] as int? ?? 255,
      hiddenKeyfiles: hiddenKeyfiles,
      compositeCarriers: isComposite ? [for (final c in compositeCarriers) canonicalPath(c)] : const [],
    );
    pending[slot] = (path: path, name: name);
    var waiting = true;
    // The user gave up (Ctrl-C): stop the key derivation.
    unawaited(channel.closed.then((_) {
      if (waiting) ve.requestCancelUnlock(slot);
    }));
    try {
      final result = await _unlockInWorker(job);
      waiting = false;
      if (result['result_code'] != ResultCode.ok.wire) return result;
      // Let a disconnect that happened meanwhile be seen.
      await Future<void>.delayed(Duration.zero);
      if (channel.isClosed || stopping) {
        await _lockInWorker(ve.libraryPath, slot);
        throw ApiError(ResultCode.error, 'Unlock cancelled');
      }
      sessions[slot] = _Session(
        name: name,
        path: path,
        isFolder: job.isFolder,
        volume: slot,
        format: result['format'] as String,
        readOnly: readOnly,
        caseInsensitive: result['case_insensitive'] == true,
        autoLock: seconds == 0 ? null : Duration(seconds: seconds),
      );
      return {
        'result_code': ResultCode.ok.wire,
        'result_message': 'Unlocked as "$name"',
        'name': name,
        'format': result['format'],
        'read_only': readOnly,
        'auto_lock_seconds': seconds,
      };
    } finally {
      waiting = false;
      password.fillRange(0, password.length, 0);
      hiddenPassword?.fillRange(0, hiddenPassword.length, 0);
      pending.remove(slot);
    }
  }

  String _chooseName(String? requested, String path, bool isFolder) {
    final taken = {for (final s in sessions.values) s.name, for (final u in pending.values) u.name};
    if (requested != null) {
      if (requested.isEmpty || requested.contains('/') || requested.contains('\\')) {
        throw ApiError(ResultCode.invalidArgs, 'A vault name cannot be empty or contain slashes');
      }
      if (taken.contains(requested)) throw ApiError(ResultCode.invalidArgs, 'The name "$requested" is in use');
      return requested;
    }
    var base = isFolder ? p.basename(path) : p.basenameWithoutExtension(path);
    if (base.isEmpty || base.contains('/') || base.contains('\\')) base = 'vault';
    var name = base;
    for (var n = 2; taken.contains(name); n++) {
      name = '$base-$n';
    }
    return name;
  }

  /// [force] cancels what is running and force-unmounts OS mounts; otherwise open mounts/jobs refuse or wait.
  Future<void> _lock(_Session session, {required bool force}) async {
    final running = session.locking;
    if (running != null) return running.future;
    _reapEndedMounts();
    if (session.mounts.isNotEmpty) {
      for (final entry in session.mounts.entries.toList()) {
        final (rc, msg) = await _unmountInWorker(ve.libraryPath, entry.key, force);
        if (rc != veOk && !force) {
          throw ApiError(
            rc == veErrBusy ? ResultCode.busy : ResultCode.error,
            rc == veErrBusy
                ? 'Files are open at ${entry.value.mountPoint} (use --force)'
                : (msg.isNotEmpty ? msg : 'Could not unmount ${entry.value.mountPoint}'),
          );
        }
        session.mounts.remove(entry.key);
        _removeEmptyMountDir(entry.value.mountPoint);
      }
    }
    if (force) {
      for (final job in session.jobs) {
        job.cancel(ve);
      }
    }
    final done = session.locking = Completer<void>();
    try {
      await session.idle;
      await _lockInWorker(ve.libraryPath, session.volume);
    } finally {
      sessions.remove(session.volume);
      lastActivity = DateTime.now();
      done.complete();
    }
  }

  // ── OS mounts ───────────────────────────────────────────────────────────────

  Future<Map<String, Object?>> _mount(Map<String, Object?> args) async {
    _reapEndedMounts();
    final session = _find(args);
    final (supported, reason) = ve.mountSupported();
    if (!supported) {
      throw ApiError(ResultCode.error, reason.isNotEmpty ? reason : 'OS mounts are not supported in this build');
    }
    final subPath = vaultPath(args['subpath'] as String? ?? '');
    final readOnly = session.readOnly || args['read_only'] == true;
    final label = _safeMountLabel(args['label'] as String? ?? (subPath.isNotEmpty ? nameOfVault(subPath) : session.name));
    final requested = args['mount_point'] as String?;
    final mountPoint = requested != null && requested.isNotEmpty
        ? _normalizeMountPoint(requested)
        : _pickMountPoint(label);
    final (rc, mountId, err) = await _mountInWorker(
      ve.libraryPath,
      session.volume,
      mountPoint,
      readOnly,
      label,
      subPath.isEmpty ? null : '/$subPath',
    );
    if (rc != veOk) {
      _removeEmptyMountDir(mountPoint);
      throw ApiError(
        rc == veErrBusy ? ResultCode.busy : ResultCode.error,
        err.isNotEmpty ? err : 'Mount failed (engine code $rc)',
      );
    }
    session.mounts[mountId] = (subPath: subPath, mountPoint: mountPoint, readOnly: readOnly);
    session.lastUsed = DateTime.now();
    return {
      'result_code': ResultCode.ok.wire,
      'result_message': 'Mounted "${session.name}" at $mountPoint',
      'vault': session.name,
      'mount_id': mountId,
      'mount_point': mountPoint,
      'subpath': subPath,
      'read_only': readOnly,
    };
  }

  Future<Map<String, Object?>> _unmount(Map<String, Object?> args) async {
    _reapEndedMounts();
    final target = args['target'] as String? ?? '';
    final force = args['force'] == true;
    final all = args['all'] == true;
    final matches = <({_Session session, int id, String mountPoint})>[];
    if (all) {
      for (final s in sessions.values) {
        for (final m in s.mounts.entries) {
          matches.add((session: s, id: m.key, mountPoint: m.value.mountPoint));
        }
      }
    } else {
      final normTarget = _normalizeMountPoint(target);
      for (final s in sessions.values) {
        for (final m in s.mounts.entries) {
          if (p.equals(m.value.mountPoint, normTarget) ||
              m.value.mountPoint.toLowerCase() == normTarget.toLowerCase() ||
              s.name == target ||
              (p.isAbsolute(target) && p.equals(s.path, canonicalPath(target)))) {
            matches.add((session: s, id: m.key, mountPoint: m.value.mountPoint));
          }
        }
      }
    }
    if (matches.isEmpty) {
      if (all) return {'result_code': ResultCode.ok.wire, 'result_message': 'No active mounts'};
      throw ApiError(ResultCode.notMounted, 'No active mount matches: $target');
    }
    var unmounted = 0;
    final errors = <String>[];
    for (final m in matches) {
      final (rc, err) = await _unmountInWorker(ve.libraryPath, m.id, force);
      if (rc == veOk) {
        m.session.mounts.remove(m.id);
        m.session.lastUsed = DateTime.now();
        _removeEmptyMountDir(m.mountPoint);
        unmounted++;
      } else {
        errors.add(rc == veErrBusy
            ? 'Files are open at ${m.mountPoint} (use --force)'
            : (err.isNotEmpty ? err : 'Unmount failed at ${m.mountPoint}'));
      }
    }
    if (errors.isNotEmpty && unmounted == 0) {
      throw ApiError(errors.first.contains('open') ? ResultCode.busy : ResultCode.error, errors.join('; '));
    }
    return {
      'result_code': (errors.isEmpty ? ResultCode.ok : ResultCode.partial).wire,
      'result_message': errors.isEmpty ? 'Unmounted $unmounted mount(s)' : errors.join('; '),
      'succeeded_count': unmounted,
      'failed_count': errors.length,
    };
  }

  Map<String, Object?> _listMounts() {
    _reapEndedMounts();
    final list = <Map<String, Object?>>[];
    for (final s in sessions.values) {
      for (final m in s.mounts.entries) {
        list.add({
          'id': m.key,
          'vault': s.name,
          'path': s.path,
          'subpath': m.value.subPath,
          'mount_point': m.value.mountPoint,
          'read_only': m.value.readOnly,
        });
      }
    }
    list.sort((a, b) => (a['mount_point'] as String).compareTo(b['mount_point'] as String));
    return {
      'result_code': ResultCode.ok.wire,
      'result_message': '${list.length} active mount(s)',
      'mounts': list,
    };
  }

  String _pickMountPoint(String label) {
    final taken = {for (final s in sessions.values) for (final m in s.mounts.values) m.mountPoint.toLowerCase()};
    if (Platform.isWindows) {
      for (var code = 'Z'.codeUnitAt(0); code >= 'D'.codeUnitAt(0); code--) {
        final mp = '${String.fromCharCode(code)}:';
        if (taken.contains(mp.toLowerCase())) continue;
        if (!Directory('$mp\\').existsSync()) return mp;
      }
      throw ApiError(ResultCode.error, 'No free drive letter (Z: to D: are all in use)');
    }
    final root = defaultMountsRoot();
    Directory(root).createSync(recursive: true);
    for (var i = 1; i < 100; i++) {
      final candidate = p.join(root, i == 1 ? label : '$label ($i)');
      if (taken.contains(candidate.toLowerCase())) continue;
      final dir = Directory(candidate);
      if (!dir.existsSync() || dir.listSync().isEmpty) return candidate;
    }
    throw ApiError(ResultCode.error, 'Could not pick a free mount point under $root');
  }

  static String _normalizeMountPoint(String raw) {
    final trimmed = raw.trim();
    if (Platform.isWindows && RegExp(r'^[A-Za-z]:\\?$').hasMatch(trimmed)) {
      return '${trimmed[0].toUpperCase()}:';
    }
    return p.normalize(p.absolute(trimmed));
  }

  static String _safeMountLabel(String raw) {
    var s = raw.trim().replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').replaceAll(RegExp(r'^\.+'), '_');
    if (s.isEmpty) s = 'Vault';
    return s.length > 64 ? s.substring(0, 64) : s;
  }

  static void _removeEmptyMountDir(String mountPoint) {
    if (Platform.isWindows && mountPoint.length == 2 && mountPoint[1] == ':') return;
    try {
      final dir = Directory(mountPoint);
      if (dir.existsSync() && dir.listSync().isEmpty) dir.deleteSync();
    } on FileSystemException {
      // Still mounted or owned elsewhere.
    }
  }

  // ── raw client->agent streaming write (`put`) ───────────────────────────────

  Future<Map<String, Object?>> _writeFileRaw(
    _Session session,
    Map<String, Object?> args,
    MessageChannel channel,
  ) async {
    if (session.readOnly) {
      throw ApiError(ResultCode.forbidden, '"${session.name}" was unlocked read-only');
    }
    final target = vaultPath(args['path']);
    if (target.isEmpty) throw ApiError(ResultCode.invalidArgs, 'Missing file path inside the vault');
    final skipExisting = args['skip_existing'] == true;

    final previous = session.writeQueue;
    final turn = Completer<void>();
    session.writeQueue = turn.future;
    await previous;
    try {
      if (channel.isClosed) throw ApiError(ResultCode.error, 'Cancelled');
      if (session.locking != null) throw ApiError(ResultCode.notMounted, '"${session.name}" was locked');

      final fs = VaultFs(ve, session.volume, caseInsensitive: session.caseInsensitive);
      final existing = fs.stat(target);
      if (existing != null && existing.isDir) throw ApiError(ResultCode.invalidArgs, '"/$target" is a folder');
      if (existing != null && skipExisting) {
        return {'result_code': ResultCode.ok.wire, 'result_message': 'Skipped "/$target" (already exists)', 'skipped': true};
      }
      fs.makeDirs(parentOfVault(target));

      final rand = Random.secure();
      final tempName = '.ve-part-${List.generate(8, (_) => rand.nextInt(16).toRadixString(16)).join()}';
      final writeTo = existing == null ? target : joinVault(parentOfVault(target), tempName);

      final running = _RunningJob(nextOpId++);
      session.jobs.add(running);
      var written = 0;
      var createdAny = false;
      try {
        channel.enterRawMode();
        await channel.sendAndFlush({
          'id': args['_request_id'],
          'result_code': ResultCode.ok.wire,
          'result_message': 'OK',
          'raw_upload': true,
        });
        await channel.readRawStream((chunk) async {
          final copy = Uint8List.fromList(chunk);
          final rc = await _writeChunkInWorker(ve.libraryPath, session.volume, writeTo, written, copy);
          if (rc != veOk) {
            throw ApiError(ResultCode.error, 'Write failed on "/$target" (code $rc)');
          }
          createdAny = true;
          written += copy.length;
        });
        if (!createdAny) {
          final rc = await _writeChunkInWorker(ve.libraryPath, session.volume, writeTo, 0, Uint8List(0));
          if (rc != veOk) throw ApiError(ResultCode.error, 'Cannot create "/$target" (code $rc)');
          createdAny = true;
        }
        final finRc = await _finishWriteInWorker(ve.libraryPath, session.volume, writeTo, session.isFolder);
        if (finRc != veOk) throw ApiError(ResultCode.error, 'Could not finalize "/$target" (code $finRc)');
        if (writeTo != target) {
          final old = joinVault(parentOfVault(target), existing!.name);
          if (ve.deleteFile(session.volume, old) != veOk || ve.renameFile(session.volume, writeTo, target) != veOk) {
            throw ApiError(ResultCode.error, 'Wrote as "${nameOfVault(writeTo)}" but could not replace "/$target"');
          }
        }
        return {'result_code': ResultCode.ok.wire, 'result_message': 'Wrote $written bytes to "/$target"', 'bytes': written};
      } catch (_) {
        if (createdAny || writeTo != target) {
          await _deleteTempInWorker(ve.libraryPath, session.volume, writeTo);
        }
        rethrow;
      } finally {
        session.finished(running);
      }
    } finally {
      turn.complete();
    }
  }

  Future<Map<String, Object?>> _lockOne(Map<String, Object?> args) async {
    final session = _find(args);
    await _lock(session, force: args['force'] == true);
    return {'result_code': ResultCode.ok.wire, 'result_message': 'Locked "${session.name}"'};
  }

  Future<Map<String, Object?>> _lockAll({required bool force}) async {
    final all = sessions.values.toList();
    for (final slot in pending.keys) {
      ve.requestCancelUnlock(slot);
    }
    var locked = 0;
    final errors = <String>[];
    await Future.wait([
      for (final session in all)
        _lock(session, force: force).then(
          (_) => locked++,
          onError: (Object error) {
            errors.add('${session.name}: $error');
            return 0;
          },
        ),
    ]);
    final failed = all.length - locked;
    return {
      'result_code': (failed == 0 ? ResultCode.ok : (locked == 0 ? ResultCode.error : ResultCode.partial)).wire,
      'result_message': all.isEmpty
          ? 'No vaults were unlocked'
          : (errors.isEmpty ? 'Locked $locked of ${all.length}' : 'Locked $locked of ${all.length}: ${errors.join('; ')}'),
      'matched_count': all.length,
      'succeeded_count': locked,
      'failed_count': failed,
    };
  }

  Future<Map<String, Object?>> _operate(
    _Session session,
    String command,
    Map<String, Object?> args,
    MessageChannel channel, {
    required bool writes,
    Object? requestId,
  }) async {
    if (writes && session.readOnly) {
      throw ApiError(ResultCode.forbidden, '"${session.name}" was unlocked read-only');
    }
    Completer<void>? turn;
    if (writes) {
      final previous = session.writeQueue;
      turn = Completer<void>();
      session.writeQueue = turn.future;
      await previous;
    }
    try {
      if (channel.isClosed) throw ApiError(ResultCode.error, 'Cancelled');
      if (session.locking != null) throw ApiError(ResultCode.notMounted, '"${session.name}" was locked');

      final running = _RunningJob(nextOpId++);
      final events = ReceivePort();
      SendPort? ackPort;
      var rawStarted = false;
      var sendChain = Future<void>.value();
      events.listen((message) {
        final event = message as Map<Object?, Object?>;
        if (event['cancel_port'] case final SendPort port) {
          running.cancelPort = port;
          ackPort = event['ack_port'] as SendPort?;
          if (running.cancelled) port.send(true);
        } else if (event.containsKey('raw_start')) {
          rawStarted = true;
          final size = event['raw_start'];
          sendChain = sendChain.then((_) async {
            await channel.sendAndFlush({
              'id': requestId,
              'result_code': ResultCode.ok.wire,
              'result_message': 'OK',
              'raw': true,
              'size': size,
            });
            if (!channel.isClosed) ackPort?.send(null);
          });
        } else if (event['raw_chunk'] case final TransferableTypedData data) {
          final bytes = data.materialize().asUint8List();
          sendChain = sendChain.then((_) async {
            await channel.sendRawChunk(bytes);
            if (!channel.isClosed) ackPort?.send(null);
          });
        } else {
          channel.send(event.cast<String, Object?>());
        }
      });
      session.jobs.add(running);
      var active = true;
      unawaited(channel.closed.then((_) {
        if (active) running.cancel(ve);
      }));
      try {
        final job = Job(
          enginePath: ve.libraryPath,
          command: command,
          args: command == Commands.checkMounted ? {...args, 'container_path': session.path} : args,
          volume: session.volume,
          caseInsensitive: session.caseInsensitive,
          opId: running.opId,
          openContainers: [for (final s in sessions.values) if (!s.isFolder) s.path],
          openFolders: [for (final s in sessions.values) if (s.isFolder) s.path],
        );
        final reply = await _runInWorker(job, events.sendPort);
        await sendChain;
        if (rawStarted) await channel.sendRawEnd();
        return reply;
      } finally {
        active = false;
        events.close();
        session.finished(running);
      }
    } finally {
      turn?.complete();
    }
  }
}
