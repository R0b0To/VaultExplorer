// ignore: depend_on_referenced_packages
import 'package:archive/archive.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/archive_models.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';

MountedContainer _testContainer(int volId) => MountedContainer(
      volId: volId,
      uri: 'file:///vault$volId.hc',
      displayName: 'Vault $volId',
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 1000000,
      freeSpace: 500000,
      containerFormat: 'veracrypt',
    );

/// Builds a minimal valid in-memory zip (one file, one subfolder with a
/// file in it) so archive-open tests can exercise the real
/// ArchiveService/ArchiveContext parsing path rather than a fake.
Uint8List _testArchiveBytes() {
  final archive = Archive();
  archive.addFile(
    ArchiveFile.string('readme.txt', 'hello from the archive'),
  );
  archive.addFile(
    ArchiveFile.string('sub/nested.txt', 'nested file contents'),
  );
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  late ProviderContainer container;

  // Per-test overrides the mock handler can read without needing a new
  // handler installed per test.
  List<String>? dirListingResponse;
  Object? dirListingError;
  bool dirListingNull = false; // native reports an unreadable folder as null
  List<int>? spaceInfoResponse;
  Uint8List? archiveBytesResponse;
  Object? archiveFileError;

  setUp(() {
    dirListingResponse = null;
    dirListingError = null;
    dirListingNull = false;
    spaceInfoResponse = null;
    archiveBytesResponse = null;
    archiveFileError = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'listDirectory':
          if (dirListingError != null) throw dirListingError!;
          if (dirListingNull) return null;
          return dirListingResponse ?? <String>[];
        case 'getSpaceInfo':
          return spaceInfoResponse;
        case 'getFileSize':
          if (archiveFileError != null) throw archiveFileError!;
          return archiveBytesResponse?.length ?? 0;
        case 'readFileChunk':
          if (archiveFileError != null) throw archiveFileError!;
          return archiveBytesResponse;
        case ChannelMethods.archiveScanVault:
        case ChannelMethods.archiveScanLocal:
          if (archiveFileError != null) throw archiveFileError!;
          final entries = <Map<String, dynamic>>[];
          if (archiveBytesResponse != null) {
            final zip = ZipDecoder().decodeBytes(archiveBytesResponse!);
            final dirs = <String>{};
            int index = 0;
            for (final f in zip) {
              final path = f.name;
              entries.add({
                'index': index++,
                'path': path,
                'name': path.split('/').last,
                'isDirectory': f.isDirectory,
                'isDir': f.isDirectory,
                'size': f.size,
                'sizeBytes': f.size,
                'compressedSize': f.size,
                'modifiedSecs': 0,
                'modified': 0,
                'isEncrypted': false,
              });
              final parts = path.split('/');
              if (parts.length > 1) {
                dirs.add(parts.first);
              }
            }
            for (final d in dirs) {
              if (!entries.any((e) => e['path'] == d)) {
                entries.add({
                  'index': index++,
                  'path': d,
                  'name': d,
                  'isDirectory': true,
                  'isDir': true,
                  'size': 0,
                  'sizeBytes': 0,
                  'compressedSize': 0,
                  'modifiedSecs': 0,
                  'modified': 0,
                  'isEncrypted': false,
                });
              }
            }
          }
          return {
            'status': ArchiveOpenStatus.ok.index, // 0 as int
            'errorMessage': '',
            'isSolid': false,
            'entries': entries.isNotEmpty
                ? entries
                : [
                    {
                      'index': 0,
                      'path': 'readme.txt',
                      'name': 'readme.txt',
                      'isDirectory': false,
                      'isDir': false,
                      'size': 23,
                      'sizeBytes': 23,
                      'compressedSize': 23,
                      'modifiedSecs': 0,
                      'modified': 0,
                      'isEncrypted': false,
                    },
                    {
                      'index': 1,
                      'path': 'sub',
                      'name': 'sub',
                      'isDirectory': true,
                      'isDir': true,
                      'size': 0,
                      'sizeBytes': 0,
                      'compressedSize': 0,
                      'modifiedSecs': 0,
                      'modified': 0,
                      'isEncrypted': false,
                    },
                    {
                      'index': 2,
                      'path': 'sub/nested.txt',
                      'name': 'nested.txt',
                      'isDirectory': false,
                      'isDir': false,
                      'size': 20,
                      'sizeBytes': 20,
                      'compressedSize': 20,
                      'modifiedSecs': 0,
                      'modified': 0,
                      'isEncrypted': false,
                    },
                  ],
          };
      }
      return null;
    });

    container = ProviderContainer();
    ArchiveService.configure(
      container.read(vaultFileIoApiProvider),
      container.read(vaultArchiveApiProvider),
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('FileBrowserNavigation Controller Tests', () {
    test('initRoot seeds a single root path segment', () {
      final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
      notifier.initRoot(rootLabel: 'Vault');

      final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
      expect(state.pathStack, hasLength(1));
      expect(state.pathStack.first.label, 'Vault');
      expect(state.pathStack.first.fatPath, '');
      expect(state.atRoot, isTrue);
      expect(state.currentDirPath, '');
    });

    test('initRoot is a no-op once the stack is already seeded', () {
      final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
      notifier.initRoot(rootLabel: 'Vault');
      notifier.enterDirectory(
        const RawEntry(name: 'docs', isDir: true, sizeBytes: 0, modifiedSecs: 0),
        newPath: 'docs',
      );
      notifier.initRoot(rootLabel: 'Should not reset');

      final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
      expect(state.pathStack, hasLength(2));
      expect(state.pathStack.first.label, 'Vault');
    });

    group('path stack push/pop', () {
      test('enterDirectory pushes a segment and marks loading', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        const entry = RawEntry(name: 'Photos', isDir: true, sizeBytes: 0, modifiedSecs: 0);
        notifier.enterDirectory(entry, newPath: 'Photos');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.pathStack, hasLength(2));
        expect(state.pathStack.last.label, 'Photos');
        expect(state.pathStack.last.fatPath, 'Photos');
        expect(state.currentDirPath, 'Photos');
        expect(state.atRoot, isFalse);
        expect(state.isLoading, isTrue);
        expect(state.currentItems, isEmpty);
        expect(state.currentFilter, isNull);
      });

      test('enterDirectory captures the parent listing as a back-gesture preview', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        dirListingResponse = ['F|1|1|root-file.txt'];
        await notifier.loadDirectoryContents(_testContainer(1), '');

        const entry = RawEntry(name: 'Photos', isDir: true, sizeBytes: 0, modifiedSecs: 0);
        notifier.enterDirectory(entry, newPath: 'Photos');

        final enteredSegment = container.read(fileBrowserNavigationProvider(const TabId(1))).pathStack.last;
        expect(enteredSegment.previewItems?.map((e) => e.name), ['root-file.txt']);
        expect(enteredSegment.previewLayoutMode, BrowserLayoutMode.detailed);

        subscription.close();
      });

      test('navigateUp pops the stack and returns the new path', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'Photos', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'Photos',
        );

        final returned = notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(returned, '');
        expect(state.pathStack, hasLength(1));
        expect(state.currentDirPath, '');
        expect(state.atRoot, isTrue);
        expect(state.isLoading, isTrue);
      });

      test('navigateUp at root is a no-op and returns null', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        final returned = notifier.navigateUp();

        expect(returned, isNull);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).pathStack, hasLength(1));
      });

      test('jumpTo truncates the stack to the target index', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );
        notifier.enterDirectory(
          const RawEntry(name: 'B', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A/B',
        );

        final returned = notifier.jumpTo(0);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(returned, '');
        expect(state.pathStack, hasLength(1));
      });

      test('jumpTo at the current (last) index is a no-op and returns null', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );

        expect(notifier.jumpTo(1), isNull);
        expect(notifier.jumpTo(5), isNull);
        expect(notifier.jumpTo(-1), isNull);
      });
    });

    group('forward history', () {
      const folder1 = RawEntry(name: 'folder1', isDir: true, sizeBytes: 0, modifiedSecs: 0);
      const folder2 = RawEntry(name: 'folder2', isDir: true, sizeBytes: 0, modifiedSecs: 0);
      const folder3 = RawEntry(name: 'folder3', isDir: true, sizeBytes: 0, modifiedSecs: 0);
      const folderB = RawEntry(name: 'folderB', isDir: true, sizeBytes: 0, modifiedSecs: 0);

      FileBrowserNavigationState read() =>
          container.read(fileBrowserNavigationProvider(const TabId(1)));

      /// Vault > folder1 > folder2 > folder3.
      FileBrowserNavigation deepStack() {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(folder1, newPath: 'folder1');
        notifier.enterDirectory(folder2, newPath: 'folder1/folder2');
        notifier.enterDirectory(folder3, newPath: 'folder1/folder2/folder3');
        return notifier;
      }

      test('navigateUp keeps the folder it left as forward history', () {
        final notifier = deepStack();

        notifier.navigateUp();
        expect(read().forwardStack.map((s) => s.label), ['folder3']);

        notifier.navigateUp();
        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1']);
        expect(read().forwardStack.map((s) => s.label), ['folder2', 'folder3']);
      });

      test('jumpTo keeps every skipped folder as forward history, nearest first', () {
        final notifier = deepStack();

        notifier.jumpTo(1);

        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1']);
        expect(read().forwardStack.map((s) => s.label), ['folder2', 'folder3']);
      });

      test('navigateForward walks back down one step at a time', () {
        final notifier = deepStack();
        notifier.jumpTo(1);

        final first = notifier.navigateForward(1);

        expect(first, 'folder1/folder2');
        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1', 'folder2']);
        expect(read().forwardStack.map((s) => s.label), ['folder3']);
        expect(read().currentDirPath, 'folder1/folder2');
      });

      test('navigateForward can skip straight to a deeper folder', () {
        final notifier = deepStack();
        notifier.jumpTo(1);

        final target = notifier.navigateForward(2);

        expect(target, 'folder1/folder2/folder3');
        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1', 'folder2', 'folder3']);
        expect(read().forwardStack, isEmpty);
      });

      test('navigateForward without matching history is a no-op', () {
        final notifier = deepStack();

        expect(notifier.navigateForward(1), isNull);
        notifier.navigateUp();
        expect(notifier.navigateForward(0), isNull);
        expect(notifier.navigateForward(2), isNull);
        expect(read().forwardStack.map((s) => s.label), ['folder3']);
      });

      test('entering the next forward folder keeps the rest of the history', () {
        final notifier = deepStack();
        notifier.jumpTo(1);

        notifier.enterDirectory(folder2, newPath: 'folder1/folder2');

        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1', 'folder2']);
        expect(read().forwardStack.map((s) => s.label), ['folder3']);
      });

      test('entering a different folder overwrites the forward history', () {
        final notifier = deepStack();
        notifier.jumpTo(1);

        notifier.enterDirectory(folderB, newPath: 'folder1/folderB');

        expect(read().pathStack.map((s) => s.label), ['Vault', 'folder1', 'folderB']);
        expect(read().forwardStack, isEmpty);
      });

      test('navigateToPath discards the forward history', () {
        final notifier = deepStack();
        notifier.navigateUp();

        notifier.navigateToPath(_testContainer(1), 'Elsewhere', isDir: true, rootLabel: 'Vault');

        expect(read().forwardStack, isEmpty);
      });

      test('a state with forward history is not at an end it cannot leave', () {
        final notifier = deepStack();
        notifier.jumpTo(0);

        expect(read().atRoot, isTrue);
        expect(read().hasForward, isTrue);
        expect(read().forwardStack, hasLength(3));
      });
    });

    group('visit history (desktop Back / Forward)', () {
      const docs = RawEntry(name: 'docs', isDir: true, sizeBytes: 0, modifiedSecs: 0);
      const sub = RawEntry(name: 'sub', isDir: true, sizeBytes: 0, modifiedSecs: 0);
      const pics = RawEntry(name: 'pics', isDir: true, sizeBytes: 0, modifiedSecs: 0);

      FileBrowserNavigationState read() =>
          container.read(fileBrowserNavigationProvider(const TabId(1)));

      /// Vault > docs > sub, having come down from the root one step at a time.
      FileBrowserNavigation docsSub() {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(docs, newPath: 'docs');
        notifier.enterDirectory(sub, newPath: 'docs/sub');
        return notifier;
      }

      test('entering a folder files the one left under Back', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        expect(read().canGoBackInHistory, isFalse);

        notifier.enterDirectory(docs, newPath: 'docs');

        expect(read().backHistory, ['']);
        expect(read().forwardHistory, isEmpty);
        expect(read().canGoBackInHistory, isTrue);
        expect(read().canGoForwardInHistory, isFalse);
      });

      test('going up and jumping are visits too', () {
        final notifier = docsSub();
        expect(read().backHistory, ['', 'docs']);

        notifier.navigateUp();
        expect(read().backHistory, ['', 'docs', 'docs/sub']);

        notifier.jumpTo(0);
        expect(read().backHistory, ['', 'docs', 'docs/sub', 'docs']);
      });

      test('a path that jumps elsewhere is a visit, and the same folder is not', () {
        final notifier = docsSub();

        notifier.navigateToPath(_testContainer(1), 'a/b', isDir: true, rootLabel: 'Vault');
        expect(read().backHistory, ['', 'docs', 'docs/sub']);

        notifier.navigateToPath(_testContainer(1), 'a/b', isDir: true, rootLabel: 'Vault');
        expect(read().backHistory, ['', 'docs', 'docs/sub']);
      });

      test('Back and Forward walk the folders visited, in order', () {
        final notifier = docsSub();

        notifier.withHistoryStep(back: true, navigate: notifier.navigateUp);
        expect(read().currentDirPath, 'docs');
        expect(read().backHistory, ['']);
        expect(read().forwardHistory, ['docs/sub']);

        notifier.withHistoryStep(back: true, navigate: () => notifier.jumpTo(0));
        expect(read().currentDirPath, '');
        expect(read().backHistory, isEmpty);
        expect(read().forwardHistory, ['docs', 'docs/sub']);
        expect(read().canGoBackInHistory, isFalse);

        notifier.withHistoryStep(back: false, navigate: () => notifier.navigateForward(1));
        expect(read().currentDirPath, 'docs');
        expect(read().backHistory, ['']);
        expect(read().forwardHistory, ['docs/sub']);

        notifier.withHistoryStep(back: false, navigate: () => notifier.navigateForward(1));
        expect(read().currentDirPath, 'docs/sub');
        expect(read().backHistory, ['', 'docs']);
        expect(read().forwardHistory, isEmpty);
      });

      test('Back is not tied to the path: it returns to a folder reached by a jump', () {
        final notifier = docsSub();
        notifier.navigateToPath(_testContainer(1), 'a/b', isDir: true, rootLabel: 'Vault');

        notifier.withHistoryStep(
          back: true,
          navigate: () => notifier.navigateToPath(
            _testContainer(1),
            'docs/sub',
            isDir: true,
            rootLabel: 'Vault',
          ),
        );

        expect(read().currentDirPath, 'docs/sub');
        expect(read().backHistory, ['', 'docs']);
        expect(read().forwardHistory, ['a/b']);
      });

      test('a new visit after stepping back forgets Forward', () {
        final notifier = docsSub();
        notifier.withHistoryStep(back: true, navigate: notifier.navigateUp);
        expect(read().forwardHistory, isNotEmpty);

        notifier.enterDirectory(pics, newPath: 'docs/pics');

        expect(read().forwardHistory, isEmpty);
        expect(read().backHistory, ['', 'docs']);
      });

      test('a step with nowhere to go does nothing and runs nothing', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        var ran = false;

        notifier.withHistoryStep(back: true, navigate: () => ran = true);
        notifier.withHistoryStep(back: false, navigate: () => ran = true);

        expect(ran, isFalse);
      });

      test('only the most recent places are kept', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        for (var i = 0; i < 60; i++) {
          notifier.enterDirectory(docs, newPath: 'docs');
          notifier.navigateUp();
        }

        expect(read().backHistory, hasLength(50));
      });

      test('an archive is not a place to come back to', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(docs, newPath: 'docs');
        archiveBytesResponse = _testArchiveBytes();

        await notifier.openArchive(_testContainer(1), 'docs/backup.zip', 'backup.zip');
        expect(read().inArchive, isTrue);
        expect(read().backHistory, ['']);
        expect(read().canGoBackInHistory, isFalse);

        var ran = false;
        notifier.withHistoryStep(back: true, navigate: () => ran = true);
        expect(ran, isFalse);

        notifier.navigateUp();
        expect(read().inArchive, isFalse);
        expect(read().currentDirPath, 'docs');
        expect(read().backHistory, ['']);

        subscription.close();
      });
    });

    group('directory loading, error status, space updates', () {
      test('loadDirectoryContents populates currentItems and clears isLoading', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = ['F|100|1000|file1.txt', 'D|0|1000|Photos'];

        await notifier.loadDirectoryContents(_testContainer(1), '');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.currentItems, hasLength(2));
        expect(state.currentItems.map((e) => e.name), containsAll(['file1.txt', 'Photos']));
        expect(state.isListingTruncated, isFalse);

        subscription.close();
      });

      test('loadDirectoryContents filters System: sentinel entries and flags truncation', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = ['F|100|1000|file1.txt', 'System:TRUNCATED'];

        await notifier.loadDirectoryContents(_testContainer(1), '');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.currentItems, hasLength(1));
        expect(state.isListingTruncated, isTrue);

        subscription.close();
      });

      test('a failed (null) listing is not remembered as the folder\'s contents and is re-listed later', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = ['F|100|1000|file1.txt'];
        await notifier.loadDirectoryContents(_testContainer(1), '');
        var state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.pathStack.last.items, hasLength(1));
        expect(state.needsRefresh, isFalse);

        // The same folder now fails to list: native answers null.
        dirListingNull = true;
        await notifier.loadDirectoryContents(_testContainer(1), '', refresh: true);

        state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.currentItems, isEmpty);
        // Not cached over the last good listing, and flagged for a re-list.
        expect(state.pathStack.last.items, hasLength(1));
        expect(state.needsRefresh, isTrue);

        // A later successful listing clears the flag again.
        dirListingNull = false;
        await notifier.loadDirectoryContents(_testContainer(1), '', refresh: true);
        state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.currentItems, hasLength(1));
        expect(state.needsRefresh, isFalse);

        subscription.close();
      });

      test('loadDirectoryContents surfaces failures by rethrowing, not by setting status', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingError = PlatformException(code: 'ERR', message: 'boom');

        await expectLater(
          () => notifier.loadDirectoryContents(_testContainer(1), ''),
          throwsA(isA<PlatformException>()),
        );

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.statusMessage, isNull);

        subscription.close();
      });

      test('loadDirectoryContents updates freeSpace from a valid space-info response', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = [];
        spaceInfoResponse = [1000000, 250000];

        await notifier.loadDirectoryContents(_testContainer(1), '');
        await Future<void>.delayed(Duration.zero);

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).freeSpace, 250000);

        subscription.close();
      });

      test('loadDirectoryContents ignores a stale space-info response after a newer load started', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = [];
        spaceInfoResponse = [1000000, 999];
        await notifier.loadDirectoryContents(_testContainer(1), '');

        spaceInfoResponse = [1000000, 111];
        await notifier.loadDirectoryContents(_testContainer(1), '');
        await Future<void>.delayed(Duration.zero);

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).freeSpace, 111);

        subscription.close();
      });

      test('setFreeSpace/setLoading/setStatus/setFilter/setContainerLocked set state directly', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);

        notifier.setFreeSpace(42);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).freeSpace, 42);
        notifier.setFreeSpace(null);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).freeSpace, isNull);

        notifier.setLoading(true);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).isLoading, isTrue);

        notifier.setStatus('failed', error: true);
        var state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.statusMessage, 'failed');
        expect(state.statusIsError, isTrue);
        notifier.clearStatus();
        state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.statusMessage, isNull);
        expect(state.statusIsError, isFalse);

        notifier.setFilter('rep');
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).currentFilter, 'rep');
        notifier.setFilter(null);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).currentFilter, isNull);

        notifier.setContainerLocked(true);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).isContainerLocked, isTrue);
      });

      test('removeItemsByName drops matching entries case-sensitively', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        dirListingResponse = ['F|1|1|Keep.txt', 'F|1|1|Delete.txt'];
        await notifier.loadDirectoryContents(_testContainer(1), '');

        // Mismatched case should not remove 'Delete.txt'
        notifier.removeItemsByName({'delete.txt'});
        expect(
          container.read(fileBrowserNavigationProvider(const TabId(1))).currentItems.map((e) => e.name),
          ['Keep.txt', 'Delete.txt'],
        );

        // Exact match removes 'Delete.txt'
        notifier.removeItemsByName({'Delete.txt'});
        expect(
          container.read(fileBrowserNavigationProvider(const TabId(1))).currentItems.map((e) => e.name),
          ['Keep.txt'],
        );

        subscription.close();
      });
    });

    group('listing cache (stale-while-revalidate)', () {
      const photos = RawEntry(name: 'Photos', isDir: true, sizeBytes: 0, modifiedSecs: 0);

      test('re-entering a folder listed before opens straight onto its entries', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        // First visit: nothing is remembered, so it starts empty with a spinner.
        notifier.enterDirectory(photos, newPath: 'Photos');
        var state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isTrue);
        expect(state.currentItems, isEmpty);
        dirListingResponse = ['F|1|1|a.jpg', 'F|2|1|b.jpg'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');

        // Leave and come back: the remembered entries are there at once.
        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');
        state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.currentItems.map((e) => e.name), ['a.jpg', 'b.jpg']);

        subscription.close();
      });

      test('the listing that follows corrects what was shown from the cache', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        notifier.enterDirectory(photos, newPath: 'Photos');
        dirListingResponse = ['F|1|1|a.jpg'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');
        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');

        // The folder changed meanwhile.
        dirListingResponse = ['F|1|1|a.jpg', 'F|2|1|new.jpg'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.currentItems.map((e) => e.name), ['a.jpg', 'new.jpg']);
        expect(state.isLoading, isFalse);

        subscription.close();
      });

      test('a refresh that finds nothing changed keeps the same list instance', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        dirListingResponse = ['F|100|1000|file1.txt', 'D|0|1000|Photos'];
        await notifier.loadDirectoryContents(_testContainer(1), '');
        final first = container.read(fileBrowserNavigationProvider(const TabId(1))).currentItems;

        await notifier.loadDirectoryContents(_testContainer(1), '', refresh: true);
        final second = container.read(fileBrowserNavigationProvider(const TabId(1))).currentItems;
        expect(identical(first, second), isTrue);

        // A real change still replaces it.
        dirListingResponse = ['F|100|1000|file1.txt'];
        await notifier.loadDirectoryContents(_testContainer(1), '', refresh: true);
        final third = container.read(fileBrowserNavigationProvider(const TabId(1))).currentItems;
        expect(third, hasLength(1));
        expect(identical(first, third), isFalse);

        subscription.close();
      });

      test('a folder whose listing failed is not shown from the cache next time', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        notifier.enterDirectory(photos, newPath: 'Photos');
        dirListingResponse = ['F|1|1|a.jpg'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');

        // It now fails to list (native answers null).
        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');
        dirListingNull = true;
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');

        // The next visit must not replay the old entries for an unreadable folder.
        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');
        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isTrue);
        expect(state.currentItems, isEmpty);

        subscription.close();
      });

      test('removeItemsByName forgets the remembered listing of the folder', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        notifier.enterDirectory(photos, newPath: 'Photos');
        dirListingResponse = ['F|1|1|a.jpg', 'F|2|1|b.jpg'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');
        notifier.removeItemsByName({'a.jpg'});

        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');
        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isTrue);
        expect(state.currentItems, isEmpty);

        subscription.close();
      });

      test('a listing that was cut short is not remembered', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        notifier.enterDirectory(photos, newPath: 'Photos');
        dirListingResponse = ['F|1|1|a.jpg', 'System:TRUNCATED'];
        await notifier.loadDirectoryContents(_testContainer(1), 'Photos');

        notifier.navigateUp();
        notifier.enterDirectory(photos, newPath: 'Photos');
        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isTrue);
        expect(state.currentItems, isEmpty);

        subscription.close();
      });
    });

    group('archive opening, navigation, and exit', () {
      test('openArchive parses a real zip and lists its root', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();

        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNotNull);
        expect(state.pathStack, hasLength(2));
        expect(state.pathStack.last.isArchiveRoot, isTrue);
        expect(state.currentDirPath, 'backup.zip');
        expect(state.isLoading, isFalse);
        expect(state.currentItems.map((e) => e.name), containsAll(['readme.txt', 'sub']));

        subscription.close();
      });

      test('openArchive records the parent folder scroll offset on its segment', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();

        await notifier.openArchive(
          _testContainer(1),
          'backup.zip',
          'backup.zip',
          currentScrollOffset: 420.0,
        );

        final stack = container.read(fileBrowserNavigationProvider(const TabId(1))).pathStack;
        expect(stack, hasLength(2));
        expect(stack.first.scrollOffset, 420.0);
        expect(stack.last.scrollOffset, 0.0);

        subscription.close();
      });

      test('leaving an archive keeps the scroll offset of the folder it was opened from', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(
          _testContainer(1),
          'backup.zip',
          'backup.zip',
          currentScrollOffset: 420.0,
        );

        notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNull);
        expect(state.atRoot, isTrue);
        expect(state.pathStack.single.scrollOffset, 420.0);

        subscription.close();
      });

      test('navigating into an archive subfolder lists that subfolder', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');

        notifier.enterDirectory(
          const RawEntry(name: 'sub', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'backup.zip/sub',
        );
        await notifier.loadDirectoryContents(_testContainer(1), 'backup.zip/sub');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.currentItems.map((e) => e.name), ['nested.txt']);

        subscription.close();
      });

      test('closeArchive disposes and clears the archive context', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).archiveContext, isNotNull);

        notifier.closeArchive();

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).archiveContext, isNull);

        subscription.close();
      });

      test('navigateUp out of an open archive closes it', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');

        notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNull);
        expect(state.atRoot, isTrue);

        subscription.close();
      });

      test('leaving an open archive does not keep it as forward history', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');

        notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNull);
        expect(state.forwardStack, isEmpty);

        subscription.close();
      });

      test('navigateToPath closes an open archive before rebuilding the stack', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');

        notifier.navigateToPath(_testContainer(1), 'Elsewhere', isDir: true, rootLabel: 'Vault');

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).archiveContext, isNull);

        subscription.close();
      });

      test('a failed archive open rethrows and clears isLoading', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        archiveFileError = PlatformException(code: 'READ_FAIL', message: 'Failed to read archive');

        await expectLater(
          () => notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip'),
          throwsA(isA<PlatformException>()),
        );

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.archiveContext, isNull);

        subscription.close();
      });
    });

    group('archives inside archives', () {
      StagedArchiveSource stagedCopy() => StagedArchiveSource(
        '/cache/archive_browse_1_inner.zip',
        container.read(vaultArchiveApiProvider),
      );

      /// Opens backup.zip, then inner.zip (an entry of backup.zip) on top.
      Future<(ArchiveContext outer, ArchiveContext nested, StagedArchiveSource source)>
      openBoth(FileBrowserNavigation notifier) async {
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        final outer = await notifier.openArchive(
          _testContainer(1),
          'backup.zip',
          'backup.zip',
        );
        final source = stagedCopy();
        final nested = await notifier.openNestedArchive(
          source,
          'backup.zip/inner.zip',
          'inner.zip',
        );
        return (outer, nested, source);
      }

      test('opening an archive inside an archive stacks it on the outer one', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);

        final (outer, nested, source) = await openBoth(notifier);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(nested.status, ArchiveOpenStatus.ok);
        expect(state.archiveContext, same(nested));
        expect(nested.parent, same(outer));
        expect(nested.stagedSource, same(source));
        expect(state.pathStack.map((s) => s.fatPath), ['', 'backup.zip', 'backup.zip/inner.zip']);
        expect(state.pathStack.last.isArchiveRoot, isTrue);
        expect(state.currentDirPath, 'backup.zip/inner.zip');
        expect(state.isLoading, isFalse);
        expect(state.currentItems.map((e) => e.name), containsAll(['readme.txt', 'sub']));

        subscription.close();
      });

      test('a folder inside the nested archive lists its own entries', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        await openBoth(notifier);

        notifier.enterDirectory(
          const RawEntry(name: 'sub', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'backup.zip/inner.zip/sub',
        );
        await notifier.loadDirectoryContents(_testContainer(1), 'backup.zip/inner.zip/sub');

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.currentItems.map((e) => e.name), ['nested.txt']);

        subscription.close();
      });

      test('going up from the nested archive returns to the outer archive', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        final (outer, _, source) = await openBoth(notifier);

        notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, same(outer));
        expect(state.pathStack.map((s) => s.fatPath), ['', 'backup.zip']);
        expect(state.currentDirPath, 'backup.zip');
        expect(state.forwardStack, isEmpty);
        expect(source.isReleased, isTrue);

        subscription.close();
      });

      test('going up twice leaves archive mode', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        await openBoth(notifier);

        notifier.navigateUp();
        notifier.navigateUp();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNull);
        expect(state.atRoot, isTrue);
        expect(state.forwardStack, isEmpty);

        subscription.close();
      });

      test('closeArchive closes only the innermost archive', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        final (outer, _, source) = await openBoth(notifier);

        notifier.closeArchive();

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).archiveContext, same(outer));
        expect(source.isReleased, isTrue);

        subscription.close();
      });

      test('jumping to the outer archive root closes only the nested archive', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        final (outer, _, source) = await openBoth(notifier);

        notifier.jumpTo(1);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, same(outer));
        expect(state.currentDirPath, 'backup.zip');
        expect(source.isReleased, isTrue);

        subscription.close();
      });

      test('jumping out of both archives closes both', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        final (_, _, source) = await openBoth(notifier);

        notifier.jumpTo(0);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.archiveContext, isNull);
        expect(state.atRoot, isTrue);
        expect(state.forwardStack, isEmpty);
        expect(source.isReleased, isTrue);

        subscription.close();
      });

      test('navigateToPath closes every open archive', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        final (_, _, source) = await openBoth(notifier);

        notifier.navigateToPath(_testContainer(1), 'Elsewhere', isDir: true, rootLabel: 'Vault');

        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).archiveContext, isNull);
        expect(source.isReleased, isTrue);

        subscription.close();
      });

      test('a failed nested open rethrows, clears isLoading and keeps the outer archive', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        archiveBytesResponse = _testArchiveBytes();
        final outer = await notifier.openArchive(_testContainer(1), 'backup.zip', 'backup.zip');
        final source = stagedCopy();

        archiveFileError = PlatformException(code: 'READ_FAIL', message: 'Failed to read archive');
        await expectLater(
          () => notifier.openNestedArchive(source, 'backup.zip/inner.zip', 'inner.zip'),
          throwsA(isA<PlatformException>()),
        );

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.isLoading, isFalse);
        expect(state.archiveContext, same(outer));
        expect(state.pathStack, hasLength(2));
        // The caller still owns the copy after a failure, so it can wipe it.
        expect(source.isReleased, isFalse);

        subscription.close();
      });

      test('openNestedArchive needs an open archive to open from', () async {
        final subscription = container.listen(fileBrowserNavigationProvider(const TabId(1)), (_, _) {});
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        await expectLater(
          () => notifier.openNestedArchive(stagedCopy(), 'inner.zip', 'inner.zip'),
          throwsStateError,
        );

        subscription.close();
      });
    });

    group('deep path navigation (navigateToPath)', () {
      test('navigateToPath for a folder rebuilds the full stack and returns the path', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        final returned = notifier.navigateToPath(
          _testContainer(1),
          'A/B/C',
          isDir: true,
          rootLabel: 'Vault',
        );

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(returned, 'A/B/C');
        expect(state.pathStack.map((s) => s.label), ['Vault', 'A', 'B', 'C']);
        expect(state.pathStack.map((s) => s.fatPath), ['', 'A', 'A/B', 'A/B/C']);
        expect(state.currentDirPath, 'A/B/C');
      });

      test('navigateToPath for a file rebuilds the stack to the parent and returns the parent path', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        final returned = notifier.navigateToPath(
          _testContainer(1),
          'A/B/document.txt',
          isDir: false,
          rootLabel: 'Vault',
        );

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(returned, 'A/B');
        expect(state.pathStack.map((s) => s.label), ['Vault', 'A', 'B']);
        expect(state.currentDirPath, 'A/B');
      });

      test('navigateToPath for a root-level file returns an empty parent path', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        final returned = notifier.navigateToPath(
          _testContainer(1),
          'document.txt',
          isDir: false,
          rootLabel: 'Vault',
        );

        expect(returned, '');
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).pathStack, hasLength(1));
      });
    });

    group('back-gesture preview transitions and cancellations', () {
      test('startBackGesture at root returns false and leaves state untouched', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');

        expect(notifier.startBackGesture(0.1), isFalse);
        expect(container.read(fileBrowserNavigationProvider(const TabId(1))).backGestureProgress, isNull);
      });

      test('startBackGesture captures the parent preview and target path', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );

        final started = notifier.startBackGesture(0.2);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(started, isTrue);
        expect(state.backGestureProgress, 0.2);
        expect(state.backGesturePreviewDirPath, '');
        expect(state.backGesturePreviewAtRoot, isTrue);
      });

      test('updateBackGestureProgress updates only the progress value', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );
        notifier.startBackGesture(0.1);

        notifier.updateBackGestureProgress(0.7);

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.backGestureProgress, 0.7);
        expect(state.backGesturePreviewDirPath, '');
      });

      test('cancelBackGesture and clearBackGesturePreview both clear all preview fields', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );
        notifier.startBackGesture(0.5);

        notifier.cancelBackGesture();
        var state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.backGestureProgress, isNull);
        expect(state.backGesturePreviewDirPath, isNull);
        expect(state.backGesturePreviewAtRoot, isFalse);

        notifier.startBackGesture(0.5);
        notifier.clearBackGesturePreview();
        state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.backGestureProgress, isNull);
      });

      test('commitBackGesture snaps progress to 1.0 without clearing the preview', () {
        final notifier = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
        notifier.initRoot(rootLabel: 'Vault');
        notifier.enterDirectory(
          const RawEntry(name: 'A', isDir: true, sizeBytes: 0, modifiedSecs: 0),
          newPath: 'A',
        );
        notifier.startBackGesture(0.5);

        notifier.commitBackGesture();

        final state = container.read(fileBrowserNavigationProvider(const TabId(1)));
        expect(state.backGestureProgress, 1.0);
        expect(state.backGesturePreviewDirPath, '');
      });
    });

    test('state is isolated per volId', () {
      final notifier1 = container.read(fileBrowserNavigationProvider(const TabId(1)).notifier);
      final notifier2 = container.read(fileBrowserNavigationProvider(const TabId(2)).notifier);

      notifier1.initRoot(rootLabel: 'Vault 1');
      notifier2.initRoot(rootLabel: 'Vault 2');
      notifier1.enterDirectory(
        const RawEntry(name: 'OnlyIn1', isDir: true, sizeBytes: 0, modifiedSecs: 0),
        newPath: 'OnlyIn1',
      );
      notifier1.setContainerLocked(true);

      final state1 = container.read(fileBrowserNavigationProvider(const TabId(1)));
      final state2 = container.read(fileBrowserNavigationProvider(const TabId(2)));

      expect(state1.pathStack.first.label, 'Vault 1');
      expect(state1.pathStack, hasLength(2));
      expect(state1.isContainerLocked, isTrue);

      expect(state2.pathStack.first.label, 'Vault 2');
      expect(state2.pathStack, hasLength(1));
      expect(state2.isContainerLocked, isFalse);
    });
  });
}
