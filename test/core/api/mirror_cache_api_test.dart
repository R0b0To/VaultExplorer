import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/mirror_cache_api.dart';

// The storage-cache settings screen's view of the native SAF mirror cache:
// parsing native's reply, and each call degrading to "unavailable" instead of
// throwing.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  const api = MirrorCacheApi(channel);

  final calls = <MethodCall>[];
  Future<Object?> Function(MethodCall call)? handler;

  setUp(() {
    calls.clear();
    handler = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final h = handler;
      return h == null ? null : h(call);
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Map<String, Object?> reply({
    String limit = 'auto',
    int used = 1048576,
    int budget = 1073741824,
  }) => {
    'limit': limit,
    'usedBytes': used,
    'budgetBytes': budget,
    'sessions': 1,
    'limits': [
      {'id': 'auto', 'bytes': 0},
      {'id': '64m', 'bytes': 67108864},
      {'id': '1g', 'bytes': 1073741824},
    ],
  };

  group('parseMirrorCacheInfo', () {
    test('reads the limit, usage, budget and size options in order', () {
      final info = parseMirrorCacheInfo(reply(limit: '64m', used: 5, budget: 9));

      expect(info, isNotNull);
      expect(info!.limitId, '64m');
      expect(info.usedBytes, 5);
      expect(info.budgetBytes, 9);
      expect(info.limits.map((o) => o.id).toList(), ['auto', '64m', '1g']);
      expect(info.limits.first.bytes, 0);
    });

    test('is null for a missing reply or one without size options', () {
      expect(parseMirrorCacheInfo(null), isNull);
      expect(parseMirrorCacheInfo({'limit': 'auto', 'limits': <Object?>[]}), isNull);
      expect(parseMirrorCacheInfo({'limits': <Object?>[]}), isNull);
    });

    test('skips malformed options and keeps the good ones', () {
      final info = parseMirrorCacheInfo({
        'limit': 'auto',
        'limits': [
          {'id': 'auto', 'bytes': 0},
          {'id': 3, 'bytes': 1},
          'nonsense',
          {'id': '1g'},
        ],
      });

      expect(info, isNotNull);
      expect(info!.limits.map((o) => o.id).toList(), ['auto']);
    });

    test('missing usage numbers read as zero', () {
      final info = parseMirrorCacheInfo({
        'limit': 'auto',
        'limits': [
          {'id': 'auto', 'bytes': 0},
        ],
      });

      expect(info!.usedBytes, 0);
      expect(info.budgetBytes, 0);
    });
  });

  group('MirrorCacheApi', () {
    test('getInfo asks native and parses the reply', () async {
      handler = (call) async => reply(limit: '1g');

      final info = await api.getInfo();

      expect(calls.single.method, 'getMirrorCacheInfo');
      expect(info!.limitId, '1g');
    });

    test('getInfo is null when native fails', () async {
      handler = (call) async => throw PlatformException(code: 'MIRROR_CACHE');

      expect(await api.getInfo(), isNull);
    });

    test('setLimit sends the id and reports success', () async {
      expect(await api.setLimit('256m'), isTrue);

      expect(calls.single.method, 'setMirrorCacheLimit');
      expect(calls.single.arguments, {'limit': '256m'});
    });

    test('setLimit reports failure instead of throwing', () async {
      handler = (call) async => throw PlatformException(code: 'MIRROR_CACHE');

      expect(await api.setLimit('256m'), isFalse);
    });

    test('clear returns the bytes released', () async {
      handler = (call) async => 4096;

      expect(await api.clear(), 4096);
      expect(calls.single.method, 'clearMirrorCache');
    });

    test('clear is null when native fails', () async {
      handler = (call) async => throw PlatformException(code: 'MIRROR_CACHE');

      expect(await api.clear(), isNull);
    });
  });
}
