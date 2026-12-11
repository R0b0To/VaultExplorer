import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/menus/context_menu_region.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/features/browser/viewer/html_viewer_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_constants.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/pdf_viewer_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_screen.dart';
import 'package:vaultexplorer/features/tools/models/duplicate_finder_models.dart';
import 'package:vaultexplorer/features/tools/widgets/duplicate_finder_controller.dart';

class DuplicateFinderScreen extends ConsumerStatefulWidget {
  final ValueListenable<List<MountedContainer>> mountedContainers;

  const DuplicateFinderScreen({super.key, required this.mountedContainers});

  @override
  ConsumerState<DuplicateFinderScreen> createState() => _DuplicateFinderScreenState();
}

class _DuplicateFinderScreenState extends ConsumerState<DuplicateFinderScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
  }

  List<MountedContainer> _getTargetContainers(int selectedTargetVolId) {
    final available = widget.mountedContainers.value;
    if (selectedTargetVolId == -1) {
      return available;
    }
    return available.where((c) => c.volId == selectedTargetVolId).toList();
  }

  Future<void> _startScan(DuplicateFinderState state) async {
    final targets = _getTargetContainers(state.selectedTargetVolId);
    if (targets.isEmpty) return;
    unawaited(ref.read(duplicateFinderProvider.notifier).startScan(targets));
  }

  Future<void> _deleteSelected(DuplicateFinderState state) async {
    final itemsToDeleteCount = state.selectedCount;
    if (itemsToDeleteCount == 0) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.duplicateFinderConfirmDeleteTitle),
        content: Text(
          context.l10n.duplicateFinderConfirmDeleteMessage(
            itemsToDeleteCount,
            formatBytes(state.selectedBytesTotal),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.colors.error,
              foregroundColor: ctx.colors.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.l10n.duplicateFinderDeletePermanentlyButton),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final deletedCount = await ref.read(duplicateFinderProvider.notifier).deleteSelected();
    if (mounted) {
      showAppSnackBar(
        context,
        message: context.l10n.duplicateFinderDeleteSuccessMessage(deletedCount),
        tone: AppBannerTone.success,
      );
    }
  }

  /// Right-click on a file row: the row's two actions as a menu.
  Future<void> _showFileMenu(Offset at, VaultFileItem item, bool marked) async {
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        overlay.globalToLocal(at) & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          value: 'preview',
          child: Text(context.l10n.duplicateFinderPreviewFileTooltip),
        ),
        PopupMenuItem(
          value: 'toggle',
          child: Text(
            marked
                ? context.l10n.advancedRenameDeselect
                : context.l10n.storageAnalyzerSelectAction,
          ),
        ),
      ],
    );
    if (!mounted || choice == null) return;
    if (choice == 'preview') {
      await _previewFile(item);
    } else {
      ref
          .read(duplicateFinderProvider.notifier)
          .toggleFileSelection(item.id, !marked);
    }
  }

  Future<void> _previewFile(VaultFileItem item) async {
    final ext = item.name.contains('.') ? item.name.split('.').last.toLowerCase() : '';
    if (MediaViewerConstants.isSupported(item.name)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MediaViewerScreen(
            container: item.container,
            mediaFiles: [item.relativePath],
            initialIndex: 0,
            thumbnailCacheMode: ThumbnailCacheMode.appCache,
          ),
        ),
      );
      return;
    }

    if (ext == 'pdf') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PdfViewerScreen(
            container: item.container,
            filePath: item.relativePath,
          ),
        ),
      );
      return;
    }

  if ((ext == 'html' || ext == 'htm') && PlatformFeatures.htmlViewer) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HtmlViewerScreen(
            container: item.container,
            filePath: item.relativePath,
          ),
        ),
      );
      return;
    }

    const textExts = {'txt', 'md', 'csv', 'json', 'xml', 'log', 'yaml', 'yml', 'dart', 'js', 'css'};
    if (textExts.contains(ext)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TextEditorScreen(
            container: item.container,
            filePath: item.relativePath,
          ),
        ),
      );
      return;
    }

    try {
      final ok = await ref.read(vaultFileIoApiProvider).openWithApp(item.container, item.relativePath);
      if (!ok && mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.duplicateFinderPreviewFailedMessage(item.name),
          tone: AppBannerTone.error,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.duplicateFinderPreviewErrorMessage(e),
          tone: AppBannerTone.error,
        );
      }
    }
  }

  List<DuplicateGroup> _getFilteredGroups(List<DuplicateGroup> groups) {
    if (_searchQuery.isEmpty) return groups;
    final result = <DuplicateGroup>[];
    for (final group in groups) {
      final matchingFiles = group.files.where((f) {
        return f.name.toLowerCase().contains(_searchQuery) ||
            f.relativePath.toLowerCase().contains(_searchQuery);
      }).toList();
      if (matchingFiles.isNotEmpty) {
        result.add(group.copyWithFiles(matchingFiles));
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(duplicateFinderProvider);
    final isLandscape = context.screen.useWideLayout;

    return CaptionScaffold(
        elevation: 0,
        title: Text(
          context.l10n.toolDuplicateFinderTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      body: ValueListenableBuilder<List<MountedContainer>>(
        valueListenable: widget.mountedContainers,
        builder: (context, mountedList, _) {
          if (mountedList.isEmpty) {
            return AppEmptyState(
              icon: Icons.find_in_page_outlined,
              title: context.l10n.duplicateFinderNoVaultsTitle,
              message: context.l10n.duplicateFinderNoVaultsMessage,
            );
          }

          final filteredGroups = _getFilteredGroups(state.groups);

          if (isLandscape) {
            return _buildLandscapeLayout(context, state, mountedList, filteredGroups);
          }

          return _buildPortraitLayout(context, state, mountedList, filteredGroups);
        },
      ),
      bottomNavigationBar: (!state.isScanning && state.selectedCount > 0)
          ? _buildBottomActionBar(context, state)
          : null,
    );
  }

  // ── LANDSCAPE 2-COLUMN LAYOUT ──────────────────────────────────────────────

  Widget _buildLandscapeLayout(
    BuildContext context,
    DuplicateFinderState state,
    List<MountedContainer> mountedList,
    List<DuplicateGroup> filteredGroups,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
          child: ToolPageHeader(
            icon: Icons.find_in_page_outlined,
            title: ToolTabScope.maybeOf(context) != null
                ? context.l10n.toolDuplicateFinderTitle
                : null,
          ),
        ),
        Expanded(
          child: _buildLandscapeBody(context, state, mountedList, filteredGroups),
        ),
      ],
    );
  }

  Widget _buildLandscapeBody(
    BuildContext context,
    DuplicateFinderState state,
    List<MountedContainer> mountedList,
    List<DuplicateGroup> filteredGroups,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;

    if (state.isScanning) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToolPanel(flush: true, children: [_buildTargetPicker(context, state, mountedList)]),
                  const SizedBox(height: 10),
                  _buildIdleIntroInfo(context),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 6,
              child: _buildScanProgressCard(context, state),
            ),
          ],
        ),
      );
    }

    if (state.progress.stage == DuplicateScanStage.idle) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToolPanel(flush: true, children: [_buildTargetPicker(context, state, mountedList)]),
                  const SizedBox(height: 10),
                  _buildIdleIntroInfo(context),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 6,
              child: _buildIdleActionCard(context, state),
            ),
          ],
        ),
      );
    }

    if (state.groups.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolPanel(flush: true, children: [_buildTargetPicker(context, state, mountedList)]),
            const SizedBox(height: 10),
            _buildNoDuplicatesCard(context, state),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToolPanel(flush: true, children: [_buildTargetPicker(context, state, mountedList)]),
                  const SizedBox(height: 10),
                  _buildSummaryCard(context, state, isCompact: true),
                  const SizedBox(height: 10),
                  _buildSearchBar(context),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 6,
            child: filteredGroups.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.l10n.noResultsTitle,
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: filteredGroups.length,
                    itemBuilder: (context, i) => _buildGroupTile(
                      context,
                      state,
                      i + 1,
                      filteredGroups[i],
                      mountedList.length > 1,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ── PORTRAIT SINGLE-COLUMN LAYOUT ──────────────────────────────────────────

  Widget _buildPortraitLayout(
    BuildContext context,
    DuplicateFinderState state,
    List<MountedContainer> mountedList,
    List<DuplicateGroup> filteredGroups,
  ) {
    final showGroupList =
        !state.isScanning && state.progress.stage != DuplicateScanStage.idle && state.groups.isNotEmpty;

    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: 1 + (showGroupList ? filteredGroups.length : 0),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTargetPicker(context, state, mountedList),
              const SizedBox(height: AppSpacing.md),
              if (state.isScanning)
                _buildScanProgressCard(context, state)
              else if (state.progress.stage == DuplicateScanStage.idle)
                _buildIdleCard(context, state)
              else if (state.groups.isEmpty)
                _buildNoDuplicatesCard(context, state)
              else ...[
                _buildSummaryCard(context, state, isCompact: false),
                const SizedBox(height: AppSpacing.md),
                _buildSearchBar(context),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          );
        }

        return _buildGroupTile(
          context,
          state,
          index,
          filteredGroups[index - 1],
          mountedList.length > 1,
        );
      },
    );
  }

  // ── TARGET PICKER ──────────────────────────────────────────────────────────

  Widget _buildTargetPicker(
    BuildContext context,
    DuplicateFinderState state,
    List<MountedContainer> mountedList,
  ) {
    final options = <SelectOption<int>>[
      SelectOption(
        value: -1,
        label: mountedList.length > 1
            ? context.l10n.duplicateFinderTargetAllVaults
            : mountedList.first.displayName,
      ),
      if (mountedList.length > 1)
        ...mountedList.map((c) => SelectOption(value: c.volId, label: c.displayName)),
    ];

    return OptionPickerTile<int>(
      label: context.l10n.duplicateFinderTargetLabel,
      value: state.selectedTargetVolId,
      subtitle: state.selectedTargetVolId == -1
          ? (mountedList.length > 1
              ? context.l10n.duplicateFinderVaultsSelectedLabel(mountedList.length)
              : mountedList.first.displayName)
          : mountedList.firstWhere((c) => c.volId == state.selectedTargetVolId, orElse: () => mountedList.first).displayName,
      prefixIcon: Icons.lock_open_rounded,
      options: options,
      enabled: !state.isScanning,
      onChanged: (volId) =>
          ref.read(duplicateFinderProvider.notifier).setSelectedTargetVolId(volId),
    );
  }

  Widget _buildIdleIntroInfo(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.difference_rounded, color: cs.primary, size: AppIconSize.small),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.duplicateFinderIntroTitle,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      context.l10n.duplicateFinderIntroSubtitle,
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(
            context.l10n.duplicateFinderStagesDescription,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleActionCard(BuildContext context, DuplicateFinderState state) {
    final cs = context.colors;
    final textTheme = context.typography;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cleaning_services_rounded, size: 40, color: cs.primary),
          const SizedBox(height: 12),
          Text(
            'Ready to find duplicate files and reclaim storage across your encrypted containers.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _startScan(state),
            icon: const Icon(Icons.search_rounded, size: 18),
            label: Text(context.l10n.duplicateFinderStartScan),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleCard(BuildContext context, DuplicateFinderState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIdleIntroInfo(context),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => _startScan(state),
          icon: const Icon(Icons.search_rounded, size: 18),
          label: Text(context.l10n.duplicateFinderStartScan),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildScanProgressCard(BuildContext context, DuplicateFinderState state) {
    final cs = context.colors;
    final textTheme = context.typography;

    String stageLabel;
    switch (state.progress.stage) {
      case DuplicateScanStage.indexing:
        stageLabel = context.l10n.duplicateFinderScanningStage1;
        break;
      case DuplicateScanStage.partialHashing:
        stageLabel = context.l10n.duplicateFinderScanningStage2;
        break;
      case DuplicateScanStage.fullHashing:
        stageLabel = context.l10n.duplicateFinderScanningStage3;
        break;
      default:
        stageLabel = context.l10n.duplicateFinderScanningVaultFallback;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  stageLabel,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: state.progress.progressFraction,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          const SizedBox(height: 8),
          if (state.progress.currentFileName != null)
            Text(
              context.l10n.duplicateFinderProcessingFileLabel(state.progress.currentFileName!),
              style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4),
          Text(
            context.l10n.duplicateFinderScanStatsLabel(
              state.progress.totalFilesScanned,
              state.progress.duplicateGroupCount,
              formatBytes(state.progress.potentialSavedBytes),
            ),
            style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => ref.read(duplicateFinderProvider.notifier).cancelScan(),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(context.l10n.duplicateFinderCancelScan),
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDuplicatesCard(BuildContext context, DuplicateFinderState state) {
    return Column(
      children: [
        AppEmptyState(
          icon: Icons.check_circle_outline_rounded,
          title: context.l10n.duplicateFinderNoDuplicatesTitle,
          message: context.l10n.duplicateFinderNoDuplicatesMessage,
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => _startScan(state),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(context.l10n.duplicateFinderRescan),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    DuplicateFinderState state, {
    required bool isCompact,
  }) {
    final cs = context.colors;
    final textTheme = context.typography;
    final totalWaste = state.groups.fold<int>(0, (sum, g) => sum + g.totalWasteBytes);
    final totalDupFiles = state.groups.fold<int>(0, (sum, g) => sum + g.files.length);

    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.cleaning_services_rounded, color: cs.onPrimaryContainer, size: AppIconSize.small),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.duplicateFinderGroupsFoundLabel(state.groups.length),
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      context.l10n.duplicateFinderGroupsSummaryLabel(
                        totalDupFiles,
                        formatBytes(totalWaste),
                      ),
                      style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: context.l10n.duplicateFinderRescan,
                visualDensity: VisualDensity.compact,
                onPressed: () => _startScan(state),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: const Icon(Icons.auto_awesome_rounded, size: 14),
                label: Text(context.l10n.duplicateFinderSelectRedundant, style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () =>
                    ref.read(duplicateFinderProvider.notifier).autoSelectRedundantCopies(),
              ),
              ActionChip(
                avatar: const Icon(Icons.select_all_rounded, size: 14),
                label: Text(context.l10n.duplicateFinderSelectAll, style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () => ref.read(duplicateFinderProvider.notifier).selectAllFiles(),
              ),
              ActionChip(
                avatar: const Icon(Icons.deselect_rounded, size: 14),
                label: Text(context.l10n.deselectAll, style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () =>
                    ref.read(duplicateFinderProvider.notifier).deselectAllFiles(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final cs = context.colors;
    return TextField(
      enableIMEPersonalizedLearning: false,
      controller: _searchController,
      decoration: InputDecoration(
        hintText: context.l10n.duplicateFinderSearchHint,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: () => _searchController.clear(),
              )
            : null,
        filled: true,
        fillColor: cs.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }

  Widget _buildGroupTile(
    BuildContext context,
    DuplicateFinderState state,
    int groupIndex,
    DuplicateGroup group,
    bool showVaultBadge,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: cs.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: cs.tertiaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$groupIndex',
              style: textTheme.labelSmall?.copyWith(
                color: cs.onTertiaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            context.l10n.duplicateFinderGroupTitleLabel(
              groupIndex,
              formatBytes(group.sizeBytes),
              group.files.length,
            ),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            context.l10n.duplicateFinderRecoverableSpaceLabel(formatBytes(group.totalWasteBytes)),
            style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w500),
          ),
          children: group.files.asMap().entries.map((e) {
            final fileIndex = e.key;
            final item = e.value;
            final isChecked = state.selectedForDeletion[item.id] ?? false;
            final isOriginal = (fileIndex == 0 && !isChecked);

            return ContextMenuRegion(
              onOpen: (at) => _showFileMenu(at, item, isChecked),
              child: Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.25))),
              ),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 6, right: 10, top: 2, bottom: 2),
                leading: Checkbox(
                  value: isChecked,
                  visualDensity: VisualDensity.compact,
                  onChanged: (val) => ref
                      .read(duplicateFinderProvider.notifier)
                      .toggleFileSelection(item.id, val ?? false),
                ),
                title: Row(
                  children: [
                    Icon(
                      iconForFile(item.name),
                      size: AppIconSize.small,
                      color: colorForFile(item.name),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.relativePath,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: isChecked ? TextDecoration.lineThrough : null,
                          color: isChecked ? cs.onSurfaceVariant : cs.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(left: 26, top: 2),
                  child: Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildTagBadge(
                        context,
                        isOriginal
                            ? context.l10n.duplicateFinderOriginalLabel
                            : context.l10n.duplicateFinderDuplicateLabel,
                        isOriginal ? cs.primary : cs.tertiary,
                      ),
                      if (showVaultBadge)
                        _buildTagBadge(context, item.container.displayName, cs.secondary),
                      if (item.modifiedSecs > 0)
                        Text(
                          formatEntryDate(item.modifiedSecs),
                          style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  tooltip: context.l10n.duplicateFinderPreviewFileTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _previewFile(item),
                ),
              ),
            ));
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTagBadge(BuildContext context, String label, Color color) {
    final textTheme = context.typography;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, DuplicateFinderState state) {
    final cs = context.colors;
    final textTheme = context.typography;
    final selectedCount = state.selectedCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3))),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.duplicateFinderFilesSelectedLabel(selectedCount),
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.l10n.duplicateFinderBytesToBeFreedLabel(formatBytes(state.selectedBytesTotal)),
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: cs.error,
                foregroundColor: cs.onError,
                minimumSize: const Size(0, 44),
                shape: const StadiumBorder(),
              ),
              onPressed: () => _deleteSelected(state),
              icon: const Icon(Icons.delete_forever_rounded, size: 18),
              label: Text(context.l10n.duplicateFinderDeleteSelectedButton(selectedCount)),
            ),
          ],
        ),
      ),
    );
  }
}
