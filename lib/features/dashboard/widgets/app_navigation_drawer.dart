import 'package:vaultexplorer/core/utils/local_storage_name.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/container_format_icon.dart';
import 'package:vaultexplorer/data/models/external_storage_location.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_list_item.dart';
import 'package:vaultexplorer/data/models/app_storage_vault_uri.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/authenticator/open_authenticator.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/browser/widgets/file_name_label.dart';
import 'package:vaultexplorer/features/browser/widgets/sidebar_drop_target.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/dashboard/widgets/container_config_launcher.dart';
import 'package:vaultexplorer/features/dashboard/widgets/vault_relocation_flow.dart';
import 'package:vaultexplorer/features/browser/controllers/storage_root_request.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_bookmarks_section.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_categories_section.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_group.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_arrange_sheet.dart';
import 'package:vaultexplorer/features/dashboard/widgets/home_arrange_sheet.dart';
import 'package:vaultexplorer/data/models/drawer_section.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_settings_modal.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/dashboard/widgets/lock_all_vaults.dart';
import 'package:vaultexplorer/features/dashboard/widgets/lock_flush_prompt.dart';
import 'package:vaultexplorer/features/settings/long_file_name_display_provider.dart';
import 'package:vaultexplorer/features/tools/tools_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/desktop_tools_modal.dart';
import 'package:vaultexplorer/core/widgets/menus/context_menu_region.dart';

/// Prompts for All Files Access when a raw-path volume (SD card / USB) is
/// selected without permission granted.
Future<bool> _ensureAllFilesAccess(BuildContext context, WidgetRef ref) async {
  final lifecycle = ref.read(vaultLifecycleApiProvider);
  if (await lifecycle.hasAllFilesAccess()) return true;
  if (!context.mounted) return false;
  final shouldRequest = await showAppConfirmDialog(
    context,
    title: context.l10n.localStoragePermissionTitle,
    message: context.l10n.filesPermissionMessage,
    confirmLabel: context.l10n.localStorageGrantAccess,
  );
  if (shouldRequest) {
    await lifecycle.requestAllFilesAccess(openSettings: true);
  }
  return false;
}

/// Whether the drawer's Vaults group shows its vault rows. Kept in a provider
/// so it survives the drawer being rebuilt or reopened (not across restarts).
class _VaultsExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final _vaultsExpandedProvider =
    NotifierProvider<_VaultsExpandedNotifier, bool>(_VaultsExpandedNotifier.new);

class AppNavigationDrawer extends ConsumerWidget {
  final int? currentVolId;
  final MountedContainer? primaryLocalContainer;
  final ValueListenable<MountedContainer?>? localStorageNotifier;
  final VoidCallback? onOpenLocalStorage;
  /// Opens an external raw-path storage (SD card / USB volume) through the
  /// all-files-access permission flow, mirroring [onOpenLocalStorage] for
  /// the primary internal storage. When null, external tiles fall back to
  /// [onSelectContainer] (direct open, no permission prompt).
  final ValueChanged<MountedContainer>? onOpenExternalStorage;
  final int selectedTabIndex;
  final ValueChanged<int>? onSelectTab;
  final ValueChanged<MountedContainer>? onSelectContainer;
  final ValueChanged<VaultListItem>? onUnlockVault;
  final ValueChanged<VaultListItem>? onEditVault;
  final ValueChanged<VaultListItem>? onDeleteVault;
  final VoidCallback? onAddVault;

  /// What the "Home" entry does where the menu has no tab bar of its own to
  /// switch (a file manager window): shows the Home page there. When null
  /// the entry goes through [onSelectTab] like Tools and Settings do.
  final VoidCallback? onOpenVaults;

  /// True while a category tab is in front. Such a tab has no storage of its
  /// own ([currentVolId] is null) but is not the Home page either, so Home is
  /// then not highlighted.
  final bool categoryTabActive;

  /// Set only while the file manager is open with tabs: the long-press menus
  /// of vaults and storages then offer "Open in new tab".
  final ValueChanged<MountedContainer>? onOpenInNewTab;
  final ValueChanged<FileCategory>? onOpenCategory;
  final void Function(ToolType toolType, {Map<String, dynamic>? args})?
  onOpenToolTab;
  final bool keepBrowserTabsOnNavigate;

  /// True when this menu is shown as a permanent sidebar beside the content
  /// (tablet landscape / desktop) instead of inside a modal drawer. There is
  /// then no drawer to close, Tools and Settings open in the content area
  /// next to the sidebar, and the menu draws as a plain panel.
  final bool docked;

  /// Hides the docked sidebar. Shown at the top-left of the sidebar when
  /// [docked] is true (and no window title bar already hosts the toggle): a
  /// modal drawer is already dismissed by a tap outside it or a swipe.
  final VoidCallback? onHideSidebar;

  const AppNavigationDrawer({
    super.key,
    this.currentVolId,
    this.primaryLocalContainer,
    this.localStorageNotifier,
    this.onOpenLocalStorage,
    this.onOpenExternalStorage,
    this.selectedTabIndex = 0,
    this.onSelectTab,
    this.onSelectContainer,
    this.onUnlockVault,
    this.onEditVault,
    this.onDeleteVault,
    this.onAddVault,
    this.onOpenVaults,
    this.onOpenInNewTab,
    this.onOpenCategory,
    this.onOpenToolTab,
    this.categoryTabActive = false,
    this.keepBrowserTabsOnNavigate = false,
    this.docked = false,
    this.onHideSidebar,
  });

  /// Closes the modal drawer. A docked sidebar has nothing to close, and a
  /// bare `Navigator.pop` there would pop the real route underneath it.
  void _closeDrawer(BuildContext context) {
    if (docked) return;
    Navigator.pop(context);
  }

  /// Whether the menus offer "Open in new window": desktop only. A window has
  /// tabs of its own, so unlike "new tab" this does not depend on the tabs
  /// setting.
  bool get _canOpenInNewWindow => FileManagerEnvironment.instance.canOpenWindow;

  /// Opens [container] in a window of its own. Without native windows the
  /// location still opens, in a new tab when tabs are on.
  void _openInNewWindow(BuildContext context, MountedContainer container) {
    _closeDrawer(context);
    final opened = FileManagerEnvironment.instance.openWindow(container);
    if (!opened) onOpenInNewTab?.call(container);
  }

  /// A tap on the storage the browser is already inside: close the drawer and
  /// take that browser back to the storage's root instead of doing nothing.
  void _openCurrentStorageRoot(BuildContext context, WidgetRef ref, int volId) {
    _closeDrawer(context);
    ref.read(storageRootRequestsProvider.notifier).request(volId);
  }

  void _navigateToTab(BuildContext context, int tabIndex) {
    _closeDrawer(context); // Close drawer
    // If inside a vault/storage browser, pop it to return to MainShell
    if (!docked &&
        !keepBrowserTabsOnNavigate &&
        currentVolId != null &&
        Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    onSelectTab?.call(tabIndex);
  }

  void _promptRename(
    BuildContext context,
    WidgetRef ref,
    ExternalStorageLocation loc,
  ) {
    final ctrl = TextEditingController(text: loc.displayName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.renameStorageLocationTitle),
        content: TextField(
          enableIMEPersonalizedLearning: false,
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: context.l10n.displayNameTitle),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) {
                ref
                    .read(externalStorageLocationsProvider.notifier)
                    .renameLocation(loc.id, text);
              }
              Navigator.pop(ctx);
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    ExternalStorageLocation loc,
  ) {
    final isCurrent = currentVolId != null && currentVolId == loc.volId;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.removeStorageLocationTitle),
        content: Text(
          context.l10n.removeStorageLocationConfirm(loc.displayName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(externalStorageLocationsProvider.notifier)
                  .removeLocation(loc.id);
              if (isCurrent && context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                onSelectTab?.call(0);
              }
            },
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
  }

  IconData _iconForStorage(String path) {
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

  void _showLocationContextMenu(
    BuildContext context,
    WidgetRef ref,
    ExternalStorageLocation loc,
    Offset tapPosition,
  ) {
    HapticFeedback.mediumImpact();
    final cs = Theme.of(context).colorScheme;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        if (onOpenInNewTab != null)
          PopupMenuItem(
            value: 'new_tab',
            child: Row(
              children: [
                Icon(Icons.tab_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewTab),
              ],
            ),
          ),
        if (_canOpenInNewWindow)
          PopupMenuItem(
            value: 'new_window',
            child: Row(
              children: [
                Icon(Icons.launch_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewWindow),
              ],
            ),
          ),
        // System-discovered volumes (SD card, USB) are neither renameable
        // nor removable: they're re-derived from StorageManager on every
        // refresh, so rename/remove would either no-op or come back.
        if (!loc.isSystemVolume)
          PopupMenuItem(
            value: 'rename',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.rename),
              ],
            ),
          ),
        if (!loc.isSystemVolume)
          PopupMenuItem(
            value: 'remove',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, size: 20, color: cs.error),
                const SizedBox(width: 12),
                Text(context.l10n.remove, style: TextStyle(color: cs.error)),
              ],
            ),
          ),
      ],
    ).then((action) {
      if (!context.mounted) return;
      if (action == 'new_tab') {
        _openLocationInNewTab(context, ref, loc);
      } else if (action == 'new_window') {
        _openLocationInNewTab(context, ref, loc, newWindow: true);
      } else if (action == 'rename') {
        _promptRename(context, ref, loc);
      } else if (action == 'remove') {
        _confirmRemove(context, ref, loc);
      }
    });
  }

  Future<void> _openLocationInNewTab(
    BuildContext context,
    WidgetRef ref,
    ExternalStorageLocation loc, {
    bool newWindow = false,
  }) async {
    // SAF locations carry their own persisted grant; only raw
    // paths (auto-discovered SD card / USB) need file access.
    if (!loc.resolvedUri.startsWith('content://') &&
        !await _ensureAllFilesAccess(context, ref)) {
      return;
    }
    if (!context.mounted) return;
    final accessible = await ref
        .read(externalStorageLocationsProvider.notifier)
        .isAccessible(loc);
    if (!context.mounted) return;
    _closeDrawer(context); // close the drawer
    if (!accessible) {
      showAppSnackBar(
        context,
        message: context.l10n.storageLocationUnavailable(loc.displayName),
        tone: AppBannerTone.warning,
      );
      return;
    }
    final container = buildExternalStorageContainer(
      rootPath: loc.resolvedUri,
      displayName: loc.displayName,
      volId: loc.volId,
    );
    if (newWindow) {
      if (!FileManagerEnvironment.instance.openWindow(container)) {
        onOpenInNewTab?.call(container);
      }
      return;
    }
    onOpenInNewTab?.call(container);
  }

  /// Long-press / right-click menu for entries that have no menu of their own
  /// (device storage): "Open in new tab" and, on desktop, "Open in new window".
  void _showOpenInNewTabMenu(
    BuildContext context,
    Offset tapPosition,
    MountedContainer container,
  ) {
    HapticFeedback.mediumImpact();
    final cs = Theme.of(context).colorScheme;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        if (onOpenInNewTab != null)
          PopupMenuItem(
            value: 'new_tab',
            child: Row(
              children: [
                Icon(Icons.tab_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewTab),
              ],
            ),
          ),
        if (_canOpenInNewWindow)
          PopupMenuItem(
            value: 'new_window',
            child: Row(
              children: [
                Icon(Icons.launch_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewWindow),
              ],
            ),
          ),
      ],
    ).then((action) {
      if (!context.mounted) return;
      if (action == 'new_tab') {
        _closeDrawer(context); // close the drawer
        onOpenInNewTab?.call(container);
      } else if (action == 'new_window') {
        _openInNewWindow(context, container);
      }
    });
  }

  Future<void> _lockSingleVault(
    BuildContext context,
    WidgetRef ref,
    MountedContainer container,
  ) async {
    final controller = ref.read(vaultDashboardControllerProvider.notifier);
    if (!controller.acquireLockGuard(container.volId)) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.operationInProgressWaitMessage,
          tone: AppBannerTone.warning,
        );
      }
      return;
    }
    try {
      final result = await lockWithFlushPrompt(
        context: context,
        lifecycle: ref.read(vaultLifecycleApiProvider),
        uri: container.uri,
        displayName: container.displayName,
      );
      // The device refused the write-back and the person chose to keep the
      // container open: nothing failed, so there is no error to report.
      if (result == LockResult.flushRefused) return;
      if (result != LockResult.locked) {
        throw StateError('Container lock did not complete');
      }
      VeLog.i(
        'AppNavigationDrawer',
        '_lockSingleVault: native lockContainer succeeded for volId=${container.volId}',
      );
      controller.onContainerLocked(container.volId);
    } catch (e) {
      VeLog.e(
        'AppNavigationDrawer',
        '_lockSingleVault: native lockContainer threw for volId=${container.volId}',
        e,
      );
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.lockFailedMessage(e.runtimeType.toString()),
          tone: AppBannerTone.warning,
        );
      }
    } finally {
      controller.releaseLockGuard(container.volId);
    }
  }

  Future<void> _lockAllVaults(
    BuildContext context,
    WidgetRef ref,
    List<MountedContainer> mounted,
  ) => lockAllVaults(
    context,
    ref,
    mounted,
    currentVolId: currentVolId,
    onLeavingCurrentVault: () => _closeDrawer(context),
  );

  void _handleEditVault(
    BuildContext context,
    WidgetRef ref,
    VaultListItem item,
  ) {
    if (onEditVault != null) {
      onEditVault!(item);
      return;
    }
    openContainerConfig(context, uri: item.uri, currentLabel: item.name);
  }

  void _handleDeleteVault(
    BuildContext context,
    WidgetRef ref,
    VaultListItem item,
  ) {
    if (onDeleteVault != null) {
      onDeleteVault!(item);
      return;
    }
    if (item.isMounted) {
      showAppSnackBar(
        context,
        message: context.l10n.lockBeforeRemovingWarning,
        tone: AppBannerTone.warning,
      );
      return;
    }
    final record = (item as LockedVaultItem).record;
    if (AppStorageVaultUri.isAppStorage(record.uri)) {
      unawaited(removeAppStorageVault(context, ref, record: record));
      return;
    }
    ref
        .read(vaultDashboardControllerProvider.notifier)
        .handleSwipeToRemove(item.uri, record);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The side menu has its own colors; build its content inside that scope so
    // it never picks up the page it happens to be opened from.
    return SkinAreaScope(
      area: SkinArea.drawer,
      child: Consumer(
        builder: (context, ref, _) => _buildDrawerContent(context, ref),
      ),
    );
  }

  Widget _buildDrawerContent(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dashboardState = ref.watch(vaultDashboardControllerProvider);
    final displayItems = ref
        .read(vaultDashboardControllerProvider.notifier)
        .getDisplayItems();
    final externalStorages = ref.watch(externalStorageLocationsProvider);
    final showStorageLocations = ref.watch(
      appSettingsControllerProvider.select(
        (s) => s.settings.showStorageLocationsInDrawer,
      ),
    );
    final enableAuthenticator = ref.watch(
      appSettingsControllerProvider.select(
        (s) => s.settings.enableAuthenticator,
      ),
    );
    final useBrowserTabs = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.useBrowserTabs),
    );
    final useDualPane = ref.watch(
      appSettingsControllerProvider.select(
        (s) => s.settings.useDualPaneBrowsing,
      ),
    );
    final primary = primaryLocalContainer;
    final vaultsExpanded = ref.watch(_vaultsExpandedProvider);
    // The user's order of the menu's blocks; repaired if it lacks a block.
    final sectionOrder = DrawerSection.orderedFrom(
      ref.watch(
        appSettingsControllerProvider.select(
          (s) => s.settings.drawerSectionOrder,
        ),
      ),
    );

    final isHome =
        currentVolId == null && selectedTabIndex == 0 && !categoryTabActive;
    final isTools = currentVolId == null && selectedTabIndex == 1;
    final isSettings = currentVolId == null && selectedTabIndex == 2;

    void openTools() {
      // Desktop: a modal card, like Settings, not a page of its own.
      if (PlatformFeatures.isDesktop) {
        _closeDrawer(context);
        unawaited(
          showDesktopToolsModal(
            context,
            mountedContainers: ValueNotifier(dashboardState.mounted),
            localStorageContainer: localStorageNotifier,
            onOpenToolTab: onOpenToolTab,
            onOpenInBrowser: onSelectContainer,
            onNavigateTab: onSelectTab,
          ),
        );
        return;
      }
      if (docked && onSelectTab != null) {
        // Inside MainShell, open the Tools catalog in-place so tool clicks
        // create tabs directly in the workspace tab bar.
        _closeDrawer(context);
        onSelectTab!(1);
        return;
      }
      _closeDrawer(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (routeContext) => SkinAreaScope(
            area: SkinArea.tools,
            child: ToolsScreen(
              mountedContainers: ValueNotifier(dashboardState.mounted),
              localStorageContainer: localStorageNotifier,
              onOpenToolTab: onOpenToolTab == null
                  ? null
                  : (toolType, {args}) {
                      if (Navigator.of(routeContext).canPop()) {
                        Navigator.of(routeContext).pop();
                      }
                      onOpenToolTab!(toolType, args: args);
                    },
              onOpenInBrowser: onSelectContainer == null
                  ? null
                  : (container) {
                      if (navigator.canPop()) navigator.pop();
                      onSelectContainer!(container);
                    },
            ),
          ),
        ),
      );
    }

    void openSettings() {
      if (PlatformFeatures.isDesktop) {
        _closeDrawer(context);
        unawaited(showDesktopSettingsModal(context));
        return;
      }
      if (docked && onSelectTab != null) {
        onSelectTab!(2);
        return;
      }
      _closeDrawer(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SkinAreaScope(
            area: SkinArea.settings,
            child: const AppSettingsScreen(),
          ),
        ),
      );
    }

    // Desktop only, and only with tabs: dual pane shows two open tabs side by
    // side. The same setting as "Use dual pane" in the file manager settings,
    // reachable from here because the menu is one place that exists once
    // however many panes are open. A modal drawer closes so the new layout is
    // visible straight away.
    final showDualPaneToggle = PlatformFeatures.isDesktop && useBrowserTabs;
    void toggleDualPane() {
      unawaited(
        ref
            .read(appSettingsControllerProvider.notifier)
            .updateSettings(
              (s) => s.copyWith(useDualPaneBrowsing: !useDualPane),
            ),
      );
      _closeDrawer(context);
    }

    return _DrawerShell(
      docked: docked,
      // In landscape the system puts a cutout / nav bar inset on one side
      // (which one flips with the rotation). The modal drawer paints its own
      // background under it, so padding the content by that inset only
      // leaves an empty strip and squeezes the titles: ignore both sides.
      // A docked sidebar sits at the window edge, so it keeps its left inset.
      child: SafeArea(
        left: docked,
        right: false,
        // ListTile adds its own SafeArea, so without this every row would
        // still reserve the inset and shrink the titles.
        child: MediaQuery.removePadding(
          context: context,
          removeLeft: !docked,
          removeRight: true,
           child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (docked && onHideSidebar != null)
              SizedBox(
                height: kToolbarHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      icon: Icon(
                        Icons.menu_open_rounded,
                        color: cs.onSurfaceVariant,
                      ),
                      tooltip: context.l10n.hideSidebarTooltip,
                      onPressed: onHideSidebar,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  12,
                  (docked && onHideSidebar != null) ? 4 : 8,
                  12,
                  8,
                ),
                children: [
                  // Home: the page the app opens on. Its own row above the
                  // blocks, not one of the arrangeable sections, so it is
                  // always the first entry of the menu.
                  //
                  // Long-press (touch) or right-click (desktop) customizes
                  // which sections appear on the Home page and their order.
                  DrawerGroup(
                    children: [
                      ContextMenuRegion(
                        onOpen: (_) => showHomeArrangeSheet(context),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          selected: isHome,
                          leading: Icon(
                            PlatformFeatures.homeIcon,
                            color: isHome ? cs.primary : cs.onSurfaceVariant,
                          ),
                          title: Text(
                            context.l10n.homeTitle,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: isHome
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                          onLongPress: touchOnlyLongPress(
                            () => showHomeArrangeSheet(context),
                          ),
                          onTap: () {
                            final openHome = onOpenVaults;
                            if (openHome == null) {
                              _navigateToTab(context, 0);
                            } else {
                              _closeDrawer(context);
                              openHome();
                            }
                          },
                        ),
                      ),
                    ],
                  ),

                  // The blocks of the menu, in the order the user arranged
                  // them (long-press a block's title to change it). Keyed by
                  // section so a block keeps its state when it moves.
                  for (final section in sectionOrder)
                    KeyedSubtree(
                      key: ValueKey('drawer_section_${section.storageKey}'),
                      child: switch (section) {
                  // Encrypted vaults (rows with lock button). Discreet section
                  // header matching Bookmarks and Categories; Home sits above.
                  DrawerSection.vaults => DrawerGroup(children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        6,
                        4,
                        vaultsExpanded ? 4 : 6,
                      ),
                      // The label always leaves room for the menu button, shown
                      // or not, and the button takes the header's height rather
                      // than adding to it: unlocking the first vault (or locking
                      // the last) must not resize the header and shift the rows.
                      child: Stack(
                        fit: StackFit.passthrough,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 32),
                            child: ContextMenuRegion(
                              onOpen: (_) => showDrawerArrangeSheet(context),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => ref
                                    .read(_vaultsExpandedProvider.notifier)
                                    .toggle(),
                                onLongPress: touchOnlyLongPress(
                                  () => showDrawerArrangeSheet(context),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        context.l10n.vaultsSectionTitle
                                            .toUpperCase(),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.1,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      AnimatedRotation(
                                        turns: vaultsExpanded ? 0.25 : 0,
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        child: Icon(
                                          Icons.chevron_right_rounded,
                                          size: 16,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (dashboardState.mounted.isNotEmpty)
                            Positioned(
                              top: 0,
                              bottom: 0,
                              right: 2,
                              width: 28,
                              child: PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert,
                                  size: 18,
                                  color: cs.onSurfaceVariant,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: EdgeInsets.zero,
                                onSelected: (action) {
                                  if (action == 'lock_all') {
                                    _lockAllVaults(
                                      context,
                                      ref,
                                      dashboardState.mounted,
                                    );
                                  }
                                },
                                itemBuilder: (ctx) => [
                                  PopupMenuItem<String>(
                                    value: 'lock_all',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.lock_outline_rounded,
                                          size: 20,
                                          color: cs.error,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          context.l10n.lockAllVaultsTitle,
                                          style: TextStyle(color: cs.error),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (vaultsExpanded)
                    for (final item in displayItems) ...[
                      (() {
                        final isMounted = item.isMounted;
                        final volId = item is MountedVaultItem
                            ? item.container.volId
                            : null;
                        final isCurrent =
                            volId != null && volId == currentVolId;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          // Items dragged out of a file manager pane can be
                          // dropped on an unlocked vault; a locked one refuses.
                          child: SidebarDropTarget(
                            container: item is MountedVaultItem
                                ? item.container
                                : null,
                            child: _DrawerVaultRow(
                            key: ValueKey('drawer_vault_${item.uri}'),
                            item: item,
                            isCurrent: isCurrent,
                            onTap: () {
                              if (isCurrent) {
                                _openCurrentStorageRoot(context, ref, volId);
                                return;
                              }
                              _closeDrawer(context);
                              if (item is MountedVaultItem) {
                                onSelectContainer?.call(item.container);
                              } else {
                                // A tabbed browser stays mounted behind
                                // the unlock flow so its locations and
                                // per-tab state survive the visit.
                                if (!docked &&
                                    currentVolId != null &&
                                    onOpenInNewTab == null &&
                                    Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                                if (!keepBrowserTabsOnNavigate) {
                                  onSelectTab?.call(0);
                                }
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  onUnlockVault?.call(item);
                                });
                              }
                            },
                            onOpenInNewTab:
                                (isMounted && onOpenInNewTab != null)
                                ? () {
                                    _closeDrawer(context); // close the drawer
                                    onOpenInNewTab!(
                                      (item as MountedVaultItem).container,
                                    );
                                  }
                                : null,
                            onOpenInNewWindow:
                                (isMounted && _canOpenInNewWindow)
                                ? () => _openInNewWindow(
                                    context,
                                    (item as MountedVaultItem).container,
                                  )
                                : null,
                            onLock: isMounted
                                ? () async {
                                    final container =
                                        (item as MountedVaultItem).container;
                                    if (isCurrent) {
                                      _closeDrawer(context);
                                    }
                                    await _lockSingleVault(
                                      context,
                                      ref,
                                      container,
                                    );
                                  }
                                : null,
                            onEdit: () {
                              _closeDrawer(context);
                              _handleEditVault(context, ref, item);
                            },
                            onDelete: () {
                              _closeDrawer(context);
                              _handleDeleteVault(context, ref, item);
                            },
                            ),
                          ),
                        );
                      })(),
                    ],
                    if (vaultsExpanded && onAddVault != null)
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        leading: Icon(Icons.add, color: cs.primary),
                        title: Text(
                          context.l10n.addAVaultTitle,
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () {
                          _closeDrawer(context);
                          if (!docked &&
                              currentVolId != null &&
                              Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                          onSelectTab?.call(0);
                          onAddVault!();
                        },
                      ),
                    ]),

                  // Bookmarks of unlocked vaults and available storage
                  // locations; empty (and invisible) when there are none.
                  DrawerSection.bookmarks => DrawerBookmarksSection(
                    vaults: [
                      for (final item in displayItems)
                        if (item is MountedVaultItem) item.container,
                    ],
                    storageLocations: [
                      ?primary,
                      for (final loc in externalStorages)
                        buildExternalStorageContainer(
                          rootPath: loc.resolvedUri,
                          displayName: loc.displayName,
                          volId: loc.volId,
                        ),
                    ],
                    currentVolId: currentVolId,
                    onSelectContainer: onSelectContainer,
                    onOpenInNewTab: onOpenInNewTab,
                    onOpenLocalStorage: onOpenLocalStorage,
                    docked: docked,
                  ),

                  DrawerSection.storage => !showStorageLocations
                    ? const SizedBox.shrink()
                    : DrawerGroup(children: [
                    // Keeps the drives' free space current while the list is on screen.
                    if (PlatformFeatures.isDesktop) const DriveListRefresher(),
                    Builder(
                      builder: (tileContext) => SidebarDropTarget(
                        container: primary,
                        child: ContextMenuRegion(
                        onOpen: ((onOpenInNewTab != null ||
                                    _canOpenInNewWindow) &&
                                primary != null)
                            ? (pos) =>
                                  _showOpenInNewTabMenu(context, pos, primary)
                            : null,
                        child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        selected: currentVolId == kDecoyLocalVolId,
                        leading: Icon(
                          PlatformFeatures.localStorageIcon,
                          color: currentVolId == kDecoyLocalVolId
                              ? cs.primary
                              : cs.onSurfaceVariant,
                        ),
                        title: Text(
                          localStorageDisplayName(context.l10n.localStorageCardTitle),
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: currentVolId == kDecoyLocalVolId
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                        onLongPress:
                            ((onOpenInNewTab != null ||
                                    _canOpenInNewWindow) &&
                                primary != null)
                            ? touchOnlyLongPress(() {
                                final box =
                                    tileContext.findRenderObject()
                                        as RenderBox?;
                                final pos = box != null
                                    ? box.localToGlobal(
                                        box.size.center(Offset.zero),
                                      )
                                    : Offset.zero;
                                _showOpenInNewTabMenu(context, pos, primary);
                              })
                            : null,
                        onTap: () {
                          final inLocalStorage =
                              currentVolId != null &&
                              (currentVolId == kDecoyLocalVolId ||
                                  currentVolId == primary?.volId);
                          if (inLocalStorage) {
                            _openCurrentStorageRoot(context, ref, currentVolId!);
                            return;
                          }
                          _closeDrawer(context);
                          if (onOpenLocalStorage != null) {
                            onOpenLocalStorage!();
                          } else if (primary != null) {
                            onSelectContainer?.call(primary);
                          }
                        },
                        ),
                        ),
                      ),
                    ),

                    for (final loc in externalStorages) ...[
                      Builder(
                        builder: (tileContext) {
                          return SidebarDropTarget(
                            container: buildExternalStorageContainer(
                              rootPath: loc.resolvedUri,
                              displayName: loc.displayName,
                              volId: loc.volId,
                            ),
                            child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onSecondaryTapDown: (details) =>
                                _showLocationContextMenu(
                                  context,
                                  ref,
                                  loc,
                                  details.globalPosition,
                                ),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              selected: currentVolId == loc.volId,
                              selectedTileColor: cs.secondaryContainer
                                  .withValues(alpha: 0.5),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 2,
                              ),
                              // One block: icon, name and the free / total
                              // size on a single row, with the usage bar
                              // spanning the tile's full width underneath.
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        _iconForStorage(loc.path),
                                        size: 20,
                                        color: currentVolId == loc.volId
                                            ? cs.primary
                                            : cs.secondary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          loc.displayName,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight:
                                                currentVolId == loc.volId
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (loc.freeBytes != null &&
                                          loc.totalBytes != null) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          driveFreeOfTotal(
                                            loc.freeBytes!,
                                            loc.totalBytes!,
                                          ),
                                          style: textTheme.bodySmall?.copyWith(
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (loc.usedFraction != null)
                                    DriveUsageBar(fraction: loc.usedFraction!),
                                ],
                              ),
                              onLongPress: touchOnlyLongPress(() {
                                final box =
                                    tileContext.findRenderObject()
                                        as RenderBox?;
                                final pos = box != null
                                    ? box.localToGlobal(
                                        box.size.center(Offset.zero),
                                      )
                                    : Offset.zero;
                                _showLocationContextMenu(
                                  context,
                                  ref,
                                  loc,
                                  pos,
                                );
                              }),
                              onTap: () async {
                                if (currentVolId == loc.volId) {
                                  _openCurrentStorageRoot(context, ref, loc.volId);
                                  return;
                                }
                                final container = buildExternalStorageContainer(
                                  rootPath: loc.resolvedUri,
                                  displayName: loc.displayName,
                                  volId: loc.volId,
                                );
                                // Raw-path volumes (SD card / USB) go
                                // through the all-files-access flow, like
                                // the primary Local Storage tile does; a
                                // missing grant would otherwise just be
                                // reported as "unavailable" below.
                                if (!loc.resolvedUri.startsWith('content://') &&
                                    onOpenExternalStorage != null) {
                                  _closeDrawer(context);
                                  onOpenExternalStorage!(container);
                                  return;
                                }
                                final isAccessible = await ref
                                    .read(
                                      externalStorageLocationsProvider.notifier,
                                    )
                                    .isAccessible(loc);
                                if (!context.mounted) return;
                                if (!isAccessible) {
                                  _closeDrawer(context);
                                  showAppSnackBar(
                                    context,
                                    message: context.l10n
                                        .storageLocationUnavailable(
                                          loc.displayName,
                                        ),
                                    tone: AppBannerTone.warning,
                                  );
                                  return;
                                }
                                _closeDrawer(context);
                                onSelectContainer?.call(container);
                              },
                            ),
                            ),
                          );
                        },
                      ),
                    ],

                    // Desktop lists its drives itself; no manual add button there.
                    if (!PlatformFeatures.isDesktop)
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      leading: Icon(Icons.add, color: cs.primary),
                      title: Text(
                        context.l10n.addStorageLocationTitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () async {
                        final notifier = ref.read(
                          externalStorageLocationsProvider.notifier,
                        );
                        ExternalStorageLocation? loc;
                        try {
                          loc = await ref
                              .read(sessionLockControllerProvider)
                              .withLockSuppression(
                                () => notifier.promptAndAddLocation(),
                              );
                        } on SelfReferentialStorageException {
                          if (!context.mounted) return;
                          showAppSnackBar(
                            context,
                            message:
                                context.l10n.storageLocationSelfReferenceError,
                            tone: AppBannerTone.warning,
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        if (loc != null) {
                          _closeDrawer(context);
                          onSelectContainer?.call(
                            buildExternalStorageContainer(
                              rootPath: loc.resolvedUri,
                              displayName: loc.displayName,
                              volId: loc.volId,
                            ),
                          );
                        }
                      },
                    ),
                    ]),

                  // 3b. Category shortcuts (Images, Videos, Audio, Documents)
                  DrawerSection.categories => DrawerCategoriesSection(
                    primaryLocalContainer: primary,
                    currentVolId: currentVolId,
                    onOpenLocalStorage: onOpenLocalStorage,
                    onSelectContainer: onSelectContainer,
                    onOpenCategory: onOpenCategory,
                    docked: docked,
                  ),

                  // 3b. Authenticator Destination (same screen as the
                  // dashboard app bar shortcut, reachable from every tab)
                  DrawerSection.authenticator => !enableAuthenticator
                    ? const SizedBox.shrink()
                    : ContextMenuRegion(
                    onOpen: (_) => showDrawerArrangeSheet(context),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      leading: Icon(
                        Icons.verified_user_rounded,
                        color: cs.onSurfaceVariant,
                      ),
                      title: Text(
                        context.l10n.authenticatorScreenTitle,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        _closeDrawer(context);
                        openAuthenticator(context);
                      },
                      onLongPress: touchOnlyLongPress(
                        () => showDrawerArrangeSheet(context),
                      ),
                    ),
                    ),
                      },
                    ),
                ],
              ),
            ),
            // Tools and Settings are pinned to the bottom of the menu, outside
            // the scrolling list, so they are always visible: the same compact
            // icon strip whether the menu is docked or a modal drawer.
            DrawerFooterStrip(
              toolsSelected: isTools,
              settingsSelected: isSettings,
              onTools: openTools,
              onSettings: openSettings,
              dualPaneSelected: useDualPane,
              onDualPane: showDualPaneToggle ? toggleDualPane : null,
            ),
          ],
        ),
        ),
      ),
    );
  }
}

/// Tools and Settings as two icon buttons along the bottom of the menu (docked
/// sidebar or modal drawer). No divider above them: they continue the menu.
///
/// Shared with the decoy file manager's menu, which passes no [onTools] and so
/// shows only the Settings button in the very same footer.
///
/// [onDualPane], when given, adds the dual pane switch after Settings, lit
/// while [dualPaneSelected] (dual pane is on).
class DrawerFooterStrip extends StatelessWidget {
  const DrawerFooterStrip({
    super.key,
    this.toolsSelected = false,
    this.settingsSelected = false,
    this.dualPaneSelected = false,
    this.onTools,
    this.onDualPane,
    required this.onSettings,
  });

  final bool toolsSelected;
  final bool settingsSelected;
  final bool dualPaneSelected;
  final VoidCallback? onTools;
  final VoidCallback? onDualPane;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget button(IconData icon, String tooltip, bool selected, VoidCallback onTap) {
      return IconButton(
        icon: Icon(icon, size: 20),
        tooltip: tooltip,
        onPressed: onTap,
        isSelected: selected,
        style: IconButton.styleFrom(
          fixedSize: const Size(36, 36),
          minimumSize: const Size(36, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundColor: selected ? cs.primary : cs.onSurfaceVariant,
          backgroundColor: selected
              ? cs.secondaryContainer.withValues(alpha: 0.5)
              : null,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: SizedBox(
            height: 46,
            child: DecoratedBox(
            // Same soft surface as the groups above, so the two buttons read
            // as a footer of the menu rather than loose icons in the corner.
            decoration: BoxDecoration(
              color: cs.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
            ),
             child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (onTools != null) ...[
                    button(
                      Icons.apps_rounded,
                      context.l10n.navBarToolsLabel,
                      toolsSelected,
                      onTools!,
                    ),
                    const SizedBox(width: 16),
                  ],
                  button(
                    Icons.settings,
                    context.l10n.settingsTooltip,
                    settingsSelected,
                    onSettings,
                  ),
                  if (onDualPane != null) ...[
                    const SizedBox(width: 16),
                    button(
                      Icons.vertical_split_rounded,
                      context.l10n.dualPaneEnabledTitle,
                      dualPaneSelected,
                      onDualPane!,
                    ),
                  ],
                ],
              ),
            ),
          ),
          ),
        ),
      ],
    );
  }
}

/// The surface behind the menu: a modal [Drawer] normally, or a flat panel
/// when the menu is docked beside the content (the shell draws the divider).
class _DrawerShell extends StatelessWidget {
  const _DrawerShell({required this.docked, required this.child});

  final bool docked;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!docked) return Drawer(child: child);
    final theme = Theme.of(context);
    return Material(
      color:
          theme.drawerTheme.backgroundColor ??
          theme.colorScheme.surfaceContainerLow,
      child: child,
    );
  }
}

class _DrawerVaultRow extends ConsumerWidget {
  final VaultListItem item;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoidCallback? onLock;
  final VoidCallback? onOpenInNewTab;
  final VoidCallback? onOpenInNewWindow;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DrawerVaultRow({
    super.key,
    required this.item,
    required this.isCurrent,
    required this.onTap,
    this.onOpenInNewTab,
    this.onOpenInNewWindow,
    required this.onLock,
    required this.onEdit,
    required this.onDelete,
  });

  void _showContextMenu(BuildContext context, Offset tapPosition) {
    HapticFeedback.mediumImpact();
    final cs = Theme.of(context).colorScheme;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        if (onOpenInNewTab != null)
          PopupMenuItem(
            value: 'new_tab',
            child: Row(
              children: [
                Icon(Icons.tab_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewTab),
              ],
            ),
          ),
        if (onOpenInNewWindow != null)
          PopupMenuItem(
            value: 'new_window',
            child: Row(
              children: [
                Icon(Icons.launch_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.browserTabOpenInNewWindow),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.tune_rounded, size: 20, color: cs.onSurface),
              const SizedBox(width: 12),
              Text(context.l10n.edit),
            ],
          ),
        ),
        if (onLock != null)
          PopupMenuItem(
            value: 'lock',
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 20, color: cs.onSurface),
                const SizedBox(width: 12),
                Text(context.l10n.lockVaultTooltip),
              ],
            ),
          )
        else
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, size: 20, color: cs.error),
                const SizedBox(width: 12),
                Text(context.l10n.remove, style: TextStyle(color: cs.error)),
              ],
            ),
          ),
      ],
    ).then((action) {
      if (action == 'new_tab') onOpenInNewTab?.call();
      if (action == 'new_window') onOpenInNewWindow?.call();
      if (action == 'edit') onEdit();
      if (action == 'lock') onLock?.call();
      if (action == 'delete') onDelete();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final nameMode = ref.watch(longFileNameDisplayModeProvider);
    final isMounted = item.isMounted;
    final isUsb = item.uri.startsWith('usb:');
    final format = switch (item) {
      MountedVaultItem(:final container) => container.format,
      LockedVaultItem(:final record) => record.format,
    };

    // No resting fill on locked vaults (a subtle one appears on hover); an
    // unlocked vault gets a light tint and the open one a stronger fill.
    final tileColor = isCurrent
        ? cs.secondaryContainer.withValues(alpha: 0.7)
        : isMounted
        ? cs.secondaryContainer.withValues(alpha: 0.35)
        : Colors.transparent;

    return Material(
      color: tileColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: Builder(
        builder: (tileContext) {
          return ContextMenuRegion(
            onOpen: (pos) => _showContextMenu(context, pos),
            child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.only(left: 12, right: 6),
            hoverColor: cs.onSurface.withValues(alpha: 0.06),
            leading: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isCurrent
                    ? cs.primaryContainer
                    : (isMounted
                          ? cs.primaryContainer.withValues(alpha: 0.7)
                          : cs.surfaceContainerHighest.withValues(alpha: 0.9)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: isUsb
                  ? Icon(
                      Icons.usb_rounded,
                      size: 18,
                      color: isMounted
                          ? cs.primary
                          : cs.onSurfaceVariant.withValues(alpha: 0.9),
                    )
                  : ContainerFormatIcon(
                      format: format,
                      size: 18,
                      color: isMounted
                          ? cs.primary
                          : cs.onSurfaceVariant.withValues(alpha: 0.9),
                    ),
            ),
            title: FileNameLabel(
              text: item.name,
              mode: nameMode,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: isCurrent
                    ? FontWeight.bold
                    : (isMounted ? FontWeight.w600 : FontWeight.normal),
                color: isMounted ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
            // The lock button is always laid out, and only hidden while the
            // vault is locked (the lock icon takes its place), so the row's
            // trailing slot, and with it the room left for the name, is the
            // same size in both states.
            trailing: Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: onLock != null,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: IconButton(
                    icon: Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                    tooltip: context.l10n.lockVaultTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: onLock,
                  ),
                ),
                if (onLock == null)
                  Icon(
                    Icons.lock_rounded,
                    size: 16,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
              ],
            ),
            onLongPress: touchOnlyLongPress(() {
              final box = tileContext.findRenderObject() as RenderBox?;
              final pos = box != null
                  ? box.localToGlobal(box.size.center(Offset.zero))
                  : Offset.zero;
              _showContextMenu(context, pos);
            }),
            onTap: onTap,
            ),
          );
        },
      ),
    );
  }
}

/// "171 / 999 GB": free space over total, with the unit written once when both
/// use the same one.
String driveFreeOfTotal(int free, int total) {
  final f = formatBytes(free);
  final t = formatBytes(total);
  final fUnit = f.substring(f.lastIndexOf(' ') + 1);
  final tUnit = t.substring(t.lastIndexOf(' ') + 1);
  return fUnit == tUnit
      ? '${f.substring(0, f.lastIndexOf(' '))} / $t'
      : '$f / $t';
}

/// A thin bar showing how full a drive is; it turns to the error colour once
/// the drive is nearly full.
class DriveUsageBar extends StatelessWidget {
  const DriveUsageBar({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: fraction,
          minHeight: 5,
          color: fraction >= 0.9 ? cs.error : cs.primary,
          backgroundColor: cs.surfaceContainerHighest,
        ),
      ),
    );
  }
}

/// Re-reads the drives (their free space changes as files are written) when the
/// list first appears and every 30 seconds while it stays on screen.
class DriveListRefresher extends ConsumerStatefulWidget {
  const DriveListRefresher({super.key});

  @override
  ConsumerState<DriveListRefresher> createState() =>
      DriveListRefresherState();
}

class DriveListRefresherState extends ConsumerState<DriveListRefresher> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  void _refresh() {
    unawaited(
      ref.read(externalStorageLocationsProvider.notifier).refreshSystemVolumes(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}