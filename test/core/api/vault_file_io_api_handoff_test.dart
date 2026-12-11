import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

/// Launching another app that reads from an unlocked vault is reported to the
/// session lock (`onExternalHandoff`): `true` before the launch, and `false`
/// when it turned out not to have started, so a mark that was never used does
/// not excuse the person's next ordinary departure.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/file-io-handoff');
  final reports = <bool>[];
  final calls = <String>[];
  Object? reply;
  var failWith = false;

  MountedContainer container(int volId, String uri) => MountedContainer(
    volId: volId,
    displayName: 'vault',
    uri: uri,
    rootFiles: const [],
    mountedAt: DateTime(2026),
    totalSpace: 1024,
    freeSpace: 512,
  );

  final vault = container(1, '/storage/vault.hc');
  final localStorage = container(-1, '/storage/emulated/0');

  late VaultFileIoApi api;

  setUp(() {
    reports.clear();
    calls.clear();
    reply = true;
    failWith = false;
    api = VaultFileIoApi(channel, onExternalHandoff: reports.add);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (failWith) throw PlatformException(code: 'boom');
      return reply;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('openWithApp', () {
    test('reports the hand-off once when the other app was started', () async {
      expect(await api.openWithApp(vault, 'a.txt'), isTrue);
      expect(reports, [true]);
    });

    test('withdraws the hand-off when nothing was started', () async {
      reply = false;
      expect(await api.openWithApp(vault, 'a.txt'), isFalse);
      expect(reports, [true, false]);
    });

    test('withdraws the hand-off when the launch throws, and still throws', () async {
      failWith = true;
      await expectLater(
        api.openWithApp(vault, 'a.txt'),
        throwsA(isA<PlatformException>()),
      );
      expect(reports, [true, false]);
    });

    test('plain on-device storage has no vault session to protect: no report', () async {
      expect(await api.openWithApp(localStorage, 'a.txt'), isTrue);
      expect(reports, isEmpty);
    });
  });

  group('shareFiles', () {
    test('reports the hand-off when the share sheet was started', () async {
      expect(await api.shareFiles(vault, ['a.txt']), isTrue);
      expect(reports, [true]);
    });

    test('withdraws it when the share sheet could not be started', () async {
      reply = false;
      expect(await api.shareFiles(vault, ['a.txt']), isFalse);
      expect(reports, [true, false]);
    });

    test('an empty selection launches nothing and reports nothing', () async {
      expect(await api.shareFiles(vault, const []), isFalse);
      expect(reports, isEmpty);
      expect(calls, isEmpty);
    });
  });

  group('installApk', () {
    test('keeps the hand-off once the installer is up', () async {
      reply = 'started';
      expect(await api.installApk(vault, 'a.apk'), 'started');
      expect(reports, [true]);
    });

    test('withdraws it when the installer was not started', () async {
      reply = 'permissionRequired';
      expect(await api.installApk(vault, 'a.apk'), 'permissionRequired');
      expect(reports, [true, false]);
    });

    test('withdraws it when the call fails, returning null as before', () async {
      failWith = true;
      expect(await api.installApk(vault, 'a.apk'), isNull);
      expect(reports, [true, false]);
    });

    test('a plain local file needs no vault session: no report', () async {
      reply = 'started';
      expect(await api.installApk(localStorage, 'a.apk'), 'started');
      expect(reports, isEmpty);
    });
  });
}
