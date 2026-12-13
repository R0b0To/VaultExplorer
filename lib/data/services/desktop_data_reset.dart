import 'dart:io';

import 'package:path/path.dart' as p;

/// Settings files that older desktop builds left in the Documents folder. Some are imported again when there are no
/// saved settings, so a reset has to remove them too. The Windows uninstaller (packaging/windows/installer.iss)
/// removes the same list.
const List<String> legacyDocumentFiles = [
  'app_settings.json',
  'file_manager_toolbar.json',
  'text_editor_appearance.json',
  'containers_v2.json',
  'external_storages.json',
];

/// What stands for the secret store in the list returned by [eraseDesktopData].
const String secretStoreLabel = 'OS keyring';

/// Erases what the desktop app keeps in the user profile. Returns what could not be removed; empty means all of it.
///
/// Links are removed but never followed, and a folder called `mnt` (where vaults are mounted) is left alone, so
/// nothing inside a vault can be reached from here.
Future<List<String>> eraseDesktopData({
  required Directory records,
  required Directory support,
  required Future<bool> Function() clearSecrets,
  Directory? staging,
  Directory? documents,
}) async {
  final failed = <String>[];

  // The key that opens the vault list is in the secret store. The list goes first, and if it cannot be removed
  // nothing else is: a list left without its key can be neither read nor replaced.
  await _delete(records.path, failed);
  if (failed.isNotEmpty) return failed;

  if (!await clearSecrets()) failed.add(secretStoreLabel);

  try {
    if (await support.exists()) {
      await for (final entry in support.list(followLinks: false)) {
        if (p.basename(entry.path) == 'mnt') continue;
        await _delete(entry.path, failed);
      }
    }
  } on FileSystemException {
    failed.add(support.path);
  }

  if (staging != null) await _delete(staging.path, failed);
  if (documents != null) {
    for (final name in legacyDocumentFiles) {
      await _delete(p.join(documents.path, name), failed);
    }
  }
  return failed;
}

Future<void> _delete(String path, List<String> failed) async {
  try {
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type == FileSystemEntityType.notFound) return;
    if (type == FileSystemEntityType.link) {
      await Link(path).delete();
    } else if (type == FileSystemEntityType.directory) {
      await Directory(path).delete(recursive: true);
    } else {
      await File(path).delete();
    }
  } on FileSystemException {
    failed.add(path);
  }
}
