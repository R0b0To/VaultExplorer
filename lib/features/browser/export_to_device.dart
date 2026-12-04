// Export from a vault to a folder on the device, as a recoverable transfer.
//
// The folder is picked here (before anything is copied) and the files go
// through the same manifest-backed copy as any other vault-to-device copy, so
// an export has per-file states, size checks, cleanup of partial files and a
// resume after a lock or a restart. On desktop the host still picks the folder
// and writes the files itself.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/picked_folder_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/desktop_thumbnail_slots.dart'
    show isDesktopPlatform;
import 'package:vaultexplorer/data/models/clipboard_item.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';

/// Opens the system folder picker (with the auto-lock held off while it is
/// open) and returns the picked folder as a container, or null when nothing
/// usable was picked.
Future<MountedContainer?> pickFolderContainer(WidgetRef ref) async {
  try {
    final picked = await ref
        .read(sessionLockControllerProvider)
        .withLockSuppression(
          () => ref.read(vaultLifecycleApiProvider).pickExtractFolder(),
        );
    if (picked == null) return null;
    return containerForPickedFolder(
      path: picked.path,
      treeUri: picked.treeUri,
      displayName: picked.displayName,
    );
  } catch (_) {
    // A pick the app refuses (its own storage provider) or one that cannot
    // be described: nothing is exported.
    return null;
  }
}

/// How many files an export has put on the device. A recoverable export is a
/// copy, whose own count is items (a folder is one); the manifest counts files.
int exportedFileCount(FileOperation op) =>
    op.manifest?.completedFiles ?? op.doneCount;

/// Asks for a destination folder, then exports [items] of [source] to it.
/// Returns the operation, or null when no folder was picked. [onPicked] runs
/// once a folder is chosen and before the export starts (for example to leave
/// selection mode); it is not called when the pick is cancelled.
Future<FileOperation?> startExportToDevice({
  required WidgetRef ref,
  required AppLocalizations l10n,
  required MountedContainer source,
  required List<ClipboardItem> items,
  void Function()? onPicked,
}) async {
  final service = ref.read(fileOperationServiceProvider);
  if (isDesktopPlatform) {
    onPicked?.call();
    return service.enqueueExport(
      source: source,
      items: items,
      performExport: (opId) => ref
          .read(vaultFileIoApiProvider)
          .exportSelectedToFolder(source, [
            for (final i in items) <String, dynamic>{'path': i.path, 'isDir': i.isDir},
          ], opId: opId),
      l10n: l10n,
    );
  }
  final dest = await pickFolderContainer(ref);
  if (dest == null) return null;
  onPicked?.call();
  // No conflict plan: a name that is already there is kept and the export is
  // written under a new one, so an export never overwrites what is on the
  // device.
  return service.enqueue(
    isCut: false,
    source: source,
    dest: dest,
    destDirPath: '',
    items: items,
    l10n: l10n,
  );
}
