import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/utils/last_pointer.dart';
import 'package:vaultexplorer/app/app_bootstrap.dart';
import 'package:vaultexplorer/app/desktop_app_host.dart';
import 'package:vaultexplorer/app/vault_explorer_app.dart';
import 'package:vaultexplorer/core/api/vault_engine_channel.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_engine_binding.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_hash_api.dart';
import 'package:vaultexplorer/core/providers/app_data_erase_guard.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/desktop_semantics_gate.dart';
import 'package:vaultexplorer/core/windowing/desktop_windowing.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_screen.dart';
import 'package:vaultexplorer/features/authenticator/widgets/item_totp_card.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_detail_screen.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/dashboard/widgets/lock_all_vaults.dart';
import 'package:vaultexplorer/features/sync/services/scheduled_sync_background.dart';
import 'package:vaultexplorer/features/tools/widgets/tool_view_builder.dart';

final _scheduledSyncControl = MethodChannel(
  'com.aeidolon.vaultexplorer/scheduled_sync',
);
final _scheduledSyncBackgroundRunner = ScheduledSyncBackgroundRunner(
  io: VaultFileIoApi(kVaultEngineChannel),
  hash: VaultHashApi(kVaultEngineChannel),
  platform: kVaultEngineChannel,
);

@pragma('vm:entry-point')
void scheduledSyncBackgroundEntrypoint() {
  WidgetsFlutterBinding.ensureInitialized();
  _scheduledSyncControl.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'runScheduledSync':
        final raw = call.arguments;
        if (raw is! Map) return const {'success': false};
        return _scheduledSyncBackgroundRunner.run(
          Map<Object?, Object?>.from(raw),
        );
      case 'runAutoSyncOnUnlock':
        final raw = call.arguments;
        if (raw is! Map) return const {'success': false};
        return _scheduledSyncBackgroundRunner.runAutoSyncOnUnlock(
          Map<Object?, Object?>.from(raw),
        );
      case 'cancelScheduledSync':
        _scheduledSyncBackgroundRunner.cancel();
        return const {'success': true};
      default:
        throw MissingPluginException(
          'Unknown scheduled sync method: ${call.method}',
        );
    }
  });
  unawaited(_scheduledSyncControl.invokeMethod<void>('ready'));
}

void main() async {
  if (isDesktopEngineTarget) {
    // Linux/Windows: answer the engine channel in-process via dart:ffi (no Kotlin there).
    DesktopEngineBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  // Lets context menus open where the click or long-press happened.
  LastPointer.ensureInstalled();

  // Not awaited: the platform message is queued ahead of runApp either way,
  // and waiting for its reply only delayed the first frame.
  if (!isDesktopEngineTarget) {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }

  final appContainer = ProviderContainer(
    overrides: [
      appDataErasePreparationProvider.overrideWithValue((context, ref) async {
        await lockAllVaults(
          context,
          ref,
          ref.read(vaultDashboardControllerProvider).mounted,
        );
        return ref.read(vaultDashboardControllerProvider).mounted.isEmpty;
      }),
    ],
  );
  final vaultEngineEvents = appContainer.read(vaultEngineEventsProvider);
  final sessionLockController = appContainer.read(
    sessionLockControllerProvider,
  );
  vaultEngineEvents.addScreenOffListener(sessionLockController.handleScreenOff);

  configurePlatformIntegrations(appContainer);
  authenticatorToolViewBuilder = (_) => const AuthenticatorScreen();
  itemTotpCardBuilder = ({
    required container,
    required filePath,
    required item,
    required showNumbers,
    required onItemChanged,
  }) => ItemTotpCard(
    key: ValueKey('totp:$filePath'),
    container: container,
    filePath: filePath,
    item: item,
    showNumbers: showNumbers,
    onItemChanged: onItemChanged,
  );

  // Linux/Windows: every window of the app, the main one included, is a native
  // window that stands on its own (see DesktopAppHost), so the root is started
  // with runWidget and nothing is drawn in the runner's own window. Android,
  // `VE_MULTI_WINDOW=0`, and a platform that refuses native windows keep the
  // single-window app, exactly as before.
  final useWindowHost =
      DesktopWindowing.isSupportedPlatform && DesktopWindowing.ensureReady();
  final app = UncontrolledProviderScope(
    container: appContainer,
    child: useWindowHost
        ? const DesktopAppHost()
        : const DesktopSemanticsGate(child: VaultExplorerApp()),
  );
  if (useWindowHost) {
    runWidget(app);
  } else {
    runApp(app);
  }

  unawaited(runDeferredStartupWork(appContainer));
}
