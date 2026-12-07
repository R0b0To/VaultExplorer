import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/inputs/desktop_mount_controls.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

void main() {
  tearDown(() {
    PlatformFeatures.debugIsDesktopOverride = null;
    PlatformFeatures.debugIsWindowsOverride = null;
    DesktopMountPreferences.apply();
  });

  Widget wrap(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('Windows shows drive or folder copy, drive letter option, and status Open button', (
    tester,
  ) async {
    PlatformFeatures.debugIsDesktopOverride = true;
    PlatformFeatures.debugIsWindowsOverride = true;
    DesktopMountPreferences.apply(driveLetter: 'M');

    var exposed = true;
    var target = DesktopMountTarget.inherit;
    var revealed = false;

    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => DesktopMountControls(
            exposed: exposed,
            onExposedChanged: (v) => setState(() => exposed = v),
            target: target,
            onTargetChanged: (next) => setState(() => target = next),
            status: const OsMountStatus(supported: true, mountPoint: 'M:'),
            onRevealMountPoint: () => revealed = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expose as drive or folder'), findsOneWidget);
    expect(find.text('Follows Settings (M:)'), findsOneWidget);
    expect(find.text('Mounted at'), findsOneWidget);
    expect(find.text('M:'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(revealed, isTrue);

    // Open mount location picker dialog and pick Drive letter.
    await tester.tap(find.text('Mount location'));
    await tester.pumpAndSettle();

    expect(find.text('Use global default'), findsOneWidget);
    expect(find.text('Automatic'), findsOneWidget);
    expect(find.text('Drive letter'), findsOneWidget);
    expect(find.text('Folder'), findsOneWidget);

    await tester.tap(find.text('Drive letter'));
    await tester.pumpAndSettle();

    expect(target.mode, DesktopMountMode.driveLetter);
    expect(target.driveLetter, kDefaultMountDriveLetter);
    expect(find.text('$kDefaultMountDriveLetter:'), findsOneWidget);

    // Pick a different letter.
    await tester.tap(find.text('$kDefaultMountDriveLetter:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('D:'));
    await tester.pumpAndSettle();
    expect(target.driveLetter, 'D');
  });

  testWidgets('Linux hides drive letter option and picks folders cleanly', (
    tester,
  ) async {
    PlatformFeatures.debugIsDesktopOverride = true;
    PlatformFeatures.debugIsWindowsOverride = false;

    var target = DesktopMountTarget.inherit;

    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => DesktopMountControls(
            layout: DesktopMountControlsLayout.window,
            exposed: true,
            onExposedChanged: (_) {},
            target: target,
            onTargetChanged: (next) => setState(() => target = next),
            onPickFolder: (_) async => '/home/alice/Vaults',
            status: const OsMountStatus(
              supported: false,
              unsupportedReason: 'libfuse3 not found',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expose as folder'), findsOneWidget);
    expect(find.text('Follows Settings (Default app folder)'), findsOneWidget);
    expect(
      find.text('System mounting unavailable: libfuse3 not found'),
      findsOneWidget,
    );

    await tester.tap(find.text('Mount location'));
    await tester.pumpAndSettle();

    expect(find.text('Drive letter'), findsNothing);
    await tester.tap(find.text('Folder'));
    await tester.pumpAndSettle();

    expect(target.mode, DesktopMountMode.folder);
    expect(target.folder, '/home/alice/Vaults');
    expect(find.text('/home/alice/Vaults'), findsOneWidget);
  });

  testWidgets('Global settings mode hides Use global default and always keeps location visible', (
    tester,
  ) async {
    PlatformFeatures.debugIsDesktopOverride = true;
    PlatformFeatures.debugIsWindowsOverride = true;

    await tester.pumpWidget(
      wrap(
        DesktopMountControls(
          exposed: false,
          onExposedChanged: (_) {},
          target: const DesktopMountTarget(mode: DesktopMountMode.automatic),
          onTargetChanged: (_) {},
          allowInherit: false,
          alwaysShowLocationPicker: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mount location'), findsOneWidget);
    await tester.tap(find.text('Mount location'));
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Use global default')),
      findsNothing,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Automatic')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Drive letter')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Folder')),
      findsOneWidget,
    );
  });
}
