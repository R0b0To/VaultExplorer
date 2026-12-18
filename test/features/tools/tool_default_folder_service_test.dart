import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';

class _MemorySecureStorage extends AppSecureStorage {
  _MemorySecureStorage();

  final values = <String, String>{};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const saf = ToolDefaultFolder(
    path: '/storage/emulated/0/Encrypted',
    treeUri: 'content://tree/primary%3AEncrypted',
    displayName: 'Encrypted',
  );

  group('ToolDefaultFolder', () {
    test('survives a JSON round trip', () {
      final parsed = ToolDefaultFolder.tryParse(
        '{"path":"/a","treeUri":"content://t","displayName":"A"}',
      );
      expect(parsed, const ToolDefaultFolder(path: '/a', treeUri: 'content://t', displayName: 'A'));
      expect(ToolDefaultFolder.tryParse(jsonEncode(saf.toJson())), saf);
    });

    test('rejects empty, malformed and location-less values', () {
      expect(ToolDefaultFolder.tryParse(null), isNull);
      expect(ToolDefaultFolder.tryParse(''), isNull);
      expect(ToolDefaultFolder.tryParse('not json'), isNull);
      expect(ToolDefaultFolder.tryParse('[1,2]'), isNull);
      expect(ToolDefaultFolder.tryParse('{"displayName":"x"}'), isNull);
      expect(ToolDefaultFolder.tryParse('{"path":"","treeUri":"","displayName":"x"}'), isNull);
    });

    test('location prefers the SAF tree over the raw path', () {
      expect(saf.location, 'content://tree/primary%3AEncrypted');
      const rawOnly = ToolDefaultFolder(path: '/home/me/out', treeUri: null, displayName: 'out');
      expect(rawOnly.location, '/home/me/out');
    });

    test('matches compares the tree when both sides have one, else the path', () {
      expect(saf.matches(path: '/somewhere/else', treeUri: saf.treeUri), isTrue);
      expect(saf.matches(path: saf.path, treeUri: 'content://tree/other'), isFalse);
      const rawOnly = ToolDefaultFolder(path: '/home/me/out', treeUri: null, displayName: 'out');
      expect(rawOnly.matches(path: '/home/me/out', treeUri: null), isTrue);
      expect(rawOnly.matches(path: '/home/me/other', treeUri: null), isFalse);
      expect(rawOnly.matches(path: null, treeUri: null), isFalse);
    });
  });

  group('ToolDefaultFolderStore', () {
    test('keeps one default per tool and forgets it on clear', () async {
      final store = ToolDefaultFolderStore(_MemorySecureStorage());

      await store.write(ToolFolderScope.splitOutput, saf);
      expect(await store.read(ToolFolderScope.splitOutput), saf);
      expect(await store.read(ToolFolderScope.joinOutput), isNull);
      expect(await store.read(ToolFolderScope.singleFileCrypto), isNull);

      await store.clear(ToolFolderScope.splitOutput);
      expect(await store.read(ToolFolderScope.splitOutput), isNull);
    });

    test('a corrupt stored value reads as no default', () async {
      final storage = _MemorySecureStorage();
      storage.values['vexp_tool_default_folder:single_file_crypto'] = '{{{';
      expect(await ToolDefaultFolderStore(storage).read(ToolFolderScope.singleFileCrypto), isNull);
    });

    test('scope ids are unique', () {
      final ids = ToolFolderScope.values.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group('ToolDefaultFolderService.isUsable', () {
    const channel = MethodChannel('tool_default_folder_test');
    late ToolDefaultFolderService service;
    Object? Function(MethodCall call) handler = (_) => true;
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      handler = (_) => true;
      service = ToolDefaultFolderService(ToolDefaultFolderStore(_MemorySecureStorage()), channel);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async {
          calls.add(call);
          return handler(call);
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('probes a SAF tree natively', () async {
      expect(await service.isUsable(saf), isTrue);
      expect(calls.single.method, ChannelMethods.safCheckTreeAccess);
      expect(calls.single.arguments, {'treeUri': saf.treeUri});
    });

    test('a revoked SAF tree is not usable', () async {
      handler = (_) => false;
      expect(await service.isUsable(saf), isFalse);
    });

    test('a failing probe is not usable', () async {
      handler = (_) => throw PlatformException(code: 'boom');
      expect(await service.isUsable(saf), isFalse);
    });

    test('a raw path must still be a directory', () async {
      final dir = Directory.systemTemp.createTempSync('tool_default_folder_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final folder = ToolDefaultFolder(path: dir.path, treeUri: null, displayName: 'tmp');

      expect(await service.isUsable(folder), isTrue);
      expect(calls, isEmpty, reason: 'a raw path is not probed natively');

      dir.deleteSync(recursive: true);
      expect(await service.isUsable(folder), isFalse);
    });
  });
}
