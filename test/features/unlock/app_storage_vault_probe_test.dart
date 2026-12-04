import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/unlock/app_storage_vault_probe.dart';

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('app_storage_probe_');
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  void touch(String name) =>
      File('${dir.path}${Platform.pathSeparator}$name').writeAsStringSync('x');

  group('sniffFolderVaultFormat', () {
    test('recognises each folder-vault format by its root file', () async {
      touch('gocryptfs.conf');
      expect(await sniffFolderVaultFormat(dir), 'gocryptfs');
    });

    test('recognises CryFS', () async {
      touch('cryfs.config');
      expect(await sniffFolderVaultFormat(dir), 'cryfs');
    });

    test('recognises Cryptomator by either key file', () async {
      touch('masterkey.cryptomator');
      expect(await sniffFolderVaultFormat(dir), 'cryptomator');
      touch('vault.cryptomator');
      expect(await sniffFolderVaultFormat(dir), 'cryptomator');
    });

    test('is null for a folder that is no vault', () async {
      touch('notes.txt');
      expect(await sniffFolderVaultFormat(dir), isNull);
    });

    test('is null for an empty folder', () async {
      expect(await sniffFolderVaultFormat(dir), isNull);
    });
  });

  group('appStoragePathOf', () {
    test('decodes a file URI to its path', () {
      expect(
        appStoragePathOf('file:///data/user/0/pkg/files/vaults/My%20vault.hc'),
        '/data/user/0/pkg/files/vaults/My vault.hc',
        skip: Platform.isWindows ? 'POSIX path shape' : null,
      );
    });

    test('is null for anything that is not a file URI', () {
      expect(appStoragePathOf('content://tree/primary%3AVault'), isNull);
      expect(appStoragePathOf('composite:file:///a'), isNull);
    });
  });
}
