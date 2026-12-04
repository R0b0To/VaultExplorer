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

  String get screenLockOnlyAutoLockOptionSubtitleForPlatform =>
      PlatformFeatures.isDesktop ? screenLockOnlyAutoLockOptionSubtitleDesktop : screenLockOnlyAutoLockOptionSubtitle;
}
