import 'package:material_ui/material_ui.dart';

import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/core/widgets/sheets/app_bottom_sheet.dart';
import 'package:vaultexplorer/core/widgets/sheets/sheet_option_tile.dart';

/// Where a Quick Capture can go when it is saved.
enum QuickCaptureSaveTarget {
  /// Unlock a vault and write into it (the original flow; the app lock gate
  /// still applies).
  vault,

  /// Seal it into the app's private storage, encrypted, with nothing asked of
  /// the person. Moved into a vault later from the waiting-captures screen.
  appStorage,

  /// Write it as an ordinary unencrypted file into the folder picked in Quick
  /// Capture settings.
  deviceFolder,
}

/// Whether the save sheet has anything to offer besides the vault. When it does
/// not, Quick Capture saves exactly as it always did, with no extra tap.
bool quickCaptureOffersExtraTargets(QuickCaptureSaveTargets targets) =>
    targets.inboxEnabled || targets.deviceSaveEnabled;

/// How a target is stored natively (the "last used" memory and the default
/// mode): `vault`, `app` or `device`.
String quickCaptureSaveTargetKey(QuickCaptureSaveTarget target) =>
    switch (target) {
      QuickCaptureSaveTarget.vault => 'vault',
      QuickCaptureSaveTarget.appStorage => 'app',
      QuickCaptureSaveTarget.deviceFolder => 'device',
    };

QuickCaptureSaveTarget? quickCaptureSaveTargetFromKey(String? key) =>
    switch (key) {
      'vault' => QuickCaptureSaveTarget.vault,
      'app' => QuickCaptureSaveTarget.appStorage,
      'device' => QuickCaptureSaveTarget.deviceFolder,
      _ => null,
    };

/// Whether [target] can be used right now: the vault always can, app storage
/// when it is switched on, the device folder when it is on *and* still writable.
bool quickCaptureTargetAvailable(
  QuickCaptureSaveTargets targets,
  QuickCaptureSaveTarget target,
) => switch (target) {
  QuickCaptureSaveTarget.vault => true,
  QuickCaptureSaveTarget.appStorage => targets.inboxEnabled,
  QuickCaptureSaveTarget.deviceFolder =>
    targets.deviceSaveEnabled && targets.deviceFolderUsable,
};

/// The target Save uses without asking, or null when the sheet must be shown.
///
/// With nothing but the vault on offer that is the vault, as it always was. A
/// default that cannot be used right now (a device folder that vanished, a
/// "last time" that was since switched off) yields null on purpose: the sheet
/// then appears and says why, instead of the capture quietly going elsewhere.
QuickCaptureSaveTarget? quickCaptureTargetWithoutAsking(
  QuickCaptureSaveTargets targets,
) {
  if (!quickCaptureOffersExtraTargets(targets)) {
    return QuickCaptureSaveTarget.vault;
  }
  final wanted = targets.defaultMode == 'last'
      ? quickCaptureSaveTargetFromKey(targets.lastTarget)
      : quickCaptureSaveTargetFromKey(targets.defaultMode);
  if (wanted == null || !quickCaptureTargetAvailable(targets, wanted)) {
    return null;
  }
  return wanted;
}

/// Asks where to save, for a person who may not have time to unlock a vault.
/// Returns null when dismissed.
///
/// The sheet is shown before anything is unlocked: choosing app storage or the
/// device folder must not trigger the lock gate or a vault picker, that being
/// the whole point of those two options.
Future<QuickCaptureSaveTarget?> showQuickCaptureSaveTargetSheet({
  required BuildContext context,
  required QuickCaptureSaveTargets targets,
}) {
  return showAdaptiveSheet<QuickCaptureSaveTarget>(
    context: context,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final l10n = ctx.l10n;
      final folderName = targets.deviceFolderName ?? '';

      return AppBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                l10n.quickCaptureSaveTargetTitle,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (targets.inboxEnabled)
              SheetOptionTile(
                icon: Icons.inventory_2_outlined,
                iconColor: cs.primary,
                title: l10n.quickCaptureSaveTargetAppStorageTitle,
                subtitle: l10n.quickCaptureSaveTargetAppStorageSubtitle,
                onTap: () =>
                    Navigator.pop(ctx, QuickCaptureSaveTarget.appStorage),
              ),
            SheetOptionTile(
              icon: Icons.lock_open_rounded,
              iconColor: cs.tertiary,
              title: l10n.quickCaptureSaveTargetVaultTitle,
              subtitle: l10n.quickCaptureSaveTargetVaultSubtitle,
              onTap: () => Navigator.pop(ctx, QuickCaptureSaveTarget.vault),
            ),
            if (targets.deviceSaveEnabled)
              // Tinted as a warning: this is the one option that leaves a plain
              // file behind. A folder that can no longer be written to stays
              // visible but inert, so the person learns why before shooting
              // again rather than after.
              Opacity(
                opacity: targets.deviceFolderUsable ? 1.0 : 0.5,
                child: IgnorePointer(
                  ignoring: !targets.deviceFolderUsable,
                  child: SheetOptionTile(
                    icon: Icons.folder_open_rounded,
                    iconColor: cs.error,
                    title: l10n.quickCaptureSaveTargetDeviceTitle,
                    subtitle: targets.deviceFolderUsable
                        ? l10n.quickCaptureSaveTargetDeviceSubtitle(folderName)
                        : l10n.quickCaptureSaveTargetDeviceUnusable,
                    onTap: () => Navigator.pop(
                      ctx,
                      QuickCaptureSaveTarget.deviceFolder,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
