// A container for a folder the person picked on the device (for example the
// destination of an export), built the same way a storage location is.

import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

/// The volume id of a folder the person picked. Negative (plain device
/// storage) and clear of the ranges used by storage locations (-100, -101,
/// ...) and by sync targets (from -1000000). Only has to be stable while the
/// app runs: a resumed operation is matched by uri, not by id.
int pickedFolderVolId(String root) => -4000000 - (root.hashCode & 0xFFFFF);

/// A container for a folder the person picked, addressed the way a storage
/// location is: its document tree when there is one (always usable under the
/// grant), else the raw path. Null when neither was given.
MountedContainer? containerForPickedFolder({
  String? path,
  String? treeUri,
  required String displayName,
}) {
  final root = (treeUri != null && treeUri.isNotEmpty) ? treeUri : path;
  if (root == null || root.isEmpty) return null;
  return buildExternalStorageContainer(
    rootPath: root,
    displayName: displayName,
    volId: pickedFolderVolId(root),
  );
}
