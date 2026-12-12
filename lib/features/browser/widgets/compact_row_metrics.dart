import 'package:vaultexplorer/core/utils/platform_features.dart';

/// The measurements of a row in the compact list layout (the one the details
/// table uses), before zoom.
///
/// A desktop points with a mouse, so its rows are a little tighter (36 logical
/// pixels tall instead of 42) and more of a folder fits on the screen. The row
/// height is worked out in several places (the list, its scroll geometry, the
/// row itself); they all read it from here so they cannot disagree.
abstract final class CompactRowMetrics {
  /// Height of the icon the row is built around.
  static double get content => PlatformFeatures.isDesktop ? 28.0 : 32.0;

  /// Space above, and again below, the content.
  static double get verticalPadding => PlatformFeatures.isDesktop ? 3.0 : 4.0;
}
