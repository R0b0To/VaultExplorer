/// One mounted vault's items, and the walk that keeps them current. Plain
/// Dart: the registry supplies the listing and the reading.
library;

/// A file holding a vault item, as a directory listing reported it.
typedef ItemFile = ({String path, int size, int modified});

class VaultItemSlice<T extends Object> {
  VaultItemSlice({
    required this.walk,
    required this.load,
    required this.onChanged,
    this.parallelReads = 4,
  });

  /// Every item file in the vault. Calls `incomplete` for a folder it could
  /// not list, so that nothing is taken for deleted because it was not seen.
  final Stream<ItemFile> Function(void Function() incomplete) walk;

  /// Reads one item; null if there is none to read at [path]. A [size] of 0
  /// means it is not known.
  final Future<T?> Function(String path, int size) load;

  final void Function() onChanged;
  final int parallelReads;

  final Map<String, ({T item, int size, int modified})> _cache = {};

  /// Paths [reload]ed since the running walk began. It must not overwrite them
  /// with what it read earlier, nor drop them for not having listed them.
  final Set<String> _reloaded = {};

  Future<void>? _run;
  bool _again = false;
  bool _force = false;
  bool _disposed = false;

  bool get isScanning => _run != null;

  Iterable<T> get items => _cache.values.map((cached) => cached.item);

  /// Walks the vault, reading only files whose size or modified time changed
  /// since they were last read; [force] reads them all. A call made during a
  /// walk runs another after it, as the change it is for may be in a folder
  /// already listed.
  Future<void> scan({bool force = false}) {
    if (_disposed) return Future<void>.value();
    _again = true;
    _force = _force || force;
    return _run ??= _drain();
  }

  /// Reads one file the app has just written, renamed or deleted.
  Future<void> reload(String path) async {
    if (_disposed) return;
    _reloaded.add(path);
    final item = await _tryLoad(path, 0);
    if (_disposed) return;
    if (item == null) {
      _cache.remove(path);
    } else {
      // No stamp, so the next walk reads it again and records one.
      _cache[path] = (item: item, size: 0, modified: 0);
    }
    onChanged();
  }

  /// Drops every item and abandons any walk in progress.
  void dispose() {
    _disposed = true;
    _cache.clear();
  }

  Future<void> _drain() async {
    // Never call back before scan() has returned: its first caller is a
    // provider's build().
    await null;
    while (_again && !_disposed) {
      _again = false;
      final force = _force;
      _force = false;
      await _walkOnce(force);
    }
    _run = null;
    if (!_disposed) onChanged();
  }

  Future<void> _walkOnce(bool force) async {
    _reloaded.clear();
    final seen = <String>{};
    final reads = <Future<void>>{};
    var complete = true;
    try {
      await for (final file in walk(() => complete = false)) {
        if (_disposed) return;
        seen.add(file.path);
        final cached = _cache[file.path];
        final unchanged =
            cached != null &&
            file.modified > 0 &&
            cached.modified == file.modified &&
            cached.size == file.size;
        if (unchanged && !force) continue;
        while (reads.length >= parallelReads) {
          await Future.any(reads);
        }
        late final Future<void> read;
        read = _readListed(file).whenComplete(() {
          reads.remove(read);
        });
        reads.add(read);
      }
    } catch (_) {
      // The vault went away mid-walk: keep what there is.
      complete = false;
    }
    await Future.wait(reads.toList());
    if (_disposed || !complete) return;
    final before = _cache.length;
    _cache.removeWhere(
      (path, _) => !seen.contains(path) && !_reloaded.contains(path),
    );
    if (_cache.length != before) onChanged();
  }

  Future<void> _readListed(ItemFile file) async {
    final item = await _tryLoad(file.path, file.size);
    if (_disposed || _reloaded.contains(file.path)) return;
    if (item == null) {
      if (_cache.remove(file.path) == null) return;
    } else {
      _cache[file.path] = (
        item: item,
        size: file.size,
        modified: file.modified,
      );
    }
    onChanged();
  }

  /// One unreadable item must not end the walk.
  Future<T?> _tryLoad(String path, int size) async {
    try {
      return await load(path, size);
    } catch (_) {
      // Unreadable items are left out of the list.
      return null;
    }
  }
}
