import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

MountedContainer _local(String uri) => buildLocalStorageContainer(
      rootPath: uri,
      displayName: 'Local',
    );

MountedContainer _saf(String uri) => MountedContainer(
      uri: uri,
      displayName: 'SAF',
      volId: -101,
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 1,
      freeSpace: 1,
    );

void main() {
  group('localPathOrUri', () {
    test('raw storage keeps every character of the name', () {
      final c = _local('/storage/emulated/0');
      expect(
        c.localPathOrUri('Download/abc#123%zzz.zip'),
        '/storage/emulated/0/Download/abc#123%zzz.zip',
      );
      expect(c.localPathOrUri('a%25b.zip'), '/storage/emulated/0/a%25b.zip');
    });

    test('a SAF location gets the path appended as encoded segments', () {
      final c = _saf(
        'content://com.android.externalstorage.documents/tree/primary%3ADocs',
      );
      final out = Uri.parse(c.localPathOrUri('sub/abc#1%2.zip'));
      // '#' and '%' stay in the path instead of becoming a fragment / escape.
      expect(out.hasFragment, isFalse);
      expect(out.pathSegments, ['tree', 'primary:Docs', 'sub', 'abc#1%2.zip']);
    });
  });
}
