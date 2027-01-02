import 'package:flutter/widgets.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:vaultexplorer/features/browser/viewer/desktop_video_backend.dart';

/// Renders a [DesktopVideoBackend]'s frames (the desktop counterpart of `NativeMedia3PlayerView`).
///
/// The viewer already sizes and fits the video itself (see `_buildVideoTexture` in the media player widget)
/// and draws its own controls and captions, so this only fills the box it is given: no media_kit controls,
/// no media_kit subtitle layer (captions arrive through `NativeVideoValue.captionText`).
///
/// The box has the video's own shape, so the texture is stretched to fill it. That is only right when the texture
/// has the video's shape too, and it does not always: media_kit's software renderer on Windows clamps the texture's
/// width to 1920 and its height to 1080 *independently*, so a 2160x4096 (or any portrait video taller than 1080
/// pixels) gets a 16:9 texture, inside which mpv draws the picture letterboxed. Stretching that whole texture into
/// the portrait box squashes the picture to a sliver. [textureContentFraction] finds the part of the texture that
/// holds the picture, and only that part is shown.
class DesktopVideoView extends StatelessWidget {
  const DesktopVideoView({super.key, required this.backend});

  final DesktopVideoBackend backend;

  /// The fraction of the texture's width and height that holds the picture, centred (mpv centres the picture and
  /// keeps its aspect ratio); (1, 1) when the texture already has the video's shape, or when either is not known.
  ///
  /// [texture] is the pixel size of the texture media_kit renders into, [video] the size the picture has on screen
  /// (see [DesktopVideoBackend.displaySize]). Pure, so it can be checked without a player.
  @visibleForTesting
  static Size textureContentFraction({required Size? texture, required Size video}) {
    const whole = Size(1, 1);
    if (texture == null || texture.width <= 0 || texture.height <= 0) return whole;
    if (video.width <= 0 || video.height <= 0) return whole;
    final textureAspect = texture.width / texture.height;
    final videoAspect = video.width / video.height;
    // Rounding of the texture's pixel size is not a mismatch; a stretch of this little cannot be seen.
    if ((textureAspect - videoAspect).abs() <= videoAspect * 0.01) return whole;
    return textureAspect > videoAspect
        ? Size(videoAspect / textureAspect, 1) // picture is narrower than the texture: bars left and right
        : Size(1, textureAspect / videoAspect); // picture is wider than the texture: bars above and below
  }

  @override
  Widget build(BuildContext context) {
    // The media_kit controller is created inside initialize(), after the widget may first be built.
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        backend,
        backend.rotationQuarterTurnsNotifier,
      ]),
      builder: (context, _) {
        final controller = backend.videoController;
        if (controller == null || backend.isDisposed) return const SizedBox.shrink();
        final quarterTurns = backend.rotationQuarterTurns;
        final videoSize = quarterTurns != 0 ? backend.unrotatedSize : backend.value.size;
        // The texture's real size changes when media_kit makes a new texture for a new video.
        return ValueListenableBuilder<Rect?>(
          valueListenable: controller.rect,
          builder: (context, rect, _) {
            final content = textureContentFraction(texture: rect?.size, video: videoSize);
            // One tree for every case (quarterTurns == 0 and a fraction of 1 change nothing), so the Video is
            // never remounted when rotation or crop changes. RotatedBox swaps constraints before LayoutBuilder, so
            // the Video is laid out at the unrotated shape matching the texture and rotated on the GPU.
            return SizedBox.expand(
              child: RotatedBox(
                quarterTurns: quarterTurns,
                child: ClipRect(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth / content.width;
                      final height = constraints.maxHeight / content.height;
                      return OverflowBox(
                        minWidth: width,
                        maxWidth: width,
                        minHeight: height,
                        maxHeight: height,
                        child: Video(
                          controller: controller,
                          controls: NoVideoControls,
                          fit: BoxFit.fill,
                          fill: const Color(0x00000000),
                          pauseUponEnteringBackgroundMode: false,
                          subtitleViewConfiguration: const SubtitleViewConfiguration(visible: false),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
