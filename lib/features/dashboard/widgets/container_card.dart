import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/data/models/app_storage_vault_uri.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/models/container_format.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/container_format_icon.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/browser/widgets/file_name_label.dart';
import 'package:vaultexplorer/features/dashboard/widgets/auto_lock_indicator.dart';
import 'package:vaultexplorer/features/dashboard/widgets/lock_flush_prompt.dart';
import 'package:vaultexplorer/features/settings/long_file_name_display_provider.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/menus/context_menu_region.dart';

const _kLogTag = 'ContainerCard';

/// Shared visual shell for every dashboard row card -- [ContainerCard] and
/// [SavedContainerCard] below, and [LocalStorageCard] in
/// local_storage_card.dart, which pins real device storage above them.
/// Public (rather than file-private) specifically so that pinned card can
/// reuse the exact same icon/title/subtitle layout without duplicating it,
/// while still supplying its own icon, tint, and (lack of) trailing action.
class BaseContainerCard extends ConsumerWidget {
  final VoidCallback onTap;
  final Widget icon;
  final Color iconBackgroundColor;
  final Widget? avatarBadge;
  final String title;
  final Widget? titleContent;
  final Widget? titleTrailing;
  final Widget? subtitle;
  final Widget? trailingAction;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;

  /// Called with the click position on a right-click (desktop context menu).
  final void Function(Offset globalPosition)? onContextMenu;

  const BaseContainerCard({
    super.key,
    required this.onTap,
    required this.icon,
    required this.iconBackgroundColor,
    this.avatarBadge,
    required this.title,
    this.titleContent,
    this.titleTrailing,
    this.subtitle,
    this.trailingAction,
    this.backgroundColor,
    this.borderRadius,
    this.onContextMenu,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(18);
    final nameMode = ref.watch(longFileNameDisplayModeProvider);

    return ContextMenuRegion(
      onOpen: onContextMenu,
      child: Card(
      elevation: 0,
      color: backgroundColor ?? cs.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: iconBackgroundColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(child: icon),
                  ),
                  if (avatarBadge != null)
                    Positioned(right: -3, bottom: -3, child: avatarBadge!),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Changed from Flexible to Expanded:
                        Expanded(
                          child:
                              titleContent ??
                              FileNameLabel(
                                text: title,
                                mode: nameMode,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.1,
                                  height: 1.2,
                                ),
                              ),
                        ),
                        if (titleTrailing != null) ...[
                          const SizedBox(width: 8), // Gap before trailing item
                          titleTrailing!,
                        ],
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      subtitle!,
                    ],
                  ],
                ),
              ),
              if (trailingAction != null) ...[
                const SizedBox(width: 8),
                trailingAction!,
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// Colour of a usage bar for a vault that is [fraction] full: calm up to 70 %,
/// then a warning, then an error. Shared by every dashboard layout so the bar
/// of one vault reads the same whichever layout shows it.
Color vaultUsageBarColor(double fraction, ColorScheme cs) {
  final isLight = cs.brightness == Brightness.light;
  if (fraction > 0.90) {
    return isLight ? cs.error.withValues(alpha: 0.6) : cs.error;
  }
  if (fraction > 0.70) {
    return isLight ? cs.tertiary.withValues(alpha: 0.6) : cs.tertiary;
  }
  return isLight ? cs.primary.withValues(alpha: 0.6) : cs.primary;
}

/// Thin rounded usage bar shared by every dashboard vault layout.
///
/// Renders directly at [usedFraction] without a sweep-from-zero entrance
/// animation so revisiting the dashboard never reloads the bar. When
/// [hasSpace] is false, draws an empty track of the same height.
class VaultUsageBar extends StatelessWidget {
  const VaultUsageBar({
    super.key,
    required this.hasSpace,
    required this.usedFraction,
    this.height = 4,
  });

  final bool hasSpace;
  final double usedFraction;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isLight = cs.brightness == Brightness.light;
    final trackColor = isLight
        ? cs.primary.withValues(alpha: 0.12)
        : cs.onPrimaryContainer.withValues(alpha: 0.15);
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: hasSpace
          ? LinearProgressIndicator(
              value: usedFraction,
              minHeight: height,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                vaultUsageBarColor(usedFraction, cs),
              ),
            )
          : Container(height: height, color: trackColor),
    );
  }
}

class ContainerCard extends StatelessWidget {
  final MountedContainer container;
  final ContainerRecord? record;
  final AppSettings appSettings;
  final ValueChanged<int> onLocked;
  final VoidCallback onBrowse;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final BorderRadiusGeometry? borderRadius;
  const ContainerCard({
    super.key,
    required this.container,
    required this.record,
    required this.appSettings,
    required this.onLocked,
    required this.onBrowse,
    required this.onEdit,
    required this.onDelete,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLight = cs.brightness == Brightness.light;
    final usedBytes = container.totalSpace - container.freeSpace;
    final usedFraction = container.totalSpace > 0
        ? (usedBytes / container.totalSpace).clamp(0.0, 1.0)
        : 0.0;
    final hasSpace = container.totalSpace > 0;
    final isUsb = container.uri.startsWith('usb:');
    final progressBar = VaultUsageBar(
      hasSpace: hasSpace,
      usedFraction: usedFraction,
    );
    final subtitleWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hasSpace
              ? context.l10n.containerSpaceSummary(
                  formatBytes(container.freeSpace),
                  formatBytes(container.totalSpace),
                )
              : context.l10n.volMountedSummary(container.volId),
          style: textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontSize: 11.5,
            letterSpacing: -0.2,
            height: 1.2,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        const SizedBox(height: 4),
        progressBar,
      ],
    );
    final iconWidget = isUsb
        ? Icon(Icons.usb_rounded, size: 26, color: cs.onPrimaryContainer)
        : ContainerFormatIcon(
            format: container.format,
            size: 26,
            color: cs.onPrimaryContainer,
          );
    final cardBg = Color.alphaBlend(
      isLight
          ? cs.primaryContainer.withValues(alpha: 0.55)
          : cs.primaryContainer.withValues(alpha: 0.35),
      cs.surfaceContainerHigh,
    );
    return BaseContainerCard(
      onTap: onBrowse,
      icon: iconWidget,
      iconBackgroundColor: cs.primaryContainer,
      avatarBadge: AutoLockIconBadge(record: record, settings: appSettings),
      title: container.displayName,
      subtitle: subtitleWidget,
      trailingAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ContainerLockButton(container: container, onLocked: onLocked),
          // Desktop opens these actions with a right-click instead.
          if (!PlatformFeatures.isDesktop) ...[
            const SizedBox(width: 6),
            VaultMoreMenuButton(
              onEdit: onEdit,
              onDelete: onDelete,
              isMounted: true,
            ),
          ],
        ],
      ),
      onContextMenu: (pos) =>
          showVaultCardMenu(context, pos, onEdit: onEdit, onDelete: onDelete),
      backgroundColor: SkinAreaScope.colorOf(
        context,
        SkinToken.surfaceCardActive,
        fallback: cardBg,
      ),
      borderRadius: borderRadius,
    );
  }
}

class SavedContainerCard extends StatelessWidget {
  final String name;
  final String uri;
  final String containerFormat;
  final VoidCallback onUnlock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final BorderRadiusGeometry? borderRadius;
  const SavedContainerCard({
    super.key,
    required this.name,
    required this.uri,
    required this.containerFormat,
    required this.onUnlock,
    required this.onEdit,
    required this.onDelete,
    this.borderRadius,
  });
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isUsb = uri.startsWith('usb:');
    final inAppStorage = AppStorageVaultUri.isAppStorage(uri);
    final iconWidget = isUsb
        ? Icon(Icons.usb_rounded, size: 26, color: cs.onSurfaceVariant)
        : ContainerFormatIcon(
            format: ContainerFormat.fromWire(containerFormat),
            size: 26,
            color: cs.onSurfaceVariant,
          );
    final subtitleWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isUsb
              ? context.l10n.usbDriveLockedLabel
              : inAppStorage
                  ? '${context.l10n.lockedContainerLabel} · ${context.l10n.storageLocationAppStorage}'
                  : context.l10n.lockedContainerLabel,
          style: textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontSize: 11.5,
            letterSpacing: -0.2,
            height: 1.2,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        // Reserves the exact height of ContainerCard's progress bar +
        // spacing (4 + 4 = 8) so mounted and locked cards maintain identical
        // height and prevent Cumulative Layout Shift (CLS).
        const SizedBox(height: 8),
      ],
    );
    return BaseContainerCard(
      onTap: onUnlock,
      icon: iconWidget,
      iconBackgroundColor: cs.surfaceContainerHighest,
      title: name,
      subtitle: subtitleWidget,
      trailingAction: PlatformFeatures.isDesktop
          ? null
          : VaultMoreMenuButton(
              onEdit: onEdit,
              onDelete: onDelete,
              isMounted: false,
              deletesFiles: inAppStorage,
            ),
      onContextMenu: (pos) =>
          showVaultCardMenu(
            context,
            pos,
            onEdit: onEdit,
            onDelete: onDelete,
            deletesFiles: inAppStorage,
          ),
      // Inside the Dashboard scope this role *is* the page's card color.
      backgroundColor: cs.surfaceContainerHigh,
      borderRadius: borderRadius,
    );
  }
}

class _CompactIconButton extends StatelessWidget {
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final String? tooltip;
  final double size;
  const _CompactIconButton({
    required this.icon,
    this.isLoading = false,
    this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    this.tooltip,
    this.size = 38,
  });
  @override
  Widget build(BuildContext context) {
    final message = isLoading && tooltip != null
        ? '$tooltip, in progress'
        : (tooltip ?? '');
    return Tooltip(
      message: message,
      child: SizedBox(
        width: size,
        height: size,
        child: FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            disabledBackgroundColor: backgroundColor.withValues(alpha: 0.6),
            disabledForegroundColor: foregroundColor.withValues(alpha: 0.6),
            padding: EdgeInsets.zero,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  width: size * 18 / 38,
                  height: size * 18 / 38,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: foregroundColor.withValues(alpha: 0.8),
                  ),
                )
              : Icon(icon, size: size * 20 / 38),
        ),
      ),
    );
  }
}

/// The round "lock this vault" button of an unlocked vault. Public so that the
/// other dashboard layouts (grid, list, details) lock a vault through exactly
/// the same flush prompt, guard and error handling as the card does.
class ContainerLockButton extends ConsumerStatefulWidget {
  final MountedContainer container;
  final ValueChanged<int> onLocked;

  /// Edge length of the button; the compact layouts use a smaller one.
  final double size;
  const ContainerLockButton({
    super.key,
    required this.container,
    required this.onLocked,
    this.size = 38,
  });
  @override
  ConsumerState<ContainerLockButton> createState() => _LockButtonState();
}

class _LockButtonState extends ConsumerState<ContainerLockButton> {
  bool _loading = false;
  Timer? _lockWaitNoticeTimer;

  Future<void> _lock() async {
    final volId = widget.container.volId;
    VeLog.i(_kLogTag, '_lock: user tapped lock button for volId=$volId');
    unawaited(HapticFeedback.mediumImpact());
    final events = ref.read(vaultEngineEventsProvider);
    if (!events.acquireLockGuard(volId)) {
      VeLog.d(
        _kLogTag,
        '_lock: volId=$volId guard busy, showing snackbar and bailing',
      );
      if (mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.operationInProgressWaitMessage,
          tone: AppBannerTone.warning,
        );
      }
      return;
    }
    setState(() => _loading = true);
    // The native lifecycle call waits for active container reads/writes to
    // release their locks before it can unmount the volume. Explain a
    // spinner that lasts long enough to indicate that wait, while keeping
    // quick locks free of an unnecessary snackbar.
    _lockWaitNoticeTimer?.cancel();
    _lockWaitNoticeTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted || !_loading) return;
      showAppSnackBar(
        context,
        message: context.l10n.lockWaitingForOperationsMessage,
        tone: AppBannerTone.info,
      );
    });
    try {
      final result = await lockWithFlushPrompt(
        context: context,
        lifecycle: ref.read(vaultLifecycleApiProvider),
        uri: widget.container.uri,
        displayName: widget.container.displayName,
      );
      if (result != LockResult.locked) {
        // A refused flush was already explained by the retry / lock-anyway dialog,
        // and the person chose to keep the container open.
        if (mounted && result != LockResult.flushRefused) {
          showAppSnackBar(
            context,
            message: context.l10n.operationInProgressWaitMessage,
            tone: AppBannerTone.warning,
          );
        }
        return;
      }
      VeLog.i(
        _kLogTag,
        '_lock: native lockContainer succeeded for volId=$volId, notifying controller',
      );
      widget.onLocked(volId);
    } catch (e) {
      VeLog.e(
        _kLogTag,
        '_lock: native lockContainer threw for volId=$volId',
        e,
      );
      if (mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.lockFailedMessage(e.runtimeType.toString()),
          tone: AppBannerTone.error,
        );
      }
    } finally {
      _lockWaitNoticeTimer?.cancel();
      _lockWaitNoticeTimer = null;
      events.releaseLockGuard(volId);
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _lockWaitNoticeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _CompactIconButton(
      icon: Icons.lock_open_rounded,
      isLoading: _loading,
      onPressed: _lock,
      backgroundColor: cs.primaryContainer,
      foregroundColor: cs.onPrimaryContainer,
      tooltip: context.l10n.lockContainerTooltip,
      size: widget.size,
    );
  }
}

List<PopupMenuEntry<String>> _vaultCardMenuItems(
  BuildContext context, {
  bool deletesFiles = false,
}) {
  final cs = Theme.of(context).colorScheme;
  return [
    PopupMenuItem(
      value: 'edit',
      child: Row(
        children: [
          Icon(Icons.tune_rounded, size: 20, color: cs.onSurface),
          const SizedBox(width: 12),
          Text(context.l10n.edit),
        ],
      ),
    ),
    PopupMenuItem(
      value: 'delete',
      child: Row(
        children: [
          Icon(Icons.delete_outline_rounded, size: 20, color: cs.error),
          const SizedBox(width: 12),
          Text(
            deletesFiles ? context.l10n.delete : context.l10n.remove,
            style: TextStyle(color: cs.error),
          ),
        ],
      ),
    ),
  ];
}

/// The vault card's Edit / Remove menu, opened at a right-click on desktop.
Future<void> showVaultCardMenu(
  BuildContext context,
  Offset position, {
  required VoidCallback onEdit,
  required VoidCallback onDelete,
  bool deletesFiles = false,
}) async {
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
  if (overlay == null) return;
  final action = await showMenu<String>(
    context: context,
    position: RelativeRect.fromRect(
      position & const Size(40, 40),
      Offset.zero & overlay.size,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    items: _vaultCardMenuItems(context, deletesFiles: deletesFiles),
  );
  if (action == 'edit') {
    onEdit();
  } else if (action == 'delete') {
    onDelete();
  }
}

/// The three-dots Edit / Remove menu of a vault. Public for the same reason as
/// [ContainerLockButton].
class VaultMoreMenuButton extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isMounted;

  /// The vault lives in app storage, so "remove" deletes its files: say so instead of "Remove".
  final bool deletesFiles;

  const VaultMoreMenuButton({
    super.key,
    required this.onEdit,
    required this.onDelete,
    required this.isMounted,
    this.deletesFiles = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_vert_rounded, color: cs.onSurfaceVariant, size: 22),
      tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (action) {
        if (action == 'edit') {
          onEdit();
        } else if (action == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) =>
          _vaultCardMenuItems(context, deletesFiles: deletesFiles),
    );
  }
}
