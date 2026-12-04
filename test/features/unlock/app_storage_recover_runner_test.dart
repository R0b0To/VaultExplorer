import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_storage_api.dart';
import 'package:vaultexplorer/features/unlock/app_storage_recover_runner.dart';

AppStorageVault _file(String name) => AppStorageVault(
  uri: 'file:///data/user/0/pkg/files/vaults/$name',
  name: name,
  isDirectory: false,
  sizeBytes: -1,
);

void main() {
  group('openAppStorageVaultsWith', () {
    test('keeps going after a success, so every vault the password opens is found', () async {
      final tried = <String>[];
      final opened = await openAppStorageVaultsWith(
        vaults: [_file('a.hc'), _file('b.hc'), _file('c.hc')],
        skipUris: const {},
        attempt: (vault, _) async {
          tried.add(vault.name);
          return vault.name != 'c.hc';
        },
      );

      expect(opened, 2);
      expect(tried, ['a.hc', 'b.hc', 'c.hc']);
    });

    test('passes over vaults that are already on the list', () async {
      final known = _file('a.hc');
      final tried = <String>[];
      final opened = await openAppStorageVaultsWith(
        vaults: [known, _file('b.hc')],
        skipUris: {known.uri},
        attempt: (vault, _) async {
          tried.add(vault.name);
          return true;
        },
      );

      expect(opened, 1);
      expect(tried, ['b.hc']);
    });

    test('a vault that opens nothing leaves the count at zero', () async {
      final opened = await openAppStorageVaultsWith(
        vaults: [_file('a.hc'), _file('b.hc')],
        skipUris: const {},
        attempt: (_, _) async => false,
      );

      expect(opened, 0);
    });

    test('one attempt that throws does not end the walk', () async {
      final tried = <String>[];
      final opened = await openAppStorageVaultsWith(
        vaults: [_file('a.hc'), _file('b.hc')],
        skipUris: const {},
        attempt: (vault, _) async {
          tried.add(vault.name);
          if (vault.name == 'a.hc') throw StateError('native failure');
          return true;
        },
      );

      expect(opened, 1);
      expect(tried, ['a.hc', 'b.hc']);
    });

    test('stops when cancelled', () async {
      final tried = <String>[];
      var cancelled = false;
      await openAppStorageVaultsWith(
        vaults: [_file('a.hc'), _file('b.hc'), _file('c.hc')],
        skipUris: const {},
        isCancelled: () => cancelled,
        attempt: (vault, _) async {
          tried.add(vault.name);
          cancelled = true;
          return false;
        },
      );

      expect(tried, ['a.hc']);
    });

    group('folder vaults', () {
      late Directory root;

      setUp(() {
        root = Directory.systemTemp.createTempSync('app_storage_recover_');
      });

      tearDown(() {
        root.deleteSync(recursive: true);
      });

      AppStorageVault folder(String name, {String? rootFile}) {
        final dir = Directory('${root.path}${Platform.pathSeparator}$name')
          ..createSync();
        if (rootFile != null) {
          File('${dir.path}${Platform.pathSeparator}$rootFile').writeAsStringSync('x');
        }
        return AppStorageVault(
          uri: Uri.directory(dir.path).toString(),
          name: name,
          isDirectory: true,
          sizeBytes: -1,
        );
      }

      test('hands the detected format to the attempt and skips folders that are no vault', () async {
        final notes = folder('Notes', rootFile: 'gocryptfs.conf');
        final junk = folder('junk');
        final formats = <String, String?>{};

        final opened = await openAppStorageVaultsWith(
          vaults: [junk, notes],
          skipUris: const {},
          attempt: (vault, format) async {
            formats[vault.name] = format;
            return true;
          },
        );

        expect(opened, 1);
        expect(formats, {'Notes': 'gocryptfs'});
      });
    });
  });
}
