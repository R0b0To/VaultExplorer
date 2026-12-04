import 'dart:io';

import 'package:vaultexplorer/data/models/container_format.dart';

/// The path a `file://` app-storage vault URI points at, or null if [uri] is
/// not a local file URI. App storage is the app's own sandbox, so plain
/// `dart:io` can read it; no channel call is needed.
String? appStoragePathOf(String uri) {
  if (!uri.startsWith('file://')) return null;
  try {
    return Uri.parse(uri).toFilePath();
  } on UnsupportedError {
    return null;
  } on FormatException {
    return null;
  }
}

/// Which folder-vault format [dir] holds, judged by the file each format keeps
/// at its root, or null when it is none of them (a leftover, a half-copied
/// vault, anything that is not a vault). Returns the wire string the unlock
/// flow expects ([ContainerFormat.wire]).
///
/// Cryptomator counts with either of its two key files: vaults from before
/// format 7 only have `masterkey.cryptomator`.
Future<String?> sniffFolderVaultFormat(Directory dir) async {
  Future<bool> has(String name) =>
      File('${dir.path}${Platform.pathSeparator}$name').exists();
  if (await has('gocryptfs.conf')) return ContainerFormat.gocryptfs.wire;
  if (await has('cryfs.config')) return ContainerFormat.cryfs.wire;
  if (await has('vault.cryptomator') || await has('masterkey.cryptomator')) {
    return ContainerFormat.cryptomator.wire;
  }
  return null;
}
