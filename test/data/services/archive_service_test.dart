import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_archive_api.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/archive_models.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';

/// Fakes the native scan/extract channel calls so [ArchiveService] can be
/// exercised without a real MethodChannel platform implementation. Mirrors
/// a small archive: scanning returns one indexed entry per file, and
/// extracting an index returns that file's bytes -- matching the native
/// engine's index-addressed extraction contract (see [ArchiveEntryInfo.index]).
class _FakeArchiveApi extends VaultArchiveApi {
  _FakeArchiveApi(this._files) : super(const MethodChannel('test/archive')) {
    _paths = _files.keys.toList();
  }

  final Map<String, Uint8List> _files;
  late final List<String> _paths;
  final scannedVaultPaths = <String>[];
  final extractedIndexes = <int>[];
  final stagedIndexes = <int>[];

  List<ArchiveEntryInfo> get _entries => [
    for (var i = 0; i < _paths.length; i++)
      ArchiveEntryInfo(
        path: _paths[i],
        uncompressedSize: _files[_paths[i]]!.length,
        compressedSize: _files[_paths[i]]!.length,
        modTime: DateTime.utc(2026, 1, 1),
        isEncrypted: false,
        isDirectory: false,
        index: i,
      ),
  ];

  @override
  Future<ArchiveIndexResult> scanVaultArchive({
    required String filePath,
    required String vaultPath,
    String? passphrase,
  }) async {
    scannedVaultPaths.add(vaultPath);
    return ArchiveIndexResult(
      status: ArchiveOpenStatus.ok,
      entries: _entries,
      isSolid: false,
      errorMessage: '',
    );
  }

  @override
  Future<ArchiveIndexResult> scanLocalArchive({
    required String pathOrUri,
    String? passphrase,
  }) async {
    return ArchiveIndexResult(
      status: ArchiveOpenStatus.ok,
      entries: _entries,
      isSolid: false,
      errorMessage: '',
    );
  }

  @override
  Future<ArchiveEntryExtractResult> extractVaultArchiveEntry({
    required String filePath,
    required String vaultPath,
    required int targetIndex,
    String? passphrase,
  }) async {
    extractedIndexes.add(targetIndex);
    return ArchiveEntryExtractResult(
      status: ArchiveOpenStatus.ok,
      data: _files[_paths[targetIndex]],
      errorMessage: '',
    );
  }

 @override
  Future<ArchiveEntryStageResult> stageBrowseEntry({
    required String filePath,
    String? vaultPath,
    required int targetIndex,
    required String entryName,
    String? passphrase,
  }) async {
    stagedIndexes.add(targetIndex);
    return ArchiveEntryStageResult(
      status: ArchiveOpenStatus.ok,
      path: '/private/cache/archive_browse_$entryName',
      errorMessage: '',
    );
  }
}

class _FakeFileIoApi extends VaultFileIoApi {
  _FakeFileIoApi() : super(const MethodChannel('test/file-io'));

  final writtenPaths = <String>[];

  @override
  Future<bool> writeWholeFile(
    MountedContainer container,
    String fileName,
    Uint8List bytes,
  ) async {
    writtenPaths.add(fileName);
    return true;
  }
}

/// Models the part of a vault that matters for extraction: `createDirectory`
/// and file writes fail when the parent folder doesn't exist yet. Plain device
/// storage behaves differently (its writes create missing parents), which is
/// why a nested-folder extract worked there but not inside a vault.
class _VaultLikeFileIoApi extends VaultFileIoApi {
  _VaultLikeFileIoApi() : super(const MethodChannel('test/vault-file-io'));

  final dirs = <String>{''};
  final files = <String>[];
  final createCalls = <String>[];

  static String _parent(String path) {
    final i = path.lastIndexOf('/');
    return i < 0 ? '' : path.substring(0, i);
  }

  @override
  Future<bool> createDirectory(
    MountedContainer container,
    String dirPath,
  ) async {
    createCalls.add(dirPath);
    if (!dirs.contains(_parent(dirPath))) return false;
    return dirs.add(dirPath);
  }

  @override
  Future<bool> writeWholeFile(
    MountedContainer container,
    String fileName,
    Uint8List bytes,
  ) async {
    if (!dirs.contains(_parent(fileName))) return false;
    files.add(fileName);
    return true;
  }
}

/// Records the native single-pass extraction (`extractVaultArchiveAll`) instead of failing it, and answers with
/// [bulkStatus]. A failing pass reports [bulkExtracted] files written and [bulkError] as its message. Everything
/// else is [_FakeArchiveApi].
class _BulkFakeArchiveApi extends _FakeArchiveApi {
  _BulkFakeArchiveApi(
    super.files, {
    this.bulkStatus = ArchiveOpenStatus.ok,
    this.bulkExtracted = 0,
    this.bulkError = '',
  });

  ArchiveOpenStatus bulkStatus;
  int bulkExtracted;
  String bulkError;
  final bulkCalls = <({
    List<int>? entryIndices,
    List<String>? destRelPaths,
    String destDirPath,
    String? subPath,
  })>[];

  @override
  Future<ArchiveBulkExtractResult> extractVaultArchiveAll({
    required String filePath,
    String? vaultPath,
    String? destUri,
    required String destDirPath,
    String? subPath,
    String? passphrase,
    List<int>? entryIndices,
    List<String>? destRelPaths,
    int? opId,
  }) async {
    bulkCalls.add((
      entryIndices: entryIndices,
      destRelPaths: destRelPaths,
      destDirPath: destDirPath,
      subPath: subPath,
    ));
    return ArchiveBulkExtractResult(
      status: bulkStatus,
      extractedCount: bulkStatus == ArchiveOpenStatus.ok
          ? (entryIndices?.length ?? 0)
          : bulkExtracted,
      errorMessage: bulkStatus == ArchiveOpenStatus.noSpace
          ? 'not enough space at the destination'
          : bulkError,
    );
  }
}

/// A destination that reports [info] (`[total, free]`) as its space.
class _SpaceFileIoApi extends _VaultLikeFileIoApi {
  _SpaceFileIoApi(this.info);

  final List<int>? info;

  @override
  Future<List<int>?> getSpaceInfo(MountedContainer container) async => info;
}

final _container = MountedContainer(
  uri: 'content://test-container',
  displayName: 'Test Vault',
  volId: 1,
  rootFiles: const [],
  mountedAt: DateTime(2026, 1, 1),
  totalSpace: 100000000,
  freeSpace: 50000000,
);

void main() {
  test(
    'uses the configured archive/file-IO APIs to open and extract an archive',
    () async {
      final archiveApi = _FakeArchiveApi({
        'notes.txt': Uint8List.fromList([1, 2]),
      });
      final fileIoApi = _FakeFileIoApi();
      ArchiveService.configureWithArchiveApi(
        archiveApi: archiveApi,
        fileIoApi: fileIoApi,
      );

      final context = await ArchiveService.open(
        container: _container,
        archivePathInContainer: 'backup.zip',
        pathStackEntryIndex: 0,
      );
      final extracted = await ArchiveService.extractToContainer(
        container: _container,
        archiveContext: context,
        entryPaths: const ['notes.txt'],
        targetDirInContainer: 'restored',
      );

      expect(context.listDirectory(''), contains(endsWith('|notes.txt')));
      expect(extracted, 1);
      expect(fileIoApi.writtenPaths, ['restored/notes.txt']);
      expect(archiveApi.scannedVaultPaths, ['backup.zip']);
      expect(archiveApi.extractedIndexes, [0]);
    },
  );

  test(
    'streams an archive media preview through the native archive API',
    () async {
      final archiveApi = _FakeArchiveApi({
        'clip.mp4': Uint8List.fromList([1, 2]),
      });
      ArchiveService.configureWithArchiveApi(
        archiveApi: archiveApi,
        fileIoApi: _FakeFileIoApi(),
      );

      final context = await ArchiveService.open(
        container: _container,
        archivePathInContainer: 'backup.zip',
        pathStackEntryIndex: 0,
      );

       final stageResult = await context.stageEntryForBrowse('clip.mp4');
      expect(stageResult.status, ArchiveOpenStatus.ok);
      expect(stageResult.path, '/private/cache/archive_browse_clip.mp4');
      expect(archiveApi.stagedIndexes, [0]);
    },
  );

  group('extracting nested folders into a vault-like destination', () {
    test('extracts a folder whose files all sit in nested subfolders', () async {
      final archiveApi = _FakeArchiveApi({
        'sub1/sub2/deep.txt': Uint8List.fromList([1]),
        'sub1/sub2/more.txt': Uint8List.fromList([2]),
      });
      final io = _VaultLikeFileIoApi();
      ArchiveService.configureWithArchiveApi(
        archiveApi: archiveApi,
        fileIoApi: io,
      );
      final context = await ArchiveService.open(
        container: _container,
        archivePathInContainer: 'test.zip',
        pathStackEntryIndex: 0,
      );

      final count = await ArchiveService.extractSelectedToContainer(
        container: _container,
        archiveContext: context,
        entryPaths: const ['sub1'],
        targetDirInContainer: '',
      );

      expect(count, 2);
      expect(io.files, ['sub1/sub2/deep.txt', 'sub1/sub2/more.txt']);
      // Parents first, and each folder only once.
      expect(io.createCalls, ['sub1', 'sub1/sub2']);
    });

    test('creates a destination folder that does not exist yet', () async {
      final archiveApi = _FakeArchiveApi({
        'sub1/sub2/deep.txt': Uint8List.fromList([1]),
        'sub1/top.txt': Uint8List.fromList([2]),
      });
      final io = _VaultLikeFileIoApi();
      ArchiveService.configureWithArchiveApi(
        archiveApi: archiveApi,
        fileIoApi: io,
      );
      final context = await ArchiveService.open(
        container: _container,
        archivePathInContainer: 'test.zip',
        pathStackEntryIndex: 0,
      );

      final count = await ArchiveService.extractSelectedToContainer(
        container: _container,
        archiveContext: context,
        entryPaths: const ['sub1'],
        targetDirInContainer: 'out/test',
      );

      expect(count, 2);
      expect(io.files, [
        'out/test/sub1/sub2/deep.txt',
        'out/test/sub1/top.txt',
      ]);
    });

    test('the case-collision route also creates every missing ancestor', () async {
      final archiveApi = _FakeArchiveApi({
        'sub1/sub2/deep.txt': Uint8List.fromList([1]),
      });
      final io = _VaultLikeFileIoApi();
      ArchiveService.configureWithArchiveApi(
        archiveApi: archiveApi,
        fileIoApi: io,
      );
      final context = await ArchiveService.open(
        container: _container,
        archivePathInContainer: 'test.zip',
        pathStackEntryIndex: 0,
      );

      final count = await ArchiveService.extractMappedToContainer(
        container: _container,
        archiveContext: context,
        destRelByEntryPath: const {
          'sub1/sub2/deep.txt': 'sub1/sub2/deep.txt',
        },
        targetDirInContainer: '',
      );

      expect(count, 1);
      expect(io.files, ['sub1/sub2/deep.txt']);
    });
  });

  group('ArchiveService extension helpers', () {
    test('.apk is openable as an archive but is not an archive extension', () {
      // isArchive() also backs isUnsupportedArchiveCarrierName() (composite
      // containers), where an .apk is a valid carrier -- so it must stay
      // false there even though the native engine can read an APK as a ZIP.
      expect(ArchiveService.isArchive('apk'), isFalse);
      expect(ArchiveService.isZipLikePackage('apk'), isTrue);
      expect(ArchiveService.isOpenableAsArchive('apk'), isTrue);
    });

    test('helpers are case-insensitive', () {
      expect(ArchiveService.isZipLikePackage('APK'), isTrue);
      expect(ArchiveService.isOpenableAsArchive('Apk'), isTrue);
      expect(ArchiveService.isOpenableAsArchive('ZIP'), isTrue);
    });

    test('real archive extensions stay openable', () {
      for (final ext in ArchiveService.allArchiveExtensions) {
        expect(ArchiveService.isArchive(ext), isTrue, reason: ext);
        expect(ArchiveService.isOpenableAsArchive(ext), isTrue, reason: ext);
        expect(ArchiveService.isZipLikePackage(ext), isFalse, reason: ext);
      }
    });

    test('every format the app can create is openable and opens on tap', () {
      // tar.gz / tar.bz2 / tar.xz / tar.zst / tar.lzma are named by their last
      // extension; iso and cpio have their own.
      for (final ext in [
        'zip', '7z', 'tar', 'gz', 'bz2', 'xz', 'zst', 'lzma', 'iso', 'cpio',
      ]) {
        expect(ArchiveService.opensOnTap(ext), isTrue, reason: ext);
        expect(ArchiveService.isOpenableAsArchive(ext), isTrue, reason: ext);
      }
      expect(ArchiveService.opensOnTap('ISO'), isTrue);
      expect(ArchiveService.opensOnTap('Cpio'), isTrue);
    });

    test('iso/cpio open on tap but are not rejected as composite carriers', () {
      // isArchive() backs isUnsupportedArchiveCarrierName(); an ISO image is a
      // valid composite-container carrier, so it must stay false there.
      expect(ArchiveService.isArchive('iso'), isFalse);
      expect(ArchiveService.isArchive('cpio'), isFalse);
      expect(ArchiveService.isIsoOrCpio('iso'), isTrue);
      expect(ArchiveService.isZipLikePackage('iso'), isFalse);
    });

    test('an apk is still not opened on tap', () {
      expect(ArchiveService.opensOnTap('apk'), isFalse);
    });

    test('unrelated extensions are not openable as an archive', () {
      for (final ext in ['txt', 'pdf', 'xapk', '']) {
        expect(ArchiveService.isOpenableAsArchive(ext), isFalse, reason: ext);
      }
    });
  });
  group('archives inside archives', () {
    test('archives that open on tap also open from inside an archive', () {
      for (final (name, ext) in [
        ('inner.zip', 'zip'),
        ('inner.7z', '7z'),
        ('data.tar', 'tar'),
        ('logs.gz', 'gz'),
        ('disc.iso', 'iso'),
        ('INNER.ZIP', 'zip'),
      ]) {
        expect(ArchiveService.canOpenNested(name, ext), isTrue, reason: name);
      }
    });

    test('files that are not archives do not open as one', () {
      expect(ArchiveService.canOpenNested('notes.txt', 'txt'), isFalse);
      expect(ArchiveService.canOpenNested('photo.jpg', 'jpg'), isFalse);
      // An APK is a ZIP but a tap means "install", archive or not.
      expect(ArchiveService.canOpenNested('app.apk', 'apk'), isFalse);
    });

    test('split archive parts are not opened: their siblings are not on disk', () {
      expect(ArchiveService.canOpenNested('backup.7z.001', '7z'), isFalse);
      expect(ArchiveService.canOpenNested('backup.zip.001', 'zip'), isFalse);
      expect(ArchiveService.canOpenNested('backup.z01', 'zip'), isFalse);
    });

    test('nesting deeper than the limit is refused', () async {
      const empty = ArchiveIndexResult(
        status: ArchiveOpenStatus.ok,
        entries: [],
        isSolid: false,
        errorMessage: '',
      );
      var chain = ArchiveContext.fromScanResult(
        archivePathInContainer: 'a0.zip',
        pathStackEntryIndex: 0,
        indexResult: empty,
      );
      for (var depth = 1; depth <= ArchiveContext.maxNestingDepth; depth++) {
        chain = ArchiveContext.fromScanResult(
          archivePathInContainer: 'a$depth.zip',
          pathStackEntryIndex: depth,
          indexResult: empty,
          parent: chain,
        );
      }
      expect(chain.nestingDepth, ArchiveContext.maxNestingDepth);

      await expectLater(
        ArchiveService.openNested(
          parent: chain,
          source: StagedArchiveSource(
            '/cache/archive_browse_1_x.zip',
            _FakeArchiveApi({}),
          ),
          archiveName: 'too-deep.zip',
          pathStackEntryIndex: ArchiveContext.maxNestingDepth + 1,
        ),
        throwsStateError,
      );
    });

    test('openLocal preserves archivePathInContainer relative path when provided', () async {
      final fakeApi = _FakeArchiveApi({'file.txt': Uint8List.fromList([1, 2, 3])});
      ArchiveService.configureWithArchiveApi(
        archiveApi: fakeApi,
        fileIoApi: _FakeFileIoApi(),
      );

      final ctx = await ArchiveService.openLocal(
        pathOrUri: '/storage/emulated/0/Download/test.zip',
        archiveName: 'test.zip',
        archivePathInContainer: 'Download/test.zip',
      );

      expect(ctx.archivePathInContainer, 'Download/test.zip');
      expect(ctx.localPathOrUri, '/storage/emulated/0/Download/test.zip');
    });

    test('openLocal defaults archivePathInContainer to archiveName', () async {
      final fakeApi = _FakeArchiveApi({'file.txt': Uint8List.fromList([1, 2, 3])});
      ArchiveService.configureWithArchiveApi(
        archiveApi: fakeApi,
        fileIoApi: _FakeFileIoApi(),
      );

      final ctx = await ArchiveService.openLocal(
        pathOrUri: '/storage/emulated/0/Download/test.zip',
        archiveName: 'test.zip',
      );

      expect(ctx.archivePathInContainer, 'test.zip');
    });
  });

  group('bulk native extraction routes', () {
    Future<ArchiveContext> openThree(_BulkFakeArchiveApi api, VaultFileIoApi io) async {
      ArchiveService.configureWithArchiveApi(archiveApi: api, fileIoApi: io);
      return ArchiveService.open(
        container: _container,
        archivePathInContainer: 'test.zip',
        pathStackEntryIndex: 0,
      );
    }

    Map<String, Uint8List> threeFiles() => {
      'a/x.txt': Uint8List.fromList([1]),
      'a/y.txt': Uint8List.fromList([2]),
      'b/z.txt': Uint8List.fromList([3]),
    };

    test('ArchiveOpenStatus 5 is noSpace and unknown values stay ioError', () {
      expect(ArchiveOpenStatus.fromInt(5), ArchiveOpenStatus.noSpace);
      expect(ArchiveOpenStatus.fromInt(4), ArchiveOpenStatus.ioError);
      expect(ArchiveOpenStatus.fromInt(99), ArchiveOpenStatus.ioError);
    });

    test('a selection is one native pass, by scan index, under its destinations', () async {
      final api = _BulkFakeArchiveApi(threeFiles());
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      final count = await ArchiveService.extractSelectedToContainer(
        container: _container,
        archiveContext: context,
        entryPaths: const ['a'],
        targetDirInContainer: 'out',
      );

      expect(count, 2);
      expect(api.bulkCalls, hasLength(1));
      expect(api.bulkCalls.single.entryIndices, [0, 1]);
      expect(api.bulkCalls.single.destRelPaths, ['a/x.txt', 'a/y.txt']);
      expect(api.bulkCalls.single.destDirPath, 'out');
      // Nothing went through the one-call-per-file route.
      expect(api.extractedIndexes, isEmpty);
      expect(api.stagedIndexes, isEmpty);
      expect(io.files, isEmpty);
    });

    test('the case-collision route (mapped destinations) is also one native pass', () async {
      final api = _BulkFakeArchiveApi(threeFiles());
      final context = await openThree(api, _VaultLikeFileIoApi());

      final count = await ArchiveService.extractMappedToContainer(
        container: _container,
        archiveContext: context,
        destRelByEntryPath: const {
          'a/x.txt': 'a/x.txt',
          'b/z.txt': 'b/z (1).txt',
        },
        targetDirInContainer: '',
      );

      expect(count, 2);
      expect(api.bulkCalls.single.entryIndices, [0, 2]);
      expect(api.bulkCalls.single.destRelPaths, ['a/x.txt', 'b/z (1).txt']);
    });

    test('goes file by file when the native pass fails for another reason', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.ioError,
      );
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      final count = await ArchiveService.extractSelectedToContainer(
        container: _container,
        archiveContext: context,
        entryPaths: const ['a'],
        targetDirInContainer: '',
      );

      expect(api.bulkCalls, hasLength(1));
      expect(count, 2);
      expect(io.files, ['a/x.txt', 'a/y.txt']);
      expect(api.extractedIndexes, [0, 1]);
    });

    test('a full destination stops a selection instead of retrying every file', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.noSpace,
      );
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      await expectLater(
        ArchiveService.extractSelectedToContainer(
          container: _container,
          archiveContext: context,
          entryPaths: const ['a'],
          targetDirInContainer: '',
        ),
        throwsA(isA<ArchiveNoSpaceException>()),
      );
      expect(api.extractedIndexes, isEmpty);
      expect(io.files, isEmpty);
    });

    test('a full destination stops extract-all instead of retrying every file', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.noSpace,
      );
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      await expectLater(
        ArchiveService.extractAllToContainer(
          container: _container,
          archiveContext: context,
          targetDirInContainer: '',
        ),
        throwsA(isA<ArchiveNoSpaceException>()),
      );
      expect(api.bulkCalls, hasLength(1));
      expect(api.bulkCalls.single.entryIndices, isNull);
      expect(api.extractedIndexes, isEmpty);
      expect(io.files, isEmpty);
    });

    test('a pass that failed after writing files is reported, not redone file by file', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.ioError,
        bulkExtracted: 1,
        bulkError: '2 file(s) could not be written to the vault',
      );
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      await expectLater(
        ArchiveService.extractAllToContainer(
          container: _container,
          archiveContext: context,
          targetDirInContainer: '',
        ),
        throwsA(
          isA<ArchiveExtractException>()
              .having((e) => e.extractedCount, 'extractedCount', 1)
              .having((e) => e.message, 'message', contains('after 1 file(s)'))
              .having((e) => e.message, 'message', contains('could not be written')),
        ),
      );
      // The slow route never ran.
      expect(api.bulkCalls, hasLength(1));
      expect(api.extractedIndexes, isEmpty);
      expect(api.stagedIndexes, isEmpty);
      expect(io.files, isEmpty);
    });

    test('the same holds for a selection', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.ioError,
        bulkExtracted: 1,
      );
      final io = _VaultLikeFileIoApi();
      final context = await openThree(api, io);

      await expectLater(
        ArchiveService.extractSelectedToContainer(
          container: _container,
          archiveContext: context,
          entryPaths: const ['a'],
          targetDirInContainer: '',
        ),
        throwsA(isA<ArchiveExtractException>()),
      );
      expect(api.extractedIndexes, isEmpty);
      expect(io.files, isEmpty);
    });

    test('a wrong passphrase is reported at once, even though nothing was written', () async {
      final api = _BulkFakeArchiveApi(
        threeFiles(),
        bulkStatus: ArchiveOpenStatus.wrongPassphrase,
      );
      final context = await openThree(api, _VaultLikeFileIoApi());

      await expectLater(
        ArchiveService.extractAllToContainer(
          container: _container,
          archiveContext: context,
          targetDirInContainer: '',
        ),
        throwsA(
          isA<ArchiveExtractException>().having(
            (e) => e.message,
            'message',
            contains('wrong passphrase'),
          ),
        ),
      );
      expect(api.extractedIndexes, isEmpty);
    });

    test('scrubForLog keeps what went wrong and drops what names the files', () {
      expect(
        ArchiveService.scrubForLog("Can't write 'Holiday Photos/IMG_0001.jpg': No space left on device"),
        "Can't write <name>: No space left on device",
      );
      expect(
        ArchiveService.scrubForLog('open failed for /storage/emulated/0/Docs/secret.zip (errno 13)'),
        'open failed for <path> (errno 13)',
      );
      expect(
        ArchiveService.scrubForLog('Truncated input while reading report.pdf'),
        'Truncated input while reading <file>',
      );
      expect(ArchiveService.scrubForLog(''), '');
      expect(ArchiveService.scrubForLog('x ' * 200).length, lessThanOrEqualTo(163));
    });

    test('an entry the scan does not list sends the selection down the per-entry route', () async {
      final api = _BulkFakeArchiveApi(threeFiles());
      final context = await openThree(api, _VaultLikeFileIoApi());

      await ArchiveService.extractMappedToContainer(
        container: _container,
        archiveContext: context,
        destRelByEntryPath: const {'missing.txt': 'missing.txt'},
        targetDirInContainer: '',
      );

      expect(api.bulkCalls, isEmpty);
    });
  });

  group('free-space check before extracting', () {
    Future<ArchiveContext> openSized(VaultFileIoApi io) async {
      ArchiveService.configureWithArchiveApi(
        archiveApi: _FakeArchiveApi({
          'big/a.bin': Uint8List(60),
          'big/b.bin': Uint8List(40),
          'small.txt': Uint8List(5),
        }),
        fileIoApi: io,
      );
      return ArchiveService.open(
        container: _container,
        archivePathInContainer: 'test.zip',
        pathStackEntryIndex: 0,
      );
    }

    test('adds up what a whole archive, a folder and a sub-path would write', () async {
      final context = await openSized(_SpaceFileIoApi(null));

      expect(ArchiveService.extractTotalBytes(context), 105);
      expect(
        ArchiveService.extractTotalBytes(context, selectedEntryPaths: const ['big']),
        100,
      );
      expect(ArchiveService.extractTotalBytes(context, subPath: 'big'), 100);
    });

    test('reports the shortfall when the archive does not fit', () async {
      final context = await openSized(_SpaceFileIoApi(const [1000, 50]));

      final shortfall = await ArchiveService.extractSpaceShortfall(_container, context);

      expect(shortfall, isNotNull);
      expect(shortfall!.required, 105);
      expect(shortfall.free, 50);
    });

    test('is silent when it fits, and when free space cannot be read', () async {
      final fits = await openSized(_SpaceFileIoApi(const [100000, 99999]));
      expect(await ArchiveService.extractSpaceShortfall(_container, fits), isNull);

      final unknown = await openSized(_SpaceFileIoApi(null));
      expect(await ArchiveService.extractSpaceShortfall(_container, unknown), isNull);
    });

    test('only the selected files count against the free space', () async {
      final context = await openSized(_SpaceFileIoApi(const [1000, 50]));

      // 5 bytes fit in 50 free; the whole archive (105) does not.
      expect(
        await ArchiveService.extractSpaceShortfall(
          _container,
          context,
          selectedEntryPaths: const ['small.txt'],
        ),
        isNull,
      );
    });
  });
}
