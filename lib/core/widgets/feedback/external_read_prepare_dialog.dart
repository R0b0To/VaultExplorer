import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/app_navigator_key.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';

// Kept far above normal file-op IDs (1..N) so EngineChannels.owners never
// collides with concurrent copy/export/import progress streams.
int _prepareSequence = 1000000000;

/// Decrypts [fileName] ahead of launching an external app when Android
/// compatibility mode is enabled, showing a cancellable progress dialog if
/// decryption takes longer than [showDelay].
///
/// Returns `true` when the caller should proceed to launch the external app
/// (`skipped`, `cached`, `ready`, or `fallback`), and `false` when preparation
/// was cancelled or the vault is no longer mounted.
Future<bool> prepareExternalReadCopyWithDialog({
  required MethodChannel channel,
  required String vaultUri,
  required String fileName,
  VaultEngineEvents? events,
  Duration showDelay = const Duration(milliseconds: 120),
}) async {
  if (!PlatformFeatures.isAndroid) return true;

  final opId = ++_prepareSequence;
  final displayName = fileName.split('/').last;
  final state = ValueNotifier<({int done, int total, bool cancelling})>((
    done: 0,
    total: 0,
    cancelling: false,
  ));

  void onProgress(ExternalReadCopyProgress progress) {
    if (progress.opId != opId) return;
    final current = state.value;
    state.value = (
      done: progress.bytesDone,
      total: progress.bytesTotal,
      cancelling: current.cancelling,
    );
  }

  void cancel() {
    final current = state.value;
    if (current.cancelling) return;
    state.value = (done: current.done, total: current.total, cancelling: true);
    unawaited(
      channel
          .invokeMethod<void>(ChannelMethods.cancelExternalReadCopy, {
            'opId': opId,
          })
          .catchError((Object e) {
            logSwallowed('cancelExternalReadCopy', e);
          }),
    );
  }

  var completed = false;
  NavigatorState? dialogNavigator;
  DialogRoute<void>? dialogRoute;

  void showIfStillRunning() {
    if (completed || dialogRoute != null) return;
    final navigator = appNavigatorKey.currentState;
    if (navigator == null || !navigator.mounted) return;
    final context = navigator.overlay?.context ?? navigator.context;
    if (!context.mounted) return;

    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) cancel();
        },
        child: ValueListenableBuilder<({int done, int total, bool cancelling})>(
          valueListenable: state,
          builder: (context, progress, _) {
            final l10n = context.l10n;
            final cs = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;
            final hasTotal = progress.total > 0;
            final fraction = hasTotal
                ? (progress.done / progress.total).clamp(0.0, 1.0)
                : null;
            final statusText = hasTotal
                ? l10n.externalReadPrepareProgress(
                    formatBytes(progress.done),
                    formatBytes(progress.total),
                  )
                : l10n.externalReadPrepareStarting;
            final percentText =
                fraction == null ? null : '${(fraction * 100).round()}%';

            return AlertDialog(
              title: Text(l10n.externalReadPrepareTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: fraction),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          statusText,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (percentText != null)
                        Text(
                          percentText,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: progress.cancelling ? null : cancel,
                  child: Text(
                    progress.cancelling
                        ? l10n.externalReadPrepareCancelling
                        : l10n.cancel,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    dialogNavigator = navigator;
    dialogRoute = route;
    unawaited(navigator.push(route));
  }

  events?.addExternalReadCopyProgressListener(onProgress);
  final delayTimer = Timer(showDelay, showIfStillRunning);
  try {
    final result = await channel.invokeMethod<String>(
      ChannelMethods.prepareExternalReadCopy,
      {'filePath': vaultUri, 'fileName': fileName, 'opId': opId},
    );
    return result != 'cancelled' && result != 'notMounted';
  } catch (e) {
    logSwallowed('prepareExternalReadCopy', e);
    return true;
  } finally {
    completed = true;
    delayTimer.cancel();
    events?.removeExternalReadCopyProgressListener(onProgress);
    final route = dialogRoute;
    final navigator = dialogNavigator;
    dialogRoute = null;
    dialogNavigator = null;
    if (route != null && route.isActive && navigator != null && navigator.mounted) {
      navigator.removeRoute(route);
      WidgetsBinding.instance.addPostFrameCallback((_) => state.dispose());
    } else {
      state.dispose();
    }
  }
}
