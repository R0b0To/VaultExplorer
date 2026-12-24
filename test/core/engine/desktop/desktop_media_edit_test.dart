import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_archive.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_media_edit.dart';
import 'package:vaultexplorer/core/engine/desktop/engine_worker_pool.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';

/// Answers pool calls from a script instead of starting worker isolates (which need the native library).
class _ScriptedPool extends EngineWorkerPool {
  _ScriptedPool(this.answer);

  final FutureOr<Object?> Function(String op, List<Object?> args) answer;
  final List<(String, List<Object?>)> calls = [];

  @override
  Future<Object?> call(String op, [List<Object?> args = const []]) async {
    calls.add((op, args));
    return answer(op, args);
  }
}

class _Staging implements ArchiveStaging {
  final List<Directory> acquired = [];
  final List<Directory> released = [];

  @override
  Future<Directory> acquire() async {
    final d = await Directory.systemTemp.createTemp('ve_media_test_');
    acquired.add(d);
    return d;
  }

  @override
  Future<void> release(Directory dir) async {
    released.add(dir);
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}

const _ok = '{"droppedAudioTracks":0,"actualRangesUs":[[0,4000000]]}';

void main() {
  late _Staging staging;
  late List<(String, Object?)> events;
  late List<int> registered;
  late List<int> unregistered;
  late List<int> cancelled;

  setUp(() {
    staging = _Staging();
    events = [];
    registered = [];
    unregistered = [];
    cancelled = [];
  });

  DesktopMediaEdit make(_ScriptedPool pool, {bool Function(int)? mounted}) => DesktopMediaEdit(
        pool: pool,
        emit: (m, a) => events.add((m, a)),
        isMounted: mounted ?? (v) => v == 3,
        registerOp: registered.add,
        unregisterOp: unregistered.add,
        cancelOp: cancelled.add,
        withActivity: <T>(Future<T> Function() body) => body(),
        staging: staging,
      );

  Map<Object?, Object?> vaultArgs([Map<Object?, Object?> extra = const {}]) =>
      {'volId': 3, 'filePath': 'clips/a.MP4', 'isLocalStorage': false, ...extra};

  group('probes', () {
    test('video: the slot and path go to the engine; its JSON is the answer', () async {
      final pool = _ScriptedPool((op, a) => [veOk, '{"durationUs":5,"keyframesUs":[0,2]}']);
      final r = await make(pool).probeVideo(vaultArgs({'includeKeyframes': false}));
      expect(r['durationUs'], 5);
      expect(r['keyframesUs'], [0, 2]);
      expect(pool.calls.single.$1, 'mediaProbeVideo');
      expect(pool.calls.single.$2, [3, 'clips/a.MP4', false, 0]);
    });

    test('a Local Storage file is a host path (slot -1), and audio gets its own extension, lower-cased', () async {
      final pool = _ScriptedPool((op, a) => [veOk, '{"cutSupported":true}']);
      await make(pool).probeAudio({'volId': 9, 'filePath': '/home/me/Song.FLAC', 'isLocalStorage': true});
      expect(pool.calls.single.$2, [-1, '/home/me/Song.FLAC', 'flac', 0]);
    });

    test('an unmounted vault never reaches the engine', () async {
      final pool = _ScriptedPool((op, a) => [veOk, '{}']);
      await expectLater(
        make(pool).probeVideo({'volId': 4, 'filePath': 'x.mp4'}),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'NOT_MOUNTED')),
      );
      expect(pool.calls, isEmpty);
    });

    test('a failure carries the code the editors expect', () async {
      final unsupported = _ScriptedPool((op, a) => [veErrUnsupported, null]);
      await expectLater(
        make(unsupported).probeVideo(vaultArgs()),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'PROBE_FAILED')),
      );
      final cancel = _ScriptedPool((op, a) => [veErrCancelled, null]);
      await expectLater(
        make(cancel).probeAudio(vaultArgs()),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'CANCELLED')),
      );
    });
  });

  group('waveform', () {
    test('answers peaks, rate and completeness, with the op registered for the duration', () async {
      final peaks = Uint8List.fromList([1, 2, 3]);
      final pool = _ScriptedPool((op, a) => [veOk, peaks, 100.0, true]);
      final r = await make(pool).waveform(vaultArgs({'opId': 7}));
      expect(r, {'peaks': peaks, 'peaksPerSecond': 100.0, 'complete': true});
      expect(registered, [7]);
      expect(unregistered, [7]);
    });

    test('a failure is WAVEFORM_FAILED and still unregisters', () async {
      final pool = _ScriptedPool((op, a) => [veErrFailed, null, 0.0, false]);
      await expectLater(
        make(pool).waveform(vaultArgs({'opId': 7})),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'WAVEFORM_FAILED')),
      );
      expect(unregistered, [7]);
    });
  });

  group('export', () {
    Map<Object?, Object?> export({
      bool merge = false,
      List<Object?> segments = const [
        [0, 1000],
        [2000, 3000],
      ],
      List<Object?> outputs = const ['o1.mp4', 'o2.mp4'],
      Map<Object?, Object?> extra = const {},
    }) =>
        vaultArgs({'opId': 5, 'merge': merge, 'segments': segments, 'outputPaths': outputs, ...extra});

    test('separate pieces are one call each, with a staging dir taken once and released', () async {
      final pool = _ScriptedPool((op, a) => [veOk, _ok]);
      final r = await make(pool).exportVideo(export());
      expect(r['outputPaths'], ['o1.mp4', 'o2.mp4']);
      expect(r['droppedAudioTracks'], 0);
      expect(pool.calls.map((c) => c.$1), ['mediaCut', 'mediaCut']);
      final first = pool.calls.first.$2;
      expect(first[0], veMediaVideo);
      expect(first[1], 3);
      expect(first[4], [0, 1000]);
      expect(first[6], 'o1.mp4');
      expect(first[7], staging.acquired.single.path);
      expect(pool.calls[1].$2[4], [2000, 3000]);
      expect(staging.released, staging.acquired);
      expect(registered, [5]);
      expect(unregistered, [5]);
    });

    test('joined pieces are one call with every range in order', () async {
      final pool = _ScriptedPool((op, a) => [veOk, _ok]);
      await make(pool).exportVideo(export(merge: true, outputs: const ['one.mp4']));
      expect(pool.calls.single.$2[4], [0, 1000, 2000, 3000]);
    });

    test('a Local Storage export needs no staging dir', () async {
      final pool = _ScriptedPool((op, a) => [veOk, _ok]);
      await make(pool).exportVideo(export(extra: {'isLocalStorage': true, 'filePath': '/tmp/a.mp4'}));
      expect(staging.acquired, isEmpty);
      expect(pool.calls.first.$2[1], -1);
      expect(pool.calls.first.$2[7], '');
    });

    test('audio passes the extension and the compress bitrate', () async {
      final pool = _ScriptedPool((op, a) => [veOk, _ok]);
      final r = await make(pool).exportAudio(export(
        merge: true,
        outputs: const ['o.m4a'],
        extra: {'filePath': 'm/Song.MP3', 'compressBitratePerChannel': 64000},
      ));
      expect(r, {'outputPaths': ['o.m4a']});
      final a = pool.calls.single.$2;
      expect(a[0], veMediaAudio);
      expect(a[3], 'mp3');
      expect(a[5], 64000);
    });

    test('a failure part-way removes what was written, in the vault', () async {
      var cuts = 0;
      final pool = _ScriptedPool((op, a) {
        if (op != 'mediaCut') return null;
        return ++cuts == 2 ? [veErrSegmentTooShort, null] : [veOk, _ok];
      });
      await expectLater(
        make(pool).exportVideo(export()),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'EXPORT_FAILED')),
      );
      expect(pool.calls.map((c) => c.$1), ['mediaCut', 'mediaCut', 'delete']);
      expect(pool.calls.last.$2, [3, 'o1.mp4']);
      expect(staging.released, staging.acquired);
      expect(unregistered, [5]);
    });

    test('a cancel part-way removes the local files already written and answers CANCELLED', () async {
      final dir = await Directory.systemTemp.createTemp('ve_media_local_');
      addTearDown(() => dir.delete(recursive: true));
      final one = '${dir.path}/o1.mp4', two = '${dir.path}/o2.mp4';
      var cuts = 0;
      final pool = _ScriptedPool((op, a) {
        if (++cuts == 1) {
          File(one).writeAsStringSync('done');
          return [veOk, _ok];
        }
        return [veErrCancelled, null];
      });
      await expectLater(
        make(pool).exportVideo(export(outputs: [one, two], extra: {'isLocalStorage': true, 'filePath': '/a.mp4'})),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'CANCELLED')),
      );
      expect(File(one).existsSync(), isFalse);
    });

    test('mismatched outputs and broken segments are refused before anything runs', () async {
      final pool = _ScriptedPool((op, a) => [veOk, _ok]);
      final edit = make(pool);
      for (final args in [
        export(outputs: const ['only.mp4']),
        export(merge: true),
        export(segments: const []),
        export(segments: const [
          [5, 5],
        ], outputs: const ['a.mp4']),
        export(segments: const [
          [-1, 5],
        ], outputs: const ['a.mp4']),
      ]) {
        await expectLater(
          edit.exportVideo(args),
          throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'INVALID_ARGS')),
          reason: '$args',
        );
      }
      expect(pool.calls, isEmpty);
      expect(staging.acquired, isEmpty);
    });

    test('cancel reaches the engine op', () {
      make(_ScriptedPool((op, a) => null)).cancel(11);
      expect(cancelled, [11]);
    });
  });

  group('progress', () {
    test('is routed to the editor that owns the op, with the piece and the phase', () async {
      late DesktopMediaEdit edit;
      final pool = _ScriptedPool((op, a) {
        edit.onProgress(5, 0, 500000);
        edit.onProgress(5, 1, 1000000);
        edit.onProgress(99, 0, 1); // not ours
        return [veOk, _ok];
      });
      edit = make(pool);
      await edit.exportVideo(vaultArgs({
        'opId': 5,
        'segments': const [
          [0, 1],
          [2, 3],
        ],
        'outputPaths': const ['a.mp4', 'b.mp4'],
      }));
      expect(events.first.$1, 'onVideoEditProgress');
      expect(events.first.$2, {
        'opId': 5,
        'outputIndex': 0,
        'outputCount': 2,
        'phase': 'processing',
        'fraction': 0.5,
      });
      expect((events[1].$2! as Map)['phase'], 'saving');
      expect((events[2].$2! as Map)['outputIndex'], 1);
      expect(events.length, 4);

      events.clear();
      edit.onProgress(5, 0, 1);
      expect(events, isEmpty, reason: 'the op is over');
    });
  });
}
