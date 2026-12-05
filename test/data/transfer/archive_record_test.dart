import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/archive_output_check.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';

import 'transfer_test_support.dart';

TransferManifest archiveManifest({required bool create}) {
  final item = TransferItem(
    index: 0,
    sourcePath: 'Photos',
    destPath: 'Photos',
    isDirectory: true,
  );
  final m = TransferManifest.create(
    source: vaultA,
    destination: vaultA,
    destinationDir: create ? 'Backups/photos.zip' : 'Extracted',
    isMove: false,
    isArchiveCreate: create,
    isArchiveExtract: !create,
    items: [item],
  );
  m.setPlan(item, [
    TransferEntry(relPath: '', kind: TransferEntryKind.directory),
  ]);
  return m;
}

void main() {
  group('archiveOutputPresent', () {
    test('the archive under its own name, with content', () {
      expect(
        archiveOutputPresent(
          archiveName: 'photos.zip',
          split: false,
          siblings: [(name: 'photos.zip', sizeBytes: 1200)],
        ),
        isTrue,
      );
    });

    test('an empty file is not an archive', () {
      expect(
        archiveOutputPresent(
          archiveName: 'photos.zip',
          split: false,
          siblings: [(name: 'photos.zip', sizeBytes: 0)],
        ),
        isFalse,
      );
    });

    test('nothing there, or only other files', () {
      expect(
        archiveOutputPresent(archiveName: 'photos.zip', split: false, siblings: []),
        isFalse,
      );
      expect(
        archiveOutputPresent(
          archiveName: 'photos.zip',
          split: false,
          siblings: [(name: 'photos.zip.bak', sizeBytes: 9), (name: 'a.txt', sizeBytes: 9)],
        ),
        isFalse,
      );
    });

    test('a split zip is its parts, which do not count unless split', () {
      final parts = [(name: 'photos.z01', sizeBytes: 500)];
      expect(
        archiveOutputPresent(archiveName: 'photos.zip', split: true, siblings: parts),
        isTrue,
      );
      expect(
        archiveOutputPresent(archiveName: 'photos.zip', split: false, siblings: parts),
        isFalse,
      );
    });

    test('a split 7z is name.7z.001, ...', () {
      expect(
        archiveOutputPresent(
          archiveName: 'photos.7z',
          split: true,
          siblings: [(name: 'Photos.7z.001', sizeBytes: 500)],
        ),
        isTrue,
      );
    });

    test('unrelated names are never taken for parts', () {
      expect(
        archiveOutputPresent(
          archiveName: 'photos.zip',
          split: true,
          siblings: [
            (name: 'photos2.z01', sizeBytes: 5),
            (name: 'photos.zip.old', sizeBytes: 5),
            (name: 'photos.z1', sizeBytes: 5),
          ],
        ),
        isFalse,
      );
    });
  });

  group('archive records', () {
    test('a create record round-trips as a create record', () {
      final m = archiveManifest(create: true);

      final json = m.toSnapshotJson();
      expect(json['v'], TransferManifest.kindFormatVersion);
      final back = TransferManifest.fromSnapshotJson(json);

      expect(back.isArchiveCreate, isTrue);
      expect(back.isArchiveExtract, isFalse);
      expect(back.isImport, isFalse);
      expect(back.destinationDir, 'Backups/photos.zip');
      expect(back.hasUnfinishedWork, isTrue);
    });

    test('an extract record round-trips as an extract record', () {
      final back = TransferManifest.fromSnapshotJson(
        archiveManifest(create: false).toSnapshotJson(),
      );

      expect(back.isArchiveExtract, isTrue);
      expect(back.isArchiveCreate, isFalse);
    });

    test('a finished run leaves nothing to do', () {
      final m = archiveManifest(create: true);
      for (final item in m.items) {
        for (final e in item.entries) {
          m.completeEntry(item, e);
        }
      }
      m.setPhase(TransferPhase.finished);

      expect(m.hasUnfinishedWork, isFalse);
    });

    test('kinds do not leak into one another', () {
      final json = Map<String, Object?>.of(
        archiveManifest(create: true).toSnapshotJson(),
      )..['kd'] = 4;

      final back = TransferManifest.fromSnapshotJson(json);
      expect(back.isArchiveExtract, isTrue);
      expect(back.isArchiveCreate, isFalse);
    });
  });
}
