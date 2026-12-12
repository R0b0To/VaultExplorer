import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_book_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/core/theme/file_manager_skin_scope.dart';
import 'package:vaultexplorer/core/utils/local_storage_name.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/menus/context_menu_region.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/async_thumbnail.dart';
import 'package:vaultexplorer/data/models/external_storage_location.dart';
import 'package:vaultexplorer/data/models/home_section.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_settings.dart';
import 'package:vaultexplorer/data/models/vault_marks.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/data/services/thumbnail_settings_resolver.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_pins_bookmarks_controller.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/browser/models/file_category_presentation.dart';
import 'package:vaultexplorer/features/browser/widgets/book_cover_support.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_tab_strip.dart'
    show BrowserLocationIcon;
import 'package:vaultexplorer/features/dashboard/widgets/app_navigation_drawer.dart'
    show DriveUsageBar, driveFreeOfTotal;
import 'package:vaultexplorer/features/dashboard/widgets/home_arrange_sheet.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';

typedef HomeBookmarkOpenCallback =
    void Function(
      MountedContainer container,
      VaultBookmark bookmark, {
      required bool inNewTab,
    });

/// The body of the Home page, the screen the app opens on.
///
/// The user chooses which sections to show (Vaults, Storage, Bookmarks,
/// Categories) and in what order from the Home button in the side menu or
/// Appearance settings. Inline "Add a vault" and "Add storage location" tiles
/// are intentionally absent here and remain in the side menu / toolbar.
class HomeContentView extends ConsumerStatefulWidget {
  const HomeContentView({
    super.key,
    required this.vaults,
    this.hasVaults = true,
    this.isLoadingVaults = false,
    required this.onOpenLocalStorage,
    required this.onOpenStorageLocation,
    this.onOpenCategory,
    this.bookmarkContainers = const [],
    this.collapsedBookmarkGroupUris = const {},
    this.onToggleBookmarkGroup,
    this.onOpenBookmark,
    this.onManageBookmarks,
    this.canOpenBookmarkInNewTab = false,
    this.searching = false,
  });

  /// The vault list, already shrink-wrapped so it scrolls with the page.
  final Widget vaults;

  /// Whether [vaults] has rows (or filtered search results) to display.
  final bool hasVaults;
  final bool isLoadingVaults;

  final VoidCallback onOpenLocalStorage;
  final ValueChanged<ExternalStorageLocation> onOpenStorageLocation;

  /// Null where categories cannot open (no tab workspace to open them in):
  /// the block is then left out.
  final ValueChanged<FileCategory>? onOpenCategory;

  /// Containers whose bookmarks can be shown in the Home Bookmarks section
  /// (unlocked vaults, accessible local storage, and external storages).
  final List<MountedContainer> bookmarkContainers;
  final Set<String> collapsedBookmarkGroupUris;
  final ValueChanged<String>? onToggleBookmarkGroup;
  final HomeBookmarkOpenCallback? onOpenBookmark;
  final ValueChanged<MountedContainer>? onManageBookmarks;
  final bool canOpenBookmarkInNewTab;

  /// True while the search field filters the vaults. The page then shows only
  /// the matching vaults, so the filter result is not buried under the rest.
  final bool searching;

  @override
  ConsumerState<HomeContentView> createState() => _HomeContentViewState();

  /// Same icon choice as the side menu's storage rows.
  static IconData _iconForStorage(String path) {
    final lower = path.toLowerCase();
    if (lower.contains('cloud') ||
        lower.contains('drive') ||
        lower.contains('nextcloud') ||
        lower.contains('owncloud')) {
      return Icons.cloud_outlined;
    }
    if (lower.contains('primary') || lower.contains('emulated')) {
      return Icons.folder_special_rounded;
    }
    return PlatformFeatures.externalStorageIcon;
  }
}

class _HomeContentViewState extends ConsumerState<HomeContentView> {
  void _requestBookmarkLoads(List<MountedContainer> containers) {
    final pending = [
      for (final c in containers)
        if (!ref
            .read(fileBrowserPinsBookmarksProvider(c.volId).notifier)
            .isLoaded)
          c,
    ];
    if (pending.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final container in pending) {
        ref
            .read(fileBrowserPinsBookmarksProvider(container.volId).notifier)
            .ensureLoaded(container);
      }
    });
  }

  List<({MountedContainer container, List<VaultBookmark> bookmarks})>
  _collectBookmarkGroups() {
    final containers = widget.bookmarkContainers;
    _requestBookmarkLoads(containers);
    final groups = <({MountedContainer container, List<VaultBookmark> bookmarks})>[];
    for (final container in containers) {
      final marks = ref.watch(fileBrowserPinsBookmarksProvider(container.volId));
      if (marks.bookmarks.isNotEmpty) {
        groups.add((container: container, bookmarks: marks.bookmarks));
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.searching) {
      return ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 120),
        children: [widget.vaults],
      );
    }

    final settings = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings),
    );
    final externalStorages = ref.watch(externalStorageLocationsProvider);

    final sectionOrder = HomeSection.orderedFrom(settings.homeSectionOrder);
    final hiddenSections = settings.hiddenHomeSections.toSet();

    final hiddenCategories = settings.hiddenCategoryShortcuts.toSet();
    final categories = [
      for (final c in FileCategory.orderedFrom(settings.categoryShortcutOrder))
        if (!hiddenCategories.contains(c.storageKey)) c,
    ];
    final showCategories =
        widget.onOpenCategory != null && categories.isNotEmpty;

    // Beside a docked sidebar, which already lists the storages and the
    // bookmarks, Home leaves them out and keeps what the sidebar does not do as
    // well (the vault cards, the category tiles). They stay if nothing else
    // would be left on the page.
    final hasOtherSections =
        (!hiddenSections.contains(HomeSection.vaults.storageKey) &&
            widget.hasVaults) ||
        (!hiddenSections.contains(HomeSection.categories.storageKey) &&
            showCategories);
    final sidebarHasIt = DockedSidebarScope.of(context) && hasOtherSections;
    final skipStorage = sidebarHasIt && settings.showStorageLocationsInDrawer;
    final skipBookmarks = sidebarHasIt;

    final bookmarksEnabled =
        !hiddenSections.contains(HomeSection.bookmarks.storageKey) &&
        !skipBookmarks;
    final bookmarkGroups =
        bookmarksEnabled && widget.bookmarkContainers.isNotEmpty
        ? _collectBookmarkGroups()
        : const <({MountedContainer container, List<VaultBookmark> bookmarks})>[];

    final sectionWidgets = <Widget>[];
    for (final section in sectionOrder) {
      if (hiddenSections.contains(section.storageKey)) continue;
      switch (section) {
        case HomeSection.vaults:
          if (!widget.hasVaults) continue;
          sectionWidgets.add(
            KeyedSubtree(
              key: const ValueKey('home_section_vaults'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeSectionHeader(title: l10n.vaultsSectionTitle),
                  widget.vaults,
                ],
              ),
            ),
          );
        case HomeSection.storage:
          if (skipStorage) continue;
          sectionWidgets.add(
            KeyedSubtree(
              key: const ValueKey('home_section_storage'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeSectionHeader(title: l10n.storageLocationsTitle),
                  _HomeTileGrid(
                    children: [
                      _HomeTile(
                        key: const ValueKey('home_storage_local'),
                        icon: PlatformFeatures.localStorageIcon,
                        title: localStorageDisplayName(
                          l10n.localStorageCardTitle,
                        ),
                        subtitle: localStorageHomePath(),
                        onTap: widget.onOpenLocalStorage,
                      ),
                      for (final loc in externalStorages)
                        _HomeTile(
                          key: ValueKey('home_storage_${loc.volId}'),
                          icon: HomeContentView._iconForStorage(loc.path),
                          title: loc.displayName,
                          subtitle:
                              (loc.freeBytes != null && loc.totalBytes != null)
                              ? driveFreeOfTotal(loc.freeBytes!, loc.totalBytes!)
                              : null,
                          usedFraction: loc.usedFraction,
                          onTap: () => widget.onOpenStorageLocation(loc),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        case HomeSection.bookmarks:
          if (bookmarkGroups.isEmpty) continue;
          sectionWidgets.add(
            KeyedSubtree(
              key: const ValueKey('home_section_bookmarks'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeSectionHeader(title: l10n.drawerBookmarksSectionTitle),
                  for (final group in bookmarkGroups)
                    _HomeBookmarksGroup(
                      container: group.container,
                      bookmarks: group.bookmarks,
                      collapsed: widget.collapsedBookmarkGroupUris.contains(
                        group.container.uri,
                      ),
                      canOpenInNewTab: widget.canOpenBookmarkInNewTab,
                      onToggleCollapsed: () =>
                          widget.onToggleBookmarkGroup?.call(
                            group.container.uri,
                          ),
                      onOpenBookmark: (bookmark, {required bool inNewTab}) =>
                          widget.onOpenBookmark?.call(
                            group.container,
                            bookmark,
                            inNewTab: inNewTab,
                          ),
                      onManage: widget.onManageBookmarks == null
                          ? null
                          : () => widget.onManageBookmarks!(group.container),
                    ),
                ],
              ),
            ),
          );
        case HomeSection.categories:
          if (!showCategories) continue;
          sectionWidgets.add(
            KeyedSubtree(
              key: const ValueKey('home_section_categories'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeSectionHeader(title: l10n.categoriesSectionTitle),
                  _HomeTileGrid(
                    minTileWidth: 150,
                    children: [
                      for (final category in categories)
                        _HomeTile(
                          key: ValueKey(
                            'home_category_${category.storageKey}',
                          ),
                          icon: category.icon,
                          title: category.label(l10n),
                          onTap: () => widget.onOpenCategory!(category),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
      }
    }

    if (sectionWidgets.isEmpty) {
      if (widget.isLoadingVaults &&
          !hiddenSections.contains(HomeSection.vaults.storageKey)) {
        return const SizedBox.shrink();
      }
      return _buildEmptyState(context, hiddenSections, showCategories);
    }

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 120),
      children: sectionWidgets,
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    Set<String> hiddenSections,
    bool showCategories,
  ) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final vaultsEnabled =
        !hiddenSections.contains(HomeSection.vaults.storageKey);
    final storageEnabled =
        !hiddenSections.contains(HomeSection.storage.storageKey);
    final bookmarksEnabled =
        !hiddenSections.contains(HomeSection.bookmarks.storageKey);
    final categoriesShown =
        !hiddenSections.contains(HomeSection.categories.storageKey) &&
        showCategories;

    final nothingConfigured =
        !vaultsEnabled &&
        !storageEnabled &&
        !bookmarksEnabled &&
        !categoriesShown;

    if (nothingConfigured) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.space_dashboard_outlined,
                  size: 48,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.homeAllSectionsHiddenTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.homeAllSectionsHiddenMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: () => showHomeArrangeSheet(context),
                  child: Text(l10n.homeArrangeTitle),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (vaultsEnabled && !widget.hasVaults) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 48,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.noContainersYetTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.dashboardEmptyStateMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmarks_outlined,
              size: 48,
              color: cs.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeBookmarksEmptyMessage,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBookmarksGroup extends ConsumerWidget {
  const _HomeBookmarksGroup({
    required this.container,
    required this.bookmarks,
    required this.collapsed,
    required this.canOpenInNewTab,
    required this.onToggleCollapsed,
    required this.onOpenBookmark,
    this.onManage,
  });

  final MountedContainer container;
  final List<VaultBookmark> bookmarks;
  final bool collapsed;
  final bool canOpenInNewTab;
  final VoidCallback onToggleCollapsed;
  final void Function(VaultBookmark bookmark, {required bool inNewTab})
  onOpenBookmark;
  final VoidCallback? onManage;

  static bool _showsCover(VaultBookmark bookmark) =>
      !bookmark.isDir && isBookWithCover(bookmark.name);

  ThumbnailSettings? _coverSettingsFor(WidgetRef ref) {
    final state = ref.watch(
      fileManagerToolbarSettingsProvider(
        container.isLocalStorage ? null : container.uri,
      ),
    );
    if (state.loading) return null;
    return resolveThumbnailSettings(
      config: state.config,
      isLocalStorage: container.isLocalStorage,
      record: state.record,
    );
  }

  void _showBookmarkMenu(
    BuildContext tileContext,
    WidgetRef ref,
    VaultBookmark bookmark, {
    Offset? at,
  }) {
    HapticFeedback.mediumImpact();
    final cs = Theme.of(tileContext).colorScheme;
    final overlay =
        Overlay.of(tileContext).context.findRenderObject() as RenderBox?;
    final box = tileContext.findRenderObject() as RenderBox?;
    if (overlay == null || box == null) return;
    final position = at ?? box.localToGlobal(box.size.center(Offset.zero));
    final notifier = ref.read(
      fileBrowserPinsBookmarksProvider(container.volId).notifier,
    );
    showMenu<String>(
      context: tileContext,
      position: RelativeRect.fromRect(
        position & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        if (canOpenInNewTab)
          PopupMenuItem(
            value: 'new_tab',
            child: Row(
              children: [
                Icon(Icons.tab_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(tileContext.l10n.browserTabOpenInNewTab),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'remove',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 20, color: cs.error),
              const SizedBox(width: 12),
              Text(
                tileContext.l10n.removeFromBookmarks,
                style: TextStyle(color: cs.error),
              ),
            ],
          ),
        ),
      ],
    ).then((action) {
      if (action == 'remove') {
        notifier.removeBookmark(container, bookmark.path);
      } else if (action == 'new_tab' && tileContext.mounted) {
        onOpenBookmark(bookmark, inNewTab: true);
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final skin = FileManagerSkinScope.of(context);
    final coverSettings = !collapsed && bookmarks.any(_showsCover)
        ? _coverSettingsFor(ref)
        : null;

    return Padding(
      key: ValueKey('home_bookmarks_${container.volId}'),
      padding: EdgeInsets.fromLTRB(16, 4, 16, collapsed ? 8 : 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContextMenuRegion(
            onOpen: onManage == null ? null : (_) => onManage!(),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onToggleCollapsed,
                onLongPress: touchOnlyLongPress(onManage),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        collapsed
                            ? Icons.chevron_right_rounded
                            : Icons.expand_more_rounded,
                        size: 20,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      BrowserLocationIcon(
                        container: container,
                        color: cs.onSurfaceVariant,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          container.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: cs.outlineVariant.withValues(alpha: 0.3),
          ),
          if (!collapsed) ...[
            const SizedBox(height: 10),
            _HomeTileGrid(
              minTileWidth: 155,
              sidePadding: 0,
              gap: 12,
              children: [
                for (final bookmark in bookmarks)
                  Builder(
                    builder: (tileContext) {
                      final isDir = bookmark.isDir;
                      final name = bookmark.name;
                      final iconColor = isDir
                          ? skin.folderIconColor(cs)
                          : skin.fileIconColor(cs, name);
                      final rawIcon = Icon(
                        isDir ? skin.folderIcon : skin.fileIcon(name),
                        size: 19,
                        color: iconColor,
                      );
                      final badgeIcon = DecoratedBox(
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Center(child: rawIcon),
                        ),
                      );
                      final leading =
                          coverSettings != null && _showsCover(bookmark)
                          ? _HomeBookCover(
                              container: container,
                              filePath: bookmark.path,
                              settings: coverSettings,
                              fallback: badgeIcon,
                            )
                          : badgeIcon;
                      return _HomeTile(
                        key: ValueKey(
                          'home_bookmark_${container.volId}_${bookmark.path}',
                        ),
                        leading: leading,
                        title: name,
                        subtitle: bookmark.parentPath.isEmpty
                            ? null
                            : bookmark.parentPath,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        minHeight: 54,
                        onTap: () =>
                            onOpenBookmark(bookmark, inNewTab: false),
                        onLongPress: touchOnlyLongPress(
                          () => _showBookmarkMenu(
                            tileContext,
                            ref,
                            bookmark,
                          ),
                        ),
                        onSecondaryTap: (pos) => _showBookmarkMenu(
                          tileContext,
                          ref,
                          bookmark,
                          at: pos,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeBookCover extends ConsumerWidget {
  static const double _width = 26;
  static const double _height = 36;

  const _HomeBookCover({
    required this.container,
    required this.filePath,
    required this.settings,
    required this.fallback,
  });

  final MountedContainer container;
  final String filePath;
  final ThumbnailSettings settings;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final thumbnailCache = ref.read(thumbnailCacheServiceProvider);
    final bookApi = ref.read(vaultBookApiProvider);
    final quality = settings.quality;
    final cacheMode = settings.cacheMode;

    final icon = SizedBox(
      width: _width,
      height: _height,
      child: Align(alignment: Alignment.centerLeft, child: fallback),
    );

    return SizedBox(
      width: _width,
      height: _height,
      child: AsyncThumbnail(
        key: ValueKey('home_book:$filePath'),
        container: container,
        filePath: filePath,
        cache: ThumbnailConcurrency.inFlightThumbnails,
        limiter: ThumbnailConcurrency.imageLimiter,
        quality: quality,
        fetchFn: (c, p) async => (await loadBookCoverThumbnail(
          thumbnailCache: thumbnailCache,
          bookApi: bookApi,
          container: c,
          path: p,
          mode: cacheMode,
          quality: quality,
        )).bytes,
        debounce: const Duration(milliseconds: 100),
        syncLookup: () => thumbnailCache.peekMemory(container, filePath, quality),
        cacheHeight: quality.scaledSize(180),
        imageBuilder: (context, bytes, cacheHeight) => ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
                width: 0.5,
              ),
            ),
            child: Image.memory(
              bytes,
              width: _width,
              height: _height,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheHeight: cacheHeight,
              errorBuilder: (_, _, _) => icon,
            ),
          ),
        ),
        loadingBuilder: (context) => icon,
        errorBuilder: (context) => icon,
      ),
    );
  }
}

/// Small caps title of a block, in the style of the side menu's CATEGORIES.
class _HomeSectionHeader extends StatelessWidget {
  const _HomeSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// Lays tiles out in equal-width columns, stretching every card in a row to
/// match the tallest card in that row.
class _HomeTileGrid extends StatelessWidget {
  const _HomeTileGrid({
    required this.children,
    this.minTileWidth = 280,
    this.sidePadding = 16,
    this.gap = 12,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double sidePadding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sidePadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit = ((constraints.maxWidth + gap) / (minTileWidth + gap))
              .floor();
          final columns = math.max(1, math.min(6, fit));
          final tileWidth =
              (constraints.maxWidth - gap * (columns - 1)) / columns;
          if (columns == 1) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: gap),
                  children[i],
                ],
              ],
            );
          }

          final rows = <Widget>[];
          for (var start = 0; start < children.length; start += columns) {
            if (start > 0) rows.add(SizedBox(height: gap));
            final end = math.min(start + columns, children.length);
            final rowChildren = <Widget>[];
            for (var i = start; i < end; i++) {
              if (i > start) rowChildren.add(SizedBox(width: gap));
              rowChildren.add(SizedBox(width: tileWidth, child: children[i]));
            }
            rows.add(
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rowChildren,
                ),
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        },
      ),
    );
  }
}

void _ignoreSecondaryTap(Offset globalPosition) {}

/// One tappable card of the Home page: an icon or widget, a name, an optional
/// line of detail and an optional usage bar.
class _HomeTile extends StatelessWidget {
  const _HomeTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    required this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.subtitle,
    this.usedFraction,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
    this.minHeight,
  }) : assert(icon != null || leading != null);

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final double? usedFraction;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final void Function(Offset globalPosition)? onSecondaryTap;
  final EdgeInsetsGeometry contentPadding;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ContextMenuRegion(
      // A tile without a menu of its own still takes the right-click, so the
      // page's own menu (add a vault) does not open on top of a tile.
      onOpen: onSecondaryTap ?? _ignoreSecondaryTap,
      child: Material(
        color: cs.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight ?? 0),
            child: Padding(
              padding: contentPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      leading ?? Icon(icon, color: cs.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall?.copyWith(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (usedFraction != null)
                    DriveUsageBar(fraction: usedFraction!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}