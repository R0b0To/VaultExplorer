/// Offline/standalone engine operations that act directly on unmounted container files, folder vaults,
/// host files, or OS block devices without requiring the background agent.
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:ve_engine/ve_native.dart';

import 'algorithms.dart';
import 'paths.dart';
import 'protocol.dart';
import 'records.dart';
import 'secrets.dart';

const _expandOutcomes = <int, String>{
  0: 'ok',
  1: 'wrong password or keyfile',
  2: 'not expandable (must be a plain standard volume filling its file)',
  3: 'new size must be larger than the current size',
  4: 'I/O error',
  5: 'unreadable keyfile',
  6: 'not a LUKS container',
  7: 'damaged or unsupported header/metadata',
  8: 'container is currently in use',
  9: 'not a BitLocker volume',
  10: 'the virtual disk cannot be grown',
  11: 'the BitLocker partition cannot be grown',
};

const _fsStepLabels = <int, String>{
  -1: 'not run',
  0: 'grown',
  1: 'already fills container',
  2: 'unsupported filesystem (FAT/exFAT/unknown)',
  3: 'needs filesystem check first',
  4: 'busy',
  5: 'failed',
};

const _hiddenOutcomes = <int, String>{
  0: 'created',
  1: 'wrong outer password or keyfile',
  2: 'unsupported outer filesystem (requires FAT, exFAT or NTFS)',
  3: 'no room or requested size too large',
  4: 'I/O error',
  5: 'unreadable keyfile',
  6: 'invalid (not a plain full-size standard volume, or passwords invalid/identical)',
};

const _vcRestoreLabels = <int, String>{
  0: 'restored',
  1: 'wrong password, PIM or cipher/hash',
  2: 'primary header is already healthy',
  3: 'I/O error',
};

const _headerExportLabels = <int, String>{
  0: 'ok',
  1: 'unrecognised file',
  2: 'unsupported format',
  3: 'header unreadable',
  4: 'I/O error',
};

const _headerRestoreLabels = <int, String>{
  0: 'restored',
  1: 'wrong password or keyfiles',
  2: 'backup file is invalid',
  3: 'target container is smaller than the backup',
  4: 'I/O error',
};

List<int> _openKeyfilesOrThrow(VeNative ve, List<String> paths) {
  final fds = <int>[];
  for (final path in paths) {
    if (FileSystemEntity.typeSync(path) != FileSystemEntityType.file) {
      for (final fd in fds) {
        ve.closeFd(fd);
      }
      throw ApiError(ResultCode.invalidArgs, 'Keyfile not found: $path');
    }
    final fd = ve.openFile(path);
    if (fd < 0) {
      for (final other in fds) {
        ve.closeFd(other);
      }
      throw ApiError(ResultCode.error, 'Cannot open keyfile: $path');
    }
    fds.add(fd);
  }
  return fds;
}

int _openFdOrThrow(VeNative ve, String path, {required bool writable}) {
  final fd = ve.openFile(path, writable: writable);
  if (fd < 0) {
    throw ApiError(ResultCode.error, 'Cannot open "$path"${writable ? ' for writing' : ''}');
  }
  return fd;
}

int _detectContainerFormat(VeNative ve, String path) {
  final fd = _openFdOrThrow(ve, path, writable: false);
  final String name;
  try {
    name = ve.probeFormat(fd);
  } finally {
    ve.closeFd(fd);
  }
  return switch (name) {
    'veracrypt' => 0,
    'luks1' => 1,
    'luks2' => 2,
    'bitlocker' => 3,
    'plain' => 4,
    _ => -1,
  };
}

Map<String, Object?> _done(String message, [Map<String, Object?> extra = const {}]) =>
    {'result_code': ResultCode.ok.wire, 'result_message': message, ...extra};

Map<String, Object?> _expandReply(int rc, List<int> result, {required bool growOnly}) {
  if (rc != veOk) throw ApiError(ResultCode.error, 'Operation failed (engine code $rc)');
  final outcome = result[0];
  final fsStep = result[1];
  final fsKind = fsKindName(result[2]);
  final ok = outcome == 0;
  final message = ok
      ? (growOnly
          ? 'Filesystem step: ${_fsStepLabels[fsStep] ?? fsStep} ($fsKind)'
          : 'Container expanded; filesystem step: ${_fsStepLabels[fsStep] ?? fsStep} ($fsKind)')
      : (_expandOutcomes[outcome] ?? 'failed (outcome $outcome)');
  final code = outcome == 0
      ? ResultCode.ok
      : (outcome == 1 ? ResultCode.authFail : (outcome == 8 ? ResultCode.busy : ResultCode.error));
  return {
    'result_code': code.wire,
    'result_message': message,
    'outcome': outcome,
    'filesystem_step': fsStep,
    'filesystem_step_label': _fsStepLabels[fsStep] ?? '$fsStep',
    'filesystem': fsKind,
  };
}

// ── devices ─────────────────────────────────────────────────────────────────

Map<String, Object?> listDevicesLocal() {
  final ve = VeNative.open();
  final devices = ve.listBlockDevices();
  return _done('${devices.length} device(s)', {
    'devices': [
      for (final d in devices)
        {
          'path': d.path,
          'name': d.name,
          'bus': d.bus,
          'size_bytes': d.sizeBytes,
          'sector_size': d.sectorSize,
          'removable': d.removable,
          'readable': d.readable,
          'writable': d.writable,
          'in_use': d.inUse,
          'system': d.system,
          'formats': d.formats,
        },
    ],
  });
}

// ── create ──────────────────────────────────────────────────────────────────

Map<String, Object?> createVaultLocal({
  required String path,
  required String format,
  required Uint8List password,
  int pim = 0,
  int sizeBytes = 0,
  String fileSystem = 'fat',
  int cipherId = 255,
  int hashId = 255,
  List<String> keyfiles = const [],
  bool quick = false,
  Uint8List? hiddenPassword,
  String hiddenFileSystem = 'fat',
  int hiddenSizeBytes = 0,
  int hiddenPim = 0,
  int hiddenCipherId = 255,
  int hiddenHashId = 255,
  List<String> hiddenKeyfiles = const [],
  String? gocryptfsCipher,
  bool plaintextNames = false,
  bool deterministicNames = false,
  int longNameMax = 0,
  int blockSize = 0,
  String? cryfsCipher,
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final fvFormat = tryParseFolderFormat(format);
    if (fvFormat != null) {
      if (!ve.fvSupported) throw ApiError(ResultCode.error, 'This engine build has no folder-vault support');
      final dir = Directory(absPath);
      if (dir.existsSync() && dir.listSync().isNotEmpty) {
        throw ApiError(ResultCode.invalidArgs, 'Folder is not empty: $absPath');
      }
      dir.createSync(recursive: true);
      final stateDir = folderVaultStateDir();
      Directory(stateDir).createSync(recursive: true);
      final result = ve.fvCreate(
        format: fvFormat,
        root: absPath,
        password: password,
        cipher: fvFormat == veFvGocryptfs ? parseGocryptfsCipher(gocryptfsCipher) : 0,
        plaintextNames: plaintextNames,
        deterministicNames: deterministicNames,
        longNameMax: longNameMax,
        blockSize: blockSize,
        cipherName: cryfsCipher ?? '',
        localStateDir: stateDir,
        tempDir: Directory.systemTemp.path,
      );
      if (result.rc != veOk) {
        throw ApiError(ResultCode.error, result.message ?? 'Folder vault creation failed (code ${result.rc})');
      }
      return _done('Created $format vault at $absPath', {'path': absPath, 'format': format});
    }

    final containerFormat = parseContainerFormat(format);
    if (sizeBytes <= 0) throw ApiError(ResultCode.invalidArgs, '--size is required when creating a container');
    if (FileSystemEntity.typeSync(absPath) != FileSystemEntityType.notFound) {
      throw ApiError(ResultCode.invalidArgs, 'Target already exists: $absPath');
    }
    final fs = parseFileSystem(fileSystem);
    if (hiddenPassword != null && containerFormat != 0) {
      throw ApiError(ResultCode.invalidArgs, 'Hidden volumes are only supported for VeraCrypt containers');
    }
    final rc = ve.createContainer(
      path: absPath,
      password: password,
      pim: pim,
      sizeBytes: sizeBytes,
      fileSystem: fs,
      containerFormat: containerFormat,
      cipherId: cipherId,
      hashId: hashId,
      keyfilePaths: keyfiles,
      quickFormat: quick,
      hiddenPassword: hiddenPassword,
      hiddenFileSystem: parseFileSystem(hiddenFileSystem),
      hiddenSizeBytes: hiddenSizeBytes,
      hiddenPim: hiddenPim,
      hiddenCipherId: hiddenCipherId,
      hiddenHashId: hiddenHashId,
      hiddenKeyfilePaths: hiddenKeyfiles,
    );
    if (rc != veOk) {
      final leftover = File(absPath);
      if (leftover.existsSync()) leftover.deleteSync();
      throw ApiError(ResultCode.error, 'Container creation failed (engine code $rc)');
    }
    return _done(
      'Created $format container at $absPath (${formatBytes(sizeBytes)}, $fs'
      '${hiddenPassword != null ? ', with hidden volume' : ''})',
      {'path': absPath, 'format': format, 'size_bytes': sizeBytes, 'file_system': fs},
    );
  } finally {
    wipeBytes(password);
    if (hiddenPassword != null) wipeBytes(hiddenPassword);
  }
}

// ── passwd ──────────────────────────────────────────────────────────────────

Map<String, Object?> changePasswordLocal({
  required String path,
  required Uint8List oldPassword,
  required Uint8List newPassword,
  int oldPim = 0,
  int newPim = 0,
  int cipherId = 255,
  int hashId = 255,
  List<String> oldKeyfiles = const [],
  List<String> newKeyfiles = const [],
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final type = FileSystemEntity.typeSync(absPath);
    if (type == FileSystemEntityType.notFound) throw ApiError(ResultCode.invalidArgs, 'No such file or folder: $absPath');
    if (type == FileSystemEntityType.directory) {
      if (!ve.fvSupported) throw ApiError(ResultCode.error, 'This engine build has no folder-vault support');
      final fvFormat = ve.fvProbe(absPath);
      if (fvFormat < 0) throw ApiError(ResultCode.invalidArgs, 'Not a recognized folder vault: $absPath');
      final result = ve.fvChangePassword(
        format: fvFormat,
        root: absPath,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      if (result.rc == veErrAuthFailed) throw ApiError(ResultCode.authFail, 'Wrong current password');
      if (result.rc != veOk) throw ApiError(ResultCode.error, result.message ?? 'Password change failed (${result.rc})');
      return _done('Password changed for $absPath');
    }
    final format = _detectContainerFormat(ve, absPath);
    if (format < 0 || format > 2) {
      throw ApiError(ResultCode.invalidArgs, 'Password change is supported for VeraCrypt and LUKS containers only');
    }
    final rc = ve.changePassword(
      path: absPath,
      containerFormat: format,
      oldPassword: oldPassword,
      newPassword: newPassword,
      oldPim: oldPim,
      newPim: newPim,
      cipherId: cipherId,
      hashId: hashId,
      oldKeyfilePaths: oldKeyfiles,
      newKeyfilePaths: newKeyfiles,
    );
    if (rc == veErrAuthFailed || rc == veErrFailed) {
      throw ApiError(ResultCode.authFail, 'Wrong current password, PIM or keyfiles (or header error)');
    }
    if (rc != veOk) throw ApiError(ResultCode.error, 'Password change failed (engine code $rc)');
    return _done('Password changed for $absPath');
  } finally {
    wipeBytes(oldPassword);
    wipeBytes(newPassword);
  }
}

// ── check / repair ──────────────────────────────────────────────────────────

Map<String, Object?> checkOrRepairLocal({
  required String path,
  required bool repair,
  Uint8List? password,
  int pim = 0,
  int cipherId = 255,
  int hashId = 255,
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final type = FileSystemEntity.typeSync(absPath);
    if (type == FileSystemEntityType.notFound) throw ApiError(ResultCode.invalidArgs, 'No such file or folder: $absPath');
    if (type == FileSystemEntityType.directory) {
      if (!ve.fvSupported) throw ApiError(ResultCode.error, 'This engine build has no folder-vault support');
      final fvFormat = ve.fvProbe(absPath);
      if (fvFormat < 0) throw ApiError(ResultCode.invalidArgs, 'Not a recognized folder vault: $absPath');
      final (rc, raw) = ve.fvCheckOrRepair(
        repair: repair,
        format: fvFormat,
        root: absPath,
        password: password,
        localStateDir: folderVaultStateDir(),
        tempDir: Directory.systemTemp.path,
      );
      if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Folder vault check/repair failed (code $rc)');
      final report = parseFolderVaultReport(raw, repair: repair) ??
          (throw ApiError(ResultCode.error, 'Malformed folder vault report'));
      if (report['outcome'] == 1) throw ApiError(ResultCode.authFail, report['message'] as String);
      if (report['outcome'] != 0) throw ApiError(ResultCode.error, report['message'] as String);
      return {
        'result_code': ResultCode.ok.wire,
        'result_message': report['message'] as String,
        'report': report,
      };
    }

    if (!repair) {
      final fd = _openFdOrThrow(ve, absPath, writable: false);
      final (rc, code, format) = ve.repairDiagnoseFile(fd, 0);
      if (rc != veOk) throw ApiError(ResultCode.error, 'Diagnosis failed (code $rc)');
      final formatName = format >= 0 ? veFormatWireName(format) : 'unknown';
      final healthy = code == 0;
      return {
        'result_code': (healthy ? ResultCode.ok : ResultCode.error).wire,
        'result_message': switch (code) {
          0 => 'Container is healthy ($formatName)',
          1 => 'Header is corrupted ($formatName)',
          2 => 'Filesystem is dirty ($formatName)',
          _ => 'Diagnosis code $code ($formatName)',
        },
        'diagnosis_code': code,
        'format': formatName,
        'healthy': healthy,
      };
    }

    final format = _detectContainerFormat(ve, absPath);
    if (format == 2) {
      final fd = _openFdOrThrow(ve, absPath, writable: true);
      final rc = ve.repairRestoreLuks2(fd, 0);
      if (rc != veOk) throw ApiError(ResultCode.error, 'Could not restore LUKS2 primary header (code $rc)');
      return _done('Restored LUKS2 primary header from secondary copy');
    }
    if (format == 0 || format < 0) {
      // A corrupted VeraCrypt primary header probes as "unknown", so try VeraCrypt backup restore.
      if (password == null) {
        throw ApiError(ResultCode.invalidArgs, 'VeraCrypt header restore requires a password');
      }
      final fd = _openFdOrThrow(ve, absPath, writable: true);
      final (rc, result) = ve.repairRestoreVeracrypt(fd, password, pim, cipherId, hashId, 0);
      if (rc != veOk) throw ApiError(ResultCode.error, 'VeraCrypt header restore failed (code $rc)');
      if (result == 1) throw ApiError(ResultCode.authFail, _vcRestoreLabels[1]!);
      if (result == 3) throw ApiError(ResultCode.error, _vcRestoreLabels[3]!);
      return _done(_vcRestoreLabels[result] ?? 'Done (result $result)', {'restore_result': result});
    }
    throw ApiError(ResultCode.invalidArgs, 'Header repair is only supported for VeraCrypt and LUKS2 containers');
  } finally {
    if (password != null) wipeBytes(password);
  }
}

// ── header backup / restore ─────────────────────────────────────────────────

Map<String, Object?> headerBackupLocal({required String path, required String outputPath}) {
  final ve = VeNative.open();
  final absPath = canonicalPath(path);
  final absOut = canonicalPath(outputPath);
  final fd = _openFdOrThrow(ve, absPath, writable: false);
  final (rc, raw) = ve.headerExport(fd, 0);
  if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Header export failed (code $rc)');
  final record = parseHeaderBackupRecord(raw) ?? (throw ApiError(ResultCode.error, 'Malformed header backup record'));
  final result = record['result'] as int;
  if (result != 0) throw ApiError(ResultCode.error, _headerExportLabels[result] ?? 'Header export failed ($result)');
  final payload = record['payload'] as Uint8List;
  final format = record['format'] as int;
  File(absOut).parent.createSync(recursive: true);
  File(absOut).writeAsBytesSync(payload, flush: true);
  return _done('Saved ${veFormatWireName(format)} header backup (${payload.length} bytes) to $absOut', {
    'format': veFormatWireName(format),
    'bytes': payload.length,
    'output': absOut,
  });
}

Map<String, Object?> headerRestoreLocal({
  required String path,
  required String backupPath,
  String? formatOverride,
  Uint8List? password,
  int pim = 0,
  int cipherId = 255,
  int hashId = 255,
  List<String> keyfiles = const [],
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final absBackup = canonicalPath(backupPath);
    if (FileSystemEntity.typeSync(absBackup) != FileSystemEntityType.file) {
      throw ApiError(ResultCode.invalidArgs, 'Backup file not found: $absBackup');
    }
    final payload = File(absBackup).readAsBytesSync();
    final int format;
    if (formatOverride != null) {
      format = parseContainerFormat(formatOverride);
    } else {
      final detected = _detectContainerFormat(ve, absPath);
      format = switch (detected) {
        0 || 1 || 2 => detected,
        // Match default VeraCrypt header backup size when primary header is destroyed.
        _ => payload.length >= 65536 && payload.length <= 262144 ? 0 : throw ApiError(
            ResultCode.invalidArgs,
            'Could not detect container format; pass --format veracrypt|luks1|luks2',
          ),
      };
    }
    final kfFds = _openKeyfilesOrThrow(ve, keyfiles);
    final fd = ve.openFile(absPath, writable: true);
    if (fd < 0) {
      for (final k in kfFds) {
        ve.closeFd(k);
      }
      throw ApiError(ResultCode.error, 'Cannot open "$absPath" for writing');
    }
    final (rc, result) = ve.headerRestore(
      fd: fd,
      format: format,
      payload: payload,
      password: password,
      pim: pim,
      cipherId: cipherId,
      hashId: hashId,
      keyfileFds: kfFds,
    );
    if (rc != veOk) throw ApiError(ResultCode.error, 'Header restore failed (code $rc)');
    if (result == 1) throw ApiError(ResultCode.authFail, _headerRestoreLabels[1]!);
    if (result != 0) throw ApiError(ResultCode.error, _headerRestoreLabels[result] ?? 'Restore failed ($result)');
    return _done('Restored ${veFormatWireName(format)} header onto $absPath');
  } finally {
    if (password != null) wipeBytes(password);
  }
}

// ── expand / grow-fs ────────────────────────────────────────────────────────

Map<String, Object?> expandLocal({
  required String path,
  required Uint8List password,
  required bool growOnly,
  int newSizeBytes = 0,
  int pim = 0,
  int cipherId = 255,
  int hashId = 255,
  List<String> keyfiles = const [],
  bool initFreeSpace = false,
  bool growFileSystem = true,
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final format = _detectContainerFormat(ve, absPath);
    if (format < 0 || format > 3) {
      throw ApiError(ResultCode.invalidArgs, 'Expand/grow-fs supports VeraCrypt, LUKS and BitLocker containers only');
    }
    if (!growOnly && newSizeBytes <= 0) {
      throw ApiError(ResultCode.invalidArgs, '--size is required for expand');
    }
    final kfFds = format == 3 ? const <int>[] : _openKeyfilesOrThrow(ve, keyfiles);
    final fd = ve.openFile(absPath, writable: true);
    if (fd < 0) {
      for (final k in kfFds) {
        ve.closeFd(k);
      }
      throw ApiError(ResultCode.error, 'Cannot open "$absPath" for writing');
    }
    final (int rc, List<int> result) = switch ((growOnly, format)) {
      (false, 0) => ve.expandVeracrypt(
          fd: fd,
          password: password,
          pim: pim,
          cipherId: cipherId,
          hashId: hashId,
          keyfileFds: kfFds,
          newSizeBytes: newSizeBytes,
          initFreeSpace: initFreeSpace,
          growFileSystem: growFileSystem,
        ),
      (false, 1 || 2) => ve.expandLuks(
          fd: fd,
          password: password,
          keyfileFds: kfFds,
          newSizeBytes: newSizeBytes,
          initFreeSpace: initFreeSpace,
          growFileSystem: growFileSystem,
        ),
      (false, 3) => ve.expandBitlocker(
          fd: fd,
          password: password,
          newSizeBytes: newSizeBytes,
          initFreeSpace: initFreeSpace,
          growFileSystem: growFileSystem,
        ),
      (true, 0) => ve.growVeracryptFs(
          fd: fd,
          password: password,
          pim: pim,
          cipherId: cipherId,
          hashId: hashId,
          keyfileFds: kfFds,
        ),
      (true, 1 || 2) => ve.growLuksFs(fd: fd, password: password, keyfileFds: kfFds),
      (true, 3) => ve.growBitlockerFs(fd: fd, password: password),
      _ => throw ApiError(ResultCode.invalidArgs, 'Unsupported format'),
    };
    return _expandReply(rc, result, growOnly: growOnly);
  } finally {
    wipeBytes(password);
  }
}

// ── hidden volumes ──────────────────────────────────────────────────────────

Map<String, Object?> hiddenAnalyzeLocal({
  required String path,
  required Uint8List password,
  int pim = 0,
  int cipherId = 255,
  int hashId = 255,
  List<String> keyfiles = const [],
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final kfFds = _openKeyfilesOrThrow(ve, keyfiles);
    final fd = ve.openFile(absPath, writable: false);
    if (fd < 0) {
      for (final k in kfFds) {
        ve.closeFd(k);
      }
      throw ApiError(ResultCode.error, 'Cannot open "$absPath"');
    }
    final (rc, out) = ve.hiddenAnalyze(
      fd: fd,
      password: password,
      pim: pim,
      cipherId: cipherId,
      hashId: hashId,
      keyfileFds: kfFds,
    );
    if (rc != veOk) throw ApiError(ResultCode.error, 'Hidden volume analysis failed (code $rc)');
    final outcome = out[0];
    if (outcome == 1) throw ApiError(ResultCode.authFail, _hiddenOutcomes[1]!);
    if (outcome != 0) throw ApiError(ResultCode.error, _hiddenOutcomes[outcome] ?? 'Failed ($outcome)');
    final fs = fsKindName(out[1]);
    final cluster = out[2];
    final maxBytes = out[3];
    return _done('Max hidden volume size: ${formatBytes(maxBytes)} ($fs, cluster $cluster B)', {
      'filesystem': fs,
      'cluster_size': cluster,
      'max_hidden_bytes': maxBytes,
    });
  } finally {
    wipeBytes(password);
  }
}

Map<String, Object?> hiddenAddLocal({
  required String path,
  required Uint8List outerPassword,
  required Uint8List hiddenPassword,
  required int hiddenSizeBytes,
  required String hiddenFileSystem,
  int outerPim = 0,
  int outerCipherId = 255,
  int outerHashId = 255,
  List<String> outerKeyfiles = const [],
  int hiddenPim = 0,
  int hiddenCipherId = 0,
  int hiddenHashId = 0,
  List<String> hiddenKeyfiles = const [],
  bool quickFormat = true,
}) {
  final ve = VeNative.open();
  try {
    final absPath = canonicalPath(path);
    final fsLabel = switch (parseFileSystem(hiddenFileSystem, fallback: 'fat')) {
      'fat' => 'FAT',
      'exfat' => 'exFAT',
      'ntfs' => 'NTFS',
      final other => throw ApiError(ResultCode.invalidArgs, 'Hidden filesystem must be fat, exfat or ntfs (got $other)'),
    };
    final outerFds = _openKeyfilesOrThrow(ve, outerKeyfiles);
    final hiddenFds = _openKeyfilesOrThrow(ve, hiddenKeyfiles);
    final fd = ve.openFile(absPath, writable: true);
    if (fd < 0) {
      for (final k in [...outerFds, ...hiddenFds]) {
        ve.closeFd(k);
      }
      throw ApiError(ResultCode.error, 'Cannot open "$absPath" for writing');
    }
    final (rc, outcome) = ve.hiddenCreateInExisting(
      fd: fd,
      outerPassword: outerPassword,
      outerPim: outerPim,
      outerCipherId: outerCipherId,
      outerHashId: outerHashId,
      outerKeyfileFds: outerFds,
      hiddenPassword: hiddenPassword,
      hiddenPim: hiddenPim,
      hiddenFileSystem: fsLabel,
      hiddenSizeBytes: hiddenSizeBytes,
      hiddenCipherId: hiddenCipherId,
      hiddenHashId: hiddenHashId,
      hiddenKeyfileFds: hiddenFds,
      quickFormat: quickFormat,
    );
    if (rc != veOk) throw ApiError(ResultCode.error, 'Adding hidden volume failed (code $rc)');
    if (outcome == 1) throw ApiError(ResultCode.authFail, _hiddenOutcomes[1]!);
    if (outcome != 0) throw ApiError(ResultCode.error, _hiddenOutcomes[outcome] ?? 'Failed ($outcome)');
    return _done('Added $fsLabel hidden volume (${formatBytes(hiddenSizeBytes)}) to $absPath');
  } finally {
    wipeBytes(outerPassword);
    wipeBytes(hiddenPassword);
  }
}

// ── standalone file encryption ──────────────────────────────────────────────

Map<String, Object?> cryptFileLocal({
  required bool encrypt,
  required String srcPath,
  required String destPath,
  required Uint8List password,
  int cipherIndex = 0,
  List<String> keyfiles = const [],
}) {
  final ve = VeNative.open();
  try {
    final absSrc = canonicalPath(srcPath);
    final absDest = canonicalPath(destPath);
    if (FileSystemEntity.typeSync(absSrc) != FileSystemEntityType.file) {
      throw ApiError(ResultCode.invalidArgs, 'Source file not found: $absSrc');
    }
    final rc = ve.singleFileCrypt(
      srcPath: absSrc,
      destPath: absDest,
      encrypt: encrypt,
      password: password,
      cipherIndex: cipherIndex,
      keyfilePaths: [for (final k in keyfiles) canonicalPath(k)],
    );
    if (rc != veOk) {
      final leftover = File(absDest);
      if (leftover.existsSync()) leftover.deleteSync();
      if (rc == veErrUnsupported) {
        throw ApiError(ResultCode.forbidden, 'Unsupported format (e.g. age file encrypted to a public key)');
      }
      if (rc == veErrFailed && !encrypt) {
        throw ApiError(ResultCode.authFail, 'Wrong password/keyfiles or corrupt encrypted file');
      }
      throw ApiError(ResultCode.error, 'File ${encrypt ? 'encryption' : 'decryption'} failed (code $rc)');
    }
    return _done('${encrypt ? 'Encrypted' : 'Decrypted'} $absSrc -> $absDest', {'dest': absDest});
  } finally {
    wipeBytes(password);
  }
}

// ── host archives ───────────────────────────────────────────────────────────

Map<String, Object?> archiveListHost(String archivePath, {String? passphrase}) {
  final ve = VeNative.open();
  final abs = canonicalPath(archivePath);
  final (rc, raw) = ve.archiveScan(-1, abs, passphrase);
  if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive scan failed (code $rc)');
  final record = parseArchiveRecord(raw, withEntries: true) ??
      (throw ApiError(ResultCode.error, 'Malformed archive record'));
  if (record['status'] != 0) {
    throw ApiError(
      record['status'] == 2 || record['status'] == 3 ? ResultCode.authFail : ResultCode.error,
      (record['message'] as String).isNotEmpty ? record['message'] as String : 'Archive error (${record['status']})',
    );
  }
  return _done('${record['count']} entries', record);
}

Map<String, Object?> archiveExtractHost(
  String archivePath,
  String destDir, {
  String? passphrase,
  String? subPath,
}) {
  final ve = VeNative.open();
  final abs = canonicalPath(archivePath);
  final absDest = canonicalPath(destDir);
  final (rc, raw) = ve.archiveExtractAll(
    srcVol: -1,
    srcPath: abs,
    passphrase: passphrase,
    subPath: subPath,
    destVol: -1,
    destDir: absDest,
  );
  if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive extract failed (code $rc)');
  final record = parseArchiveRecord(raw) ?? (throw ApiError(ResultCode.error, 'Malformed archive record'));
  if (record['status'] != 0) {
    throw ApiError(
      record['status'] == 2 || record['status'] == 3 ? ResultCode.authFail : ResultCode.error,
      (record['message'] as String).isNotEmpty ? record['message'] as String : 'Extract error (${record['status']})',
    );
  }
  return _done('Extracted ${record['count']} files to $absDest', record);
}

Map<String, Object?> archiveCreateHost(
  List<String> sources,
  String destPath, {
  int? format,
  String? passphrase,
  bool encryptFilenames = false,
  int compressionLevel = -1,
  int splitSize = 0,
}) {
  final ve = VeNative.open();
  final absDest = canonicalPath(destPath);
  final chosenFormat = format ?? inferArchiveFormatFromPath(absDest) ?? 0;
  final srcPaths = <String>[];
  final entryNames = <String>[];
  final mtimes = <int>[];
  void collect(String hostPath, String entryName) {
    final type = FileSystemEntity.typeSync(hostPath);
    if (type == FileSystemEntityType.notFound) {
      throw ApiError(ResultCode.invalidArgs, 'Source not found: $hostPath');
    }
    if (type == FileSystemEntityType.directory) {
      final children = Directory(hostPath).listSync(followLinks: false)..sort((a, b) => a.path.compareTo(b.path));
      if (children.isEmpty) {
        srcPaths.add(hostPath);
        entryNames.add('$entryName/');
        mtimes.add(0);
      } else {
        for (final child in children) {
          collect(child.path, '$entryName/${p.basename(child.path)}');
        }
      }
    } else if (type == FileSystemEntityType.file) {
      srcPaths.add(hostPath);
      entryNames.add(entryName);
      mtimes.add(FileStat.statSync(hostPath).modified.toUtc().millisecondsSinceEpoch ~/ 1000);
    }
  }

  for (final s in sources) {
    final abs = canonicalPath(s);
    collect(abs, p.basename(abs));
  }
  if (srcPaths.isEmpty) throw ApiError(ResultCode.invalidArgs, 'No files to archive');
  final (rc, raw) = ve.archiveCreate(
    srcVol: -1,
    srcPaths: srcPaths,
    entryNames: entryNames,
    modifiedSecs: mtimes,
    destVol: -1,
    destPath: absDest,
    format: chosenFormat,
    passphrase: passphrase,
    encryptFilenames: encryptFilenames,
    compressionLevel: compressionLevel,
    splitSize: splitSize,
    tempDir: Directory.systemTemp.path,
  );
  if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Archive create failed (code $rc)');
  final record = parseArchiveRecord(raw) ?? (throw ApiError(ResultCode.error, 'Malformed archive record'));
  if (record['status'] != 0) {
    throw ApiError(
      ResultCode.error,
      (record['message'] as String).isNotEmpty ? record['message'] as String : 'Create error (${record['status']})',
    );
  }
  return _done('Created archive $absDest (${record['count']} file(s))', record);
}

// ── split / join ────────────────────────────────────────────────────────────

Map<String, Object?> splitLocal(String source, String destDir, int chunkSize) {
  final ve = VeNative.open();
  final absSrc = canonicalPath(source);
  final absDest = canonicalPath(destDir);
  if (chunkSize <= 0) throw ApiError(ResultCode.invalidArgs, '--chunk-size must be positive');
  final result = ve.xferSplit(source: absSrc, destDir: absDest, chunkSize: chunkSize);
  if (result.rc != veOk) {
    throw ApiError(ResultCode.error, result.message ?? 'Split failed (code ${result.rc})');
  }
  return _done('Split $absSrc into $absDest (${formatBytes(chunkSize)} parts)');
}

Map<String, Object?> joinLocal(String firstPart, String output) {
  final ve = VeNative.open();
  final absFirst = canonicalPath(firstPart);
  final absOut = canonicalPath(output);
  final result = ve.xferJoin(firstPart: absFirst, output: absOut);
  if (result.rc != veOk) {
    throw ApiError(ResultCode.error, result.message ?? 'Join failed (code ${result.rc})');
  }
  return _done('Joined parts into $absOut');
}

// ── composite containers ────────────────────────────────────────────────────

Map<String, Object?> compositeProfileLocal(List<String> carriers, {int safetyMarginPct = 10}) {
  final ve = VeNative.open();
  final abs = [for (final c in carriers) canonicalPath(c)];
  final (rc, raw) = ve.compositeProfile(carrierPaths: abs, safetyMarginPct: safetyMarginPct);
  if (rc != veOk || raw == null) throw ApiError(ResultCode.error, 'Composite profile failed (code $rc)');
  final profile = parseCompositeProfileRecord(raw) ??
      (throw ApiError(ResultCode.error, 'Malformed composite profile record'));
  final total = profile['total_allocatable_bytes'] as int;
  return _done('Total allocatable capacity: ${formatBytes(total)}', profile);
}

Map<String, Object?> compositeCreateLocal({
  required List<String> carriers,
  required Uint8List password,
  int requestedBytes = 0,
  int safetyMarginPct = 10,
  int pim = 0,
  String fileSystem = 'fat',
  int cipherId = 255,
  int hashId = 255,
  List<String> keyfiles = const [],
  bool quickFormat = true,
}) {
  final ve = VeNative.open();
  try {
    final abs = [for (final c in carriers) canonicalPath(c)];
    final kfFds = _openKeyfilesOrThrow(ve, keyfiles);
    final (rc, err) = ve.compositeCreate(
      carrierPaths: abs,
      volId: 0,
      requestedBytes: requestedBytes,
      safetyMarginPct: safetyMarginPct,
      password: password,
      pim: pim,
      fileSystem: parseFileSystem(fileSystem),
      cipherId: cipherId,
      hashId: hashId,
      keyfileFds: kfFds,
      quickFormat: quickFormat,
    );
    if (rc != veOk) {
      throw ApiError(ResultCode.error, err ?? 'Composite creation failed (code $rc)');
    }
    return _done('Created composite container across ${abs.length} carrier(s)');
  } finally {
    wipeBytes(password);
  }
}

// ── Cryptomator migration ───────────────────────────────────────────────────

Map<String, Object?> migrateCryptomatorLocal(String path, Uint8List password) {
  final ve = VeNative.open();
  try {
    final abs = canonicalPath(path);
    if (!ve.fvSupported) throw ApiError(ResultCode.error, 'This engine build has no folder-vault support');
    final result = ve.fvMigrateCryptomator(root: abs, password: password);
    if (result.rc == veErrAuthFailed) throw ApiError(ResultCode.authFail, 'Wrong password');
    if (result.rc != veOk) throw ApiError(ResultCode.error, result.message ?? 'Migration failed (code ${result.rc})');
    return _done('Migrated Cryptomator vault at $abs to format 8');
  } finally {
    wipeBytes(password);
  }
}

// ── secure wipe ─────────────────────────────────────────────────────────────

Map<String, Object?> wipeHostFiles(List<String> targets) {
  var wiped = 0;
  var failed = 0;
  final failures = <Map<String, String>>[];
  final zeros = Uint8List(64 * 1024);
  for (final raw in targets) {
    final abs = canonicalPath(raw);
    try {
      final type = FileSystemEntity.typeSync(abs, followLinks: false);
      if (type == FileSystemEntityType.link) {
        failed++;
        failures.add({'path': abs, 'reason': 'refusing to follow symbolic link'});
        continue;
      }
      if (type != FileSystemEntityType.file) {
        failed++;
        failures.add({'path': abs, 'reason': 'not a regular file'});
        continue;
      }
      final file = File(abs).openSync(mode: FileMode.writeOnlyAppend);
      try {
        var left = file.lengthSync();
        file.setPositionSync(0);
        while (left > 0) {
          final count = min(left, zeros.length);
          file.writeFromSync(zeros, 0, count);
          left -= count;
        }
        file.flushSync();
      } finally {
        file.closeSync();
      }
      File(abs).deleteSync();
      wiped++;
    } on FileSystemException catch (error) {
      failed++;
      failures.add({'path': abs, 'reason': error.osError?.message ?? error.message});
    }
  }
  final code = failed == 0 ? ResultCode.ok : (wiped == 0 ? ResultCode.error : ResultCode.partial);
  return {
    'result_code': code.wire,
    'result_message': 'Wiped $wiped file(s), $failed failed',
    'succeeded_count': wiped,
    'failed_count': failed,
    if (failures.isNotEmpty) 'failures': failures,
  };
}
