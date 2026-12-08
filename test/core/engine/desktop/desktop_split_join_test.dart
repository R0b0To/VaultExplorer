import 'package:flutter/services.dart' show PlatformException;
import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_split_join.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart' show veErrCancelled, veErrFailed, veErrInvalidArg, veOk;

// DesktopSplitJoin is only the channel contract around the engine's shared xfer/ code (part naming, joining,
// manifest, clean-up are tested natively: xfer_test, ve_xfer_test): argument checks, the op registration that makes a
// run cancellable, and the mapping of the engine's result codes onto the codes `VaultSplitJoinApi` understands.

class _Fixture {
  _Fixture({this.rc = veOk, this.message});

  final int rc;
  final String? message;
  final List<(String, Map<Object?, Object?>)> calls = [];
  final List<String> events = [];
  int activity = 0;

  late final DesktopSplitJoin sj = DesktopSplitJoin(
    call: (op, args) async {
      events.add('call:$op');
      calls.add((op, Map<Object?, Object?>.from(args[0] as Map)));
      return <Object?>[rc, message];
    },
    registerOp: (id) => events.add('register:$id'),
    unregisterOp: (id) => events.add('unregister:$id'),
    withActivity: (body) async {
      activity++;
      try {
        return await body();
      } finally {
        activity--;
      }
    },
  );
}

Future<PlatformException> _thrown(Future<void> f) async {
  try {
    await f;
  } on PlatformException catch (e) {
    return e;
  }
  fail('expected a PlatformException');
}

void main() {
  test('split hands the paths, chunk size and op id to the engine, registered around the call', () async {
    final f = _Fixture();
    await f.sj.split({'sourceUri': '/v/disk.hc', 'destinationPath': '/out', 'chunkSizeBytes': 1048576, 'opId': 7});
    expect(f.calls.single.$1, 'xferSplit');
    expect(f.calls.single.$2, {'source': '/v/disk.hc', 'destDir': '/out', 'chunkSize': 1048576, 'opId': 7});
    expect(f.events, ['register:7', 'call:xferSplit', 'unregister:7']);
    expect(f.activity, 0);
  });

  test('join hands the first part and the output file to the engine', () async {
    final f = _Fixture();
    await f.sj.join({'firstPartUri': '/p/disk.hc.002', 'destinationPath': '/o/disk.hc', 'opId': 8});
    expect(f.calls.single.$1, 'xferJoin');
    expect(f.calls.single.$2, {'firstPart': '/p/disk.hc.002', 'output': '/o/disk.hc', 'opId': 8});
    expect(f.events, ['register:8', 'call:xferJoin', 'unregister:8']);
  });

  test('without an op id nothing is registered', () async {
    final f = _Fixture();
    await f.sj.split({'sourceUri': '/a', 'destinationPath': '/b', 'chunkSizeBytes': 10});
    expect(f.events, ['call:xferSplit']);
    expect(f.calls.single.$2['opId'], 0);
  });

  test('a cancel answers CANCELLED, a failure IO_ERROR with the engine\'s reason', () async {
    final cancelled = _Fixture(rc: veErrCancelled);
    final c = await _thrown(cancelled.sj.split({'sourceUri': '/a', 'destinationPath': '/b', 'chunkSizeBytes': 10, 'opId': 1}));
    expect(c.code, 'CANCELLED');
    expect(cancelled.events.last, 'unregister:1'); // still dropped

    final failed = _Fixture(rc: veErrFailed, message: 'cannot create /b/x.001');
    final e = await _thrown(failed.sj.join({'firstPartUri': '/a', 'destinationPath': '/b'}));
    expect(e.code, 'IO_ERROR');
    expect(e.message, 'cannot create /b/x.001');

    final silent = _Fixture(rc: veErrFailed);
    expect((await _thrown(silent.sj.split({'sourceUri': '/a', 'destinationPath': '/b', 'chunkSizeBytes': 10}))).message, 'Split failed');
    final invalid = _Fixture(rc: veErrInvalidArg, message: 'bad');
    expect((await _thrown(invalid.sj.join({'firstPartUri': '/a', 'destinationPath': '/b'}))).code, 'INVALID_ARGS');
  });

  test('missing or non-positive arguments are refused before the engine is called', () async {
    final f = _Fixture();
    expect((await _thrown(f.sj.split({'destinationPath': '/b', 'chunkSizeBytes': 10}))).code, 'INVALID_ARGS');
    expect((await _thrown(f.sj.split({'sourceUri': '/a', 'destinationPath': '/b', 'chunkSizeBytes': 0}))).code, 'INVALID_ARGS');
    expect((await _thrown(f.sj.join({'firstPartUri': '/a'}))).code, 'INVALID_ARGS');
    expect(f.calls, isEmpty);
  });
}
