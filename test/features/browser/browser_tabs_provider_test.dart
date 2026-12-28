import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_selection_controller.dart';
import 'package:vaultexplorer/features/browser/models/browser_tab_origin.dart';
import 'package:vaultexplorer/core/models/file_category.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';

MountedContainer _container(int volId, [String? name]) => MountedContainer(
  uri: 'vault://$volId',
  displayName: name ?? 'vault$volId',
  volId: volId,
  rootFiles: const [],
  mountedAt: DateTime(2026, 1, 1),
  totalSpace: 0,
  freeSpace: 0,
);

/// One workspace under test. The notifier is auto-dispose, so a listener is
/// held for the length of the test, the way the shell holds one.
class _Workspace {
  _Workspace(
    this._container,
    MountedContainer? initial, {
    bool appRoot = false,
    bool includeDashboardTab = false,
  }) : config = BrowserTabsConfig.create(
         initialContainer: initial,
         appRoot: appRoot,
         includeDashboardTab: includeDashboardTab,
       ) {
    final sub = _container.listen<BrowserTabsState>(
      browserTabsProvider(config),
      (_, _) => notifications++,
    );
    addTearDown(sub.close);
  }

  final ProviderContainer _container;
  final BrowserTabsConfig config;

  /// State changes seen by a listener, i.e. what the UI would be told about.
  int notifications = 0;

  BrowserTabs get tabs =>
      _container.read(browserTabsProvider(config).notifier);
  BrowserTabsState get state => _container.read(browserTabsProvider(config));
  TabId get active => state.activeTabId!;
  List<TabId> get ids => state.tabs.map((tab) => tab.tabId).toList();
}

void main() {
  late ProviderContainer container;

  // The tab cap is Android-only, so the suite runs as Android by default
  // whatever host it runs on; the desktop cases switch the override.
  setUp(() {
    PlatformFeatures.debugIsDesktopOverride = false;
    container = ProviderContainer();
  });
  tearDown(() {
    PlatformFeatures.debugIsDesktopOverride = null;
    container.dispose();
  });

  _Workspace workspace(
    int volId, {
    bool appRoot = false,
    bool includeDashboardTab = false,
  }) => _Workspace(
    container,
    _container(volId),
    appRoot: appRoot,
    includeDashboardTab: includeDashboardTab,
  );

  group('BrowserTabs', () {
    test('starts with one active tab on the initial container', () {
      final w = workspace(1);
      expect(w.state.tabs, hasLength(1));
      expect(w.state.hasMultiple, isFalse);
      expect(w.state.activeTab!.volId, 1);
      expect(w.active, w.state.tabs.first.tabId);
      expect(w.tabs.previousTab(), isNull);
    });

    test('tab ids are unique across workspaces', () {
      final a = workspace(1);
      final b = workspace(1);
      expect(a.active, isNot(b.active));
    });

    test('a closed tab\'s id is never handed out again', () {
      final w = workspace(1);
      final first = w.active;
      w.tabs.openTab(_container(2));
      w.tabs.closeTab(first);
      final reopened = w.tabs.openTab(_container(1))!;
      expect(reopened, isNot(first));
      expect(w.tabs.tabForKey(first), isNull);
    });

    test('two tabs on the same vault get distinct ids', () {
      final w = workspace(7);
      final id = w.tabs.openTab(_container(7), initialPath: 'docs');
      expect(id, isNotNull);
      expect(w.ids.toSet(), hasLength(2));
      expect(w.state.activeTab!.initialPath, 'docs');
    });

    test('remembering the tab strip offset does not notify listeners', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      final before = w.notifications;

      w.tabs.setTabStripScrollOffset(120);
      w.tabs.setTabStripScrollOffset(240.5);

      expect(w.notifications, before);
      expect(w.tabs.tabStripScrollOffsetOf(TabPane.primary), 240.5);
    });

    test('tab strip offset clamps negatives and ignores non-finite values', () {
      final w = workspace(1);

      w.tabs.setTabStripScrollOffset(80);
      w.tabs.setTabStripScrollOffset(double.nan);
      w.tabs.setTabStripScrollOffset(double.infinity);
      expect(w.tabs.tabStripScrollOffsetOf(TabPane.primary), 80);

      w.tabs.setTabStripScrollOffset(-30);
      expect(w.tabs.tabStripScrollOffsetOf(TabPane.primary), 0);
    });

    test('tab strip offset survives tab changes', () {
      final w = workspace(1);
      final second = w.tabs.openTab(_container(2))!;
      w.tabs.setTabStripScrollOffset(96);

      w.tabs.activate(w.ids.first);
      w.tabs.reorderTabs(0, 1);
      w.tabs.closeTab(second);

      expect(w.tabs.tabStripScrollOffsetOf(TabPane.primary), 96);
    });

    test('openTab activates the new tab and remembers the previous one', () {
      final w = workspace(1);
      final first = w.active;
      final second = w.tabs.openTab(_container(2))!;
      expect(w.active, second);
      expect(w.tabs.previousTab()!.tabId, first);
    });

    test('openTab with activate:false keeps the current tab active', () {
      final w = workspace(1);
      final first = w.active;
      w.tabs.openTab(_container(2), activate: false);
      expect(w.active, first);
      expect(w.state.tabs, hasLength(2));
    });

    test('openTab refuses beyond the cap', () {
      final w = workspace(1);
      for (var i = 1; i < kMaxBrowserTabs; i++) {
        expect(w.tabs.openTab(_container(i + 1)), isNotNull);
      }
      expect(w.state.atLimit, isTrue);
      expect(w.tabs.openTab(_container(99)), isNull);
      expect(w.state.tabs, hasLength(kMaxBrowserTabs));
    });

    test('desktop has no tab cap', () {
      PlatformFeatures.debugIsDesktopOverride = true;
      final w = workspace(1);
      for (var i = 1; i < kMaxBrowserTabs * 3; i++) {
        expect(w.tabs.openTab(_container(i + 1)), isNotNull);
      }
      expect(w.state.atLimit, isFalse);
      expect(w.state.tabs, hasLength(kMaxBrowserTabs * 3));
    });

    test('swapToPrevious flips between two tabs', () {
      final w = workspace(1);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      expect(w.tabs.swapToPrevious(), isTrue);
      expect(w.active, a);
      expect(w.tabs.swapToPrevious(), isTrue);
      expect(w.active, b);
    });

    test('swapToPrevious is a no-op with a single tab', () {
      final w = workspace(1);
      expect(w.tabs.swapToPrevious(), isFalse);
    });

    test('closing the active tab returns to the previously used tab', () {
      final w = workspace(1);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      w.tabs.openTab(_container(3));
      w.tabs.activate(b); // history: 1 -> 2 -> 3 -> 2
      w.tabs.activate(a); // active a, previous b
      w.tabs.closeTab(a);
      expect(w.active, b);
    });

    test('closing a background tab keeps the active tab', () {
      final w = workspace(1);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      w.tabs.closeTab(a);
      expect(w.active, b);
      expect(w.state.tabs, hasLength(1));
    });

    test('closing the last tab empties the workspace', () {
      final w = workspace(1);
      w.tabs.closeTab(w.active);
      expect(w.state.tabs, isEmpty);
      expect(w.state.activeTabId, isNull);
      expect(w.state.activeTab, isNull);
    });

    test('closeByVolId removes every tab on that volume only', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      w.tabs.openTab(_container(1));
      w.tabs.openTab(_container(3));
      expect(w.tabs.closeByVolId(1), isTrue);
      expect(w.state.tabs.map((tab) => tab.volId), [2, 3]);
      expect(w.tabs.closeByVolId(42), isFalse);
    });

    test('closeByVolId on the active tab activates a surviving tab', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      w.tabs.closeByVolId(2);
      expect(w.state.activeTab!.volId, 1);
    });

    test('closeOthers keeps only the chosen tab and activates it', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      final keep = w.tabs.openTab(_container(3))!;
      w.tabs.closeOthers(keep);
      expect(w.state.tabs, hasLength(1));
      expect(w.active, keep);
      expect(w.tabs.previousTab(), isNull);
    });

    test('replaceActive swaps in a fresh id so no state can leak', () {
      final w = workspace(1);
      final oldId = w.active;
      w.tabs.replaceActive(_container(5), initialPath: 'x');
      expect(w.state.tabs, hasLength(1));
      expect(w.active, isNot(oldId));
      expect(w.state.activeTab!.volId, 5);
      expect(w.state.activeTab!.initialPath, 'x');
      expect(w.tabs.tabForKey(oldId), isNull);
    });

    test('moveTab reorders tabs and keeps the active tab active', () {
      final w = workspace(1);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      final d = w.tabs.openTab(_container(3))!;
      w.tabs.activate(b);
      w.tabs.moveTab(0, 2); // a goes to the end
      expect(w.ids, [b, d, a]);
      expect(w.active, b);
      expect(w.state.activeIndex, 0);
    });

    test('moveTab ignores no-op and out-of-range moves', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      final before = w.ids;
      final seen = w.notifications;
      w.tabs.moveTab(0, 0);
      w.tabs.moveTab(-1, 1);
      w.tabs.moveTab(0, 5);
      w.tabs.moveTab(7, 0);
      expect(w.ids, before);
      expect(w.notifications, seen);
    });

    test('closeAll empties the workspace', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      w.tabs.closeAll();
      expect(w.state.tabs, isEmpty);
      expect(w.state.activeTabId, isNull);
    });

    test('listeners are notified on every structural change', () {
      final w = workspace(1);
      final seen = w.notifications;
      final b = w.tabs.openTab(_container(2))!;
      w.tabs.activate(w.state.tabs.first.tabId);
      w.tabs.swapToPrevious();
      w.tabs.closeTab(b);
      expect(w.notifications - seen, 4);
    });
  });

  // Characterization of how Home behaves today, written before the Home logic
  // is touched. Every expectation was traced by hand through the commands.
  group('Home tab', () {
    List<bool> homes(_Workspace w) =>
        w.state.tabs.map((tab) => tab.isDashboard).toList();

    test('comes first, with the first folder tab focused and Home remembered', () {
      final w = workspace(1, includeDashboardTab: true);
      expect(homes(w), [true, false]);
      expect(w.state.activeTab!.volId, 1);
      expect(w.tabs.previousTab()!.isDashboard, isTrue);
    });

    test('a Home-only workspace needs no container', () {
      final w = _Workspace(container, null, includeDashboardTab: true);
      expect(homes(w), [true]);
      expect(w.state.activeTab!.isDashboard, isTrue);
    });

    test('openDashboardTab focuses the existing Home and never adds a second', () {
      final w = workspace(1, includeDashboardTab: true);
      final folder = w.active;

      final home = w.tabs.openDashboardTab();

      expect(w.active, home);
      expect(homes(w), [true, false]);
      expect(w.tabs.previousTab()!.tabId, folder);
    });

    test('openDashboardTab with room puts Home first and remembers where it was', () {
      final w = workspace(1);
      final folder = w.active;

      final home = w.tabs.openDashboardTab();

      expect(homes(w), [true, false]);
      expect(w.active, home);
      expect(w.tabs.previousTab()!.tabId, folder);
    });

    test('openDashboardTab at the cap replaces the active tab instead of adding', () {
      final w = workspace(1);
      for (var vol = 2; vol <= kMaxBrowserTabs; vol++) {
        w.tabs.openTab(_container(vol));
      }
      expect(w.state.atLimit, isTrue);

      final home = w.tabs.openDashboardTab();

      expect(w.state.tabs, hasLength(kMaxBrowserTabs));
      expect(w.state.tabs.where((tab) => tab.isDashboard), hasLength(1));
      expect(w.state.tabs.last.isDashboard, isTrue);
      expect(w.active, home);
    });

    test('openNewDashboardTab inserts Home after the active tab', () {
      final w = workspace(1);
      final first = w.active;
      w.tabs.openTab(_container(2));
      w.tabs.activate(first);

      final home = w.tabs.openNewDashboardTab();

      expect(home, isNotNull);
      expect(homes(w), [false, true, false]);
      expect(w.active, home);
    });

    test('openNewDashboardTab adds another Home even when one exists', () {
      final w = workspace(1, includeDashboardTab: true);
      final existing = w.state.tabs.first.tabId;

      final another = w.tabs.openNewDashboardTab();

      expect(another, isNotNull);
      expect(another, isNot(existing));
      expect(w.active, another);
      expect(homes(w), [true, false, true]);
    });

    test('closing one of several Home tabs leaves the others', () {
      final w = workspace(1, includeDashboardTab: true);
      final second = w.tabs.openNewDashboardTab()!;

      w.tabs.closeTab(second);

      expect(homes(w), [true, false]);
    });

    test('openDashboardTab focuses the Home nearest the active tab', () {
      final w = workspace(1, includeDashboardTab: true);
      w.tabs.openTab(_container(2));
      w.tabs.openTab(_container(3));
      final near = w.tabs.openNewDashboardTab()!;
      expect(homes(w), [true, false, false, false, true]);
      w.tabs.activate(w.state.tabs[3].tabId);

      expect(w.tabs.openDashboardTab(), near);
      expect(w.active, near);
      expect(homes(w), [true, false, false, false, true]);
    });

    test('openNewDashboardTab at the cap does nothing', () {
      final w = workspace(1);
      for (var vol = 2; vol <= kMaxBrowserTabs; vol++) {
        w.tabs.openTab(_container(vol));
      }
      final seen = w.notifications;

      expect(w.tabs.openNewDashboardTab(), isNull);
      expect(w.notifications, seen);
      expect(w.state.tabs.where((tab) => tab.isDashboard), isEmpty);
    });

    test('replaceActiveWithDashboard swaps the active tab for a fresh Home', () {
      final w = workspace(1);
      final first = w.active;
      w.tabs.openTab(_container(2));

      w.tabs.replaceActiveWithDashboard();

      expect(homes(w), [false, true]);
      expect(w.state.activeTab!.isDashboard, isTrue);
      expect(w.tabs.previousTab()!.tabId, first);
    });

    test('replaceActiveWithDashboard leaves only the new Home when one existed', () {
      final w = workspace(1, includeDashboardTab: true);
      final oldHome = w.state.tabs.first.tabId;

      w.tabs.replaceActiveWithDashboard();

      expect(homes(w), [true]);
      expect(w.active, isNot(oldHome));
      expect(w.tabs.previousTab(), isNull);
    });

    test('replaceActiveWithDashboard is a no-op while Home is already active', () {
      final w = workspace(1, includeDashboardTab: true);
      w.tabs.openDashboardTab();
      final seen = w.notifications;

      w.tabs.replaceActiveWithDashboard();

      expect(w.notifications, seen);
      expect(homes(w), [true, false]);
    });

    test('replaceActiveWithDashboard in an empty workspace opens Home', () {
      final w = workspace(1);
      w.tabs.closeAll();

      w.tabs.replaceActiveWithDashboard();

      expect(homes(w), [true]);
      expect(w.state.activeTab!.isDashboard, isTrue);
    });

    test('returnToDashboardAtRoot closes the tab and shows the existing Home', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final folder = w.active;

      expect(w.tabs.returnToDashboardAtRoot(folder), isTrue);

      expect(homes(w), [true]);
      expect(w.active, home);
      expect(w.tabs.previousTab(), isNull);
    });

    test('returnToDashboardAtRoot prefers the Home the person came from', () {
      final w = workspace(1, includeDashboardTab: true);
      final first = w.state.tabs.first.tabId;
      final folder = w.active;
      w.tabs.activate(first);
      final second = w.tabs.openNewDashboardTab()!;
      expect(w.ids, [first, second, folder]);
      // The second Home is the nearer one, but the first is where we came from.
      w.tabs.activate(first);
      w.tabs.activate(folder);
      expect(w.tabs.previousTab()!.tabId, first);

      expect(w.tabs.returnToDashboardAtRoot(folder), isTrue);

      expect(w.active, first);
      expect(w.ids, [first, second]);
    });

    test('returnToDashboardAtRoot otherwise goes to the nearest Home', () {
      final w = workspace(1, includeDashboardTab: true);
      final first = w.state.tabs.first.tabId;
      final f1 = w.active;
      final f2 = w.tabs.openTab(_container(2))!;
      final second = w.tabs.openNewDashboardTab()!;
      expect(w.ids, [first, f1, f2, second]);
      w.tabs.activate(f1);
      w.tabs.activate(f2);
      expect(w.tabs.previousTab()!.tabId, f1);

      expect(w.tabs.returnToDashboardAtRoot(f2), isTrue);

      expect(w.active, second);
      expect(w.ids, [first, f1, second]);
    });

    test('returnToDashboardAtRoot only acts for the active tab', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(home), isFalse);
      expect(w.notifications, seen);
    });

    test('returnToDashboardAtRoot has nothing to return to without a Home', () {
      final w = workspace(1);
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(w.active), isFalse);
      expect(w.notifications, seen);
    });

    test('returnToDashboardAtRoot on Home itself changes nothing', () {
      final w = workspace(1, includeDashboardTab: true);
      w.tabs.openDashboardTab();
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(w.active), isTrue);
      expect(w.notifications, seen);
    });

    test('opening from Home and going back puts Home back in the same slot', () {
      // Home -> open a vault from a Home tile -> back at its root.
      final w = workspace(1, includeDashboardTab: true);
      final other = w.state.tabs.last.tabId;
      w.tabs.openDashboardTab();

      w.tabs.replaceActive(_container(2), origin: BrowserTabOrigin.home);
      expect(homes(w), [false, false], reason: 'Home gives way to the vault');
      expect(w.state.activeTab!.origin, BrowserTabOrigin.home);

      // Nothing to return to as a separate tab, so Home takes the slot back.
      expect(w.tabs.returnToDashboardAtRoot(w.active), isFalse);
      w.tabs.replaceActiveWithDashboard();

      expect(homes(w), [true, false]);
      expect(w.state.activeTab!.isDashboard, isTrue);
      expect(w.state.tabs.last.tabId, other, reason: 'other tab is untouched');
    });
  });

  group('tab origin', () {
    test('tabs are not opened from Home unless they say so', () {
      final w = workspace(1);
      expect(w.state.activeTab!.origin, BrowserTabOrigin.other);
      w.tabs.openTab(_container(2));
      expect(w.state.activeTab!.origin, BrowserTabOrigin.other);
    });

    test('openTab and replaceActive record where the tab came from', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2), origin: BrowserTabOrigin.home);
      expect(w.state.activeTab!.origin, BrowserTabOrigin.home);

      w.tabs.replaceActive(_container(3), origin: BrowserTabOrigin.home);
      expect(w.state.activeTab!.origin, BrowserTabOrigin.home);

      w.tabs.replaceActive(_container(4));
      expect(w.state.activeTab!.origin, BrowserTabOrigin.other);
    });

    test('setOrigin updates a reused tab and keeps its id and path', () {
      final w = workspace(1);
      w.tabs.replaceActive(_container(2), initialPath: 'docs');
      final id = w.active;

      w.tabs.setOrigin(id, BrowserTabOrigin.home);
      expect(w.active, id);
      expect(w.state.activeTab!.origin, BrowserTabOrigin.home);
      expect(w.state.activeTab!.initialPath, 'docs');
      expect(w.state.activeTab!.volId, 2);

      w.tabs.setOrigin(id, BrowserTabOrigin.other);
      expect(w.state.activeTab!.origin, BrowserTabOrigin.other);
    });

    test('setOrigin to the same value is not a change', () {
      final w = workspace(1);
      final seen = w.notifications;
      w.tabs.setOrigin(w.active, BrowserTabOrigin.other);
      expect(w.notifications, seen);
    });

    test('setOrigin ignores unknown tabs and Home', () {
      final w = workspace(1, includeDashboardTab: true);
      final homeId = w.tabs.openDashboardTab();
      final seen = w.notifications;
      w.tabs.setOrigin(homeId, BrowserTabOrigin.home);
      w.tabs.setOrigin(TabId.allocate(), BrowserTabOrigin.home);
      expect(w.notifications, seen);
      expect(w.state.activeTab!.isDashboard, isTrue);
    });
  });

  group('returning Home', () {
    test('activates the open Home tab and closes the tab it left', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final folder = w.active;

      expect(w.tabs.returnToDashboardAtRoot(folder), isTrue);

      expect(w.ids, [home]);
      expect(w.active, home);
      expect(w.tabs.tabForKey(folder), isNull);
    });

    test('leaves every other tab where it was', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final first = w.active;
      final second = w.tabs.openTab(_container(2))!;
      expect(w.ids, [home, first, second]);

      expect(w.tabs.returnToDashboardAtRoot(second), isTrue);

      expect(w.ids, [home, first]);
      expect(w.active, home);
    });

    test('works when Home sits to the right of the tab', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final folder = w.active;
      w.tabs.moveTab(0, 1);
      expect(w.ids, [folder, home]);

      expect(w.tabs.returnToDashboardAtRoot(folder), isTrue);

      expect(w.ids, [home]);
      expect(w.active, home);
    });

    test('does not keep the closed tab as the previous one', () {
      final w = workspace(1, includeDashboardTab: true);
      final folder = w.active;
      expect(w.tabs.previousTab(), isNotNull);

      w.tabs.returnToDashboardAtRoot(folder);

      expect(w.tabs.previousTab(), isNull);
    });

    test('is one change for the UI, not a close followed by a switch', () {
      final w = workspace(1, includeDashboardTab: true);
      final seen = w.notifications;

      w.tabs.returnToDashboardAtRoot(w.active);

      expect(w.notifications - seen, 1);
    });

    test('ignores a tab that is not the active one', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      final folder = w.active;
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(home), isFalse);

      expect(w.ids, [home, folder]);
      expect(w.active, folder);
      expect(w.notifications, seen);
    });

    test('leaves Home alone when it is already the active tab', () {
      final w = workspace(1, includeDashboardTab: true);
      final home = w.state.tabs.first.tabId;
      w.tabs.activate(home);
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(home), isTrue);

      expect(w.state.tabs, hasLength(2));
      expect(w.active, home);
      expect(w.notifications, seen);
    });

    test('reports false, changing nothing, when there is no Home tab', () {
      final w = workspace(1);
      final seen = w.notifications;

      expect(w.tabs.returnToDashboardAtRoot(w.active), isFalse);

      expect(w.state.tabs, hasLength(1));
      expect(w.notifications, seen);
    });
  });

  group('aggregatedTabsSelectionProvider', () {
    const report = RawEntry(
      name: 'report.txt',
      isDir: false,
      sizeBytes: 100,
      modifiedSecs: 1,
    );
    const photo = RawEntry(
      name: 'photo.jpg',
      isDir: false,
      sizeBytes: 50,
      modifiedSecs: 1,
    );
    const folder = RawEntry(
      name: 'photos',
      isDir: true,
      sizeBytes: 0,
      modifiedSecs: 1,
    );

    AggregatedTabsSelection aggregate(BrowserTabsConfig config) =>
        container.read(aggregatedTabsSelectionProvider(config));

    test('sums every file tab and flags folders that are not sized yet', () {
      final w = workspace(1);
      final first = w.active;
      final second = w.tabs.openTab(_container(2))!;
      container
          .read(fileBrowserSelectionProvider(first).notifier)
          .setSelectedItems({report, folder});
      container
          .read(fileBrowserSelectionProvider(second).notifier)
          .setSelectedItems({photo});

      final selection = aggregate(w.config);

      expect(selection.hasSelection, isTrue);
      expect(selection.count, 3);
      expect(selection.bytes, 150);
      expect(selection.hasPendingFolderSizes, isTrue);
      expect(selection.itemsByTab[first], {report, folder});
      expect(selection.itemsByTab[second], {photo});
    });

    test('follows selection changes and clears with the selection', () {
      final w = workspace(1);
      final notifier = container.read(
        fileBrowserSelectionProvider(w.active).notifier,
      );

      notifier.toggleSelectItem(report);
      expect(aggregate(w.config).count, 1);
      expect(aggregate(w.config).bytes, 100);

      notifier.exitSelectionMode();
      final cleared = aggregate(w.config);
      expect(cleared.hasSelection, isFalse);
      expect(cleared.bytes, 0);
      expect(cleared.hasPendingFolderSizes, isFalse);
    });

    test('hands out read-only sets', () {
      final w = workspace(1);
      container
          .read(fileBrowserSelectionProvider(w.active).notifier)
          .setSelectedItems({report});

      final items = aggregate(w.config).itemsByTab[w.active]!;

      expect(() => items.add(photo), throwsUnsupportedError);
      expect(() => items.remove(report), throwsUnsupportedError);
    });

    test('leaves the Dashboard tab out', () {
      final w = workspace(1, includeDashboardTab: true);

      final selection = aggregate(w.config);

      expect(selection.itemsByTab.keys, [w.active]);
      expect(selection.hasSelection, isFalse);
    });
  });

  group('BrowserTabsConfig', () {
    test('is equal to itself and to nothing else', () {
      final a = BrowserTabsConfig.create(initialContainer: _container(1));
      final b = BrowserTabsConfig.create(initialContainer: _container(1));
      expect(a, equals(a));
      expect(a.hashCode, a.hashCode);
      expect(a, isNot(equals(b)));
    });

    test('is not an app root unless asked to be', () {
      expect(BrowserTabsConfig.create().appRoot, isFalse);
      expect(
        BrowserTabsConfig.create(
          initialContainer: _container(1),
          appRoot: true,
        ).appRoot,
        isTrue,
      );
    });
  });

  // BEGIN dual-pane tests
  group('dual pane', () {
    List<TabId> inPane(_Workspace w, TabPane pane) =>
        w.state.tabsInPane(pane).map((tab) => tab.tabId).toList();

    /// `A | B`: one tab in each pane, B (secondary) focused.
    ({_Workspace w, TabId a, TabId b}) split() {
      final w = workspace(1);
      final a = w.active;
      w.tabs.setSplitAvailable(true);
      final b = w.tabs.openTab(_container(2))!;
      return (w: w, a: a, b: b);
    }

    /// `A, C | B` with C (primary) focused.
    ({_Workspace w, TabId a, TabId b, TabId c}) twoAndOne() {
      final s = split();
      s.w.tabs.focusPane(TabPane.primary);
      final c = s.w.tabs.openTab(_container(3))!;
      return (w: s.w, a: s.a, b: s.b, c: c);
    }

    test('a tab opened while the layout can split starts the second pane', () {
      final s = split();
      expect(s.w.state.isSplit, isTrue);
      expect(s.w.state.activeTab!.pane, TabPane.secondary);
      expect(s.w.state.activeTabIdOfPane(TabPane.primary), s.a);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
      expect(s.w.state.focusedPane, TabPane.secondary);
    });

    test('without room to split, tabs stay in one pane', () {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      expect(w.state.hasBothPanes, isFalse);
      expect(w.state.isSplit, isFalse);
      expect(w.state.tabs.every((tab) => tab.pane == TabPane.primary), isTrue);
    });

    test('switching tabs in one pane leaves the other pane alone', () {
      final s = twoAndOne();
      expect(inPane(s.w, TabPane.primary), [s.a, s.c]);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);

      s.w.tabs.activate(s.a);
      expect(s.w.active, s.a);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);

      s.w.tabs.activate(s.c);
      expect(s.w.active, s.c);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
      expect(s.w.state.isSplit, isTrue);
    });

    test('focusing the other pane keeps what each pane shows', () {
      final s = twoAndOne();
      s.w.tabs.activate(s.b);
      expect(s.w.active, s.b);
      expect(s.w.state.activeTabIdOfPane(TabPane.primary), s.c);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);

      s.w.tabs.focusPane(TabPane.primary);
      expect(s.w.active, s.c);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
    });

    test('tabs are kept as primary group then secondary group', () {
      final s = twoAndOne();
      expect(s.w.ids, [s.a, s.c, s.b]);
      // Opening in the secondary pane lands inside its group.
      s.w.tabs.focusPane(TabPane.secondary);
      final d = s.w.tabs.openTab(_container(4))!;
      expect(s.w.ids, [s.a, s.c, s.b, d]);
      expect(s.w.state.tabs.map((tab) => tab.pane), [
        TabPane.primary,
        TabPane.primary,
        TabPane.secondary,
        TabPane.secondary,
      ]);
    });

    test('moveToPane shows the tab in the new pane, which takes focus', () {
      final s = twoAndOne();
      s.w.tabs.moveToPane(s.c, TabPane.secondary);
      expect(s.w.state.tabs.firstWhere((t) => t.tabId == s.c).pane,
          TabPane.secondary);
      expect(s.w.active, s.c);
      expect(s.w.state.activeTabIdOfPane(TabPane.primary), s.a);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.c);
      expect(s.w.ids, [s.a, s.c, s.b]);
    });

    test('moving a pane\'s last tab away collapses to a single pane', () {
      final s = split();
      s.w.tabs.moveToPane(s.a, TabPane.secondary);
      expect(s.w.state.hasBothPanes, isFalse);
      expect(s.w.state.isSplit, isFalse);
      expect(s.w.state.tabs.every((t) => t.pane == TabPane.primary), isTrue);
      expect(s.w.active, s.a);
    });

    test('closing a pane\'s last tab collapses and focuses the other pane', () {
      final s = split();
      s.w.tabs.closeTab(s.b);
      expect(s.w.ids, [s.a]);
      expect(s.w.active, s.a);
      expect(s.w.state.isSplit, isFalse);
    });

    test('closing the active tab picks a neighbour in its own pane', () {
      final s = twoAndOne();
      // Make the other pane the one used last, so "previous" is tempting.
      s.w.tabs.activate(s.b);
      s.w.tabs.activate(s.c);
      s.w.tabs.closeTab(s.c);
      expect(s.w.active, s.a);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
      expect(s.w.state.isSplit, isTrue);
    });

    test('closing the tab an unfocused pane shows moves it to a neighbour', () {
      final s = split();
      s.w.tabs.focusPane(TabPane.secondary);
      final d = s.w.tabs.openTab(_container(4))!; // A | B, D, D shown
      s.w.tabs.activate(s.b);
      s.w.tabs.focusPane(TabPane.primary); // B is shown, unfocused
      s.w.tabs.closeTab(s.b);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), d);
      expect(s.w.active, s.a);
    });

    test('openInOtherPane shows the new tab in the other pane', () {
      final s = split();
      final x = s.w.tabs.openInOtherPane(_container(5))!;
      expect(s.w.state.tabs.firstWhere((t) => t.tabId == x).pane,
          TabPane.primary);
      expect(s.w.active, x);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
    });

    test('openInOtherPane can leave focus where it was', () {
      final s = split();
      final x = s.w.tabs.openInOtherPane(_container(5), focus: false)!;
      expect(s.w.active, s.b);
      expect(s.w.state.activeTabIdOfPane(TabPane.primary), x);
    });

    test('openInOtherPane respects the tab limit', () {
      final s = split();
      while (!s.w.state.atLimit) {
        s.w.tabs.openTab(_container(9));
      }
      expect(s.w.tabs.openInOtherPane(_container(5)), isNull);
    });

    test('becoming splittable splits a single pane', () {
      final w = workspace(1);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      final c = w.tabs.openTab(_container(3))!;
      w.tabs.setSplitAvailable(true);
      // The tab used before the current one moves across.
      expect(inPane(w, TabPane.primary), [a, c]);
      expect(inPane(w, TabPane.secondary), [b]);
      expect(w.active, c);
      expect(w.state.activeTabIdOfPane(TabPane.secondary), b);
    });

    test('losing the room to split keeps the arrangement', () {
      final s = twoAndOne();
      s.w.tabs.setSplitAvailable(false);
      expect(s.w.state.isSplit, isFalse);
      expect(s.w.state.splitAvailable, isFalse);
      s.w.tabs.setSplitAvailable(true);
      expect(inPane(s.w, TabPane.primary), [s.a, s.c]);
      expect(inPane(s.w, TabPane.secondary), [s.b]);
    });

    test('closeOthers and closeToRight only touch the tab\'s own pane', () {
      final s = twoAndOne();
      s.w.tabs.closeToRight(s.a);
      expect(s.w.ids, [s.a, s.b]);

      final t = twoAndOne();
      t.w.tabs.closeOthers(t.a);
      expect(t.w.ids, [t.a, t.b]);
      expect(t.w.active, t.a);
    });

    test('closeToRight on a pane\'s last tab changes nothing', () {
      final s = twoAndOne();
      final seen = s.w.notifications;
      s.w.tabs.closeToRight(s.c);
      expect(s.w.notifications, seen);
    });

    test('reorderTabsInPane counts indexes inside the pane', () {
      final s = twoAndOne();
      s.w.tabs.focusPane(TabPane.secondary);
      final d = s.w.tabs.openTab(_container(4))!;
      s.w.tabs.reorderTabsInPane(TabPane.secondary, 0, 1);
      expect(s.w.ids, [s.a, s.c, d, s.b]);
      s.w.tabs.reorderTabsInPane(TabPane.secondary, 0, 2);
      expect(s.w.ids, [s.a, s.c, d, s.b]);
    });

    test('a drag cannot carry a tab into the other pane', () {
      final s = twoAndOne();
      s.w.tabs.reorderTabs(0, 2);
      expect(inPane(s.w, TabPane.primary), [s.c, s.a]);
      expect(inPane(s.w, TabPane.secondary), [s.b]);
      expect(s.w.ids, [s.c, s.a, s.b]);
    });

    test('closeByVolId picks a survivor in the active tab\'s pane', () {
      final s = twoAndOne(); // C is vol 3, active
      expect(s.w.tabs.closeByVolId(3), isTrue);
      expect(s.w.active, s.a);
      expect(s.w.state.activeTabIdOfPane(TabPane.secondary), s.b);
    });

    test('Home in the other pane: back at the root closes the tab in place',
        () {
      final w = workspace(1, includeDashboardTab: true);
      w.tabs.setSplitAvailable(true); // Home moves across
      final home = w.state.tabs.firstWhere((t) => t.isDashboard);
      expect(home.pane, TabPane.secondary);
      final a = w.active;
      final b = w.tabs.openTab(_container(2))!;
      expect(w.state.tabs.firstWhere((t) => t.tabId == b).pane,
          TabPane.primary);
      expect(w.tabs.returnToDashboardAtRoot(b), isTrue);
      expect(w.ids, [a, home.tabId]);
      expect(w.active, a);
      expect(w.state.isSplit, isTrue);
    });

    test('the tab cap leaves room for both panes', () {
      expect(kMaxBrowserTabs, 6);
    });
  });
  // END dual-pane tests

  group('app-root workspace (decoy mode)', () {
    test('supports multiple tabs like any other workspace', () {
      final w = workspace(1, appRoot: true);
      expect(w.tabs.openTab(_container(2)), isNotNull);
      expect(w.state.tabs, hasLength(2));
      expect(w.state.tabs.every((tab) => !tab.isDashboard), isTrue);
    });

    test('can be emptied and reopened, which the shell relies on', () {
      final w = workspace(1, appRoot: true);
      expect(w.tabs.closeByVolId(1), isTrue);
      expect(w.state.tabs, isEmpty);

      final reopened = w.tabs.openTab(_container(2));
      expect(reopened, isNotNull);
      expect(w.state.tabs, hasLength(1));
      expect(w.state.activeTabId, reopened);
    });
  });

  group('category tabs', () {
    test('opens a category tab and activates it', () {
      final w = workspace(1);
      final catId = w.tabs.openCategoryTab(FileCategory.images);
      expect(catId, isNotNull);
      expect(w.state.tabs, hasLength(2));
      expect(w.active, catId);
      final tab = w.state.activeTab!;
      expect(tab.isCategory, isTrue);
      expect(tab.isDashboard, isFalse);
      expect(tab.category, FileCategory.images);
      expect(tab.volId, isNull);
    });

    test(
      'reopening the same category tab activates it instead of duplicating',
      () {
        final w = workspace(1);
        final first = w.tabs.openCategoryTab(FileCategory.images)!;
        final second = w.tabs.openTab(_container(2))!;
        expect(w.active, second);

        final reactivated = w.tabs.openCategoryTab(FileCategory.images);
        expect(reactivated, first);
        expect(w.active, first);
        expect(w.state.tabs, hasLength(3));
      },
    );

    test('opening different categories creates distinct tabs', () {
      final w = workspace(1);
      final img = w.tabs.openCategoryTab(FileCategory.images)!;
      final vid = w.tabs.openCategoryTab(FileCategory.videos)!;
      expect(img, isNot(vid));
      expect(w.state.tabs, hasLength(3));
      expect(w.state.tabs.where((t) => t.isCategory), hasLength(2));
    });

    test('closing a vault by volId does not close category tabs', () {
      final w = workspace(1);
      final catId = w.tabs.openCategoryTab(FileCategory.images)!;
      expect(w.state.tabs, hasLength(2));
      w.tabs.closeByVolId(1);
      expect(w.state.tabs, hasLength(1));
      expect(w.state.tabs.single.tabId, catId);
    });

    test('respects tab cap for category tabs', () {
      final w = workspace(1);
      for (var i = 2; i <= kMaxBrowserTabs; i++) {
        expect(w.tabs.openTab(_container(i)), isNotNull);
      }
      expect(w.state.tabs, hasLength(kMaxBrowserTabs));
      final catId = w.tabs.openCategoryTab(FileCategory.images);
      expect(catId, isNull);
      expect(w.state.tabs, hasLength(kMaxBrowserTabs));
    });
  });

  group('BrowserTabs starting on a category', () {
    // The window of a category tab that was dragged out of another window.
    BrowserTabsConfig categoryConfig({
      MountedContainer? local,
      bool includeVaults = true,
    }) => BrowserTabsConfig.create(
      initialCategory: FileCategory.videos,
      initialCategoryContainer: local,
      initialCategoryIncludesVaults: includeVaults,
    );

    BrowserTabsState read(BrowserTabsConfig config) {
      final sub = container.listen<BrowserTabsState>(
        browserTabsProvider(config),
        (_, _) {},
      );
      addTearDown(sub.close);
      return container.read(browserTabsProvider(config));
    }

    test('opens with that category as its one active tab', () {
      final state = read(categoryConfig());
      expect(state.tabs, hasLength(1));
      final tab = state.activeTab!;
      expect(tab.isCategory, isTrue);
      expect(tab.category, FileCategory.videos);
      expect(state.activeTabId, tab.tabId);
      expect(state.previousTabId, isNull);
    });

    test('keeps the tab\'s own settings', () {
      final local = _container(7, 'device');
      final tab = read(
        categoryConfig(local: local, includeVaults: false),
      ).activeTab!;
      expect(tab.primaryLocalContainer, same(local));
      expect(tab.includeVaults, isFalse);
    });

    test('a folder location wins over a category when both are given', () {
      final config = BrowserTabsConfig.create(
        initialContainer: _container(3),
        initialCategory: FileCategory.images,
      );
      final tab = read(config).activeTab!;
      expect(tab.isCategory, isFalse);
      expect(tab.volId, 3);
    });

    test('with a Vaults tab as well, the category is the active one', () {
      final config = BrowserTabsConfig.create(
        includeDashboardTab: true,
        initialCategory: FileCategory.audio,
      );
      final state = read(config);
      expect(state.tabs, hasLength(2));
      expect(state.tabs.first.isDashboard, isTrue);
      expect(state.activeTab!.category, FileCategory.audio);
      expect(state.previousTabId, state.tabs.first.tabId);
    });
  });

  group('BrowserTabs.adoptTab (a tab dragged in from another window)', () {
    // The tab as it was in the window it came from: a tab of that window's
    // own, with an id of its own.
    BrowserTabState foreignFolder(int volId, [String? path]) =>
        BrowserTabState.folder(
          tabId: TabId.allocate(),
          container: _container(volId),
          initialPath: path,
        );

    /// A workspace of three tabs on vaults 1, 2 and 3, the second active.
    _Workspace three() {
      final w = workspace(1);
      w.tabs.openTab(_container(2));
      w.tabs.openTab(_container(3));
      w.tabs.activate(w.ids[1]);
      return w;
    }

    List<int?> vols(_Workspace w) => w.state.tabs.map((t) => t.volId).toList();

    test('opens the same place as a new active tab at the slot', () {
      final w = three();
      final from = foreignFolder(7, '/photos');
      final id = w.tabs.adoptTab(from, initialPath: '/photos', slot: 1)!;
      expect(vols(w), [1, 7, 2, 3]);
      expect(w.active, id);
      final adopted = w.tabs.tabForKey(id)!;
      expect(adopted.volId, 7);
      expect((adopted.kind as FolderTab).initialPath, '/photos');
    });

    test('is a tab of its own: only the place carries over', () {
      final w = three();
      final from = foreignFolder(7);
      final id = w.tabs.adoptTab(from, slot: 0)!;
      expect(id, isNot(from.tabId));
      expect(w.tabs.tabForKey(from.tabId), isNull);
    });

    test('a slot of 0 is the front, one past the end is the back', () {
      final w = three();
      w.tabs.adoptTab(foreignFolder(7), slot: 0);
      expect(vols(w), [7, 1, 2, 3]);
      final x = three();
      x.tabs.adoptTab(foreignFolder(8), slot: 3);
      expect(vols(x), [1, 2, 3, 8]);
    });

    test('a slot out of range goes to the nearest end', () {
      final w = three();
      w.tabs.adoptTab(foreignFolder(7), slot: 99);
      expect(vols(w), [1, 2, 3, 7]);
      final x = three();
      x.tabs.adoptTab(foreignFolder(8), slot: -4);
      expect(vols(x), [8, 1, 2, 3]);
    });

    test('keeps the order of the tabs that were there', () {
      final w = three();
      w.tabs.adoptTab(foreignFolder(7), slot: 2);
      expect(vols(w), [1, 2, 7, 3]);
    });

    test('is turned away at the tab limit, and nothing changes', () {
      final w = workspace(1);
      while (!w.state.atLimit) {
        w.tabs.openTab(_container(w.state.tabs.length + 10));
      }
      final before = vols(w);
      expect(w.tabs.adoptTab(foreignFolder(7), slot: 0), isNull);
      expect(vols(w), before);
    });

    test('takes in a category with its settings', () {
      final w = three();
      final local = _container(5, 'device');
      final from = BrowserTabState.category(
        tabId: TabId.allocate(),
        category: FileCategory.videos,
        primaryLocalContainer: local,
        includeVaults: false,
      );
      final id = w.tabs.adoptTab(from, slot: 0)!;
      final adopted = w.tabs.tabForKey(id)!;
      expect(w.state.tabs.first.tabId, id);
      expect(adopted.category, FileCategory.videos);
      expect(adopted.primaryLocalContainer, same(local));
      expect(adopted.includeVaults, isFalse);
    });

    test('a category that is already open is shown, not opened twice', () {
      final w = workspace(1);
      final open = w.tabs.openCategoryTab(FileCategory.audio)!;
      w.tabs.openTab(_container(2));
      final before = w.state.tabs.length;
      final from = BrowserTabState.category(
        tabId: TabId.allocate(),
        category: FileCategory.audio,
      );
      final id = w.tabs.adoptTab(from, slot: 0);
      expect(id, open);
      expect(w.state.tabs, hasLength(before));
      expect(w.active, open);
    });

    test('takes in a Vaults tab', () {
      final w = three();
      final from = BrowserTabState.home(tabId: TabId.allocate());
      final id = w.tabs.adoptTab(from, slot: 1)!;
      expect(w.state.tabs[1].tabId, id);
      expect(w.state.tabs[1].isDashboard, isTrue);
      expect(w.active, id);
    });
  });

  group('WorkspaceTab & ToolWorkspaceTab', () {
    test('acceptsFileDrop is true only for FolderWorkspaceTab', () {
      final c = _container(1, 'Vault');
      final folder = FolderWorkspaceTab(
        tabId: TabId.allocate(),
        container: c,
        path: '/docs',
      );
      final tool = ToolWorkspaceTab(
        tabId: TabId.allocate(),
        toolType: ToolType.hashVerifier,
      );
      final home = HomeWorkspaceTab(tabId: TabId.allocate());
      final cat = CategoryWorkspaceTab(
        tabId: TabId.allocate(),
        category: FileCategory.documents,
      );

      expect(folder.acceptsFileDrop, isTrue);
      expect(folder.isCloseable, isTrue);
      expect(folder.path, '/docs');
      expect(folder.vaultId, '1');
      expect(tool.acceptsFileDrop, isFalse);
      expect(tool.isCloseable, isTrue);
      expect(home.acceptsFileDrop, isFalse);
      expect(cat.acceptsFileDrop, isFalse);
    });

    test('toJson / fromJson round-trips folder and tool tabs cleanly', () {
      final c = _container(9, 'ArchiveVault');
      final folder = FolderWorkspaceTab(
        tabId: TabId.allocate(),
        id: 'folder-9',
        title: 'ArchiveVault',
        container: c,
        initialPath: '/work',
      );
      final restoredFolder = WorkspaceTab.fromJson(folder.toJson());
      expect(restoredFolder, isA<FolderWorkspaceTab>());
      final rf = restoredFolder as FolderWorkspaceTab;
      expect(rf.id, 'folder-9');
      expect(rf.path, '/work');
      expect(rf.container?.volId, 9);
      expect(rf.container?.displayName, 'ArchiveVault');

      final tool = ToolWorkspaceTab(
        tabId: TabId.allocate(),
        id: 'tool-hash-42',
        toolType: ToolType.hashVerifier,
        initialArgs: const {'path': 'secret.zip', 'volId': 9},
      );
      final restoredTool = WorkspaceTab.fromJson(tool.toJson());
      expect(restoredTool, isA<ToolWorkspaceTab>());
      final rt = restoredTool as ToolWorkspaceTab;
      expect(rt.id, 'tool-hash-42');
      expect(rt.toolType, ToolType.hashVerifier);
      expect(rt.initialArgs, {'path': 'secret.zip', 'volId': 9});
      expect(rt.acceptsFileDrop, isFalse);
      // Fresh session-local TabId allocated to avoid collisions across windows.
      expect(rt.tabId, isNot(tool.tabId));
    });

    test('openToolTab opens, focuses single instance, and updates args', () {
      final w = workspace(1);
      final folderId = w.active;
      final firstId = w.tabs.openToolTab(ToolType.hashVerifier)!;

      expect(w.state.tabs, hasLength(2));
      expect(w.active, firstId);
      final tab1 = w.tabs.tabForKey(firstId) as ToolWorkspaceTab;
      expect(tab1.toolType, ToolType.hashVerifier);
      expect(tab1.id, startsWith('tool-hashVerifier-'));
      expect(tab1.argsVersion, 0);

      // Switch back to folder, then re-open same tool -> focuses existing tab.
      w.tabs.activate(folderId);
      expect(w.active, folderId);

      final secondId = w.tabs.openToolTab(ToolType.hashVerifier);
      expect(secondId, firstId);
      expect(w.state.tabs, hasLength(2));
      expect(w.active, firstId);

      // Opening with initialArgs updates the existing tool tab and bumps argsVersion.
      final updatedId = w.tabs.openToolTab(
        ToolType.hashVerifier,
        args: const {'path': 'a.bin', 'displayName': 'a.bin'},
      );
      expect(updatedId, firstId);
      final updatedTab = w.tabs.tabForKey(firstId) as ToolWorkspaceTab;
      expect(updatedTab.initialArgs?['path'], 'a.bin');
      expect(updatedTab.argsVersion, 1);

      // Different tool opens its own tab.
      final analyzerId = w.tabs.openToolTab(ToolType.storageAnalyzer)!;
      expect(analyzerId, isNot(firstId));
      expect(w.state.tabs, hasLength(3));
      expect(w.active, analyzerId);

      // Closing by string id focuses previous/adjacent tab.
      w.tabs.closeTabById(updatedTab.id);
      expect(w.state.tabs, hasLength(2));
      w.tabs.closeTabAt(1);
      expect(w.state.tabs, hasLength(1));
      expect(w.active, folderId);
    });

    test('closeByVolId and aggregatedTabsSelectionProvider skip tool tabs', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final config = BrowserTabsConfig.create(initialContainer: _container(3));
      final sub = container.listen(browserTabsProvider(config), (_, _) {});
      addTearDown(sub.close);
      final selSub = container.listen(
        aggregatedTabsSelectionProvider(config),
        (_, _) {},
      );
      addTearDown(selSub.close);

      final notifier = container.read(browserTabsProvider(config).notifier);
      final toolId = notifier.openToolTab(ToolType.vaultSync)!;

      expect(container.read(aggregatedTabsSelectionProvider(config)).hasSelection, isFalse);
      notifier.closeByVolId(3);
      expect(container.read(browserTabsProvider(config)).tabs.map((t) => t.tabId), [toolId]);
    });

    test('BrowserTabsConfig starts with initialTool and adoptTab handles tools', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final detachedConfig = BrowserTabsConfig.create(
        initialTool: ToolType.storageAnalyzer,
        initialToolArgs: const {'path': 'Photos', 'volId': 5},
      );
      final detachedSub = container.listen(
        browserTabsProvider(detachedConfig),
        (_, _) {},
      );
      addTearDown(detachedSub.close);

      final state = container.read(browserTabsProvider(detachedConfig));
      expect(state.tabs, hasLength(1));
      final detachedTab = state.activeTab as ToolWorkspaceTab;
      expect(detachedTab.toolType, ToolType.storageAnalyzer);
      expect(detachedTab.initialArgs, {'path': 'Photos', 'volId': 5});

      // Adopt into another workspace at slot 0.
      final target = workspace(1);
      target.tabs.openTab(_container(2));
      final adoptedId = target.tabs.adoptTab(detachedTab, slot: 0)!;
      expect(target.state.tabs.first.tabId, adoptedId);
      final adopted = target.tabs.tabForKey(adoptedId) as ToolWorkspaceTab;
      expect(adopted.toolType, ToolType.storageAnalyzer);
      expect(adopted.initialArgs, {'path': 'Photos', 'volId': 5});
    });
  });
}
