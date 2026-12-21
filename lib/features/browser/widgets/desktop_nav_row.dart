import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_chrome_hub.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';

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

/// Builds the navigation row of the Vaults (home) tab [tabId].
///
/// The browser feature does not know the dashboard, so the window that hosts
/// both supplies this (see `buildHomeNavRow` in lib/app/home_nav_row.dart).
typedef HomeNavRowBuilder = Widget Function(BuildContext context, TabId tabId);

/// The navigation row of the tab in front, shown by a desktop window between
/// its tab row and its sidebar, so the sidebar opens and closes under it and
/// only pushes the file area.
///
/// A folder tab brings its own breadcrumb row through the chrome hub; the
/// Vaults tab gets a plain "Home" row from [homeRowBuilder] so the sidebar
/// does not move when switching between the two. Other tabs and dual pane
/// show nothing here.
class DesktopNavRowHost extends ConsumerWidget {
  const DesktopNavRowHost({
    super.key,
    required this.workspace,
    this.visible = true,
    this.homeRowBuilder,
  });

  final BrowserTabsConfig? workspace;

  /// False while the window shows something else than the tab pages (Tools or
  /// Settings in the main window).
  final bool visible;

  /// The row of the Vaults tab. Without one that tab shows nothing here.
  final HomeNavRowBuilder? homeRowBuilder;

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
          final homeRow = homeRowBuilder;
          if (homeRow == null) return const SizedBox.shrink();
          return KeyedSubtree(
            key: ValueKey<TabId>(homeTabId),
            child: homeRow(context, homeTabId),
          );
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
