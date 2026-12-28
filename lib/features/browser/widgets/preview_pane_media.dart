import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/media_viewer_constants.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/background_playback_host.dart';
import 'package:vaultexplorer/features/browser/viewer/native_video_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/encrypted_image_widget.dart';
import 'package:vaultexplorer/features/browser/widgets/cover_thumbnail_support.dart';
import 'package:vaultexplorer/features/browser/widgets/preview_pane_playback.dart';

/// Full-resolution image for the desktop preview pane.
///
/// [EncryptedImageWidget] shows the cached thumbnail straight away and swaps in the full-resolution
/// decode (capped to the screen size) once it has loaded, so the pane is never blank and never stays blurry.
class PreviewPaneImage extends StatelessWidget {
  final MountedContainer container;
  final String filePath;
  final ThumbnailQuality quality;
  final ThumbnailCacheMode cacheMode;

  const PreviewPaneImage({
    super.key,
    required this.container,
    required this.filePath,
    required this.quality,
    required this.cacheMode,
  });

  @override
  Widget build(BuildContext context) => EncryptedImageWidget(
    key: ValueKey<String>('preview_img:${container.volId}:$filePath'),
    container: container,
    fileName: filePath,
    fit: BoxFit.contain,
    thumbnailQuality: quality,
    thumbnailCacheMode: cacheMode,
  );
}

/// Longest edge of the picture the pane renders for a video, and for a
/// document or book cover.
const int _videoPosterEdge = 1600;
const ThumbnailQuality _coverPosterQuality = ThumbnailQuality(
  quality: 92,
  size: ThumbnailQuality.maxManualSize,
);

/// A sharp, uncropped picture of a video or of a document / book cover.
///
/// The grid thumbnail is small and cropped to fill its tile, so it is only the
/// [placeholder] here: shown until the pane-sized picture arrives, and kept when
/// there is none. That picture stays in memory only, never in the thumbnail
/// cache on disk.
class PreviewPanePoster extends ConsumerStatefulWidget {
  final MountedContainer container;
  final String filePath;
  final Widget placeholder;

  const PreviewPanePoster({
    super.key,
    required this.container,
    required this.filePath,
    required this.placeholder,
  });

  @override
  ConsumerState<PreviewPanePoster> createState() => _PreviewPanePosterState();
}

class _PreviewPanePosterState extends ConsumerState<PreviewPanePoster> {
  final Completer<void> _ticket = Completer<void>();
  Timer? _debounce;
  Uint8List? _bytes;

  bool get _isVideo => MediaViewerConstants.isVideo(widget.filePath);

  PriorityTaskQueue get _limiter => _isVideo
      ? ThumbnailConcurrency.videoLimiter
      : coverLimiter(widget.filePath);

  @override
  void initState() {
    super.initState();
    // Arrowing quickly through a folder must not render every file passed over.
    _debounce = Timer(
      const Duration(milliseconds: 150),
      () => unawaited(_load()),
    );
  }

  Future<void> _load() async {
    final limiter = _limiter;
    try {
      await limiter.acquire(_ticket);
    } catch (_) {
      return; // Still queued when the selection moved on.
    }
    try {
      if (!mounted) return;
      final Uint8List? bytes;
      if (_isVideo) {
        bytes = await ref
            .read(vaultFileIoApiProvider)
            .getVideoThumbnail(
              widget.container,
              widget.filePath,
              targetSize: _videoPosterEdge,
              quality: _coverPosterQuality.jpegQuality,
            );
      } else {
        final cover = await loadCoverThumbnail(
          thumbnailCache: ref.read(thumbnailCacheServiceProvider),
          apis: readCoverApis(ref),
          container: widget.container,
          path: widget.filePath,
          mode: ThumbnailCacheMode.disabled,
          quality: _coverPosterQuality,
        );
        bytes = cover.bytes;
      }
      if (mounted && bytes != null && bytes.isNotEmpty) {
        setState(() => _bytes = bytes);
      }
    } catch (_) {
      // The placeholder stays.
    } finally {
      limiter.release(_ticket);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _limiter.cancel(_ticket);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) return widget.placeholder;
    return ColoredBox(
      color: _isVideo
          ? Colors.black
          : Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Image.memory(
        bytes,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => widget.placeholder,
      ),
    );
  }
}

/// Inline video player for the desktop preview pane.
///
/// Shows [poster] (the thumbnail) with a play button; nothing is opened until the user presses play, so
/// merely clicking through a folder of videos does not start a player for each one. Once started it plays
/// in place with a compact play/pause + seek bar, and the player is disposed when the selection changes.
///
/// The pop-out button hands the live player to [BackgroundPlaybackHost] as a floating-player session
/// (the app's in-app mini video player), so the video keeps playing, from where it is, after the
/// selection moves on. The pane then goes back to its poster.
class PreviewPaneVideo extends StatefulWidget implements PreviewPlayerTarget {
  @override
  final MountedContainer container;
  @override
  final String filePath;
  final Widget poster;

  /// The folder the file was selected in, and the thumbnail settings: carried into the floating
  /// player's session so that expanding it into the full viewer behaves as if it had been opened here.
  @override
  final String? startingFolder;
  @override
  final ThumbnailQuality quality;
  @override
  final ThumbnailCacheMode cacheMode;

  /// The workspace tab this pane is in: it shows the "playing" indicator while
  /// the preview plays, and after the video is popped out to the floating
  /// player.
  @override
  final TabId? tabId;

  const PreviewPaneVideo({
    super.key,
    required this.container,
    required this.filePath,
    required this.poster,
    required this.quality,
    required this.cacheMode,
    this.startingFolder,
    this.tabId,
  });

  @override
  State<PreviewPaneVideo> createState() => _PreviewPaneVideoState();
}

class _PreviewPaneVideoState extends State<PreviewPaneVideo>
    with PreviewPanePlayback<PreviewPaneVideo> {
  @override
  PreviewPlayerTarget get target => widget;

  @override
  bool get popsOutFloating => true;

  @override
  bool get canMute => true;

  @override
  Future<void> togglePlay(NativeVideoController controller) async {
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = previewController;
    if (controller == null) return _buildPoster(context);

    final value = controller.value;
    if (value.hasError) {
      return Stack(
        fit: StackFit.expand,
        children: [
          widget.poster,
          Center(
            child: Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
              size: 36,
            ),
          ),
        ],
      );
    }

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (value.isInitialized)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => togglePlay(controller),
              child: Center(
                child: AspectRatio(
                  aspectRatio: value.aspectRatio,
                  child: NativeVideoPlayerView(controller: controller),
                ),
              ),
            ),
          if (!value.isInitialized || value.isBuffering)
            const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildControls(context, controller),
          ),
          if (value.isInitialized)
            Positioned(top: 4, right: 4, child: buildPopOutButton(context.l10n.floatingPlayerTitle)),
        ],
      ),
    );
  }

  Widget _buildPoster(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.poster,
      Center(child: buildPlayButton()),
    ],
  );

  Widget _buildControls(BuildContext context, NativeVideoController controller) =>
      DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xB3000000)],
          ),
        ),
        child: buildTransport(controller),
      );
}
