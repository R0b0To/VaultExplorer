import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_qr_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_transfer_service.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/authenticator/widgets/qr_scanner_screen.dart';

/// The text of a QR code, got the way this platform can: scanned live through the camera on Android, read out of a
/// picture (a file, or a screenshot on the clipboard) on the desktop. Null when the person cancels.
///
/// Every caller that used to push [QrScannerScreen] goes through here, so a code that arrives as a picture works
/// everywhere a scanned one does (a single TOTP code, a Google Authenticator transfer code, a password export).
Future<String?> scanQrCode(BuildContext context) {
  if (PlatformFeatures.isDesktop) {
    return showDialog<String>(
      context: context,
      builder: (_) => const QrImageImportDialog(),
    );
  }
  return Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const QrScannerScreen()),
  );
}

/// Desktop: "choose a picture of the QR code, or paste one". The picture is read by the engine (see
/// `VaultQrApi`); it is never shown, copied or written anywhere.
class QrImageImportDialog extends ConsumerStatefulWidget {
  const QrImageImportDialog({super.key});

  @override
  ConsumerState<QrImageImportDialog> createState() => _QrImageImportDialogState();
}

class _QrImageImportDialogState extends ConsumerState<QrImageImportDialog> {
  static const _pictureExtensions = ['png', 'jpg', 'jpeg', 'webp'];

  bool _busy = false;
  String? _error;

  Future<void> _choosePicture() async {
    if (_busy) return;
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: context.l10n.qrImportPictureTypes,
          extensions: _pictureExtensions,
          mimeTypes: const ['image/png', 'image/jpeg', 'image/webp'],
        ),
      ],
    );
    if (file == null || !mounted) return;
    await _read(() => ref.read(vaultQrApiProvider).decodeFile(file.path));
  }

  Future<void> _pasteFromClipboard() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final service = DesktopTransferService.instance;
    final info = await service.inspectOsClipboard();
    if (!mounted) return;

    // A screenshot (an image on the clipboard) first; else a picture file copied in the file manager.
    if (info.hasImage) {
      final png = await service.readClipboardImagePng();
      if (!mounted) return;
      if (png != null && png.isNotEmpty) {
        await _read(() => ref.read(vaultQrApiProvider).decodeBytes(png));
        return;
      }
    }
    if (info.hasFiles && !info.isOwnFiles) {
      for (final path in info.filePaths) {
        final dot = path.lastIndexOf('.');
        if (dot > 0 && _pictureExtensions.contains(path.substring(dot + 1).toLowerCase())) {
          await _read(() => ref.read(vaultQrApiProvider).decodeFile(path));
          return;
        }
      }
    }
    setState(() {
      _busy = false;
      _error = context.l10n.qrImportClipboardEmpty;
    });
  }

  /// Runs [read] and either closes the dialog with the code's text or says why there is none (and stays open so the
  /// person can try another picture).
  Future<void> _read(Future<QrImageResult> Function() read) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await read();
    if (!mounted) return;
    if (result.status == QrImageStatus.ok && result.text != null) {
      Navigator.pop(context, result.text);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      _busy = false;
      _error = switch (result.status) {
        QrImageStatus.noCode => l10n.qrImportNoCodeFound,
        QrImageStatus.unsupported => l10n.qrImportUnsupportedPicture,
        _ => l10n.qrImportFailed,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyV, control: true): _pasteFromClipboard,
      },
      child: Focus(
        autofocus: true,
        child: AlertDialog(
          titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
          contentTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          title: Text(l10n.qrImportDialogTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.qrImportDialogHint),
                if (_busy) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(l10n.qrImportReading),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(_error!, style: TextStyle(color: cs.error)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pasteFromClipboard,
              icon: const Icon(Icons.content_paste_rounded, size: 18),
              label: Text(l10n.qrImportPasteFromClipboard),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _choosePicture,
              icon: const Icon(Icons.image_outlined, size: 18),
              label: Text(l10n.qrImportChoosePicture),
            ),
          ],
        ),
      ),
    );
  }
}
