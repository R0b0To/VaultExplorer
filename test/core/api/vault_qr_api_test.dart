import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/api/vault_qr_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  const api = VaultQrApi(channel);

  final calls = <MethodCall>[];
  Object? nextResult;
  Object? nextError;

  setUp(() {
    calls.clear();
    nextResult = null;
    nextError = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final error = nextError;
      if (error is PlatformException) throw error;
      if (error is MissingPluginException) throw error;
      return nextResult;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  group('decodeFile / decodeBytes', () {
    test('a file is sent by path and an ok answer carries the text', () async {
      nextResult = {'status': 'ok', 'text': 'otpauth://totp/A?secret=B'};
      final r = await api.decodeFile('/home/me/shot.png');
      expect(r.status, QrImageStatus.ok);
      expect(r.text, 'otpauth://totp/A?secret=B');
      expect(calls.single.method, ChannelMethods.decodeQrImage);
      expect(calls.single.arguments, {'path': '/home/me/shot.png'});
    });

    test('a picture in memory is sent as bytes', () async {
      nextResult = {'status': 'ok', 'text': 'x'};
      final bytes = Uint8List.fromList([1, 2, 3]);
      final r = await api.decodeBytes(bytes);
      expect(r.status, QrImageStatus.ok);
      expect((calls.single.arguments as Map)['bytes'], bytes);
      expect((calls.single.arguments as Map).containsKey('path'), isFalse);
    });

    test('every status the engine can answer maps to its own value', () async {
      for (final (wire, status) in [
        ('noCode', QrImageStatus.noCode),
        ('unsupported', QrImageStatus.unsupported),
        ('tooLarge', QrImageStatus.tooLarge),
        ('failed', QrImageStatus.failed),
        ('something-new', QrImageStatus.failed),
      ]) {
        nextResult = {'status': wire};
        final r = await api.decodeFile('/p.png');
        expect(r.status, status, reason: wire);
        expect(r.text, isNull, reason: wire);
      }
    });

    test('an ok answer with no text is a failure, never an empty code', () async {
      nextResult = {'status': 'ok', 'text': ''};
      expect((await api.decodeFile('/p.png')).status, QrImageStatus.failed);
      nextResult = {'status': 'ok'};
      expect((await api.decodeFile('/p.png')).status, QrImageStatus.failed);
    });

    test('no answer at all is a failure', () async {
      nextResult = null;
      expect((await api.decodeFile('/p.png')).status, QrImageStatus.failed);
    });

    test('a host that does not implement it (Android, an old engine) is "unsupported"', () async {
      nextError = MissingPluginException();
      expect((await api.decodeFile('/p.png')).status, QrImageStatus.unsupported);
      expect((await api.decodeBytes(Uint8List(1))).status, QrImageStatus.unsupported);
    });
  });

  group('isImageImportAvailable', () {
    test('follows the engine', () async {
      nextResult = true;
      expect(await api.isImageImportAvailable(), isTrue);
      expect(calls.single.method, ChannelMethods.isQrImageImportAvailable);
      nextResult = false;
      expect(await api.isImageImportAvailable(), isFalse);
    });

    test('is false when nothing answers or the host does not know the method', () async {
      nextResult = null;
      expect(await api.isImageImportAvailable(), isFalse);
      nextError = MissingPluginException();
      expect(await api.isImageImportAvailable(), isFalse);
    });
  });
}
