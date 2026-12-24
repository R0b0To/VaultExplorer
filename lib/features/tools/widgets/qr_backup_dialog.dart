import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';

/// The light margin a scanner needs around a code, in modules.
const int _quietZone = 4;

/// An armored age file as a QR code, the form PaperAge prints, with a button
/// that saves it as a PNG. The code holds ciphertext only.
class QrBackupDialog extends ConsumerStatefulWidget {
  const QrBackupDialog({super.key, required this.code, required this.sourceName});

  final QrCode code;

  /// The encrypted file's name, used to name the saved picture.
  final String sourceName;

  @override
  ConsumerState<QrBackupDialog> createState() => _QrBackupDialogState();
}

class _QrBackupDialogState extends ConsumerState<QrBackupDialog> {
  bool _saving = false;
  String? _status;
  bool _failed = false;

  Future<Uint8List> _renderPng() async {
    // 8 px a module prints sharply at any size.
    final side = (widget.code.size + _quietZone * 2) * 8;
    final recorder = ui.PictureRecorder();
    _QrPainter(widget.code).paint(Canvas(recorder), Size.square(side.toDouble()));
    final picture = recorder.endRecording();
    final image = await picture.toImage(side, side);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final folder = await ref
        .read(sessionLockControllerProvider)
        .withLockSuppression(() => ref.read(vaultLifecycleApiProvider).pickExtractFolder());
    if (folder == null || !mounted) return;
    setState(() {
      _saving = true;
      _status = null;
    });
    String status;
    var failed = false;
    try {
      // A time stamp, so that saving again never replaces an earlier picture.
      final stamp = DateTime.now().toIso8601String().substring(0, 19).replaceAll(RegExp('[-:T]'), '');
      await ref.read(vaultHashApiProvider).writeExternalFileBytes(
        destinationPath: folder.path,
        destinationTreeUri: folder.treeUri,
        fileName: '${widget.sourceName}-qr-$stamp.png',
        bytes: await _renderPng(),
      );
      status = l10n.imageSavedMessage;
    } catch (e) {
      status = l10n.imageSaveFailedMessage('$e');
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _status = status;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.qrBackupTitle, style: textTheme.titleMedium),
              const SizedBox(height: 12),
              AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _QrPainter(widget.code))),
              const SizedBox(height: 12),
              Text(
                l10n.qrBackupHint,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (_status != null) ...[
                const SizedBox(height: 8),
                Text(_status!, textAlign: TextAlign.center, style: TextStyle(color: _failed ? cs.error : cs.primary)),
              ],
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close)),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_alt_rounded, size: 18),
                    label: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Black on white whatever the theme: that is what scanners read best.
class _QrPainter extends CustomPainter {
  const _QrPainter(this.code);

  final QrCode code;

  @override
  void paint(Canvas canvas, Size size) {
    final module = size.shortestSide / (code.size + _quietZone * 2);
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF));
    final ink = Paint()
      ..color = const Color(0xFF000000)
      ..isAntiAlias = false;
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        if (!code.isDark(x, y)) continue;
        var end = x + 1;
        while (end < code.size && code.isDark(end, y)) {
          end++;
        }
        canvas.drawRect(
          Rect.fromLTRB(
            (x + _quietZone) * module,
            (y + _quietZone) * module,
            (end + _quietZone) * module,
            (y + _quietZone + 1) * module,
          ),
          ink,
        );
        x = end - 1;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => oldDelegate.code != code;
}
