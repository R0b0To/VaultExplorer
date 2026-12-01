/// Which gallery thumbnails move on their own.
///
/// The still thumbnail is always what loads first; animation is layered on
/// top of it for the few tiles that are on screen (see
/// `AnimatedThumbnailOverlay`), so [off] costs nothing and the others never
/// change how a thumbnail is cached.
enum AnimatedThumbnailMode {
  /// Every thumbnail stays a still frame (the default).
  off,

  /// GIFs play in place.
  gifs,

  /// GIFs play in place and videos cycle through a few frames of the clip.
  gifsAndVideos;

  bool get animatesGifs => this != off;
  bool get animatesVideos => this == gifsAndVideos;

  String toJson() => name;

  static AnimatedThumbnailMode fromJson(Object? value) {
    for (final mode in values) {
      if (mode.name == value) return mode;
    }
    return AnimatedThumbnailMode.off;
  }
}
