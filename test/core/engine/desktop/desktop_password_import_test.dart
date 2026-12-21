import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/csv_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_interchange_service.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';

// End to end: a CSV is decoded, imported into a real container on the desktop engine, and read back.
//
// Everything below the two API classes is real: the CSV codec, PasswordInterchangeService,
// VaultItemsService, and the native engine writing a FAT filesystem inside an encrypted container
// file. What is replaced is only the method channel hop (VaultFileIoApi -> DesktopEngineHost), with
// the same engine calls the host makes for these methods.
//
// Needs the engine library (scripts/build_desktop_engine.sh). Where it is not built the tests are
// skipped, so `flutter test` stays green on a machine without it. To run them:
//   VE_ENGINE_LIBRARY=build/desktop-engine/libvaultexplorer_engine.so flutter test <this file>

const _vol = 5;

VeNative? _openEngine() {
  for (final explicit in [null, 'build/desktop-engine/libvaultexplorer_engine.so']) {
    try {
      return VeNative.open(explicit);
    } on Object {
      // try the next place
    }
  }
  return null;
}

class _EngineFileIoApi extends VaultFileIoApi {
  _EngineFileIoApi(this.n) : super(const MethodChannel('test'));
  final VeNative n;

  @override
  Future<List<String>?> listDirectory(MountedContainer container, String dirPath, {bool refresh = false}) async {
    final (rc, entries) = n.listDirectory(container.volId, dirPath);
    return rc == veOk ? entries : null;
  }

  @override
  Future<bool> createDirectory(MountedContainer container, String dirPath) async =>
      n.createDirectory(container.volId, dirPath) == veOk;

  @override
  Future<int> getFileSize(MountedContainer container, String fileName) async => n.fileSize(container.volId, fileName);

  @override
  Future<Uint8List?> readFileChunk(MountedContainer container, String fileName, int offset, int length) async =>
      n.readFileChunk(container.volId, fileName, offset, length).$2;

  @override
  Future<bool> writeFileChunk(MountedContainer container, String fileName, int offset, Uint8List data) async =>
      n.writeFileChunk(container.volId, fileName, offset, data) == veOk;

  @override
  Future<bool> deleteFile(MountedContainer container, String fileName) async =>
      n.deleteFile(container.volId, fileName) == veOk;

  @override
  Future<bool> renameFile(MountedContainer container, String oldPath, String newPath) async =>
      n.renameFile(container.volId, oldPath, newPath) == veOk;
}

class _EngineLifecycleApi extends VaultLifecycleApi {
  _EngineLifecycleApi() : super(const MethodChannel('test'), VaultEngineEvents());

  // A block-device container has nothing to commit (see DesktopEngineHost._folderVaultFinishWrite).
  @override
  Future<bool> finishWrite(MountedContainer container, String fileName) async => true;
}

Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

const _protonCsv = 'type,name,url,autofillUrls,email,username,password,note,totp,createTime,modifyTime,vault\n'
    'login,Test,https://example.com/,,me@example.com,u,p,,,1700000000,1700000000,Personal\n'
    'login,host:8080,,,,admin,secret-2,,,1700000000,1700000000,Personal\n';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final engine = _openEngine();
  final skip = engine == null ? 'the desktop engine library is not built on this machine' : null;

  late Directory dir;
  late MountedContainer container;
  late VaultItemsService items;
  late PasswordInterchangeService service;
  late _EngineFileIoApi io;

  setUp(() {
    if (engine == null) return;
    dir = Directory.systemTemp.createTempSync('ve_import_test');
    final path = '${dir.path}/test.hc';
    expect(
      engine.createContainer(
        path: path,
        password: _bytes('test-password'),
        pim: 0,
        sizeBytes: 6 << 20,
        fileSystem: 'fat',
        quickFormat: true,
      ),
      veOk,
    );
    expect(engine.unlock(containerPath: path, password: _bytes('test-password'), pim: 0, volId: _vol), veOk);
    container = MountedContainer(
      uri: path,
      displayName: 'Test Vault',
      volId: _vol,
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 6 << 20,
      freeSpace: 5 << 20,
    );
    io = _EngineFileIoApi(engine);
    items = VaultItemsService(io, _EngineLifecycleApi());
    service = PasswordInterchangeService(io, items);
  });

  tearDown(() {
    if (engine == null) return;
    engine.lock(_vol);
    dir.deleteSync(recursive: true);
  });

  Future<List<String>> names(String dirPath) async =>
      RawEntry.parseAll(await io.listDirectory(container, dirPath) ?? const []).map((e) => e.name).toList();

  test('a Proton Pass CSV is imported into a FAT container and read back', () async {
    final decoded = await const CsvCodec().decode(_bytes(_protonCsv));
    expect(decoded.records, hasLength(2));

    final outcome = await service.importIntoVault(
      container: container,
      destFolderPath: '',
      records: decoded.records,
    );
    expect(outcome.errors, isEmpty);
    expect(outcome.imported, 2);
    expect(outcome.skipped, 0);

    // The second title holds a character FAT refuses in a file name: stored under a safe name,
    // with the real title kept inside the item. No temporary file is left behind.
    expect(await names(''), unorderedEquals(['Test.password', 'host_8080.password']));

    final first = await items.loadItem(container, 'Test.password');
    expect(first, isNotNull);
    expect(first!.title, 'Test');
    expect(first.fields['username'], 'u');
    expect(first.fields['password'], 'p');

    final second = await items.loadItem(container, 'host_8080.password');
    expect(second!.title, 'host:8080');
    expect(second.fields['password'], 'secret-2');
  }, skip: skip);

  test('importing the same file twice keeps both copies under distinct names', () async {
    final decoded = await const CsvCodec().decode(_bytes(_protonCsv));
    await service.importIntoVault(container: container, destFolderPath: '', records: decoded.records);
    final again = await service.importIntoVault(container: container, destFolderPath: '', records: decoded.records);
    expect(again.imported, 2);
    expect(await names(''), hasLength(4));
  }, skip: skip);

  test('a full top-level folder is reported per item, and a subfolder still takes the import', () async {
    // A FAT12/16 top-level folder has a fixed number of slots; long names use several each.
    expect(io.createDirectory(container, 'Logins'), completion(isTrue));
    final filler = [
      for (var i = 0; i < 300; i++)
        ExchangeRecord(type: VaultItemType.password, title: 'accounts.example-site-$i.co.uk', fields: {'password': 'x'}),
    ];
    final filled = await service.importIntoVault(container: container, destFolderPath: '', records: filler);
    expect(filled.imported, greaterThan(50), reason: 'the folder takes a good number of items first');
    expect(filled.skipped, greaterThan(0), reason: 'and then it is full');
    expect(filled.imported + filled.skipped, filler.length);
    expect(filled.errors, hasLength(filled.skipped));
    // Each skipped item carries a reason (which step failed), not a bare "could not save".
    for (final error in filled.errors) {
      expect(error, matches(RegExp(r'^Could not save ".+": the .+\.$')));
    }

    // Every item reported as imported is really there and readable; nothing half-written remains.
    final top = await names('');
    expect(top.where((n) => n.endsWith('.tmp')), isEmpty);
    expect(top.where((n) => n.endsWith('.password')), hasLength(filled.imported));

    final decoded = await const CsvCodec().decode(_bytes(_protonCsv));
    final inFolder = await service.importIntoVault(container: container, destFolderPath: 'Logins', records: decoded.records);
    expect(inFolder.imported, 2);
    expect(inFolder.errors, isEmpty);
    expect((await items.loadItem(container, 'Logins/Test.password'))!.title, 'Test');
  }, skip: skip);
}
