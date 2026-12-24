import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/qr_code_painter.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/otpauth_uri_list_codec.dart';
import 'package:vaultexplorer/data/services/secure_screen_policy.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

/// Shows [item]'s OTP secret as a standard `otpauth://` QR code, for setting up
/// another authenticator. The code is the secret itself, so it is asked for
/// first, kept out of screenshots and never saved.
Future<void> showOtpQr(
  BuildContext context,
  WidgetRef ref,
  VaultItem item, {
  required bool Function(WidgetRef ref) isLocked,
}) async {
  final l10n = context.l10n;
  final confirmed = await showAppConfirmDialog(
    context,
    title: l10n.qrBackupButton,
    message: l10n.otpQrWarning,
    confirmLabel: l10n.otpQrShow,
    cancelLabel: l10n.cancel,
  );
  if (!confirmed || !context.mounted) return;

  final uri = await const OtpAuthUriListCodec().encode([ExchangeRecord.fromVaultItem(item)]);
  final code = uri.isEmpty ? null : QrCode.encode(uri);
  if (!context.mounted) return;
  if (code == null) {
    showAppSnackBar(context, message: l10n.otpQrFailed, tone: AppBannerTone.error);
    return;
  }

  await ref
      .read(secureScreenPolicyProvider)
      .whileShowingSecret(
        () async {
          if (!context.mounted) return;
          await showDialog<void>(
            context: context,
            builder: (_) => _OtpQrDialog(title: item.title, code: code, isLocked: isLocked),
          );
        },
        preference: ref.read(appSettingsControllerProvider).settings.blockScreenshots,
      );
}

class _OtpQrDialog extends ConsumerWidget {
  const _OtpQrDialog({required this.title, required this.code, required this.isLocked});

  final String title;
  final QrCode code;
  final bool Function(WidgetRef ref) isLocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The vault locking must take the secret off the screen.
    if (isLocked(ref)) return const SizedBox.shrink();
    return AlertDialog(
      insetPadding: const EdgeInsets.all(12),
      scrollable: true,
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      content: SizedBox(
        width: 320,
        child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: QrCodePainter(code))),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close)),
      ],
    );
  }
}
