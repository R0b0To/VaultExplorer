import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart'
    show logSwallowed;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/features/share_import/share_destination_sheet.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';

import 'camera_vault_service.dart';

/// The captures that were saved without a vault ("app storage" in the Quick
/// Capture save sheet) and now wait, encrypted, to be moved into one.
///
/// Reached from Quick Capture settings, i.e. only inside the normal app flow,
/// after the app lock. Quick Capture itself can add to the inbox without any
/// unlock, but nothing here can be read without passing it.
class CaptureInboxScreen extends ConsumerStatefulWidget {
  const CaptureInboxScreen({super.key});

  @override
  ConsumerState<CaptureInboxScreen> createState() => _CaptureInboxScreenState();
}

class _CaptureInboxScreenState extends ConsumerState<CaptureInboxScreen> {
  bool _loading = true;
  bool _busy = false;
  List<CaptureInboxEntry> _entries = const [];

  /// Thumbnails are decrypted in native memory on demand and cached here for
  /// the life of the screen only (never to disk).
  final Map<String, Future<Uint8List?>> _thumbs = {};

  QuickCaptureApi get _api => ref.read(quickCaptureApiProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final entries = await _api.listInbox();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
      _thumbs.removeWhere((id, _) => !entries.any((e) => e.id == id));
    });
  }

  Future<Uint8List?> _thumbFor(CaptureInboxEntry entry) =>
      _thumbs.putIfAbsent(
        entry.id,
        () => _api.inboxPayload(entry.id, thumbnail: true),
      );

  // --- Delete ----------------------------------------------------------------

  Future<void> _confirmDelete(CaptureInboxEntry entry) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.captureInboxDeleteTitle),
        content: Text(l10n.captureInboxDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _api.deleteInboxItem(entry.id);
    if (mounted) await _reload();
  }

  // --- Preview ---------------------------------------------------------------

  Future<void> _preview(CaptureInboxEntry entry) async {
    // Photos only: a video is never pulled into memory whole. It plays once it
    // is in a vault.
    if (entry.isVideo || !entry.readable) return;
    final bytes = await _api.inboxPayload(entry.id, thumbnail: false);
    if (bytes == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        shape: const RoundedRectangleBorder(),
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  child: Center(
                    child: Image.memory(bytes, fit: BoxFit.contain),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    color: Colors.white,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Move into a vault -----------------------------------------------------

  /// Moves [entries] into a vault the person picks (the usual destination
  /// sheet, which does the unlocking). Each entry is written, finished and only
  /// then deleted from the inbox, so a failure at any point loses nothing: the
  /// entry that failed and everything after it simply stay here.
  Future<void> _moveToVault(List<CaptureInboxEntry> entries) async {
    final movable = entries.where((e) => e.readable).toList();
    if (movable.isEmpty || _busy) return;

    final destination = await Navigator.push<CryptoDestination>(
      context,
      MaterialPageRoute(builder: (_) => const ShareDestinationSheet()),
    );
    if (destination == null || !mounted) return;
    if (!destination.isVault ||
        destination.container == null ||
        destination.relativePath == null) {
      return;
    }

    setState(() => _busy = true);
    final container = destination.container!;
    final vaultService = CameraVaultService(
      container: container,
      targetDirPath: destination.relativePath!,
      fileIoApi: ref.read(vaultFileIoApiProvider),
      lifecycleApi: ref.read(vaultLifecycleApiProvider),
    );
    final opService = ref.read(fileOperationServiceProvider);
    final l10n = context.l10n;

    var moved = 0;
    var failed = false;
    try {
      // Oldest first, so names and the vault's own ordering follow the order
      // the captures were made in.
      final ordered = [...movable]
        ..sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));
      for (final entry in ordered) {
        if (!await vaultService.hasEnoughSpaceFor(entry.sizeBytes)) {
          failed = true;
          break;
        }
        final name = await vaultService.nextAvailableName(
          isPhoto: !entry.isVideo,
          at: entry.createdAtMs > 0
              ? DateTime.fromMillisecondsSinceEpoch(entry.createdAtMs)
              : null,
        );
        final virtualPath = vaultService.buildVirtualPath(name);
        final written = await _api.finalizeInboxItem(
          id: entry.id,
          volId: container.volId,
          virtualPath: virtualPath,
        );
        if (!written.success || !await vaultService.finalizeVaultWrite(virtualPath)) {
          await vaultService.deleteFile(virtualPath);
          failed = true;
          break;
        }
        // Safely in the vault: only now is the sealed copy wiped.
        await _api.deleteInboxItem(entry.id);
        moved++;
      }
    } catch (e) {
      logSwallowed('CaptureInbox._moveToVault', e);
      failed = true;
    }

    if (moved > 0) opService.notifyVolumeContentChanged(container.volId);
    if (!mounted) return;
    setState(() => _busy = false);
    await _reload();
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: failed
          ? l10n.captureInboxMoveFailed
          : l10n.captureInboxMovedToast(destination.displayName),
      tone: failed ? AppBannerTone.warning : AppBannerTone.success,
    );
  }

  // --- UI --------------------------------------------------------------------

  String _subtitle(BuildContext context, CaptureInboxEntry entry) {
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat.yMMMd(locale).add_Hm().format(
      DateTime.fromMillisecondsSinceEpoch(entry.createdAtMs),
    );
    final parts = <String>[when, formatBytes(entry.sizeBytes)];
    if (entry.isVideo && entry.durationMs > 0) {
      final d = Duration(milliseconds: entry.durationMs);
      String two(int v) => v.toString().padLeft(2, '0');
      parts.add('${d.inMinutes}:${two(d.inSeconds % 60)}');
    }
    return parts.join(' · ');
  }

  Widget _leading(CaptureInboxEntry entry, ColorScheme cs) {
    final icon = !entry.readable
        ? Icons.lock_reset_rounded
        : entry.isVideo
        ? Icons.videocam_outlined
        : Icons.photo_outlined;
    Widget fallback() => Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: cs.onSurfaceVariant),
    );
    if (!entry.readable || !entry.hasThumbnail) return fallback();
    return FutureBuilder<Uint8List?>(
      future: _thumbFor(entry),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return fallback();
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback(),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasMovable = _entries.any((e) => e.readable);

    return CaptionScaffold(
      appBar: AppBar(
        title: Text(
          l10n.quickCaptureInboxEntryTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: _entries.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              l10n.captureInboxEmpty,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              child: Text(
                                l10n.captureInboxIntro,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FilledButton.icon(
                              onPressed: hasMovable && !_busy
                                  ? () => _moveToVault(_entries)
                                  : null,
                              icon: _busy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.lock_open_rounded),
                              label: Text(l10n.captureInboxMoveAll),
                            ),
                            const SizedBox(height: 12),
                            SectionCard(
                              children: [
                                for (final entry in _entries)
                                  ListTile(
                                    leading: _leading(entry, cs),
                                    title: Text(
                                      !entry.readable
                                          ? l10n.captureInboxUnreadableTitle
                                          : entry.isVideo
                                          ? l10n.captureInboxVideo
                                          : l10n.captureInboxPhoto,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      entry.readable
                                          ? _subtitle(context, entry)
                                          : l10n.captureInboxUnreadableHint,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    onTap: () => _preview(entry),
                                    trailing: PopupMenuButton<String>(
                                      enabled: !_busy,
                                      onSelected: (action) {
                                        if (action == 'move') {
                                          _moveToVault([entry]);
                                        } else {
                                          _confirmDelete(entry);
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        if (entry.readable)
                                          PopupMenuItem(
                                            value: 'move',
                                            child: Text(
                                              l10n.captureInboxMoveOne,
                                            ),
                                          ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text(l10n.delete),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                ),
              ),
            ),
    );
  }
}
