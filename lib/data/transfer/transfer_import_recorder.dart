// Mirrors what the import engine reports into a transfer manifest, so an import
// has the same per-file record as a copy: what is done, what failed and what
// was never reached, live and (through the journal) after a restart.
//
// The engine does the copying; this only records. It is told
//   * the plan of each picked item (every file and folder it is going to
//     write), which becomes the item's entries, all pending;
//   * the result of each file as it is written (done, or failed with a short
//     code), which is applied as it arrives;
//   * how the run ended, which settles what is left: after a normal end an
//     entry nobody reported was left out by the engine, after a stop it was
//     simply never reached.
//
// A file the engine reports as done is only written into the vault's open
// write batch; the batch is committed when the engine returns. So results are
// applied live for the person to see, but the run is only believed once the
// engine has returned: [settle] is what finishes the record.
//
// Pure Dart (no Flutter, no channel): the service feeds it from the engine's
// events.

import 'transfer_manifest.dart';

/// One planned file or folder: its path inside the picked item ('' is the item
/// itself), whether it is a folder, and its size.
typedef ImportPlannedEntry = ({String path, bool isDir, int sizeBytes});

/// One reported result.
typedef ImportEntryResult = ({
  int itemIndex,
  String srcRel,
  bool isDir,
  bool success,
  String? errorCode,
});

/// How the import ended, from the engine's reply.
enum ImportRunOutcome {
  /// The engine returned normally.
  completed,

  /// The person cancelled.
  cancelled,

  /// A lock stopped it.
  stoppedForLock,

  /// The engine reported an error.
  failed,

  /// The engine reported that the vault is out of space.
  diskFull,
}

class TransferImportRecorder {
  TransferImportRecorder(this.manifest);

  final TransferManifest manifest;

  /// Entries being collected for an item whose plan arrives in chunks.
  final Map<int, List<TransferEntry>> _collecting = {};

  /// Planned entries by item and path, for applying results.
  final Map<int, Map<String, TransferEntry>> _byPath = {};

  /// Results that arrived before their item's plan did.
  final Map<int, List<ImportEntryResult>> _early = {};

  /// The item's plan (or a chunk of it). The last chunk installs the plan.
  void applyPlan(
    int itemIndex,
    List<ImportPlannedEntry> entries, {
    required bool last,
  }) {
    if (itemIndex < 0 || itemIndex >= manifest.items.length) return;
    final item = manifest.item(itemIndex);
    if (item.isPlanned && !_collecting.containsKey(itemIndex)) return;
    final list = _collecting.putIfAbsent(itemIndex, () => <TransferEntry>[]);
    for (final e in entries) {
      list.add(
        TransferEntry(
          relPath: e.path,
          kind: e.isDir ? TransferEntryKind.directory : TransferEntryKind.file,
          sizeBytes: e.isDir ? 0 : e.sizeBytes,
        ),
      );
    }
    if (!last) return;
    _collecting.remove(itemIndex);
    manifest.setPlan(item, list);
    _byPath[itemIndex] = {for (final e in list) e.relPath: e};
    final early = _early.remove(itemIndex);
    if (early != null) applyResults(early);
  }

  /// Results of files and folders, as they are written.
  void applyResults(List<ImportEntryResult> results) {
    for (final r in results) {
      if (r.itemIndex < 0 || r.itemIndex >= manifest.items.length) continue;
      final lookup = _byPath[r.itemIndex];
      if (lookup == null) {
        // The plan has not arrived (or never will, on an engine that does not
        // send one): hold on to it.
        _early.putIfAbsent(r.itemIndex, () => []).add(r);
        continue;
      }
      final entry = lookup[r.srcRel];
      if (entry == null) continue;
      final item = manifest.item(r.itemIndex);
      if (entry.state == TransferEntryState.completed ||
          entry.state == TransferEntryState.failed) {
        continue;
      }
      if (r.success) {
        manifest.completeEntry(item, entry);
      } else {
        manifest.failEntry(item, entry, _reasonFor(r.errorCode));
      }
    }
  }

  /// Settles what is left once the engine has returned.
  ///
  /// [succeededItems] are the indexes of picked items the engine reported as
  /// fully imported, used for an item that has no plan (an engine that sends
  /// none): such an item becomes a single entry, done or not.
  void settle(
    ImportRunOutcome outcome, {
    Set<int> succeededItems = const {},
    DateTime? now,
  }) {
    // Plans that were being received when the run ended, or never sent.
    for (final item in manifest.items) {
      if (item.skipped) continue;
      if (_collecting.containsKey(item.index)) {
        // Keep what arrived: the rest is unknown, and shows as not reached.
        final list = _collecting.remove(item.index)!;
        manifest.setPlan(item, list);
        _byPath[item.index] = {for (final e in list) e.relPath: e};
        applyResults(_early.remove(item.index) ?? const []);
        continue;
      }
      if (!item.isPlanned) {
        final root = TransferEntry(
          relPath: '',
          kind: item.isDirectory
              ? TransferEntryKind.directory
              : TransferEntryKind.file,
        );
        manifest.setPlan(item, [root]);
        if (succeededItems.contains(item.index)) {
          manifest.completeEntry(item, root);
        }
        _byPath[item.index] = {'': root};
        applyResults(_early.remove(item.index) ?? const []);
      }
    }

    if (outcome == ImportRunOutcome.completed) {
      for (final item in manifest.items) {
        if (item.skipped) continue;
        final entries = item.entries;
        final reached = entries.any(
          (e) =>
              e.state == TransferEntryState.completed ||
              e.state == TransferEntryState.failed,
        );
        if (!reached && entries.any((e) => e.relPath.isEmpty)) {
          // The engine returned without touching the item: the person chose
          // to skip it, or its own name cannot be used. Nothing is left to do
          // for it (the engine has already said why, as it always did).
          manifest.setPlan(item, const []);
          continue;
        }
        for (final e in entries) {
          if (e.state == TransferEntryState.pending) {
            // Inside an item that was imported, so the engine left this one
            // out: its name cannot be used in the vault.
            manifest.failEntry(item, e, TransferFailureReason.invalidName);
          }
        }
      }
      manifest.setPhase(TransferPhase.finished, now: now);
      return;
    }

    final TransferStopReason reason = switch (outcome) {
      ImportRunOutcome.cancelled => TransferStopReason.cancelled,
      ImportRunOutcome.stoppedForLock => TransferStopReason.lock,
      ImportRunOutcome.diskFull => TransferStopReason.diskFull,
      _ => TransferStopReason.destinationFailing,
    };
    manifest.setPhase(TransferPhase.stopped, stopReason: reason, now: now);
  }

  static TransferFailureReason _reasonFor(String? code) => switch (code) {
    'write' => TransferFailureReason.destinationWriteFailed,
    'space' => TransferFailureReason.diskFull,
    'name' => TransferFailureReason.invalidName,
    'rootfull' => TransferFailureReason.rootFolderFull,
    _ => TransferFailureReason.copyFailed,
  };
}
