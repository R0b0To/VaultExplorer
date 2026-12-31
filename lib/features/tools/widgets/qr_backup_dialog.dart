import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/paper_backup_pdf.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';
import 'package:vaultexplorer/core/widgets/qr_code_painter.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/tools/widgets/paper_backup_text.dart';

/// An armored age file to keep on paper: shown as a QR code, the form PaperAge
/// prints, and saved as a printable PDF, a PNG of the code, or copied as text.
/// Everything here is ciphertext; only the title and notes typed for the PDF are
/// printed in the clear.
class QrBackupDialog extends ConsumerStatefulWidget {
  const QrBackupDialog({
    super.key,
    required this.code,
    required this.armored,
    required this.sourceName,
    required this.defaultTitle,
    this.destination,
  });

  final QrCode code;

  /// The text [code] holds.
  final String armored;

  /// The encrypted file's name, used to name the saved files.
  final String sourceName;

  /// The PDF's heading when no title is typed.
  final String defaultTitle;

  /// The folder chosen on the encrypt screen, on the device or in a vault.
  /// Saving goes there without asking; null asks on the first save.
  final CryptoDestination? destination;

  @override
  ConsumerState<QrBackupDialog> createState() => _QrBackupDialogState();
}

class _QrBackupDialogState extends ConsumerState<QrBackupDialog> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  PaperSize _paper = PaperSize.forCountry(WidgetsBinding.instance.platformDispatcher.locale.countryCode);
  /// Where saving writes: [QrBackupDialog.destination] until another folder is
  /// picked here.
  late CryptoDestination? _folder = widget.destination;
  bool _saving = false;
  String? _status;
  bool _failed = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<Uint8List> _renderPng() async {
    // 8 px a module prints sharply at any size.
    final side = (widget.code.size + kQrQuietZone * 2) * 8;
    final recorder = ui.PictureRecorder();
    QrCodePainter(widget.code).paint(Canvas(recorder), Size.square(side.toDouble()));
    final picture = recorder.endRecording();
    final image = await picture.toImage(side, side);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<Uint8List> _renderPdf() async {
    final l10n = context.l10n;
    final direction = Directionality.of(context);
    final locale = Localizations.localeOf(context);
    final paper = _paper;
    final width = paper.width - 2 * kPaperMargin;
    final title = _title.text.trim();
    final header = await drawPaperText(
      [
        (text: title.isEmpty ? widget.defaultTitle : title, size: 18, weight: FontWeight.w700, maxLines: 2),
        (text: DateTime.now().toIso8601String().substring(0, 10), size: 10, weight: FontWeight.w400, maxLines: 1),
        (text: _notes.text.trim(), size: 11, weight: FontWeight.w400, maxLines: 4),
      ],
      widthPt: width,
      textDirection: direction,
      locale: locale,
    );
    final instructions = await drawPaperText(
      [(text: l10n.paperBackupInstructions, size: 9, weight: FontWeight.w400, maxLines: 6)],
      widthPt: width,
      textDirection: direction,
      locale: locale,
    );
    return buildPaperBackupPdf(
      paper: paper,
      header: header,
      instructions: instructions,
      code: widget.code,
      armored: widget.armored,
    );
  }

  Future<CryptoDestination?> _pickFolder() async {
    final picked = await ref
        .read(sessionLockControllerProvider)
        .withLockSuppression(() => ref.read(vaultLifecycleApiProvider).pickExtractFolder());
    if (picked == null || !mounted) return null;
    final folder = CryptoDestination.external(
      displayName: picked.displayName,
      externalPath: picked.path,
      externalTreeUri: picked.treeUri,
    );
    setState(() {
      _folder = folder;
      _status = null;
    });
    return folder;
  }

  /// False when a vault folder could not be written; a device folder throws.
  Future<bool> _write(CryptoDestination folder, String fileName, Uint8List bytes) async {
    if (!folder.isVault) {
      await ref.read(vaultHashApiProvider).writeExternalFileBytes(
        destinationPath: folder.externalPath,
        destinationTreeUri: folder.externalTreeUri,
        fileName: fileName,
        bytes: bytes,
      );
      return true;
    }
    final container = folder.container!;
    final directory = folder.relativePath!;
    final operations = ref.read(fileOperationServiceProvider);
    // Straight into the vault: no copy of the file is left on the device.
    final written = await ref
        .read(vaultFileIoApiProvider)
        .writeWholeFile(container, directory.isEmpty ? fileName : '$directory/$fileName', bytes);
    if (written) operations.notifyVolumeContentChanged(container.volId);
    return written;
  }

  Future<void> _save(String extension, Future<Uint8List> Function() render, String savedMessage) async {
    final l10n = context.l10n;
    final folder = _folder ?? await _pickFolder();
    if (folder == null || !mounted) return;
    setState(() {
      _saving = true;
      _status = null;
    });
    String status;
    var failed = false;
    try {
      // A time stamp, so that saving again never replaces an earlier copy.
      final stamp = DateTime.now().toIso8601String().substring(0, 19).replaceAll(RegExp('[-:T]'), '');
      final kind = extension == 'pdf' ? 'backup' : 'qr';
      final bytes = await render();
      failed = !await _write(folder, '${widget.sourceName}-$kind-$stamp.$extension', bytes);
      status = failed ? l10n.saveFailedWithError(folder.displayName) : savedMessage;
    } catch (e) {
      status = l10n.saveFailedWithError('$e');
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _status = status;
      _failed = failed;
    });
  }

  Future<void> _copyText() async {
    final message = context.l10n.cryptoCopiedMessage;
    // Ciphertext, so it may stay on the clipboard until something replaces it.
    await Clipboard.setData(ClipboardData(text: widget.armored));
    if (!mounted) return;
    setState(() {
      _status = message;
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final hint = textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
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
              // Big enough to scan off the screen, without pushing the fields out of sight.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
                child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: QrCodePainter(widget.code))),
              ),
              const SizedBox(height: 12),
              Text(l10n.qrBackupHint, textAlign: TextAlign.center, style: hint),
              const SizedBox(height: 12),
              TextField(
                controller: _title,
                enabled: !_saving,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l10n.paperBackupTitleLabel,
                  hintText: widget.defaultTitle,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notes,
                enabled: !_saving,
                minLines: 1,
                maxLines: 4,
                maxLength: 240,
                decoration: InputDecoration(labelText: l10n.paperBackupNotesLabel, counterText: ''),
              ),
              const SizedBox(height: 4),
              Text(l10n.paperBackupClearTextWarning, textAlign: TextAlign.center, style: hint),
              const SizedBox(height: 8),
              SegmentedButton<PaperSize>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: PaperSize.a4, label: Text('A4')),
                  ButtonSegment(value: PaperSize.letter, label: Text('Letter')),
                ],
                selected: {_paper},
                onSelectionChanged: _saving ? null : (selected) => setState(() => _paper = selected.first),
              ),
              if (_folder case final folder?) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(folder.isVault ? Icons.lock_rounded : Icons.folder_outlined, size: 20, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.destinationFolderLabel, style: hint),
                          Text(folder.displayName, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.folder_open_rounded, size: 20),
                      tooltip: l10n.chooseDifferentFolderButton,
                      onPressed: _saving ? null : _pickFolder,
                    ),
                  ],
                ),
              ],
              if (_status != null) ...[
                const SizedBox(height: 8),
                Text(_status!, textAlign: TextAlign.center, style: TextStyle(color: _failed ? cs.error : cs.primary)),
              ],
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close)),
                  TextButton.icon(
                    onPressed: _copyText,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(l10n.paperBackupCopyText),
                  ),
                  OutlinedButton.icon(
                    onPressed: _saving ? null : () => _save('png', _renderPng, l10n.imageSavedMessage),
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: Text(l10n.paperBackupSaveImage),
                  ),
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save('pdf', _renderPdf, l10n.paperBackupPdfSaved),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: Text(l10n.paperBackupSavePdf),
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
