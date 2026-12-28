import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/core/widgets/layout/desktop_panel_route.dart';
import 'package:vaultexplorer/core/widgets/close_on_container_lock.dart';
import 'package:vaultexplorer/features/tools/widgets/password_interchange/export_qr_screen.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_registry.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_interchange_service.dart';
import 'package:vaultexplorer/data/services/vault_item_file_name.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/qr_scan/widgets/qr_code_source.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart' show ToolFolderScope;
import 'package:vaultexplorer/features/tools/widgets/default_folder_widgets.dart';
import 'package:vaultexplorer/features/tools/widgets/password_interchange/password_interchange_controller.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_folder_picker_sheet.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

IconData _iconForType(VaultItemType type) => switch (type) {
      VaultItemType.password => Icons.key_rounded,
      VaultItemType.paymentCard => Icons.credit_card_rounded,
      VaultItemType.identity => Icons.badge_rounded,
      VaultItemType.secureNote => Icons.note_rounded,
      VaultItemType.bankAccount => Icons.account_balance_rounded,
      VaultItemType.softwareLicense => Icons.computer_rounded,
      VaultItemType.authenticator => Icons.verified_user_rounded,
    };

/// Tools -> Import / Export Passwords: converts between the Item Vault and
/// KDBX/Bitwarden-JSON/CSV files, normalized to the standard tools design language.
class PasswordInterchangeScreen extends ConsumerWidget {
  final ValueListenable<List<MountedContainer>> mountedContainers;
  const PasswordInterchangeScreen({super.key, required this.mountedContainers});

  Widget _buildModeSegmentedButton(
    BuildContext context,
    PasswordInterchangeState state,
    WidgetRef ref, {
    required bool isCompact,
  }) {
    return SizedBox(
      width: isCompact ? null : double.infinity,
      child: SegmentedButton<PasswordInterchangeMode>(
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
            value: PasswordInterchangeMode.export,
            icon: const Icon(Icons.upload_rounded, size: 16),
            label: Text(
              context.l10n.passwordInterchangeExportTab,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
          ButtonSegment(
            value: PasswordInterchangeMode.import,
            icon: const Icon(Icons.download_rounded, size: 16),
            label: Text(
              context.l10n.passwordInterchangeImportTab,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        ],
        selected: {state.mode},
        onSelectionChanged: state.busy
            ? null
            : (s) => ref.read(passwordInterchangeProvider.notifier).setMode(s.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(passwordInterchangeProvider);
    final isLandscape = context.screen.useWideLayout;
    final inToolTab = ToolTabScope.maybeOf(context) != null;

    final body = state.mode == PasswordInterchangeMode.export
        ? _ExportBody(mountedContainers: mountedContainers, isLandscape: isLandscape)
        : _ImportBody(mountedContainers: mountedContainers, isLandscape: isLandscape);

    return CaptionScaffold(
      elevation: 0,
      leading: inToolTab
          ? null
          : IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).pop(),
            ),
      title: Text(
        context.l10n.toolPasswordInterchangeTitle,
        style: const TextStyle(fontWeight: FontWeight.bold),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: state.busy
            ? const LinearProgressIndicator(minHeight: 2)
            : const SizedBox(height: 2),
      ),
      body: SafeArea(
        child: isLandscape
            ? ToolPage(
                icon: Icons.import_export_rounded,
                title: context.l10n.toolPasswordInterchangeTitle,
                trailing: ToolModeSwitcher<PasswordInterchangeMode>(
                  selected: state.mode,
                  onChanged: state.busy
                      ? null
                      : ref.read(passwordInterchangeProvider.notifier).setMode,
                  items: [
                    ToolModeItem(
                      value: PasswordInterchangeMode.export,
                      icon: Icons.upload_rounded,
                      label: context.l10n.passwordInterchangeExportTab,
                    ),
                    ToolModeItem(
                      value: PasswordInterchangeMode.import,
                      icon: Icons.download_rounded,
                      label: context.l10n.passwordInterchangeImportTab,
                    ),
                  ],
                ),
                children: [
                  if (state.error != null) ...[
                    InlineErrorBanner(state.error!),
                    const SizedBox(height: 16),
                  ],
                  body,
                ],
              )
            : SingleChildScrollView(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildModeSegmentedButton(context, state, ref, isCompact: false),
                    const SizedBox(height: AppSpacing.md),
                    if (state.error != null) ...[
                      InlineErrorBanner(state.error!),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    body,
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
      ),
    );
  }
}

// ── EXPORT BODY ─────────────────────────────────────────────────────────────

class _ExportBody extends ConsumerStatefulWidget {
  final ValueListenable<List<MountedContainer>> mountedContainers;
  final bool isLandscape;

  const _ExportBody({
    required this.mountedContainers,
    required this.isLandscape,
  });

  @override
  ConsumerState<_ExportBody> createState() => _ExportBodyState();
}

class _ExportBodyState extends ConsumerState<_ExportBody> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _confirmObscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _pickSource() async {
    final containers = widget.mountedContainers.value;
    if (containers.isEmpty) return;
    final result = await Navigator.of(context).push<CryptoDestination>(
      MaterialPageRoute(builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFolderPickerSheet(mountedContainers: containers))),
    );
    if (result == null || !mounted) return;
    ref.read(passwordInterchangeProvider.notifier).setExportSource(
          container: result.container!,
          folderPath: result.relativePath!,
        );
  }

  /// Attached files the chosen format has no place for.
  int _omittedAttachments(PasswordInterchangeState state) =>
      state.exportFormat is CarriesAttachments
          ? 0
          : (state.exportCollected ?? const []).fold(0, (sum, r) => sum + r.attachments.length);

  /// Passkeys the app the export is for couldn't sign in with.
  int _unusablePasskeys(PasswordInterchangeState state) => switch (state.exportFormat) {
        final LimitsPasskeys format => (state.exportCollected ?? const [])
            .fold(0, (sum, r) => sum + format.unusablePasskeys(r)),
        _ => 0,
      };

  Future<void> _saveAs() async {
    final notifier = ref.read(passwordInterchangeProvider.notifier);
    final format = ref.read(passwordInterchangeProvider).exportFormat;
    final folder = await pickToolOutputFolder(
      context: context,
      ref: ref,
      scope: ToolFolderScope.passwordExport,
      pickFolder: () => ref.read(sessionLockControllerProvider).withLockSuppression(
        () => ref.read(vaultLifecycleApiProvider).pickExtractFolder(),
      ),
    );
    if (folder == null || !mounted) return;
    final state = ref.read(passwordInterchangeProvider);
    final containerName = vaultItemFileStem(state.exportContainer?.displayName ?? 'vault');
    final kind = format is ExportsCodes ? 'codes' : 'passwords';
    final extension = switch (format) {
      final NamesItsFile named => named.fileExtension(encrypted: state.exportEncrypted),
      _ => format.id,
    };
    await notifier.saveExportedFile(
      destinationPath: folder.path,
      destinationTreeUri: folder.treeUri,
      fileName: '$containerName-$kind.$extension',
    );
  }

  /// For an app that only takes codes by scanning them. The screen closes if
  /// the vault they came from is locked.
  Future<void> _showQrCodes() async {
    final state = ref.read(passwordInterchangeProvider);
    final container = state.exportContainer;
    final bytes = state.exportedBytes;
    if (container == null || bytes == null) return;
    final payloads = const LineSplitter().convert(utf8.decode(bytes));
    await pushClosingWhenVolumeGone<void>(
      context,
      ref.read(vaultEngineEventsProvider),
      container.volId,
      desktopPanelRoute<void>(
        context,
        (_) => ExportQrScreen(title: state.exportFormat.displayName, payloads: payloads),
      ),
    );
  }

  Widget _buildSourceFolderCard(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    final hasSource = state.exportContainer != null;
    final sourcePath = hasSource
        ? '${state.exportContainer!.displayName} / ${state.exportFolderPath.isEmpty ? context.l10n.rootFolderLabel : state.exportFolderPath}'
        : context.l10n.passwordInterchangeChooseFolder;

   return Material(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(isCompact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder_outlined, size: AppIconSize.small, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.passwordInterchangeSourceHeader,
                        style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      Text(
                        sourcePath,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: hasSource ? FontWeight.bold : FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: state.busy ? null : _pickSource,
                    child: Text(
                      context.l10n.chooseFolderButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                context.l10n.passwordInterchangeIncludeSubfolders,
                style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
              ),
              value: state.exportRecursive,
              onChanged: state.busy
                  ? null
                  : (v) => ref.read(passwordInterchangeProvider.notifier).setExportRecursive(v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftControls(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSourceFolderCard(context, state, cs, textTheme, isCompact: isCompact),
        const SizedBox(height: 10),
        OptionPickerTile<PasswordFormatCodec>(
          label: context.l10n.passwordInterchangeFormatLabel,
          value: state.exportFormat,
          prefixIcon: Icons.extension_rounded,
          subtitle: state.exportFormat.description,
          options: kExportablePasswordFormats
              .map((f) => SelectOption(
                    value: f,
                    label: f.displayName,
                    subtitle: f.description,
                  ))
              .toList(),
          onChanged: state.busy
              ? (_) {}
              : (f) => ref.read(passwordInterchangeProvider.notifier).setExportFormat(f),
        ),
      ],
    );
  }

  Widget _buildRightControls(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    final notifier = ref.read(passwordInterchangeProvider.notifier);
    final needsPassword =
        state.exportFormat.isEncrypted || state.exportFormat is RequiresExportPassword;
    final offersPassword = state.exportFormat is OffersExportPassword;
    final takesPassword = needsPassword || offersPassword;
    final password = _passwordController.text;
    final passwordsMatch = !takesPassword || password == _confirmController.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (takesPassword) ...[
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            enabled: !state.busy,
            onChanged: (_) {
              notifier.discardExport();
              setState(() {});
            },
            decoration: InputDecoration(
              isDense: isCompact,
              labelText: state.exportFormat.isEncrypted
                  ? context.l10n.masterPasswordFieldLabel
                  : context.l10n.passwordFieldLabel,
              helperText:
                  offersPassword ? context.l10n.passwordInterchangeExportPasswordOptional : null,
              helperMaxLines: 2,
              prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
              suffixIcon: PasswordVisibilityToggle(
                obscured: _obscure,
                onToggle: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmController,
            obscureText: _confirmObscure,
            enabled: !state.busy,
            onChanged: (_) {
              notifier.discardExport();
              setState(() {});
            },
            decoration: InputDecoration(
              isDense: isCompact,
              labelText: context.l10n.passwordInterchangeConfirmPassword,
              prefixIcon: Icon(Icons.check_circle_outline_rounded, size: 20, color: cs.primary),
              errorText: _confirmController.text.isNotEmpty && !passwordsMatch
                  ? context.l10n.passwordInterchangePasswordsDontMatch
                  : null,
              suffixIcon: PasswordVisibilityToggle(
                obscured: _confirmObscure,
                onToggle: () => setState(() => _confirmObscure = !_confirmObscure),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: state.busy ||
                  state.exportContainer == null ||
                  !passwordsMatch ||
                  (needsPassword && password.isEmpty)
              ? null
              : () => notifier.runExport(
                    password: takesPassword && password.isNotEmpty ? password : null,
                  ),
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
                  context.l10n.passwordInterchangeRunExport,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
        if (state.exportedBytes != null) ...[
          const SizedBox(height: 12),
          InlineBanner(
            context.l10n.passwordInterchangeExportReady(state.exportCollected?.length ?? 0),
            tone: AppBannerTone.success,
            icon: Icons.check_circle_outline_rounded,
          ),
          if (_omittedAttachments(state) case final omitted when omitted > 0) ...[
            const SizedBox(height: 10),
            InlineBanner(
              context.l10n.passwordInterchangeAttachmentsOmitted(omitted),
              tone: AppBannerTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          if (state.exportLeftOut > 0) ...[
            const SizedBox(height: 10),
            InlineBanner(
              context.l10n.passwordInterchangeCodesLeftOut(state.exportLeftOut),
              tone: AppBannerTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          if (_unusablePasskeys(state) case final unusable when unusable > 0) ...[
            const SizedBox(height: 10),
            InlineBanner(
              context.l10n.passwordInterchangePasskeysUnusable(unusable),
              tone: AppBannerTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 10),
          if (state.exportFormat is ShowsQrCodes)
            FilledButton.icon(
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: Text(
                context.l10n.passwordInterchangeShowQrCodes,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              onPressed: state.busy ? null : _showQrCodes,
            )
          else if (state.exportSaved)
            InlineBanner(
              context.l10n.passwordInterchangeSaved,
              tone: AppBannerTone.success,
              icon: Icons.check_circle_rounded,
            )
          else
            FilledButton.icon(
              icon: const Icon(Icons.save_alt_rounded, size: 18),
              label: Text(
                context.l10n.passwordInterchangeSaveToDevice,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              onPressed: state.busy ? null : _saveAs,
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordInterchangeProvider);
    final cs = context.colors;
    final textTheme = context.typography;

    if (widget.isLandscape) {
      final l10n = context.l10n;
      final hasSource = state.exportContainer != null;
      final sourcePath = hasSource
          ? '${state.exportContainer!.displayName} / ${state.exportFolderPath.isEmpty ? l10n.rootFolderLabel : state.exportFolderPath}'
          : null;
      return ToolTwoPane(
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolPickerTile(
              icon: Icons.folder_outlined,
              label: l10n.passwordInterchangeSourceHeader,
              value: sourcePath,
              emptyLabel: l10n.passwordInterchangeChooseFolder,
              actionLabel: l10n.chooseFolderButton,
              onTap: state.busy ? null : _pickSource,
            ),
            const SizedBox(height: 12),
            ToolPanel(
              flush: true,
              children: [
                OptionPickerTile<PasswordFormatCodec>(
                  label: l10n.passwordInterchangeFormatLabel,
                  value: state.exportFormat,
                  prefixIcon: Icons.extension_rounded,
                  subtitle: state.exportFormat.description,
                  options: kExportablePasswordFormats
                      .map((f) => SelectOption(
                            value: f,
                            label: f.displayName,
                            subtitle: f.description,
                          ))
                      .toList(),
                  onChanged: state.busy
                      ? (_) {}
                      : (f) => ref.read(passwordInterchangeProvider.notifier).setExportFormat(f),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ToolSwitchRow(
                    label: l10n.passwordInterchangeIncludeSubfolders,
                    value: state.exportRecursive,
                    onChanged: state.busy
                        ? null
                        : (v) => ref.read(passwordInterchangeProvider.notifier).setExportRecursive(v),
                  ),
                ),
              ],
            ),
          ],
        ),
        end: ToolPanel(
          children: [
            _buildRightControls(context, state, cs, textTheme, isCompact: false),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLeftControls(context, state, cs, textTheme, isCompact: false),
        const SizedBox(height: AppSpacing.md),
        _buildRightControls(context, state, cs, textTheme, isCompact: false),
      ],
    );
  }
}

// ── IMPORT BODY ─────────────────────────────────────────────────────────────

class _ImportBody extends ConsumerStatefulWidget {
  final ValueListenable<List<MountedContainer>> mountedContainers;
  final bool isLandscape;

  const _ImportBody({
    required this.mountedContainers,
    required this.isLandscape,
  });

  @override
  ConsumerState<_ImportBody> createState() => _ImportBodyState();
}

class _ImportBodyState extends ConsumerState<_ImportBody> {
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

 Future<void> _pickImportFile() async {
    await ref.read(sessionLockControllerProvider).withLockSuppression(
      () => ref.read(passwordInterchangeProvider.notifier).pickImportFile(),
    );
  }

  Future<void> _scanQrCodeImport() async {
    final scanned = await scanQrCode(context);
    if (scanned == null || scanned.trim().isEmpty || !mounted) return;
    await ref.read(passwordInterchangeProvider.notifier).loadFromQrCode(scanned);
  }

  Future<void> _pickDestination() async {
    final containers = widget.mountedContainers.value;
    if (containers.isEmpty) return;
    final result = await Navigator.of(context).push<CryptoDestination>(
      MaterialPageRoute(builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFolderPickerSheet(mountedContainers: containers))),
    );
    if (result == null || !mounted) return;
    ref.read(passwordInterchangeProvider.notifier).setImportDestination(
          container: result.container!,
          folderPath: result.relativePath!,
        );
  }

  Widget _buildFilePickerCard(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    final l10n = context.l10n;
    final hasFile = state.importFileName != null;

    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.description_outlined, size: AppIconSize.small, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.passwordInterchangeFileHeader,
                  style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                Text(
                  state.importFileName ?? l10n.passwordInterchangeChooseFile,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: hasFile ? FontWeight.bold : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
            const SizedBox(width: 6),
          IconButton(
            tooltip: context.l10n.scanQrCodeTooltip,
            icon: Icon(Icons.qr_code_scanner_rounded, color: cs.primary),
            onPressed: state.busy ? null : _scanQrCodeImport,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: state.busy ? null : _pickImportFile,
              child: Text(
                context.l10n.chooseFileButton,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationFolderCard(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    final l10n = context.l10n;
    final hasDest = state.importContainer != null;
    final destPath = hasDest
        ? '${state.importContainer!.displayName} / ${state.importFolderPath.isEmpty ? l10n.rootFolderLabel : state.importFolderPath}'
        : l10n.passwordInterchangeChooseFolder;

   return Material(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(isCompact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder_rounded, size: AppIconSize.small, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.passwordInterchangeDestinationHeader,
                        style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      Text(
                        destPath,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: hasDest ? FontWeight.bold : FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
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
                      context.l10n.chooseFolderButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                l10n.passwordInterchangeMirrorFolders,
                style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
              ),
              value: state.importMirrorFolders,
              onChanged: state.busy
                  ? null
                  : (v) => ref.read(passwordInterchangeProvider.notifier).setImportMirrorFolders(v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecodedItemsList(
    BuildContext context,
    PasswordInterchangeState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    final notifier = ref.read(passwordInterchangeProvider.notifier);
    final l10n = context.l10n;
    final items = state.decoded ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.passwordInterchangeFoundItems(items.length),
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: state.busy ? null : notifier.selectAll,
              child: Text(l10n.passwordInterchangeSelectAll),
            ),
            TextButton(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: state.busy ? null : notifier.selectNone,
              child: Text(l10n.passwordInterchangeSelectNone),
            ),
          ],
        ),
        if (state.decodeWarnings.isNotEmpty) ...[
          const SizedBox(height: 4),
          InlineBanner(
            l10n.passwordInterchangeWarningsCount(state.decodeWarnings.length),
            tone: AppBannerTone.warning,
          ),
          const SizedBox(height: 6),
        ],
  ConstrainedBox(
          constraints: BoxConstraints(maxHeight: isCompact ? 200 : 280),
          child: Material(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: Scrollbar(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: items.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.25),
                ),
                itemBuilder: (context, i) {
                  final r = items[i];
                  return CheckboxListTile(
                    value: state.selected.contains(i),
                    onChanged: state.busy ? null : (_) => notifier.toggleSelected(i),
                    secondary: Icon(_iconForType(r.type), color: cs.primary, size: 20),
                    title: Text(
                      r.title.isEmpty ? '(untitled)' : r.title,
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    subtitle: r.previewSubtitle.isEmpty
                        ? null
                        : Text(
                            r.previewSubtitle,
                            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                    dense: true,
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordInterchangeProvider);
    final notifier = ref.read(passwordInterchangeProvider.notifier);
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;

    if (state.importResult != null) {
      return _ImportResultCard(
        result: state.importResult!,
        onDone: notifier.reset,
      );
    }

    final isDecoded = state.decoded != null;

    final leftControls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFilePickerCard(context, state, cs, textTheme, isCompact: widget.isLandscape),
        const SizedBox(height: 10),
        if (state.importBytes != null) ...[
          OptionPickerTile<PasswordFormatCodec>(
            label: l10n.passwordInterchangeFormatLabel,
            value: state.importFormat,
            prefixIcon: Icons.extension_rounded,
            subtitle: state.importFormat.description,
            options: kImportablePasswordFormats
                .map((f) => SelectOption(
                      value: f,
                      label: f.displayName,
                      subtitle: f.description,
                    ))
                .toList(),
            onChanged: state.busy
                ? (_) {}
                : (f) => notifier.setImportFormat(f),
          ),
        ],
        if (isDecoded) ...[
          const SizedBox(height: 10),
          _buildDecodedItemsList(context, state, cs, textTheme, isCompact: widget.isLandscape),
        ],
      ],
    );

    final rightControls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isDecoded && state.importBytes != null) ...[
          if (state.importFormat.isEncrypted || state.importFormat.isOptionallyEncrypted) ...[
            TextField(
              controller: _passwordController,
              obscureText: _obscure,
              enabled: !state.busy,
              decoration: InputDecoration(
                isDense: widget.isLandscape,
                labelText: l10n.masterPasswordFieldLabel,
                helperText: state.importFormat.isOptionallyEncrypted
                    ? context.l10n.passwordInterchangeOptionalPasswordHelper
                    : null,
                prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
                suffixIcon: PasswordVisibilityToggle(
                  obscured: _obscure,
                  onToggle: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (_) => notifier.decodeImportFile(password: _passwordController.text),
            ),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            icon: const Icon(Icons.search_rounded, size: 18),
            label: Text(
              l10n.passwordInterchangeReadFile,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            onPressed: state.busy
                ? null
                : () => notifier.decodeImportFile(
                      password: (state.importFormat.isEncrypted || state.importFormat.isOptionallyEncrypted)
                          ? _passwordController.text
                          : null,
                    ),
          ),
        ],
        if (isDecoded) ...[
          _buildDestinationFolderCard(context, state, cs, textTheme, isCompact: widget.isLandscape),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(
              l10n.passwordInterchangeRunImport(state.selectedCount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            onPressed: state.busy || state.importContainer == null || state.selectedCount == 0
                ? null
                : notifier.runImport,
          ),
        ],
      ],
    );

    if (widget.isLandscape) {
      final hasDest = state.importContainer != null;
      final destPath = hasDest
          ? '${state.importContainer!.displayName} / ${state.importFolderPath.isEmpty ? l10n.rootFolderLabel : state.importFolderPath}'
          : null;
      final needsPassword =
          state.importFormat.isEncrypted || state.importFormat.isOptionallyEncrypted;

      final start = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolPickerTile(
            icon: Icons.description_outlined,
            label: l10n.passwordInterchangeFileHeader,
            value: state.importFileName,
            emptyLabel: l10n.passwordInterchangeChooseFile,
            actionLabel: l10n.chooseFileButton,
            onTap: state.busy ? null : _pickImportFile,
            trailing: IconButton(
              tooltip: l10n.scanQrCodeTooltip,
              icon: Icon(Icons.qr_code_scanner_rounded, color: cs.primary),
              onPressed: state.busy ? null : _scanQrCodeImport,
            ),
          ),
          if (state.importBytes != null) ...[
            const SizedBox(height: 12),
            ToolPanel(
              flush: true,
              children: [
                OptionPickerTile<PasswordFormatCodec>(
                  label: l10n.passwordInterchangeFormatLabel,
                  value: state.importFormat,
                  prefixIcon: Icons.extension_rounded,
                  subtitle: state.importFormat.description,
                  options: kImportablePasswordFormats
                      .map((f) => SelectOption(
                            value: f,
                            label: f.displayName,
                            subtitle: f.description,
                          ))
                      .toList(),
                  onChanged: state.busy ? (_) {} : (f) => notifier.setImportFormat(f),
                ),
              ],
            ),
          ],
          if (isDecoded) ...[
            const SizedBox(height: 12),
            ToolPanel(
              children: [
                _buildDecodedItemsList(context, state, cs, textTheme, isCompact: false),
              ],
            ),
          ],
        ],
      );

      if (state.importBytes == null) {
        return Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: start,
          ),
        );
      }

      final Widget end;
      if (isDecoded) {
        end = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolPickerTile(
              icon: Icons.folder_rounded,
              label: l10n.passwordInterchangeDestinationHeader,
              value: destPath,
              emptyLabel: l10n.passwordInterchangeChooseFolder,
              actionLabel: l10n.chooseFolderButton,
              onTap: state.busy ? null : _pickDestination,
            ),
            const SizedBox(height: 12),
            ToolPanel(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              children: [
                ToolSwitchRow(
                  label: l10n.passwordInterchangeMirrorFolders,
                  value: state.importMirrorFolders,
                  onChanged: state.busy
                      ? null
                      : (v) => notifier.setImportMirrorFolders(v),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.download_rounded, size: 20),
                label: Text(
                  l10n.passwordInterchangeRunImport(state.selectedCount),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(176, 48),
                  shape: const StadiumBorder(),
                ),
                onPressed: state.busy || state.importContainer == null || state.selectedCount == 0
                    ? null
                    : notifier.runImport,
              ),
            ),
          ],
        );
      } else {
        end = ToolPanel(
          children: [
            if (needsPassword) ...[
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                enabled: !state.busy,
                decoration: InputDecoration(
                  labelText: l10n.masterPasswordFieldLabel,
                  helperText: state.importFormat.isOptionallyEncrypted
                      ? l10n.passwordInterchangeOptionalPasswordHelper
                      : null,
                  prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
                  suffixIcon: PasswordVisibilityToggle(
                    obscured: _obscure,
                    onToggle: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                onSubmitted: (_) => notifier.decodeImportFile(password: _passwordController.text),
              ),
              const SizedBox(height: 16),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.search_rounded, size: 20),
                label: Text(
                  l10n.passwordInterchangeReadFile,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(176, 48),
                  shape: const StadiumBorder(),
                ),
                onPressed: state.busy
                    ? null
                    : () => notifier.decodeImportFile(
                          password: needsPassword ? _passwordController.text : null,
                        ),
              ),
            ),
          ],
        );
      }
      return ToolTwoPane(start: start, end: end);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        leftControls,
        if (state.importBytes != null) ...[
          const SizedBox(height: AppSpacing.md),
          rightControls,
        ],
      ],
    );
  }
}

// ── IMPORT RESULT VIEW ──────────────────────────────────────────────────────

class _ImportResultCard extends StatelessWidget {
  final PasswordImportOutcome result;
  final VoidCallback onDone;

  const _ImportResultCard({
    required this.result,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  Icon(Icons.check_circle_rounded, color: cs.primary, size: 52),
                  const SizedBox(height: 12),
                  Text(
                    l10n.passwordInterchangeImportedCount(result.imported),
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  if (result.skipped > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.passwordInterchangeSkippedCount(result.skipped),
                      style: TextStyle(color: cs.error, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (result.errors.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Scrollbar(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: result.errors.length,
                            itemBuilder: (context, i) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                '• ${result.errors[i]}',
                                style: textTheme.bodySmall?.copyWith(color: cs.error),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onDone,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              child: Text(
                l10n.close,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
