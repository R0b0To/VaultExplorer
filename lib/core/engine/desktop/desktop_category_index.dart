// The desktop's "platform file index": every file of a kind under a storage root, from the engine's native tree scan
// (ABI 22: ve_tree_scan, treescan/tree_scan.cpp) behind the same `queryCategoryIndex` call Android answers from
// MediaStore. The category and gallery views of Local Storage therefore take the same fast path on both platforms
// (features/browser/services/device_category_index.dart), instead of a Dart walk with an awaited stat per file.
//
// Wire shape (channel method `queryCategoryIndex`), the same one `CategoryMediaIndexApi` speaks:
//   args    {'rootPath': String, 'extensions': List<String>, 'limit': int,
//            'prunedFolderNames': List<String>?, 'skippedFolderPaths': List<String>?, 'respectNoMedia': bool?}
//   answer  {'entries': List<String> of `F|size|mtime|path from the root`, 'truncated': bool}
//           or null when the scan cannot answer (root missing / unreadable, cancelled, engine error), which is the
//           documented "walk the folders instead" signal.
// Hidden names (a leading '.', the system folders) are always left out: the caller does not ask for them through the
// index (DeviceCategoryIndex.lookup answers null when hidden files are shown, and the walk takes over).
//
// A newer question for the same root supersedes the one still running (the person switched category, pulled to
// refresh): the old scan is cancelled through the engine's op registry and answers null, so scans of one tree never
// pile up behind each other.
import 'engine_worker_pool.dart';
import 've_native.dart';

class DesktopCategoryIndex {
  DesktopCategoryIndex({
    required this.pool,
    required this.registerOp,
    required this.unregisterOp,
    required this.cancelOp,
  });

  final EngineWorkerPool pool;
  final void Function(int opId) registerOp;
  final void Function(int opId) unregisterOp;
  final void Function(int opId) cancelOp;

  // Op ids of the host's own: far above the small ids the UI layers hand out, so the two never meet.
  static const _firstOpId = 1 << 30;
  static const _lastOpId = (1 << 31) - 1024;
  int _nextOpId = _firstOpId;

  /// The scan running for a root, by root path.
  final Map<String, int> _running = {};

  int _allocate() {
    final id = _nextOpId++;
    if (_nextOpId >= _lastOpId) _nextOpId = _firstOpId;
    return id;
  }

  /// The answer for one `queryCategoryIndex` call, or null (see the file comment).
  Future<Map<String, Object?>?> query(Map<Object?, Object?> args) async {
    final root = args['rootPath'];
    final extensions = _strings(args['extensions']);
    final limit = args['limit'];
    if (root is! String || root.isEmpty || extensions.isEmpty) return null;

    final previous = _running[root];
    if (previous != null) cancelOp(previous);
    final opId = _allocate();
    _running[root] = opId;
    registerOp(opId);
    try {
      final raw = await pool.call('treeScan', [
        root,
        extensions,
        _strings(args['prunedFolderNames']),
        _strings(args['skippedFolderPaths']),
        true, // skipHidden: see the file comment
        args['respectNoMedia'] != false,
        limit is int && limit > 0 ? limit : 0,
        0, // maxFolders: the engine's own bound
        0, // threads: the engine's choice for this machine
        opId,
      ]);
      final list = raw! as List<Object?>;
      if (list[0] as int != veOk) return null;
      final stats = list[2] as List<Object?>;
      return {
        'entries': (list[1] as List<Object?>).cast<String>(),
        'truncated': (stats[2] as int) != 0,
      };
    } finally {
      unregisterOp(opId);
      if (_running[root] == opId) _running.remove(root);
    }
  }

  static List<String> _strings(Object? value) =>
      value is List ? [for (final v in value) if (v is String && v.isNotEmpty) v] : const [];
}
