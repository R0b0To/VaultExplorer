import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/filesystem/local_path_metadata.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  late Directory tempDir;
  late Directory srcDir;
  late Directory destDir;
  late ProviderContainer providerContainer;

  // Whole seconds: that is all the vault formats keep.
  final folderTime = DateTime.utc(2019, 3, 14, 15, 9, 26);
  final subFolderTime = DateTime.utc(2021, 7, 1, 8, 30, 0);

  int secs(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ve_folder_mtime_');
    srcDir = Directory(p.join(tempDir.path, 'source'))..createSync();
    destDir = Directory(p.join(tempDir.path, 'dest'))..createSync();
    providerContainer = ProviderContainer();
  });

  tearDown(() async {
    providerContainer.dispose();
    try {
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  Future<FileOperation> runLocal({required bool isCut}) async {
    final opSvc = providerContainer.read(fileOperationServiceProvider);
    final op = opSvc.enqueueLocalTransfer(
      isCut: isCut,
      source: buildLocalStorageContainer(
        rootPath: srcDir.path,
        displayName: 'Local Source',
      ),
      dest: buildLocalStorageContainer(
        rootPath: destDir.path,
        displayName: 'Local Dest',
      ),
      destDirPath: '',
      items: const [ClipboardItem(path: 'proj', isDir: true)],
      conflictPlan: const {},
      l10n: l10n,
    );
    while (op.status == FileOperationStatus.running ||
        op.status == FileOperationStatus.pending) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return op;
  }

  group(
    'folder modified time on a local transfer',
    () {
      test('a copied folder, and the folders in it, keep their time', () async {
        final proj = Directory(p.join(srcDir.path, 'proj'))..createSync();
        final sub = Directory(p.join(proj.path, 'sub'))..createSync();
        File(p.join(proj.path, 'a.txt')).writeAsStringSync('a');
        File(p.join(sub.path, 'b.txt')).writeAsStringSync('b');
        // Stamped last: creating the files above moved both folders' times.
        await setLocalPathLastModified(sub.path, subFolderTime);
        await setLocalPathLastModified(proj.path, folderTime);

        final op = await runLocal(isCut: false);

        expect(op.status, FileOperationStatus.completed);
        final copiedProj = Directory(p.join(destDir.path, 'proj'));
        final copiedSub = Directory(p.join(copiedProj.path, 'sub'));
        expect(File(p.join(copiedSub.path, 'b.txt')).existsSync(), isTrue);
        expect(secs(copiedProj.statSync().modified), secs(folderTime));
        expect(secs(copiedSub.statSync().modified), secs(subFolderTime));
        // The source is untouched.
        expect(secs(proj.statSync().modified), secs(folderTime));
      });

      test('an empty copied folder keeps its time too', () async {
        final proj = Directory(p.join(srcDir.path, 'proj'))..createSync();
        await setLocalPathLastModified(proj.path, folderTime);

        final op = await runLocal(isCut: false);

        expect(op.status, FileOperationStatus.completed);
        final copied = Directory(p.join(destDir.path, 'proj'));
        expect(secs(copied.statSync().modified), secs(folderTime));
      });

      test('a moved folder keeps its time', () async {
        final proj = Directory(p.join(srcDir.path, 'proj'))..createSync();
        File(p.join(proj.path, 'a.txt')).writeAsStringSync('a');
        await setLocalPathLastModified(proj.path, folderTime);

        final op = await runLocal(isCut: true);

        expect(op.status, FileOperationStatus.completed);
        expect(proj.existsSync(), isFalse);
        final moved = Directory(p.join(destDir.path, 'proj'));
        expect(secs(moved.statSync().modified), secs(folderTime));
      });
    },
    // Windows directory timestamp updates are not supported by dart:io.
    skip: Platform.isWindows
        ? 'Windows does not support setting directory timestamps through dart:io.'
        : false,
  );
}
