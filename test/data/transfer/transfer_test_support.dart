// In-memory stand-ins for the storage layer, so the transfer logic can be
// exercised (and made to fail on demand) without a device or a vault.

import 'dart:typed_data';

import 'package:vaultexplorer/data/transfer/transfer_backend.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';

class FakeBackend implements TransferBackend {
  /// path -> size
  final Map<String, int> srcFiles = {};
  final Set<String> srcDirs = {};
  final Map<String, int> destFiles = {};
  final Set<String> destDirs = {};

  /// Source path -> error thrown by copyFile for that file.
  final Map<String, Object> copyErrors = {};

  /// For a failing copy: leave this many bytes at the destination first, the
  /// way a real interrupted write does.
  final Map<String, int> partialBytesOnError = {};

  /// Destination paths whose removal fails.
  final Set<String> removeDestFails = {};

  /// Source paths that cannot be deleted.
  final Set<String> deleteSourceFails = {};

  /// Source folders that are listed in their parent but cannot be read
  /// themselves (listSource returns null).
  final Set<String> unreadableDirs = {};

  /// Called at the start of every copyFile (before anything is written).
  Future<void> Function(TransferFileJob job)? beforeCopy;

  /// Called after the bytes are "written" but before copyFile returns.
  Future<void> Function(TransferFileJob job)? afterWrite;

  /// Everything that happened, in order: `copy:<src>`, `del:<src>`,
  /// `rmdest:<dest>`.
  final List<String> events = [];

  final List<String> copied = []; // source paths, in order, completed copies
  final List<String> started = []; // every copy attempt
  final List<String> deletedSources = [];

  /// Mimics a storage layer whose folder delete takes the contents with it.
  /// The executor must never rely on the backend refusing non-empty folders.
  bool deleteFolderIsRecursive = false;
  bool createDirFails = false;
  final Set<String> createDirFailsFor = {};

  static String _parent(String p) {
    final i = p.lastIndexOf('/');
    return i <= 0 ? '' : p.substring(0, i);
  }

  void addSourceTree(String root, Map<String, int> files, {Set<String>? dirs}) {
    srcDirs.add(root);
    for (final d in dirs ?? const <String>{}) {
      srcDirs.add('$root/$d');
    }
    files.forEach((rel, size) {
      srcFiles['$root/$rel'] = size;
      var p = _parent('$root/$rel');
      while (p.length > root.length) {
        srcDirs.add(p);
        p = _parent(p);
      }
    });
  }

  @override
  Future<List<TransferSourceEntry>?> listSource(String path) async {
    if (!srcDirs.contains(path) || unreadableDirs.contains(path)) return null;
    final out = <TransferSourceEntry>[];
    for (final d in srcDirs) {
      if (d != path && _parent(d) == path) {
        out.add(
          TransferSourceEntry(
            name: d.substring(path.length + 1),
            isDirectory: true,
            modifiedSecs: 1,
          ),
        );
      }
    }
    srcFiles.forEach((f, size) {
      if (_parent(f) == path) {
        out.add(
          TransferSourceEntry(
            name: f.substring(path.length + 1),
            isDirectory: false,
            sizeBytes: size,
            modifiedSecs: 2,
          ),
        );
      }
    });
    out.sort((a, b) => a.name.compareTo(b.name));
    return out;
  }

  @override
  Future<void> createDirectory(
    String destPath, {
    required int modifiedSecs,
  }) async {
    if (createDirFails || createDirFailsFor.contains(destPath)) {
      throw const TransferException(TransferFailureReason.copyFailed);
    }
    destDirs.add(destPath);
  }

  @override
  Future<int> copyFile(TransferFileJob job) async {
    started.add(job.sourcePath);
    await beforeCopy?.call(job);
    final size = srcFiles[job.sourcePath];
    if (size == null) throw const TransferSourceMissingException();
    final err = copyErrors[job.sourcePath];
    if (err != null) {
      final partial = partialBytesOnError[job.sourcePath];
      if (partial != null) destFiles[job.destPath] = partial;
      throw err;
    }
    destFiles[job.destPath] = size;
    await afterWrite?.call(job);
    copied.add(job.sourcePath);
    events.add('copy:${job.sourcePath}');
    return size;
  }

  @override
  Future<bool> removeDestination(
    String destPath, {
    required bool isDirectory,
  }) async {
    if (removeDestFails.contains(destPath)) return false;
    events.add('rmdest:$destPath');
    destFiles.remove(destPath);
    return true;
  }

  @override
  Future<int?> destinationSize(String destPath) async => destFiles[destPath];

  @override
  Future<bool> sourceExists(String path, {required bool isDirectory}) async =>
      isDirectory ? srcDirs.contains(path) : srcFiles.containsKey(path);

  @override
  Future<bool> deleteSource(
    String sourcePath, {
    required bool isDirectory,
  }) async {
    if (deleteSourceFails.contains(sourcePath)) return false;
    if (isDirectory) {
      final hasChildren =
          srcFiles.keys.any((f) => _parent(f) == sourcePath) ||
          srcDirs.any((d) => d != sourcePath && _parent(d) == sourcePath);
      if (hasChildren && !deleteFolderIsRecursive) return false;
      srcFiles.removeWhere((f, _) => f.startsWith('$sourcePath/'));
      srcDirs.removeWhere(
        (d) => d == sourcePath || d.startsWith('$sourcePath/'),
      );
    } else {
      srcFiles.remove(sourcePath);
    }
    deletedSources.add(sourcePath);
    events.add('del:$sourcePath');
    return true;
  }
}

class FakeNames implements TransferNamePolicy {
  FakeNames({this.caseSensitive = true, this.existing = const {}});

  final bool caseSensitive;

  /// Names already present at the destination, lowercased.
  final Set<String> existing;

  @override
  bool get destinationCaseSensitive => caseSensitive;

  @override
  Future<Set<String>> takenNames(
    String destFolderPath,
    List<String> sourceChildNames,
  ) async => {for (final n in sourceChildNames) n.toLowerCase(), ...existing};

  @override
  String uniqueName(String name, Set<String> takenLowercase) {
    var i = 1;
    while (true) {
      final candidate = '$name ($i)';
      if (!takenLowercase.contains(candidate.toLowerCase())) return candidate;
      i++;
    }
  }
}

class TestControl implements TransferRunControl {
  @override
  bool cancelRequested = false;
  @override
  TransferStopReason? stopReason;
  @override
  bool abortInFlight = false;
}

const vaultA = TransferEndpoint(
  uri: 'content://vault/a',
  displayName: 'Vault A',
  isVault: true,
);
const phone = TransferEndpoint(
  uri: 'file:///storage/emulated/0',
  displayName: 'Phone',
  isVault: false,
);

TransferItem folderItem({
  int index = 0,
  String src = '/Photos',
  String dst = '/Backup/Photos',
  bool move = false,
}) => TransferItem(
  index: index,
  sourcePath: src,
  destPath: dst,
  isDirectory: true,
  removeSource: move,
);

TransferItem fileItem({
  int index = 0,
  String src = '/a.txt',
  String dst = '/Backup/a.txt',
  bool move = false,
}) => TransferItem(
  index: index,
  sourcePath: src,
  destPath: dst,
  isDirectory: false,
  removeSource: move,
);

TransferManifest newManifest(
  List<TransferItem> items, {
  bool move = false,
  TransferEndpoint source = phone,
  TransferEndpoint destination = vaultA,
  bool trackChanges = true,
}) => TransferManifest.create(
  source: source,
  destination: destination,
  destinationDir: '/Backup',
  isMove: move,
  items: items,
  trackChanges: trackChanges,
);

/// A reversible "cipher" that visibly changes the bytes (XOR), so a test can
/// tell sealed output from plaintext without real crypto.
class XorCipher implements TransferJournalCipher {
  XorCipher([this.key = 0x5a]);
  final int key;
  bool unavailable = false;
  int sealCalls = 0;

  @override
  Future<Uint8List?> seal(Uint8List plain) async {
    sealCalls++;
    if (unavailable) return null;
    final out = Uint8List(plain.length + 1);
    out[0] = 0x7f; // "tag": opening checks it, like an AEAD would
    for (var i = 0; i < plain.length; i++) {
      out[i + 1] = plain[i] ^ key;
    }
    return out;
  }

  @override
  Future<Uint8List?> open(Uint8List sealed) async {
    if (sealed.isEmpty || sealed[0] != 0x7f) return null;
    final out = Uint8List(sealed.length - 1);
    for (var i = 1; i < sealed.length; i++) {
      out[i - 1] = sealed[i] ^ key;
    }
    return out;
  }
}
