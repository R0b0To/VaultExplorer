import 'package:test/test.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/picked_folder_container.dart';

void main() {
  group('containerForPickedFolder', () {
    test('prefers the document tree and is plain device storage', () {
      final c = containerForPickedFolder(
        path: '/storage/emulated/0/Export',
        treeUri: 'content://tree/primary%3AExport',
        displayName: 'Export',
      )!;

      expect(c.uri, 'content://tree/primary%3AExport');
      expect(c.displayName, 'Export');
      expect(c.isLocalStorage, isTrue);
      expect(c.isSafStorage, isTrue);
      expect(c.readOnly, isFalse);
    });

    test('falls back to the raw path', () {
      final c = containerForPickedFolder(
        path: '/storage/ABCD-1234/Export',
        displayName: 'Export',
      )!;

      expect(c.uri, '/storage/ABCD-1234/Export');
      expect(c.isRawLocal, isTrue);
    });

    test('an empty tree uri does not hide a usable path', () {
      final c = containerForPickedFolder(
        path: '/data/x',
        treeUri: '',
        displayName: 'x',
      );

      expect(c?.uri, '/data/x');
    });

    test('nothing to address is nothing', () {
      expect(containerForPickedFolder(displayName: 'x'), isNull);
      expect(
        containerForPickedFolder(path: '', treeUri: '', displayName: 'x'),
        isNull,
      );
    });

    test('the same folder always gets the same id, clear of other ranges', () {
      const root = 'content://tree/primary%3AExport';
      final id = pickedFolderVolId(root);

      expect(pickedFolderVolId(root), id);
      expect(id, lessThan(-4000000 + 1));
      // Below storage locations (-100, -101, ...) and sync targets.
      expect(id, lessThan(kExternalStorageBaseVolId));
      expect(id, lessThan(-1000000 - 0xFFFFF));
    });
  });
}
