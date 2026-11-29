import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/core/utils/local_storage_name.dart';
import 'package:vaultexplorer/data/models/external_storage_location.dart';
import 'package:vaultexplorer/data/models/home_section.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_marks.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/browser/services/vault_marks_store.dart';
import 'package:vaultexplorer/features/dashboard/widgets/home_content_view.dart';

class _FakeAppSettingsService extends AppSettingsService {
  _FakeAppSettingsService([AppSettings? initial])
    : _settings = initial ?? AppSettings();

  AppSettings _settings;

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<AppSettings> updateSettings(
    AppSettings Function(AppSettings current) updater,
  ) async {
    _settings = updater(_settings);
    return _settings;
  }

  @override
  Future<void> saveMasterPassword(
    AppSettings settings,
    String hash,
    String salt, {
    bool makeActive = true,
  }) async {}

  @override
  Future<void> clearMasterPassword(AppSettings settings) async {}
}

class _FakeStorageLocations extends ExternalStorageLocationsNotifier {
  _FakeStorageLocations(this._locations);

  final List<ExternalStorageLocation> _locations;

  @override
  List<ExternalStorageLocation> build() => _locations;
}

class _FakeVaultMarksStore implements VaultMarksStore {
  _FakeVaultMarksStore(this._byVolId);

  final Map<int, VaultMarks> _byVolId;

  @override
  Future<VaultMarks> load(MountedContainer container) async =>
      _byVolId[container.volId] ?? VaultMarks.empty;

  @override
  Future<bool> save(MountedContainer container, VaultMarks marks) async {
    _byVolId[container.volId] = marks;
    return true;
  }
}

const _sdCard = ExternalStorageLocation(
  id: 'sysvol_1234-5678',
  path: '/storage/1234-5678',
  displayName: 'SD card',
  volId: -1000,
);

final _vault = MountedContainer(
  volId: 1,
  uri: 'file:///vault.hc',
  displayName: 'Personal Vault',
  rootFiles: const [],
  mountedAt: DateTime(2026),
  totalSpace: 0,
  freeSpace: 0,
  containerFormat: 'veracrypt',
);

const _photosBookmark = VaultBookmark('Photos/Summer', isDir: true);

void main() {
  const vaultsKey = ValueKey('test-vaults-block');

  Future<void> pumpHome(
    WidgetTester tester, {
    AppSettings? settings,
    ValueChanged<FileCategory>? onOpenCategory,
    ValueChanged<ExternalStorageLocation>? onOpenStorageLocation,
    VoidCallback? onOpenLocalStorage,
    HomeBookmarkOpenCallback? onOpenBookmark,
    List<MountedContainer> bookmarkContainers = const [],
    Map<int, VaultMarks> marksByVolId = const {},
    bool hasVaults = true,
    bool searching = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsServiceProvider.overrideWithValue(
            _FakeAppSettingsService(settings),
          ),
          externalStorageLocationsProvider.overrideWith(
            () => _FakeStorageLocations(const [_sdCard]),
          ),
          vaultMarksStoreProvider.overrideWithValue(
            _FakeVaultMarksStore(marksByVolId),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: HomeContentView(
              vaults: const SizedBox(key: vaultsKey, height: 40),
              hasVaults: hasVaults,
              searching: searching,
              bookmarkContainers: bookmarkContainers,
              onOpenBookmark: onOpenBookmark,
              onOpenLocalStorage: onOpenLocalStorage ?? () {},
              onOpenStorageLocation: onOpenStorageLocation ?? (_) {},
              onOpenCategory: onOpenCategory,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'lists vaults, local storage, added storage, bookmarks and categories without inline add tiles',
    (tester) async {
      await pumpHome(
        tester,
        onOpenCategory: (_) {},
        bookmarkContainers: [_vault],
        marksByVolId: {
          _vault.volId: VaultMarks(bookmarks: const [_photosBookmark]),
        },
      );
      final l10n = tester.element(find.byType(HomeContentView)).l10n;

      expect(find.byKey(vaultsKey), findsOneWidget);
      expect(find.text(l10n.vaultsSectionTitle.toUpperCase()), findsOneWidget);
      expect(
        find.text(l10n.storageLocationsTitle.toUpperCase()),
        findsOneWidget,
      );
      expect(
        find.text(localStorageDisplayName(l10n.localStorageCardTitle)),
        findsOneWidget,
      );
      expect(find.text('SD card'), findsOneWidget);
      expect(
        find.text(l10n.drawerBookmarksSectionTitle.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text('Personal Vault'), findsOneWidget);
      expect(find.text('Summer'), findsOneWidget);
      expect(
        find.text(l10n.categoriesSectionTitle.toUpperCase()),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('home_category_${FileCategory.images.storageKey}')),
        findsOneWidget,
      );

      // Inline "Add a vault" and "Add storage location" tiles are removed.
      expect(find.text(l10n.addAVaultTitle), findsNothing);
      expect(find.text(l10n.addStorageLocationTitle), findsNothing);
    },
  );

  testWidgets('tapping tiles calls the matching action', (tester) async {
    FileCategory? openedCategory;
    ExternalStorageLocation? openedLocation;
    var localStorageOpened = false;
    MountedContainer? bookmarkContainer;
    VaultBookmark? openedBookmark;
    bool? bookmarkNewTab;

    await pumpHome(
      tester,
      onOpenCategory: (category) => openedCategory = category,
      onOpenStorageLocation: (loc) => openedLocation = loc,
      onOpenLocalStorage: () => localStorageOpened = true,
      bookmarkContainers: [_vault],
      marksByVolId: {
        _vault.volId: VaultMarks(bookmarks: const [_photosBookmark]),
      },
      onOpenBookmark: (container, bookmark, {required bool inNewTab}) {
        bookmarkContainer = container;
        openedBookmark = bookmark;
        bookmarkNewTab = inNewTab;
      },
    );
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    await tester.tap(
      find.text(localStorageDisplayName(l10n.localStorageCardTitle)),
    );
    await tester.tap(find.text('SD card'));
    await tester.tap(find.text('Summer'));
    await tester.tap(
      find.byKey(ValueKey('home_category_${FileCategory.videos.storageKey}')),
    );

    expect(localStorageOpened, isTrue);
    expect(openedLocation, _sdCard);
    expect(bookmarkContainer, _vault);
    expect(openedBookmark, _photosBookmark);
    expect(bookmarkNewTab, isFalse);
    expect(openedCategory, FileCategory.videos);
  });

  testWidgets('hides sections selected by the user', (tester) async {
    await pumpHome(
      tester,
      settings: AppSettings(
        hiddenHomeSections: [
          HomeSection.vaults.storageKey,
          HomeSection.storage.storageKey,
        ],
      ),
      onOpenCategory: (_) {},
      bookmarkContainers: [_vault],
      marksByVolId: {
        _vault.volId: VaultMarks(bookmarks: const [_photosBookmark]),
      },
    );
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    expect(find.byKey(vaultsKey), findsNothing);
    expect(find.text(l10n.vaultsSectionTitle.toUpperCase()), findsNothing);
    expect(find.text(l10n.storageLocationsTitle.toUpperCase()), findsNothing);
    expect(
      find.text(l10n.drawerBookmarksSectionTitle.toUpperCase()),
      findsOneWidget,
    );
    expect(
      find.text(l10n.categoriesSectionTitle.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('orders sections according to homeSectionOrder', (tester) async {
    await pumpHome(
      tester,
      settings: AppSettings(
        homeSectionOrder: [
          HomeSection.categories.storageKey,
          HomeSection.bookmarks.storageKey,
          HomeSection.storage.storageKey,
          HomeSection.vaults.storageKey,
        ],
      ),
      onOpenCategory: (_) {},
      bookmarkContainers: [_vault],
      marksByVolId: {
        _vault.volId: VaultMarks(bookmarks: const [_photosBookmark]),
      },
    );
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    final categoriesY = tester
        .getTopLeft(find.text(l10n.categoriesSectionTitle.toUpperCase()))
        .dy;
    final bookmarksY = tester
        .getTopLeft(find.text(l10n.drawerBookmarksSectionTitle.toUpperCase()))
        .dy;
    final storageY = tester
        .getTopLeft(find.text(l10n.storageLocationsTitle.toUpperCase()))
        .dy;
    final vaultsY = tester
        .getTopLeft(find.text(l10n.vaultsSectionTitle.toUpperCase()))
        .dy;

    expect(categoriesY, lessThan(bookmarksY));
    expect(bookmarksY, lessThan(storageY));
    expect(storageY, lessThan(vaultsY));
  });

  testWidgets('shows customize prompt when all sections are hidden', (
    tester,
  ) async {
    await pumpHome(
      tester,
      settings: AppSettings(
        hiddenHomeSections: [for (final s in HomeSection.values) s.storageKey],
      ),
      onOpenCategory: (_) {},
    );
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    expect(find.text(l10n.homeAllSectionsHiddenTitle), findsOneWidget);
    expect(find.text(l10n.homeArrangeTitle), findsOneWidget);
  });

  testWidgets('leaves the categories out where they cannot be opened', (
    tester,
  ) async {
    await pumpHome(tester);
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    expect(find.byKey(vaultsKey), findsOneWidget);
    expect(find.text(l10n.categoriesSectionTitle.toUpperCase()), findsNothing);
  });

  testWidgets('shows only the vault list while searching', (tester) async {
    await pumpHome(tester, onOpenCategory: (_) {}, searching: true);
    final l10n = tester.element(find.byType(HomeContentView)).l10n;

    expect(find.byKey(vaultsKey), findsOneWidget);
    expect(find.text(l10n.storageLocationsTitle.toUpperCase()), findsNothing);
    expect(find.text('SD card'), findsNothing);
    expect(find.text(l10n.categoriesSectionTitle.toUpperCase()), findsNothing);
  });
}