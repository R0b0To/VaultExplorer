import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/filesystem/picked_folder_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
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
