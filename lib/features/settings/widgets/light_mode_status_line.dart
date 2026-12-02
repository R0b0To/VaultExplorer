import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/models/light_mode_status.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

/// Live answer to "if I leave the app now, will Light mode close its
/// interface, and if not, why?". Native evaluates its own rules and Dart adds
/// its always-current lock-policy verdict (the copy native holds can lag a
/// settings change by a moment).
///
/// Auto-disposed, so it only runs while Settings is on screen, and it
/// refreshes itself every few seconds: the keep-alive service and vault state
/// change a moment after the setting that causes them.
final lightModeStatusProvider = FutureProvider.autoDispose<LightModeStatus>((
  ref,
) async {
  final refresh = Timer(const Duration(seconds: 3), ref.invalidateSelf);
  ref.onDispose(refresh.cancel);

  // Inputs that change the answer; re-evaluate immediately when they do.
  ref.watch(
    appSettingsControllerProvider.select(
      (s) => (
        s.settings.lightModeEnabled,
        s.settings.keepVaultsRunningInBackground,
        s.settings.lockContainersOnScreenLock,
      ),
    ),
  );
  ref.watch(vaultDashboardControllerProvider.select((s) => s.mounted.length));

  final native = await ref.watch(vaultLifecycleApiProvider).getLightModeStatus();
  final dashboard = ref.read(vaultDashboardControllerProvider);
  final controller = ref.read(vaultDashboardControllerProvider.notifier);
  return native.withDartVerdict(
    hasMountedVaults: dashboard.mounted.isNotEmpty,
    allowsHeadlessUi: controller.allowsHeadlessUi(),
  );
});

/// One line under the Light mode toggle: a confirmation that it will apply, or
/// the first thing that is stopping it and what to change. Shows nothing until
/// native has the setting (a moment after the toggle) or when the platform
/// can't report a status.
class LightModeStatusLine extends ConsumerWidget {
  const LightModeStatusLine({super.key});

  /// The localized text for [blocker], or the "ready" text when null.
  static String messageFor(BuildContext context, LightModeBlocker? blocker) {
    final l10n = context.l10n;
    return switch (blocker) {
      null => l10n.lightModeStatusReady,
      LightModeBlocker.screenLockPolicy => l10n.lightModeStatusScreenLock,
      LightModeBlocker.keepRunningOff => l10n.lightModeStatusKeepRunning,
      LightModeBlocker.usbVault => l10n.lightModeStatusUsb,
      LightModeBlocker.busy => l10n.lightModeStatusBusy,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(lightModeStatusProvider).value;
    if (status == null || !status.enabled) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final blocker = status.primaryBlocker;
    final color = blocker == null
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              blocker == null
                  ? Icons.check_circle_outline_rounded
                  : Icons.info_outline_rounded,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              messageFor(context, blocker),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
