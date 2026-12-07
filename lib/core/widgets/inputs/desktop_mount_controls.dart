import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/core/widgets/inputs/compact_switch_list_tile.dart';
import 'package:vaultexplorer/core/widgets/inputs/option_picker_tile.dart';

/// Visual density and container framing for [DesktopMountControls].
enum DesktopMountControlsLayout {
  /// Standard Material card rows (used inside `SectionCard` in Settings and vault config).
  card,

  /// Flat 1px hairline-bordered panel for desktop unlock secondary windows.
  window,
}

/// Optional folder picker override, allowing callers to wrap OS picker dialogs
/// in [SessionLockController.withLockSuppression] or inject fakes in tests.
typedef DesktopMountFolderPicker =
    Future<String?> Function(String? initialDirectory);

/// Reusable desktop controls for exposing a vault as an OS drive letter or
/// folder and selecting its mount point.
class DesktopMountControls extends StatelessWidget {
  const DesktopMountControls({
    super.key,
    required this.exposed,
    required this.onExposedChanged,
    required this.target,
    required this.onTargetChanged,
    this.layout = DesktopMountControlsLayout.card,
    this.allowInherit = true,
    this.alwaysShowLocationPicker = false,
    this.enabled = true,
    this.status,
    this.onRevealMountPoint,
    this.onPickFolder,
    this.exposeTitle,
    this.exposeSubtitle,
  });

  final bool exposed;
  final ValueChanged<bool> onExposedChanged;
  final DesktopMountTarget target;
  final ValueChanged<DesktopMountTarget> onTargetChanged;
  final DesktopMountControlsLayout layout;
  final bool allowInherit;
  final bool alwaysShowLocationPicker;
  final bool enabled;
  final OsMountStatus? status;
  final VoidCallback? onRevealMountPoint;
  final DesktopMountFolderPicker? onPickFolder;
  final String? exposeTitle;
  final String? exposeSubtitle;

  DesktopMountMode _effectiveMode(bool isWindows) {
    if (allowInherit && target.mode == DesktopMountMode.inherit) {
      return DesktopMountMode.inherit;
    }
    if (target.mode == DesktopMountMode.driveLetter && !isWindows) {
      return DesktopMountMode.automatic;
    }
    if (!allowInherit && target.mode == DesktopMountMode.inherit) {
      final letter = DesktopMountPreferences.normalizeDriveLetter(
        target.driveLetter,
      );
      final folder = DesktopMountPreferences.normalizeFolder(target.folder);
      if (isWindows && letter != null) return DesktopMountMode.driveLetter;
      if (folder != null) return DesktopMountMode.folder;
      return DesktopMountMode.automatic;
    }
    return target.mode;
  }

  String _globalSummary(BuildContext context, bool isWindows) {
    final l10n = context.l10n;
    final resolved = DesktopMountPreferences.resolveGlobal(isWindows: isWindows);
    switch (resolved.strategy) {
      case ResolvedDesktopMountStrategy.driveLetter:
        return '${resolved.driveLetter}:';
      case ResolvedDesktopMountStrategy.folder:
        return resolved.folder!;
      case ResolvedDesktopMountStrategy.automatic:
        return isWindows
            ? l10n.mountLocationEffectiveAutoWindows
            : l10n.mountLocationEffectiveAutoLinux;
    }
  }

  Future<void> _chooseFolder(String? initialDirectory) async {
    final picker =
        onPickFolder ?? ((dir) => getDirectoryPath(initialDirectory: dir));
    final picked = await picker(initialDirectory);
    final normalized = DesktopMountPreferences.normalizeFolder(picked);
    if (normalized == null) return;
    onTargetChanged(
      DesktopMountTarget(
        mode: DesktopMountMode.folder,
        driveLetter: DesktopMountPreferences.normalizeDriveLetter(
          target.driveLetter,
        ),
        folder: normalized,
      ),
    );
  }

  void _handleModePicked(DesktopMountMode picked, String? folder, String? letter) {
    final l = DesktopMountPreferences.normalizeDriveLetter(letter);
    final f = DesktopMountPreferences.normalizeFolder(folder);
    switch (picked) {
      case DesktopMountMode.inherit:
        onTargetChanged(
          DesktopMountTarget(
            mode: DesktopMountMode.inherit,
            driveLetter: l,
            folder: f,
          ),
        );
      case DesktopMountMode.automatic:
        onTargetChanged(
          DesktopMountTarget(
            mode: DesktopMountMode.automatic,
            driveLetter: l,
            folder: f,
          ),
        );
      case DesktopMountMode.driveLetter:
        onTargetChanged(
          DesktopMountTarget(
            mode: DesktopMountMode.driveLetter,
            driveLetter: l ?? kDefaultMountDriveLetter,
            folder: f,
          ),
        );
      case DesktopMountMode.folder:
        if (f != null) {
          onTargetChanged(
            DesktopMountTarget(
              mode: DesktopMountMode.folder,
              driveLetter: l,
              folder: f,
            ),
          );
        } else {
          unawaited(_chooseFolder(f));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWindows = PlatformFeatures.isWindows;
    final isWindow = layout == DesktopMountControlsLayout.window;
    final padding = isWindow
        ? const EdgeInsets.symmetric(horizontal: 12)
        : const EdgeInsets.symmetric(horizontal: 16);

    final mode = _effectiveMode(isWindows);
    final letter = DesktopMountPreferences.normalizeDriveLetter(
      target.driveLetter,
    );
    final folder = DesktopMountPreferences.normalizeFolder(target.folder);
    final inheritSummary = l10n.mountLocationInheritSummary(
      _globalSummary(context, isWindows),
    );
    final showLocation = alwaysShowLocationPicker || exposed;
    final currentStatus = status;

    final options = <SelectOption<DesktopMountMode>>[
      if (allowInherit)
        SelectOption(
          value: DesktopMountMode.inherit,
          label: l10n.mountLocationUseGlobalDefault,
          subtitle: inheritSummary,
        ),
      SelectOption(
        value: DesktopMountMode.automatic,
        label: l10n.mountLocationAutomatic,
        subtitle: isWindows
            ? l10n.mountLocationAutomaticWindows
            : l10n.mountLocationAutomaticLinux,
      ),
      if (isWindows)
        SelectOption(
          value: DesktopMountMode.driveLetter,
          label: l10n.mountLocationDriveLetter,
          subtitle: l10n.mountLocationDriveLetterHint,
        ),
      SelectOption(
        value: DesktopMountMode.folder,
        label: l10n.mountLocationFolder,
        subtitle: l10n.mountLocationFolderHint,
      ),
    ];

    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (currentStatus != null &&
            !currentStatus.supported &&
            (currentStatus.unsupportedReason?.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: InlineBanner(
              l10n.desktopMountUnavailableBanner(
                currentStatus.unsupportedReason!,
              ),
              tone: AppBannerTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
          ),
        CompactSwitchListTile(
          contentPadding: padding,
          secondary: Icon(
            exposed ? Icons.folder_shared_rounded : Icons.folder_shared_outlined,
            size: AppIconSize.standard,
            color: exposed ? cs.primary : cs.onSurfaceVariant,
          ),
          title: Text(
            exposeTitle ??
                (isWindows
                    ? l10n.desktopExposeVaultWindowsTitle
                    : l10n.desktopExposeVaultLinuxTitle),
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            exposeSubtitle ?? l10n.desktopExposeVaultSubtitle,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          value: exposed,
          onChanged: enabled ? onExposedChanged : null,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: showLocation
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isWindow)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: cs.onSurface.withValues(alpha: 0.08),
                      ),
                    _MountOptionRow<DesktopMountMode>(
                      horizontalPadding: isWindow ? 12 : 16,
                      label: l10n.mountLocationTitle,
                      value: mode,
                      enabled: enabled,
                      subtitle: mode == DesktopMountMode.inherit
                          ? inheritSummary
                          : null,
                      options: options,
                      onChanged: (picked) =>
                          _handleModePicked(picked, folder, letter),
                    ),
                    if (mode == DesktopMountMode.driveLetter && isWindows)
                      _MountOptionRow<String>(
                        horizontalPadding: isWindow ? 12 : 16,
                        label: l10n.mountLocationDriveLetter,
                        value: letter ?? kDefaultMountDriveLetter,
                        enabled: enabled,
                        options: [
                          for (final c
                              in DesktopMountPreferences.selectableLetters)
                            SelectOption(value: c, label: '$c:'),
                        ],
                        onChanged: (pickedLetter) => onTargetChanged(
                          DesktopMountTarget(
                            mode: DesktopMountMode.driveLetter,
                            driveLetter: pickedLetter,
                            folder: folder,
                          ),
                        ),
                      ),
                    if (mode == DesktopMountMode.folder)
                      ListTile(
                        enabled: enabled,
                        contentPadding: padding,
                        title: Text(
                          l10n.mountFolderTitle,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Text(
                            folder ?? l10n.mountLocationChooseFolder,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        trailing: Icon(
                          Icons.folder_open_rounded,
                          color: enabled ? cs.primary : cs.onSurfaceVariant,
                        ),
                        onTap: enabled
                            ? () => unawaited(_chooseFolder(folder))
                            : null,
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
        if (currentStatus != null && currentStatus.isMounted)
          ListTile(
            contentPadding: padding,
            leading: Icon(
              Icons.check_circle_outline_rounded,
              size: AppIconSize.standard,
              color: cs.primary,
            ),
            title: Text(
              l10n.desktopMountActiveAtLabel,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              currentStatus.mountPoint!,
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: onRevealMountPoint != null
                ? TextButton.icon(
                    onPressed: onRevealMountPoint,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(l10n.desktopMountOpenAction),
                  )
                : null,
          )
        else if (currentStatus != null &&
            (currentStatus.lastError?.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: InlineBanner(
              currentStatus.lastError!,
              tone: AppBannerTone.error,
              icon: Icons.error_outline_rounded,
            ),
          ),
      ],
    );

    if (!isWindow) return rows;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.12)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: rows,
      ),
    );
  }
}

class _MountOptionRow<T> extends StatelessWidget {
  const _MountOptionRow({
    required this.horizontalPadding,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
  });

  final double horizontalPadding;
  final String label;
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? subtitle;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // OptionPickerTile uses default ListTile padding; apply MediaQuery/ListTileTheme
    // only when matching narrower window horizontal inset (12px).
    return ListTileTheme.merge(
      contentPadding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: OptionPickerTile<T>(
        label: label,
        value: value,
        options: options,
        subtitle: subtitle,
        enabled: enabled,
        onChanged: onChanged,
      ),
    );
  }
}
