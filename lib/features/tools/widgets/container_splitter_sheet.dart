// File: lib/features/tools/widgets/container_splitter_sheet.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart' show ToolDefaultFolder;
import 'package:vaultexplorer/features/tools/widgets/container_splitter_controller.dart';
import 'package:vaultexplorer/features/tools/widgets/default_folder_widgets.dart';

class ContainerSplitterSheet extends ConsumerStatefulWidget {
  const ContainerSplitterSheet({super.key});

  @override
  ConsumerState<ContainerSplitterSheet> createState() => _ContainerSplitterSheetState();
}

class _ContainerSplitterSheetState extends ConsumerState<ContainerSplitterSheet> {
  final _customSizeCtrl = TextEditingController();
  final _outputNameCtrl = TextEditingController();

  Future<T> _suppressLock<T>(Future<T> Function() action) =>
      ref.read(sessionLockControllerProvider).withLockSuppression(action);

  @override
  void dispose() {
    _customSizeCtrl.dispose();
    _outputNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickSplitSource() => _suppressLock(
        () => ref.read(containerSplitterProvider.notifier).pickSplitSource(),
      );

  Future<void> _pickSplitDestination() => _suppressLock(
        () => ref.read(containerSplitterProvider.notifier).pickSplitDestination(),
      );

  Future<void> _pickFirstPart() async {
    final stripped = await _suppressLock(
      () => ref.read(containerSplitterProvider.notifier).pickFirstPart(),
    );
    if (!mounted || stripped == null) return;
    _outputNameCtrl.text = stripped;
  }

  Future<void> _pickJoinDestination() => _suppressLock(
        () => ref.read(containerSplitterProvider.notifier).pickJoinDestination(),
      );

  /// "Set as default destination folder" for the output folder of [mode], with
  /// the way back to / away from a saved default.
  Widget _buildDefaultFolderOption(
    ContainerSplitterState state,
    SplitJoinMode mode, {
    required bool isCompact,
  }) {
    final isSplit = mode == SplitJoinMode.split;
    final ToolDefaultFolder? saved =
        isSplit ? state.splitDefaultFolder : state.joinDefaultFolder;
    final hasFolder = isSplit
        ? (state.destPath != null || state.destTreeUri != null)
        : (state.joinDestPath != null || state.joinDestTreeUri != null);
    final notifier = ref.read(containerSplitterProvider.notifier);
    return DefaultFolderOption(
      isDefault: isSplit ? state.splitDestinationIsDefault : state.joinDestinationIsDefault,
      canSetDefault: hasFolder,
      defaultFolderName: saved?.displayName,
      defaultUnavailable: isSplit ? state.splitDefaultUnavailable : state.joinDefaultUnavailable,
      enabled: !state.busy,
      dense: isCompact,
      onChanged: (v) => unawaited(notifier.setDefaultFolderEnabled(mode, v)),
      onUseDefault: () => notifier.useDefaultFolder(mode),
      onClearDefault: () => unawaited(notifier.setDefaultFolderEnabled(mode, false)),
    );
  }

  void _closeHost(BuildContext context) {
    final toolTab = ToolTabScope.maybeOf(context);
    if (toolTab != null) {
      toolTab.onCloseTab();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _runSplit() async {
    final l10n = context.l10n;
    final ok = await ref
        .read(containerSplitterProvider.notifier)
        .runSplit(customSizeText: _customSizeCtrl.text, l10n: l10n);
    if (!mounted || !ok) return;
    _closeHost(context);
    showAppSnackBar(
      context,
      message: l10n.splitContainerSuccessMessage,
      tone: AppBannerTone.success,
    );
  }

  Future<void> _runJoin() async {
    final l10n = context.l10n;
    final ok = await ref
        .read(containerSplitterProvider.notifier)
        .runJoin(outputNameText: _outputNameCtrl.text, l10n: l10n);
    if (!mounted || !ok) return;
    _closeHost(context);
    showAppSnackBar(
      context,
      message: l10n.joinContainerSuccessMessage,
      tone: AppBannerTone.success,
    );
  }

  Widget _buildModeSegmentedButton(ContainerSplitterState state, {required bool isCompact}) {
    return SizedBox(
      width: isCompact ? null : double.infinity,
      child: SegmentedButton<SplitJoinMode>(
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
            value: SplitJoinMode.split,
            icon: const Icon(Icons.content_cut_rounded, size: 16),
            label: Text(
              context.l10n.splitJoinModeSplit,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
          ButtonSegment(
            value: SplitJoinMode.join,
            icon: const Icon(Icons.merge_type_rounded, size: 16),
            label: Text(
              context.l10n.splitJoinModeJoin,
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
            : (sel) => ref.read(containerSplitterProvider.notifier).setMode(sel.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(containerSplitterProvider);
    final cs = context.colors;
    final textTheme = context.typography;
    final isLandscape = context.screen.useWideLayout;

    return CaptionScaffold(
      elevation: 0,
      title: Text(
        context.l10n.toolContainerSplitterTitle,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      body: SafeArea(
        child: isLandscape
            ? _buildDesktopLayout(state, cs, textTheme)
            : SingleChildScrollView(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildModeSegmentedButton(state, isCompact: false),
                    const SizedBox(height: AppSpacing.md),
                    if (state.mode == SplitJoinMode.split) ...[
                      ..._buildSplitLeftColumn(state, cs, textTheme, isCompact: false),
                      const SizedBox(height: AppSpacing.md),
                      ..._buildSplitRightColumn(state, cs, textTheme, isCompact: false),
                    ] else ...[
                      ..._buildJoinLeftColumn(state, cs, textTheme, isCompact: false),
                      const SizedBox(height: AppSpacing.md),
                      ..._buildJoinRightColumn(state, cs, textTheme, isCompact: false),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
      ),
    );
  }

  // -- Desktop / wide layout ---------------------------------------------------

  Widget _buildDesktopLayout(
    ContainerSplitterState state,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    final l10n = context.l10n;
    final isSplit = state.mode == SplitJoinMode.split;
    return ToolPage(
      icon: Icons.content_cut_rounded,
      title: l10n.toolContainerSplitterTitle,
      trailing: ToolModeSwitcher<SplitJoinMode>(
        selected: state.mode,
        onChanged: state.busy
            ? null
            : (mode) => ref.read(containerSplitterProvider.notifier).setMode(mode),
        items: [
          ToolModeItem(
            value: SplitJoinMode.split,
            icon: Icons.content_cut_rounded,
            label: l10n.splitJoinModeSplit,
          ),
          ToolModeItem(
            value: SplitJoinMode.join,
            icon: Icons.merge_type_rounded,
            label: l10n.splitJoinModeJoin,
          ),
        ],
      ),
      children: [
        ToolTwoPane(
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolPickerTile(
                icon: Icons.description_outlined,
                label: isSplit ? l10n.splitSourceFileLabel : l10n.joinFirstPartLabel,
                value: isSplit ? state.sourceName : state.firstPartName,
                emptyLabel: l10n.noFileSelectedLabel,
                actionLabel: l10n.chooseFileButton,
                onTap: state.busy
                    ? null
                    : (isSplit ? _pickSplitSource : _pickFirstPart),
              ),
              const SizedBox(height: 12),
              ToolPickerTile(
                icon: Icons.folder_outlined,
                label: l10n.destinationFolderLabel,
                value: isSplit ? state.destName : state.joinDestName,
                emptyLabel: l10n.noFolderSelectedLabel,
                trailing: (isSplit
                        ? state.splitDestinationIsDefault
                        : state.joinDestinationIsDefault)
                    ? const DefaultFolderBadge()
                    : null,
                actionLabel: (isSplit
                        ? state.splitDestinationIsDefault
                        : state.joinDestinationIsDefault)
                    ? l10n.chooseDifferentFolderButton
                    : l10n.chooseFolderButton,
                onTap: state.busy
                    ? null
                    : (isSplit ? _pickSplitDestination : _pickJoinDestination),
              ),
              const SizedBox(height: 8),
              _buildDefaultFolderOption(
                state,
                isSplit ? SplitJoinMode.split : SplitJoinMode.join,
                isCompact: false,
              ),
            ],
          ),
          end: isSplit
              ? _buildDesktopChunkPanel(state)
              : _buildDesktopOutputNamePanel(state),
        ),
        const SizedBox(height: 28),
        ToolActionBar(
          label: isSplit
              ? l10n.splitContainerButton
              : l10n.joinContainerButton,
          icon: isSplit ? Icons.content_cut_rounded : Icons.merge_type_rounded,
          busy: state.busy,
          onPressed: isSplit ? _runSplit : _runJoin,
          status: _buildDesktopStatus(state, cs, textTheme),
        ),
      ],
    );
  }

  Widget _buildDesktopChunkPanel(ContainerSplitterState state) {
    final l10n = context.l10n;
    return ToolPanel(
      icon: Icons.straighten_rounded,
      title: l10n.splitChunkSizeLabel,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _desktopPresetChip(state, ChunkSizePreset.fourMb, l10n.splitChunkSizeFourMb),
            _desktopPresetChip(state, ChunkSizePreset.cloud8mb, l10n.splitChunkSizeCloud8mb),
            _desktopPresetChip(state, ChunkSizePreset.cloud32mb, l10n.splitChunkSizeCloud32mb),
            _desktopPresetChip(state, ChunkSizePreset.cloud100mb, l10n.splitChunkSizeCloud),
            _desktopPresetChip(state, ChunkSizePreset.fat32_2gb, l10n.splitChunkSizeFat32),
            _desktopPresetChip(state, ChunkSizePreset.fourGb, l10n.splitChunkSizeFourGb),
            _desktopPresetChip(state, ChunkSizePreset.custom, l10n.splitChunkSizeCustom),
          ],
        ),
        if (state.preset == ChunkSizePreset.custom) ...[
          const SizedBox(height: 16),
          TextField(
            enableIMEPersonalizedLearning: false,
            controller: _customSizeCtrl,
            enabled: !state.busy,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.splitChunkSizeCustomLabel,
              prefixIcon: const Icon(Icons.straighten_rounded, size: 20),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDesktopOutputNamePanel(ContainerSplitterState state) {
    return ToolPanel(
      children: [
        TextField(
          enableIMEPersonalizedLearning: false,
          controller: _outputNameCtrl,
          enabled: !state.busy,
          decoration: InputDecoration(
            labelText: context.l10n.joinOutputFileNameLabel,
            prefixIcon: const Icon(
              Icons.drive_file_rename_outline_rounded,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _desktopPresetChip(
    ContainerSplitterState state,
    ChunkSizePreset preset,
    String label,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: state.preset == preset,
      showCheckmark: false,
      onSelected: state.busy
          ? null
          : (_) => ref.read(containerSplitterProvider.notifier).setPreset(preset),
    );
  }

  /// Progress and error text shown left of the action button, or null when
  /// there is nothing to report.
  Widget? _buildDesktopStatus(
    ContainerSplitterState state,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    final rows = <Widget>[];
    if (state.progressTotal != null) {
      rows.add(
        LinearProgressIndicator(
          value: state.progressTotal! > 0
              ? (state.progressDone ?? 0) / state.progressTotal!
              : null,
          minHeight: 6,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      );
      rows.add(const SizedBox(height: 6));
      rows.add(
        Text(
          context.l10n.splitJoinOperationProgress(
            formatBytes(state.progressDone ?? 0),
            formatBytes(state.progressTotal!),
          ),
          style: textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
      );
    }
    if (state.error != null) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      rows.add(InlineErrorBanner(state.error!));
    }
    if (rows.isEmpty) return null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  List<Widget> _buildSplitLeftColumn(ContainerSplitterState state, ColorScheme cs, TextTheme textTheme, {required bool isCompact}) {
    return [
      _PickerRow(
        icon: Icons.description_outlined,
        label: context.l10n.splitSourceFileLabel,
        valueLabel: state.sourceName ?? context.l10n.noFileSelectedLabel,
        buttonLabel: context.l10n.chooseFileButton,
        isCompact: isCompact,
        onTap: state.busy ? null : _pickSplitSource,
      ),
      const SizedBox(height: 10),
      _PickerRow(
        icon: Icons.folder_outlined,
        label: context.l10n.destinationFolderLabel,
        valueLabel: state.destName ?? context.l10n.noFolderSelectedLabel,
        buttonLabel: state.splitDestinationIsDefault
            ? context.l10n.chooseDifferentFolderButton
            : context.l10n.chooseFolderButton,
        badge: state.splitDestinationIsDefault ? const DefaultFolderBadge() : null,
        isCompact: isCompact,
        onTap: state.busy ? null : _pickSplitDestination,
      ),
      const SizedBox(height: 4),
      _buildDefaultFolderOption(state, SplitJoinMode.split, isCompact: true),
    ];
  }

 List<Widget> _buildSplitRightColumn(ContainerSplitterState state, ColorScheme cs, TextTheme textTheme, {required bool isCompact}) {
    return [
      Text(
        context.l10n.splitChunkSizeLabel,
        style: textTheme.labelSmall?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _presetChip(state, ChunkSizePreset.fourMb, context.l10n.splitChunkSizeFourMb),
          _presetChip(state, ChunkSizePreset.cloud8mb, context.l10n.splitChunkSizeCloud8mb),
          _presetChip(state, ChunkSizePreset.cloud32mb, context.l10n.splitChunkSizeCloud32mb),
          _presetChip(state, ChunkSizePreset.cloud100mb, context.l10n.splitChunkSizeCloud),
          _presetChip(state, ChunkSizePreset.fat32_2gb, context.l10n.splitChunkSizeFat32),
          _presetChip(state, ChunkSizePreset.fourGb, context.l10n.splitChunkSizeFourGb),
          _presetChip(state, ChunkSizePreset.custom, context.l10n.splitChunkSizeCustom),
        ],
      ),
      if (state.preset == ChunkSizePreset.custom) ...[
        const SizedBox(height: 8),
        TextField(
          enableIMEPersonalizedLearning: false,
          controller: _customSizeCtrl,
          enabled: !state.busy,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            isDense: isCompact,
            labelText: context.l10n.splitChunkSizeCustomLabel,
            prefixIcon: const Icon(Icons.straighten_rounded, size: 20),
          ),
        ),
      ],
      _buildProgressAndAction(
        state,
        cs,
        textTheme,
        buttonLabel: context.l10n.splitContainerButton,
        onPressed: _runSplit,
      ),
    ];
  }
  List<Widget> _buildJoinLeftColumn(ContainerSplitterState state, ColorScheme cs, TextTheme textTheme, {required bool isCompact}) {
    return [
      _PickerRow(
        icon: Icons.description_outlined,
        label: context.l10n.joinFirstPartLabel,
        valueLabel: state.firstPartName ?? context.l10n.noFileSelectedLabel,
        buttonLabel: context.l10n.chooseFileButton,
        isCompact: isCompact,
        onTap: state.busy ? null : _pickFirstPart,
      ),
      const SizedBox(height: 10),
      _PickerRow(
        icon: Icons.folder_outlined,
        label: context.l10n.destinationFolderLabel,
        valueLabel: state.joinDestName ?? context.l10n.noFolderSelectedLabel,
        buttonLabel: state.joinDestinationIsDefault
            ? context.l10n.chooseDifferentFolderButton
            : context.l10n.chooseFolderButton,
        badge: state.joinDestinationIsDefault ? const DefaultFolderBadge() : null,
        isCompact: isCompact,
        onTap: state.busy ? null : _pickJoinDestination,
      ),
      const SizedBox(height: 4),
      _buildDefaultFolderOption(state, SplitJoinMode.join, isCompact: true),
    ];
  }

  List<Widget> _buildJoinRightColumn(ContainerSplitterState state, ColorScheme cs, TextTheme textTheme, {required bool isCompact}) {
    return [
      TextField(
        enableIMEPersonalizedLearning: false,
        controller: _outputNameCtrl,
        enabled: !state.busy,
        decoration: InputDecoration(
          isDense: isCompact,
          labelText: context.l10n.joinOutputFileNameLabel,
          prefixIcon: const Icon(Icons.drive_file_rename_outline_rounded, size: 20),
        ),
      ),
      _buildProgressAndAction(
        state,
        cs,
        textTheme,
        buttonLabel: context.l10n.joinContainerButton,
        onPressed: _runJoin,
      ),
    ];
  }

  Widget _buildProgressAndAction(
    ContainerSplitterState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.progressTotal != null) ...[
          const SizedBox(height: 8),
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
          onPressed: state.busy ? null : onPressed,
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
                  buttonLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }

  Widget _presetChip(ContainerSplitterState state, ChunkSizePreset preset, String label) {
    final selected = state.preset == preset;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      onSelected: state.busy
          ? null
          : (_) => ref.read(containerSplitterProvider.notifier).setPreset(preset),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String valueLabel;
  final String buttonLabel;
  final VoidCallback? onTap;
  final bool isCompact;

  /// Small pill after the label (the "Default" folder badge).
  final Widget? badge;

  const _PickerRow({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.buttonLabel,
    required this.onTap,
    this.isCompact = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;

    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppIconSize.small, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badge != null) ...[const SizedBox(width: 6), badge!],
                  ],
                ),
                Text(
                  valueLabel,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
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
              onPressed: onTap,
              child: Text(
                buttonLabel,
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
}
