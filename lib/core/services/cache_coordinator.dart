import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/core/services/full_res_image_cache.dart';

/// How aggressively [CacheCoordinator.trimAll] should shed memory-tier
/// cache contents.
enum TrimLevel {
  moderate,

  severe,
}

class CacheCoordinator {
  CacheCoordinator._();

  static const double _moderateFraction = 0.5;
  static const double _severeFraction = 0.9;

  static final Map<String, void Function(double fraction)> _trimmers = {};

  /// For caches above `core/`: register as soon as something is held.
  static void register(String name, void Function(double fraction) trim) {
    _trimmers[name] = trim;
  }

  /// Sheds cache contents according to [level]. Safe to call as often as a
  /// native signal fires — every underlying `trimToFraction` call is a
  /// no-op on an already-empty/near-empty cache.
  static void trimAll(TrimLevel level) {
    final fraction =
        level == TrimLevel.moderate ? _moderateFraction : _severeFraction;
    ThumbnailConcurrency.inFlightThumbnails.trimToFraction(fraction);
    FullResImageCache.trimToFraction(fraction);
    for (final trim in _trimmers.values) {
      trim(fraction);
    }
  }
}
