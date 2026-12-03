import 'package:flutter/services.dart' show MethodCall, MethodChannel, PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/veracrypt_tool_outcomes.dart';
import 'package:vaultexplorer/core/api/veracrypt_tools_api.dart';

// The one table that says what a Volume tools outcome code means, used for Android and desktop alike. The tests here
// pin every code, message and file system name that VeraCryptToolsHandlers.kt and desktop_volume_tools.dart used to
// each spell out on their own, and the way VeraCryptToolsApi applies the table to what the channel answers.

Matcher _failure(String code, [String? message]) => predicate<VolumeToolFailure>(
      (f) => f.code == code && (message == null || f.message == message),
      'failure $code${message == null ? '' : ' "$message"'}',
    );

Matcher _refused(String code, [String? message]) => throwsA(
      isA<VeraCryptToolsException>()
          .having((e) => e.code, 'code', code)
          .having((e) => e.message, 'message', message == null ? isNotNull : equals(message)),
    );

void main() {
  group('expand / grow outcomes', () {
    test('every outcome keeps its code and message', () {
      const veracrypt = VolumeToolKind.veracrypt;
      const luks = VolumeToolKind.luks;
      const bitlocker = VolumeToolKind.bitlocker;
      expect(expandFailure(veracrypt, 1), _failure('PASSWORD_INCORRECT', 'Incorrect password'));
      expect(
        expandFailure(veracrypt, 2),
        _failure('NOT_EXPANDABLE', 'Only a standard volume that fills its container can be expanded.'),
      );
      expect(
        expandFailure(luks, 2),
        _failure('NOT_EXPANDABLE', 'This LUKS container uses an unsupported segment layout or inconsistent metadata.'),
      );
      expect(expandFailure(bitlocker, 2), _failure('NOT_EXPANDABLE'));
      expect(expandFailure(veracrypt, 3), _failure('NOT_LARGER', 'The new size must be larger than the current size.'));
      expect(expandFailure(veracrypt, 5), _failure('KEYFILE_ERROR', 'A keyfile could not be read.'));
      expect(expandFailure(luks, 6), _failure('NOT_LUKS', 'The selected file is not a LUKS container.'));
      expect(expandFailure(luks, 7), _failure('INVALID_HEADER', 'The LUKS header is damaged or unsupported.'));
      expect(expandFailure(bitlocker, 7), _failure('INVALID_HEADER'));
      expect(
        expandFailure(veracrypt, 8),
        _failure('CONTAINER_IN_USE', 'Close the unlocked volume before expanding or growing its file system.'),
      );
      expect(expandFailure(bitlocker, 9), _failure('NOT_BITLOCKER'));
      expect(expandFailure(bitlocker, 10), _failure('DISK_UNSUPPORTED'));
      expect(expandFailure(bitlocker, 11), _failure('PARTITION_UNSUPPORTED'));
      expect(expandFailure(veracrypt, 4), _failure('IO_ERROR', 'Could not complete the volume operation (code 4)'));
      expect(expandFailure(veracrypt, 99), _failure('IO_ERROR', 'Could not complete the volume operation (code 99)'));
    });

    test('the BitLocker I/O message points at "Grow file system only"', () {
      final bitlocker = expandFailure(VolumeToolKind.bitlocker, 4);
      expect(bitlocker.code, 'IO_ERROR');
      expect(bitlocker.message, contains('Grow file system only'));
      expect(expandFailure(VolumeToolKind.luks, 4).message, isNot(contains('Grow file system only')));
    });

    test('the BitLocker wording differs from the others only where the format does', () {
      expect(expandFailure(VolumeToolKind.bitlocker, 2).message, contains('BitLocker'));
      expect(expandFailure(VolumeToolKind.bitlocker, 7).message, contains('BitLocker metadata'));
      expect(expandFailure(VolumeToolKind.veracrypt, 7).message, expandFailure(VolumeToolKind.luks, 7).message);
    });
  });

  group('hidden volume outcomes', () {
    test('every refusal keeps its code and message', () {
      expect(hiddenFailure(1), _failure('PASSWORD_INCORRECT', 'Incorrect password'));
      expect(
        hiddenFailure(2),
        _failure('UNSUPPORTED_FS', "The outer volume's file system must be FAT, exFAT or NTFS to host a hidden volume."),
      );
      expect(
        hiddenFailure(3),
        _failure('NO_SPACE', 'There is not enough free space at the end of the outer volume for a hidden volume of that size.'),
      );
      expect(hiddenFailure(5), _failure('KEYFILE_ERROR', 'A keyfile could not be read.'));
      expect(
        hiddenFailure(6),
        _failure(
          'INVALID_VOLUME',
          'Only a standard volume that fills its container can host a hidden volume, and the hidden password must differ from the outer one.',
        ),
      );
      expect(hiddenFailure(4), _failure('IO_ERROR', 'Operation failed (code 4)'));
      expect(hiddenFailure(42), _failure('IO_ERROR', 'Operation failed (code 42)'));
    });
  });

  group('file system names and steps', () {
    test('FsGrowStatus codes map onto the result the screen shows', () {
      expect(
        [for (var c = 0; c <= 5; c++) FileSystemGrowResult.fromCode(c)],
        [
          FileSystemGrowResult.grown,
          FileSystemGrowResult.alreadyFills,
          FileSystemGrowResult.unsupported,
          FileSystemGrowResult.needsCheck,
          FileSystemGrowResult.busy,
          FileSystemGrowResult.failed,
        ],
      );
      expect(FileSystemGrowResult.fromCode(-1), FileSystemGrowResult.notRun);
      expect(FileSystemGrowResult.fromCode(6), FileSystemGrowResult.notRun);
    });

    test('file system kind codes', () {
      expect(
        [for (var k = 0; k <= 9; k++) fileSystemKindName(k)],
        ['', 'FAT12', 'FAT16', 'FAT32', 'exFAT', 'NTFS', 'ext2', 'ext3', 'ext4', ''],
      );
    });
  });

  group('VeraCryptToolsApi applies the table to what the channel answers', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('volume_tools_test');
    late VeraCryptToolsApi api;
    Object? Function(MethodCall call)? answer;

    setUp(() {
      api = const VeraCryptToolsApi(channel);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        final a = answer;
        if (a == null) return null;
        final r = a(call);
        if (r is PlatformException) throw r;
        return r;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    });

    test('an expand that went through carries the file system step and name', () async {
      answer = (_) => {'outcome': 0, 'fsStatus': 0, 'fsKind': 8};
      final info = await api.expandContainer(uri: '/c.hc', password: 'pw', newSizeBytes: 10);
      expect(info.result, FileSystemGrowResult.grown);
      expect(info.fileSystemName, 'ext4');

      answer = (_) => {'outcome': 0, 'fsStatus': -1, 'fsKind': 0};
      final notRun = await api.growLuksFileSystem(uri: '/c.img', password: 'pw');
      expect(notRun.result, FileSystemGrowResult.notRun);
      expect(notRun.fileSystemName, '');
    });

    test('a refusal becomes the error of the format that was called', () async {
      answer = (_) => {'outcome': 2, 'fsStatus': -1, 'fsKind': 0};
      await expectLater(
        api.expandContainer(uri: '/c.hc', password: 'pw', newSizeBytes: 10),
        _refused('NOT_EXPANDABLE', 'Only a standard volume that fills its container can be expanded.'),
      );
      await expectLater(
        api.expandLuksContainer(uri: '/c.img', password: 'pw', newSizeBytes: 10),
        _refused('NOT_EXPANDABLE', 'This LUKS container uses an unsupported segment layout or inconsistent metadata.'),
      );
      await expectLater(
        api.expandBitLockerContainer(uri: '/c.vhd', password: 'pw', newSizeBytes: 10),
        _refused('NOT_EXPANDABLE'),
      );
      await expectLater(api.growBitLockerFileSystem(uri: '/c.vhd', password: 'pw'), _refused('NOT_EXPANDABLE'));
    });

    test('an answer without an outcome is an I/O error, never a success', () async {
      answer = (_) => null;
      await expectLater(api.growFileSystem(uri: '/c', password: 'pw'), _refused('IO_ERROR'));
      answer = (_) => {'fsStatus': 0, 'fsKind': 5};
      await expectLater(api.growFileSystem(uri: '/c', password: 'pw'), _refused('IO_ERROR'));
    });

    test('a call that never reached the engine keeps the code the handler gave it', () async {
      answer = (_) => PlatformException(code: 'INVALID_ARGS', message: 'uri is required');
      await expectLater(api.growFileSystem(uri: '', password: 'pw'), _refused('INVALID_ARGS', 'uri is required'));
    });

    test('hidden volume: analyze returns the numbers, a refusal throws', () async {
      answer = (_) => {'outcome': 0, 'fsKind': 5, 'clusterSize': 4096, 'maxHiddenBytes': 123456};
      final info = await api.analyzeHiddenHost(uri: '/c.hc', password: 'pw');
      expect((info.fsKind, info.clusterSize, info.maxHiddenBytes), (5, 4096, 123456));

      answer = (_) => {'outcome': 3, 'fsKind': 0, 'clusterSize': 0, 'maxHiddenBytes': 0};
      await expectLater(api.analyzeHiddenHost(uri: '/c.hc', password: 'pw'), _refused('NO_SPACE'));
    });

    test('hidden volume: create succeeds on outcome 0 and throws on any other', () async {
      answer = (_) => {'outcome': 0};
      await api.createHiddenInExisting(uri: '/c.hc', outerPassword: 'o', hiddenPassword: 'h', hiddenSizeBytes: 1);

      answer = (_) => {'outcome': 6};
      await expectLater(
        api.createHiddenInExisting(uri: '/c.hc', outerPassword: 'o', hiddenPassword: 'h', hiddenSizeBytes: 1),
        _refused('INVALID_VOLUME'),
      );
      answer = (_) => null;
      await expectLater(
        api.createHiddenInExisting(uri: '/c.hc', outerPassword: 'o', hiddenPassword: 'h', hiddenSizeBytes: 1),
        _refused('IO_ERROR'),
      );
    });
  });
}
