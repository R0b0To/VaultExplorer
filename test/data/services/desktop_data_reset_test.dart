import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/data/services/desktop_data_reset.dart';

void main() {
  late Directory root;
  late Directory records;
  late Directory support;
  late Directory documents;

  File put(Directory dir, String name) => File(p.join(dir.path, name))
    ..createSync(recursive: true)
    ..writeAsStringSync('x');

  setUp(() {
    root = Directory.systemTemp.createTempSync('ve_reset');
    records = Directory(p.join(root.path, 'local', 'data'))..createSync(recursive: true);
    support = Directory(p.join(root.path, 'roaming'))..createSync();
    documents = Directory(p.join(root.path, 'docs'))..createSync();
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('removes app data and keeps mounts, other documents and link targets', () async {
    put(records, 'containers_v2.json');
    final stored = put(support, 'flutter_secure_storage.dat');
    final legacy = put(documents, 'app_settings.json');
    final ownDocument = put(documents, 'notes.json');
    final mounted = put(Directory(p.join(support.path, 'mnt', 'vault')), 'secret.txt');
    final outside = put(Directory(p.join(root.path, 'elsewhere')), 'keep.txt');
    Link(p.join(support.path, 'link')).createSync(outside.parent.path);

    var cleared = false;
    final failed = await eraseDesktopData(
      records: records,
      support: support,
      documents: documents,
      clearSecrets: () async => cleared = true,
    );

    expect(failed, isEmpty);
    expect(cleared, isTrue);
    expect(records.existsSync(), isFalse);
    expect(stored.existsSync(), isFalse);
    expect(legacy.existsSync(), isFalse);
    expect(ownDocument.existsSync(), isTrue);
    expect(mounted.existsSync(), isTrue);
    expect(outside.existsSync(), isTrue);
    expect(Link(p.join(support.path, 'link')).existsSync(), isFalse);
  });

  test('reports a secret store that would not clear', () async {
    final failed = await eraseDesktopData(records: records, support: support, clearSecrets: () async => false);
    expect(failed, [secretStoreLabel]);
  });
}
