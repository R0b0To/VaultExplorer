// The transfer manifest: a complete, per-file record of one copy/move.
//
// File operations used to track one status per *selected* item, so a folder
// with 5,000 files was a single "success" or "failed". When that folder copy
// stopped half-way (disk full, a vault lock, a crash) nobody could say which
// files were already across, and a retry started from zero.
//
// The manifest lists every file and folder inside every selected item, with
// its own state, bytes and failure reason. It is the source of truth that:
//   * the UI reads to show completed / failed / pending files,
//   * the executor reads to skip finished files when a transfer is retried,
//   * the journal persists (sealed) so a transfer survives a vault lock or a
//     process restart.
//
// This file is deliberately pure Dart (no Flutter, no platform channels) so
// the logic can be unit-tested without a device.
//
// PRIVACY: the manifest holds paths (sensitive) but never file contents. The
// journal that persists it is sealed; see transfer_journal.dart. Failure
// *details* (free text that may embed a path) are kept in memory only and are
// never serialised.

import 'dart:math';

/// State of one file or folder in a transfer.
enum TransferEntryState {
  /// Not started, or started and rolled back (interrupted, cancelled).
  pending,

  /// A copy is in flight right now. After a process death a `running` entry
  /// means "a partial destination may exist"; see [TransferEntry.destinationDirty].
  running,

  /// Written to the destination (and, for a vault, finalised).
  completed,

  /// Tried and did not work; see [TransferEntry.failure].
  failed,
}

enum TransferEntryKind { file, directory }

/// Why an entry is in [TransferEntryState.failed]. Stable codes: they are
/// persisted by index, so only ever append new values at the end.
enum TransferFailureReason {
  sourceMissing,
  unreadableSource,
  copyFailed,
  destinationWriteFailed,
  diskFull,

  /// The folder this entry lives in could not be created at the destination.
  parentFolderFailed,
  unexpected,

  /// A rename / move inside the storage layer was refused.
  moveFailed,

  /// The original was changed (another size or time) after the transfer was
  /// planned, so what is there now is not what the earlier files were copied
  /// from. Retrying takes the file as it is now.
  sourceChanged,

  /// The app no longer has permission to read or write the folder (revoked
  /// since the transfer began); access has to be granted again.
  accessDenied,

  /// A delete was refused, or a folder still had something in it that the
  /// plan did not list (so it was left alone).
  deleteFailed,

  /// The import engine left the file out because its name cannot be used in
  /// the vault.
  invalidName,
}

/// Why a transfer stopped before finishing. Persisted by index (append only).
enum TransferStopReason {
  /// A lock was requested (or the vault went away): stopped at a safe boundary.
  lock,
  diskFull,

  /// The destination kept refusing writes.
  destinationFailing,

  /// The person cancelled.
  cancelled,

  /// Found half-done after the app was killed or restarted.
  processEnded,
}

enum TransferPhase {
  /// Planned (tree walked) but not started.
  planned,
  running,

  /// Stopped before finishing; see [TransferManifest.stopReason].
  stopped,

  /// Ran to the end. Individual entries may still have failed.
  finished,
}

/// How an item is transferred.
enum TransferStrategy {
  /// Copy every file and folder, then (for a move) remove the original.
  tree,

  /// Done in one atomic step by the storage layer (a rename or SAF move):
  /// there is exactly one entry and nothing to resume part-way.
  atomic,
}

/// One end of a transfer. Identified by [uri] (stable across mounts), never by
/// the native volume id, which is recycled every time a vault is mounted.
class TransferEndpoint {
  const TransferEndpoint({
    required this.uri,
    required this.displayName,
    required this.isVault,
  });

  final String uri;
  final String displayName;

  /// True for an encrypted vault, false for plain device storage.
  final bool isVault;

  Map<String, Object?> toJson() => {'u': uri, 'n': displayName, 'v': isVault};

  factory TransferEndpoint.fromJson(Object? json) {
    final m = _asMap(json);
    return TransferEndpoint(
      uri: _asString(m['u']),
      displayName: _asString(m['n']),
      isVault: m['v'] == true,
    );
  }
}

/// One file or folder inside an item, addressed relative to the item's root.
///
/// Fields change only through [TransferManifest] so its counters and change
/// tracking stay correct.
class TransferEntry {
  TransferEntry({
    required this.relPath,
    String? destRelPath,
    required this.kind,
    int sizeBytes = 0,
    int modifiedSecs = 0,
  }) : destRelPath = destRelPath ?? relPath,
       _sizeBytes = sizeBytes,
       _modifiedSecs = modifiedSecs;

  /// A folder whose contents could not be listed while planning. It starts out
  /// failed, so the person sees it (and can retry) instead of it silently
  /// copying as an empty folder.
  factory TransferEntry.unreadableFolder({
    required String relPath,
    String? destRelPath,
    int modifiedSecs = 0,
  }) {
    final e = TransferEntry(
      relPath: relPath,
      destRelPath: destRelPath,
      kind: TransferEntryKind.directory,
      modifiedSecs: modifiedSecs,
    );
    e._state = TransferEntryState.failed;
    e._failure = TransferFailureReason.unreadableSource;
    return e;
  }

  /// An entry that could not be taken on at all while planning (its source is
  /// gone, say). It starts out failed so the person sees it, with the reason.
  factory TransferEntry.failedAtPlanning({
    required String relPath,
    required TransferEntryKind kind,
    required TransferFailureReason reason,
    int sizeBytes = 0,
    int modifiedSecs = 0,
  }) {
    final e = TransferEntry(
      relPath: relPath,
      kind: kind,
      sizeBytes: sizeBytes,
      modifiedSecs: modifiedSecs,
    );
    e._state = TransferEntryState.failed;
    e._failure = reason;
    return e;
  }

  /// Path below the item's source root, '/'-separated. '' is the item itself.
  final String relPath;

  /// Path below the item's destination root. Differs from [relPath] only when
  /// a name had to be changed to avoid a case-insensitive clash.
  final String destRelPath;

  final TransferEntryKind kind;

  /// Size and time of the original, measured when the tree was planned (0 for
  /// folders). Only [TransferManifest.refreshSource] changes them, when the
  /// person retries a file whose original changed.
  int _sizeBytes;
  int _modifiedSecs;
  int get sizeBytes => _sizeBytes;
  int get modifiedSecs => _modifiedSecs;

  /// Position in the owning item's entry list; set when the plan is recorded.
  int _index = -1;
  TransferEntryState _state = TransferEntryState.pending;
  int _transferredBytes = 0;
  TransferFailureReason? _failure;
  String? _failureDetail;
  int _attempts = 0;
  bool _destinationDirty = false;

  TransferEntryState get state => _state;

  /// Bytes durably at the destination. Non-zero only for a completed file:
  /// an aborted or failed copy is removed, so its bytes do not count.
  int get transferredBytes => _transferredBytes;

  TransferFailureReason? get failure => _failure;

  /// Free-text detail for the current session only (may embed a path, so it is
  /// never persisted).
  String? get failureDetail => _failureDetail;

  /// How many times a copy of this entry has been started.
  int get attempts => _attempts;

  /// True when a partial or unverified file may still sit at the destination
  /// (a cleanup did not succeed, or the app died mid-copy). It is removed
  /// before the entry is copied again.
  bool get destinationDirty => _destinationDirty;

  bool get isFile => kind == TransferEntryKind.file;

  /// A folder that failed because it could not be read when the item was
  /// planned: no children are recorded for it, so a retry must walk it again
  /// (see `TransferPlanner.replanFailedFolders`) rather than "create" it empty.
  /// A folder that failed to be created at the destination fails for another
  /// reason and keeps its children.
  bool get isPlanningFailure =>
      isDirectory &&
      _state == TransferEntryState.failed &&
      (_failure == TransferFailureReason.unreadableSource ||
          _failure == TransferFailureReason.sourceMissing);
  bool get isDirectory => kind == TransferEntryKind.directory;
  bool get isFinished =>
      _state == TransferEntryState.completed ||
      _state == TransferEntryState.failed;

  List<Object?> _toJson() => [
    relPath,
    destRelPath == relPath ? null : destRelPath,
    kind.index,
    sizeBytes,
    modifiedSecs,
    _state.index,
    _transferredBytes,
    _failure?.index ?? -1,
    _attempts,
    _destinationDirty ? 1 : 0,
  ];

  factory TransferEntry._fromJson(Object? json) {
    final l = _asList(json);
    if (l.length < 10) throw const FormatException('short entry record');
    final e = TransferEntry(
      relPath: _asString(l[0]),
      destRelPath: l[1] == null ? null : _asString(l[1]),
      kind: _enumAt(TransferEntryKind.values, l[2]),
      sizeBytes: _asInt(l[3]),
      modifiedSecs: _asInt(l[4]),
    );
    e._state = _enumAt(TransferEntryState.values, l[5]);
    e._transferredBytes = _asInt(l[6]);
    final f = _asInt(l[7]);
    e._failure = f < 0 ? null : _enumAt(TransferFailureReason.values, f);
    e._attempts = _asInt(l[8]);
    e._destinationDirty = _asInt(l[9]) != 0;
    return e;
  }
}

/// One selected item (a file or a folder) and everything beneath it.
class TransferItem {
  TransferItem({
    required this.index,
    required this.sourcePath,
    required this.destPath,
    required this.isDirectory,
    this.strategy = TransferStrategy.tree,
    this.removeSource = false,
    this.skipped = false,
  });

  /// Position in the operation's item list.
  final int index;

  /// Container-relative path of the item at the source / its resolved path at
  /// the destination.
  final String sourcePath;
  final String destPath;
  final bool isDirectory;
  final TransferStrategy strategy;

  /// True for a move whose original must go once every file is across.
  final bool removeSource;

  /// Resolved as "skip" (conflict policy): nothing to transfer.
  final bool skipped;

  List<TransferEntry> _entries = <TransferEntry>[];
  bool _planned = false;
  bool _sourceRemoved = false;
  bool _sourceRemovalFailed = false;

  List<TransferEntry> get entries => List<TransferEntry>.unmodifiable(_entries);
  int get entryCount => _entries.length;
  TransferEntry entryAt(int i) => _entries[i];

  /// True once the tree was walked and [entries] is the full list.
  bool get isPlanned => _planned;

  /// A move's original has been removed (all files were across first).
  bool get sourceRemoved => _sourceRemoved;
  bool get sourceRemovalFailed => _sourceRemovalFailed;

  bool get allEntriesCompleted =>
      _planned &&
      _entries.every((e) => e._state == TransferEntryState.completed);

  Map<String, Object?> _toJson() => {
    'i': index,
    'sp': sourcePath,
    'dp': destPath,
    'dir': isDirectory,
    'st': strategy.index,
    'rm': removeSource,
    'sk': skipped,
    'pl': _planned,
    'sr': _sourceRemoved,
    'sf': _sourceRemovalFailed,
    'e': [for (final e in _entries) e._toJson()],
  };

  factory TransferItem._fromJson(Object? json) {
    final m = _asMap(json);
    final item = TransferItem(
      index: _asInt(m['i']),
      sourcePath: _asString(m['sp']),
      destPath: _asString(m['dp']),
      isDirectory: m['dir'] == true,
      strategy: _enumAt(TransferStrategy.values, m['st']),
      removeSource: m['rm'] == true,
      skipped: m['sk'] == true,
    );
    item._planned = m['pl'] == true;
    item._sourceRemoved = m['sr'] == true;
    item._sourceRemovalFailed = m['sf'] == true;
    item._entries = [
      for (final e in _asList(m['e'])) TransferEntry._fromJson(e),
    ];
    for (var i = 0; i < item._entries.length; i++) {
      item._entries[i]._index = i;
    }
    return item;
  }
}

/// The complete record of one copy or move.
class TransferManifest {
  TransferManifest({
    required this.id,
    required this.source,
    required TransferEndpoint destination,
    required this.destinationDir,
    required this.isMove,
    required List<TransferItem> items,
    DateTime? createdAt,
    this.trackChanges = true,
    this.isDelete = false,
    this.isImport = false,
    this.isArchiveCreate = false,
    this.isArchiveExtract = false,
  }) : createdAt = createdAt ?? DateTime.now(),
       _updatedAt = createdAt ?? DateTime.now(),
       _destination = destination,
       _items = List<TransferItem>.unmodifiable(items) {
    for (final item in _items) {
      for (final e in item._entries) {
        _tally(e, 1);
      }
    }
  }

  /// A new manifest with a random id.
  factory TransferManifest.create({
    required TransferEndpoint source,
    required TransferEndpoint destination,
    required String destinationDir,
    required bool isMove,
    required List<TransferItem> items,
    Random? random,
    DateTime? now,
    bool trackChanges = true,
    bool isDelete = false,
    bool isImport = false,
    bool isArchiveCreate = false,
    bool isArchiveExtract = false,
  }) {
    return TransferManifest(
      id: newId(random),
      source: source,
      destination: destination,
      destinationDir: destinationDir,
      isMove: isMove,
      items: items,
      createdAt: now,
      trackChanges: trackChanges,
      isDelete: isDelete,
      isImport: isImport,
      isArchiveCreate: isArchiveCreate,
      isArchiveExtract: isArchiveExtract,
    );
  }

  /// 128 random bits as hex. Reveals nothing about what is being transferred,
  /// so it is safe to use as a file name for the journal.
  static String newId([Random? random]) {
    final r = random ?? Random.secure();
    final b = StringBuffer();
    for (var i = 0; i < 16; i++) {
      b.write(r.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return b.toString();
  }

  static final RegExp idPattern = RegExp(r'^[0-9a-f]{32}$');

  static const int formatVersion = 1;

  /// Written for a delete or import record only, so an older version that does
  /// not know them refuses to load it (and the record ages out) instead of
  /// reading it as a copy. Copy and move records stay at [formatVersion].
  static const int kindFormatVersion = 2;

  final String id;
  final TransferEndpoint source;
  TransferEndpoint _destination;
  TransferEndpoint get destination => _destination;

  /// The person picked the destination folder again (its access was lost, or
  /// the same folder is now reachable under another address). The files already
  /// copied are checked against the new folder when the transfer resumes, so
  /// anything that is not there is copied again. Takes effect in the journal
  /// when the resumed run writes its first snapshot.
  void retargetDestination(TransferEndpoint destination) {
    _destination = destination;
  }

  /// Container-relative folder the items are placed in.
  final String destinationDir;
  final bool isMove;

  /// A delete of the items in [source], not a copy: [destination] repeats the
  /// source (there is none), [destinationDir] is only the folder it was
  /// started from (for display) and every item's destination path is its own
  /// path. Entries are removed children first.
  final bool isDelete;

  /// An import of files picked on the device into a vault: [source] stands for
  /// the picked items (not a place that can be opened again), and the entries
  /// are filled in from what the import engine reports. Such a record shows
  /// what was imported and what was not; to finish, the files are picked again.
  final bool isImport;

  /// Creating an archive from [items] of [source] into [destination]:
  /// [destinationDir] is the full path of the archive being written, not a
  /// folder. A compression stream cannot be picked up again, so this record
  /// only says what was being archived and where the partial output may be.
  final bool isArchiveCreate;

  /// Extracting an archive (one item, the archive itself) into the folder
  /// [destinationDir] of [destination]. Same limits as [isArchiveCreate]: the
  /// opened archive (and its passphrase) is not kept, so this is a note of
  /// what was interrupted.
  final bool isArchiveExtract;
  final DateTime createdAt;

  /// False for a manifest that is never journaled: change records are not
  /// queued, so they do not pile up in memory.
  final bool trackChanges;

  final List<TransferItem> _items;
  DateTime _updatedAt;
  TransferPhase _phase = TransferPhase.planned;
  TransferStopReason? _stopReason;

  DateTime get updatedAt => _updatedAt;
  TransferPhase get phase => _phase;
  TransferStopReason? get stopReason => _stopReason;
  List<TransferItem> get items => _items;
  TransferItem item(int index) => _items[index];

  /// True when either end is an encrypted vault. Only such transfers are
  /// journaled: they are the ones a lock can interrupt, and the ones whose
  /// file names are sensitive.
  bool get involvesVault => source.isVault || destination.isVault;

  // ── counters (files only unless noted) ────────────────────────────────────
  final List<int> _fileStateCounts = List<int>.filled(
    TransferEntryState.values.length,
    0,
  );
  int _unfinishedAny = 0;
  int _notStartedAny = 0; // pending or running, files and folders
  int _totalFileBytes = 0;
  int _completedFileBytes = 0;

  int get totalFiles => _fileStateCounts.fold(0, (a, b) => a + b);
  int get pendingFiles => _fileStateCounts[TransferEntryState.pending.index];
  int get runningFiles => _fileStateCounts[TransferEntryState.running.index];
  int get completedFiles =>
      _fileStateCounts[TransferEntryState.completed.index];
  int get failedFiles => _fileStateCounts[TransferEntryState.failed.index];

  /// Sum of planned file sizes.
  int get totalBytes => _totalFileBytes;

  /// Bytes of files that are fully at the destination.
  int get completedBytes => _completedFileBytes;

  /// Bytes still to copy (pending, running and failed files): what a retry
  /// needs room for.
  int get remainingBytes => _totalFileBytes - _completedFileBytes;

  /// Any file or folder that is not completed.
  bool get hasUnfinishedWork =>
      _unfinishedAny > 0 ||
      _items.any(
        (i) =>
            !i.skipped &&
            (!i._planned ||
                (i.removeSource &&
                    i.strategy == TransferStrategy.tree &&
                    !i._sourceRemoved)),
      );

  bool get isFullyCompleted => !hasUnfinishedWork;

  /// A file whose copy was cut short may still be at the destination (the
  /// transfer stopped, or its cleanup did not work). It is removed before the
  /// file is copied again; discarding the transfer leaves it where it is.
  bool get hasDirtyDestination => _items.any(
    (i) => !i.skipped && i._entries.any((e) => e._destinationDirty),
  );

  /// The folders this transfer has created at the destination, with the time
  /// each had at the source, for stamping once nothing more is written into
  /// them (files written into a folder move its own time).
  ///
  /// Read from the manifest, not from what one run did, so a run that resumes
  /// an interrupted transfer, or one restored after a restart, stamps the
  /// folders an earlier run created as well. A folder that was renamed into
  /// place kept its own time and is left out, as is one with no known time.
  List<({String path, int secs})> createdFolderTimes() {
    final out = <({String path, int secs})>[];
    for (final item in _items) {
      if (item.skipped || item.strategy != TransferStrategy.tree) continue;
      for (final e in item._entries) {
        if (!e.isDirectory ||
            e._state != TransferEntryState.completed ||
            e.modifiedSecs <= 0) {
          continue;
        }
        out.add((
          path: e.destRelPath.isEmpty
              ? item.destPath
              : '${item.destPath}/${e.destRelPath}',
          secs: e.modifiedSecs,
        ));
      }
    }
    return out;
  }

  /// Something has yet to be *attempted*: an entry not started, an item that
  /// was never planned, or a move whose originals are still in place after
  /// everything was copied. Failed entries do not count: they were tried.
  bool get hasWorkLeft =>
      _notStartedAny > 0 ||
      _items.any(
        (i) =>
            !i.skipped &&
            (!i._planned ||
                (i.strategy == TransferStrategy.tree &&
                    i.removeSource &&
                    !i._sourceRemoved &&
                    !i._sourceRemovalFailed &&
                    i.allEntriesCompleted)),
      );

  void _tally(TransferEntry e, int sign) {
    if (e.isFile) {
      _fileStateCounts[e._state.index] += sign;
      _totalFileBytes += sign * e.sizeBytes;
      if (e._state == TransferEntryState.completed) {
        _completedFileBytes += sign * e._transferredBytes;
      }
    }
    if (e._state != TransferEntryState.completed) _unfinishedAny += sign;
    if (e._state == TransferEntryState.pending ||
        e._state == TransferEntryState.running) {
      _notStartedAny += sign;
    }
  }

  // ── listeners ─────────────────────────────────────────────────────────────
  final List<void Function()> _listeners = <void Function()>[];

  void addListener(void Function() listener) => _listeners.add(listener);
  void removeListener(void Function() listener) => _listeners.remove(listener);

  void _notify() {
    if (_listeners.isEmpty) return;
    for (final l in List<void Function()>.of(_listeners)) {
      l();
    }
  }

  // ── change tracking for the journal ──────────────────────────────────────
  final Set<int> _dirtyEntries = <int>{}; // item << 32 | entry
  final Set<int> _dirtyItems = <int>{};
  final Set<int> _dirtyPlans = <int>{};
  bool _dirtyPhase = false;

  static int _key(int item, int entry) => (item << 32) | entry;

  /// Changes since the last call, as compact records for the journal. Clears
  /// the queue. Replaying them over the snapshot they follow rebuilds the
  /// current state.
  List<List<Object?>> takeDelta() {
    final out = <List<Object?>>[];
    for (final i in _dirtyPlans) {
      out.add([
        'p',
        i,
        [for (final e in _items[i]._entries) e._toJson()],
      ]);
    }
    for (final k in _dirtyEntries) {
      final i = k >> 32;
      final j = k & 0xffffffff;
      if (_dirtyPlans.contains(i)) continue; // covered by the plan record
      final e = _items[i]._entries[j];
      out.add([
        'e',
        i,
        j,
        e._state.index,
        e._transferredBytes,
        e._failure?.index ?? -1,
        e._attempts,
        e._destinationDirty ? 1 : 0,
      ]);
    }
    for (final i in _dirtyItems) {
      final it = _items[i];
      out.add([
        'i',
        i,
        it._sourceRemoved ? 1 : 0,
        it._sourceRemovalFailed ? 1 : 0,
      ]);
    }
    if (_dirtyPhase) {
      out.add([
        's',
        _phase.index,
        _stopReason?.index ?? -1,
        _updatedAt.millisecondsSinceEpoch,
      ]);
    }
    clearDelta();
    return out;
  }

  bool get hasPendingDelta =>
      _dirtyEntries.isNotEmpty ||
      _dirtyItems.isNotEmpty ||
      _dirtyPlans.isNotEmpty ||
      _dirtyPhase;

  void clearDelta() {
    _dirtyEntries.clear();
    _dirtyItems.clear();
    _dirtyPlans.clear();
    _dirtyPhase = false;
  }

  void _markEntry(int item, int entry) {
    if (trackChanges) _dirtyEntries.add(_key(item, entry));
  }

  void _markItem(int item) {
    if (trackChanges) _dirtyItems.add(item);
  }

  // ── planning ─────────────────────────────────────────────────────────────

  /// Records the full list of entries for [item] (the tree walk's result).
  void setPlan(TransferItem item, List<TransferEntry> entries) {
    for (final e in item._entries) {
      _tally(e, -1);
    }
    item._entries = List<TransferEntry>.of(entries);
    item._planned = true;
    for (var i = 0; i < item._entries.length; i++) {
      item._entries[i]._index = i;
      _tally(item._entries[i], 1);
    }
    if (trackChanges) _dirtyPlans.add(item.index);
    _notify();
  }

  // ── entry transitions ────────────────────────────────────────────────────

  void _mutate(TransferItem item, TransferEntry e, void Function() change) {
    _tally(e, -1);
    change();
    _tally(e, 1);
    _markEntry(item.index, e._index);
    _notify();
  }

  /// A copy of [e] is starting.
  void beginEntry(TransferItem item, TransferEntry e) {
    _mutate(item, e, () {
      e._state = TransferEntryState.running;
      e._attempts++;
      e._transferredBytes = 0;
      e._failure = null;
      e._failureDetail = null;
    });
  }

  /// [e] is at the destination, with [bytes] written.
  void completeEntry(TransferItem item, TransferEntry e, {int? bytes}) {
    _mutate(item, e, () {
      e._state = TransferEntryState.completed;
      e._transferredBytes = e.isFile ? (bytes ?? e.sizeBytes) : 0;
      e._failure = null;
      e._failureDetail = null;
      e._destinationDirty = false;
    });
  }

  void failEntry(
    TransferItem item,
    TransferEntry e,
    TransferFailureReason reason, {
    String? detail,
    bool destinationDirty = false,
  }) {
    _mutate(item, e, () {
      e._state = TransferEntryState.failed;
      e._transferredBytes = 0;
      e._failure = reason;
      e._failureDetail = detail;
      e._destinationDirty = destinationDirty;
    });
  }

  /// Back to "not started" (a copy was aborted, a retry is coming).
  void resetEntry(
    TransferItem item,
    TransferEntry e, {
    bool destinationDirty = false,
  }) {
    _mutate(item, e, () {
      e._state = TransferEntryState.pending;
      e._transferredBytes = 0;
      e._failure = null;
      e._failureDetail = null;
      e._destinationDirty = destinationDirty;
    });
  }

  /// [e] is retried after its original changed: take the original as it is
  /// now. The journal's per-entry record does not carry size and time, so the
  /// item's whole plan is queued to be written again.
  void refreshSource(
    TransferItem item,
    TransferEntry e, {
    required int sizeBytes,
    required int modifiedSecs,
  }) {
    _mutate(item, e, () {
      e._sizeBytes = sizeBytes;
      e._modifiedSecs = modifiedSecs;
    });
    if (trackChanges) _dirtyPlans.add(item.index);
  }

  /// A cleanup removed (or confirmed absent) the destination of [e].
  void clearDirty(TransferItem item, TransferEntry e) {
    if (!e._destinationDirty) return;
    _mutate(item, e, () => e._destinationDirty = false);
  }

  void markSourceRemoved(TransferItem item) {
    if (item._sourceRemoved && !item._sourceRemovalFailed) return;
    item._sourceRemoved = true;
    item._sourceRemovalFailed = false;
    _markItem(item.index);
    _notify();
  }

  void markSourceRemovalFailed(TransferItem item) {
    if (item._sourceRemovalFailed && !item._sourceRemoved) return;
    item._sourceRemoved = false;
    item._sourceRemovalFailed = true;
    _markItem(item.index);
    _notify();
  }

  // ── phase ────────────────────────────────────────────────────────────────

  void setPhase(
    TransferPhase phase, {
    TransferStopReason? stopReason,
    DateTime? now,
  }) {
    _phase = phase;
    _stopReason = phase == TransferPhase.stopped ? stopReason : null;
    _updatedAt = now ?? DateTime.now();
    if (trackChanges) _dirtyPhase = true;
    _notify();
  }

  // ── retry / recovery ─────────────────────────────────────────────────────

  /// Prepares an incomplete manifest for another run, starting every
  /// unfinished file from the beginning. Completed entries are left alone.
  ///
  ///  * `running` entries (the app died or a vault vanished mid-copy) become
  ///    pending and are flagged dirty: a partial file may be at the destination.
  ///  * `failed` entries become pending; the failure is cleared by the retry.
  ///  * Directories are always re-run: creating one is idempotent and cheap,
  ///    and it may have been deleted since.
  ///  * A move whose original could not be removed gets another go.
  ///
  /// Returns the number of entries (files and folders) still to do.
  int prepareForRetry({DateTime? now}) {
    var todo = 0;
    for (final item in _items) {
      if (item.skipped) continue;
      final atomic = item.strategy == TransferStrategy.atomic;
      for (final e in item._entries) {
        final wasRunning = e._state == TransferEntryState.running;
        // A folder that could not be read is not reset to "pending": it has
        // no contents recorded, so running it would copy it empty. It stays
        // failed until a re-walk (TransferResumePreparer) can read it.
        final needsReset =
            !e.isPlanningFailure &&
            (wasRunning ||
                e._state == TransferEntryState.failed ||
                // Folders are re-run (creating one is idempotent), except where
                // the work is over: a rename has no source left to redo, and a
                // move whose original is already gone is finished.
                // A delete never redoes a folder it already removed: one that
                // is there again is something the person made since.
                (!atomic &&
                    !isDelete &&
                    !item._sourceRemoved &&
                    e.isDirectory &&
                    e._state == TransferEntryState.completed));
        if (needsReset) {
          resetEntry(
            item,
            e,
            // Nothing is written by a delete, so nothing is left half-done.
            destinationDirty:
                !isDelete && e.isFile && (wasRunning || e._destinationDirty),
          );
        }
        if (e._state != TransferEntryState.completed) todo++;
      }
      if (item._sourceRemovalFailed) {
        item._sourceRemovalFailed = false;
        _markItem(item.index);
      }
    }
    setPhase(TransferPhase.planned, now: now);
    return todo;
  }

  /// A manifest loaded after the app was killed: whatever was running is not.
  /// Entries that were mid-copy go back to pending and are flagged dirty (a
  /// partial file may be at the destination); a transfer that was planned or
  /// running is now stopped, so it shows up as resumable.
  void recoverAfterProcessEnd({DateTime? now}) {
    for (final item in _items) {
      for (final e in item._entries) {
        if (e._state == TransferEntryState.running) {
          resetEntry(item, e, destinationDirty: !isDelete && e.isFile);
        }
      }
    }
    if (_phase == TransferPhase.running || _phase == TransferPhase.planned) {
      setPhase(
        TransferPhase.stopped,
        stopReason: TransferStopReason.processEnded,
        now: now,
      );
    }
  }

  // ── serialisation ────────────────────────────────────────────────────────

  Map<String, Object?> toSnapshotJson() => {
    'v': (isDelete || isImport || isArchiveCreate || isArchiveExtract)
        ? kindFormatVersion
        : formatVersion,
    if (isDelete) 'kd': 1,
    if (isImport) 'kd': 2,
    if (isArchiveCreate) 'kd': 3,
    if (isArchiveExtract) 'kd': 4,
    'id': id,
    'cr': createdAt.millisecondsSinceEpoch,
    'up': _updatedAt.millisecondsSinceEpoch,
    'mv': isMove,
    'ph': _phase.index,
    'sr': _stopReason?.index ?? -1,
    'src': source.toJson(),
    'dst': destination.toJson(),
    'dd': destinationDir,
    'items': [for (final i in _items) i._toJson()],
  };

  /// Throws [FormatException] for anything that is not a valid snapshot.
  factory TransferManifest.fromSnapshotJson(
    Object? json, {
    bool trackChanges = true,
  }) {
    final m = _asMap(json);
    final version = _asInt(m['v']);
    if (version != formatVersion && version != kindFormatVersion) {
      throw const FormatException('unsupported journal version');
    }
    // An absent or unknown kind is a copy, so records written before deletes
    // existed load as they always did.
    final isDelete = version == kindFormatVersion && m['kd'] == 1;
    final isImport = version == kindFormatVersion && m['kd'] == 2;
    final isArchiveCreate = version == kindFormatVersion && m['kd'] == 3;
    final isArchiveExtract = version == kindFormatVersion && m['kd'] == 4;
    final id = _asString(m['id']);
    if (!idPattern.hasMatch(id)) throw const FormatException('bad id');
    final items = [
      for (final i in _asList(m['items'])) TransferItem._fromJson(i),
    ];
    for (var i = 0; i < items.length; i++) {
      if (items[i].index != i) throw const FormatException('item order');
    }
    final manifest = TransferManifest(
      id: id,
      source: TransferEndpoint.fromJson(m['src']),
      destination: TransferEndpoint.fromJson(m['dst']),
      destinationDir: _asString(m['dd']),
      isMove: m['mv'] == true,
      items: items,
      createdAt: DateTime.fromMillisecondsSinceEpoch(_asInt(m['cr'])),
      trackChanges: trackChanges,
      isDelete: isDelete,
      isImport: isImport,
      isArchiveCreate: isArchiveCreate,
      isArchiveExtract: isArchiveExtract,
    );
    manifest._updatedAt = DateTime.fromMillisecondsSinceEpoch(_asInt(m['up']));
    manifest._phase = _enumAt(TransferPhase.values, m['ph']);
    final sr = _asInt(m['sr']);
    manifest._stopReason = sr < 0
        ? null
        : _enumAt(TransferStopReason.values, sr);
    return manifest;
  }

  /// Applies one journal record on top of a loaded snapshot. Throws
  /// [FormatException] if it does not fit (the caller then ignores the rest of
  /// the journal rather than trusting a corrupt tail).
  void applyRecord(Object? record) {
    final r = _asList(record);
    if (r.isEmpty) throw const FormatException('empty record');
    switch (r[0]) {
      case 'p':
        final item = _itemAt(_asInt(r[1]));
        setPlan(item, [
          for (final e in _asList(r[2])) TransferEntry._fromJson(e),
        ]);
      case 'e':
        final item = _itemAt(_asInt(r[1]));
        final j = _asInt(r[2]);
        if (j < 0 || j >= item._entries.length) {
          throw const FormatException('entry index');
        }
        final e = item._entries[j];
        _tally(e, -1);
        e._state = _enumAt(TransferEntryState.values, r[3]);
        e._transferredBytes = _asInt(r[4]);
        final f = _asInt(r[5]);
        e._failure = f < 0 ? null : _enumAt(TransferFailureReason.values, f);
        e._attempts = _asInt(r[6]);
        e._destinationDirty = _asInt(r[7]) != 0;
        _tally(e, 1);
      case 'i':
        final item = _itemAt(_asInt(r[1]));
        item._sourceRemoved = _asInt(r[2]) != 0;
        item._sourceRemovalFailed = _asInt(r[3]) != 0;
      case 's':
        _phase = _enumAt(TransferPhase.values, r[1]);
        final s = _asInt(r[2]);
        _stopReason = s < 0 ? null : _enumAt(TransferStopReason.values, s);
        _updatedAt = DateTime.fromMillisecondsSinceEpoch(_asInt(r[3]));
      default:
        throw const FormatException('unknown record');
    }
  }

  TransferItem _itemAt(int i) {
    if (i < 0 || i >= _items.length) throw const FormatException('item index');
    return _items[i];
  }
}

// ── strict JSON accessors: a damaged journal must fail loudly, not crash ────

Map<String, Object?> _asMap(Object? v) {
  if (v is Map) return v.cast<String, Object?>();
  throw const FormatException('expected object');
}

List<Object?> _asList(Object? v) {
  if (v is List) return v.cast<Object?>();
  throw const FormatException('expected list');
}

String _asString(Object? v) {
  if (v is String) return v;
  throw const FormatException('expected string');
}

int _asInt(Object? v) {
  if (v is int) return v;
  throw const FormatException('expected int');
}

T _enumAt<T extends Enum>(List<T> values, Object? v) {
  final i = _asInt(v);
  if (i < 0 || i >= values.length) throw const FormatException('enum index');
  return values[i];
}
