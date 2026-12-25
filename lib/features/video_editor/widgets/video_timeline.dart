import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/video_editor/widgets/timeline_common.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';

import '../models/edit_segment.dart';
import '../models/video_edit_math.dart';

/// One thumbnail entry in the timeline filmstrip.
typedef FilmstripEntry = ({int timeUs, ui.Image image});

enum _DragMode { none, scrub, zoom, dragStartHandle, dragEndHandle }

/// The editor's timeline: a time ruler, filmstrip, segments, keyframe ticks,
/// draggable handles, and playhead.
///
/// Painting is split into two independent layers:
/// - [_TimelineBackgroundPainter]: ruler, track, filmstrip, segments, keyframes,
///   and snapped export bars. Repaints ONLY when bounds, segments, or zoom change.
/// - [TimelinePlayheadPainter]: playhead needle. Repaints at video playback rate without
///   touching the background or re-building ruler TextPainters.
class VideoTimeline extends StatefulWidget {
  const VideoTimeline({
    super.key,
    required this.durationUs,
    required this.segments,
    required this.selectedId,
    required this.mode,
    required this.keyframes,
    required this.snappedExportRanges,
    required this.playheadUs,
    required this.onScrubStart,
    required this.onScrub,
    required this.onScrubEnd,
    required this.onTapAt,
    this.filmstripFrames,
    this.onHandleDragStart,
    this.onHandleDragUpdate,
    this.onHandleDragEnd,
  });

  final int durationUs;
  final List<EditSegment> segments;
  final String? selectedId;
  final VideoEditMode mode;
  final List<int> keyframes;

  /// Exactly what the cutter will export after keyframe snapping.
  /// Used to draw the thin export bars under the track (correct in all modes).
  final List<TimeRange> snappedExportRanges;
  final ValueListenable<int> playheadUs;

  final VoidCallback onScrubStart;
  final ValueChanged<int> onScrub;
  final VoidCallback onScrubEnd;
  final ValueChanged<int> onTapAt;

  final List<FilmstripEntry>? filmstripFrames;
  final VoidCallback? onHandleDragStart;
  final void Function(bool isStart, int us)? onHandleDragUpdate;
  final VoidCallback? onHandleDragEnd;

  EditSegment? get selected {
    if (selectedId == null) return null;
    final i = segments.indexWhere((s) => s.id == selectedId);
    return i < 0 ? null : segments[i];
  }

  @override
  State<VideoTimeline> createState() => VideoTimelineState();
}

class VideoTimelineState extends State<VideoTimeline>
    with TimelineViewport<VideoTimeline> {
  static const double _rulerHeight = 20;
  static const double _trackHeight = 44;
  static const double _height = 84;


  // Gesture bookkeeping.
  _DragMode _dragMode = _DragMode.none;
  bool _scrubbing = false;
  bool _multiTouch = false;
  int _gestureSpanUs = 0;
  int _focalUs = 0;
  int? _lastHapticKeyframe;

  @override
  int get durationUs => widget.durationUs;

  @override
  ValueListenable<int> playheadOf(VideoTimeline widget) => widget.playheadUs;

  // ── Gestures ───────────────────────────────────────────────────────────

  void _onScaleStart(ScaleStartDetails d) {
    gestureActive = true;
    _multiTouch = d.pointerCount > 1;
    _gestureSpanUs = viewSpanUs;
    _focalUs = xToUs(d.localFocalPoint.dx);
    _lastHapticKeyframe = null;

    if (_multiTouch) {
      _dragMode = _DragMode.zoom;
      return;
    }

    // Check if user grabbed a handle of the selected segment
    final selected = widget.selected;
    if (selected != null) {
      const handleHitSlop = 24.0;
      final x0 = (selected.startUs - viewStartUs) / viewSpanUs * viewWidth;
      final x1 = (selected.endUs - viewStartUs) / viewSpanUs * viewWidth;
      final touchX = d.localFocalPoint.dx;
      final touchY = d.localFocalPoint.dy;
      const trackTop = _rulerHeight + 4;
      final inTrackY = touchY >= trackTop - 12 && touchY <= trackTop + _trackHeight + 12;

      if (inTrackY && (touchX - x0).abs() <= handleHitSlop) {
        _dragMode = _DragMode.dragStartHandle;
        widget.onHandleDragStart?.call();
        HapticFeedback.selectionClick();
        return;
      } else if (inTrackY && (touchX - x1).abs() <= handleHitSlop) {
        _dragMode = _DragMode.dragEndHandle;
        widget.onHandleDragStart?.call();
        HapticFeedback.selectionClick();
        return;
      }
    }

    _dragMode = _DragMode.scrub;
    _scrubbing = true;
    widget.onScrubStart();
    widget.onScrub(clampUs(_focalUs));
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (d.pointerCount > 1) {
      if (_scrubbing) {
        _scrubbing = false;
        widget.onScrubEnd();
      }
      _dragMode = _DragMode.zoom;
      _multiTouch = true;
      final scale = d.scale <= 0 ? 1.0 : d.scale;
      final span = (_gestureSpanUs / scale).round().clamp(minSpanUs, fullSpanUs).toInt();
      final start = (_focalUs - (d.localFocalPoint.dx / viewWidth) * span).round();
      setState(() {
        viewSpanUs = span;
        viewStartUs = clampStart(start, span);
      });
      return;
    }

    if (_dragMode == _DragMode.dragStartHandle || _dragMode == _DragMode.dragEndHandle) {
      final isStart = _dragMode == _DragMode.dragStartHandle;
      final rawUs = clampUs(xToUs(d.localFocalPoint.dx));
      var snappedUs = rawUs;
      if (widget.keyframes.isNotEmpty) {
        final kf = nearestKeyframe(widget.keyframes, rawUs);
        if (kf != null) {
          final kfX = (kf - viewStartUs) / viewSpanUs * viewWidth;
          if ((d.localFocalPoint.dx - kfX).abs() <= 16.0) {
            snappedUs = kf;
          }
        }
      }
      if (snappedUs != _lastHapticKeyframe && widget.keyframes.contains(snappedUs)) {
        _lastHapticKeyframe = snappedUs;
        HapticFeedback.selectionClick();
      }
      widget.onHandleDragUpdate?.call(isStart, snappedUs);
      widget.onScrub(snappedUs);
      return;
    }

    if (_scrubbing) {
      widget.onScrub(clampUs(xToUs(d.localFocalPoint.dx)));
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    if (_dragMode == _DragMode.dragStartHandle || _dragMode == _DragMode.dragEndHandle) {
      widget.onHandleDragEnd?.call();
    } else if (_scrubbing) {
      _scrubbing = false;
      widget.onScrubEnd();
    }
    _dragMode = _DragMode.none;
    _multiTouch = false;
    gestureActive = false;
    _lastHapticKeyframe = null;
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final segmentColor = widget.mode == VideoEditMode.keep ? cs.primary : cs.error;
    final style = context.typography.labelSmall?.copyWith(color: cs.onSurfaceVariant) ??
        TextStyle(fontSize: 10, color: cs.onSurfaceVariant);

    return Semantics(
      label: context.l10n.videoEditorTimelineLabel,
      value: '${formatTimecode(widget.playheadUs.value)} / ${formatTimecode(widget.durationUs)}',
      onIncrease: () => widget.onScrub(clampUs(widget.playheadUs.value + 1000000)),
      onDecrease: () => widget.onScrub(clampUs(widget.playheadUs.value - 1000000)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          viewWidth = math.max(1, constraints.maxWidth);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => widget.onTapAt(clampUs(xToUs(d.localPosition.dx))),
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            onScaleEnd: _onScaleEnd,
            child: Stack(
              children: [
                // Layer 1: Background, filmstrip, track, segments, handles, keyframes, ruler, export bars
                CustomPaint(
                  size: Size(viewWidth, _height),
                  painter: _TimelineBackgroundPainter(
                    durationUs: widget.durationUs,
                    viewStartUs: viewStartUs,
                    viewSpanUs: viewSpanUs,
                    segments: widget.segments,
                    selectedId: widget.selectedId,
                    mode: widget.mode,
                    keyframes: widget.keyframes,
                    snappedExportRanges: widget.snappedExportRanges,
                    filmstripFrames: widget.filmstripFrames,
                    trackColor: cs.surfaceContainerHighest,
                    segmentColor: segmentColor,
                    snapColor: cs.tertiary,
                    tickColor: cs.outline,
                    labelStyle: style,
                  ),
                ),
                // Layer 2: Fast playhead needle (only repaints playhead)
                ValueListenableBuilder<int>(
                  valueListenable: widget.playheadUs,
                  builder: (context, playhead, _) => CustomPaint(
                    size: Size(viewWidth, _height),
                    painter: TimelinePlayheadPainter(
                      rulerHeight: _rulerHeight,
                      trackHeight: _trackHeight,
                      viewStartUs: viewStartUs,
                      viewSpanUs: viewSpanUs,
                      playheadUs: playhead,
                      playheadColor: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Static / background layer of the timeline.
/// Does NOT depend on playheadUs, so it is never re-rendered during playback.
class _TimelineBackgroundPainter extends CustomPainter {
  _TimelineBackgroundPainter({
    required this.durationUs,
    required this.viewStartUs,
    required this.viewSpanUs,
    required this.segments,
    required this.selectedId,
    required this.mode,
    required this.keyframes,
    required this.snappedExportRanges,
    required this.filmstripFrames,
    required this.trackColor,
    required this.segmentColor,
    required this.snapColor,
    required this.tickColor,
    required this.labelStyle,
  });

  final int durationUs;
  final int viewStartUs;
  final int viewSpanUs;
  final List<EditSegment> segments;
  final String? selectedId;
  final VideoEditMode mode;
  final List<int> keyframes;
  final List<TimeRange> snappedExportRanges;
  final List<FilmstripEntry>? filmstripFrames;
  final Color trackColor;
  final Color segmentColor;
  final Color snapColor;
  final Color tickColor;
  final TextStyle labelStyle;

  double _x(int us, double width) => (us - viewStartUs) / viewSpanUs * width;

  int _lowerBound(int t) {
    var lo = 0;
    var hi = keyframes.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (keyframes[mid] < t) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const rulerH = VideoTimelineState._rulerHeight;
    const trackH = VideoTimelineState._trackHeight;
    const trackTop = rulerH + 4;
    final w = size.width;

    paintTimelineRuler(
      canvas,
      w,
      viewStartUs: viewStartUs,
      viewSpanUs: viewSpanUs,
      durationUs: durationUs,
      tickColor: tickColor,
      labelStyle: labelStyle,
    );

    // Track rounded rect & filmstrip clipping
    final trackRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, trackTop, w, trackH),
      const Radius.circular(8),
    );

    canvas.save();
    canvas.clipRRect(trackRRect);

    // Base track
    canvas.drawRRect(trackRRect, Paint()..color = trackColor);

    // Filmstrip frames — cover-fit: each thumbnail keeps its natural aspect
    // ratio (cropped to fill the track height) so zooming in reveals more of
    // the frame instead of stretching it.
    if (filmstripFrames != null && filmstripFrames!.isNotEmpty) {
      final frames = filmstripFrames!;
      final paint = Paint()..filterQuality = FilterQuality.low;
      for (var i = 0; i < frames.length; i++) {
        final frame = frames[i];
        final nextUs = (i < frames.length - 1) ? frames[i + 1].timeUs : durationUs;
        final xStart = _x(frame.timeUs, w);
        final xEnd = _x(nextUs, w);
        if (xEnd < 0 || xStart > w) continue;
        final dstW = math.max(xEnd - xStart, 1.0);

        final imgW = frame.image.width.toDouble();
        final imgH = frame.image.height.toDouble();
        // The natural width the thumbnail would occupy at trackH height.
        final fitW = imgW * (trackH / imgH);

        if (dstW <= fitW) {
          // Destination is narrower than (or equal to) the natural fit:
          // centre-crop the source horizontally.
          final srcCropW = imgW * (dstW / fitW);
          final srcX = (imgW - srcCropW) / 2;
          final src = Rect.fromLTWH(srcX, 0, srcCropW, imgH);
          final dst = Rect.fromLTRB(xStart, trackTop, xStart + dstW, trackTop + trackH);
          canvas.drawImageRect(frame.image, src, dst, paint);
        } else {
          // Zoomed so far that this frame's span is wider than the natural
          // fit: tile the same cover-fitted thumbnail across the span.
          var tileX = xStart;
          while (tileX < xEnd) {
            final tileEnd = math.min(tileX + fitW, xEnd);
            final tileW = tileEnd - tileX;
            final srcCropW = imgW * (tileW / fitW);
            final tileSrc = Rect.fromLTWH(0, 0, srcCropW, imgH);
            final tileDst = Rect.fromLTRB(tileX, trackTop, tileEnd, trackTop + trackH);
            canvas.drawImageRect(frame.image, tileSrc, tileDst, paint);
            tileX += fitW;
          }
        }
      }
    }

    // Shading for removed sections / gaps
    paintTimelineRemovedSections(
      canvas,
      w,
      trackTop,
      trackH,
      segments: segments,
      mode: mode,
      durationUs: durationUs,
      viewStartUs: viewStartUs,
      viewSpanUs: viewSpanUs,
    );

    // Kept segments overlay (tinted)
    for (final s in segments) {
      final x0 = _x(s.startUs, w);
      final x1 = _x(s.endUs, w);
      if (x1 < 0 || x0 > w) continue;
      final isSelected = s.id == selectedId;
      final rect = Rect.fromLTRB(math.max(x0, 0.0), trackTop, math.min(x1, w), trackTop + trackH);
      canvas.drawRect(
        rect,
        Paint()..color = segmentColor.withValues(alpha: isSelected ? 0.35 : 0.18),
      );
    }

    canvas.restore();

    // Selected segment border and handles (outside the clip so they can overhang).
    for (final s in segments) {
      if (s.id != selectedId) continue;
      final x0 = _x(s.startUs, w);
      final x1 = _x(s.endUs, w);
      if (x1 < 0 || x0 > w) continue;
      paintTimelineSelection(canvas, w, trackTop, trackH, x0: x0, x1: x1, color: segmentColor);
    }

    // Keyframe ticks
    if (keyframes.isNotEmpty) {
      final lo = _lowerBound(viewStartUs);
      final hi = _lowerBound(viewStartUs + viewSpanUs + 1);
      final count = hi - lo;
      if (count > 0 && w / count >= 4) {
        final tick = Paint()
          ..color = tickColor.withValues(alpha: 0.8)
          ..strokeWidth = 1;
        for (var i = lo; i < hi; i++) {
          final x = _x(keyframes[i], w);
          canvas.drawLine(
            Offset(x, trackTop + trackH - 9),
            Offset(x, trackTop + trackH),
            tick,
          );
        }
      }
    }

    // What will really be exported (snapped to keyframes), as thin bars under the track.
    // Uses snappedExportRanges directly so it is 100% correct in both Keep and Cut-out modes!
    if (keyframes.isNotEmpty && snappedExportRanges.isNotEmpty) {
      final snapPaint = Paint()..color = snapColor;
      for (final r in snappedExportRanges) {
        final x0 = math.max(_x(r.startUs, w), 0.0);
        final x1 = math.min(_x(r.endUs, w), w);
        if (x1 <= x0) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(x0, trackTop + trackH + 3, x1, trackTop + trackH + 6),
            const Radius.circular(1.5),
          ),
          snapPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TimelineBackgroundPainter old) =>
      old.viewStartUs != viewStartUs ||
      old.viewSpanUs != viewSpanUs ||
      old.selectedId != selectedId ||
      old.mode != mode ||
      old.segmentColor != segmentColor ||
      !identical(old.segments, segments) ||
      !identical(old.snappedExportRanges, snappedExportRanges) ||
      !identical(old.filmstripFrames, filmstripFrames) ||
      !identical(old.keyframes, keyframes);
}
