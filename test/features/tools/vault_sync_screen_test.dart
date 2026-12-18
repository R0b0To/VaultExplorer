import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/tool_tab_scope.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/tools/models/vault_sync_models.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_sync_controller.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_sync_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

/// The real [VaultSync] notifier, started from a state of the test's choosing.
///
/// Only `build` is replaced, so taps on the screen go through the real
/// `setFilter`, `toggleSelected`, `setOverrides`, `swapSides` and so on. It
/// still calls `super.build()` first because that sets up the service that
/// `actionFor` needs.
class _FakeVaultSync extends VaultSync {
  _FakeVaultSync(this._initial);

  final VaultSyncState _initial;

  @override
  VaultSyncState build() {
    super.build();
    return _initial;
  }
}

MountedContainer _container(int volId, String name, {bool readOnly = false}) =>
    MountedContainer(
      volId: volId,
      uri: 'file:///v$volId.hc',
      displayName: name,
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 1000000,
      freeSpace: 500000,
      readOnly: readOnly,
      containerFormat: 'veracrypt',
    );

VaultSyncSide _side(MountedContainer container, [String path = '']) =>
    VaultSyncSide(container: container, relativePath: path);

const _onlyLeft = VaultDiffEntry(
  relativePath: 'only-left.txt',
  name: 'only-left.txt',
  isDir: false,
  status: VaultDiffStatus.onlyLeft,
  leftSizeBytes: 100,
  leftModifiedSecs: 1000,
);

const _leftNewer = VaultDiffEntry(
  relativePath: 'newer.txt',
  name: 'newer.txt',
  isDir: false,
  status: VaultDiffStatus.leftNewer,
  leftSizeBytes: 200,
  leftModifiedSecs: 2000,
  rightSizeBytes: 150,
  rightModifiedSecs: 1000,
);

const _conflicted = VaultDiffEntry(
  relativePath: 'conflict.txt',
  name: 'conflict.txt',
  isDir: false,
  status: VaultDiffStatus.conflicted,
  leftSizeBytes: 10,
  leftModifiedSecs: 500,
  rightSizeBytes: 20,
  rightModifiedSecs: 500,
);

const _onlyRight = VaultDiffEntry(
  relativePath: 'extra.txt',
  name: 'extra.txt',
  isDir: false,
  status: VaultDiffStatus.onlyRight,
  rightSizeBytes: 50,
  rightModifiedSecs: 700,
);

/// Tests for [VaultSyncScreen]: which card the screen shows for each phase of a
/// comparison, what the diff list and the queued-changes bar say, and how
/// filtering, selecting and skipping entries behave.
///
/// The screen sits in a [ToolTabScope], as it does on desktop, so the page
/// title and transfer button live outside the page body and are not built.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  final vault1 = _container(1, 'Vault 1');
  final vault2 = _container(2, 'Vault 2');
  final readOnlyVault = _container(3, 'Vault RO', readOnly: true);

  setUp(() {
    // Selecting an entry gives haptic feedback; swallow the platform call.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  /// A finished comparison between [left] and [right] with a few differences.
  VaultSyncState results({
    MountedContainer? left,
    MountedContainer? right,
    List<VaultDiffEntry> entries = const [_onlyLeft, _leftNewer, _conflicted],
    SyncDirection direction = SyncDirection.twoWay,
    bool resultsStale = false,
    bool isSyncing = false,
  }) => VaultSyncState(
    left: _side(left ?? vault1),
    right: _side(right ?? vault2),
    progress: const VaultSyncScanProgress(
      stage: VaultSyncScanStage.complete,
      dirsScanned: 3,
      entriesCompared: 7,
    ),
    entries: entries,
    identicalCount: 4,
    direction: direction,
    resultsStale: resultsStale,
    isSyncing: isSyncing,
  );

  /// Pumps the screen with [state]. Pass `settle: false` for states that show a
  /// spinner, which never lets `pumpAndSettle` finish.
  Future<ProviderContainer> pump(
    WidgetTester tester,
    VaultSyncState state, {
    Size size = const Size(1280, 1200),
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        vaultSyncProvider.overrideWith(() => _FakeVaultSync(state)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ToolTabScope(
            onCloseTab: () {},
            child: VaultSyncScreen(
              mountedContainers: ValueNotifier<List<MountedContainer>>(
                const [],
              ),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return container;
  }

  VaultSyncState syncState(ProviderContainer container) =>
      container.read(vaultSyncProvider);

  /// The button that carries [label]; `FilledButton.icon` and
  /// `TextButton.icon` build subclasses, so match by `is`, not by exact type.
  T buttonLabelled<T extends ButtonStyleButton>(
    WidgetTester tester,
    String label,
  ) {
    final finder = find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is T),
    );
    return tester.widget<T>(finder.first);
  }

  group('before a comparison', () {
    testWidgets('asks for a storage on each side when none is chosen', (
      tester,
    ) async {
      await pump(tester, const VaultSyncState());

      expect(find.text(l10n.vaultSyncIntroTitle), findsOneWidget);
      expect(find.text(l10n.vaultSyncTapToSelect), findsNWidgets(2));
      expect(find.text(l10n.vaultSyncChooseButton), findsNWidgets(2));
      expect(
        buttonLabelled<FilledButton>(
          tester,
          l10n.vaultSyncCompareButton,
        ).onPressed,
        isNull,
      );
    });

    testWidgets('names both sides and enables Compare once both are chosen', (
      tester,
    ) async {
      await pump(
        tester,
        VaultSyncState(left: _side(vault1), right: _side(vault2)),
      );

      expect(find.text('Vault 1'), findsWidgets);
      expect(find.text('Vault 2'), findsWidgets);
      expect(find.text(l10n.vaultSyncChangeButton), findsNWidgets(2));
      expect(
        buttonLabelled<FilledButton>(
          tester,
          l10n.vaultSyncCompareButton,
        ).onPressed,
        isNotNull,
      );
    });

    testWidgets('flags a read-only destination', (tester) async {
      await pump(
        tester,
        VaultSyncState(left: _side(vault1), right: _side(readOnlyVault)),
      );

      expect(find.text(l10n.vaultSyncReadOnlyBadge), findsOneWidget);
    });

    testWidgets('refuses to compare a folder with itself', (tester) async {
      await pump(
        tester,
        VaultSyncState(left: _side(vault1), right: _side(vault1)),
      );

      expect(find.text(l10n.vaultSyncOverlapWarning), findsOneWidget);
      expect(
        buttonLabelled<FilledButton>(
          tester,
          l10n.vaultSyncCompareButton,
        ).onPressed,
        isNull,
      );
    });

    testWidgets('swaps the two storages', (tester) async {
      final container = await pump(
        tester,
        VaultSyncState(left: _side(vault1), right: _side(vault2)),
      );

      await tester.tap(find.byTooltip(l10n.vaultSyncSwapTooltip));
      await tester.pumpAndSettle();

      expect(syncState(container).left?.container.volId, 2);
      expect(syncState(container).right?.container.volId, 1);
    });
  });

  testWidgets('while comparing: shows progress, offers Cancel, locks swap', (
    tester,
  ) async {
    await pump(
      tester,
      VaultSyncState(
        left: _side(vault1),
        right: _side(vault2),
        isComparing: true,
        progress: const VaultSyncScanProgress(
          stage: VaultSyncScanStage.comparing,
          dirsScanned: 3,
          entriesCompared: 7,
        ),
      ),
      settle: false,
    );

    expect(find.text(l10n.vaultSyncComparingLabel), findsOneWidget);
    expect(find.text(l10n.vaultSyncCompareStatsLabel(3, 7)), findsOneWidget);
    expect(find.text(l10n.cancel), findsOneWidget);
    expect(find.text(l10n.vaultSyncCompareButton), findsNothing);
    final swap = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.swap_horiz_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(swap.onPressed, isNull);
  });

  testWidgets('when a folder could not be read: explains and offers a retry', (
    tester,
  ) async {
    await pump(
      tester,
      VaultSyncState(
        left: _side(vault1),
        right: _side(vault2),
        progress: const VaultSyncScanProgress(stage: VaultSyncScanStage.failed),
      ),
    );

    expect(find.text(l10n.vaultSyncScanFailedTitle), findsOneWidget);
    expect(find.text(l10n.vaultSyncScanFailedMessage), findsOneWidget);
    expect(find.text(l10n.vaultSyncRecompareButton), findsOneWidget);
    expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
  });

  testWidgets('when nothing differs: says so and offers to browse', (
    tester,
  ) async {
    await pump(
      tester,
      VaultSyncState(
        left: _side(vault1),
        right: _side(vault2),
        progress: const VaultSyncScanProgress(
          stage: VaultSyncScanStage.complete,
        ),
        identicalCount: 5,
      ),
    );

    expect(find.text(l10n.vaultSyncInSyncTitle), findsOneWidget);
    expect(find.text(l10n.vaultSyncInSyncMessage(5)), findsOneWidget);
    expect(find.text(l10n.vaultSyncRecompareButton), findsOneWidget);
    expect(find.text(l10n.vaultSyncBrowseAllButton), findsOneWidget);
    expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
  });

  group('differences found', () {
    testWidgets('summarizes them and lists each path', (tester) async {
      await pump(tester, results());

      expect(find.text(l10n.vaultSyncDifferencesFoundLabel(3)), findsOneWidget);
      expect(find.text(l10n.vaultSyncInSyncCountLabel(4)), findsOneWidget);
      expect(find.text('only-left.txt'), findsOneWidget);
      expect(find.text('newer.txt'), findsOneWidget);
      expect(find.text('conflict.txt'), findsOneWidget);
    });

    testWidgets('lists the same paths on a narrow screen', (tester) async {
      await pump(tester, results(), size: const Size(420, 1600));

      expect(find.text('only-left.txt'), findsOneWidget);
      expect(find.text('newer.txt'), findsOneWidget);
      expect(find.text('conflict.txt'), findsOneWidget);
      expect(find.text(l10n.vaultSyncChangesQueuedLabel(2)), findsOneWidget);
    });

    testWidgets('queues what a two-way sync would copy, not conflicts', (
      tester,
    ) async {
      await pump(tester, results());

      // only-left.txt and newer.txt are copied; conflict.txt needs review.
      expect(find.text(l10n.vaultSyncChangesQueuedLabel(2)), findsOneWidget);
      expect(find.text(l10n.vaultSyncSyncNowButton), findsOneWidget);
    });

    testWidgets('queues deletions separately when mirroring', (tester) async {
      await pump(
        tester,
        results(
          entries: const [_onlyRight],
          direction: SyncDirection.mirrorToRight,
        ),
      );

      expect(find.text(l10n.vaultSyncChangesQueuedLabel(1)), findsOneWidget);
      expect(find.text(l10n.vaultSyncDeletionsQueuedLabel(1)), findsOneWidget);
    });

    testWidgets('hides Sync Now when only conflicts are left', (tester) async {
      await pump(tester, results(entries: const [_conflicted]));

      expect(find.text('conflict.txt'), findsOneWidget);
      expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
    });

    testWidgets('does not queue copies into a read-only destination', (
      tester,
    ) async {
      await pump(
        tester,
        results(right: readOnlyVault, entries: const [_onlyLeft]),
      );

      expect(find.text('only-left.txt'), findsOneWidget);
      expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
    });

    testWidgets('shows Syncing... and no Sync Now while a sync runs', (
      tester,
    ) async {
      await pump(tester, results(isSyncing: true), settle: false);

      expect(find.text(l10n.vaultSyncSyncingButton), findsOneWidget);
      expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
      expect(
        buttonLabelled<FilledButton>(
          tester,
          l10n.vaultSyncSyncingButton,
        ).onPressed,
        isNull,
      );
    });

    testWidgets('warns when the results may be out of date', (tester) async {
      await pump(tester, results(resultsStale: true));
      expect(find.text(l10n.vaultSyncResultsStaleMessage), findsOneWidget);
    });

    testWidgets('does not warn when the results are fresh', (tester) async {
      await pump(tester, results());
      expect(find.text(l10n.vaultSyncResultsStaleMessage), findsNothing);
    });
  });

  group('filtering', () {
    testWidgets('Needs review leaves only the conflicts', (tester) async {
      final container = await pump(tester, results());

      await tester.tap(find.widgetWithText(ChoiceChip, l10n.vaultSyncFilterConflicts));
      await tester.pumpAndSettle();

      expect(syncState(container).filter, VaultSyncFilter.conflicts);
      expect(find.text('conflict.txt'), findsOneWidget);
      expect(find.text('only-left.txt'), findsNothing);
      expect(find.text('newer.txt'), findsNothing);
    });

    testWidgets('a filter with no matches says so', (tester) async {
      await pump(tester, results());

      // A two-way sync deletes nothing, so there are no deletions to show.
      await tester.tap(find.widgetWithText(ChoiceChip, l10n.vaultSyncFilterDeletions));
      await tester.pumpAndSettle();

      expect(find.text(l10n.noResultsTitle), findsOneWidget);
      expect(find.text(l10n.vaultSyncFilterNoMatchesMessage), findsOneWidget);
      expect(find.text('only-left.txt'), findsNothing);
    });

    testWidgets('All brings every difference back', (tester) async {
      await pump(tester, results());

      await tester.tap(find.widgetWithText(ChoiceChip, l10n.vaultSyncFilterConflicts));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, l10n.vaultSyncFilterAll));
      await tester.pumpAndSettle();

      expect(find.text('only-left.txt'), findsOneWidget);
      expect(find.text('newer.txt'), findsOneWidget);
      expect(find.text('conflict.txt'), findsOneWidget);
    });
  });

  group('selecting entries', () {
    testWidgets('long press selects, swaps the sync bar for the edit bar', (
      tester,
    ) async {
      final container = await pump(tester, results());
      expect(find.text(l10n.vaultSyncSyncNowButton), findsOneWidget);

      await tester.longPress(find.text('only-left.txt'));
      await tester.pumpAndSettle();

      expect(syncState(container).selectedIds, {'only-left.txt'});
      expect(find.text(l10n.vaultSyncSyncNowButton), findsNothing);
      expect(find.text(l10n.delete), findsOneWidget);
    });

    testWidgets('tapping a selected entry again unselects it', (tester) async {
      final container = await pump(tester, results());

      await tester.longPress(find.text('only-left.txt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('only-left.txt'));
      await tester.pumpAndSettle();

      expect(syncState(container).selectedIds, isEmpty);
      expect(find.text(l10n.vaultSyncSyncNowButton), findsOneWidget);
    });

    testWidgets('Skip takes the selected entries out of the queue', (
      tester,
    ) async {
      final container = await pump(tester, results());
      expect(find.text(l10n.vaultSyncChangesQueuedLabel(2)), findsOneWidget);

      await tester.longPress(find.text('only-left.txt'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .ancestor(
              of: find.text(l10n.skipButton),
              matching: find.byWidgetPredicate((w) => w is TextButton),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(syncState(container).overrides['only-left.txt'], EntryAction.skip);
      expect(syncState(container).selectedIds, isEmpty);
      expect(find.text(l10n.vaultSyncChangesQueuedLabel(1)), findsOneWidget);
    });
  });
}
