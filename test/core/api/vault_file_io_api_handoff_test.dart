import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart' show ExternalHandoff;

/// Launching another app that reads from an unlocked vault is reported to the
/// session lock (`onExternalHandoff`): `direct` or `chooser` before the launch,
/// and `withdrawn` when it turned out not to have started, so a mark that was
/// never used does not excuse the person's next ordinary departure. A chooser
/// is always given a request id, which is what makes the system report the app
/// the person picks.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/file-io-handoff');
  final reports = <ExternalHandoff>[];
  final calls = <MethodCall>[];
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

  Object? argument(String name) => (calls.single.arguments as Map)[name];

  setUp(() {
    reports.clear();
    calls.clear();
    reply = true;
    failWith = false;
    api = VaultFileIoApi(channel, onExternalHandoff: reports.add);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (failWith) throw PlatformException(code: 'boom');
      return reply;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('openWithApp', () {
    test('through the chooser: reports a chooser hand-off and asks for the pick to be reported', () async {
      expect(await api.openWithApp(vault, 'a.txt'), isTrue);
      expect(reports, [ExternalHandoff.chooser]);
      expect(argument('requestId'), isA<String>().having((id) => id.isNotEmpty, 'not empty', isTrue));
    });

    test('keeps the request id the caller already asked for', () async {
      await api.openWithApp(vault, 'a.txt', requestId: 'remember-1');
      expect(argument('requestId'), 'remember-1');
    });

    test('a remembered app is started directly: a direct hand-off, no request id invented', () async {
      expect(await api.openWithApp(vault, 'a.txt', packageName: 'org.example.viewer'), isTrue);
      expect(reports, [ExternalHandoff.direct]);
      expect(argument('requestId'), isNull);
    });

    test('withdraws the hand-off when nothing was started', () async {
      reply = false;
      expect(await api.openWithApp(vault, 'a.txt'), isFalse);
      expect(reports, [ExternalHandoff.chooser, ExternalHandoff.withdrawn]);
    });

    test('withdraws the hand-off when the launch throws, and still throws', () async {
      failWith = true;
      await expectLater(
        api.openWithApp(vault, 'a.txt'),
        throwsA(isA<PlatformException>()),
      );
      expect(reports, [ExternalHandoff.chooser, ExternalHandoff.withdrawn]);
    });

    test('plain on-device storage has no vault session to protect: no report', () async {
      expect(await api.openWithApp(localStorage, 'a.txt'), isTrue);
      expect(reports, isEmpty);
    });
  });

  group('shareFiles', () {
    test('reports a chooser hand-off and asks for the pick to be reported', () async {
      expect(await api.shareFiles(vault, ['a.txt']), isTrue);
      expect(reports, [ExternalHandoff.chooser]);
      expect(argument('requestId'), isA<String>().having((id) => id.isNotEmpty, 'not empty', isTrue));
    });

    test('withdraws it when the share sheet could not be started', () async {
      reply = false;
      expect(await api.shareFiles(vault, ['a.txt']), isFalse);
      expect(reports, [ExternalHandoff.chooser, ExternalHandoff.withdrawn]);
    });

    test('an empty selection launches nothing and reports nothing', () async {
      expect(await api.shareFiles(vault, const []), isFalse);
      expect(reports, isEmpty);
      expect(calls, isEmpty);
    });
  });

  group('installApk', () {
    test('keeps the direct hand-off once the installer is up', () async {
      reply = 'started';
      expect(await api.installApk(vault, 'a.apk'), 'started');
      expect(reports, [ExternalHandoff.direct]);
    });

    test('withdraws it when the installer was not started', () async {
      reply = 'permissionRequired';
      expect(await api.installApk(vault, 'a.apk'), 'permissionRequired');
      expect(reports, [ExternalHandoff.direct, ExternalHandoff.withdrawn]);
    });

    test('withdraws it when the call fails, returning null as before', () async {
      failWith = true;
      expect(await api.installApk(vault, 'a.apk'), isNull);
      expect(reports, [ExternalHandoff.direct, ExternalHandoff.withdrawn]);
    });

    test('a plain local file needs no vault session: no report', () async {
      reply = 'started';
      expect(await api.installApk(localStorage, 'a.apk'), 'started');
      expect(reports, isEmpty);
    });
  });
}
