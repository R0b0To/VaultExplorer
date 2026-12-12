import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// The screen-lock wording that fits the platform. The settings behind it are the same on both: Android locks when
/// the screen turns off; desktop locks when the user locks the computer or it goes to sleep
/// (`PlatformFeatures.hasDesktopSessionLock`).
extension SessionLockWording on AppLocalizations {
  String get lockAppOnScreenOffTitleForPlatform =>
      PlatformFeatures.isDesktop ? lockAppOnSessionLockTitle : lockAppOnScreenOffTitle;

  String get lockAppOnScreenOffSubtitleForPlatform =>
      PlatformFeatures.isDesktop ? lockAppOnSessionLockSubtitle : lockAppOnScreenOffSubtitle;

  /// "Immediately" -- a container's own, or the app-wide one -- locks the moment
  /// the app is left on Android; on desktop a minimised window is not
  /// "leaving", so it locks on the computer's own lock or sleep and when the
  /// person comes back to the app.
  String get immediateAutoLockOptionSubtitleForPlatform =>
      PlatformFeatures.isDesktop ? immediateAutoLockOptionSubtitleDesktop : immediateAutoLockOptionSubtitle;

  String get screenLockOnlyAutoLockOptionSubtitleForPlatform =>
      PlatformFeatures.isDesktop ? screenLockOnlyAutoLockOptionSubtitleDesktop : screenLockOnlyAutoLockOptionSubtitle;
}
