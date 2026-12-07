import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/dashboard/widgets/container_config_sheet.dart';
import 'package:vaultexplorer/features/unlock/unlock_sheet.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

class _StubRepo extends ContainerRepository {
  _StubRepo(this.record) : super.withCryptoApi(_StubCryptoApi());
  final ContainerRecord record;
  ContainerRecord? saved;

  @override
  Future<Map<String, ContainerRecord>> loadAll() async => {record.uri: record};

  @override
  Future<void> save(ContainerRecord r) async {
    saved = r;
  }
}

class _StubCryptoApi implements VaultCryptoApi {
  @override
  Future<DateTime?> getDerivedKeyExpiry(String filePath) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemorySecureStorage extends AppSecureStorage {
  @override
  Future<String?> read({required String key}) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'hasAllFilesAccess':
            case 'documentExists':
              return true;
            case 'getOsMountStatus':
              return <String, Object?>{'supported': true, 'mountPoint': 'M:'};
            case 'probeContainerFormat':
              return 'veracrypt';
            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    PlatformFeatures.debugIsDesktopOverride = null;
    PlatformFeatures.debugIsWindowsOverride = null;
    DesktopMountPreferences.apply();
  });

  Widget wrapApp({
    required _StubRepo repo,
    required Widget child,
  }) {
    final container = ProviderContainer(
      overrides: [
        containerRepositoryProvider.overrideWithValue(repo),
        appSecureStorageProvider.overrideWithValue(_MemorySecureStorage()),
      ],
    );
    addTearDown(container.dispose);
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: child,
      ),
    );
  }

  testWidgets('UnlockSheet shows OS mount controls on desktop and hides them on Android', (
    tester,
  ) async {
    const record = ContainerRecord(
      uri: 'file:///vault.hc',
      label: 'Test Vault',
      documentProvider: true,
      mountLocationMode: DesktopMountMode.driveLetter,
      mountDriveLetter: 'M',
    );
    final repo = _StubRepo(record);

    PlatformFeatures.debugIsDesktopOverride = true;
    PlatformFeatures.debugIsWindowsOverride = true;

    await tester.pumpWidget(
      wrapApp(
        repo: repo,
        child: UnlockSheet(
          initialUri: record.uri,
          initialName: record.label,
          documentProvider: record.documentProvider,
          mountTarget: record.desktopMountTarget,
          onMounted: (_, {record}) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expose as drive or folder'), findsOneWidget);
    expect(find.text('Mount location'), findsOneWidget);
    expect(find.text('M:'), findsOneWidget);

    PlatformFeatures.debugIsDesktopOverride = false;
    await tester.pumpWidget(
      wrapApp(
        repo: repo,
        child: UnlockSheet(
          initialUri: record.uri,
          initialName: record.label,
          documentProvider: record.documentProvider,
          mountTarget: record.desktopMountTarget,
          onMounted: (_, {record}) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expose as drive or folder'), findsNothing);
    expect(find.text('Mount location'), findsNothing);
  });

  testWidgets('ContainerConfigScreen swaps Android File Provider for desktop OS mount controls', (
    tester,
  ) async {
    const record = ContainerRecord(
      uri: 'file:///vault.hc',
      label: 'Config Vault',
      documentProvider: true,
      mountLocationMode: DesktopMountMode.driveLetter,
      mountDriveLetter: 'M',
    );
    final repo = _StubRepo(record);

    PlatformFeatures.debugIsDesktopOverride = true;
    PlatformFeatures.debugIsWindowsOverride = true;

    await tester.pumpWidget(
      wrapApp(
        repo: repo,
        child: ContainerConfigScreen(
          uri: record.uri,
          currentLabel: record.label,
          existingRecord: record,
          onSaved: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expose as drive or folder'), findsOneWidget);
    expect(find.text('Android File Provider'), findsNothing);
    expect(find.text('Mounted at'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);

    PlatformFeatures.debugIsDesktopOverride = false;
    await tester.pumpWidget(
      wrapApp(
        repo: repo,
        child: ContainerConfigScreen(
          uri: record.uri,
          currentLabel: record.label,
          existingRecord: record,
          onSaved: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Android File Provider'), findsOneWidget);
    expect(find.text('Expose as drive or folder'), findsNothing);
  });
}
