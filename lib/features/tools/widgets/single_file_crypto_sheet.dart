import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/qr_scan/widgets/qr_code_source.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/widgets/default_folder_widgets.dart';
import 'package:vaultexplorer/features/tools/widgets/qr_backup_dialog.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_controller.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_file_picker_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_folder_picker_sheet.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

class SingleFileCryptoSheet extends ConsumerStatefulWidget {
  final ValueListenable<List<MountedContainer>>? mountedContainers;
  final List<CryptoSourceItem>? initialSources;
  final CryptoDestination? initialDestination;
  final CryptoDirection? initialDirection;
  final bool allowEditingSelection;

  /// An armored age file already read from a QR code, added as the source.
  final String? initialScannedBackup;

  const SingleFileCryptoSheet({
    super.key,
    this.mountedContainers,
    this.initialSources,
    this.initialDestination,
    this.initialDirection,
    this.allowEditingSelection = true,
    this.initialScannedBackup,
  });

  @override
  ConsumerState<SingleFileCryptoSheet> createState() => _SingleFileCryptoSheetState();
}

class _SingleFileCryptoSheetState extends ConsumerState<SingleFileCryptoSheet> {
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  Future<T> _suppressLock<T>(Future<T> Function() action) =>
      ref.read(sessionLockControllerProvider).withLockSuppression(action);

  @override
  void initState() {
    super.initState();
    final backup = widget.initialScannedBackup;
    if (backup != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_notifier.addScannedBackup(backup, context.l10n));
      });
    }
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _addSources() async {
    final mountedVaults = widget.mountedContainers?.value ?? [];
    if (mountedVaults.isEmpty) {
      unawaited(_addExternalSources());
      return;
    }
    final useDevice = await showDeviceOrVaultChooserSheet(
      context: context,
      sheetTitle: context.l10n.singleFileCryptoSelectInputTitle,
      deviceTitle: context.l10n.singleFileCryptoFromDeviceTitle,
      deviceSubtitle: context.l10n.singleFileCryptoFromDeviceSubtitle,
      vaultTitle: context.l10n.singleFileCryptoFromVaultTitle,
      vaultSubtitle: context.l10n.singleFileCryptoFromVaultSubtitle,
    );
    if (useDevice == true) {
      unawaited(_addExternalSources());
    } else if (useDevice == false) {
      unawaited(_addVaultSources(mountedVaults));
    }
  }

  Future<void> _addExternalSources() => _suppressLock(
        () => ref
            .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
            .addExternalSources(),
      );

  Future<void> _addVaultSources(List<MountedContainer> mountedVaults) async {
    final result = await Navigator.push<List<CryptoSourceItem>>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFilePickerSheet(mountedContainers: mountedVaults)),
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      ref
          .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
          .addSources(result);
    }
  }

  void _removeSource(CryptoSourceItem file) {
    ref
        .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
        .removeSource(file);
  }

  void _clearSources() {
    ref
        .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
        .clearSources();
  }

  Future<void> _pickDestination() async {
    final mountedVaults = widget.mountedContainers?.value ?? [];
    if (mountedVaults.isEmpty) {
      unawaited(_pickExternalDestination());
      return;
    }
    final useDevice = await showDeviceOrVaultChooserSheet(
      context: context,
      sheetTitle: context.l10n.singleFileCryptoSelectDestinationTitle,
      deviceIcon: Icons.folder_open_rounded,
      deviceTitle: context.l10n.singleFileCryptoDeviceFolderTitle,
      deviceSubtitle: context.l10n.singleFileCryptoDeviceFolderSubtitle,
      vaultTitle: context.l10n.singleFileCryptoVaultFolderTitle,
      vaultSubtitle: context.l10n.singleFileCryptoVaultFolderSubtitle,
    );
    if (useDevice == true) {
      unawaited(_pickExternalDestination());
    } else if (useDevice == false) {
      unawaited(_pickVaultDestination(mountedVaults));
    }
  }

 Future<void> _pickExternalDestination() => _suppressLock(
        () => ref
            .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
            .pickExternalDestination(),
      );

  Future<void> _pickVaultDestination(List<MountedContainer> mountedVaults) async {
    final result = await Navigator.push<CryptoDestination>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFolderPickerSheet(mountedContainers: mountedVaults)),
      ),
    );
    if (result != null && mounted) {
      ref
          .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
          .setDestination(result);
    }
  }

  SingleFileCrypto get _notifier => ref.read(
        singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier,
      );

  /// "Set as default destination folder" for the selected device folder, with
  /// the way back to / away from a saved default. Not shown when the caller
  /// fixed the selection (a destination handed in from another screen).
  Widget _buildDefaultFolderOption(SingleFileCryptoState state, {required bool isCompact}) {
    if (!widget.allowEditingSelection) return const SizedBox.shrink();
    final dest = state.destination;
    return DefaultFolderOption(
      isDefault: state.destinationIsDefault,
      canSetDefault: dest != null && !dest.isVault,
      defaultFolderName: state.defaultFolder?.displayName,
      defaultUnavailable: state.defaultFolderUnavailable,
      enabled: !state.busy,
      dense: isCompact,
      onChanged: (v) => unawaited(_notifier.setDefaultFolderEnabled(v)),
      onUseDefault: () => _notifier.useDefaultFolder(),
      onClearDefault: () => unawaited(_notifier.setDefaultFolderEnabled(false)),
    );
  }

  Future<void> _showQrCode(CryptoSourceItem source) async {
    final text = await _notifier.makeQrCodeText(passphrase: _passwordCtrl.text, l10n: context.l10n);
    if (!mounted || text == null) return;
    // Armored age is ASCII, and the engine's size limit keeps it within a code.
    final code = QrCode.encode(text.codeUnits);
    if (code == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => QrBackupDialog(code: code, sourceName: source.displayName),
    );
  }

  Future<void> _scanBackup() async {
    final l10n = context.l10n;
    final text = await scanQrCode(context);
    if (text == null || !mounted) return;
    await _notifier.addScannedBackup(text, l10n);
  }

  Future<void> _run() async {
    final l10n = context.l10n;
    final result = await ref
        .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
        .runCrypto(
          passphrase: _passwordCtrl.text,
          l10n: l10n,
        );

    if (!mounted || result == null) return;

    final toolTab = ToolTabScope.maybeOf(context);
    // The files were encrypted, but an original that was meant to go is still there.
    final keptOriginals = result.originalsNotDeletedCount > 0
        ? '\n${l10n.couldNotDeleteOriginals}'
        : '';
    if (result.isFullSuccess) {
      if (toolTab != null) {
        toolTab.onCloseTab();
      } else {
        Navigator.of(context).pop();
      }
      showAppSnackBar(
        context,
        message:
            '${l10n.singleFileCryptoSuccessMessage(result.succeeded)}$keptOriginals',
        tone: keptOriginals.isEmpty
            ? AppBannerTone.success
            : AppBannerTone.warning,
      );
    } else {
      if (toolTab != null) {
        toolTab.onCloseTab();
      } else {
        Navigator.of(context).pop();
      }
      showAppSnackBar(
        context,
        message:
            '${l10n.singleFileCryptoPartialFailureMessage(
              result.succeeded,
              result.totalFiles,
              result.failedCount,
            )}$keptOriginals',
        tone: AppBannerTone.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection));
    final isEncrypt = state.direction == CryptoDirection.encrypt;
    final directionLocked = widget.initialDirection != null;
    final isLandscape = context.screen.useWideLayout;

    final title = directionLocked
        ? (isEncrypt
            ? context.l10n.singleFileCryptoEncryptButton(state.sources.length)
            : context.l10n.singleFileCryptoDecryptButton(state.sources.length))
        : context.l10n.toolSingleFileCryptoTitle;

    return CaptionScaffold(
      elevation: 0,
      title: Text(
        maxLines: 2,
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      body: SafeArea(
        child: isLandscape
            ? _buildDesktopLayout(context, state, isEncrypt, directionLocked, title)
            : _buildPortraitLayout(context, state, isEncrypt, directionLocked),
      ),
    );
  }

  Widget _buildDirectionSelector(SingleFileCryptoState state, {required bool isCompact}) {
    return SizedBox(
      width: isCompact ? null : double.infinity,
      child: SegmentedButton<CryptoDirection>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        segments: [
          ButtonSegment(
            value: CryptoDirection.encrypt,
            icon: const Icon(Icons.lock_outline_rounded, size: 16),
            label: Text(
              context.l10n.cryptoDirectionEncrypt,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
          ButtonSegment(
            value: CryptoDirection.decrypt,
            icon: const Icon(Icons.lock_open_rounded, size: 16),
            label: Text(
              context.l10n.cryptoDirectionDecrypt,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        ],
        selected: {state.direction},
        onSelectionChanged: state.busy
            ? null
            : (sel) => ref
                .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                .setDirection(sel.first),
      ),
    );
  }

  // -- Desktop / wide layout ---------------------------------------------------

  Widget _buildDesktopLayout(
    BuildContext context,
    SingleFileCryptoState state,
    bool isEncrypt,
    bool directionLocked,
    String title,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final notifier = ref.read(
      singleFileCryptoProvider(
        widget.initialSources,
        widget.initialDestination,
        widget.initialDirection,
      ).notifier,
    );

    String? batchNote;
    if (state.busy && state.sources.length > 1) {
      batchNote = l10n.singleFileCryptoBatchProgressLabel(
        state.currentIndex,
        state.sources.length,
      );
    }

    return ToolPage(
      icon: Icons.enhanced_encryption_rounded,
      title: title,
      trailing: directionLocked
          ? null
          : ToolModeSwitcher<CryptoDirection>(
              selected: state.direction,
              onChanged: state.busy ? null : notifier.setDirection,
              items: [
                ToolModeItem(
                  value: CryptoDirection.encrypt,
                  icon: Icons.lock_outline_rounded,
                  label: l10n.cryptoDirectionEncrypt,
                ),
                ToolModeItem(
                  value: CryptoDirection.decrypt,
                  icon: Icons.lock_open_rounded,
                  label: l10n.cryptoDirectionDecrypt,
                ),
              ],
            ),
      children: [
        ToolTwoPane(
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDesktopFilesPanel(state, cs, textTheme),
              const SizedBox(height: 12),
              ToolPickerTile(
                icon: state.destination?.isVault == true
                    ? Icons.lock_rounded
                    : Icons.folder_outlined,
                label: l10n.destinationFolderLabel,
                value: state.destination?.displayName,
                emptyLabel: l10n.noFolderSelectedLabel,
                trailing: state.destinationIsDefault
                    ? const DefaultFolderBadge()
                    : null,
                actionLabel: widget.allowEditingSelection
                    ? (state.destinationIsDefault
                        ? l10n.chooseDifferentFolderButton
                        : l10n.chooseFolderButton)
                    : null,
                onTap: (state.busy || !widget.allowEditingSelection)
                    ? null
                    : _pickDestination,
              ),
              if (widget.allowEditingSelection) ...[
                const SizedBox(height: 8),
                _buildDefaultFolderOption(state, isCompact: false),
              ],
            ],
          ),
          end: ToolPanel(
            icon: isEncrypt
                ? Icons.lock_outline_rounded
                : Icons.lock_open_rounded,
            title: isEncrypt
                ? l10n.cryptoDirectionEncrypt
                : l10n.cryptoDirectionDecrypt,
            children: [
              _buildCryptoParams(state, cs, textTheme, isEncrypt, isCompact: false),
            ],
          ),
        ),
        const SizedBox(height: 28),
        ToolActionBar(
          label: isEncrypt
              ? l10n.singleFileCryptoEncryptButton(state.sources.length)
              : l10n.singleFileCryptoDecryptButton(state.sources.length),
          icon: isEncrypt
              ? Icons.lock_outline_rounded
              : Icons.lock_open_rounded,
          busy: state.busy,
          onPressed: _run,
          status: ToolStatusBlock(
            note: batchNote,
            showProgress: state.progressTotal != null,
            progress: (state.progressTotal ?? 0) > 0
                ? (state.progressDone ?? 0) / state.progressTotal!
                : null,
            progressLabel: state.progressTotal == null
                ? null
                : l10n.splitJoinOperationProgress(
                    formatBytes(state.progressDone ?? 0),
                    formatBytes(state.progressTotal!),
                  ),
            error: state.error,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopFilesPanel(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    final l10n = context.l10n;
    final editable = widget.allowEditingSelection;
    return ToolPanel(
      icon: Icons.description_outlined,
      title: l10n.singleFileCryptoInputFileLabel,
      trailing: editable
          ? TextButton.icon(
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.singleFileCryptoAddFilesButton),
              onPressed: state.busy ? null : _addSources,
            )
          : null,
      children: [
        Text(
          l10n.singleFileCryptoFilesQueuedCount(state.sources.length),
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (state.sources.isNotEmpty) ...[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Scrollbar(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: state.sources.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.25),
                ),
                itemBuilder: (context, i) {
                  final file = state.sources[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          file.isFromVault
                              ? Icons.lock_rounded
                              : iconForFile(file.displayName),
                          size: 18,
                          color: file.isFromVault
                              ? cs.primary
                              : colorForFile(file.displayName),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                file.displayName,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (file.isFromVault)
                                Text(
                                  '${file.container!.displayName} \u2022 ${file.relativePath}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        if (editable)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                            onPressed: state.busy ? null : () => _removeSource(file),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          if (editable)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: state.busy ? null : _clearSources,
                child: Text(l10n.singleFileCryptoClearFilesButton),
              ),
            ),
        ],
      ],
    );
  }

  // ── PORTRAIT SINGLE-COLUMN LAYOUT ──────────────────────────────────────────

  Widget _buildPortraitLayout(
    BuildContext context,
    SingleFileCryptoState state,
    bool isEncrypt,
    bool directionLocked,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;

    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!directionLocked) ...[
            _buildDirectionSelector(state, isCompact: false),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildInputFilesCard(state, cs, textTheme, isCompact: false),
          const SizedBox(height: AppSpacing.sm),
          _buildDestinationFolderCard(state, cs, textTheme, isCompact: false),
          if (widget.allowEditingSelection) ...[
            const SizedBox(height: AppSpacing.xs),
            _buildDefaultFolderOption(state, isCompact: true),
          ],
          const SizedBox(height: AppSpacing.md),
          _buildCryptoParams(state, cs, textTheme, isEncrypt, isCompact: false),
          _buildProgressAndSubmit(state, cs, textTheme, isEncrypt),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ── INPUT FILES CARD ───────────────────────────────────────────────────────

  Widget _buildInputFilesCard(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, size: AppIconSize.small, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.singleFileCryptoInputFileLabel,
                      style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    Text(
                      context.l10n.singleFileCryptoFilesQueuedCount(state.sources.length),
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (widget.allowEditingSelection) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(
                      context.l10n.singleFileCryptoAddFilesButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                    onPressed: state.busy ? null : _addSources,
                  ),
                ),
              ],
            ],
          ),
          if (state.sources.isNotEmpty) ...[
            const SizedBox(height: 6),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: isCompact ? 140 : 200),
              child: Scrollbar(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final file in state.sources)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                file.isFromVault ? Icons.lock_rounded : iconForFile(file.displayName),
                                size: 16,
                                color: file.isFromVault ? cs.primary : colorForFile(file.displayName),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      file.displayName,
                                      style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (file.isFromVault)
                                      Text(
                                        '${file.container!.displayName} • ${file.relativePath}',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          fontSize: 10,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              if (widget.allowEditingSelection)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 16),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: state.busy ? null : () => _removeSource(file),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.allowEditingSelection)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: state.busy ? null : _clearSources,
                  child: Text(
                    context.l10n.singleFileCryptoClearFilesButton,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ── DESTINATION FOLDER CARD ────────────────────────────────────────────────

  Widget _buildDestinationFolderCard(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            state.destination?.isVault == true ? Icons.lock_rounded : Icons.folder_outlined,
            size: AppIconSize.small,
            color: cs.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        context.l10n.destinationFolderLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                    if (state.destinationIsDefault) ...[
                      const SizedBox(width: 6),
                      const DefaultFolderBadge(),
                    ],
                  ],
                ),
                Text(
                  state.destination?.displayName ?? context.l10n.noFolderSelectedLabel,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (widget.allowEditingSelection) ...[
            const SizedBox(width: 6),
            Flexible(
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: state.busy ? null : _pickDestination,
                child: Text(
                  state.destinationIsDefault
                      ? context.l10n.chooseDifferentFolderButton
                      : context.l10n.chooseFolderButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── CRYPTO PARAMETERS & OPTIONS ───────────────────────────────────────────

  Widget _buildCryptoParams(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
    bool isEncrypt, {
    required bool isCompact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isEncrypt && widget.allowEditingSelection) ...[
          OutlinedButton.icon(
            onPressed: state.busy ? null : _scanBackup,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: Text(context.l10n.scanQrCodeTooltip),
          ),
          const SizedBox(height: 8),
        ],
        AutofillGroup(
          onDisposeAction: AutofillContextAction.cancel,
          child: TextField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            enabled: !state.busy,
            // Encrypting means choosing a new passphrase, not entering a saved one.
            autofillHints: isEncrypt ? null : const <String>[AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _run(),
            decoration: InputDecoration(
              isDense: isCompact,
              labelText: context.l10n.passwordFieldLabel,
              prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
              suffixIcon: PasswordVisibilityToggle(
                obscured: _obscure,
                onToggle: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // age has no keyfiles, so a note takes the picker's place.
        if (isEncrypt && state.cipher.isAge)
          Text(
            context.l10n.agePassphraseOnly,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          )
        else
          KeyfilesPicker(
            keyfiles: state.keyfiles,
            picking: state.pickingKeyfiles,
            onPick: () => _suppressLock(
              () => ref
                  .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                  .pickKeyfiles(),
            ),
            onRemove: (k) => ref
                .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                .removeKeyfile(k),
            enabled: !state.busy,
          ),
        if (isEncrypt) ...[
          const SizedBox(height: 8),
          OptionPickerTile<StandaloneCipher>(
            label: context.l10n.singleFileCryptoCipherLabel,
            value: state.cipher,
            prefixIcon: Icons.security_rounded,
            options: StandaloneCipher.values
                .where((c) => c.isPickable)
                .map((c) => SelectOption(value: c, label: c.label))
                .toList(),
            onChanged: state.busy
                ? (_) {}
                : (val) => ref
                    .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                    .setCipher(val),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: isCompact,
            value: state.deleteOriginal,
            onChanged: state.busy
                ? null
                : (v) => ref
                    .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                    .setDeleteOriginal(v),
            title: Text(
              context.l10n.singleFileCryptoDeleteOriginalLabel,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          if (state.cipher.isAge && state.sources.length == 1)
            OutlinedButton.icon(
              onPressed: state.busy ? null : () => _showQrCode(state.sources.single),
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: Text(context.l10n.qrBackupButton),
            ),
        ],
      ],
    );
  }

  // ── PROGRESS & SUBMIT BUTTON ──────────────────────────────────────────────

  Widget _buildProgressAndSubmit(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
    bool isEncrypt,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.busy && state.sources.length > 1) ...[
          const SizedBox(height: 4),
          Text(
            context.l10n.singleFileCryptoBatchProgressLabel(state.currentIndex, state.sources.length),
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (state.progressTotal != null) ...[
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: state.progressTotal! > 0 ? (state.progressDone ?? 0) / state.progressTotal! : null,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.splitJoinOperationProgress(
              formatBytes(state.progressDone ?? 0),
              formatBytes(state.progressTotal!),
            ),
            style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 8),
          InlineErrorBanner(state.error!),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: state.busy ? null : _run,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
          child: state.busy
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(cs.onPrimary),
                  ),
                )
              : Text(
                  isEncrypt
                      ? context.l10n.singleFileCryptoEncryptButton(state.sources.length)
                      : context.l10n.singleFileCryptoDecryptButton(state.sources.length),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
