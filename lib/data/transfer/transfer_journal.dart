// Persists transfer manifests in app-private storage so an interrupted
// transfer can be inspected and resumed after a vault lock or an app restart.
//
// PRIVACY (this is the part to review):
//   * What is stored: endpoints (container URI + display name), relative file
//     paths, sizes, timestamps and per-file states. NEVER file contents, keys,
//     passwords, or free-text error details (those may embed a path).
//   * Every byte that reaches disk is sealed by the injected
//     [TransferJournalCipher] (AES-GCM under the app's Keystore-backed key in
//     the app). If sealing is unavailable (returns null) nothing is written:
//     there is no plaintext fallback.
//   * The file name is the random manifest id, which says nothing about the
//     transfer.
//
// FORMAT: a file is a sequence of frames, `[uint32 length][sealed payload]`.
// The first frame is a full snapshot; later frames are small deltas appended
// as files complete (so a 50,000-file folder costs bytes per file, not a
// rewrite of the whole manifest). A crash can only damage the tail frame; load
// ignores it and the transfer resumes from the last intact state. The file is
// compacted atomically (write a temp file, then rename over) at checkpoints.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'transfer_manifest.dart';

/// Seals and opens journal frames. Implemented in the app on top of the
/// platform AES-GCM; tests use a simple reversible stand-in.
abstract interface class TransferJournalCipher {
  /// Encrypts and authenticates [plain]. Null when sealing is unavailable.
  Future<Uint8List?> seal(Uint8List plain);

  /// Reverses [seal]. Null when [sealed] is not valid (wrong key, tampered,
  /// truncated).
  Future<Uint8List?> open(Uint8List sealed);
}

class TransferJournalStore {
  TransferJournalStore({
    required this.directory,
    required this.cipher,
    this.log,
  });

  /// App-private folder holding the journals.
  final Directory directory;
  final TransferJournalCipher cipher;
  final void Function(String message)? log;

  static const String fileExtension = '.vejournal';
  static const int _maxFrameBytes = 256 * 1024 * 1024;

  File _file(String id) {
    if (!TransferManifest.idPattern.hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'not a manifest id');
    }
    return File('${directory.path}${Platform.pathSeparator}$id$fileExtension');
  }

  /// Atomically replaces the journal of [id] with a single snapshot frame.
  Future<bool> writeSnapshot(String id, Map<String, Object?> snapshot) async {
    try {
      final frame = await _frameOf({'t': 'snapshot', 'm': snapshot});
      if (frame == null) return false;
      await directory.create(recursive: true);
      final file = _file(id);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsBytes(frame, flush: true);
      await tmp.rename(file.path);
      return true;
    } catch (e) {
      log?.call('journal snapshot failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Appends one delta frame. False when it could not be written (the caller
  /// falls back to a snapshot).
  Future<bool> appendRecords(String id, List<List<Object?>> records) async {
    if (records.isEmpty) return true;
    try {
      final file = _file(id);
      // Never create a journal that has no snapshot frame.
      if (!await file.exists()) return false;
      final frame = await _frameOf({'t': 'delta', 'r': records});
      if (frame == null) return false;
      final raf = await file.open(mode: FileMode.append);
      try {
        await raf.writeFrom(frame);
        await raf.flush();
      } finally {
        await raf.close();
      }
      return true;
    } catch (e) {
      log?.call('journal append failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Rebuilds the manifest of [id] from its journal, or null when there is no
  /// usable journal (missing, unreadable, wrong key, damaged snapshot).
  ///
  /// A damaged tail is tolerated: the intact prefix is used, and the file is
  /// rewritten cleanly so that later appends are readable again.
  Future<TransferManifest?> load(String id) async {
    try {
      final file = _file(id);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      TransferManifest? manifest;
      var offset = 0;
      var damaged = false;

      while (offset < bytes.length) {
        if (bytes.length - offset < 4) {
          damaged = true;
          break;
        }
        final len = ByteData.sublistView(
          bytes,
          offset,
          offset + 4,
        ).getUint32(0);
        if (len == 0 ||
            len > _maxFrameBytes ||
            offset + 4 + len > bytes.length) {
          damaged = true;
          break;
        }
        final sealed = Uint8List.sublistView(
          bytes,
          offset + 4,
          offset + 4 + len,
        );
        final plain = await cipher.open(sealed);
        if (plain == null) {
          damaged = true;
          break;
        }
        Object? json;
        try {
          json = jsonDecode(utf8.decode(plain));
        } on FormatException {
          damaged = true;
          break;
        }
        if (json is! Map) {
          damaged = true;
          break;
        }
        try {
          if (manifest == null) {
            if (json['t'] != 'snapshot') return null;
            manifest = TransferManifest.fromSnapshotJson(json['m']);
            if (manifest.id != id) return null;
          } else if (json['t'] == 'delta') {
            final records = json['r'];
            if (records is! List) throw const FormatException('records');
            for (final r in records) {
              manifest.applyRecord(r);
            }
          } else {
            throw const FormatException('unexpected frame');
          }
        } catch (_) {
          // Anything that does not fit (a bad record, a malformed value) ends
          // the readable part of the journal. What was read before is kept.
          if (manifest == null) return null;
          damaged = true;
          break;
        }
        offset += 4 + len;
      }

      if (manifest == null) return null;
      manifest.clearDelta();
      if (damaged) {
        log?.call('journal tail damaged; compacting');
        await writeSnapshot(id, manifest.toSnapshotJson());
      }
      return manifest;
    } catch (e) {
      log?.call('journal load failed: ${e.runtimeType}');
      return null;
    }
  }

  /// Ids of the journals on disk.
  Future<List<String>> listIds() async {
    try {
      if (!await directory.exists()) return const [];
      final ids = <String>[];
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (!name.endsWith(fileExtension)) continue;
        final id = name.substring(0, name.length - fileExtension.length);
        if (TransferManifest.idPattern.hasMatch(id)) ids.add(id);
      }
      ids.sort();
      return ids;
    } catch (_) {
      return const [];
    }
  }

  Future<void> delete(String id) async {
    try {
      final file = _file(id);
      if (await file.exists()) await file.delete();
      final tmp = File('${file.path}.tmp');
      if (await tmp.exists()) await tmp.delete();
    } catch (e) {
      log?.call('journal delete failed: ${e.runtimeType}');
    }
  }

  Future<void> deleteAll() async {
    for (final id in await listIds()) {
      await delete(id);
    }
  }

  /// Removes journals not touched for [maxAge]: stale metadata about files
  /// should not outlive its usefulness. Returns how many were removed.
  ///
  /// Also clears the half-written files a crash can leave behind: a snapshot is
  /// written next to its journal and renamed into place, so a process that died
  /// in between leaves a `.tmp` file that no journal id points at. It is sealed
  /// like the journal, but there is no reason to keep it.
  Future<int> purgeOlderThan(Duration maxAge, {DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).subtract(maxAge);
    await _removeOrphanTemps(now ?? DateTime.now());
    var removed = 0;
    for (final id in await listIds()) {
      try {
        final modified = await _file(id).lastModified();
        if (modified.isBefore(cutoff)) {
          await delete(id);
          removed++;
        }
      } catch (_) {
        // One missing or unreadable journal should not stop the remaining ids.
      }
    }
    return removed;
  }

  /// A snapshot is only ever in its `.tmp` file for the moment between writing
  /// and renaming it, so one that is a few minutes old was left by a crash.
  Future<void> _removeOrphanTemps(DateTime now) async {
    try {
      if (!await directory.exists()) return;
      final cutoff = now.subtract(const Duration(minutes: 5));
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (!name.endsWith('$fileExtension.tmp')) continue;
        try {
          if ((await entity.lastModified()).isBefore(cutoff)) {
            await entity.delete();
          }
        } catch (_) {
          // A failed cleanup leaves only an orphan temp; a later purge can
          // retry. The committed journal remains usable.
        }
      }
    } catch (_) {
      // A failed scan leaves orphan temps for a later purge to clean up.
    }
  }

  Future<Uint8List?> _frameOf(Object json) async {
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(json)));
    final sealed = await cipher.seal(plain);
    if (sealed == null || sealed.isEmpty) return null;
    final frame = Uint8List(4 + sealed.length);
    ByteData.sublistView(frame, 0, 4).setUint32(0, sealed.length);
    frame.setRange(4, frame.length, sealed);
    return frame;
  }
}

/// Keeps one manifest's journal up to date while a transfer runs.
///
/// Changes are coalesced: many files finishing within [flushDelay] cost one
/// append. [flush] forces it (at a lock checkpoint, on cancel, at the end).
class TransferJournalWriter {
  TransferJournalWriter({
    required this.store,
    required this.manifest,
    this.flushDelay = const Duration(milliseconds: 750),
    this.compactAfterFrames = 300,
  });

  final TransferJournalStore store;
  final TransferManifest manifest;
  final Duration flushDelay;
  final int compactAfterFrames;

  Timer? _timer;
  Future<void> _tail = Future<void>.value();
  int _frames = 0;
  bool _started = false;
  bool _broken = false;
  bool _closed = false;

  /// True when journaling gave up (sealing unavailable, disk error). The
  /// transfer itself carries on; it just can no longer be resumed after a
  /// restart.
  bool get isBroken => _broken;

  /// Writes the first snapshot and starts following the manifest.
  Future<bool> start() async {
    if (_started) return !_broken;
    _started = true;
    manifest.addListener(_onChanged);
    final ok = await _enqueue(_writeSnapshot);
    if (!ok) _broken = true;
    return ok;
  }

  void _onChanged() {
    if (_broken || _closed) return;
    _timer ??= Timer(flushDelay, () {
      _timer = null;
      unawaited(flush());
    });
  }

  /// Writes any queued changes now. With [compact] the file is rewritten as a
  /// single snapshot.
  Future<void> flush({bool compact = false}) {
    _timer?.cancel();
    _timer = null;
    return _enqueue(() => _flushNow(compact));
  }

  Future<void> _flushNow(bool compact) async {
    if (_broken || !_started) return;
    if (!compact && !manifest.hasPendingDelta) return;
    if (compact || _frames >= compactAfterFrames) {
      if (!await _writeSnapshot()) _broken = true;
      return;
    }
    final records = manifest.takeDelta();
    if (await store.appendRecords(manifest.id, records)) {
      _frames++;
      return;
    }
    // The delta did not land (file vanished, disk hiccup). A snapshot covers
    // everything, including what was in that delta.
    if (!await _writeSnapshot()) _broken = true;
  }

  Future<bool> _writeSnapshot() async {
    // Serialise and clear the queue in the same synchronous step, so a change
    // made while the write is in flight stays queued for the next flush.
    final snapshot = manifest.toSnapshotJson();
    manifest.clearDelta();
    final ok = await store.writeSnapshot(manifest.id, snapshot);
    if (ok) _frames = 0;
    return ok;
  }

  /// Stops following the manifest. With [keep] the final state is written
  /// (compacted); without it the journal is deleted (the transfer is over, or
  /// the person abandoned it).
  Future<void> finish({required bool keep}) async {
    if (_closed) return;
    _closed = true;
    _timer?.cancel();
    _timer = null;
    manifest.removeListener(_onChanged);
    await _enqueue(() async {
      if (keep) {
        if (_started && !_broken) {
          if (!await _writeSnapshot()) _broken = true;
        }
      } else {
        await store.delete(manifest.id);
      }
    });
  }

  Future<T> _enqueue<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _tail = _tail.whenComplete(() async {
      try {
        completer.complete(await job());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
}
