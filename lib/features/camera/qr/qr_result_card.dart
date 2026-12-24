import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

import 'qr_payload.dart';

enum QrAction { open, copy, copyPassword, saveFile, addOtp, importOtp, decrypt }

/// What can be done with [payload], the main action first.
List<QrAction> qrActionsFor(QrPayload payload) => switch (payload.kind) {
  QrKind.otp => const [QrAction.addOtp],
  QrKind.otpExport => const [QrAction.importOtp],
  QrKind.ageFile => const [QrAction.decrypt, QrAction.saveFile],
  QrKind.link || QrKind.email || QrKind.phone || QrKind.sms || QrKind.location => const [QrAction.open, QrAction.copy],
  QrKind.wifi => [payload.password != null ? QrAction.copyPassword : QrAction.copy],
  QrKind.contact => const [QrAction.saveFile, QrAction.copy],
  QrKind.text => const [QrAction.copy, QrAction.saveFile],
};

IconData qrKindIcon(QrKind kind) => switch (kind) {
  QrKind.otp || QrKind.otpExport => Icons.shield_rounded,
  QrKind.ageFile => Icons.enhanced_encryption_rounded,
  QrKind.link => Icons.link_rounded,
  QrKind.email => Icons.mail_rounded,
  QrKind.phone => Icons.call_rounded,
  QrKind.sms => Icons.sms_rounded,
  QrKind.location => Icons.place_rounded,
  QrKind.wifi => Icons.wifi_rounded,
  QrKind.contact => Icons.person_rounded,
  QrKind.text => Icons.notes_rounded,
};

String qrKindTitle(AppLocalizations l10n, QrKind kind) => switch (kind) {
  QrKind.otp => l10n.qrResultAuthenticatorCode,
  QrKind.otpExport => l10n.qrResultAuthenticatorExport,
  QrKind.ageFile => l10n.qrResultAgeFile,
  QrKind.link => l10n.qrResultLink,
  QrKind.email => l10n.fieldEmail,
  QrKind.phone => l10n.fieldPhone,
  QrKind.sms => l10n.qrResultSms,
  QrKind.location => l10n.vaultInfoLocationLabel,
  QrKind.wifi => l10n.qrResultWifi,
  QrKind.contact => l10n.qrResultContact,
  QrKind.text => l10n.qrResultText,
};

String qrActionLabel(AppLocalizations l10n, QrAction action) => switch (action) {
  QrAction.open => l10n.openAction,
  QrAction.copy => l10n.copy,
  QrAction.copyPassword => l10n.qrActionCopyPassword,
  QrAction.saveFile => l10n.qrActionSaveFile,
  QrAction.addOtp => l10n.add,
  QrAction.importOtp => l10n.verbImport,
  QrAction.decrypt => l10n.cryptoDirectionDecrypt,
};

/// The banner over the viewfinder: what was found, one button for the obvious
/// thing to do, and a tap anywhere else for the rest.
class QrResultCard extends StatelessWidget {
  const QrResultCard({
    super.key,
    required this.payload,
    required this.onAction,
    required this.onDetails,
    required this.onDismiss,
  });

  final QrPayload payload;
  final ValueChanged<QrAction> onAction;
  final VoidCallback onDetails;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = qrActionsFor(payload).first;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        // Dark whatever the theme, like the rest of the camera.
        child: Material(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onDetails,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
              child: Row(
                children: [
                  Icon(qrKindIcon(payload.kind), color: Colors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          qrKindTitle(l10n, payload.kind),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        if (payload.preview.isNotEmpty)
                          Text(
                            payload.preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => onAction(primary),
                      child: Text(qrActionLabel(l10n, primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                    onPressed: onDismiss,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Everything about one code: the full text (unless it is a secret) and every
/// action. Returns the action picked.
Future<QrAction?> showQrDetailsSheet(BuildContext context, QrPayload payload) {
  return showAdaptiveSheet<QrAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      final shown = payload.isSecret ? payload.preview : displayableQrText(payload.raw);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: Icon(qrKindIcon(payload.kind)),
              title: Text(qrKindTitle(l10n, payload.kind)),
            ),
            if (shown.isNotEmpty)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SelectableText(shown),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                overflowSpacing: 8,
                children: [
                  for (final (i, action) in qrActionsFor(payload).indexed.toList().reversed)
                    i == 0
                        ? FilledButton(
                            onPressed: () => Navigator.pop(sheetContext, action),
                            child: Text(qrActionLabel(l10n, action)),
                          )
                        : OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext, action),
                            child: Text(qrActionLabel(l10n, action)),
                          ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
