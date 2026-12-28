import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/utils/keyboard_shortcuts.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/windowing/app_windows.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/desktop_tabs_row.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_title_bar.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/core/widgets/layout/docked_content_frame.dart';
import 'package:vaultexplorer/core/widgets/layout/resizable_split_pane.dart';
import 'package:vaultexplorer/core/windowing/secondary_windows.dart';
import 'package:vaultexplorer/core/windowing/view_focus.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/data/models/vault_list_item.dart';
import 'package:vaultexplorer/features/browser/browser_tabs_host.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/features/browser/models/browser_tab_origin.dart';
import 'package:vaultexplorer/core/models/file_category.dart';
import 'package:vaultexplorer/features/browser/models/file_category_presentation.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/settings/keyboard_shortcuts_screen.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_settings_modal.dart';
import 'package:vaultexplorer/features/tabs/widgets/workspace_tool_opener_scope.dart';
import 'package:vaultexplorer/data/models/new_tab_behavior.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_new_tab_sheet.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_title_bar_tabs.dart';
import 'package:vaultexplorer/app/home_nav_row.dart';
import 'package:vaultexplorer/features/browser/widgets/desktop_nav_row.dart';
import 'package:vaultexplorer/features/dashboard/drawer_unlock_flow.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_screen.dart';
import 'package:vaultexplorer/features/dashboard/widgets/app_navigation_drawer.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

int _fileManagerWindowSerial = 0;

/// Opens [container] at [initialPath] in a new window of its own, or, with no
/// [container], the Vaults page.
///
/// Each call opens another window, with its own tabs, its own location and
/// its own selection; the vaults, the clipboard, transfers and settings are
/// the app's, shared with every other window. Returns false when native
/// windows are not available, so the caller can open a tab instead. Menus go
/// through `FileManagerEnvironment`, which ends up here.
///
/// The window stands on its own: closing the window it was opened from (the
/// main one included) does not close it, and the app ends when the last file
/// manager window closes, as with the windows of a desktop file manager.
///
/// [title] is what the window is called until it has a location of its own;
/// it defaults to the container's name.
bool openFileManagerWindow({
  MountedContainer? container,
  String? initialPath,
  String? title,
}) {
  return _openFileManagerWindow(
    title: title ?? container?.displayName ?? '',
    content: () =>
        FileManagerWindow(container: container, initialPath: initialPath),
  );
}

/// Opens the location of a tab in a new window of its own, for a tab that was
/// dragged out of its window: a folder at the request's path, a category, or
/// the Vaults page.
///
/// Like [openFileManagerWindow], the window starts with a workspace of its own
/// and nothing of the tab's state besides where it was. Moving the tab, that
/// is closing it in the window it came from, is up to the caller. Null when
/// native windows are not available, and then the tab should stay put.
OpenedTabWindow? openFileManagerWindowForTab(TabWindowRequest request) {
  final tab = request.tab;
  final toolTabJson = tab is ToolWorkspaceTab ? tab.toJson() : null;
  final container = tab.isDashboard || tab.isCategory || tab.isTool
      ? null
      : tab.container;
  if (!tab.isDashboard &&
      !tab.isCategory &&
      !tab.isTool &&
      container == null) {
    return null;
  }

  OpenedTabWindow? opened;
  final size = request.windowSize;
  final ok = _openFileManagerWindow(
    // A category (or the Vaults page) has no name before the window can
    // localize it; the window titles itself from its tab once it is built.
    title: container?.displayName ?? (tab is ToolWorkspaceTab ? tab.title : ''),
    size: size,
    content: () => FileManagerWindow(
      container: container,
      initialPath: request.initialPath,
      category: tab.category,
      categoryContainer: tab.primaryLocalContainer,
      categoryIncludesVaults: tab.includeVaults,
      initialToolTabJson: toolTabJson,
      onFirstFrame: (tabLeft) {
        opened?.tabLeft = tabLeft;
        request.onFirstFrame?.call();
      },
    ),
    onCreated: (entry) {
      opened = OpenedTabWindow(
        viewId: entry.viewId,
        close: entry.close,
        tabLeft: _guessTabLeft(size),
      );
      if (request.placeAtCursor) {
        // Over the caption row, on the first tab.
        unawaited(
          placeWindowAtCursor(
            entry.viewId,
            anchor: Offset(opened!.tabLeft + 70, 20),
          ),
        );
      }
    },
  );
  return ok ? opened : null;
}

/// Where a new window's first tab will start, before the window has been
/// built: after the sidebar toggle at the left of the tab row, whatever the
/// sidebar is doing. The tab strip starts with the flare that tabs lean into.
double _guessTabLeft(Size? size) => 48.0 + 8;

bool _openFileManagerWindow({
  required String title,
  required Widget Function() content,
  Size? size,
  void Function(SecondaryWindowEntry entry)? onCreated,
}) {
  const constraints = BoxConstraints(minWidth: 560, minHeight: 400);
  return SecondaryWindows.instance.open(
    key: 'files:${++_fileManagerWindowSerial}',
    title: title,
    survivesMainClose: true,
    size: size == null
        ? const Size(1100, 760)
        : constraints.constrain(size),
    constraints: constraints,
    builder: (_) => content(),
    onCreated: onCreated,
  );
}

/// The content of a file manager window: the main window's layout (the title
/// row with the tabs in it, the sidebar beside the file browser), with a tab
/// workspace of its own.
///
/// What the sidebar opens, it opens in this window's tabs. The Vaults page is
/// a tab like any other here: a window can be opened on it (no [container]),
/// and the sidebar's "Vaults" entry and the new-tab sheet open one in a window
/// that started on a vault. Tools and Settings open as pages over the file
/// manager, and the sidebar's "Add a vault" is not offered; adding a vault is
/// done from a Vaults tab.
///
/// Closing its last tab closes the window.
class FileManagerWindow extends ConsumerStatefulWidget {
  const FileManagerWindow({
    super.key,
    this.container,
    this.initialPath,
    this.category,
    this.categoryContainer,
    this.categoryIncludesVaults = true,
    this.initialToolTabJson,
    this.onFirstFrame,
  });

  /// What the window opens on; null (with no [category]) opens the Vaults page.
  final MountedContainer? container;
  final String? initialPath;

  /// A category to open on instead of a folder, with that tab's own settings
  /// (see [CategoryTab]). Ignored when there is a [container].
  final FileCategory? category;
  final MountedContainer? categoryContainer;
  final bool categoryIncludesVaults;

  /// Serialized [ToolWorkspaceTab] payload when detached into its own window.
  final Map<String, dynamic>? initialToolTabJson;

  /// Called once the window has been built, with where its first tab starts
  /// (logical pixels from the left edge). A tab that was dragged out of another
  /// window uses it to put the mouse cursor on that tab.
  final void Function(double tabLeft)? onFirstFrame;

  @override
  ConsumerState<FileManagerWindow> createState() => _FileManagerWindowState();
}

class _FileManagerWindowState extends ConsumerState<FileManagerWindow> {
  /// A workspace of its own: tabs are keyed by this, so nothing here is shared
  /// with the main window's tabs even though the providers are.
  late final BrowserTabsConfig _workspace = () {
    final toolTab = widget.initialToolTabJson != null
        ? WorkspaceTab.fromJson(widget.initialToolTabJson!) as ToolWorkspaceTab
        : null;
    return BrowserTabsConfig.create(
      initialContainer: widget.container,
      initialPath: widget.initialPath,
      initialCategory: widget.container == null ? widget.category : null,
      initialCategoryContainer: widget.categoryContainer,
      initialCategoryIncludesVaults: widget.categoryIncludesVaults,
      initialTool:
          widget.container == null && widget.category == null ? toolTab?.toolType : null,
      initialToolArgs: toolTab?.initialArgs,
      // A window opened on the Vaults page starts with a Vaults tab, and going
      // back from a vault's root returns to it, as in the main window.
      includeDashboardTab:
          widget.container == null &&
          widget.category == null &&
          toolTab == null,
    );
  }();

  final FileManagerEnvironment _env = FileManagerEnvironment.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  /// The browser keeps its tabs' state when the sidebar docks or undocks as
  /// the window is resized, because it is moved between the two layouts by
  /// this key.
  final GlobalKey _browserKey = GlobalKey(debugLabel: 'fileManagerBrowser');

  double _sidebarWidth = AppBreakpoints.dockedSidebarWidth;

  /// Where the first tab starts, as worked out by the latest build.
  double _tabLeft = 0;
  final ValueNotifier<double> _dualPaneSplitFraction = ValueNotifier(0.5);

  BrowserTabs get _actions =>
      ref.read(browserTabsProvider(_workspace).notifier);
  BrowserTabsState get _state => ref.read(browserTabsProvider(_workspace));
  bool get _tabsEnabled =>
      ref.read(appSettingsControllerProvider).settings.useBrowserTabs;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleShortcutKey);
    if (widget.onFirstFrame != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFirstFrame!(_tabLeft);
      });
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleShortcutKey);
    _dualPaneSplitFraction.dispose();
    super.dispose();
  }

  MountedContainer? _resolveContainer(int volId) {
    final resolved = _env.resolveContainer(volId);
    if (resolved != null) return resolved;
    final own = widget.container;
    return own != null && volId == own.volId ? own : null;
  }

  /// Ctrl+W, Ctrl+Tab, Ctrl+1 to Ctrl+9 and Ctrl+N, as in the main window.
  /// They are global key handlers, so they only answer while this window holds
  /// the focus.
  bool _handleShortcutKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    if (!keyboardFocusIsInViewOf(context)) return false;
    final keyboard = HardwareKeyboard.instance;
    final useMeta = Theme.of(context).platform == TargetPlatform.macOS;
    final bindings = appShortcutsNotifier.value;
    if (bindings.matches(
      ShortcutAction.appShowShortcuts,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      unawaited(showKeyboardShortcutsModal(context));
      return true;
    }
    if (bindings.matches(
      ShortcutAction.appOpenSettings,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      unawaited(showDesktopSettingsModal(context, onOpenToolTab: _openToolTab));
      return true;
    }
    if (bindings.matches(
      ShortcutAction.tabClose,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      _closeActiveTab();
      return true;
    }
    if (bindings.matches(
      ShortcutAction.appNewWindow,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      AppWindows.instance.openNewWindowFromTray();
      return true;
    }
    if (bindings.matches(
      ShortcutAction.tabNext,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      if (!_tabsEnabled) return false;
      _cycleTab(1);
      return true;
    }
    if (bindings.matches(
      ShortcutAction.tabPrevious,
      event,
      keyboard,
      isMac: useMeta,
    )) {
      if (!_tabsEnabled) return false;
      _cycleTab(-1);
      return true;
    }
    final primary = useMeta
        ? keyboard.isMetaPressed
        : keyboard.isControlPressed;
    final key = event.logicalKey;
    if (primary && !keyboard.isAltPressed && !keyboard.isShiftPressed) {
      final tabNumber = tabNumberOfKey(key);
      if (tabNumber != null) {
        _goToTab(tabNumber);
        return true;
      }
    }
    return false;
  }

  void _closeActiveTab() {
    final state = _state;
    final activeTabId = state.activeTabId;
    if (!_tabsEnabled || state.tabs.length < 2 || activeTabId == null) {
      // The last tab goes with its window.
      SecondaryWindowScope.maybeOf(context)?.close();
      return;
    }
    _actions.closeTab(activeTabId);
  }

  void _goToTab(int number) {
    if (!_tabsEnabled) return;
    final state = _state;
    final index = tabIndexForNumber(number, state.tabs.length);
    if (index == null || index == state.activeIndex) return;
    _actions.activateIndex(index);
  }

  void _cycleTab(int step) {
    final state = _state;
    if (state.tabs.length < 2 || state.activeIndex < 0) return;
    final count = state.tabs.length;
    _actions.activateIndex((state.activeIndex + step + count) % count);
  }

  void _showTabLimit() {
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: context.l10n.browserTabLimitReached(kMaxBrowserTabs),
      tone: AppBannerTone.warning,
    );
  }

  /// A sidebar tap on a storage or vault: shown in the tab in front, like the
  /// main window's sidebar does. The long-press "open in new tab" is
  /// [_openInNewTab].
  ///
  /// A Vaults tab gives way to the vault opened from it, like in the main
  /// window ([origin] records that).
  void _openContainer(
    MountedContainer container, {
    BrowserTabOrigin origin = BrowserTabOrigin.other,
  }) {
    final active = _state.activeTab;
    if (active == null) {
      if (_actions.openTab(container, origin: origin) == null) _showTabLimit();
    } else if (active.isTool && _tabsEnabled) {
      if (_actions.openTab(container, origin: origin) == null) _showTabLimit();
    } else if (active.isDashboard || active.isTool || active.volId != container.volId) {
      _actions.replaceActive(container, origin: origin);
    }
  }

  /// The sidebar's "Vaults" entry: the Vaults tab when there is one, otherwise
  /// the tab in front becomes one, as the main window's sidebar does. Without
  /// tabs the window shows one page, so it turns into the Vaults page.
  void _openVaults() {
    final hasVaultsTab = _state.tabs.any((tab) => tab.isDashboard);
    if (_tabsEnabled && hasVaultsTab) {
      _actions.openDashboardTab();
    } else {
      _actions.replaceActiveWithDashboard();
    }
  }

  /// The page of a Vaults tab: the main window's dashboard, in this window.
  /// The vault list, lock state and settings are the app's, so it shows the
  /// same vaults; what it opens goes to this window's tabs.
  Widget _buildVaultsPage({
    required BrowserTabsConfig workspace,
    required TabId tabId,
    required ValueChanged<Widget?> onFloatingActionChanged,
    required ValueChanged<Widget?> onBottomBarChanged,
  }) => SkinAreaScope(
    area: SkinArea.dashboard,
    child: VaultDashboard(
      workspaceConfig: workspace,
      tabId: tabId,
      embedded: true,
      onFloatingActionChanged: onFloatingActionChanged,
      onBottomBarChanged: onBottomBarChanged,
      onOpenBrowser: _openContainer,
    ),
  );

  void _openInNewTab(MountedContainer container) {
    if (_actions.openTab(container) == null) _showTabLimit();
  }

  void _openCategory(FileCategory category) {
    final tabId = _actions.openCategoryTab(
      category,
      primaryLocalContainer: _env.primaryLocalContainer(),
      includeVaults: true,
    );
    if (tabId == null) _showTabLimit();
  }

  /// This device's storage, from the sidebar. Where it cannot be opened
  /// without asking for a permission first (the dashboard's flow, in the main
  /// window) there is nothing to open here.
  void _openLocalStorage() {
    final primary = _env.primaryLocalContainer();
    if (primary != null) _openContainer(primary);
  }

  void _unlockVault(VaultListItem item) {
    switch (item) {
      case MountedVaultItem(:final container):
        _openContainer(container);
      case LockedVaultItem(:final record):
        unawaited(
          showDrawerUnlock(
            context: context,
            ref: ref,
            record: record,
            onOpen: _openContainer,
          ),
        );
    }
  }

  /// Opens a new tab the way the "New tab" setting asks: a copy of the tab in
  /// front, the prompt, or a fixed storage. A storage that cannot be opened
  /// right now falls back to the prompt.
  Future<void> _openNewTab() async {
    if (!_tabsEnabled) return;
    // Don't offer a picker whose every choice would fail.
    if (_state.atLimit) {
      _showTabLimit();
      return;
    }
    final settings = ref.read(appSettingsControllerProvider).settings;
    final active = _state.activeTab;
    switch (settings.newTabBehavior) {
      case NewTabBehavior.duplicate:
        if (active != null) {
          _duplicateTab(active);
          return;
        }
      case NewTabBehavior.specificStorage:
        final choice = await BrowserNewTabSheet.resolveConfiguredStorage(
          context,
          storageId: settings.newTabStorageId,
          currentContainer: active?.container,
          primaryLocalContainer: _env.primaryLocalContainer(),
        );
        if (!mounted) return;
        if (choice != null) {
          _applyNewTabChoice(choice);
          return;
        }
      case NewTabBehavior.prompt:
        break;
    }
    final choice = await BrowserNewTabSheet.show(
      context,
      currentContainer: active?.container,
      mountedVaults: _env.mountedContainers(),
      primaryLocalContainer: _env.primaryLocalContainer(),
    );
    if (!mounted || choice == null) return;
    _applyNewTabChoice(choice);
  }

  void _applyNewTabChoice(BrowserNewTabChoice choice) {
    final container = choice.container;
    if (container == null) {
      if (_actions.openNewDashboardTab() == null) _showTabLimit();
      return;
    }
    final path = choice.path;
    final tabId = _actions.openTab(
      container,
      initialPath: path == null || path.isEmpty ? null : path,
    );
    if (tabId == null) _showTabLimit();
  }

  void _duplicateTab(BrowserTabState tab) {
    if (!_tabsEnabled || tab.isTool) return;
    if (tab.isDashboard) {
      if (_actions.openNewDashboardTab() == null) _showTabLimit();
      return;
    }
    if (tab.isCategory) {
      final tabId = _actions.openCategoryTab(
        tab.category!,
        primaryLocalContainer: tab.primaryLocalContainer,
        includeVaults: tab.includeVaults,
      );
      if (tabId == null) _showTabLimit();
      return;
    }
    final container = tab.container;
    if (container == null) return;
    final path = browserTabDuplicatePath(
      ref.read(fileBrowserNavigationProvider(tab.tabId)),
    );
    final tabId = _actions.openTab(
      container,
      initialPath: path.isEmpty ? null : path,
    );
    if (tabId == null) _showTabLimit();
  }

  void _openToolTab(ToolType toolType, {Map<String, dynamic>? args}) {
    if (_actions.openToolTab(toolType, args: args) == null) _showTabLimit();
  }

  /// The sidebar, the same menu as the main window's. [currentVolId] is the
  /// storage of the tab in front, which the menu highlights.
Widget _buildSidebar({
    int? currentVolId,
    bool docked = false,
    bool hasTitleBar = false,
  }) {
    return AppNavigationDrawer(
      docked: docked,
      onHideSidebar: (docked && !hasTitleBar) ? _toggleSidebar : null,
      currentVolId: currentVolId,
      secureItemsTabActive: switch (ref.read(browserTabsProvider(_workspace)).activeTab) {
        ToolWorkspaceTab(toolType: ToolType.authenticator) => true,
        _ => false,
      },
      categoryTabActive:
          ref.read(browserTabsProvider(_workspace)).activeTab?.isCategory ??
          false,
      primaryLocalContainer: _env.primaryLocalContainer(),
      onOpenInNewTab: _tabsEnabled ? _openInNewTab : null,
      keepBrowserTabsOnNavigate: true,
      onSelectContainer: _openContainer,
      onOpenLocalStorage: _openLocalStorage,
      onUnlockVault: _unlockVault,
      onOpenCategory: _openCategory,
      onOpenVaults: _openVaults,
      onOpenToolTab: _tabsEnabled ? _openToolTab : null,
    );
  }

  /// Hides the docked sidebar, or brings it back. The same saved setting as in
  /// the main window, so every window follows the person's choice.
  void _toggleSidebar() {
    final collapsed = !ref
        .read(appSettingsControllerProvider)
        .settings
        .dockedSidebarCollapsed;
    unawaited(
      ref
          .read(appSettingsControllerProvider.notifier)
          .updateSettings(
            (settings) => settings.copyWith(dockedSidebarCollapsed: collapsed),
          ),
    );
  }

  /// Keeps the title bar showing where this window is, for the taskbar and
  /// the window switcher.
  void _syncTitle(WidgetRef ref, SecondaryWindowEntry? entry) {
    if (entry == null) return;
    final active = ref.watch(
      browserTabsProvider(_workspace).select((state) => state.activeTab),
    );
    if (active == null) return;
    if (active is ToolWorkspaceTab) {
      final title = active.toolType.localizedTitle(context.l10n);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) entry.setTitle(title);
      });
      return;
    }
    if (active.isDashboard || active.isCategory) {
      final title = active.isCategory
          ? active.category!.label(context.l10n)
          : context.l10n.homeTitle;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) entry.setTitle(title);
      });
      return;
    }
    final container = active.container;
    if (container == null) return;
    final leaf = ref.watch(
      fileBrowserNavigationProvider(
        active.tabId,
      ).select((nav) => nav.pathStack.isEmpty ? '' : nav.pathStack.last.label),
    );
    final name = container.displayName;
    final title = leaf.isEmpty || leaf == name ? name : '$name – $leaf';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) entry.setTitle(title);
    });
  }

  @override
  Widget build(BuildContext context) {
    final entry = SecondaryWindowScope.maybeOf(context);
    // [docked] means the window is big enough for the sidebar, so there is no
    // modal drawer, whether or not the sidebar is currently shown.
    final docked = AppBreakpoints.useDockedSidebarFor(
      MediaQuery.sizeOf(context),
    );
    final sidebarCollapsed = ref.watch(
      appSettingsControllerProvider.select(
        (state) => state.settings.dockedSidebarCollapsed,
      ),
    );
    final sidebarShown = docked && !sidebarCollapsed;
    // Windows without a native title bar draw the main window's caption row,
    // with the tabs in it, across the whole width (sidebar included).
    final customCaption =
        PlatformFeatures.isWindows && !NativeWindowChrome.of(context);
    final tabsEnabled = ref.watch(
      appSettingsControllerProvider.select(
        (state) => state.settings.useBrowserTabs,
      ),
    );
    // The row across the top of the window with the sidebar toggle and the
    // tabs: the caption row, or a plain row in a window that kept its native
    // title bar. The navigation row and the sidebar sit under it.
    final hasTabsRow = customCaption || tabsEnabled;
    final splitPanes = ref.watch(
      browserTabsProvider(_workspace).select((state) => state.isSplit),
    );
    // The toggle sits at the far left of the row. Side by side, the first
    // pane's tabs line up with its pane, which starts after the sidebar, so
    // the row's leading area is as wide as the sidebar then (and without tabs,
    // where there is no navigation row to span).
    final leadingWidth = sidebarShown && (splitPanes || !tabsEnabled)
        ? _sidebarWidth + 8
        : 48.0;
    // Where the first tab starts, as worked out by the latest build. The strip
    // begins with the flare that tabs lean into.
    _tabLeft = (hasTabsRow ? leadingWidth : 0) + 8;
    // The sidebar highlights the storage of the tab in front.
    final activeVolId = ref.watch(
      browserTabsProvider(_workspace).select((state) {
        final tab = state.activeTab;
        return tab == null || tab.isDashboard || tab.isTool ? null : tab.volId;
      }),
    );

    Widget body = KeyedSubtree(
      key: _browserKey,
      child: SkinAreaScope(
        area: SkinArea.files,
        child: BrowserTabsShell(
          key: ValueKey<int>(_workspace.sessionId),
          restoredWorkspace: _workspace,
          resolveContainer: _resolveContainer,
          mountedContainers: _env.mountedContainers,
          primaryLocalContainer: _env.primaryLocalContainer,
          // A docked sidebar replaces the drawer, so the browser must not
          // build (or offer to open) one of its own.
          drawerBuilder: docked
              ? null
              : (workspace, volId) => _buildSidebar(currentVolId: volId),
          closeRouteWhenEmpty: false,
          homeBuilder: _buildVaultsPage,
          // The row above is where the tabs go, and the navigation row of the
          // folder in front goes under it, both across the sidebar.
          externallyHostedTabStrip: true,
          hostsNavRow: tabsEnabled,
          onDualPaneSplitFractionChanged: (fraction) =>
              _dualPaneSplitFraction.value = fraction,
          onEmpty: entry?.close,
        ),
      ),
    );

    if (sidebarShown) {
      final browser = body;
      body = LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = (constraints.maxWidth - 8)
              .clamp(1.0, double.infinity)
              .toDouble();
          return ResizableSplitPane(
            axis: Axis.horizontal,
            initialFraction: _sidebarWidth / availableWidth,
            minFirstExtent: 220,
            minSecondExtent: 480,
            maxFirstExtent: 460,
            dividerExtent: 8,
            onFirstExtentChanged: (extent) {
              if (!mounted || (_sidebarWidth - extent).abs() < 0.5) return;
              setState(() => _sidebarWidth = extent);
            },
          first: _buildSidebar(
              docked: true,
              currentVolId: activeVolId,
              hasTitleBar: hasTabsRow,
            ),
            second: DockedContentFrame(
              consumedWidth: _sidebarWidth + 8,
              child: browser,
            ),
          );
        },
      );
    }

    final Widget sidebarToggle = Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: 48,
        height: 32,
        child: Builder(
          builder: (buttonContext) => IconButton(
            icon: Icon(
              sidebarShown ? Icons.menu_open_rounded : Icons.menu_rounded,
              size: 18,
            ),
            tooltip: sidebarShown
                ? buttonContext.l10n.hideSidebarTooltip
                : buttonContext.l10n.showSidebarTooltip,
            onPressed: docked
                ? _toggleSidebar
                : () => Scaffold.of(buttonContext).openDrawer(),
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(32, 32),
              maximumSize: const Size(32, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
      ),
    );
    final Widget tabsContent = tabsEnabled
        ? BrowserTitleBarTabs(
            workspace: _workspace,
            docked: sidebarShown,
            splitFraction: _dualPaneSplitFraction,
            onNewTab: _openNewTab,
            onDuplicate: _duplicateTab,
            trailingWidth: customCaption ? kDesktopTitleBarTrailingWidth : 0.0,
          )
        : const SizedBox.shrink();
    final Widget? tabsRow = customCaption
        ? DesktopWindowTitleBar(
            height: 32,
            tabs: tabsContent,
            leadingWidth: leadingWidth,
            leadingDraggable: leadingWidth > 48,
            leading: sidebarToggle,
          )
        : tabsEnabled
        ? DesktopTabsRow(
            leadingWidth: leadingWidth,
            leading: sidebarToggle,
            tabs: tabsContent,
          )
        : null;
    final Widget? navRow = tabsEnabled
        ? DesktopNavRowHost(
            workspace: _workspace,
            homeRowBuilder: buildHomeNavRow,
          )
        : null;

    // Always in the tree, so the Scaffold keeps its place when the window is
    // resized across the docking breakpoint. Menu buttons in the pages read it
    // to bring a hidden sidebar back.
    final Widget layout = DockedSidebarToggle(
      collapsed: docked && sidebarCollapsed,
      onToggle: _toggleSidebar,
      hostedInTitleBar: hasTabsRow,
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        drawer: docked ? null : _buildSidebar(currentVolId: activeVolId),
        body: tabsRow == null
            ? body
            : Column(
                children: [
                  tabsRow,
                  ?navRow,
                  Expanded(child: body),
                ],
              ),
      ),
    );

    return WorkspaceToolOpenerScope(
      onOpenToolTab: _openToolTab,
      child: Consumer(
        // The layout is passed as the child so that a title change only reruns
        // the builder below, not the whole file browser.
        child: layout,
        builder: (context, ref, child) {
          _syncTitle(ref, entry);
          return child!;
        },
      ),
    );
  }
}
