import 'package:vaultexplorer/core/utils/local_storage_name.dart';
import 'dart:async';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/app_storage_vault_uri.dart';
import 'package:vaultexplorer/data/models/external_storage_location.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/dashboard/widgets/home_content_view.dart';
import 'package:vaultexplorer/features/dashboard/widgets/vault_relocation_flow.dart';
import 'package:vaultexplorer/core/widgets/activity/clipboard_fab.dart';
import 'package:vaultexplorer/core/widgets/activity/floating_activity_stack.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/full_screen_drag_drawer.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_list_item.dart';
import 'package:vaultexplorer/data/models/vault_marks.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/browser/browser_tabs_host.dart';
import 'package:vaultexplorer/features/browser/controllers/bookmark_navigation_request.dart';
import 'package:vaultexplorer/features/browser/controllers/chrome_bar_slot.dart';
import 'package:vaultexplorer/features/browser/models/browser_tab_origin.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/browser/widgets/external_file_drop_zone.dart';
import 'package:vaultexplorer/core/widgets/menus/folder_background_context_menu.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/dashboard/dashboard_toolbar_actions.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/dashboard/widgets/app_navigation_drawer.dart';
import 'package:vaultexplorer/features/dashboard/widgets/container_config_launcher.dart';
import 'package:vaultexplorer/features/dashboard/widgets/create_container_sheet.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/dashboard/widgets/usb_create_container_sheet.dart';
import 'package:vaultexplorer/features/dashboard/widgets/vault_dashboard_content_view.dart';
import 'package:vaultexplorer/features/dashboard/widgets/dashboard_app_bar.dart';
import 'package:vaultexplorer/features/decoy/local/decoy_local_repository.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_screen.dart';
import 'package:vaultexplorer/features/sync/ui/sync_status_banner.dart';
import 'package:vaultexplorer/features/unlock/app_storage_recover_runner.dart';
import 'package:vaultexplorer/features/unlock/app_storage_recover_sheet.dart';
import 'package:vaultexplorer/features/unlock/unlock_sheet.dart';
import 'package:vaultexplorer/features/unlock/usb_unlock_sheet.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/widgets/layout/adaptive_page_route.dart';
import 'package:vaultexplorer/core/windowing/secondary_windows.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart';
import 'package:vaultexplorer/core/windowing/windowed_page.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';

const _kLogTag = 'VaultDashboardScreen';

class VaultDashboard extends ConsumerStatefulWidget {
  final ValueNotifier<List<MountedContainer>>? mountedNotifier;
  final ValueNotifier<MountedContainer?>? localStorageNotifier;
  final ValueChanged<int>? onNavigateTab;
  final BrowserTabsConfig? workspaceConfig;

  /// The workspace tab this dashboard is the page of. Several Vaults tabs can
  /// be open at once, so a hosted dashboard needs to know which one it is for
  /// its own search text, toolbar actions and "am I the focused tab" checks.
  final TabId? tabId;
  final bool embedded;
  final ValueChanged<Widget?>? onFloatingActionChanged;
  final ValueChanged<Widget?>? onBottomBarChanged;

  /// Opens [container] in the browser. Home tiles and unlock flows pass
  /// [BrowserTabOrigin.home] to record that the storage was opened here.
  final void Function(MountedContainer container, {BrowserTabOrigin origin})?
  onOpenBrowser;
  final bool backPreviewOnly;

  const VaultDashboard({
    super.key,
    this.mountedNotifier,
    this.localStorageNotifier,
    this.onNavigateTab,
    this.workspaceConfig,
    this.tabId,
    this.embedded = false,
    this.onFloatingActionChanged,
    this.onBottomBarChanged,
    this.onOpenBrowser,
    this.backPreviewOnly = false,
  });

  @override
  ConsumerState<VaultDashboard> createState() => VaultDashboardState();
}

class VaultDashboardState extends ConsumerState<VaultDashboard>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  // Every mounted (non-preview) dashboard, oldest first. Tab pages are kept
  // alive, so with several Vaults tabs open each one observes the app
  // lifecycle; the work that is only needed once per resume is left to the
  // oldest one (see [didChangeAppLifecycleState]).
  static final List<VaultDashboardState> _liveInstances = [];

  // Holds this tab's bottom bar for the chrome hub. See [ChromeBarSlot].
  final ChromeBarSlot _bottomBarSlot = ChromeBarSlot();

  SessionLockController get _lockController =>
      ref.read(sessionLockControllerProvider);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isFabVisible = true;
  late final ProviderContainer _container;
  DashboardToolbarActions? _toolbarActions;

  // Cached stand-in [MountedContainer] for real device storage (see
  // buildLocalStorageContainer), refreshed whenever all-files access is
  // (re-)checked. Doubles as the "do we currently have access" flag --
  // null means no access (or not yet checked), non-null means
  // [LocalStorageCard] can render and cross-container paste can resolve
  // it. This has to be pre-built and held rather than constructed lazily
  // inside resolveContainer, because resolveContainer is a synchronous
  // callback but resolving the real storage root is async (see
  // DecoyLocalRepository.primaryRoot).
  MountedContainer? _localStorageContainer;
  MountedContainer? get localStorageContainer => _localStorageContainer;
  bool _pendingLocalStoragePermissionCheck = false;
  late final AnimationController _dashboardAppBarAnimController =
      AnimationController(vsync: this, duration: AppMotion.short2, value: 1.0);
  int? _pendingLocalStorageOriginVolId;
  // When the pending permission check was started for an external storage
  // (SD card / USB) rather than the primary local storage, this holds the
  // container to open once the grant lands (see _openLocalStorage).
  MountedContainer? _pendingLocalStorageOriginContainer;
  VaultBookmark? _pendingLocalStorageOriginBookmark;
  int _localStoragePermissionRequestId = 0;
  void showAddOptionsSheet() => _showAddOptionsSheet();

  /// Opens Local storage (or an external raw-path storage [external] --
  /// SD card / USB volume), first walking the person through granting
  /// all-files access when it is missing. Exposed so the app shell's drawer
  /// can use the same flow as the dashboard's own.
  Future<void> openLocalStorage({
    int? currentVolId,
    MountedContainer? external,
  }) =>
      _openLocalStorage(currentVolId: currentVolId, external: external);

  void reloadDashboard() {
    ref.read(vaultDashboardControllerProvider.notifier).loadAll();
  }

  BrowserTabsState? get _workspaceState {
    final config = widget.workspaceConfig;
    return config == null ? null : ref.read(browserTabsProvider(config));
  }

  BrowserTabs? get _workspaceActions {
    final config = widget.workspaceConfig;
    return config == null
        ? null
        : ref.read(browserTabsProvider(config).notifier);
  }

  Future<void> _checkStorageAccess() async {
    final hasAccess = await ref
        .read(vaultLifecycleApiProvider)
        .hasAllFilesAccess();
    if (!mounted) return;
    if (!hasAccess) {
      setState(() => _localStorageContainer = null);
      widget.localStorageNotifier?.value = null;
      return;
    }
    final displayName = localStorageDisplayName(context.l10n.localStorageCardTitle);
    final root = await const DecoyLocalRepository().primaryRoot();
    if (!mounted) return;
    setState(() {
      _localStorageContainer = buildLocalStorageContainer(
        rootPath: root.path,
        displayName: displayName,
      );
    });
    widget.localStorageNotifier?.value = _localStorageContainer;
  }

  Future<void> _handleAppResume() async {
    await _checkStorageAccess();
    if (!mounted || !_pendingLocalStoragePermissionCheck) return;
    await _finishLocalStoragePermissionRequest(
      _localStoragePermissionRequestId,
    );
  }

  // Resolves either a real, currently-mounted vault OR the cached local
  // storage pseudo-container by volId. Used as `resolveContainer` for
  // every pushed FileBrowserScreen -- vault and Local Storage alike --
  // so a cross-container paste can look up whichever side of the
  // transfer it didn't open from. A vault-only lookup here (the old
  // behavior) is exactly what caused "cross-container paste requires
  // both containers to be mounted": Local Storage never appears in
  // `state.mounted` (see getDisplayItems's doc comment), so pasting
  // between it and a vault, in either direction, always failed to
  // resolve the container it didn't open from.
  /// Public so MainShell's own file-manager launches can resolve other
  /// volumes (cross-vault paste, tabs) the same way the dashboard does.
  MountedContainer? resolveAnyContainer(int volId) =>
      _resolveAnyContainer(volId);

  MountedContainer? _resolveAnyContainer(int volId) {
    if (volId == kDecoyLocalVolId) return _localStorageContainer;
    if (volId <= kExternalStorageBaseVolId) {
      return ref
          .read(externalStorageLocationsProvider.notifier)
          .resolveContainer(volId);
    }
    for (final c in ref.read(vaultDashboardControllerProvider).mounted) {
      if (c.volId == volId) return c;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Cache the ProviderContainer so asynchronous callbacks (like auto-lock
    // and container unmounting) remain safe even after this widget is unmounted.
    _container = ProviderScope.containerOf(context, listen: false);
    if (widget.backPreviewOnly) return;
    // Session-lock wiring (configure, background/resume handling, app-lock
    // gate) lives in MainShell: Home is replaced by the vault's tab when a
    // vault is opened from it, so this widget is not always alive.
    WidgetsBinding.instance.addObserver(this);
    _liveInstances.add(this);
    _checkStorageAccess();
    _toolbarActions = _container
        .read(dashboardToolbarActionsProvider)
        .forTab(widget.tabId);
    // Published after the first frame: notifying listeners while the tree is
    // still being built would throw.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _toolbarActions!.addVault.value = showAddOptionsSheet;
      // Home is rebuilt when the person comes back from a vault's tab, and the
      // space figures it would show are from the last time they were read.
      _refreshMountedSpace();
    });
    _toolbarActions!.searchQuery.addListener(_onSearchQueryChanged);
  }

  /// Whether Home was the focused tab on the previous build, to spot the
  /// moment it becomes focused again (see [build]).
  bool? _wasActive;

  void _refreshMountedSpace() {
    unawaited(
      ref
          .read(vaultDashboardControllerProvider.notifier)
          .refreshAllContainerSpace(),
    );
  }

  bool get _isSearchFiltering =>
      (_toolbarActions?.searchQuery.value.trim().isNotEmpty ?? false);

  void _onSearchQueryChanged() {
    if (mounted) setState(() {});
  }

  /// [items] narrowed to the vaults whose name contains the toolbar's search
  /// text. Only the shown list is filtered; stored order is untouched.
  List<VaultListItem> _applySearchFilter(List<VaultListItem> items) {
    final query = _toolbarActions?.searchQuery.value.trim().toLowerCase() ?? '';
    if (query.isEmpty) return items;
    return items
        .where((item) => item.name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  void didUpdateWidget(covariant VaultDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  bool _handleDashboardScrollNotification(
    ScrollNotification notification, {
    required bool autoHideAppBar,
    required bool dashboardIsActive,
  }) {
    if (notification.metrics.axis != Axis.vertical || !dashboardIsActive) {
      return false;
    }

    void setProgress(double value) {
      final progress = value.clamp(0.0, 1.0).toDouble();
      if (_dashboardAppBarAnimController.value != progress) {
        _dashboardAppBarAnimController.value = progress;
      }
    }

    if (!autoHideAppBar) {
      if (_dashboardAppBarAnimController.value != 1.0) setProgress(1.0);
      return false;
    }

    final canScroll = notification.metrics.maxScrollExtent > 0.0;
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0.0;
      final pixels = notification.metrics.pixels;
      if (canScroll && pixels <= 0.0 && delta <= 0.0) {
        setProgress(1.0);
      } else if (delta != 0.0) {
        setProgress(
          _dashboardAppBarAnimController.value - (delta / kToolbarHeight),
        );
      }
    } else if (notification is OverscrollNotification) {
      final overscroll = notification.overscroll;
      if (overscroll != 0.0) {
        setProgress(
          _dashboardAppBarAnimController.value - (overscroll / kToolbarHeight),
        );
      }
    } else if (notification is ScrollEndNotification) {
      final pixels = notification.metrics.pixels;
      if (canScroll && pixels <= 0.0) {
        if (_dashboardAppBarAnimController.value != 1.0) {
          _dashboardAppBarAnimController.animateTo(
            1.0,
            duration: AppMotion.short2,
            curve: Curves.easeOutCubic,
          );
        }
      } else if (_dashboardAppBarAnimController.value > 0.0 &&
          _dashboardAppBarAnimController.value < 1.0) {
        _dashboardAppBarAnimController.animateTo(
          _dashboardAppBarAnimController.value >= 0.5 ? 1.0 : 0.0,
          duration: AppMotion.short2,
          curve: Curves.easeOutCubic,
        );
      }
    }
    return false;
  }

  void _handleDashboardPointerDown(PointerDownEvent _) {
    _lockController.scheduleAutoLock();
    _container
        .read(vaultDashboardControllerProvider.notifier)
        .resetAllAutoCloseTimers();
  }

  @override
  void dispose() {
    final toolbar = _toolbarActions;
    if (toolbar != null) {
      toolbar.searchQuery.removeListener(_onSearchQueryChanged);
      // Only clear what is still ours: a newer dashboard instance may have
      // registered already (Home is rebuilt when a vault replaces its tab).
      if (toolbar.addVault.value == showAddOptionsSheet) {
        toolbar.addVault.value = null;
      }
    }
    _dashboardAppBarAnimController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _liveInstances.remove(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    VeLog.d(_kLogTag, 'didChangeAppLifecycleState: $state');
    if (state == AppLifecycleState.resumed) {
      // The vault list is shared by every Vaults tab, so one of them
      // refreshing it is enough. Each tab still re-checks its own storage
      // permission flow below.
      if (_liveInstances.firstOrNull == this) {
        ref.read(vaultDashboardControllerProvider.notifier).handleRefresh();
      }
      unawaited(_handleAppResume());
    }
  }

  /// Opens [container] in an additional file-manager tab (long-press menu of
  /// the drawer's vaults and storages).
  void _openInNewTab(MountedContainer container) {
    if (!ref.read(appSettingsControllerProvider).settings.useBrowserTabs) {
      return;
    }
    if (_workspaceActions?.openTab(container) == null && mounted) {
      showAppSnackBar(
        context,
        message: context.l10n.browserTabLimitReached(kMaxBrowserTabs),
        tone: AppBannerTone.warning,
      );
    }
  }

  Widget _buildDrawer({int? currentVolId, BrowserTabsConfig? workspace}) {
    final workspaceActions = workspace == null
        ? null
        : ref.read(browserTabsProvider(workspace).notifier);
    return AppNavigationDrawer(
      currentVolId: currentVolId,
      onOpenInNewTab:
          workspaceActions == null ||
              !ref.read(appSettingsControllerProvider).settings.useBrowserTabs
          ? null
          : _openInNewTab,
      primaryLocalContainer: _localStorageContainer,
      localStorageNotifier: widget.localStorageNotifier,
      onOpenLocalStorage: () =>
          unawaited(_openLocalStorage(currentVolId: currentVolId)),
      onOpenExternalStorage: (externalContainer) => unawaited(
        _openLocalStorage(
          currentVolId: externalContainer.volId,
          external: externalContainer,
        ),
      ),
      selectedTabIndex: 0,
      onSelectTab: widget.onNavigateTab,
      keepBrowserTabsOnNavigate:
          widget.onOpenBrowser != null && workspaceActions != null,
      onSelectContainer: (newContainer) {
        // Inside the tabbed file manager the drawer switches the *active tab*
        // instead of replacing the whole route (which would drop every tab).
        if (workspaceActions != null) {
          if (widget.onOpenBrowser != null) {
            widget.onOpenBrowser!(newContainer);
          } else {
            workspaceActions.replaceActive(newContainer);
          }
          return;
        }
        if (currentVolId == null) {
          Navigator.push(context, _buildBrowserRoute(newContainer));
        } else {
          Navigator.pushReplacement(context, _buildBrowserRoute(newContainer));
        }
      },
      onUnlockVault: openItem,
      onOpenCategory: (category) {
        if (workspaceActions != null) {
          final tabId = workspaceActions.openCategoryTab(
            category,
            primaryLocalContainer: _localStorageContainer,
            includeVaults: true,
          );
          if (tabId == null && mounted) {
            showAppSnackBar(
              context,
              message: context.l10n.browserTabLimitReached(kMaxBrowserTabs),
              tone: AppBannerTone.warning,
            );
          }
          return;
        }
      },
      onAddVault: _showAddOptionsSheet,
    );
  }

  Route<void> _buildBrowserRoute(MountedContainer container) {
    return buildBrowserTabsRoute(
      container: container,
      resolveContainer: _resolveAnyContainer,
      mountedContainers: () =>
          ref.read(vaultDashboardControllerProvider).mounted,
      primaryLocalContainer: () => _localStorageContainer,
      drawerBuilder: (workspace, volId) =>
          _buildDrawer(currentVolId: volId, workspace: workspace),
      // Unknown / on-device volIds are ignored by the controller, which
      // matches the old local-storage route's no-op callback.
      userActivityFor: (volId) =>
          () => ref
              .read(vaultDashboardControllerProvider.notifier)
              .onUserActivityForContainer(volId),
    );
  }

  Route<void> _buildLocalStorageRoute(MountedContainer container) =>
      _buildBrowserRoute(container);

  Future<void> _openLocalStorage({
    int? currentVolId,
    MountedContainer? external,
    VaultBookmark? pendingBookmark,
  }) async {
    if (currentVolId == kDecoyLocalVolId) return;

    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final hasAccess = await lifecycle.hasAllFilesAccess();
    if (!mounted) return;

    if (hasAccess) {
      await _navigateToLocalStorage(
        currentVolId,
        target: external,
        bookmark: pendingBookmark,
      );
      return;
    }

    final shouldRequestAccess = await showAppConfirmDialog(
      context,
      title: context.l10n.localStoragePermissionTitle,
      message: context.l10n.filesPermissionMessage,
      confirmLabel: context.l10n.localStorageGrantAccess,
    );
    if (!mounted) return;
    if (!shouldRequestAccess) {
      await _promptToHideStorageLocations();
      return;
    }

    final sdkInt = await lifecycle.getAndroidSdkInt();
    if (!mounted) return;
    if (sdkInt >= 30) {
      final requestId = ++_localStoragePermissionRequestId;
      _pendingLocalStoragePermissionCheck = true;
      _pendingLocalStorageOriginVolId = external?.volId ?? currentVolId;
      _pendingLocalStorageOriginContainer = external;
      _pendingLocalStorageOriginBookmark = pendingBookmark;
      final settingsOpened = await lifecycle.requestAllFilesAccess(
        openSettings: true,
      );
      if (!mounted) return;

      final accessGranted = await lifecycle.hasAllFilesAccess();
      if (accessGranted || !settingsOpened) {
        await _finishLocalStoragePermissionRequest(requestId);
      }
      return;
    }

    final granted = await lifecycle.requestAllFilesAccess();
    if (!mounted) return;
    if (!granted) {
      await _promptToHideStorageLocations();
      return;
    }

    await _navigateToLocalStorage(
      currentVolId,
      target: external,
      bookmark: pendingBookmark,
    );
  }

  Future<void> _finishLocalStoragePermissionRequest(int requestId) async {
    if (!mounted ||
        !_pendingLocalStoragePermissionCheck ||
        requestId != _localStoragePermissionRequestId) {
      return;
    }

    final granted = await ref
        .read(vaultLifecycleApiProvider)
        .hasAllFilesAccess();
    if (!mounted ||
        !_pendingLocalStoragePermissionCheck ||
        requestId != _localStoragePermissionRequestId) {
      return;
    }

    final originVolId = _pendingLocalStorageOriginVolId;
    final originContainer = _pendingLocalStorageOriginContainer;
    final originBookmark = _pendingLocalStorageOriginBookmark;
    _pendingLocalStoragePermissionCheck = false;
    _pendingLocalStorageOriginVolId = null;
    _pendingLocalStorageOriginContainer = null;
    _pendingLocalStorageOriginBookmark = null;

    if (granted) {
      await _navigateToLocalStorage(
        originVolId,
        target: originContainer,
        bookmark: originBookmark,
      );
    } else {
      await _promptToHideStorageLocations();
    }
  }

  Future<void> _promptToHideStorageLocations() async {
    if (!mounted) return;
    final shouldHide = await showAppConfirmDialog(
      context,
      title: context.l10n.hideStorageLocationsTitle,
      message: context.l10n.hideStorageLocationsPrompt,
      confirmLabel: context.l10n.hide,
    );
    if (!mounted || !shouldHide) return;
    await ref
        .read(appSettingsControllerProvider.notifier)
        .updateSettings(
          (settings) => settings.copyWith(showStorageLocationsInDrawer: false),
        );
  }

  Future<void> _navigateToLocalStorage(
    int? currentVolId, {
    MountedContainer? target,
    VaultBookmark? bookmark,
  }) async {
    var container = target ?? _localStorageContainer;
    if (container == null) {
      // Shouldn't normally happen -- _checkStorageAccess populates this
      // before the card is even shown -- but fall back to resolving it
      // fresh rather than doing nothing if the cache is somehow empty.
      final root = await const DecoyLocalRepository().primaryRoot();
      if (!mounted) return;
      container = buildLocalStorageContainer(
        rootPath: root.path,
        displayName: localStorageDisplayName(context.l10n.localStorageCardTitle),
      );
      setState(() => _localStorageContainer = container);
      widget.localStorageNotifier?.value = container;
    }
    final requests = ref.read(bookmarkNavigationRequestsProvider.notifier);
    if (widget.onOpenBrowser != null) {
      widget.onOpenBrowser!(container);
      if (bookmark != null) requests.request(container.volId, bookmark);
      return;
    }
    final tabs = _workspaceState;
    final actions = _workspaceActions;
    if (tabs != null && actions != null) {
      actions.replaceActive(container);
      if (bookmark != null) requests.request(container.volId, bookmark);
      return;
    }
    if (bookmark != null) requests.request(container.volId, bookmark);
    if (currentVolId == null) {
      await Navigator.push(context, _buildLocalStorageRoute(container));
    } else {
      await Navigator.pushReplacement(
        context,
        _buildLocalStorageRoute(container),
      );
    }
  }

  Future<void> _showUnlockSheet({
    String? uri,
    String? name,
    List<String>? droppedPaths,
  }) async {
    final dashboardController = _container.read(
      vaultDashboardControllerProvider.notifier,
    );
    final state = _container.read(vaultDashboardControllerProvider);
    if (uri != null && state.mounted.any((c) => c.uri == uri)) {
      showAppSnackBar(context, message: context.l10n.containerAlreadyMounted);
      return;
    }
    if (state.actionInFlight) return;
    dashboardController.setActionInFlight(true);

    final record = uri != null ? state.records[uri] : null;
    // Read the live settings so recently toggled defaults apply on the very next unlock.
    final liveSettings = _container.read(appSettingsControllerProvider).settings;
    final docProvider =
        record?.documentProvider ?? liveSettings.defaultDocumentProvider;
    final mountTarget = record?.desktopMountTarget ?? DesktopMountTarget.inherit;
    final autoMountFolders =
        record?.documentProviderFolders
            .where((f) => f.autoMount)
            .map((f) => f.path)
            .toList() ??
        const <String>[];
    final autoOpen = liveSettings.autoOpenOnUnlock;

    MountedContainer? newlyMountedContainer;
    try {
      String? rememberedPassword;
      if (uri != null &&
          record?.unlockMethod == ContainerUnlockMethod.rememberPassword) {
        rememberedPassword = await _container
            .read(containerRepositoryProvider)
            .getPassword(uri);
      }
      if (!mounted) return;
      final l10n = context.l10n;
      final windowTitle = uri == null
          ? l10n.mountContainerTitle
          : (name == null || name.isEmpty)
          ? l10n.unlockContainerTitle
          : '${l10n.unlockContainerTitle} – $name';
      // On Linux and Windows the unlock page is a window of its own; elsewhere
      // it is the page / dialog it has always been. A new mount needs room for
      // the file picker and the container-kind switch.
      final inWindow = await pushWindowedPage(
        context,
        key: 'unlock:${uri ?? 'new'}',
        title: windowTitle,
        size: uri == null ? const Size(480, 520) : const Size(480, 560),
        // Tapping the dimmed area closes the dialog like its X does.
        dismissOnTapOutside: true,
        builder: (_) => SkinAreaScope(
          area: SkinArea.dashboard,
          child: UnlockSheet(
            onMounted: (container, {record}) {
              dashboardController.onContainerMounted(
                container,
                record: record,
              );
              newlyMountedContainer = container;
              if (autoOpen && widget.onOpenBrowser != null) {
                widget.onOpenBrowser!(container, origin: BrowserTabOrigin.home);
              }
            },
            openBrowserRoute: autoOpen && widget.onOpenBrowser == null
                ? (container) => _buildBrowserRoute(container)
                : null,
            initialUri: uri,
            initialName: name,
            droppedPaths: droppedPaths,
            prefillPassword: rememberedPassword,
            documentProvider: docProvider,
            mountTarget: mountTarget,
            autoMountFolders: autoMountFolders,
            mountedUris: state.mounted.map((c) => c.uri).toList(),
          ),
        ),
      );
      await dashboardController.loadAll();
      final unlocked = newlyMountedContainer;
      if (unlocked != null) {
        await dashboardController.refreshContainerSpace(unlocked.volId);
        // The unlock window cannot open the vault in the main window's
        // navigator itself (a window has its own), so do it now that the
        // window is gone. In-window pages replace themselves with the route.
        if (inWindow && mounted && autoOpen && widget.onOpenBrowser == null) {
          await Navigator.push(context, _buildBrowserRoute(unlocked));
        }
      }
    } finally {
      // Opening a vault can replace the dashboard tab while this route is
      // still open. The shared controller outlives that widget, so always
      // release the guard even if the dashboard itself has been disposed.
      dashboardController.setActionInFlight(false);
    }
  }

  /// A search of app storage by password is already running.
  bool _appStorageSearchRunning = false;

  /// Android: adds vaults back from app storage by password alone, with no
  /// picker and no list (see [AppStorageRecoverSheet]) -- the way back to the
  /// ones a Level 2 panic purge made the app forget.
  Future<void> _showAppStorageRecoverSheet() async {
    if (!mounted) return;
    await pushWindowedPage(
      context,
      key: 'appStorageRecover',
      title: context.l10n.appStorageRecoverTitle,
      size: const Size(460, 380),
      builder: (_) => SkinAreaScope(
        area: SkinArea.dashboard,
        child: AppStorageRecoverSheet(onSubmit: _startAppStorageSearch),
      ),
    );
  }

  /// Starts the search and shows the one notice it ever shows. The notice is
  /// the same whatever app storage holds, and a second submit while a search
  /// runs gets it too, so nothing on screen depends on what is there.
  void _startAppStorageSearch(String password) {
    if (mounted) {
      showAppSnackBar(context, message: context.l10n.appStorageRecoverSearching);
    }
    if (_appStorageSearchRunning) return;
    _appStorageSearchRunning = true;
    unawaited(_runAppStorageSearch(password));
  }

  Future<void> _runAppStorageSearch(String password) async {
    final dashboardController = _container.read(
      vaultDashboardControllerProvider.notifier,
    );
    final state = _container.read(vaultDashboardControllerProvider);
    final l10n = context.l10n;
    final autoOpen = _container
        .read(appSettingsControllerProvider)
        .settings
        .autoOpenOnUnlock;
    try {
      final recovered = await recoverAppStorageVaults(
        _container,
        password: password,
        l10n: l10n,
        documentProvider: state.appSettings.defaultDocumentProvider,
        mountedUris: state.mounted.map((c) => c.uri).toList(),
        isCancelled: () => !mounted,
      );
      if (recovered.isEmpty) return;
      for (final r in recovered) {
        dashboardController.onContainerMounted(r.container, record: r.record);
      }
      await dashboardController.loadAll();
      for (final r in recovered) {
        await dashboardController.refreshContainerSpace(r.container.volId);
      }
      // One vault opens straight away, as after a normal unlock; several just
      // appear on the list rather than picking one for the user.
      if (recovered.length == 1 && mounted && autoOpen) {
        final opened = recovered.first.container;
        if (widget.onOpenBrowser != null) {
          widget.onOpenBrowser!(opened, origin: BrowserTabOrigin.home);
        } else {
          await Navigator.push(context, _buildBrowserRoute(opened));
        }
      }
    } catch (e) {
      VeLog.w(_kLogTag, 'Searching app storage failed', e);
    } finally {
      _appStorageSearchRunning = false;
    }
  }

  /// Desktop: container files or a vault folder dragged in from the OS file
  /// manager and dropped on the dashboard. One that is already on the
  /// dashboard behaves like tapping its card (opened if it is unlocked, else
  /// the unlock sheet with its saved settings); anything else opens the
  /// add-a-vault sheet with the drop already selected.
  Future<void> _handleExternalVaultDrop(List<String> paths) async {
    if (!mounted || paths.isEmpty) return;
    final controller = ref.read(vaultDashboardControllerProvider.notifier);
    if (ref.read(vaultDashboardControllerProvider).actionInFlight) return;
    if (paths.length == 1) {
      final known = controller
          .getDisplayItems()
          .where((item) => p.equals(item.uri, paths.single))
          .firstOrNull;
      if (known != null) {
        openItem(known);
        return;
      }
    }
    await _showUnlockSheet(droppedPaths: paths);
  }

  Future<void> _showUsbUnlockSheet({ContainerRecord? existingRecord}) async {
    final dashboardController = _container.read(
      vaultDashboardControllerProvider.notifier,
    );
    final state = _container.read(vaultDashboardControllerProvider);
    if (state.actionInFlight) return;
    dashboardController.setActionInFlight(true);

    // Read the live setting. `state.appSettings` is a snapshot that is only
    // refreshed by loadAll(), so right after the toggle was changed it still
    // held the old value for exactly one unlock attempt.
    final autoOpen = _container
        .read(appSettingsControllerProvider)
        .settings
        .autoOpenOnUnlock;

    MountedContainer? newlyMountedContainer;
    try {
      String? rememberedPassword;
      if (existingRecord != null &&
          existingRecord.unlockMethod ==
              ContainerUnlockMethod.rememberPassword) {
        rememberedPassword = await _container
            .read(containerRepositoryProvider)
            .getPassword(existingRecord.uri);
      }
      if (!mounted) return;
      await Navigator.push(
        context,
        adaptivePageRoute(
          context,
          // Tapping the dimmed area closes it like the X does. Nothing is lost:
          // the dialog only holds a password the person can type again, and an
          // unlock in progress still goes through the page's own back handling.
          dismissOnTapOutside: true,
          builder: (_) => SkinAreaScope(
            area: SkinArea.dashboard,
            child: UsbUnlockSheet(
              onMounted: (container, {record}) {
                dashboardController.onContainerMounted(
                  container,
                  record: record,
                );
                newlyMountedContainer = container;
                if (autoOpen && widget.onOpenBrowser != null) {
                  widget.onOpenBrowser!(
                    container,
                    origin: BrowserTabOrigin.home,
                  );
                }
              },
              onReconnected: (container, migratedRecord, oldUri) {
                dashboardController.onUsbContainerReconnected(
                  container,
                  migratedRecord,
                  oldUri,
                );
                newlyMountedContainer = container;
              },
              openBrowserRoute: autoOpen && widget.onOpenBrowser == null
                  ? (container) => _buildBrowserRoute(container)
                  : null,
              documentProvider:
                  existingRecord?.documentProvider ??
                  _container
                      .read(appSettingsControllerProvider)
                      .settings
                      .defaultDocumentProvider,
              mountTarget:
                  existingRecord?.desktopMountTarget ??
                  DesktopMountTarget.inherit,
              autoMountFolders:
                  existingRecord?.documentProviderFolders
                      .where((f) => f.autoMount)
                      .map((f) => f.path)
                      .toList() ??
                  const <String>[],
              existingRecord: existingRecord,
              prefillPassword: rememberedPassword,
            ),
          ),
        ),
      );
      await dashboardController.loadAll();
      if (newlyMountedContainer != null) {
        await dashboardController.refreshContainerSpace(
          newlyMountedContainer!.volId,
        );
      }
    } finally {
      dashboardController.setActionInFlight(false);
    }
  }

  void _showUsbCreateSheet() {
    final state = ref.read(vaultDashboardControllerProvider);
    if (state.actionInFlight) return;
    ref.read(vaultDashboardControllerProvider.notifier).setActionInFlight(true);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(
          area: SkinArea.dashboard,
          child: const UsbCreateContainerSheet(),
        ),
      ),
    ).whenComplete(() {
      if (mounted) {
        ref
            .read(vaultDashboardControllerProvider.notifier)
            .setActionInFlight(false);
      }
    });
  }

  Future<void> _showCreateSheet() async {
    final state = ref.read(vaultDashboardControllerProvider);
    if (state.actionInFlight) return;
    ref.read(vaultDashboardControllerProvider.notifier).setActionInFlight(true);
    try {
      if (!mounted) return;
      final l10n = context.l10n;
      final messengerContext = context;
      // On Linux and Windows the wizard is a window of its own; elsewhere it is
      // the full-screen page it has always been.
      final inWindow = SecondaryWindows.instance.open(
        key: 'create:vault',
        title: l10n.createEncryptedContainerTitle,
        size: const Size(580, 700),
        constraints: const BoxConstraints(minWidth: 500, minHeight: 540),
        onCreated: (entry) => unawaited(
          centerWindowOver(
            entry.viewId,
            overViewId: View.maybeOf(messengerContext)?.viewId,
          ),
        ),
        builder: (_) => SkinAreaScope(
          area: SkinArea.dashboard,
          child: CreateContainerSheet(
            // The window closes itself and takes its snackbar with it, so the
            // dashboard reports the success.
            onCreated: (isFolderVault) {
              if (!mounted) return;
              showAppSnackBar(
                messengerContext,
                message: isFolderVault
                    ? l10n.vaultCreatedSuccessfully
                    : l10n.containerFileCreatedSuccessfully,
                tone: AppBannerTone.success,
              );
            },
          ),
        ),
      );
      if (inWindow) {
        await SecondaryWindows.instance.entryFor('create:vault')?.closed;
      } else {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SkinAreaScope(
              area: SkinArea.dashboard,
              child: const CreateContainerSheet(),
            ),
          ),
        );
      }
      if (mounted) {
        await ref.read(vaultDashboardControllerProvider.notifier).loadAll();
      }
    } finally {
      if (mounted) {
        ref
            .read(vaultDashboardControllerProvider.notifier)
            .setActionInFlight(false);
      }
    }
  }

  Future<void> _showAddOptionsSheet() async {
    final state = ref.read(vaultDashboardControllerProvider);
    if (state.actionInFlight) return;
    ref.read(vaultDashboardControllerProvider.notifier).setActionInFlight(true);

    bool hasUsb = false;
    if (PlatformFeatures.usbHost) {
      try {
        final devices = await ref
            .read(vaultLifecycleApiProvider)
            .listUsbDevices();
        hasUsb = devices.isNotEmpty;
      } catch (e) {
        VeLog.w(_kLogTag, 'USB device enumeration failed', e);
      }
    }
    // Android offers the entry once a drive is attached. On desktop the disks are always there to look at, and an
    // empty list (no permission to read them) is explained inside the sheet, so the entry is always offered.
    final canMountDrive = PlatformFeatures.usbHost
        ? hasUsb
        : PlatformFeatures.driveMount;

    if (!mounted) return;
    ref
        .read(vaultDashboardControllerProvider.notifier)
        .setActionInFlight(false);
    unawaited(HapticFeedback.lightImpact());

    final cs = Theme.of(context).colorScheme;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // Scroll-controlled in portrait as well as landscape: without it the sheet is capped at 9/16 of the screen
    // height, and with five entries (or larger text, or subtitles that wrap) the last one, "Create new container",
    // fell below the edge. The scroll view is the backstop for when even the full height is not enough.
    unawaited(showAdaptiveSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Half the width keeps a bottom sheet from stretching across a phone held
      // sideways. It must not apply to the dialog a tablet or desktop gets: the
      // width it was measured against there is the content area beside the
      // sidebar, so the dialog came out about 330 px wide with every subtitle
      // wrapped onto a second line.
      constraints: isLandscape && !prefersSheetDialog(context)
          ? BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.5)
          : null,
      builder: (sheetContext) => AppBottomSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: Text(
                  context.l10n.addAVaultTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 4),
              SheetOptionTile(
                icon: Icons.lock_open_rounded,
                iconColor: cs.primary,
                title: context.l10n.mountExistingContainerTitle,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showUnlockSheet();
                },
              ),
              // App storage is Android-only. Shown whether or not it holds
              // anything, so the entry itself says nothing about what is there.
              if (PlatformFeatures.isAndroid)
                SheetOptionTile(
                  icon: Icons.inventory_2_outlined,
                  iconColor: cs.tertiary,
                  title: context.l10n.mountAppStorageVaultTitle,
                  subtitle: context.l10n.mountAppStorageVaultSubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showAppStorageRecoverSheet();
                  },
                ),
              if (canMountDrive)
                SheetOptionTile(
                  icon: PlatformFeatures.isDesktop
                      ? Icons.storage_rounded
                      : Icons.usb_rounded,
                  iconColor: cs.tertiary,
                  title: PlatformFeatures.isDesktop
                      ? context.l10n.mountDriveTitle
                      : context.l10n.mountUsbDriveTitle,
                  subtitle: PlatformFeatures.isDesktop
                      ? context.l10n.mountDriveSubtitle
                      : context.l10n.mountUsbDriveSubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showUsbUnlockSheet();
                  },
                ),
              if (hasUsb) ...[
                SheetOptionTile(
                  icon: Icons.usb_off_rounded,
                  iconColor: cs.error,
                  title: context.l10n.formatUsbDriveTitle,
                  subtitle: context.l10n.formatUsbDriveSubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showUsbCreateSheet();
                  },
                ),
              ],
              SheetOptionTile(
                icon: Icons.add_box_rounded,
                iconColor: cs.secondary,
                title: context.l10n.createNewContainerTitle,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showCreateSheet();
                },
              ),
            ],
          ),
        ),
      ),
    ));
  }

  /// What a right-click on the empty part of the Home page offers: the ways
  /// of adding a vault that [_showAddOptionsSheet] lists on desktop (there is
  /// no app storage or USB host there), as a menu at the pointer.
  List<Widget> _buildAddVaultMenuEntries(BuildContext menuContext) {
    // A vault is being added or unlocked already: the sheets would stack.
    if (ref.read(vaultDashboardControllerProvider).actionInFlight) {
      return const <Widget>[];
    }
    final cs = Theme.of(menuContext).colorScheme;
    final l10n = menuContext.l10n;
    return <Widget>[
      MenuItemButton(
        leadingIcon: Icon(Icons.lock_open_rounded, color: cs.primary),
        onPressed: () {
          _showUnlockSheet();
        },
        child: Text(l10n.mountExistingContainerTitle),
      ),
      if (PlatformFeatures.driveMount)
        MenuItemButton(
          leadingIcon: Icon(Icons.storage_rounded, color: cs.tertiary),
          onPressed: () {
            _showUsbUnlockSheet();
          },
          child: Text(l10n.mountDriveTitle),
        ),
      MenuItemButton(
        leadingIcon: Icon(Icons.add_box_rounded, color: cs.secondary),
        onPressed: () {
          _showCreateSheet();
        },
        child: Text(l10n.createNewContainerTitle),
      ),
    ];
  }

  void _showContainerConfig({
    required String uri,
    required String currentLabel,
  }) {
    HapticFeedback.mediumImpact();
    openContainerConfig(context, uri: uri, currentLabel: currentLabel);
  }

  Future<void> _openBrowser(MountedContainer container) async {
    final openBrowser = widget.onOpenBrowser;
    if (openBrowser != null) {
      openBrowser(container, origin: BrowserTabOrigin.home);
      return;
    }
    await Navigator.push(context, _buildBrowserRoute(container));
    if (mounted) {
      unawaited(ref
          .read(vaultDashboardControllerProvider.notifier)
          .refreshContainerSpace(container.volId));
    }
  }

  void openItem(VaultListItem item) {
    switch (item) {
      case MountedVaultItem(:final container):
        _openBrowser(container);
      case LockedVaultItem(:final record):
        record.isUsbSource
            ? _showUsbUnlockSheet(existingRecord: record)
            : _showUnlockSheet(uri: item.uri, name: item.name);
    }
  }

  void _requestEdit(VaultListItem item) {
    _showContainerConfig(uri: item.uri, currentLabel: item.name);
  }

  void _requestDelete(VaultListItem item) {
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
      // Forgetting the entry would strand the files where nothing can reach them: this deletes the
      // vault (after asking) or moves it out instead.
      unawaited(removeAppStorageVault(context, ref, record: record));
      return;
    }
    ref
        .read(vaultDashboardControllerProvider.notifier)
        .handleSwipeToRemove(item.uri, record);
  }

  /// The Home page: the vaults, storage locations, bookmarks, and category
  /// shortcuts the user chose to show, on the screen the app opens on.
  Widget _buildBody(
    List<VaultListItem> displayItems,
    VaultDashboardViewState state,
    AppSettings appSettings, {
    required Set<String> collapsedBookmarkGroupUris,
    bool loadBookmarks = true,
  }) {
    final externalStorages = ref.watch(externalStorageLocationsProvider);
    final bookmarkContainers = loadBookmarks
        ? <MountedContainer>[
            for (final item in displayItems)
              if (item is MountedVaultItem) item.container,
            ?_localStorageContainer,
            for (final loc in externalStorages)
              buildExternalStorageContainer(
                rootPath: loc.resolvedUri,
                displayName: loc.displayName,
                volId: loc.volId,
              ),
          ]
        : const <MountedContainer>[];
    final hasVaults = displayItems.isNotEmpty || _isSearchFiltering;

    return HomeContentView(
      searching: _isSearchFiltering,
      hasVaults: hasVaults,
      isLoadingVaults: state.isLoading,
      vaults: VaultDashboardContentView(
        items: displayItems,
        state: state,
        settings: appSettings,
        onAdd: _showAddOptionsSheet,
        reorderEnabled: !_isSearchFiltering,
        filteredEmpty: _isSearchFiltering && displayItems.isEmpty,
        onOpen: openItem,
        onEdit: _requestEdit,
        onDelete: _requestDelete,
        shrinkWrap: true,
      ),
      bookmarkContainers: bookmarkContainers,
      collapsedBookmarkGroupUris: collapsedBookmarkGroupUris,
      onToggleBookmarkGroup: (uri) => unawaited(
        ref
            .read(fileManagerToolbarSettingsProvider(null).notifier)
            .toggleBookmarkGroupCollapsed(uri),
      ),
      onOpenBookmark: (container, bookmark, {required bool inNewTab}) =>
          unawaited(_openBookmark(container, bookmark, inNewTab: inNewTab)),
      onManageBookmarks: _manageBookmarks,
      canOpenBookmarkInNewTab:
          appSettings.useBrowserTabs && _workspaceActions != null,
      onOpenLocalStorage: () => unawaited(_openLocalStorage()),
      onOpenStorageLocation: (loc) => unawaited(_openStorageLocation(loc)),
      // Categories open as tabs, so they need the tab workspace.
      onOpenCategory: widget.workspaceConfig == null ? null : _openCategory,
    );
  }

  /// Opens a bookmarked folder or file from the Home page.
  Future<void> _openBookmark(
    MountedContainer container,
    VaultBookmark bookmark, {
    required bool inNewTab,
  }) async {
    if (container.isPrimaryLocalStorage) {
      final hasAccess = await ref
          .read(vaultLifecycleApiProvider)
          .hasAllFilesAccess();
      if (!mounted) return;
      if (!hasAccess) {
        await _openLocalStorage(pendingBookmark: bookmark);
        return;
      }
    } else if (container.isExternalStorage) {
      final loc = ref
          .read(externalStorageLocationsProvider)
          .where((l) => l.volId == container.volId)
          .firstOrNull;
      if (loc == null) return;
      if (!loc.resolvedUri.startsWith('content://')) {
        final hasAccess = await ref
            .read(vaultLifecycleApiProvider)
            .hasAllFilesAccess();
        if (!mounted) return;
        if (!hasAccess) {
          await _openLocalStorage(
            currentVolId: container.volId,
            external: container,
            pendingBookmark: bookmark,
          );
          return;
        }
      }
      final accessible = await ref
          .read(externalStorageLocationsProvider.notifier)
          .isAccessible(loc);
      if (!mounted) return;
      if (!accessible) {
        showAppSnackBar(
          context,
          message: context.l10n.storageLocationUnavailable(loc.displayName),
          tone: AppBannerTone.warning,
        );
        return;
      }
    }

    final requests = ref.read(bookmarkNavigationRequestsProvider.notifier);
    final tabsEnabled = ref
        .read(appSettingsControllerProvider)
        .settings
        .useBrowserTabs;
    final actions = _workspaceActions;

    if (inNewTab && tabsEnabled && actions != null) {
      final tabId = actions.openTab(
        container,
        origin: BrowserTabOrigin.home,
      );
      if (tabId == null) {
        showAppSnackBar(
          context,
          message: context.l10n.browserTabLimitReached(kMaxBrowserTabs),
          tone: AppBannerTone.warning,
        );
        return;
      }
      requests.request(container.volId, bookmark);
      return;
    }

    if (widget.onOpenBrowser != null) {
      widget.onOpenBrowser!(container, origin: BrowserTabOrigin.home);
      requests.request(container.volId, bookmark);
      return;
    }

    if (_workspaceState != null && actions != null) {
      actions.replaceActive(container, origin: BrowserTabOrigin.home);
      requests.request(container.volId, bookmark);
      return;
    }

    requests.request(container.volId, bookmark);
    await _openBrowser(container);
  }

  void _manageBookmarks(MountedContainer container) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SkinAreaScope(
          area: SkinArea.settings,
          child: FileManagerBookmarksScreen(container: container),
        ),
      ),
    );
  }

  /// A storage location the user added (or a drive the system lists), opened
  /// from its Home tile the same way the side menu opens it.
  Future<void> _openStorageLocation(ExternalStorageLocation loc) async {
    final container = buildExternalStorageContainer(
      rootPath: loc.resolvedUri,
      displayName: loc.displayName,
      volId: loc.volId,
    );
    // Raw-path volumes (SD card / USB) go through the all-files-access flow,
    // like Local Storage; a missing grant would otherwise only be reported as
    // "unavailable" below.
    if (!loc.resolvedUri.startsWith('content://')) {
      await _openLocalStorage(
        currentVolId: container.volId,
        external: container,
      );
      return;
    }
    final accessible = await ref
        .read(externalStorageLocationsProvider.notifier)
        .isAccessible(loc);
    if (!mounted) return;
    if (!accessible) {
      showAppSnackBar(
        context,
        message: context.l10n.storageLocationUnavailable(loc.displayName),
        tone: AppBannerTone.warning,
      );
      return;
    }
    await _openBrowser(container);
  }

  /// A category tile: opens a tab gathering that kind of file from every
  /// storage, as the side menu's category shortcut does.
  void _openCategory(FileCategory category) {
    final actions = _workspaceActions;
    if (actions == null) return;
    final tabId = actions.openCategoryTab(
      category,
      primaryLocalContainer: _localStorageContainer,
      includeVaults: true,
    );
    if (tabId == null && mounted) {
      showAppSnackBar(
        context,
        message: context.l10n.browserTabLimitReached(kMaxBrowserTabs),
        tone: AppBannerTone.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vaultDashboardControllerProvider);
    final appSettingsState = ref.watch(appSettingsControllerProvider);
    final toolbarSettings = ref.watch(fileManagerToolbarSettingsProvider(null));
    final appSettings = appSettingsState.settings;
    final displayItems = _applySearchFilter(
      ref.read(vaultDashboardControllerProvider.notifier).getDisplayItems(),
    );

    if (widget.backPreviewOnly) {
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: _buildBody(
          displayItems,
          state,
          appSettings,
          collapsedBookmarkGroupUris:
              toolbarSettings.config.collapsedBookmarkGroupUris,
          loadBookmarks: false,
        ),
      );
    }

    if (widget.mountedNotifier != null) {
      widget.mountedNotifier!.value = List.unmodifiable(state.mounted);
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final double undoBarHeight = 64.0 + (bottomInset > 0 ? bottomInset : 16.0);
    final workspaceConfig = widget.workspaceConfig;
    // Only whether this Vaults tab is the focused one matters here. Watching
    // the whole workspace state rebuilt the Dashboard on every unrelated tab
    // change.
    final ownTabId = widget.tabId;
    final dashboardIsActive = workspaceConfig == null
        ? true
        : ref.watch(
            activeBrowserTabProvider(workspaceConfig).select(
              (tab) =>
                  tab == null ||
                  (ownTabId == null ? tab.isDashboard : tab.tabId == ownTabId),
            ),
          );
    // Coming back to Home from another tab: the vaults' used/free bars were
    // read before whatever changed them, so read them again.
    if (!widget.backPreviewOnly) {
      if (dashboardIsActive && _wasActive == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _refreshMountedSpace();
        });
      }
      _wasActive = dashboardIsActive;
    }
    // In a hosted tab the shell owns a fixed app bar, so dashboard scrolling
    // never collapses or resizes it. Standalone mode retains its old behavior.
    final autoHideAppBar =
        !widget.embedded && toolbarSettings.config.autoHideAppBar;
    const dashboardAppBar = DashboardAppBar();

    final dashboardScrollContent = NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _handleDashboardScrollNotification(
          notification,
          autoHideAppBar: autoHideAppBar,
          dashboardIsActive: dashboardIsActive,
        );
        if (notification is UserScrollNotification &&
            notification.metrics.axis == Axis.vertical) {
          final direction = notification.direction;
          if (direction == ScrollDirection.forward) {
            if (!_isFabVisible) setState(() => _isFabVisible = true);
          } else if (direction == ScrollDirection.reverse) {
            if (_isFabVisible) setState(() => _isFabVisible = false);
          }
        }
        return false;
      },
      child: Column(
        children: [
          SyncStatusBanner(
            onOpen: (item) => unawaited(_openBrowser(item.vault)),
          ),
          Expanded(
            // Desktop: a right-click on the empty part of the page offers the
            // same ways of adding a vault as the add button. Every card and
            // tile claims its own right-click, so this only opens on a click
            // none of them took.
            child: FolderBackgroundContextMenu(
              enabled: PlatformFeatures.isDesktop,
              menuBuilder: _buildAddVaultMenuEntries,
              child: _buildBody(
                displayItems,
                state,
                appSettings,
                collapsedBookmarkGroupUris:
                    toolbarSettings.config.collapsedBookmarkGroupUris,
              ),
            ),
          ),
        ],
      ),
    );
    // Desktop: container files / vault folders dragged in from the OS file
    // manager. Off while a vault is being added or unlocked, and only on the
    // Home tab that is actually showing.
    final dashboardContent = ExternalFileDropZone(
      label: context.l10n.dropVaultOverlayLabel,
      enabled: !state.actionInFlight,
      isActive: () => mounted && dashboardIsActive,
      onDropped: (paths) => unawaited(_handleExternalVaultDrop(paths)),
      child: dashboardScrollContent,
    );

     final Widget? dashboardFloatingAction = PlatformFeatures.isDesktop
        ? null
        : AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            offset: _isFabVisible ? Offset.zero : const Offset(0, 2),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _isFabVisible ? 1.0 : 0.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const ClipboardFab(heroTag: 'dashboard_clipboard_fab'),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: FloatingActionButton(
                      onPressed: _isFabVisible ? _showAddOptionsSheet : null,
                      child: const Icon(Icons.add_rounded, size: 28),
                    ),
                  ),
                ],
              ),
            ),
          );
    final dashboardBottomBar = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: state.showUndoBar ? undoBarHeight : 0.0,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Container(
          height: undoBarHeight,
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            bottomInset > 0 ? bottomInset : 16.0,
          ),
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            offset: state.showUndoBar ? Offset.zero : const Offset(0, 1.5),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: state.showUndoBar ? 1.0 : 0.0,
              child: _FloatingUndoBar(
                label: state.recentlyDeletedRecord?.label ?? '',
                onUndo: () => ref
                    .read(vaultDashboardControllerProvider.notifier)
                    .handleUndo(),
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.embedded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onFloatingActionChanged?.call(dashboardFloatingAction);
        // A stable slot rather than a new widget per build: see [ChromeBarSlot].
        widget.onBottomBarChanged?.call(
          _bottomBarSlot.publish(state.showUndoBar ? dashboardBottomBar : null),
        );
      });
    }

    // Hosted content is a viewport body only. BrowserTabsHost owns the single
    // app bar and tab strip, and PageView owns horizontal navigation.
    if (widget.embedded) {
      return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _handleDashboardPointerDown,
        child: dashboardContent,
      );
    }

    final isDrawerHosted = FullScreenDragDrawerScope.maybeOf(context) != null;
    final Widget screen = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handleDashboardPointerDown,
      child: Scaffold(
        key: _scaffoldKey,
        drawerEnableOpenDragGesture: false,
        drawer: null,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ClipRect(
                child: AnimatedBuilder(
                  animation: _dashboardAppBarAnimController,
                  builder: (context, _) {
                    final factor = autoHideAppBar
                        ? _dashboardAppBarAnimController.value
                        : 1.0;
                    if (factor == 0.0) return const SizedBox.shrink();
                    return Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: factor,
                      child: SizedBox(
                        height: kToolbarHeight,
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: dashboardAppBar,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(child: dashboardContent),
            ],
          ),
        ),
        floatingActionButton: dashboardFloatingAction,
        bottomNavigationBar: state.showUndoBar
            ? dashboardBottomBar
            : const SizedBox.shrink(),
      ),
    );

    if (isDrawerHosted) return screen;
    return FullScreenDragDrawer(
      drawer: _buildDrawer(workspace: workspaceConfig),
      child: screen,
    );
  }
}

class _FloatingUndoBar extends StatelessWidget {
  final String label;
  final VoidCallback onUndo;
  const _FloatingUndoBar({required this.label, required this.onUndo});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return FloatingPill(
      color: cs.inverseSurface,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.delete_outline_rounded,
            size: AppIconSize.standard,
            color: cs.onInverseSurface,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: AnimatedSwitcher(
              duration: AppMotion.short2,
              child: Text(
                context.l10n.removedLabelUndo(label),
                key: ValueKey(label),
                style: textTheme.labelLarge?.copyWith(
                  color: cs.onInverseSurface,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onUndo,
            style: TextButton.styleFrom(
              foregroundColor: cs.inversePrimary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              context.l10n.undo,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
