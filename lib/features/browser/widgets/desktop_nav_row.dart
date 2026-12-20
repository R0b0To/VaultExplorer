import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_chrome_hub.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_bar.dart';
import 'package:vaultexplorer/features/dashboard/dashboard_toolbar_actions.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

/// Height of the desktop navigation row.
const double kDesktopNavRowHeight = 40;

/// Tells the folder pages below whether the window shows their navigation row
/// (back / forward / up / refresh, the path and the search box) itself, above
/// its sidebar, so they leave it out of their own layout.
///
/// Provided by `BrowserTabsShell`; false everywhere else (phones, tablets, a
/// window without tabs and dual pane, where each pane keeps its own row).
class HoistedNavRowScope extends InheritedWidget {
  const HoistedNavRowScope({
    super.key,
    required this.hoisted,
    required super.child,
  });

  final bool hoisted;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HoistedNavRowScope>()
          ?.hoisted ??
      false;

  @override
  bool updateShouldNotify(HoistedNavRowScope oldWidget) =>
      hoisted != oldWidget.hoisted;
}

/// What one folder tab currently has to show in the window's navigation row.
///
/// The tab publishes [build] to the chrome hub once and then only changes
/// [content], so the hub (and with it the window) is not notified on every
/// rebuild of the folder page; only the row itself is rebuilt.
class BrowserNavRowSlot {
  final ValueNotifier<WidgetBuilder?> content = ValueNotifier<WidgetBuilder?>(
    null,
  );

  Widget build(BuildContext context) => ValueListenableBuilder<WidgetBuilder?>(
    valueListenable: content,
    builder: (context, builder, _) =>
        builder == null ? const SizedBox.shrink() : builder(context),
  );
}

/// The navigation row of the tab in front, shown by a desktop window between
/// its tab row and its sidebar, so the sidebar opens and closes under it and
/// only pushes the file area.
///
/// A folder tab brings its own breadcrumb row through the chrome hub; the
/// Vaults tab gets a plain "Home" row so the sidebar does not move when
/// switching between the two. Other tabs and dual pane show nothing here.
class DesktopNavRowHost extends ConsumerWidget {
  const DesktopNavRowHost({
    super.key,
    required this.workspace,
    this.visible = true,
  });

  final BrowserTabsConfig? workspace;

  /// False while the window shows something else than the tab pages (Tools or
  /// Settings in the main window).
  final bool visible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = this.workspace;
    if (!visible || workspace == null) return const SizedBox.shrink();
    final hub = ref.watch(browserChromeProvider(workspace));
    final homeTabId = ref.watch(
      browserTabsProvider(workspace).select((state) {
        final tab = state.activeTab;
        return tab != null && tab.isDashboard ? tab.tabId : null;
      }),
    );
    return ValueListenableBuilder<bool>(
      valueListenable: hub.navRowHoisted,
      builder: (context, hoisted, _) {
        if (!hoisted) return const SizedBox.shrink();
        if (homeTabId != null) {
          return _HomeNavRow(key: ValueKey<TabId>(homeTabId), tabId: homeTabId);
        }
        return ValueListenableBuilder<BrowserNavRowBuilder?>(
          valueListenable: hub.navRow,
          builder: (context, builder, _) =>
              builder == null ? const SizedBox.shrink() : builder(context),
        );
      },
    );
  }
}

/// The row of a Vaults tab: "Home" as the one crumb of the path, with the
/// search button at its end, like the row of a folder. Searching filters the
/// vaults of that tab (see [DashboardToolbarActions.searchQuery]).
class _HomeNavRow extends ConsumerStatefulWidget {
  const _HomeNavRow({super.key, required this.tabId});

  final TabId tabId;

  @override
  ConsumerState<_HomeNavRow> createState() => _HomeNavRowState();
}

class _HomeNavRowState extends ConsumerState<_HomeNavRow> {
  final FocusNode _searchFocus = FocusNode();
  final List<PathSegment> _stack = [PathSegment('', '')];
  bool _searchOpen = false;

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch(ValueNotifier<String> query) {
    query.value = '';
    if (mounted) setState(() => _searchOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final query = ref
        .read(dashboardToolbarActionsProvider)
        .forTab(widget.tabId)
        .searchQuery;
    return ValueListenableBuilder<String>(
      valueListenable: query,
      builder: (context, text, _) => BreadcrumbBar(
        stack: _stack,
        onTap: (_) {},
        rootLabel: l10n.homeTitle,
        rootIcon: PlatformFeatures.homeIcon,
        // Keeps the buttons where the folders' row has them, so the path
        // does not shift when switching tabs. There is nowhere to go back,
        // forward or up to from Home.
        leading: IconButtonTheme(
          data: const IconButtonThemeData(
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: WidgetStatePropertyAll(Size(36, 36)),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: l10n.backTooltip,
                onPressed: null,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                tooltip: l10n.forwardTooltip,
                onPressed: null,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_upward_rounded),
                tooltip: l10n.storageAnalyzerUpOneLevel,
                onPressed: null,
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: l10n.refreshListButton,
                onPressed: () => unawaited(
                  ref.read(vaultDashboardControllerProvider.notifier).loadAll(),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: cs.surfaceContainer,
        search: BreadcrumbSearchConfig(
          // A query left in the box keeps it open: it is still filtering.
          active: _searchOpen || text.isNotEmpty,
          query: text,
          focusNode: _searchFocus,
          hintText: l10n.search,
          tooltip: l10n.search,
          closeTooltip: l10n.closeSearchTooltip,
          onOpen: _openSearch,
          onChanged: (value) => query.value = value,
          onClose: () => _closeSearch(query),
        ),
      ),
    );
  }
}
