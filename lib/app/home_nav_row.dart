import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/desktop_nav_row.dart';
import 'package:vaultexplorer/features/dashboard/dashboard_toolbar_actions.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

/// The row of the Vaults tab for [DesktopNavRowHost.homeRowBuilder].
///
/// Lives here and not in the browser feature because it needs both the
/// browser's breadcrumb bar and the dashboard's search and refresh; the
/// browser and the dashboard import each other already, and this keeps that
/// from growing (see scripts/check_code_boundaries.py, rule 11).
Widget buildHomeNavRow(BuildContext context, TabId tabId) =>
    HomeNavRow(tabId: tabId);

/// The row of a Vaults tab: "Home" as the one crumb of the path, with the
/// search button at its end, like the row of a folder. Searching filters the
/// vaults of that tab (see [DashboardToolbarActions.searchQuery]).
class HomeNavRow extends ConsumerStatefulWidget {
  const HomeNavRow({super.key, required this.tabId});

  final TabId tabId;

  @override
  ConsumerState<HomeNavRow> createState() => _HomeNavRowState();
}

class _HomeNavRowState extends ConsumerState<HomeNavRow> {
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
