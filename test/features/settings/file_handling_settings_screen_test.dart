import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/data/models/delete_after_import_mode.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/file_manager_toolbar_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/features/settings/widgets/global_thumbnail_defaults_tiles.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

import '../../helpers/settings_screen_harness.dart';

/// Keeps the thumbnail-defaults tiles on this screen off encrypted storage.
class _InMemoryToolbarService extends FileManagerToolbarService {
  FileManagerToolbarConfig _config = FileManagerToolbarConfig.defaults();

  @override
  Future<FileManagerToolbarConfig> load() async => _config;

  @override
  Future<void> save(FileManagerToolbarConfig config) async {
    _config = config;
  }
}

/// Characterization tests for [FileHandlingSettingsScreen]: its switches and
/// picker write the right [AppSettings] field, and the saved file associations
/// are listed with the right label and can be removed one by one.
void main() {
  final l10n = AppLocalizationsEn();

  // The desktop mount card writes these process-wide fields as well as the
  // settings, so put them back after each test.
  late String? mountDriveLetter;
  late String? mountFolder;

  setUp(() {
    mountDriveLetter = DesktopMountPreferences.driveLetter;
    mountFolder = DesktopMountPreferences.folder;
  });

  tearDown(() {
    DesktopMountPreferences.driveLetter = mountDriveLetter;
    DesktopMountPreferences.folder = mountFolder;
  });

  AppSettings settingsOf(ProviderContainer container) =>
      container.read(appSettingsControllerProvider).settings;

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    AppSettings? settings,
  }) async {
    final container = ProviderContainer(
      overrides: [
        appSettingsControllerProvider.overrideWith(
          () => FakeAppSettingsController(
            AppSettingsViewState(
              settings: settings ?? AppSettings(),
              loading: false,
            ),
          ),
        ),
        fileManagerToolbarServiceProvider.overrideWithValue(
          _InMemoryToolbarService(),
        ),
        vaultThumbnailOverrideCountProvider.overrideWith((ref) async => 0),
      ],
    );
    addTearDown(container.dispose);
    await pumpSettingsScreenIn(
      tester,
      const FileHandlingSettingsScreen(),
      container,
    );
    return container;
  }

  testWidgets('shows the file handling rows and the empty associations note', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(l10n.autoOpenOnUnlockTitle), findsOneWidget);
    expect(find.text(l10n.localTransferRecordsTitle), findsOneWidget);
    expect(find.text(l10n.deleteAfterImportLabel), findsOneWidget);
    expect(find.text(l10n.enableJsHtmlTitle), findsOneWidget);
    expect(find.text(l10n.fileAssociationsHeader), findsOneWidget);
    expect(find.text(l10n.noFileAssociationsYet), findsOneWidget);
    expect(find.text(l10n.defaultActionsHeader), findsNothing);
  });

  group('switches', () {
    void switchRow({
      required String name,
      required String title,
      required bool Function(AppSettings) read,
      required bool startsOn,
    }) {
      testWidgets('$name flips the setting', (tester) async {
        final container = await pump(tester);
        expect(read(settingsOf(container)), startsOn);

        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(read(settingsOf(container)), !startsOn);

        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(read(settingsOf(container)), startsOn);
      });
    }

    switchRow(
      name: 'Auto-Open on Unlock',
      title: l10n.autoOpenOnUnlockTitle,
      read: (s) => s.autoOpenOnUnlock,
      startsOn: false,
    );
    switchRow(
      name: 'Resume local copies after restart',
      title: l10n.localTransferRecordsTitle,
      read: (s) => s.persistLocalTransferRecords,
      startsOn: true,
    );
    switchRow(
      name: 'Enable JavaScript in HTML Viewer',
      title: l10n.enableJsHtmlTitle,
      read: (s) => s.htmlEnableJavaScript,
      startsOn: false,
    );
    // Only shown on desktop, which the harness pins.
    switchRow(
      name: 'Expose vaults when unlocked',
      title: l10n.desktopDefaultExposeTitle,
      read: (s) => s.defaultDocumentProvider,
      startsOn: false,
    );
  });

  testWidgets('Delete files after import writes the chosen mode', (
    tester,
  ) async {
    final container = await pump(tester);
    expect(
      settingsOf(container).deleteAfterImportMode,
      DeleteAfterImportMode.ask,
    );

    await chooseFromPicker(
      tester,
      rowLabel: l10n.deleteAfterImportLabel,
      itemType: PopupMenuItem<DeleteAfterImportMode>,
      optionLabel: DeleteAfterImportMode.keep.getLocalizedLabel(l10n),
    );
    expect(
      settingsOf(container).deleteAfterImportMode,
      DeleteAfterImportMode.keep,
    );

    await chooseFromPicker(
      tester,
      rowLabel: l10n.deleteAfterImportLabel,
      itemType: PopupMenuItem<DeleteAfterImportMode>,
      optionLabel: DeleteAfterImportMode.delete.getLocalizedLabel(l10n),
    );
    expect(
      settingsOf(container).deleteAfterImportMode,
      DeleteAfterImportMode.delete,
    );
  });

  group('file associations', () {
    // Saved extension -> stored action, and the label the screen shows for it.
    final associations = <String, (String, String)>{
      'txt': ('editor', l10n.fileAssocInAppTextEditor),
      'mp4': ('media', l10n.fileAssocInAppMediaViewer),
      'pdf': ('document', l10n.fileAssocDocumentViewer),
      'apk': ('installer', l10n.apkOpenPackageInstaller),
      'zip': ('archive', l10n.apkOpenAsZip),
      'jpg': (
        'package:com.example.viewer',
        l10n.fileAssocAppPrefix('com.example.viewer'),
      ),
      'xyz': ('something-else', l10n.fileAssocExternalApp),
    };

    AppSettings withAll() => AppSettings(
      extensionPreferences: {
        for (final e in associations.entries) e.key: e.value.$1,
      },
    );

    testWidgets('lists each extension with the label for its action', (
      tester,
    ) async {
      await pump(tester, settings: withAll());

      expect(find.text(l10n.defaultActionsHeader), findsOneWidget);
      expect(find.text(l10n.noFileAssociationsYet), findsNothing);
      for (final e in associations.entries) {
        final row = find.widgetWithText(ListTile, '.${e.key.toUpperCase()}');
        expect(row, findsOneWidget, reason: '.${e.key} row');
        expect(
          find.descendant(of: row, matching: find.text(e.value.$2)),
          findsOneWidget,
          reason: '.${e.key} label',
        );
      }
    });

    testWidgets('removing one leaves the others saved', (tester) async {
      final container = await pump(tester, settings: withAll());

      final row = find.widgetWithText(ListTile, '.MP4');
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byIcon(Icons.delete_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, '.MP4'), findsNothing);
      expect(find.widgetWithText(ListTile, '.TXT'), findsOneWidget);
      expect(
        settingsOf(container).extensionPreferences.keys,
        unorderedEquals(associations.keys.where((k) => k != 'mp4')),
      );
    });

    testWidgets('removing the last one shows the empty note again', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(extensionPreferences: {'txt': 'editor'}),
      );
      expect(find.text(l10n.noFileAssociationsYet), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(ListTile, '.TXT'),
          matching: find.byIcon(Icons.delete_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();

      expect(settingsOf(container).extensionPreferences, isEmpty);
      expect(find.text(l10n.noFileAssociationsYet), findsOneWidget);
      expect(find.text(l10n.defaultActionsHeader), findsNothing);
    });
  });
}
