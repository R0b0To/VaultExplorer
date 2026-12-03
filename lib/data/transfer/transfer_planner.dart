// Walks the selected items once and records every file and folder in the
// manifest, before the first byte is copied.
//
// This replaces the old "measure the tree for the space check, then walk it
// again while copying" pair: one walk now yields the total size AND the full
// list that makes the transfer inspectable and resumable.

import 'transfer_backend.dart';
import 'transfer_manifest.dart';

class TransferPlanner {
  TransferPlanner({required this.reader, required this.names, this.shouldStop});

  final TransferSourceReader reader;
  final TransferNamePolicy names;

  /// Polled between folders; when it returns true planning is abandoned with
  /// [TransferAbortedException] (the person cancelled during a long walk).
  final bool Function()? shouldStop;

  /// Records the entries of [item] in [manifest].
  ///
  /// Entries come out in the order they must be copied: a folder always
  /// precedes what it contains, and a sub-folder's contents come before the
  /// next sibling (the same order the recursive copy always used).
  ///
  /// [knownSize] / [modifiedSecs] describe the item itself and are used for a
  /// file item, or the folder's own timestamp for a folder item.
  Future<void> planItem(
    TransferManifest manifest,
    TransferItem item, {
    int knownSize = 0,
    int modifiedSecs = 0,
  }) async {
    final out = <TransferEntry>[];
    if (!item.isDirectory) {
      out.add(
        TransferEntry(
          relPath: '',
          kind: TransferEntryKind.file,
          sizeBytes: knownSize < 0 ? 0 : knownSize,
          modifiedSecs: modifiedSecs,
        ),
      );
    } else {
      await _walkFolder(
        item: item,
        srcRel: '',
        destRel: '',
        modifiedSecs: modifiedSecs,
        out: out,
      );
    }
    manifest.setPlan(item, out);
  }

  /// Walks again every folder of [item] that could not be listed when the
  /// item was planned (or whose source was missing then), and swaps its failed
  /// placeholder for what is in it now. Everything else in the plan, completed
  /// files included, is left exactly as it is.
  ///
  /// Without this a retry would "complete" such a folder as an empty one and
  /// silently never copy what is inside it. A folder that is still unreadable
  /// comes back as a failed placeholder again. Returns how many were walked.
  Future<int> replanFailedFolders(
    TransferManifest manifest,
    TransferItem item,
  ) async {
    if (item.skipped || !item.isPlanned) return 0;
    final entries = item.entries;
    if (!entries.any((e) => e.isPlanningFailure)) return 0;
    final replaced = <TransferEntry>[];
    var walked = 0;
    for (final e in entries) {
      if (!e.isPlanningFailure) {
        replaced.add(e);
        continue;
      }
      walked++;
      await _walkFolder(
        item: item,
        srcRel: e.relPath,
        destRel: e.destRelPath,
        modifiedSecs: e.modifiedSecs,
        out: replaced,
      );
    }
    manifest.setPlan(item, replaced);
    return walked;
  }

  /// Adds the folder at [srcRel] and, recursively, everything in it.
  Future<void> _walkFolder({
    required TransferItem item,
    required String srcRel,
    required String destRel,
    required int modifiedSecs,
    required List<TransferEntry> out,
  }) async {
    if (shouldStop?.call() ?? false) throw const TransferAbortedException();

    final children = await reader.listSource(
      TransferPaths.join(item.sourcePath, srcRel),
    );
    if (children == null) {
      out.add(
        TransferEntry.unreadableFolder(
          relPath: srcRel,
          destRelPath: destRel,
          modifiedSecs: modifiedSecs,
        ),
      );
      return;
    }
    out.add(
      TransferEntry(
        relPath: srcRel,
        destRelPath: destRel,
        kind: TransferEntryKind.directory,
        modifiedSecs: modifiedSecs,
      ),
    );

    // Siblings that differ only by case would land on ONE entry of a
    // case-insensitive destination, and copying deletes the destination
    // first, so the later sibling would silently replace the earlier one. The
    // later one gets a unique name ("notes (1)") instead.
    final caseSensitive = names.destinationCaseSensitive;
    final claimed = <String>{};
    Set<String>? taken; // built lazily, only if a collision happens

    for (final child in children) {
      var destName = child.name;
      if (!caseSensitive && !claimed.add(child.name.toLowerCase())) {
        taken ??= await names.takenNames(
          TransferPaths.join(item.destPath, destRel),
          [for (final c in children) c.name],
        );
        destName = names.uniqueName(child.name, taken);
        taken.add(destName.toLowerCase());
        claimed.add(destName.toLowerCase());
      }
      final childSrc = TransferPaths.child(srcRel, child.name);
      final childDest = TransferPaths.child(destRel, destName);
      if (child.isDirectory) {
        await _walkFolder(
          item: item,
          srcRel: childSrc,
          destRel: childDest,
          modifiedSecs: child.modifiedSecs,
          out: out,
        );
      } else {
        out.add(
          TransferEntry(
            relPath: childSrc,
            destRelPath: childDest,
            kind: TransferEntryKind.file,
            sizeBytes: child.sizeBytes < 0 ? 0 : child.sizeBytes,
            modifiedSecs: child.modifiedSecs,
          ),
        );
      }
    }
  }
}
