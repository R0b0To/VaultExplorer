// Splitting a container file into `.001`, `.002`, ... parts and joining them back (the "container
// splitter" tool), for the desktop engine.
//
// There is no logic here: the work is `cpp/xfer` in the engine (`ve_xfer_split` / `ve_xfer_join`), the
// very code Android's splitter runs through JNI, so the two platforms agree on everything that makes a
// split interoperable and can not drift apart:
//   * parts are named `<name>.NNN` (3-digit, zero padded) next to a best-effort `manifest.json`
//     (displayName, format, totalSizeBytes, chunkSizeBytes) for interop with other split/join tools;
//   * a cancelled split keeps the parts already completed and drops only the one in flight;
//   * join finds its parts by the `<base>.NNN` / `<base>.partN` naming convention, starting from
//     whichever first part was picked (a plain, unsplit file is just copied), with one part open at a time;
//   * a join is written under a temporary name and renamed into place when complete, so a failed or
//     cancelled join never leaves a half-written file at the chosen path (or replaces an existing one early).
//
// What this class adds is the channel contract: progress arrives as the engine's
// veEventSplitJoinProgress, which the host forwards as `onSplitJoinProgress` {opId, bytesDone,
// bytesTotal}; cancellation is `cancelSplitJoin` -> VeNative.opCancel (host); a cancel answers
// CANCELLED and any other failure IO_ERROR, as on Android.
import 'package:flutter/services.dart';

import 've_native.dart';

class DesktopSplitJoin {
  DesktopSplitJoin({
    required this.call,
    required this.registerOp,
    required this.unregisterOp,
    required this.withActivity,
  });

  /// One engine call on a worker isolate (the pool's `call`).
  final Future<Object?> Function(String op, List<Object?> args) call;

  /// Declares / drops an operation id so `cancelSplitJoin` can stop a run (VeNative.opRegister).
  final void Function(int opId) registerOp;
  final void Function(int opId) unregisterOp;

  /// Keeps the host's event pump (progress) running while [body] is in flight.
  final Future<Object?> Function(Future<Object?> Function() body) withActivity;

  static PlatformException _invalid(String what) => PlatformException(code: 'INVALID_ARGS', message: what);

  Future<void> split(Map<Object?, Object?> args) async {
    final source = args['sourceUri'] as String?;
    final destDir = args['destinationPath'] as String?;
    final chunk = (args['chunkSizeBytes'] as num?)?.toInt();
    final opId = (args['opId'] as num?)?.toInt() ?? 0;
    if (source == null || destDir == null || chunk == null || chunk <= 0) {
      throw _invalid('sourceUri, destinationPath, and a positive chunkSizeBytes are required');
    }
    await _run('Split', opId, 'xferSplit', {'source': source, 'destDir': destDir, 'chunkSize': chunk, 'opId': opId});
  }

  Future<void> join(Map<Object?, Object?> args) async {
    final firstPart = args['firstPartUri'] as String?;
    final destination = args['destinationPath'] as String?; // the output FILE path
    final opId = (args['opId'] as num?)?.toInt() ?? 0;
    if (firstPart == null || destination == null) {
      throw _invalid('firstPartUri and destinationPath are required');
    }
    await _run('Join', opId, 'xferJoin', {'firstPart': firstPart, 'output': destination, 'opId': opId});
  }

  Future<void> _run(String what, int opId, String op, Map<String, Object?> params) async {
    if (opId > 0) registerOp(opId);
    final List<Object?> r;
    try {
      r = await withActivity(() async => await call(op, [params])) as List<Object?>;
    } finally {
      if (opId > 0) unregisterOp(opId);
    }
    final rc = r[0] as int;
    final message = r[1] as String?;
    if (rc == veOk) return;
    if (rc == veErrCancelled) throw PlatformException(code: 'CANCELLED', message: '$what cancelled');
    if (rc == veErrInvalidArg) throw _invalid(message ?? '$what: invalid arguments');
    throw PlatformException(code: 'IO_ERROR', message: message ?? '$what failed');
  }
}
