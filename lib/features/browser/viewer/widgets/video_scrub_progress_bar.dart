import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/scrub_preview_style.dart';
import 'package:vaultexplorer/features/browser/viewer/models/ab_loop_state.dart';
import 'package:vaultexplorer/features/browser/viewer/native_video_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/video_playback_manager.dart';
import 'package:vaultexplorer/features/browser/viewer/video_scrub_preview_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/media_player_widget.dart'
    show VideoPlaybackProgress;

/// Inset of the [Slider]'s track on each side: the larger of its overlay and
/// thumb radius. The thumb, the preview bubble, the A-B marks and mouse
/// hovering all have to agree on it.
const double _trackInset = 14;

/// How long the mouse has to be on the bar before a decode session is opened,
/// so that crossing it on the way to a button costs nothing.
const Duration _hoverOpenDelay = Duration(milliseconds: 80);

Duration _positionAt(double value, Duration duration) {
  final ms = duration.inMilliseconds;
  return Duration(milliseconds: (value * ms).round().clamp(0, ms));
}

/// The video seekbar row (position label / slider / duration label), plus
/// a preview of the frame under the thumb while scrubbing and, with the mini
/// box on desktop, under the hovering mouse.
///
/// What that preview looks like depends on [previewStyle]:
///  - [ScrubPreviewStyle.miniBox]: a small thumbnail floating above the
///    thumb, drawn right here by [_ScrubPreviewBubble].
///  - [ScrubPreviewStyle.fullscreen]: the frame covers the whole video
///    area. That can't be drawn from inside this 32px-tall row, so the
///    active [VideoScrubPreviewController] is published to [previewHost]
///    and `VideoScrubFullscreenLayer` (in the viewer's top-level stack)
///    does the drawing.
///
/// Split out of `MediaViewerBottomControls` (which stays a
/// [StatelessWidget]) because showing either preview needs state of its
/// own: one [VideoScrubPreviewController] lasts for a drag gesture, or for
/// as long as the mouse stays on the bar (drags made meanwhile reuse it).
class VideoScrubProgressBar extends StatefulWidget {
  final VideoPlaybackManager playbackManager;
  final ValueNotifier<VideoPlaybackProgress> videoProgressNotifier;

  /// The A-B repeat section to mark on the track (nothing is drawn while it
  /// is empty).
  final ValueListenable<AbLoopState> abLoopNotifier;
  final ValueChanged<bool> onShowUIChanged;
  final VoidCallback onStartHideTimer;
  final ScrubPreviewStyle previewStyle;
  final VideoScrubPreviewHost previewHost;

  const VideoScrubProgressBar({
    super.key,
    required this.playbackManager,
    required this.videoProgressNotifier,
    required this.abLoopNotifier,
    required this.onShowUIChanged,
    required this.onStartHideTimer,
    required this.previewStyle,
    required this.previewHost,
  });

  @override
  State<VideoScrubProgressBar> createState() => _VideoScrubProgressBarState();
}

class _VideoScrubProgressBarState extends State<VideoScrubProgressBar> {
  VideoScrubPreviewController? _preview;

  /// The player [_preview] was opened on; it decodes that video only.
  NativeVideoController? _previewPlayer;

  /// Latest position a frame was wanted for, so that a session which is still
  /// opening can fetch it once it is ready.
  Duration? _previewTarget;

  /// Slider value under the mouse, or null while it is not over the bar. Only
  /// the preview bubble listens, so mouse moves rebuild nothing else.
  final ValueNotifier<double?> _hover = ValueNotifier<double?>(null);
  Timer? _hoverTimer;

  /// Set from this slider's drag start to its drag end.
  bool _scrubbing = false;

  /// Also asks the notifier: a file change mid-drag resets it, and the slider
  /// then never reports the end of the drag.
  bool get _dragging =>
      _scrubbing && widget.videoProgressNotifier.value.isDragging;

  @override
  void dispose() {
    _hoverTimer?.cancel();
    _preview?.dispose();
    _hover.dispose();
    super.dispose();
  }

  bool get _isFullscreen => widget.previewStyle == ScrubPreviewStyle.fullscreen;

  /// Width / height of the frame being previewed. Uses the player's own
  /// video size, which Media3 reports already turned upright on API 21+,
  /// the same orientation the native scrub frames are decoded in. Falls
  /// back to 16:9 (the old fixed box) while the size is still unknown.
  double _previewAspectRatio() {
    final size = widget.playbackManager.activeController?.value.size;
    if (size == null || size.width <= 0 || size.height <= 0) return 16 / 9;
    return size.width / size.height;
  }

  /// Keeps a drag inside the A-B section: nothing before A once A is marked,
  /// nothing past B once B is too.
  double _clampToLoop(double value, Duration duration) {
    final loop = widget.abLoopNotifier.value;
    final a = loop.a;
    if (a == null || duration <= Duration.zero) return value;
    final ms = duration.inMilliseconds;
    final lower = a.inMilliseconds / ms;
    final b = loop.b;
    final upper = b == null ? 1.0 : b.inMilliseconds / ms;
    return math.min(math.max(value, lower), upper);
  }

  /// Opens a decode session on the current video, or keeps the one already
  /// open: a drag that starts under a hovering mouse carries on with its
  /// session and frame cache.
  void _openPreview() {
    _hoverTimer?.cancel();
    _hoverTimer = null;
    final player = widget.playbackManager.activeController;
    if (_preview != null) {
      if (identical(_previewPlayer, player)) return;
      _closePreview();
    }
    final preview = VideoScrubPreviewController.forStyle(
      player,
      widget.previewStyle,
      videoDuration: widget.videoProgressNotifier.value.duration,
    );
    _preview = preview;
    _previewPlayer = player;
    unawaited(preview.begin().then((_) {
      // begin() completing can outlive the drag or hover (a very quick
      // tap-and-release); act only if this is still the active session and
      // the widget is still mounted, so the preview can appear once
      // availability is known instead of never showing up because the
      // very first onChanged tick raced ahead of it.
      if (!mounted || _preview != preview) return;
      // Fullscreen: hand the session to the layer, but only once the
      // native side has confirmed it can decode this video. Done here, in
      // an async callback, rather than in build()/dispose() -- notifying
      // the layer while the framework has the widget tree locked would
      // assert.
      if (_isFullscreen && preview.available) {
        widget.previewHost.value = preview;
      }
      // The pointer may be resting, so fetch the frame it is already on.
      final target = _previewTarget;
      if (target != null) preview.requestFrame(target);
      setState(() {});
    }));
  }

  void _closePreview() {
    _hoverTimer?.cancel();
    _hoverTimer = null;
    final preview = _preview;
    _preview = null;
    _previewPlayer = null;
    if (preview == null) return;
    unawaited(preview.end());
    _releaseFromHost(preview);
  }

  void _beginScrub(Duration position) {
    _scrubbing = true;
    _previewTarget = position;
    _openPreview();
  }

  void _updateScrub(Duration position) {
    _previewTarget = position;
    _preview?.requestFrame(position);
  }

  void _endScrub(double value) {
    _scrubbing = false;
    // onChangeEnd resolves after awaiting a seek, so this bar (and the
    // screen that owns the host) may already be gone by now; dispose() has
    // closed the session in that case.
    if (!mounted) return;
    if (!_isFullscreen && _hover.value != null) {
      // The mouse is still on the bar: carry on as a hover where it let go.
      _hover.value = value;
    } else {
      _closePreview();
    }
  }

  /// The slider value a click at [dx] would pick, mirroring [Slider]'s own
  /// mapping.
  double _valueAt(double dx, double width, TextDirection direction) {
    final usable = width - _trackInset * 2;
    if (usable <= 0) return 0;
    final value = ((dx - _trackInset) / usable).clamp(0.0, 1.0);
    return direction == TextDirection.rtl ? 1 - value : value;
  }

  void _onHover(double value, Duration duration) {
    _hover.value = value;
    if (_dragging) return; // The drag asks for its own frames.
    final target = _positionAt(value, duration);
    _previewTarget = target;
    final preview = _preview;
    if (preview != null &&
        identical(_previewPlayer, widget.playbackManager.activeController)) {
      preview.requestFrame(target);
    } else {
      _hoverTimer ??= Timer(_hoverOpenDelay, _openPreview);
    }
  }

  void _onHoverExit() {
    _hoverTimer?.cancel();
    _hoverTimer = null;
    _hover.value = null;
    if (!_dragging) _closePreview();
  }

  void _releaseFromHost(VideoScrubPreviewController preview) {
    if (widget.previewHost.value == preview) widget.previewHost.value = null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return SizedBox(
      height: 32,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: cs.primary,
          inactiveTrackColor: Colors.white24,
          trackHeight: 3,
          thumbColor: cs.primary,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: const RoundSliderOverlayShape(
            overlayRadius: _trackInset,
          ),
          trackShape: const RectangularSliderTrackShape(),
        ),
        child: ValueListenableBuilder<VideoPlaybackProgress>(
          valueListenable: widget.videoProgressNotifier,
          builder: (context, progress, child) {
            final positionStr = formatClockDuration(progress.position);
            final durationStr = formatClockDuration(progress.duration);
            final bool hasValidDuration = progress.duration.inMilliseconds > 0;

            return Row(
              children: [
                Text(
                  positionStr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final preview = _preview;
                      final direction = Directionality.of(context);
                      final hoverEnabled = !_isFullscreen &&
                          hasValidDuration &&
                          PlatformFeatures.isDesktop;
                      void hover(PointerEvent event) => _onHover(
                            _clampToLoop(
                              _valueAt(
                                event.localPosition.dx,
                                constraints.maxWidth,
                                direction,
                              ),
                              progress.duration,
                            ),
                            progress.duration,
                          );
                      // Always in the tree, so that turning hovering on or off
                      // never remounts the slider.
                      return MouseRegion(
                        onEnter: hoverEnabled ? hover : null,
                        onHover: hoverEnabled ? hover : null,
                        onExit: (_) => _onHoverExit(),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.centerLeft,
                          children: [
                            // Under the slider, so its thumb stays on top of
                            // the section's highlight.
                            Positioned.fill(
                              child: IgnorePointer(
                                child: ValueListenableBuilder<AbLoopState>(
                                  valueListenable: widget.abLoopNotifier,
                                  builder: (context, loop, _) => CustomPaint(
                                    painter: _AbLoopPainter(
                                      loop: loop,
                                      duration: progress.duration,
                                      color: cs.tertiary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Slider(
                              value: progress.sliderValue.clamp(0.0, 1.0),
                              onChangeStart: hasValidDuration
                                  ? (value) {
                                      widget.onShowUIChanged(true);
                                      widget.videoProgressNotifier.value =
                                          progress.copyWith(isDragging: true);
                                      _beginScrub(progress.position);
                                    }
                                  : null,
                              onChanged: hasValidDuration
                                  ? (rawValue) {
                                      final value = _clampToLoop(
                                        rawValue,
                                        progress.duration,
                                      );
                                      widget.onShowUIChanged(true);
                                      final target =
                                          _positionAt(value, progress.duration);
                                      widget.videoProgressNotifier.value = progress.copyWith(
                                        isDragging: true,
                                        sliderValue: value,
                                        position: target,
                                      );
                                      _updateScrub(target);
                                    }
                                  : null,
                              onChangeEnd: hasValidDuration
                                  ? (rawValue) async {
                                      final value = _clampToLoop(
                                        rawValue,
                                        progress.duration,
                                      );
                                      final controller = widget.playbackManager.activeController;
                                      final targetDuration =
                                          _positionAt(value, progress.duration);
                                      if (controller != null && controller.value.isInitialized) {
                                        try {
                                          await controller.seekTo(targetDuration);
                                        } catch (e) {
                                          VeLog.w('VideoScrubProgressBar', 'Scrubber seekTo failed', e);
                                        }
                                      }
                                      widget.videoProgressNotifier.value = progress.copyWith(
                                        position: targetDuration,
                                        sliderValue: value.clamp(0.0, 1.0),
                                        isDragging: false,
                                      );
                                      _endScrub(value);
                                      widget.onStartHideTimer();
                                    }
                                  : null,
                            ),
                            if (!_isFullscreen &&
                                hasValidDuration &&
                                preview != null &&
                                preview.available &&
                                identical(
                                  _previewPlayer,
                                  widget.playbackManager.activeController,
                                ))
                              ValueListenableBuilder<double?>(
                                valueListenable: _hover,
                                builder: (context, hovered, _) {
                                  final value =
                                      _dragging ? progress.sliderValue : hovered;
                                  if (value == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return _ScrubPreviewBubble(
                                    trackWidth: constraints.maxWidth,
                                    sliderValue: value,
                                    textDirection: direction,
                                    label: formatClockDuration(
                                      _positionAt(value, progress.duration),
                                    ),
                                    preview: preview,
                                    aspectRatio: _previewAspectRatio(),
                                  );
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Text(
                  durationStr,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Size of the mini-box thumbnail for frames of [aspectRatio] (width / height).
///
/// Fits the frame inside a 144x144 square so nothing is cropped: a 16:9 video
/// gets the original 144x81 box, a 9:16 one gets 81x144. Extreme ratios are
/// clamped to 1:2 .. 5:2 so the box never gets so narrow the timestamp label
/// doesn't fit; those (rare) frames are cropped slightly instead.
Size scrubMiniBoxSize(double aspectRatio) {
  const maxEdge = 144.0;
  final ratio = aspectRatio.isFinite && aspectRatio > 0
      ? aspectRatio.clamp(0.5, 2.5).toDouble()
      : 16 / 9;
  return ratio >= 1 ? Size(maxEdge, maxEdge / ratio) : Size(maxEdge * ratio, maxEdge);
}

/// The floating thumbnail + timestamp shown above the slider thumb.
///
/// The box takes the shape of the video ([scrubMiniBoxSize]) rather than
/// being a fixed 16:9, so portrait clips aren't cropped to a thin band.
///
/// Positioned using the exact geometry Flutter's own [Slider] uses for
/// this widget's configuration: the track (and so the thumb's travel range)
/// is inset by [_trackInset] on each side, so the thumb's center sits at
/// `_trackInset + (trackWidth - 2 * _trackInset) * sliderValue`. [Stack]
/// clips by default, so the [VideoScrubProgressBar] above wraps this in
/// `clipBehavior: Clip.none` -- otherwise this bubble, which deliberately
/// extends above the 32px-tall seekbar row, would be cut off at its top.
class _ScrubPreviewBubble extends StatelessWidget {
  static const double _labelHeight = 20;
  static const double _gapAboveTrack = 12;
  static const double _rowHeight = 32;

  final double trackWidth;
  final double sliderValue;
  final TextDirection textDirection;
  final String label;
  final VideoScrubPreviewController preview;

  /// Width / height of the frames being previewed.
  final double aspectRatio;

  const _ScrubPreviewBubble({
    required this.trackWidth,
    required this.sliderValue,
    required this.textDirection,
    required this.label,
    required this.preview,
    required this.aspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final value = sliderValue.clamp(0.0, 1.0);
    final visual = textDirection == TextDirection.rtl ? 1 - value : value;
    final usableWidth = (trackWidth - _trackInset * 2).clamp(0.0, double.infinity);
    final thumbX = _trackInset + usableWidth * visual;
    final box = scrubMiniBoxSize(aspectRatio);
    final maxLeft = (trackWidth - box.width).clamp(0.0, double.infinity);
    final left = (thumbX - box.width / 2).clamp(0.0, maxLeft);

    return Positioned(
      left: left,
      bottom: _rowHeight + _gapAboveTrack,
      child: IgnorePointer(
        child: Container(
          width: box.width,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: box.width,
                height: box.height,
                child: ValueListenableBuilder<Uint8List?>(
                  valueListenable: preview.frameNotifier,
                  builder: (context, bytes, _) {
                    if (bytes == null) {
                      return const ColoredBox(color: Colors.black54);
                    }
                    return Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      width: box.width,
                      height: box.height,
                    );
                  },
                ),
              ),
              SizedBox(
                height: _labelHeight,
                child: Center(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marks the A-B repeat section on the seekbar: a band over the track
/// between the two ends, and a short tick at each end.
///
/// Uses the same geometry as [_ScrubPreviewBubble] (the [Slider]'s track and
/// thumb travel are inset by [_trackInset] on both sides) so the ticks sit
/// exactly where the thumb is when playback is at A or B.
class _AbLoopPainter extends CustomPainter {
  static const double _bandHeight = 6;
  static const double _tickWidth = 3;
  static const double _tickHeight = 16;

  final AbLoopState loop;
  final Duration duration;
  final Color color;

  const _AbLoopPainter({
    required this.loop,
    required this.duration,
    required this.color,
  });

  double _xFor(Duration position, double width) {
    final usable = (width - _trackInset * 2).clamp(0.0, double.infinity);
    final fraction =
        (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
    return _trackInset + usable * fraction;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final a = loop.a;
    if (a == null || duration <= Duration.zero) return;

    final centerY = size.height / 2;
    final startX = _xFor(a, size.width);
    final b = loop.b;
    final endX = b == null ? null : _xFor(b, size.width);

    if (endX != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            startX,
            centerY - _bandHeight / 2,
            endX,
            centerY + _bandHeight / 2,
          ),
          const Radius.circular(_bandHeight / 2),
        ),
        Paint()..color = color.withValues(alpha: 0.55),
      );
    }

    final tickPaint = Paint()..color = color;
    void tick(double x) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, centerY),
            width: _tickWidth,
            height: _tickHeight,
          ),
          const Radius.circular(_tickWidth / 2),
        ),
        tickPaint,
      );
    }

    tick(startX);
    if (endX != null) tick(endX);
  }

  @override
  bool shouldRepaint(_AbLoopPainter old) =>
      old.loop != loop || old.duration != duration || old.color != color;
}
