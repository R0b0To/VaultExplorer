import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/data/models/grid_aspect_ratio.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/thumbnail_settings_resolver.dart';
import 'package:vaultexplorer/features/browser/widgets/file_grid_view.dart';
import 'package:vaultexplorer/features/browser/widgets/file_list_view.dart';
import 'package:vaultexplorer/features/browser/widgets/file_masonry_view.dart';
import 'package:vaultexplorer/features/browser/widgets/picker_selection_scope.dart';

/// Pinch-adjusted sizes, held by the picker so they survive opening another
/// folder. Deliberately separate from the file browser's saved sizes.
class VaultPickerZoom {
  double? listZoom;
  final Map<bool, int> gridColumns = {};
  final Map<bool, int> masonryColumns = {};
}

/// One folder of a picker, drawn with the file browser's own views so it has
/// the same thumbnails, layouts and gestures.
class VaultPickerEntriesView extends StatelessWidget {
  final MountedContainer container;
  final String currentPath;
  final List<RawEntry> entries;

  final FileManagerToolbarConfig config;

  /// The vault's own record (null for Local Storage). Its thumbnail cache
  /// policy applies here, so it must be loaded before this is built.
  final ContainerRecord? record;
  final BrowserLayoutMode layoutMode;
  final GridAspectRatio gridAspectRatio;
  final VaultPickerZoom zoom;

  /// Null when the picker only navigates (folder pickers).
  final Set<RawEntry>? selected;
  final ValueChanged<RawEntry> onDirTap;
  final ValueChanged<RawEntry> onFileTap;
  final ValueChanged<Set<RawEntry>> onSelectionChanged;

  const VaultPickerEntriesView({
    super.key,
    required this.container,
    required this.currentPath,
    required this.entries,
    required this.config,
    required this.record,
    required this.layoutMode,
    required this.gridAspectRatio,
    required this.zoom,
    required this.selected,
    required this.onDirTap,
    required this.onFileTap,
    required this.onSelectionChanged,
  });

  static const double _bottomGap = 12;

  @override
  Widget build(BuildContext context) {
    final thumbs = resolveThumbnailSettings(
      config: config,
      isLocalStorage: container.isLocalStorage,
      record: record,
    );
    final landscape = context.screen.useLandscapeLayout;
    final selecting = selected != null;
    final selectedItems = selected ?? const <RawEntry>{};
    // A long press is range selection, which the views handle themselves.
    void ignoreLongPress(RawEntry _) {}

    final view = switch (layoutMode) {
      BrowserLayoutMode.grid => FileGridView(
        container: container,
        items: entries,
        currentDirPath: currentPath,
        isSelectionMode: selecting,
        selectedItems: selectedItems,
        thumbnailCacheMode: thumbs.cacheMode,
        thumbnailQuality: thumbs.quality,
        cornerRadius: config.gridCornerStyle.radius,
        spacing: config.gridSpacing.toDouble(),
        longFileNameMode: config.longFileNameDisplayMode,
        gridAspectRatio: gridAspectRatio,
        initialColumns:
            zoom.gridColumns[landscape] ??
            (landscape
                ? config.gridColumnsLandscape
                : config.gridColumnsPortrait),
        onColumnCountChanged: (n) => zoom.gridColumns[landscape] = n,
        showItemActionsMenu: false,
        bottomClearance: _bottomGap,
        onDirTap: onDirTap,
        onFileTap: onFileTap,
        onItemLongPress: ignoreLongPress,
        onSelectionChanged: onSelectionChanged,
      ),
      BrowserLayoutMode.masonry => FileMasonryView(
        container: container,
        items: entries,
        currentDirPath: currentPath,
        isSelectionMode: selecting,
        selectedItems: selectedItems,
        thumbnailCacheMode: thumbs.cacheMode,
        thumbnailQuality: thumbs.quality,
        masonryStyle: config.masonryStyle,
        cornerRadius: config.gridCornerStyle.radius,
        spacing: config.gridSpacing.toDouble(),
        longFileNameMode: config.longFileNameDisplayMode,
        initialColumns:
            zoom.masonryColumns[landscape] ??
            (landscape
                ? config.masonryColumnsLandscape
                : config.masonryColumnsPortrait),
        onColumnCountChanged: (n) => zoom.masonryColumns[landscape] = n,
        showItemActionsMenu: false,
        bottomClearance: _bottomGap,
        onDirTap: onDirTap,
        onFileTap: onFileTap,
        onItemLongPress: ignoreLongPress,
        onSelectionChanged: onSelectionChanged,
      ),
      BrowserLayoutMode.list ||
      BrowserLayoutMode.detailed ||
      BrowserLayoutMode.compact => FileListView(
        container: container,
        items: entries,
        currentDirPath: currentPath,
        isSelectionMode: selecting,
        selectedItems: selectedItems,
        thumbnailCacheMode: thumbs.cacheMode,
        thumbnailQuality: thumbs.quality,
        showThumbnails: config.showListThumbnails,
        isCompact: layoutMode == BrowserLayoutMode.compact,
        isDetailed: layoutMode == BrowserLayoutMode.detailed,
        detailColumns: config.visibleDetailColumns,
        detailColumnWidths: config.detailColumnWidths,
        longFileNameMode: config.longFileNameDisplayMode,
        initialZoomLevel: zoom.listZoom ?? config.listZoomLevel,
        onZoomLevelChanged: (z) => zoom.listZoom = z,
        showItemActionsMenu: false,
        bottomClearance: _bottomGap,
        onDirTap: onDirTap,
        onFileTap: onFileTap,
        onItemLongPress: ignoreLongPress,
        onSelectionChanged: onSelectionChanged,
      ),
    };

    // No hero flights: the browser underneath may show the same files.
    return HeroMode(enabled: false, child: PickerSelectionScope(child: view));
  }
}
