import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/sort_mixin.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/data/models/grid_aspect_ratio.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/browser/file_browser_screen.dart' show PathSegment;
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/layout_mode_menu_button.dart';
import 'package:vaultexplorer/features/browser/widgets/sort_menu_button.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';
import 'package:vaultexplorer/features/vault_picker/vault_browser_sheet_controller.dart';
import 'package:vaultexplorer/features/vault_picker/vault_picker_entries.dart';
import 'package:vaultexplorer/features/vault_picker/vault_picker_entries_view.dart';

/// A vault's record, read afresh for each picker. It carries the vault's own
/// thumbnail policy, and a copy cached elsewhere can predate a change to it.
final _vaultRecordProvider = FutureProvider.autoDispose
    .family<ContainerRecord?, String>(
      (ref, uri) async =>
          (await ref.read(containerRepositoryProvider).loadAll())[uri],
    );

/// Multi-select wiring for a picker that chooses files. Folders are never
/// selectable; tapping one always opens it.
class VaultPickerSelection {
  final bool Function(RawEntry file) isSelected;

  /// Of [files] (entries of the open folder), exactly those in [selected]
  /// are now chosen. Files not listed in [files] are left as they were.
  final void Function(List<RawEntry> files, Set<RawEntry> selected) onChanged;

  const VaultPickerSelection({
    required this.isSelected,
    required this.onChanged,
  });
}

class VaultBrowserScaffold extends ConsumerStatefulWidget {
  final VaultBrowserParams params;
  final String Function(BuildContext context, MountedContainer selectedContainer) appBarTitle;
  final String Function(BuildContext context) emptyMessage;
  final Widget Function(BuildContext context) buildBottomBar;
  final List<Widget> Function(BuildContext context)? actions;

  /// Set to pick files. Null makes this a folder picker, listing only folders.
  final VaultPickerSelection? selection;

  /// Hide the built-in storage selector row when storage is chosen on a
  /// separate screen before browsing.
  final bool showStorageSelector;

  /// Optional root-level back behavior. When provided, both the app-bar back
  /// button and system back return to the caller's previous picker step.
  final VoidCallback? onRootBack;

  /// Optional label and subtitle builders for the built-in storage selector.
  final String Function(BuildContext context)? selectorLabel;
  final String? Function(BuildContext context, MountedContainer container)?
      containerSubtitle;

  /// Optional wrap around the app bar title widget -- e.g.
  /// `(title) => HiddenVaultTrigger(child: title)`, the way
  /// `FileBrowserScreen`'s identically-named parameter is already used
  /// from `DecoyFileManagerScreen`. Left `null` (identity, title
  /// unchanged) by every caller except `VaultFolderPickerSheet`'s use
  /// from the decoy share flow -- see `decoy_share_import_flow.dart`.
  final Widget Function(Widget title)? wrapAppBarTitle;

  const VaultBrowserScaffold({
    super.key,
    required this.params,
    required this.appBarTitle,
    required this.emptyMessage,
    required this.buildBottomBar,
    this.actions,
    this.selection,
    this.showStorageSelector = true,
    this.onRootBack,
    this.wrapAppBarTitle,
    this.selectorLabel,
    this.containerSubtitle,
  });

  @override
  ConsumerState<VaultBrowserScaffold> createState() =>
      _VaultBrowserScaffoldState();
}

class _VaultBrowserScaffoldState extends ConsumerState<VaultBrowserScaffold> {
  final _searchController = TextEditingController();
  final _zoom = VaultPickerZoom();
  bool _searching = false;
  SortBy _sortBy = SortBy.name;
  bool _sortAscending = true;
  GridAspectRatio? _gridAspectRatio;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeSearch() {
    if (!_searching) return;
    setState(() {
      _searching = false;
      _searchController.clear();
    });
  }

  void _changeSort(SortBy field) => setState(() {
    _sortAscending = field == _sortBy ? !_sortAscending : true;
    _sortBy = field;
  });

  @override
  Widget build(BuildContext context) {
    final provider = vaultBrowserControllerProvider(widget.params);
    // A search belongs to the folder it was typed in.
    ref.listen(
      provider.select((s) => '${s.selectedContainer.volId}:${s.currentPath}'),
      (_, _) => _closeSearch(),
    );
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final cs = Theme.of(context).colorScheme;

    final container = state.selectedContainer;
    final settingsProvider = fileManagerToolbarSettingsProvider(
      container.isLocalStorage ? null : container.uri,
    );
    final settings = ref.watch(settingsProvider);
    // Local Storage has no record, and the decoy must not read vault records.
    final AsyncValue<ContainerRecord?> record = container.isLocalStorage
        ? const AsyncData(null)
        : ref.watch(_vaultRecordProvider(container.uri));
    final defaultLayout = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.defaultLayoutMode),
    );
    final config = settings.config;
    // Once a layout is chosen in a picker it sticks for pickers. Until then,
    // show the folder the way the file browser would.
    final layoutMode =
        BrowserLayoutMode.fromJson(config.pickerLayoutMode) ??
        (config.rememberPerFolderLayout
            ? BrowserLayoutMode.fromJson(
                config.folderLayoutModes[FileManagerToolbarConfig.folderKey(
                  container.uri,
                  state.currentPath,
                )],
              )
            : null) ??
        defaultLayout;
    final aspectRatio =
        _gridAspectRatio ??
        config.getGridAspectRatioForFolder(container.uri, state.currentPath);

    final selection = widget.selection;
    final query = _searchController.text;
    final entries = pickerEntries(
      state.rawEntries,
      foldersOnly: selection == null,
      query: query,
      sortBy: _sortBy,
      sortAscending: _sortAscending,
    );
    final files = entries.where((e) => !e.isDir).toList();
    final selected = selection == null
        ? null
        : files.where(selection.isSelected).toSet();
    // Nothing is drawn until the vault's thumbnail policy is known.
    final loading = state.loading || settings.loading || !record.hasValue;

    final segments = state.pathStack.asMap().entries.map((e) {
      final label = e.key == 0
          ? context.l10n.vaultBrowserRootFolderLabel
          : e.value.split('/').last;
      return PathSegment(label, e.value);
    }).toList();

    final titleText = Text(
      widget.appBarTitle(context, container),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    );

    final atRoot = state.pathStack.length <= 1;
    final showBackLeading = !atRoot || widget.onRootBack != null;
    final canPop =
        !_searching &&
        (PlatformFeatures.isDesktop || (atRoot && widget.onRootBack == null));

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        if (_searching) {
          _closeSearch();
        } else if (!atRoot) {
          notifier.navigateUp();
        } else {
          widget.onRootBack?.call();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: widget.wrapAppBarTitle?.call(titleText) ?? titleText,
          actions: [
            ...?widget.actions?.call(context),
            if (showBackLeading)
              IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: context.l10n.close,
                onPressed: () => Navigator.pop(context),
              ),
          ],
          leading: IconButton(
            icon: Icon(
              showBackLeading
                  ? Icons.arrow_back_rounded
                  : Icons.close_rounded,
            ),
            tooltip: showBackLeading ? null : context.l10n.close,
            onPressed: !atRoot
                ? notifier.navigateUp
                : widget.onRootBack ?? () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            if (widget.showStorageSelector &&
                widget.params.mountedContainers.length > 1)
              Container(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                color: cs.surfaceContainerLow,
                child: _buildVaultSelector(context, state, notifier),
              ),
            BreadcrumbBar(
              stack: segments,
              onTap: notifier.jumpTo,
              rootLabel: container.displayName,
              rootIcon: breadcrumbRootIconFor(container),
            ),
            _buildViewBar(
              context,
              files: files,
              selected: selected,
              layoutMode: layoutMode,
              aspectRatio: aspectRatio,
              // Saving before the config has loaded would overwrite it.
              onLayoutChanged: settings.loading
                  ? null
                  : (mode) => ref
                        .read(settingsProvider.notifier)
                        .setPickerLayoutMode(mode.toJson()),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : entries.isEmpty
                  ? _buildEmpty(context, query.trim())
                  : VaultPickerEntriesView(
                      // Each folder keeps its own scroll position.
                      key: PageStorageKey(
                        'vault_picker:${container.volId}:${state.currentPath}',
                      ),
                      container: container,
                      currentPath: state.currentPath,
                      entries: entries,
                      config: config,
                      record: record.value,
                      layoutMode: layoutMode,
                      gridAspectRatio: aspectRatio,
                      zoom: _zoom,
                      selected: selected,
                      onDirTap: (e) => notifier.navigateToFolder(e.name),
                      onFileTap: (e) => selection?.onChanged([e], {
                        if (!selection.isSelected(e)) e,
                      }),
                      // Range selection can sweep over folders; drop them.
                      onSelectionChanged: (next) => selection?.onChanged(
                        files,
                        next.where((e) => !e.isDir).toSet(),
                      ),
                    ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: SafeArea(child: widget.buildBottomBar(context)),
        ),
      ),
    );
  }

  /// Select all on the left; search, sort and layout on the right. Searching
  /// takes over the whole row.
  Widget _buildViewBar(
    BuildContext context, {
    required List<RawEntry> files,
    required Set<RawEntry>? selected,
    required BrowserLayoutMode layoutMode,
    required GridAspectRatio aspectRatio,
    required ValueChanged<BrowserLayoutMode>? onLayoutChanged,
  }) {
    final l10n = context.l10n;
    if (_searching) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            isDense: true,
            hintText: l10n.searchInThisFolderHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l10n.clear,
              onPressed: _closeSearch,
            ),
          ),
        ),
      );
    }
    final allSelected =
        selected != null && files.isNotEmpty && selected.length == files.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: selected == null || files.isEmpty
                ? const SizedBox.shrink()
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => widget.selection!.onChanged(
                        files,
                        allSelected ? const {} : files.toSet(),
                      ),
                      icon: Icon(
                        allSelected
                            ? Icons.deselect_rounded
                            : Icons.select_all_rounded,
                      ),
                      label: Text(
                        allSelected ? l10n.deselectAll : l10n.selectAll,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
          ),
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: l10n.search,
            onPressed: () => setState(() => _searching = true),
          ),
          SortMenuButton(
            sortBy: _sortBy,
            sortAscending: _sortAscending,
            onSortChanged: _changeSort,
          ),
          if (onLayoutChanged != null)
            LayoutModeMenuButton(
              layoutMode: layoutMode,
              onLayoutModeChanged: onLayoutChanged,
              gridAspectRatio: aspectRatio,
              onGridAspectRatioChanged: (ratio) =>
                  setState(() => _gridAspectRatio = ratio),
            ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, String query) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              query.isEmpty
                  ? Icons.folder_open_rounded
                  : Icons.search_off_rounded,
              size: 48,
              color: cs.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              query.isEmpty
                  ? widget.emptyMessage(context)
                  : context.l10n.noResultsForQueryMessage(query),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Only ever called (see `build` above) when there's more than one
  /// container to choose between -- a single-container caller (the decoy
  /// share flow's local-storage pseudo-container, or `ShareDestinationSheet`
  /// once a specific vault's already been chosen) skips this row
  /// entirely rather than showing a picker with nothing to pick.
  Widget _buildVaultSelector(
    BuildContext context,
    VaultBrowserState state,
    VaultBrowserController notifier,
  ) {
    return Material(
      color: Colors.transparent,
      child: OptionPickerTile<int>(
        label: widget.selectorLabel?.call(context) ??
            context.l10n.vaultLabel,
        value: state.selectedContainer.volId,
        subtitle: state.selectedContainer.displayName,
        prefixIcon: Icons.folder_special_rounded,
        options: widget.params.mountedContainers
            .map(
              (c) => SelectOption(
                value: c.volId,
                label: c.displayName,
                subtitle: widget.containerSubtitle?.call(context, c),
              ),
            )
            .toList(),
        onChanged: (volId) {
          final container = widget.params.mountedContainers.firstWhere(
            (c) => c.volId == volId,
            orElse: () => widget.params.mountedContainers.first,
          );
          notifier.switchVault(container);
        },
      ),
    );
  }
}
