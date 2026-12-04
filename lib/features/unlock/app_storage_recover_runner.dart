import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/api/vault_storage_api.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/vault_relocation_providers.dart';
import 'package:vaultexplorer/features/unlock/app_storage_vault_probe.dart';
import 'package:vaultexplorer/features/unlock/unlock_controller.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// One attempt at [vault] with the typed password; true when it opened.
/// [folderFormat] is the folder-vault wire format, null for a container file.
typedef AppStorageVaultAttempt =
    Future<bool> Function(AppStorageVault vault, String? folderFormat);

/// A vault the search opened, as the unlock flow reports it.
typedef RecoveredVault = ({MountedContainer container, ContainerRecord? record});

/// Walks [vaults] and runs [attempt] on each one worth trying, returning how
/// many opened.
///
/// It never stops at the first success: several vaults can share one
/// password, and a search that quietly left some behind would also tell the
/// user nothing about them. Vaults already in [skipUris] and folders that are
/// no vault at all are passed over, and one attempt that throws does not end
/// the walk.
Future<int> openAppStorageVaultsWith({
  required Iterable<AppStorageVault> vaults,
  required Set<String> skipUris,
  required AppStorageVaultAttempt attempt,
  bool Function()? isCancelled,
}) async {
  var opened = 0;
  for (final vault in vaults) {
    if (isCancelled?.call() ?? false) break;
    if (skipUris.contains(vault.uri)) continue;
    String? folderFormat;
    if (vault.isDirectory) {
      final path = appStoragePathOf(vault.uri);
      if (path == null) continue;
      folderFormat = await sniffFolderVaultFormat(Directory(path));
      if (folderFormat == null) continue;
    }
    try {
      if (await attempt(vault, folderFormat)) opened++;
    } catch (e) {
      VeLog.w('AppStorageRecover', 'An attempt threw; carrying on', e);
    }
  }
  return opened;
}

/// Tries [password] on every vault in app storage that is not already on the
/// list and returns the ones it opened, each already saved to the list and
/// mounted by the normal unlock flow. Password only: a vault that also needs
/// a PIM or keyfiles is not opened this way.
///
/// This runs with no UI of its own, on purpose. An attempt that shows
/// progress, or just takes a moment, would tell anyone holding the phone that
/// app storage holds a vault without their knowing the password. The caller
/// shows the same notice every time and a vault only appears if one opened.
Future<List<RecoveredVault>> recoverAppStorageVaults(
  ProviderContainer container, {
  required String password,
  required AppLocalizations l10n,
  bool documentProvider = false,
  List<String> mountedUris = const [],
  bool Function()? isCancelled,
}) async {
  final params = UnlockParams(
    documentProvider: documentProvider,
    mountedUris: mountedUris,
  );
  // The controller is auto-disposed, and disposing it cancels an unlock in
  // flight: hold it for the whole search.
  final keepAlive = container.listen(unlockControllerProvider(params), (_, _) {});
  final recovered = <RecoveredVault>[];
  try {
    final info = await container.read(vaultStorageApiProvider).getAppStorageInfo();
    final known = (await container.read(containerRepositoryProvider).loadAll()).keys.toSet()
      ..addAll(mountedUris);
    final controller = container.read(unlockControllerProvider(params).notifier);
    await openAppStorageVaultsWith(
      vaults: info.vaults,
      skipUris: known,
      isCancelled: isCancelled,
      attempt: (vault, folderFormat) async {
        final opened = await controller.tryAppStorageVault(
          uri: vault.uri,
          name: vault.name,
          folderFormat: folderFormat,
          password: password,
          l10n: l10n,
        );
        if (!opened) return false;
        final success = container.read(unlockControllerProvider(params)).mountedSuccess;
        if (success == null) return false;
        recovered.add(success);
        return true;
      },
    );
  } finally {
    keepAlive.close();
  }
  return recovered;
}
