import 'dart:async';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/utils/app_navigator_key.dart';
import 'package:vaultexplorer/app/close_to_tray.dart';
import 'package:vaultexplorer/app/app_theme_cache.dart';
import 'package:vaultexplorer/data/providers/app_skin_settings_provider.dart';
import 'package:vaultexplorer/features/activity/file_operation_windows.dart';
import 'package:vaultexplorer/core/theme/skin/app_skin_preset.dart';
import 'package:vaultexplorer/features/browser/viewer/pip/picture_in_picture_layer.dart';
import 'package:vaultexplorer/features/camera/background/background_capture_layer.dart';
import 'package:vaultexplorer/features/skin_editor/skin_edit_session.dart';
import 'package:vaultexplorer/features/skin_editor/skin_editor_overlay.dart';
import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/secure_screen_policy.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/disguise_mode_api.dart';
import 'package:vaultexplorer/core/theme/music_player_look_preferences.dart';
import 'package:vaultexplorer/core/theme/predictive_back_preference.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart';
import 'package:vaultexplorer/core/utils/mouse_nav_buttons.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/decoy/decoy_archive_explorer_screen.dart';
import 'package:vaultexplorer/app/main_shell.dart';
import 'package:vaultexplorer/features/lock/lock_gate_screen.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';

String appVersion = '0.0.0';
final ValueNotifier<ThemeMode> appThemeModeNotifier = ValueNotifier(
  ThemeMode.system,
);
final ValueNotifier<bool> appUseDynamicColorNotifier = ValueNotifier(false);
final ValueNotifier<Locale?> appLocaleNotifier = ValueNotifier(null);

class VaultExplorerApp extends ConsumerStatefulWidget {
  const VaultExplorerApp({super.key, this.ownsMouseNavigation = true});

  /// Whether this app installs the mouse back/forward handler on start and
  /// removes it on dispose.
  ///
  /// False for the main window of the desktop build: the handler serves every
  /// window, so `DesktopAppHost` installs it once for the life of the app, and
  /// it must not go when the main window is closed while others stay open.
  final bool ownsMouseNavigation;

  @override
  ConsumerState<VaultExplorerApp> createState() => _VaultExplorerAppState();
}

class _VaultExplorerAppState extends ConsumerState<VaultExplorerApp> {
  final AppThemeCache _themes = AppThemeCache();

  @override
  void initState() {
    super.initState();
    // The mouse's back and forward buttons (desktop only).
    if (widget.ownsMouseNavigation) MouseNavDispatcher.instance.install();
  }

  @override
  void dispose() {
    if (widget.ownsMouseNavigation) MouseNavDispatcher.instance.uninstall();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PerfTrace.count('ui.app.build');
    // On Linux and Windows file operations get a window of their own while
    // they run. This only starts that; the provider is null elsewhere.
    ref.watch(fileOperationWindowsProvider);
    final appSkin = ref.watch(appSkinSettingsProvider);
    // While a skin is being edited the whole app is drawn from the live draft
    // (always as a custom skin), so every change shows on every page at once.
    final editSession = ref.watch(skinEditSessionProvider);
    final skinPreset = editSession == null
        ? appSkin.preset
        : AppSkinPreset.custom;
    final customSkin = editSession?.draft ?? appSkin.customAppSkin;
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: appThemeModeNotifier,
          builder: (context, themeMode, child) {
            return ValueListenableBuilder<Locale?>(
              valueListenable: appLocaleNotifier,
              builder: (context, locale, child) {
                return ValueListenableBuilder<bool>(
                  valueListenable: appUseDynamicColorNotifier,
                  builder: (context, useDynamicColor, child) {
                    final useDynamic =
                        useDynamicColor &&
                        lightDynamic != null &&
                        darkDynamic != null;
                    return MaterialApp(
                      navigatorKey: appNavigatorKey,
                      navigatorObservers: [desktopModalTracker],
                      debugShowCheckedModeBanner: false,
                      theme: _themes.lightThemeFor(
                        dynamicScheme: useDynamic ? lightDynamic : null,
                        skinPreset: skinPreset,
                        customSkin: customSkin,
                        manualFileManagerSkin: appSkin.fileManagerSkin,
                        fileManagerFollowsAppSkin:
                            appSkin.fileManagerFollowsAppSkin,
                        editorFollowsAppSkin: appSkin.editorFollowsAppSkin,
                      ),
                      darkTheme: _themes.darkThemeFor(
                        dynamicScheme: useDynamic ? darkDynamic : null,
                        skinPreset: skinPreset,
                        customSkin: customSkin,
                        manualFileManagerSkin: appSkin.fileManagerSkin,
                        fileManagerFollowsAppSkin:
                            appSkin.fileManagerFollowsAppSkin,
                        editorFollowsAppSkin: appSkin.editorFollowsAppSkin,
                      ),
                      // The editor can show the other palette without touching
                      // the saved theme mode, and a theme change must not
                      // animate: dragging the color wheel changes it every frame.
                      themeMode: switch (editSession?.forcedBrightness) {
                        Brightness.dark => ThemeMode.dark,
                        Brightness.light => ThemeMode.light,
                        null => themeMode,
                      },
                      themeAnimationDuration: Duration(
                        milliseconds: editSession == null ? 200 : 0,
                      ),
                      locale: locale,

                      localizationsDelegates: appLocalizationsDelegates,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localeResolutionCallback: appResolveLocale,
                      builder: (context, child) {
                        return Consumer(
                          builder: (context, ref, _) {
                            return Listener(
                              behavior: HitTestBehavior.translucent,
                              onPointerDown: (_) {
                                ref
                                    .read(sessionLockControllerProvider)
                                    .scheduleAutoLock();
                                ref
                                    .read(
                                      vaultDashboardControllerProvider.notifier,
                                    )
                                    .resetAllAutoCloseTimers();
                              },
                              child: SkinEditorHost(
                                child: PictureInPictureLayer(
                                  // Draws the recording bar while a camera or
                                  // audio recording carries on after its
                                  // capture screen was left.
                                  child: BackgroundCaptureLayer(
                                    child: DesktopModalWindowDrag(
                                      child: child ?? const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                      home: const _DisguiseModeGate(),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _DisguiseModeGate extends ConsumerStatefulWidget {
  const _DisguiseModeGate();

  @override
  ConsumerState<_DisguiseModeGate> createState() => _DisguiseModeGateState();
}

class _DisguiseModeGateState extends ConsumerState<_DisguiseModeGate> {
  DisguiseMode? _mode;
  bool _quickCaptureLaunch = false;

  @override
  void initState() {
    super.initState();
    unawaited(_resolveMode());
  }

  Future<void> _resolveMode() async {
    // None of these depends on another's result, so they no longer queue up
    // behind one another (this screen is blank until all of them finish).
    // loadSettings() and checkPendingQuickCaptureRequest() swallow their own
    // errors; getMode() propagating is unchanged from before.
    final (mode, settings, quickCapturePending) = await (
      disguiseModeApi.getMode(),
      ref.read(appSettingsServiceProvider).loadSettings(),
      ref.read(quickCaptureApiProvider).checkPendingQuickCaptureRequest(),
    ).wait;
    if (mounted) applyDisguiseModeTaskSwitcherLabel(mode, context.l10n);
    // The decoy identity never shows Quick Capture; dropping the request
    // there matches what already happened (it was never acted on, and
    // VaultQuickCaptureActivity.onDestroy clears whatever was left).
    if (quickCapturePending && mode != DisguiseMode.decoy) {
      // Skip the app lock gate for this launch: the capture screen opens
      // immediately and asks for the unlock when something is saved.
      ref
          .read(pendingQuickCaptureLaunchProvider)
          .markPending(
            appUnlockRequired: settings.masterLockActive,
          );
      _quickCaptureLaunch = true;
    }
    appLocaleNotifier.value =
        (settings.languageCode != null && settings.languageCode!.isNotEmpty)
        ? Locale(settings.languageCode!)
        : null;
    appThemeModeNotifier.value = settings.themeMode;
    appUseDynamicColorNotifier.value = settings.useDynamicColor;
    appPredictiveBackNotifier.value = settings.predictiveBackAnimations;
    appToastModeNotifier.value = settings.toastMode;
    appWaveformTimelineNotifier.value = settings.useWaveformTimeline;
    appAmbientBackgroundNotifier.value = settings.useAmbientBackground;
    appShortcutsNotifier.value = settings.keyboardShortcuts;
    SessionOnlyMode.enabled = settings.sessionOnlyVaults;
    unawaited(applyCloseToTray(settings.closeToTray));
    DesktopMountPreferences.apply(
      driveLetter: settings.mountDriveLetter,
      folder: settings.mountFolder,
    );

    await ref
        .read(appSkinSettingsProvider.notifier)
        .applyImportedSettings(settings);

    final secureScreenPolicy = ref.read(secureScreenPolicyProvider);
    VeLog.enabled = settings.debugLoggingEnabled;
    unawaited(
      ref
          .read(vaultFileIoApiProvider)
          .setDebugLogging(settings.debugLoggingEnabled),
    );
    if (mode == DisguiseMode.decoy) {
      await secureScreenPolicy.disableForDecoy();
    } else {
      await secureScreenPolicy.apply(preference: settings.blockScreenshots);
    }

    if (mounted) setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final mode = _mode;
    if (mode == null) {
      return Scaffold(backgroundColor: Theme.of(context).colorScheme.surface);
    }
    if (mode == DisguiseMode.decoy) return const DecoyArchiveExplorerScreen();
    return _quickCaptureLaunch ? const MainShell() : const LockGateScreen();
  }
}

void applyDisguiseModeTaskSwitcherLabel(
  DisguiseMode mode,
  AppLocalizations l10n,
) {
  unawaited(
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: mode == DisguiseMode.decoy
            ? l10n.appNameZipExplorer
            : l10n.appNameVaultExplorer,
        primaryColor: 0x00000000,
      ),
    ).catchError((_) {
      // Non-critical — some Android builds reject the platform call;
      // the app keeps working fine without a custom task-switcher label.
    }),
  );
}
