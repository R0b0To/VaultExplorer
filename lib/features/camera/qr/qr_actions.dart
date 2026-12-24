import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/vault_items_changed_signal.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/utils/sensitive_clipboard.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/google_auth_migration_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_interchange_providers.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_sheet.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_screen.dart';

import '../camera_vault_service.dart';
import 'qr_payload.dart';
import 'qr_result_card.dart';

/// Carries out what was picked for a scanned code, from a camera opened on
/// [targetDirPath] of [container].
class QrActionRunner {
  QrActionRunner({
    required this.context,
    required this.ref,
    required this.container,
    required this.targetDirPath,
    required this.vaultService,
  });

  final BuildContext context;
  final WidgetRef ref;
  final MountedContainer container;
  final String targetDirPath;
  final CameraVaultService vaultService;

  /// True when the code has been dealt with and can leave the screen.
  Future<bool> run(QrAction action, QrPayload payload) async {
    switch (action) {
      case QrAction.open:
        return _open(payload);
      case QrAction.copy:
        final wifi = payload.kind == QrKind.wifi;
        return _copy(wifi ? payload.preview : payload.raw, qrKindTitle(context.l10n, payload.kind));
      case QrAction.copyPassword:
        return _copy(payload.password!, context.l10n.fieldPassword);
      case QrAction.saveFile:
        return _saveFile(payload);
      case QrAction.addOtp:
        return _addOtp(payload);
      case QrAction.importOtp:
        return _importOtp(payload);
      case QrAction.decrypt:
        return _decrypt(payload);
    }
  }

  void _snack(String message, AppBannerTone tone) {
    if (context.mounted) showAppSnackBar(context, message: message, tone: tone);
  }

  Future<bool> _open(QrPayload payload) async {
    final failed = context.l10n.qrOpenFailed;
    final ok = await ref.read(vaultFileIoApiProvider).launchUrl(payload.uri!.toString());
    if (!ok) _snack(failed, AppBannerTone.error);
    return ok;
  }

  Future<bool> _copy(String value, String label) async {
    final message = context.l10n.copiedSuffix(label);
    await ref.read(sensitiveClipboardProvider).copy(value);
    _snack(message, AppBannerTone.success);
    return false;
  }

  Future<bool> _saveFile(QrPayload payload) async {
    final l10n = context.l10n;
    final ext = switch (payload.kind) {
      QrKind.ageFile => '.age',
      QrKind.contact => '.vcf',
      _ => '.txt',
    };
    final name = await vaultService.nextAvailableQrName(ext);
    final ok = await ref
        .read(vaultFileIoApiProvider)
        .writeWholeFile(
          container,
          vaultService.buildVirtualPath(name),
          Uint8List.fromList(utf8.encode(payload.raw)),
        );
    _snack(ok ? l10n.qrFileSaved(name) : l10n.qrSaveFailed, ok ? AppBannerTone.success : AppBannerTone.error);
    return ok;
  }

  List<MountedContainer> get _mounted => ref.read(vaultDashboardControllerProvider).mounted;

  /// Where an authenticator secret may go: the folder the camera was opened on
  /// when that is a vault, otherwise a vault the person picks. Never Local
  /// Storage, which is not encrypted.
  Future<MountedContainer?> _pickVault() async {
    if (!container.isLocalStorage && !container.readOnly) return container;
    final vaults = _mounted.where((c) => !c.isLocalStorage && !c.readOnly).toList();
    if (vaults.isEmpty) {
      _snack(context.l10n.qrNeedsVault, AppBannerTone.error);
      return null;
    }
    // Asked even with a single vault: the item leaves the current folder.
    return showAdaptiveSheet<MountedContainer>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(sheetContext.l10n.authenticatorChooseVaultTitle)),
            for (final vault in vaults)
              ListTile(
                leading: const Icon(Icons.lock_open_rounded),
                title: Text(vault.displayName),
                onTap: () => Navigator.pop(sheetContext, vault),
              ),
          ],
        ),
      ),
    );
  }

  /// Screens opened from the camera get the system bars back while they are up.
  Future<T?> _pushOverCamera<T>(WidgetBuilder builder) async {
    final navigator = Navigator.of(context);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    try {
      return await navigator.push<T>(MaterialPageRoute<T>(builder: builder));
    } finally {
      if (context.mounted) {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
    }
  }

  Future<bool> _addOtp(QrPayload payload) async {
    final vault = await _pickVault();
    if (vault == null || !context.mounted) return false;
    // Saving in the editor already refreshes the authenticator list.
    final saved = await _pushOverCamera<String>(
      (_) => VaultItemEditScreen(
        container: vault,
        type: VaultItemType.authenticator,
        currentDirPath: vault.volId == container.volId ? targetDirPath : '',
        initialQrText: payload.raw,
      ),
    );
    return saved != null;
  }

  Future<bool> _importOtp(QrPayload payload) async {
    final vault = await _pickVault();
    if (vault == null || !context.mounted) return false;
    final l10n = context.l10n;
    final service = ref.read(passwordInterchangeServiceProvider);
    try {
      final decoded = await const GoogleAuthMigrationCodec().decode(
        Uint8List.fromList(utf8.encode(payload.raw)),
      );
      if (!context.mounted) return false;
      if (decoded.records.isEmpty) {
        _snack(l10n.invalidQrCodeError, AppBannerTone.error);
        return false;
      }
      final confirmed = await showAppConfirmDialog(
        context,
        title: l10n.qrImportAccountsTitle(decoded.records.length),
        message: l10n.qrImportAccountsMessage(vault.displayName),
        confirmLabel: l10n.verbImport,
        cancelLabel: l10n.cancel,
      );
      if (!confirmed || !context.mounted) return false;
      final outcome = await service.importIntoVault(
        container: vault,
        destFolderPath: vault.volId == container.volId ? targetDirPath : '',
        records: decoded.records,
        mirrorFolders: false,
      );
      VaultItemsChangedSignal.notify(vault);
      _snack(l10n.authenticatorGoogleAuthImportSuccess(outcome.imported), AppBannerTone.success);
      if (decoded.warnings.any((w) => w.contains('split this export')) && context.mounted) {
        // The camera is already scanning, so either answer leads back to it.
        await showAppConfirmDialog(
          context,
          title: l10n.authenticatorMultiQrTitle,
          message: l10n.authenticatorMultiQrMessage,
          confirmLabel: l10n.authenticatorScanNextQr,
          cancelLabel: l10n.close,
        );
      }
      return true;
    } catch (e) {
      _snack(l10n.authenticatorGoogleAuthImportError('$e'), AppBannerTone.error);
      return false;
    }
  }

  Future<bool> _decrypt(QrPayload payload) async {
    final mounted = ValueNotifier<List<MountedContainer>>(_mounted);
    // Made here, not in the builder: the sheet's state is keyed by this object.
    final destination = container.isLocalStorage || container.readOnly
        ? null
        : CryptoDestination.vault(
            displayName: targetDirPath.isEmpty ? container.displayName : targetDirPath.split('/').last,
            container: container,
            relativePath: targetDirPath,
          );
    try {
      await _pushOverCamera<void>(
        (_) => SkinAreaScope(
          area: SkinArea.tools,
          child: SingleFileCryptoSheet(
            mountedContainers: mounted,
            initialDestination: destination,
            initialDirection: CryptoDirection.decrypt,
            initialScannedBackup: payload.raw,
          ),
        ),
      );
    } finally {
      // Kept alive until the route's exit animation has finished with it.
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted.dispose());
    }
    return true;
  }
}
