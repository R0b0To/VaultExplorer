enum ThumbnailGenerationStrategy {
  firstFrame,
  frameAtPercentage,
  hybrid;

  static ThumbnailGenerationStrategy fromJson(String? value) =>
      ThumbnailGenerationStrategy.values.firstWhere(
        (strategy) => strategy.name == value,
        orElse: () => ThumbnailGenerationStrategy.hybrid,
      );
}

/// The person's choice of how a video's thumbnail frame is picked, for engine
/// requests that do not name one. Set through
/// `ThumbnailCacheService.setVideoThumbnailSettings`.
abstract final class VideoThumbnailDefaults {
  static ThumbnailGenerationStrategy strategy =
      ThumbnailGenerationStrategy.hybrid;
  static double framePosition = 0.12;
}
