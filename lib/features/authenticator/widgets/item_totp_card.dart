import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/sensitive_clipboard.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/authenticator/widgets/totp_code_tile.dart';

/// The live code on an item's own detail page: the [TotpCodeTile] the
/// Authenticator list uses, with copying and HOTP advancing wired up.
class ItemTotpCard extends ConsumerWidget {
  static const _kLogTag = 'ItemTotpCard';

  final MountedContainer container;
  final String filePath;
  final VaultItem item;
  final bool showNumbers;

  /// Called after the item was rewritten (an HOTP counter moved on).
  final Future<void> Function() onItemChanged;

  const ItemTotpCard({
    super.key,
    required this.container,
    required this.filePath,
    required this.item,
    required this.showNumbers,
    required this.onItemChanged,
  });

  VaultItemEntry get _entry => VaultItemEntry(
    container: container,
    relativePath: filePath,
    item: item,
  );

  Future<void> _copy(
    BuildContext context,
    WidgetRef ref, {
    bool next = false,
  }) async {
    final label = next
        ? context.l10n.authenticatorNextCodeLabel
        : context.l10n.authenticatorCodeLabel;
    final config = TotpConfig.fromFields(item.fields);
    final crypto = ref.read(vaultCryptoApiProvider);
    final String code;
    try {
      code = next
          ? await TotpEngine.generateNextCode(config, crypto: crypto)
          : await TotpEngine.generateCode(config, crypto: crypto);
    } on TotpCodeException {
      return; // The tile already shows the error.
    } on PlatformException catch (e) {
      VeLog.e(_kLogTag, 'HMAC failed while copying a code', e);
      return;
    }
    if (!context.mounted) return;
    await ref.read(sensitiveClipboardProvider).copy(code);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      message: context.l10n.labelCopiedToClipboard(label),
      tone: AppBannerTone.success,
    );
  }

  Future<void> _advanceHotp(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(vaultItemsServiceProvider)
        .advanceHotpCounter(container, filePath, item);
    if (!context.mounted) return;
    if (ok) {
      await onItemChanged();
      return;
    }
    showAppSnackBar(
      context,
      message: container.readOnly
          ? context.l10n.authenticatorHotpReadOnlyError
          : context.l10n.authenticatorHotpSaveError,
      tone: AppBannerTone.error,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TotpCodeTile(
        entry: _entry,
        showNumbers: showNumbers,
        onCopy: () => _copy(context, ref),
        onCopyNext: () => _copy(context, ref, next: true),
        onAdvance: () => _advanceHotp(context, ref),
      ),
    );
  }
}
