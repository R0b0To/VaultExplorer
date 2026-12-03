// Expand volume, grow the file system, and add a hidden volume to an existing volume, for the desktop engine.
//
// The work is done by `ve_expand_*`, `ve_grow_*_fs`, `ve_hidden_analyze` and `ve_hidden_create_in_existing`
// (ffi/ve_tools.cpp), over the same containers/container_create.cpp and containers/container_expand_bitlocker.cpp that
// Android's JNI layer calls. This class is what Android's VeraCryptToolsHandlers.kt does around them: check the
// method arguments, run the call in a worker isolate, and answer with the same success map the Android handler sends,
// so the Volume tools screen behaves identically on both platforms.
//
// The engine's outcome code is passed on as `outcome` and NOT turned into an error code or message here: that table
// is shared, in lib/core/api/veracrypt_tool_outcomes.dart, and applied by `VeraCryptToolsApi` for both platforms.
// Only a call that never reached the engine (bad arguments, the container could not be opened) fails here.
//
// A container file is addressed by its filesystem path (what `uri` means on desktop). A container file that is
// currently unlocked in this process is refused by the engine itself (CONTAINER_IN_USE).
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:vaultexplorer/core/api/veracrypt_tool_outcomes.dart' show VolumeToolKind;

import 'desktop_archive.dart' show EngineCall;
import 've_native.dart' show veErrFailed, veOk;

export 'package:vaultexplorer/core/api/veracrypt_tool_outcomes.dart' show VolumeToolKind;

class DesktopVolumeTools {
  DesktopVolumeTools({required this.call});

  final EngineCall call;

  static PlatformException _error(String code, String message) => PlatformException(code: code, message: message);

  static String? _nonEmpty(Object? v) => v is String && v.isNotEmpty ? v : null;

  /// A filesystem path from a `uri` argument (a `file:` URI is accepted too). Null when absent or empty.
  static String? _path(Object? uri) {
    final s = _nonEmpty(uri);
    if (s == null) return null;
    if (s.startsWith('file:')) {
      try {
        return Uri.parse(s).toFilePath();
      } on UnsupportedError {
        return s;
      }
    }
    return s;
  }

  static List<String> _paths(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (_path(e) case final path?) path,
    ];
  }

  static int _int(Object? v, int fallback) => v is num ? v.toInt() : fallback;

  static bool _bool(Object? v, bool fallback) => v is bool ? v : fallback;

  /// Passwords reach the engine as the raw UTF-8 bytes Android's password marshalling produces.
  static Uint8List _secret(Object? v) => Uint8List.fromList(utf8.encode(v is String ? v : ''));

  /// Overwrites this side's copy of a secret once the call is done (the worker wipes its own copy).
  static void _wipe(Uint8List? bytes) {
    if (bytes != null) bytes.fillRange(0, bytes.length, 0);
  }

  static List<int> _ints(Object? v) => (v as List).cast<int>();

  // ── expand ────────────────────────────────────────────────────────────────

  /// `expandVeraCryptContainer`, `expandLuksContainer` and `expandBitLockerContainer`.
  Future<Map<String, Object?>> expand(VolumeToolKind kind, Map<Object?, Object?> args) async {
    final path = _path(args['uri']);
    final password = _nonEmpty(args['password']) ?? '';
    final keyfiles = kind == VolumeToolKind.bitlocker ? const <String>[] : _paths(args['keyfilePaths']);
    final newSize = _int(args['newSizeBytes'], 0);
    final noCredential = kind == VolumeToolKind.bitlocker ? password.isEmpty : password.isEmpty && keyfiles.isEmpty;
    if (path == null || newSize <= 0 || noCredential) {
      throw _error(
        'INVALID_ARGS',
        kind == VolumeToolKind.bitlocker
            ? 'uri, newSizeBytes and a password or recovery key are required'
            : 'uri, newSizeBytes and a password or keyfile are required',
      );
    }
    final secret = _secret(password);
    try {
      final r = await call('toolExpand', [
        kind.index,
        path,
        secret,
        _int(args['pim'], 0),
        _int(args['cipherId'], 255),
        _int(args['hashId'], 255),
        keyfiles,
        newSize,
        _bool(args['initFreeSpace'], kind != VolumeToolKind.bitlocker),
        _bool(args['growFileSystem'], true),
      ]) as List<Object?>;
      return _growResult(r);
    } finally {
      _wipe(secret);
    }
  }

  // ── grow the file system only ─────────────────────────────────────────────

  /// `growVeraCryptFileSystem`, `growLuksFileSystem` and `growBitLockerFileSystem`.
  Future<Map<String, Object?>> growFileSystem(VolumeToolKind kind, Map<Object?, Object?> args) async {
    final path = _path(args['uri']);
    final password = _nonEmpty(args['password']) ?? '';
    final keyfiles = kind == VolumeToolKind.bitlocker ? const <String>[] : _paths(args['keyfilePaths']);
    final noCredential = kind == VolumeToolKind.bitlocker ? password.isEmpty : password.isEmpty && keyfiles.isEmpty;
    if (path == null || noCredential) {
      throw _error(
        'INVALID_ARGS',
        kind == VolumeToolKind.bitlocker
            ? 'uri and a password or recovery key are required'
            : 'uri and a password or keyfile are required',
      );
    }
    final secret = _secret(password);
    try {
      final r = await call('toolGrowFs', [
        kind.index,
        path,
        secret,
        _int(args['pim'], 0),
        _int(args['cipherId'], 255),
        _int(args['hashId'], 255),
        keyfiles,
      ]) as List<Object?>;
      return _growResult(r);
    } finally {
      _wipe(secret);
    }
  }

  /// The engine's `[rc, [outcome, fsStep, fsKind]]` answer as the map the Android handler sends: the outcome, the
  /// file system step and the file system kind, all as the engine's own numbers.
  static Map<String, Object?> _growResult(List<Object?> r) {
    final rc = r[0] as int;
    final out = _ints(r[1]);
    // The container is the one thing the engine could not open when the worker answers veErrFailed; every other
    // non-OK answer leaves the outcome at its "I/O error" default.
    final outcome = rc == veOk || out[0] != 0 ? out[0] : 4;
    if (rc == veErrFailed && outcome == 4) throw _error('IO_ERROR', 'Could not open the container file.');
    return {'outcome': outcome, 'fsStatus': out.length > 1 ? out[1] : -1, 'fsKind': out.length > 2 ? out[2] : 0};
  }

  // ── hidden volume in an existing standard volume ──────────────────────────

  /// `analyzeHiddenVolumeHost`: the largest hidden volume that fits at the end of the outer volume.
  Future<Map<String, Object?>> analyzeHiddenHost(Map<Object?, Object?> args) async {
    final path = _path(args['uri']);
    final password = _nonEmpty(args['password']) ?? '';
    final keyfiles = _paths(args['keyfilePaths']);
    if (path == null || (password.isEmpty && keyfiles.isEmpty)) {
      throw _error('INVALID_ARGS', 'uri and a password or keyfile are required');
    }
    final secret = _secret(password);
    final List<Object?> r;
    try {
      r = await call('toolHiddenAnalyze', [
        path,
        secret,
        _int(args['pim'], 0),
        _int(args['cipherId'], 255),
        _int(args['hashId'], 255),
        keyfiles,
      ]) as List<Object?>;
    } finally {
      _wipe(secret);
    }
    final rc = r[0] as int;
    final out = _ints(r[1]);
    if (rc == veErrFailed) {
      // The worker could not open a file: a keyfile (5), else the container.
      if (out[0] == 5) return {'outcome': 5, 'fsKind': 0, 'clusterSize': 0, 'maxHiddenBytes': 0};
      throw _error('IO_ERROR', 'Could not open the container file.');
    }
    if (rc != veOk) throw _error('IO_ERROR', 'Analysis failed');
    return {'outcome': out[0], 'fsKind': out[1], 'clusterSize': out[2], 'maxHiddenBytes': out[3]};
  }

  /// `createHiddenVolumeInExisting`: adds a hidden volume to an existing standard volume ("direct mode").
  Future<Map<String, Object?>> createHiddenInExisting(Map<Object?, Object?> args) async {
    final path = _path(args['uri']);
    final outerPassword = _nonEmpty(args['outerPassword']) ?? '';
    final hiddenPassword = _nonEmpty(args['hiddenPassword']) ?? '';
    final outerKeyfiles = _paths(args['outerKeyfilePaths']);
    final hiddenKeyfiles = _paths(args['hiddenKeyfilePaths']);
    final hiddenSize = _int(args['hiddenSizeBytes'], 0);
    if (path == null ||
        hiddenSize <= 0 ||
        (outerPassword.isEmpty && outerKeyfiles.isEmpty) ||
        (hiddenPassword.isEmpty && hiddenKeyfiles.isEmpty)) {
      throw _error('INVALID_ARGS', 'uri, hiddenSizeBytes and passwords/keyfiles are required');
    }
    final entropyArg = args['userEntropy'];
    final outerSecret = _secret(outerPassword);
    final hiddenSecret = _secret(hiddenPassword);
    final entropy = entropyArg is Uint8List ? Uint8List.fromList(entropyArg) : null;
    final List<Object?> r;
    try {
      r = await call('toolHiddenCreate', [
        path,
        outerSecret,
        _int(args['outerPim'], 0),
        _int(args['outerCipherId'], 255),
        _int(args['outerHashId'], 255),
        outerKeyfiles,
        hiddenSecret,
        _int(args['hiddenPim'], 0),
        _nonEmpty(args['hiddenFileSystem']) ?? 'exFAT',
        hiddenSize,
        _int(args['hiddenCipherId'], 255),
        _int(args['hiddenHashId'], 255),
        hiddenKeyfiles,
        _bool(args['quickFormat'], false),
        entropy,
      ]) as List<Object?>;
    } finally {
      _wipe(outerSecret);
      _wipe(hiddenSecret);
      _wipe(entropy);
    }
    final rc = r[0] as int;
    final outcome = r[1] as int;
    if (rc == veErrFailed && outcome == 4) throw _error('IO_ERROR', 'Could not open the container file.');
    return {'outcome': rc == veOk || outcome != 0 ? outcome : 4};
  }
}
