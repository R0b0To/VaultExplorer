import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/features/camera/quick_capture_save_target_sheet.dart';

const _engineChannel = MethodChannel('test/quick-capture-engine');
const _scratchpadChannel = MethodChannel(
  'com.aeidolon.vaultexplorer/quickcapture',
);

QuickCaptureSaveTargets _targets({
  bool inbox = false,
  bool device = false,
  String? uri,
  String? name,
  bool usable = false,
  String mode = 'ask',
  String? last,
  bool stash = false,
}) => (
  inboxEnabled: inbox,
  deviceSaveEnabled: device,
  deviceFolderName: name,
  deviceFolderUri: uri,
  deviceFolderUsable: usable,
  defaultMode: mode,
  lastTarget: last,
  stashOnShutter: stash,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(_engineChannel, null);
    messenger.setMockMethodCallHandler(_scratchpadChannel, null);
  });

  group('quickCaptureOffersExtraTargets', () {
    test('is false when only the vault is available, so saving is unchanged', () {
      expect(quickCaptureOffersExtraTargets(_targets()), isFalse);
    });

    test('is true when either extra target is on', () {
      expect(quickCaptureOffersExtraTargets(_targets(inbox: true)), isTrue);
      expect(
        quickCaptureOffersExtraTargets(
          _targets(device: true, uri: 'content://x', name: 'DCIM', usable: true),
        ),
        isTrue,
      );
    });
  });

  group('quickCaptureTargetWithoutAsking', () {
    QuickCaptureSaveTargets all({String mode = 'ask', String? last}) => _targets(
      inbox: true,
      device: true,
      uri: 'content://tree/x',
      name: 'Camera',
      usable: true,
      mode: mode,
      last: last,
    );

    test('goes to the vault, as always, when nothing else is on offer', () {
      expect(
        quickCaptureTargetWithoutAsking(_targets(mode: 'app')),
        QuickCaptureSaveTarget.vault,
      );
    });

    test('asks (null) while the default is "ask"', () {
      expect(quickCaptureTargetWithoutAsking(all()), isNull);
    });

    test('uses the named default without asking', () {
      expect(
        quickCaptureTargetWithoutAsking(all(mode: 'app')),
        QuickCaptureSaveTarget.appStorage,
      );
      expect(
        quickCaptureTargetWithoutAsking(all(mode: 'device')),
        QuickCaptureSaveTarget.deviceFolder,
      );
      expect(
        quickCaptureTargetWithoutAsking(all(mode: 'vault')),
        QuickCaptureSaveTarget.vault,
      );
    });

    test('"last" repeats the last pick, and asks when there is none', () {
      expect(
        quickCaptureTargetWithoutAsking(all(mode: 'last', last: 'device')),
        QuickCaptureSaveTarget.deviceFolder,
      );
      expect(quickCaptureTargetWithoutAsking(all(mode: 'last')), isNull);
      expect(
        quickCaptureTargetWithoutAsking(all(mode: 'last', last: 'nonsense')),
        isNull,
      );
    });

    test('a default that cannot be used right now asks instead of redirecting', () {
      // Device folder gone: the sheet must show up and say why.
      expect(
        quickCaptureTargetWithoutAsking(
          _targets(
            inbox: true,
            device: true,
            uri: 'content://tree/x',
            usable: false,
            mode: 'device',
          ),
        ),
        isNull,
      );
      // App storage switched off since "last time" was recorded.
      expect(
        quickCaptureTargetWithoutAsking(
          _targets(
            device: true,
            uri: 'content://tree/x',
            usable: true,
            mode: 'last',
            last: 'app',
          ),
        ),
        isNull,
      );
    });

    test('target keys round trip', () {
      for (final t in QuickCaptureSaveTarget.values) {
        expect(
          quickCaptureSaveTargetFromKey(quickCaptureSaveTargetKey(t)),
          t,
        );
      }
      expect(quickCaptureSaveTargetFromKey(null), isNull);
      expect(quickCaptureSaveTargetFromKey('ask'), isNull);
    });
  });

  group('quickCaptureSelectableModes', () {
    test('offers only the targets that are switched on', () {
      expect(quickCaptureSelectableModes(_targets()), ['ask', 'last', 'vault']);
      expect(
        quickCaptureSelectableModes(_targets(inbox: true)),
        ['ask', 'last', 'vault', 'app'],
      );
      expect(
        quickCaptureSelectableModes(
          _targets(device: true, uri: 'content://tree/x', usable: true),
        ),
        ['ask', 'last', 'vault', 'device'],
      );
    });
  });

  group('setQuickCaptureSaveBehavior', () {
    test('sends only the behaviour, never a target or a folder', () async {
      MethodCall? seen;
      messenger.setMockMethodCallHandler(_engineChannel, (call) async {
        seen = call;
        return true;
      });
      final ok = await const QuickCaptureApi(_engineChannel)
          .setQuickCaptureSaveBehavior(defaultMode: 'app', stashOnShutter: true);
      expect(ok, isTrue);
      expect(seen!.method, 'setQuickCaptureSaveBehavior');
      expect(
        (seen!.arguments as Map).keys.toSet(),
        {'defaultMode', 'stashOnShutter'},
      );
    });

    test('a failed write reports false instead of throwing', () async {
      messenger.setMockMethodCallHandler(_engineChannel, (call) async {
        throw PlatformException(code: 'boom');
      });
      final ok = await const QuickCaptureApi(_engineChannel)
          .setQuickCaptureSaveBehavior(defaultMode: 'ask', stashOnShutter: false);
      expect(ok, isFalse);
    });
  });

  group('getQuickCaptureSaveTargets', () {
    test('reads the native snapshot', () async {
      messenger.setMockMethodCallHandler(_engineChannel, (call) async {
        expect(call.method, 'getQuickCaptureSaveTargets');
        return <String, Object?>{
          'inboxEnabled': true,
          'deviceSaveEnabled': true,
          'deviceFolderName': 'Camera',
          'deviceFolderUri': 'content://tree/camera',
          'deviceFolderUsable': false,
          'defaultMode': 'last',
          'lastTarget': 'app',
          'stashOnShutter': true,
        };
      });
      final t = await const QuickCaptureApi(_engineChannel)
          .getQuickCaptureSaveTargets();
      expect(t.inboxEnabled, isTrue);
      expect(t.deviceSaveEnabled, isTrue);
      expect(t.deviceFolderName, 'Camera');
      expect(t.deviceFolderUri, 'content://tree/camera');
      expect(t.deviceFolderUsable, isFalse);
      expect(t.defaultMode, 'last');
      expect(t.lastTarget, 'app');
      expect(t.stashOnShutter, isTrue);
    });

    test('a failed read offers nothing extra, never a plaintext save', () async {
      messenger.setMockMethodCallHandler(_engineChannel, (call) async {
        throw PlatformException(code: 'boom');
      });
      final t = await const QuickCaptureApi(_engineChannel)
          .getQuickCaptureSaveTargets();
      expect(t.inboxEnabled, isFalse);
      expect(t.deviceSaveEnabled, isFalse);
      expect(t.deviceFolderUri, isNull);
      expect(t.defaultMode, 'ask');
      expect(t.stashOnShutter, isFalse);
      expect(quickCaptureOffersExtraTargets(t), isFalse);
    });
  });

  group('inbox calls', () {
    test('listInbox maps entries and tolerates a missing list', () async {
      messenger.setMockMethodCallHandler(_scratchpadChannel, (call) async {
        expect(call.method, 'inboxList');
        return <Map<String, Object?>>[
          {
            'id': 'a' * 32,
            'kind': 'video',
            'createdAtMs': 1700000000000,
            'durationMs': 4500,
            'sizeBytes': 123456,
            'hasThumbnail': true,
            'readable': true,
          },
          {'id': 'b' * 32, 'kind': 'unknown', 'readable': false},
        ];
      });
      final entries =
          await const QuickCaptureApi(_engineChannel).listInbox();
      expect(entries, hasLength(2));
      expect(entries[0].isVideo, isTrue);
      expect(entries[0].durationMs, 4500);
      expect(entries[0].hasThumbnail, isTrue);
      expect(entries[1].isVideo, isFalse);
      expect(entries[1].readable, isFalse);
      expect(entries[1].sizeBytes, 0);
    });

    test('saveToInbox reports failure instead of throwing', () async {
      messenger.setMockMethodCallHandler(_scratchpadChannel, (call) async {
        throw PlatformException(code: 'nope');
      });
      final r = await const QuickCaptureApi(_engineChannel).saveToInbox(
        isVideo: false,
        photoBytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(r.success, isFalse);
      expect(r.id, isNull);
    });

    test('saveToInbox sends the photo and its kind', () async {
      MethodCall? seen;
      messenger.setMockMethodCallHandler(_scratchpadChannel, (call) async {
        seen = call;
        return <String, Object?>{'success': true, 'id': 'c' * 32};
      });
      final r = await const QuickCaptureApi(_engineChannel).saveToInbox(
        isVideo: false,
        photoBytes: Uint8List.fromList([9, 8, 7]),
        thumbnail: Uint8List.fromList([1]),
      );
      expect(r.success, isTrue);
      expect(r.id, 'c' * 32);
      expect(seen!.method, 'saveToInbox');
      expect(seen!.arguments['kind'], 'photo');
      expect(seen!.arguments['sessionToken'], isNull);
    });

    test('a device-folder save that throws is a failure, not a crash', () async {
      messenger.setMockMethodCallHandler(_scratchpadChannel, (call) async {
        throw PlatformException(code: 'nope');
      });
      final r = await const QuickCaptureApi(_engineChannel).saveToDeviceFolder(
        treeUri: 'content://tree/x',
        displayName: 'IMG_1.jpg',
        mimeType: 'image/jpeg',
        photoBytes: Uint8List.fromList([1]),
      );
      expect(r.success, isFalse);
    });
  });
}
