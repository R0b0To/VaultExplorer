import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';

/// A cipher that only has to be reversible and to notice a wrong key; the real AES-GCM runs in the engine.
Uint8List _seal(Uint8List key, Uint8List plain) {
  final out = Uint8List(plain.length + 16);
  for (var i = 0; i < plain.length; i++) {
    out[i] = plain[i] ^ key[i % key.length];
  }
  for (var i = 0; i < 16; i++) {
    out[plain.length + i] = key[i];
  }
  return out;
}

Uint8List? _open(Uint8List key, Uint8List sealed) {
  if (sealed.length < 16) return null;
  final n = sealed.length - 16;
  for (var i = 0; i < 16; i++) {
    if (sealed[n + i] != key[i]) return null;
  }
  final out = Uint8List(n);
  for (var i = 0; i < n; i++) {
    out[i] = sealed[i] ^ key[i % key.length];
  }
  return out;
}

/// The OS key store as the app sees it: it can fail to answer, and it can refuse to store a new key.
class _KeyStore {
  final Map<String, Uint8List> keys = {};
  bool answering = true;
  bool storing = true;

  Future<Uint8List?> provide(String name, {required bool create}) async {
    if (answering && keys.containsKey(name)) return keys[name];
    if (!create || !storing) return null;
    return keys[name] = Uint8List.fromList(List<int>.generate(32, (i) => (i * 7 + name.length) & 0xFF));
  }
}

PrivateRecordFile _record(String name, Directory dir, _KeyStore store) => PrivateRecordFile(
  name,
  cryptoApi: _FakeCryptoApi(),
  directory: () async => dir,
  keyProvider: ({required bool create}) => store.provide(name, create: create),
  encrypt: ({required Uint8List key, required Uint8List iv, required Uint8List plaintext}) async => _seal(key, plaintext),
  decrypt: ({required Uint8List key, required Uint8List iv, required Uint8List ciphertextAndTag}) async =>
      _open(key, ciphertextAndTag),
);

class _FakePathProviderPlatform extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.docsPath);
  final String docsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => docsPath;
}

class _FakeCryptoApi implements VaultCryptoApi {
  @override
  Future<bool> deleteBiometricKey(String id) async => true;

  @override
  Future<bool> clearDerivedKey(String filePath, {bool removeExpiry = false}) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemorySecureStorage extends AppSecureStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read({required String key}) async => data[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async => data.remove(key);

  @override
  Future<Map<String, String>> readAll() async => Map.of(data);

  @override
  Future<Map<String, String>> readAllWithPrefixes(List<String> prefixes, {List<String> excludePrefixes = const []}) async => {
    for (final e in data.entries)
      if (prefixes.any(e.key.startsWith) && !excludePrefixes.any(e.key.startsWith)) e.key: e.value,
  };

  @override
  Future<bool> containsKey({required String key}) async => data.containsKey(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Directory privateDir;
  late _KeyStore keys;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('private_record_test_');
    privateDir = Directory('${tempDir.path}/private')..createSync();
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    keys = _KeyStore();
    SessionOnlyMode.enabled = false;
  });

  tearDown(() {
    SessionOnlyMode.enabled = false;
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('PrivateRecordFile', () {
    test('reads null when nothing is stored', () async {
      expect(await _record('vaults', privateDir, keys).read(), isNull);
    });

    test('stores the text sealed: the file never holds it in the clear', () async {
      const secret = '[{"uri":"C:/Users/me/Secret Vault.hc","label":"Taxes"}]';
      await _record('vaults', privateDir, keys).write(secret);
      final raw = File('${privateDir.path}/vaults.json').readAsStringSync();
      expect(raw, isNot(contains('Secret Vault')));
      expect(raw, isNot(contains('Taxes')));
      expect(raw, contains('__ve_sealed'));
      expect(File('${privateDir.path}/vaults.json.tmp').existsSync(), isFalse);
      expect(await _record('vaults', privateDir, keys).read(), secret);
    });

    test('refuses to read or overwrite a sealed record while its key is unavailable', () async {
      await _record('vaults', privateDir, keys).write('[1]');
      final file = File('${privateDir.path}/vaults.json');
      final before = file.readAsStringSync();

      keys.answering = false;
      await expectLater(_record('vaults', privateDir, keys).read(), throwsA(isA<PrivateRecordUnavailable>()));
      await expectLater(_record('vaults', privateDir, keys).write('[]'), throwsA(isA<PrivateRecordUnavailable>()));
      expect(file.readAsStringSync(), before);

      keys.answering = true;
      expect(await _record('vaults', privateDir, keys).read(), '[1]');
    });

    test('a record that does not open with the stored key is moved aside, not deleted', () async {
      await _record('vaults', privateDir, keys).write('[1]');
      keys.keys['vaults'] = Uint8List.fromList(List<int>.filled(32, 9)); // some other key
      expect(await _record('vaults', privateDir, keys).read(), isNull);
      expect(File('${privateDir.path}/vaults.json.unreadable').existsSync(), isTrue);
      expect(File('${privateDir.path}/vaults.json').existsSync(), isFalse);
      await _record('vaults', privateDir, keys).write('[2]');
      expect(await _record('vaults', privateDir, keys).read(), '[2]');
    });

    test('a cipher that cannot run leaves the record alone and writes nothing in the clear', () async {
      await _record('vaults', privateDir, keys).write('[1]');
      final file = File('${privateDir.path}/vaults.json');
      final before = file.readAsStringSync();
      final broken = PrivateRecordFile(
        'vaults',
        cryptoApi: _FakeCryptoApi(),
        directory: () async => privateDir,
        keyProvider: ({required bool create}) => keys.provide('vaults', create: create),
        encrypt: ({required Uint8List key, required Uint8List iv, required Uint8List plaintext}) async =>
            throw StateError('engine not loaded'),
        decrypt: ({required Uint8List key, required Uint8List iv, required Uint8List ciphertextAndTag}) async =>
            throw StateError('engine not loaded'),
      );

      await expectLater(broken.read(), throwsA(isA<PrivateRecordUnavailable>()));
      await expectLater(broken.write('[2]'), throwsA(isA<PrivateRecordUnavailable>()));
      expect(file.readAsStringSync(), before);
      expect(File('${file.path}.unreadable').existsSync(), isFalse);

      file.deleteSync();
      await expectLater(broken.write('[2]'), throwsA(isA<PrivateRecordUnavailable>()));
      expect(file.existsSync(), isFalse);
    });

    test('a second quarantined record does not replace the first', () async {
      final path = '${privateDir.path}/vaults.json';
      await _record('vaults', privateDir, keys).write('[1]');
      final first = File(path).readAsStringSync();
      keys.keys['vaults'] = Uint8List.fromList(List<int>.filled(32, 9));
      await _record('vaults', privateDir, keys).read();
      await _record('vaults', privateDir, keys).write('[2]');
      keys.keys['vaults'] = Uint8List.fromList(List<int>.filled(32, 5));
      await _record('vaults', privateDir, keys).read();

      expect(File('$path.unreadable').readAsStringSync(), first);
      expect(File('$path.unreadable.1').existsSync(), isTrue);
    });

    test('without any usable key store a new record is kept plain in the private folder, then upgraded', () async {
      keys.storing = false;
      await _record('other', privateDir, keys).write('[2]');
      expect(File('${privateDir.path}/other.json').readAsStringSync(), '[2]');
      expect(await _record('other', privateDir, keys).read(), '[2]');

      keys.storing = true;
      await _record('other', privateDir, keys).write('[3]');
      expect(File('${privateDir.path}/other.json').readAsStringSync(), contains('__ve_sealed'));
      expect(await _record('other', privateDir, keys).read(), '[3]');
    });

    test('every record has its own key', () async {
      await _record('a', privateDir, keys).write('[1]');
      await _record('b', privateDir, keys).write('[2]');
      expect(keys.keys.keys.toSet(), {'a', 'b'});
    });

    test('overlapping writes are serialised and the file stays valid', () async {
      final record = _record('conc', privateDir, keys);
      await Future.wait([for (var i = 0; i < 20; i++) record.write('[$i]')]);
      expect(await record.read(), '[19]');
    });
  });

  group('ContainerRepository with the private store', () {
    late _MemorySecureStorage secure;

    ContainerRepository repoFor() =>
        ContainerRepository.withCryptoApi(_FakeCryptoApi(), secure, _record('containers_v2', privateDir, keys));

    ContainerRecord record(String uri, String label) =>
        ContainerRecord(uri: uri, label: label, containerFormat: 'veracrypt', unlockMethod: ContainerUnlockMethod.password);

    setUp(() => secure = _MemorySecureStorage());

    test('the vault list goes to the private encrypted file, never to the Documents folder', () async {
      await repoFor().save(record(r'C:\Vaults\taxes.hc', 'Taxes'));

      expect(File('${tempDir.path}/containers_v2.json').existsSync(), isFalse);
      final raw = File('${privateDir.path}/containers_v2.json').readAsStringSync();
      expect(raw, isNot(contains('taxes.hc')));
      expect(raw, isNot(contains('Taxes')));

      final reopened = await repoFor().loadAll();
      expect(reopened.keys, [r'C:\Vaults\taxes.hc']);
      expect(reopened[r'C:\Vaults\taxes.hc']!.label, 'Taxes');
    });

    test('a vault list that cannot be opened is never saved over', () async {
      await repoFor().save(record(r'C:\Vaults\a.hc', 'A'));
      final file = File('${privateDir.path}/containers_v2.json');
      final before = file.readAsStringSync();

      keys.answering = false;
      final blind = repoFor();
      expect(await blind.loadAll(), isEmpty);
      await blind.save(record(r'C:\Vaults\b.hc', 'B')); // must not replace the real list with just B
      expect(file.readAsStringSync(), before);

      keys.answering = true;
      expect((await blind.loadAll()).keys, [r'C:\Vaults\a.hc']); // retried on the next load
    });

    test('session-only mode keeps vault identity off the disk', () async {
      SessionOnlyMode.enabled = true;
      final repo = repoFor();
      await repo.save(record(r'C:\Vaults\secret.hc', 'Secret'));

      expect(Directory(privateDir.path).listSync(), isEmpty);
      expect((await repo.loadAll()).keys, [r'C:\Vaults\secret.hc']); // still usable for this session
      expect((await repoFor().loadAll()), isEmpty); // gone for the next start
    });
  });
}
