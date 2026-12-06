import 'package:vaultexplorer/core/utils/local_storage_name.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/inputs/compact_switch_list_tile.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/grid_aspect_ratio.dart';
import 'package:vaultexplorer/data/models/grid_corner_style.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/core/widgets/inputs/slider_setting_tile.dart';
import 'package:vaultexplorer/core/widgets/inputs/thumbnail_settings_tiles.dart';
import 'package:vaultexplorer/data/models/long_file_name_display_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/features/decoy/local/decoy_local_repository.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_pins_bookmarks_controller.dart';
import 'package:vaultexplorer/data/models/playlist_transition_effect.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/media_viewer_toolbar_settings_screen.dart';
import 'package:vaultexplorer/features/settings/file_manager_item_actions_screen.dart';
import 'package:vaultexplorer/features/settings/file_manager_skin_screen.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';
import 'package:vaultexplorer/features/settings/widgets/new_tab_behavior_section.dart';
import 'package:vaultexplorer/features/settings/widgets/tab_swipe_gestures_section.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/browser/gallery/filter/vault_gallery_meta_storage.dart';
import 'package:vaultexplorer/features/library/controllers/library_providers.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_page_modal.dart';

class FileManagerToolbarSettingsScreen extends ConsumerWidget {
  final String? containerUri;

  /// Holds no vault-related options (the app-wide vault thumbnail default and
  /// its "reset all vaults" action live in App settings), so the decoy file
  /// manager can open this same screen without exposing anything about vaults.

  /// The current container, for bookmark and Local Storage cache actions.
  /// Null for the app-wide settings page.
  final MountedContainer? container;

  /// True when shown in the detail pane of the App settings layout, where the
  /// column is left-aligned under the sidebar. Everywhere else (a page of its
  /// own, a modal card) it is the single centred column the other settings
  /// pages use.
  final bool embedded;

  /// Adds a close button to the app bar, for the desktop modal card, which has
  /// no back arrow because this page is the card's first page.
  final VoidCallback? onClose;

  const FileManagerToolbarSettingsScreen({
    super.key,
    this.containerUri,
    this.container,
    this.embedded = false,
    this.onClose,
  });

  /// Opens the file manager settings the way App settings opens on desktop: a
  /// centred modal card over the file manager. On mobile or in a narrow window
  /// it is a full-screen page, as before.
  static Future<void> show(
    BuildContext context, {
    String? containerUri,
    MountedContainer? container,
  }) {
    return showDesktopPageModal(
      context,
      builder: (_, close) => SkinAreaScope(
        area: SkinArea.settings,
        child: FileManagerToolbarSettingsScreen(
          containerUri: containerUri,
          container: container,
          onClose: close,
        ),
      ),
    );
  }

  static String _layoutModeLabel(
    BrowserLayoutMode mode,
    AppLocalizations l10n,
  ) {
    switch (mode) {
      case BrowserLayoutMode.list:
        return l10n.layoutModeColumnedList;
      case BrowserLayoutMode.detailed:
        return l10n.layoutModeDetailedList;
      case BrowserLayoutMode.compact:
        return l10n.layoutModeCompactList;
      case BrowserLayoutMode.grid:
        return l10n.layoutModeGalleryGrid;
      case BrowserLayoutMode.masonry:
        return l10n.layoutModeMasonry;
    }
  }

  Future<MountedContainer> _resolvePrimaryLocalStorageContainer(
    BuildContext context,
  ) async {
    if (container?.isPrimaryLocalStorage == true) return container!;
    final root = await const DecoyLocalRepository().primaryRoot();
    return buildLocalStorageContainer(
      rootPath: root.path,
      displayName: localStorageDisplayName(context.l10n.localStorageCardTitle),
    );
  }

  Future<void> _clearLocalThumbnailCache(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.clearThumbnailCacheDialogTitle,
      message: context.l10n.clearLocalStorageThumbnailCacheMessage,
      confirmLabel: context.l10n.clearCacheButton,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      final localContainer = await _resolvePrimaryLocalStorageContainer(
        context,
      );
      if (!context.mounted) return;
      final cache = ref.read(thumbnailCacheServiceProvider);
      await cache.clearAppCacheForUri(localContainer.uri);
      await cache.clearInContainerCache(localContainer);
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        message: context.l10n.allThumbnailCachesClearedMessage,
        tone: AppBannerTone.success,
      );
    } catch (_) {
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        message: context.l10n.appCacheClearedContainerFailedMessage,
        tone: AppBannerTone.warning,
      );
    }
  }

  Future<void> _clearLocalGalleryIndex(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.galleryMetadataClearConfirmTitle,
      message: context.l10n.galleryMetadataClearConfirmMessage,
      confirmLabel: context.l10n.clearSavedIndexButton,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      final localContainer = await _resolvePrimaryLocalStorageContainer(
        context,
      );
      if (!context.mounted) return;
      final result = await VaultGalleryMetaStorage.clearPersistedIndexCopies(
        uri: localContainer.uri,
        crypto: ref.read(vaultCryptoApiProvider),
        io: ref.read(vaultFileIoApiProvider),
        container: localContainer,
      );
      if (!context.mounted) return;
      if (result.appStorageCleared && result.containerStorageCleared) {
        showAppSnackBar(
          context,
          message: context.l10n.galleryMetadataIndexClearedMessage,
          tone: AppBannerTone.success,
        );
      } else {
        showAppSnackBar(
          context,
          message: context.l10n.savedIndexClearFailedMessage,
          tone: AppBannerTone.error,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.savedIndexClearFailedMessage,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  Future<void> _clearLocalMusicIndex(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.musicIndexClearConfirmTitle,
      message: context.l10n.musicIndexClearConfirmMessage,
      confirmLabel: context.l10n.clearSavedIndexButton,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      final localContainer = await _resolvePrimaryLocalStorageContainer(
        context,
      );
      if (!context.mounted) return;
      final result = await ref
          .read(libraryIndexStoreProvider)
          .deleteIndexCopies(localContainer.uri, container: localContainer);
      if (!context.mounted) return;
      if (result.appStorageCleared && result.containerStorageCleared) {
        showAppSnackBar(
          context,
          message: context.l10n.musicIndexClearedMessage,
          tone: AppBannerTone.success,
        );
      } else {
        showAppSnackBar(
          context,
          message: context.l10n.savedIndexClearFailedMessage,
          tone: AppBannerTone.error,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.savedIndexClearFailedMessage,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  Future<void> _confirmResetToDefaults(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.resetFileManagerSettingsTitle,
      message: context.l10n.resetFileManagerSettingsMessage,
      confirmLabel: context.l10n.reset,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref
        .read(fileManagerToolbarSettingsProvider(containerUri).notifier)
        .resetToDefaults();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(fileManagerToolbarSettingsProvider(containerUri));
    final bookmarkVault = container;
    final bookmarkCount = bookmarkVault == null
        ? 0
        : ref.watch(
            fileBrowserPinsBookmarksProvider(
              bookmarkVault.volId,
            ).select((marks) => marks.bookmarks.length),
          );
    final defaultLayoutMode = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.defaultLayoutMode),
    );
    final useBrowserTabs = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.useBrowserTabs),
    );
    final useDualPaneBrowsing = ref.watch(
      appSettingsControllerProvider.select(
        (s) => s.settings.useDualPaneBrowsing,
      ),
    );
    final appBarAtBottom = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.appBarAtBottom),
    );
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // The left-aligned strip only makes sense next to the settings sidebar. A
    // page of its own in a wide window (the desktop file manager) must not
    // borrow it, or the right half of the window stays empty.
    final inDetailPane = embedded && context.screen.useWideLayout;

    return CaptionScaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.fileManagerSettingsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt_rounded),
            tooltip: context.l10n.resetToDefaultsTooltip,
            onPressed: () => _confirmResetToDefaults(context, ref),
          ),
          if (onClose != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
          : SafeArea(
              child: Align(
                alignment: inDetailPane
                    ? Alignment.topLeft
                    : Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: inDetailPane ? 680 : 800,
                  ),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: inDetailPane ? 24 : 16,
                      vertical: 12,
                    ),
                    children: [
                      // ==========================================
                      // 1. TABS & DUAL PANE BROWSING
                      // ==========================================
                      SectionHeader(context.l10n.browserTabsEnabledTitle),
                      SectionCard(
                        children: [
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: useBrowserTabs,
                            onChanged: (value) => ref
                                .read(appSettingsControllerProvider.notifier)
                                .updateSettings(
                                  (settings) =>
                                      settings.copyWith(useBrowserTabs: value),
                                ),
                            title: Text(
                              context.l10n.browserTabsEnabledTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.browserTabsEnabledSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.tab_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: useDualPaneBrowsing,
                            onChanged: useBrowserTabs
                                ? (value) => ref
                                      .read(
                                        appSettingsControllerProvider.notifier,
                                      )
                                      .updateSettings(
                                        (settings) => settings.copyWith(
                                          useDualPaneBrowsing: value,
                                        ),
                                      )
                                : null,
                            title: Text(
                              context.l10n.dualPaneEnabledTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.dualPaneEnabledSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.vertical_split_rounded,
                              color: useBrowserTabs
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.autoHideTabBar,
                            onChanged: useBrowserTabs
                                ? (v) => ref
                                      .read(
                                        fileManagerToolbarSettingsProvider(
                                          containerUri,
                                        ).notifier,
                                      )
                                      .setAutoHideTabBar(v)
                                : null,
                            title: Text(
                              context.l10n.textEditorAutoHideTabBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.textEditorAutoHideTabBarDescription,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.tab_unselected_rounded,
                              color: useBrowserTabs
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // What opening a new tab does: duplicate the current tab,
                      // ask where, or open a fixed storage.
                      const NewTabBehaviorSection(),
                      const SizedBox(height: 16),

                      // The tab swipe gestures: swipe between tabs, and what a
                      // right/left swipe does at the ends of the tabs.
                      const TabSwipeGesturesSection(),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 2. BARS & INTERFACE CHROME
                      // ==========================================
                      SectionHeader(context.l10n.browserLayoutSectionHeader),
                      SectionCard(
                        children: [
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: appBarAtBottom,
                            onChanged: (v) => ref
                                .read(appSettingsControllerProvider.notifier)
                                .updateSettings(
                                  (settings) =>
                                      settings.copyWith(appBarAtBottom: v),
                                ),
                            title: Text(
                              context.l10n.appBarAtBottomLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.appBarAtBottomDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.vertical_align_bottom_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.autoHideAppBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setAutoHideAppBar(v),
                            title: Text(
                              context.l10n.autoHideAppBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.autoHideAppBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.vertical_align_top_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.autoHideToolbar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setAutoHideToolbar(v),
                            title: Text(
                              context.l10n.autoHideToolbarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.autoHideToolbarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.view_agenda_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.autoHideBreadcrumbBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setAutoHideBreadcrumbBar(v),
                            title: Text(
                              context.l10n.autoHideBreadcrumbBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.autoHideBreadcrumbBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.navigation_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showBreadcrumbBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowBreadcrumbBar(v),
                            title: Text(
                              context.l10n.showBreadcrumbBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showBreadcrumbBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.linear_scale_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showStatsBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowStatsBar(v),
                            title: Text(
                              context.l10n.showStatsBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showStatsBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.analytics_outlined,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ==========================================
                      // 3. FOLDER LAYOUT & FILE PRESENTATION
                      // ==========================================
                      SectionCard(
                        children: [
                          OptionPickerTile<BrowserLayoutMode>(
                            label: context.l10n.defaultFolderLayoutLabel,
                            value: defaultLayoutMode,
                            options: BrowserLayoutMode.values.map((mode) {
                              return SelectOption(
                                value: mode,
                                label: _layoutModeLabel(mode, context.l10n),
                              );
                            }).toList(),
                            onChanged: (v) => ref
                                .read(appSettingsControllerProvider.notifier)
                                .setDefaultLayoutMode(v),
                          ),
                          OptionPickerTile<LongFileNameDisplayMode>(
                            label: context.l10n.longFileNameDisplayLabel,
                            value: state.config.longFileNameDisplayMode,
                            options: LongFileNameDisplayMode.values.map((mode) {
                              return SelectOption(
                                value: mode,
                                label: mode.getLocalizedLabel(context.l10n),
                                subtitle: mode.getLocalizedDescription(
                                  context.l10n,
                                ),
                              );
                            }).toList(),
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setLongFileNameDisplayMode(v),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.rememberPerFolderLayout,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setRememberPerFolderLayout(v),
                            title: Text(
                              context.l10n.rememberPerFolderLayoutLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.rememberPerFolderLayoutDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.folder_special_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.resetSizeOnLayoutChange,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setResetSizeOnLayoutChange(v),
                            title: Text(
                              context.l10n.resetSizeOnLayoutChangeLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.resetSizeOnLayoutChangeDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.zoom_out_map_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showHiddenFiles,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowHiddenFiles(v),
                            title: Text(
                              context.l10n.showHiddenFilesLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showHiddenFilesDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.visibility_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showNoMediaFolders,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowNoMediaFolders(v),
                            title: Text(
                              context.l10n.showNoMediaFoldersLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showNoMediaFoldersDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.folder_off_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showFileExtensions,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowFileExtensions(v),
                            title: Text(
                              context.l10n.showFileExtensionsLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showFileExtensionsDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.description_outlined,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 4. TOOLBAR & SHORTCUTS
                      // ==========================================
                      SectionHeader(context.l10n.toolbarLayoutSectionHeader),
                      SectionCard(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Icon(
                              Icons.tune_rounded,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.toolbarLayoutSectionHeader,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${state.config.order.length - state.config.hidden.length} / ${state.config.order.length}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SkinAreaScope(
                                  area: SkinArea.settings,
                                  child: FileManagerToolbarActionsScreen(
                                    containerUri: containerUri,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Icon(
                              Icons.more_horiz_rounded,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.itemActionsMenuTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${state.config.itemActionsOrder.length - state.config.hiddenItemActions.length} / ${state.config.itemActionsOrder.length}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SkinAreaScope(
                                  area: SkinArea.settings,
                                  child: FileManagerItemActionsScreen(
                                    containerUri: containerUri,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.useFabForToolbar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setUseFabForToolbar(v),
                            title: Text(
                              context.l10n.useFabForToolbarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.useFabForToolbarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.smart_button_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.bottomSelectionBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setBottomSelectionBar(v),
                            title: Text(
                              context.l10n.bottomSelectionBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.bottomSelectionBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.vertical_align_bottom_rounded,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 5. BOOKMARKS
                      // ==========================================
                      SectionHeader(context.l10n.bookmarkBarSectionHeader),
                      SectionCard(
                        children: [
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showBookmarkBar,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowBookmarkBar(v),
                            title: Text(
                              context.l10n.showBookmarkBarLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showBookmarkBarDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.star_rounded,
                              color: cs.secondary,
                            ),
                          ),
                          if (bookmarkVault != null)
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: Icon(
                                Icons.bookmarks_outlined,
                                color: cs.secondary,
                              ),
                              title: Text(
                                context.l10n.reorderBookmarksTitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '$bookmarkCount',
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SkinAreaScope(
                                    area: SkinArea.settings,
                                    child: FileManagerBookmarksScreen(
                                      container: bookmarkVault,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 6. VIEW MODES & PRESENTATION
                      // ==========================================
                      // 6a. List View
                      SectionHeader(context.l10n.listViewOptionsSectionHeader),
                      SectionCard(
                        children: [
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showListThumbnails,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowListThumbnails(v),
                            title: Text(
                              context.l10n.showMediaThumbnailsLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showMediaThumbnailsDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.image_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showItemActionsMenu,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowItemActionsMenu(v),
                            title: Text(
                              context.l10n.showItemActionsMenuLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showItemActionsMenuDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.more_vert_rounded,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.selectByIcon,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setSelectByIcon(v),
                            title: Text(
                              context.l10n.selectByIconLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.selectByIconDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.touch_app_outlined,
                              color: cs.primary,
                            ),
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.doubleClickToOpen,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setDoubleClickToOpen(v),
                            title: Text(
                              context.l10n.doubleClickToOpenLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.doubleClickToOpenDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.mouse_outlined,
                              color: cs.primary,
                            ),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Icon(
                              Icons.view_column_rounded,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.detailedListViewColumnsSectionHeader,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${state.config.detailColumnsOrder.length - state.config.hiddenDetailColumns.length} / ${state.config.detailColumnsOrder.length}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),

                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SkinAreaScope(
                                  area: SkinArea.settings,
                                  child: FileManagerDetailColumnsScreen(
                                    containerUri: containerUri,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 6b. Gallery / Grid View
                      SectionHeader(context.l10n.galleryGridViewSectionHeader),
                      SectionCard(
                        children: [
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.showGridFileNames,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setShowGridFileNames(v),
                            title: Text(
                              context.l10n.showFileNamesLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.showFileNamesDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.label_outlined,
                              color: cs.primary,
                            ),
                          ),
                          OptionPickerTile<GridAspectRatio>(
                            label: context.l10n.gridAspectRatioLabel,
                            value: state.config.gridAspectRatio,
                            options: GridAspectRatio.values.map((ratio) {
                              return SelectOption(
                                value: ratio,
                                label: ratio.getLocalizedLabel(context.l10n),
                              );
                            }).toList(),
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setGridAspectRatio(v),
                          ),
                          OptionPickerTile<GridCornerStyle>(
                            label: context.l10n.gridCornerStyleLabel,
                            value: state.config.gridCornerStyle,
                            options: GridCornerStyle.values.map((style) {
                              return SelectOption(
                                value: style,
                                label: style.getLocalizedLabel(context.l10n),
                              );
                            }).toList(),
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setGridCornerStyle(v),
                          ),
                          SliderSettingTile(
                            label: context.l10n.gridSpacingLabel,
                            prefixIcon: Icons.space_bar_rounded,
                            value: state.config.gridSpacing,
                            min: FileManagerToolbarConfig.minGridSpacing,
                            max: FileManagerToolbarConfig.maxGridSpacing,
                            divisions:
                                (FileManagerToolbarConfig.maxGridSpacing -
                                    FileManagerToolbarConfig.minGridSpacing) ~/
                                2,
                            valueLabel: (v) => v == 0
                                ? context.l10n.gridSpacingNone
                                : context.l10n.gridSpacingValue(v),
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setGridSpacing(v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 7. THUMBNAILS & CACHE (LOCAL STORAGE)
                      // ==========================================
                      SectionHeader(localStorageDisplayName(context.l10n.localStorageCardTitle)),
                      SectionCard(
                        children: [
                          ThumbnailSettingsTiles(
                            cacheMode:
                                state.config.localStorageThumbnailCacheMode,
                            quality: state.config.localStorageThumbnailQuality,
                            cacheModeLabel: context.l10n.cacheModeLabel,
                            qualityLabel: context.l10n.thumbnailQualityLabel,
                            isLocalStorage: true,
                            onCacheModeChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setLocalStorageThumbnailCacheMode(v),
                            onQualityChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setLocalStorageThumbnailQuality(v),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            title: Text(
                              context.l10n.clearThumbnailCacheTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.removeCachedThumbnailsSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () =>
                                _clearLocalThumbnailCache(context, ref),
                          ),
                          OptionPickerTile<ThumbnailCacheMode>(
                            label:
                                context.l10n.galleryMetadataIndexStorageLabel,
                            value: state
                                .config
                                .localStorageGalleryMetadataCacheMode,
                            options: ThumbnailCacheMode.values
                                .map(
                                  (mode) => SelectOption<ThumbnailCacheMode>(
                                    value: mode,
                                    label: switch (mode) {
                                      ThumbnailCacheMode.appCache =>
                                        context
                                            .l10n
                                            .galleryMetadataAppStorageOption,
                                      ThumbnailCacheMode.inContainer =>
                                        context
                                            .l10n
                                            .thumbnailCacheHiddenFolderLabel,
                                      ThumbnailCacheMode.disabled =>
                                        mode.getLocalizedLabel(context.l10n),
                                    },
                                  ),
                                )
                                .toList(),
                            onChanged: (mode) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setLocalStorageGalleryMetadataCacheMode(mode),
                          ),
                          OptionPickerTile<ThumbnailCacheMode>(
                            label: context.l10n.musicIndexStorageLabel,
                            value: state.config.localStorageMusicIndexCacheMode,
                            options: ThumbnailCacheMode.values
                                .map(
                                  (mode) => SelectOption<ThumbnailCacheMode>(
                                    value: mode,
                                    label: switch (mode) {
                                      ThumbnailCacheMode.appCache =>
                                        context.l10n.musicIndexAppStorageOption,
                                      ThumbnailCacheMode.inContainer =>
                                        context
                                            .l10n
                                            .musicIndexHiddenFolderOption,
                                      ThumbnailCacheMode.disabled =>
                                        mode.getLocalizedLabel(context.l10n),
                                    },
                                  ),
                                )
                                .toList(),
                            onChanged: (mode) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setLocalStorageMusicIndexCacheMode(mode),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            title: Text(
                              context.l10n.galleryMetadataClearAction,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.galleryMetadataClearConfirmMessage,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => _clearLocalGalleryIndex(context, ref),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            title: Text(
                              context.l10n.musicIndexClearAction,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.musicIndexClearConfirmMessage,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => _clearLocalMusicIndex(context, ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ==========================================
                      // 8. THEME & MEDIA VIEWER
                      // ==========================================
                      SectionHeader(context.l10n.fileSkinSectionHeader),
                      SectionCard(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            leading: Icon(
                              Icons.palette_outlined,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.fileSkinEntryTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              state.config.skin.matchingPreset
                                      ?.getLocalizedLabel(context.l10n) ??
                                  context.l10n.fileSkinPresetCustom,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SkinAreaScope(
                                  area: SkinArea.settings,
                                  child: FileManagerSkinScreen(
                                    containerUri: containerUri,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      SectionHeader(context.l10n.mediaViewerSectionHeader),
                      SectionCard(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            leading: Icon(
                              Icons.tune_rounded,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.mediaPlayerControlsTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${context.l10n.playbackSettingsTitle}, ${context.l10n.advancedOptionsTitle}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SkinAreaScope(
                                    area: SkinArea.settings,
                                    child:
                                        const MediaViewerToolbarSettingsScreen(),
                                  ),
                                ),
                              );
                            },
                          ),
                          CompactSwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            value: state.config.autoStartPlaylistMode,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setAutoStartPlaylistMode(v),
                            title: Text(
                              context.l10n.autoStartPlaylistModeLabel,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.autoStartPlaylistModeDesc,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            secondary: Icon(
                              Icons.playlist_play_rounded,
                              color: cs.primary,
                            ),
                          ),
                          OptionPickerTile<PlaylistTransitionEffect>(
                            label:
                                context.l10n.playlistTransitionAnimationLabel,
                            value: state.config.playlistTransitionEffect,
                            options: PlaylistTransitionEffect.values.map((
                              effect,
                            ) {
                              return SelectOption(
                                value: effect,
                                label: effect.getLocalizedLabel(context.l10n),
                              );
                            }).toList(),
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .setPlaylistTransitionEffect(v),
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

// ─────────────────────────────────────────────────────────────────────────────
// SUB-SCREEN 1: TOOLBAR ACTIONS REORDER & VISIBILITY
// ─────────────────────────────────────────────────────────────────────────────

class FileManagerToolbarActionsScreen extends ConsumerWidget {
  final String? containerUri;
  const FileManagerToolbarActionsScreen({super.key, this.containerUri});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(fileManagerToolbarSettingsProvider(containerUri));
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.toolbarLayoutSectionHeader,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              buildDefaultDragHandles: false,
              itemCount: state.config.order.length,
              onReorderItem: (oldIndex, newIndex) => ref
                  .read(
                    fileManagerToolbarSettingsProvider(containerUri).notifier,
                  )
                  .reorderActions(oldIndex, newIndex),
              itemBuilder: (context, i) {
                final action = state.config.order[i];
                final visible = !state.config.hidden.contains(action);
                return Padding(
                  key: ValueKey(action),
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(i == 0 ? 20 : 4),
                      bottom: Radius.circular(
                        i == state.config.order.length - 1 ? 20 : 4,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: visible
                              ? cs.primaryContainer.withValues(alpha: 0.5)
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          action.icon,
                          size: 20,
                          color: visible
                              ? cs.primary
                              : cs.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      title: Text(
                        action.getLocalizedLabel(context.l10n),
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: visible
                              ? cs.onSurface
                              : cs.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: visible,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .toggleActionVisible(action, v),
                          ),
                          const SizedBox(width: 4),
                          ReorderableDragStartListener(
                            index: i,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.drag_handle_rounded,
                                color: cs.onSurfaceVariant,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUB-SCREEN 2: DETAILED LIST COLUMNS REORDER & VISIBILITY
// ─────────────────────────────────────────────────────────────────────────────

class FileManagerDetailColumnsScreen extends ConsumerWidget {
  final String? containerUri;
  const FileManagerDetailColumnsScreen({super.key, this.containerUri});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(fileManagerToolbarSettingsProvider(containerUri));
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.detailedListViewColumnsSectionHeader,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              buildDefaultDragHandles: false,
              itemCount: state.config.detailColumnsOrder.length,
              onReorderItem: (oldIndex, newIndex) => ref
                  .read(
                    fileManagerToolbarSettingsProvider(containerUri).notifier,
                  )
                  .reorderDetailColumns(oldIndex, newIndex),
              itemBuilder: (context, i) {
                final col = state.config.detailColumnsOrder[i];
                final visible = !state.config.hiddenDetailColumns.contains(col);
                return Padding(
                  key: ValueKey(col),
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(i == 0 ? 20 : 4),
                      bottom: Radius.circular(
                        i == state.config.detailColumnsOrder.length - 1
                            ? 20
                            : 4,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: visible
                              ? cs.primaryContainer.withValues(alpha: 0.5)
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          col.icon,
                          size: 20,
                          color: visible
                              ? cs.primary
                              : cs.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      title: Text(
                        col.getLocalizedLabel(context.l10n),
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: visible
                              ? cs.onSurface
                              : cs.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: visible,
                            onChanged: (v) => ref
                                .read(
                                  fileManagerToolbarSettingsProvider(
                                    containerUri,
                                  ).notifier,
                                )
                                .toggleDetailColumnVisible(col, v),
                          ),
                          const SizedBox(width: 4),
                          ReorderableDragStartListener(
                            index: i,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.drag_handle_rounded,
                                color: cs.onSurfaceVariant,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUB-SCREEN 3: BOOKMARKS REORDER & REMOVAL
// ─────────────────────────────────────────────────────────────────────────────

/// Rearranges and removes one vault's bookmarks. Reads and writes through the
/// same provider as the file browser, the media viewer and the drawer, so an
/// open browser reflects every change at once.
class FileManagerBookmarksScreen extends ConsumerStatefulWidget {
  final MountedContainer container;
  const FileManagerBookmarksScreen({super.key, required this.container});

  @override
  ConsumerState<FileManagerBookmarksScreen> createState() =>
      _FileManagerBookmarksScreenState();
}

class _FileManagerBookmarksScreenState
    extends ConsumerState<FileManagerBookmarksScreen> {
  @override
  void initState() {
    super.initState();
    // Normally already loaded (the drawer or browser got there first); this
    // only matters if the screen is opened on its own.
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(
            fileBrowserPinsBookmarksProvider(widget.container.volId).notifier,
          )
          .ensureLoaded(widget.container);
    });
  }

  @override
  Widget build(BuildContext context) {
    final container = widget.container;
    final marks = ref.watch(fileBrowserPinsBookmarksProvider(container.volId));
    final notifier = ref.read(
      fileBrowserPinsBookmarksProvider(container.volId).notifier,
    );
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bookmarks = marks.bookmarks;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.reorderBookmarksTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              container.displayName,
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: bookmarks.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.l10n.noBookmarksYet,
                        style: textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    buildDefaultDragHandles: false,
                    itemCount: bookmarks.length,
                    onReorderItem: (oldIndex, newIndex) => notifier
                        .reorderBookmarks(container, oldIndex, newIndex),
                    itemBuilder: (context, i) {
                      final bookmark = bookmarks[i];
                      final name = bookmark.name;
                      final isDir = bookmark.isDir;
                      final ext = name.contains('.')
                          ? name.split('.').last
                          : '';
                      final icon = isDir
                          ? Icons.folder_rounded
                          : (vaultIconForExt(ext) ?? iconForFile(name));
                      final iconColor = isDir
                          ? cs.secondary
                          : (vaultColorForExt(ext) ?? colorForFile(name));

                      return Padding(
                        key: ValueKey(bookmark.path),
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Material(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(i == 0 ? 20 : 4),
                            bottom: Radius.circular(
                              i == bookmarks.length - 1 ? 20 : 4,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 2,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, size: 20, color: iconColor),
                            ),
                            title: Text(
                              name,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: bookmark.parentPath.isEmpty
                                ? null
                                : Text(
                                    bookmark.parentPath,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: cs.error,
                                  ),
                                  onPressed: () => notifier.removeBookmark(
                                    container,
                                    bookmark.path,
                                  ),
                                  tooltip: context.l10n.unbookmarkAction,
                                ),
                                const SizedBox(width: 4),
                                ReorderableDragStartListener(
                                  index: i,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: cs.onSurfaceVariant,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
