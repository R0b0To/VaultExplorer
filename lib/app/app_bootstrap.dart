import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/app/perf_trace_setup.dart';
import 'package:vaultexplorer/app/vault_explorer_app.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/secure_screen_policy.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/services/device_capability_service.dart';
import 'package:vaultexplorer/core/services/disguise_mode_api.dart';
import 'package:vaultexplorer/core/services/desktop_session_lock.dart';
import 'package:vaultexplorer/core/services/memory_pressure_observer.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/services/resume_paint_signal.dart';
import 'package:vaultexplorer/core/services/thumbnail_retry_signal.dart';
import 'package:vaultexplorer/core/theme/music_player_look_preferences.dart';
import 'package:vaultexplorer/core/theme/predictive_back_preference.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/derived_key_expiry_service.dart';
import 'package:vaultexplorer/core/utils/crypto_scratch.dart';
import 'package:vaultexplorer/core/utils/frame_jank_monitor.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_transfer_service.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';

void configurePlatformIntegrations(ProviderContainer container) {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Reports dropped frames into the PerfTrace log (a no-op unless tracing is on).
  FrameJankMonitor.start();
  registerPerfTraceDiagnostics();
  MemoryPressureObserver.register();
  ThumbnailRetrySignal.register();
  final fileIoApi = container.read(vaultFileIoApiProvider);
  ResumePaintSignal.register(fileIoApi);
  PlaybackThrottleController.configure(fileIoApi);
  ArchiveService.configure(fileIoApi, container.read(vaultArchiveApiProvider));
  ThumbnailCacheService.configure(
    fileIoApi: fileIoApi,
    cryptoApi: container.read(vaultCryptoApiProvider),
  );
  // A panic wipe clears secure storage natively, behind AppSettingsService's
  // back; without this its in-memory settings-blob cache would keep serving
  // the pre-wipe settings for the rest of the process.
  container
      .read(vaultEngineEventsProvider)
      .addPanicCredentialsPurgedListener(AppSettingsService.invalidateCache);
  // Desktop: the OS says when the user's session locks or the machine sleeps; that is this platform's "screen off".
  if (PlatformFeatures.hasDesktopSessionLock) {
    final events = container.read(vaultEngineEventsProvider);
    DesktopSessionLockSource(onLock: events.notifyScreenOff).start();
  }
  PlatformDispatcher.instance.onError = (error, stack) {
    final errStr = error.toString();
    if (errStr.contains('Cannot add event after closing')) {
      return true;
    }
    return false;
  };
}

Future<void> runDeferredStartupWork(ProviderContainer container) async {
  unawaited(_purgeExpiredDerivedKeys(container));
  unawaited(CryptoScratch.sweepStale());
  unawaited(
    DeviceCapabilityService.init(container.read(vaultLifecycleApiProvider)),
  );
  unawaited(ThumbnailCacheService.enforceDiskBudget());
  try {
    final settings = await container
        .read(appSettingsServiceProvider)
        .loadSettings();
    // Apply the user's "Memory usage" choice; DeviceCapabilityService.init (started
    // above) applies the detected tier, and an explicit profile overrides it.
    DeviceCapabilityService.setProfile(settings.memoryProfile);
    await container
        .read(vaultLifecycleApiProvider)
        .setNotificationLocale(settings.languageCode);
    final disguiseMode = await disguiseModeApi.getMode();
    final secureScreenPolicy = container.read(secureScreenPolicyProvider);

    appThemeModeNotifier.value = settings.themeMode;
    appUseDynamicColorNotifier.value = settings.useDynamicColor;
    appPredictiveBackNotifier.value = settings.predictiveBackAnimations;
    appToastModeNotifier.value = settings.toastMode;
    appWaveformTimelineNotifier.value = settings.useWaveformTimeline;
    appAmbientBackgroundNotifier.value = settings.useAmbientBackground;
    appShortcutsNotifier.value = settings.keyboardShortcuts;
    SessionOnlyMode.enabled = settings.sessionOnlyVaults;
    DesktopMountPreferences.apply(
      driveLetter: settings.mountDriveLetter,
      folder: settings.mountFolder,
    );
    if (settings.languageCode != null) {
      appLocaleNotifier.value = Locale(settings.languageCode!);
    }

    if (disguiseMode == DisguiseMode.decoy) {
      await secureScreenPolicy.disableForDecoy();
    } else {
      await secureScreenPolicy.apply(preference: settings.blockScreenshots);
    }
  } catch (_) {
    // Best-effort deferred startup work: a failure loading settings/disguise
    // mode or applying the screen-security policy shouldn't block app
    // launch. The field initializers' defaults stay in effect either way.
  }
  try {
    appVersion = await container.read(vaultFileIoApiProvider).getAppVersion();
  } catch (e) {
    appVersion = 'unknown';
  }
  await _cleanupOrphanedTempFiles();
  if (Platform.isWindows || Platform.isLinux) {
    unawaited(DesktopTransferService.instance.purgeStaleAtStartup());
  }
}

/// Removes cached derived keys whose per-vault lifetime has run out. The
/// dashboard may already have loaded its records by the time this finishes,
/// so it reloads when a vault's caching flag was switched off.
Future<void> _purgeExpiredDerivedKeys(ProviderContainer container) async {
  try {
    final changed = await DerivedKeyExpiryService(
      cryptoApi: container.read(vaultCryptoApiProvider),
      repository: container.read(containerRepositoryProvider),
    ).purgeExpired();
    if (changed > 0) {
      await container.read(vaultDashboardControllerProvider.notifier).loadAll();
    }
  } catch (e) {
    VeLog.w(
      'AppBootstrap',
      'Expired derived-key purge failed; will retry next launch',
      e,
    );
  }
}

Future<void> _cleanupOrphanedTempFiles() async {
  try {
    final tmpDir = await getTemporaryDirectory();
    await for (final entity in tmpDir.list()) {
      final name = entity.path.split('/').last;
      final matches =
          name.startsWith('cb_copy_') ||
          name.startsWith('cb_empty_') ||
          name.startsWith('cb_edit_') ||
          name.startsWith('xclip_') ||
          name.startsWith('tmp_') ||
          name.startsWith('vx_pdf_') ||
          name.startsWith('archive_extract_');
      if (!matches) continue;
      try {
        if (entity is Directory) {
          await entity.delete(recursive: true);
        } else {
          await entity.delete();
        }
      } catch (_) {
        // Best-effort per-entity cleanup: leave this one orphaned temp file
        // and move on to the rest rather than aborting the whole sweep.
      }
    }
  } catch (_) {
    // Best-effort cleanup overall: if listing the temp directory itself
    // fails, there's nothing more to clean up this run; try again next
    // startup.
  }
}
