// The audio and video editors on the desktop (ABI 23: ve_media_*, mediaedit/ over FFmpeg): the same channel methods
// Android answers from videoedit/ and audioedit/, so the Flutter editors are unchanged.
//
// Every native call is one blocking operation on a worker isolate: nothing is decoded or muxed on the UI isolate, and a
// vault file is read in place, decrypting on demand, with no plaintext copy of it anywhere. A local output is written
// straight to its destination. A vault output is muxed in memory and then written into the vault in order; only an
// output above the engine's memory cap spills into the app's hardened staging area (anonymous, wiped), which is why a
// staging directory is taken for the duration of a vault export.
//
// An export of several pieces that are not joined is several native calls, one output each; a failure or a cancel
// removes the outputs already written, so an export is all or nothing (the rule Android's EditExportSupport applies).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'desktop_archive.dart' show ArchiveStaging;
import 'engine_worker_pool.dart';
import 've_native.dart';

/// Which editor an operation belongs to: it decides the progress event and the wording of errors.
enum MediaKind { video, audio }

class _Running {
  _Running(this.kind, this.phase, this.count);

  final MediaKind kind;

  /// 'processing' (cutting) or 'waveform'. Saving into the vault is a phase the engine reports itself.
  final String phase;
  final int count;
  int index = 0;
}

class DesktopMediaEdit {
  DesktopMediaEdit({
    required this.pool,
    required this.emit,
    required this.isMounted,
    required this.registerOp,
    required this.unregisterOp,
    required this.cancelOp,
    required this.withActivity,
    required this.staging,
  });

  final EngineWorkerPool pool;
  final void Function(String method, Object? arguments) emit;
  final bool Function(int volId) isMounted;
  final void Function(int opId) registerOp;
  final void Function(int opId) unregisterOp;
  final void Function(int opId) cancelOp;

  /// Runs a long call while the engine's events (progress) are being polled.
  final Future<T> Function<T>(Future<T> Function() body) withActivity;
  final ArchiveStaging staging;

  /// Exports and waveforms in flight by op id, to route progress events.
  final Map<int, _Running> _running = {};

  // ── progress ─────────────────────────────────────────────────────────────

  /// A `veEventMediaProgress` from the engine: [savingPhase] 1 while a finished file is written into the vault.
  void onProgress(int opId, int savingPhase, int millionths) {
    final op = _running[opId];
    if (op == null) return;
    emit(op.kind == MediaKind.video ? 'onVideoEditProgress' : 'onAudioEditProgress', {
      'opId': opId,
      'outputIndex': op.index,
      'outputCount': op.count,
      'phase': savingPhase == 1 ? 'saving' : op.phase,
      'fraction': (millionths / 1000000).clamp(0.0, 1.0),
    });
  }

  void cancel(Object? opId) {
    if (opId is int) cancelOp(opId);
  }

  // ── probe and waveform ───────────────────────────────────────────────────

  Future<Map<String, Object?>> probeVideo(Map<Object?, Object?> args) async {
    final (vol, path) = _source(args);
    final answer = await pool.call('mediaProbeVideo', [vol, path, args['includeKeyframes'] != false, 0]) as List<Object?>;
    return _json(answer, 'PROBE_FAILED', 'Could not read this video');
  }

  Future<Map<String, Object?>> probeAudio(Map<Object?, Object?> args) async {
    final (vol, path) = _source(args);
    final answer = await pool.call('mediaProbeAudio', [vol, path, _extensionOf(path), 0]) as List<Object?>;
    return _json(answer, 'PROBE_FAILED', 'Could not read this file');
  }

  Future<Map<String, Object?>> waveform(Map<Object?, Object?> args) async {
    final (vol, path) = _source(args);
    final opId = _opId(args);
    _running[opId] = _Running(MediaKind.audio, 'waveform', 1);
    if (opId > 0) registerOp(opId);
    try {
      final answer = await withActivity(() => pool.call('mediaWaveform', [vol, path, opId])) as List<Object?>;
      final rc = answer[0] as int;
      if (rc != veOk) throw _error(rc, 'WAVEFORM_FAILED', 'Could not draw the waveform');
      return {
        'peaks': answer[1] as Uint8List,
        'peaksPerSecond': answer[2] as double,
        'complete': answer[3] as bool,
      };
    } finally {
      if (opId > 0) unregisterOp(opId);
      _running.remove(opId);
    }
  }

  // ── export ───────────────────────────────────────────────────────────────

  Future<Map<String, Object?>> exportVideo(Map<Object?, Object?> args) async {
    final done = await _export(args, MediaKind.video);
    return {
      'outputPaths': done.outputs,
      'droppedAudioTracks': done.dropped,
      'actualRangesUs': done.ranges,
    };
  }

  Future<Map<String, Object?>> exportAudio(Map<Object?, Object?> args) async {
    final done = await _export(args, MediaKind.audio);
    return {'outputPaths': done.outputs};
  }

  Future<({List<String> outputs, int dropped, List<Object?> ranges})> _export(
    Map<Object?, Object?> args,
    MediaKind kind,
  ) async {
    final (vol, path) = _source(args);
    final opId = _opId(args);
    final merge = args['merge'] == true;
    final segments = _segments(args['segments']);
    final outputs = args['outputPaths'];
    if (segments == null || outputs is! List || outputs.any((o) => o is! String || o.isEmpty)) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'segments and outputPaths are required');
    }
    final paths = outputs.cast<String>();
    // One output when joining, one per segment otherwise.
    final groups = merge ? [segments] : [for (final s in segments) [s]];
    if (paths.length != groups.length) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'Expected ${groups.length} output path(s), got ${paths.length}');
    }
    final bitrate = kind == MediaKind.audio ? (args['compressBitratePerChannel'] as num?)?.toInt() ?? 0 : 0;
    final extension = kind == MediaKind.audio ? _extensionOf(path) : '';

    final op = _Running(kind, 'processing', groups.length);
    _running[opId] = op;
    if (opId > 0) registerOp(opId);
    Directory? spool;
    final written = <String>[];
    var dropped = 0;
    final ranges = <Object?>[];
    try {
      // Only a vault output may need to spill to disk on its way in.
      if (vol >= 0) spool = await staging.acquire();
      for (var i = 0; i < groups.length; i++) {
        op.index = i;
        final answer = await withActivity(
          () => pool.call('mediaCut', [
            kind == MediaKind.video ? veMediaVideo : veMediaAudio,
            vol,
            path,
            extension,
            [for (final (start, end) in groups[i]) ...[start, end]],
            bitrate,
            paths[i],
            spool?.path ?? '',
            opId,
          ]),
        ) as List<Object?>;
        final rc = answer[0] as int;
        if (rc != veOk) throw _error(rc, 'EXPORT_FAILED', 'The export failed');
        written.add(paths[i]);
        final json = jsonDecode(answer[1] as String) as Map<String, Object?>;
        dropped = json['droppedAudioTracks'] as int? ?? dropped;
        ranges.addAll((json['actualRangesUs'] as List<Object?>?) ?? const []);
      }
      return (outputs: paths, dropped: dropped, ranges: ranges);
    } catch (_) {
      await _remove(vol, written);
      rethrow;
    } finally {
      if (spool != null) await staging.release(spool);
      if (opId > 0) unregisterOp(opId);
      _running.remove(opId);
    }
  }

  Future<void> _remove(int vol, List<String> paths) async {
    for (final path in paths) {
      try {
        if (vol >= 0) {
          await pool.call('delete', [vol, path]);
        } else {
          final file = File(path);
          if (file.existsSync()) await file.delete();
        }
      } on Object catch (e) {
        debugPrint('[desktop-media] could not remove a partial output: ${e.runtimeType}');
      }
    }
  }

  // ── arguments and errors ─────────────────────────────────────────────────

  /// The source the call names: (-1, host path) for Local Storage, else (the slot, the path inside it).
  (int, String) _source(Map<Object?, Object?> args) {
    final path = args['filePath'];
    if (path is! String || path.isEmpty) {
      throw PlatformException(code: 'INVALID_ARGS', message: 'filePath is required');
    }
    if (args['isLocalStorage'] == true) return (-1, path);
    final vol = args['volId'];
    if (vol is! int || !isMounted(vol)) {
      throw PlatformException(code: 'NOT_MOUNTED', message: 'Container not mounted');
    }
    return (vol, path);
  }

  static int _opId(Map<Object?, Object?> args) => (args['opId'] as num?)?.toInt() ?? 0;

  static String _extensionOf(String path) {
    final name = path.substring(path.lastIndexOf(RegExp(r'[/\\]')) + 1);
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(dot + 1).toLowerCase() : '';
  }

  /// `[[startUs, endUs], ...]`, each ending after it starts; null if the list is not that.
  static List<(int, int)>? _segments(Object? raw) {
    if (raw is! List || raw.isEmpty) return null;
    final out = <(int, int)>[];
    for (final s in raw) {
      if (s is! List || s.length != 2 || s[0] is! num || s[1] is! num) return null;
      final start = (s[0] as num).toInt(), end = (s[1] as num).toInt();
      if (start < 0 || end <= start) return null;
      out.add((start, end));
    }
    return out;
  }

  static Map<String, Object?> _json(List<Object?> answer, String code, String message) {
    final rc = answer[0] as int;
    if (rc != veOk) throw _error(rc, code, message);
    return jsonDecode(answer[1] as String) as Map<String, Object?>;
  }

  static PlatformException _error(int rc, String code, String message) {
    if (rc == veErrCancelled) return PlatformException(code: 'CANCELLED', message: 'Cancelled');
    final why = switch (rc) {
      veErrUnsupported => "This kind of file can't be edited on this device",
      veErrSegmentTooShort => 'A selected part is too short to cut at these keyframes',
      veErrNoMemory => 'Not enough memory',
      veErrNotUnlocked => 'The vault is locked',
      veErrReadOnly => 'The vault is read-only',
      _ => message,
    };
    return PlatformException(code: code, message: why);
  }
}
