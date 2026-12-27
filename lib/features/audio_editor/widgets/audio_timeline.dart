import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/video_editor/widgets/timeline_common.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/features/video_editor/models/edit_segment.dart';
import 'package:vaultexplorer/features/video_editor/models/video_edit_math.dart';

import '../models/audio_waveform.dart';

enum _DragMode { none, scrub, zoom, dragStartHandle, dragEndHandle }

/// The audio editor's timeline: a time ruler, the waveform, the segments,
/// draggable handles and the playhead. The video timeline's sibling -- same
/// gestures (drag to scrub, pinch to zoom, drag a selected segment's edge to
/// trim it) with the waveform in place of the filmstrip, and without keyframe
/// snapping because audio can be cut anywhere.
///
/// Painting is split into two layers so playback never repaints the waveform:
/// - [_TimelineBackgroundPainter]: ruler, waveform, segments, handles. Repaints
///   only when bounds, segments, waveform or zoom change.
/// - [TimelinePlayheadPainter]: the playhead needle, repainted at playback rate.
class AudioTimeline extends StatefulWidget {
  const AudioTimeline({
    super.key,
    required this.durationUs,
    required this.segments,
    required this.selectedId,
    required this.mode,
    required this.playheadUs,
    required this.onScrubStart,
    required this.onScrub,
    required this.onScrubEnd,
    required this.onTapAt,
    this.waveform,
    this.onHandleDragStart,
    this.onHandleDragUpdate,
    this.onHandleDragEnd,
  });

  final int durationUs;
  final List<EditSegment> segments;
  final String? selectedId;
  final VideoEditMode mode;
  final ValueListenable<int> playheadUs;

  /// Null until the first part of the native decode arrives; the track shows a
  /// flat centre line. While a long file is still being decoded this grows from
  /// the left (see [AudioWaveform.filledPeaks]).
  final AudioWaveform? waveform;

  final VoidCallback onScrubStart;
  final ValueChanged<int> onScrub;
  final VoidCallback onScrubEnd;
  final ValueChanged<int> onTapAt;

  final VoidCallback? onHandleDragStart;
  final void Function(bool isStart, int us)? onHandleDragUpdate;
  final VoidCallback? onHandleDragEnd;

  EditSegment? get selected {
    if (selectedId == null) return null;
    final i = segments.indexWhere((s) => s.id == selectedId);
    return i < 0 ? null : segments[i];
  }

  @override
  State<AudioTimeline> createState() => AudioTimelineState();
}

class AudioTimelineState extends State<AudioTimeline>
    with TimelineViewport<AudioTimeline> {
  static const double _rulerHeight = 20;
  static const double _trackHeight = 96;
  static const double _height = 124;


  _DragMode _dragMode = _DragMode.none;
  bool _scrubbing = false;
  int _gestureSpanUs = 0;
  int _focalUs = 0;

  @override
  int get durationUs => widget.durationUs;

  @override
  ValueListenable<int> playheadOf(AudioTimeline widget) => widget.playheadUs;

  // ── Gestures ───────────────────────────────────────────────────────────

  void _onScaleStart(ScaleStartDetails d) {
    gestureActive = true;
    _gestureSpanUs = viewSpanUs;
    _focalUs = xToUs(d.localFocalPoint.dx);

    if (d.pointerCount > 1) {
      _dragMode = _DragMode.zoom;
      return;
    }

    // Did the finger land on a handle of the selected segment?
    final selected = widget.selected;
    if (selected != null) {
      const handleHitSlop = 24.0;
      final x0 = (selected.startUs - viewStartUs) / viewSpanUs * viewWidth;
      final x1 = (selected.endUs - viewStartUs) / viewSpanUs * viewWidth;
      final touchX = d.localFocalPoint.dx;
      final touchY = d.localFocalPoint.dy;
      const trackTop = _rulerHeight + 4;
      final inTrackY =
          touchY >= trackTop - 12 && touchY <= trackTop + _trackHeight + 12;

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
      final scale = d.scale <= 0 ? 1.0 : d.scale;
      final span =
          (_gestureSpanUs / scale).round().clamp(minSpanUs, fullSpanUs).toInt();
      final start = (_focalUs - (d.localFocalPoint.dx / viewWidth) * span).round();
      setState(() {
        viewSpanUs = span;
        viewStartUs = clampStart(start, span);
      });
      return;
    }

    if (_dragMode == _DragMode.dragStartHandle ||
        _dragMode == _DragMode.dragEndHandle) {
      final isStart = _dragMode == _DragMode.dragStartHandle;
      final us = clampUs(xToUs(d.localFocalPoint.dx));
      widget.onHandleDragUpdate?.call(isStart, us);
      // Scrubbing the player to the edge lets the person hear where they cut.
      widget.onScrub(us);
      return;
    }

    if (_scrubbing) {
      widget.onScrub(clampUs(xToUs(d.localFocalPoint.dx)));
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    if (_dragMode == _DragMode.dragStartHandle ||
        _dragMode == _DragMode.dragEndHandle) {
      widget.onHandleDragEnd?.call();
    } else if (_scrubbing) {
      _scrubbing = false;
      widget.onScrubEnd();
    }
    _dragMode = _DragMode.none;
    gestureActive = false;
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final segmentColor =
        widget.mode == VideoEditMode.keep ? cs.primary : cs.error;
    final style =
        context.typography.labelSmall?.copyWith(color: cs.onSurfaceVariant) ??
        TextStyle(fontSize: 10, color: cs.onSurfaceVariant);

    return Semantics(
      label: context.l10n.audioEditorTimelineLabel,
      value:
          '${formatTimecode(widget.playheadUs.value)} / ${formatTimecode(widget.durationUs)}',
      onIncrease: () =>
          widget.onScrub(clampUs(widget.playheadUs.value + 1000000)),
      onDecrease: () =>
          widget.onScrub(clampUs(widget.playheadUs.value - 1000000)),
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
                // Layer 1: ruler, waveform, segments, handles.
                CustomPaint(
                  size: Size(viewWidth, _height),
                  painter: _TimelineBackgroundPainter(
                    durationUs: widget.durationUs,
                    viewStartUs: viewStartUs,
                    viewSpanUs: viewSpanUs,
                    segments: widget.segments,
                    selectedId: widget.selectedId,
                    mode: widget.mode,
                    waveform: widget.waveform,
                    trackColor: cs.surfaceContainerHighest,
                    waveColor: cs.onSurfaceVariant,
                    segmentColor: segmentColor,
                    tickColor: cs.outline,
                    labelStyle: style,
                  ),
                ),
                // Layer 2: the playhead only.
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

/// Everything except the playhead. Never depends on the playhead position, so
/// it isn't re-rendered during playback.
class _TimelineBackgroundPainter extends CustomPainter {
  _TimelineBackgroundPainter({
    required this.durationUs,
    required this.viewStartUs,
    required this.viewSpanUs,
    required this.segments,
    required this.selectedId,
    required this.mode,
    required this.waveform,
    required this.trackColor,
    required this.waveColor,
    required this.segmentColor,
    required this.tickColor,
    required this.labelStyle,
  });

  final int durationUs;
  final int viewStartUs;
  final int viewSpanUs;
  final List<EditSegment> segments;
  final String? selectedId;
  final VideoEditMode mode;
  final AudioWaveform? waveform;
  final Color trackColor;
  final Color waveColor;
  final Color segmentColor;
  final Color tickColor;
  final TextStyle labelStyle;

  double _x(int us, double width) => (us - viewStartUs) / viewSpanUs * width;

  @override
  void paint(Canvas canvas, Size size) {
    const rulerH = AudioTimelineState._rulerHeight;
    const trackH = AudioTimelineState._trackHeight;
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

    final trackRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, trackTop, w, trackH),
      const Radius.circular(8),
    );

    canvas.save();
    canvas.clipRRect(trackRRect);
    canvas.drawRRect(trackRRect, Paint()..color = trackColor);

    _paintWaveform(canvas, w, trackTop, trackH);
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

    // Segment tint.
    for (final s in segments) {
      final x0 = _x(s.startUs, w);
      final x1 = _x(s.endUs, w);
      if (x1 < 0 || x0 > w) continue;
      final isSelected = s.id == selectedId;
      final rect = Rect.fromLTRB(
        math.max(x0, 0.0),
        trackTop,
        math.min(x1, w),
        trackTop + trackH,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..color = segmentColor.withValues(alpha: isSelected ? 0.25 : 0.12),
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
  }

  void _paintWaveform(Canvas canvas, double w, double trackTop, double trackH) {
    final mid = trackTop + trackH / 2;
    final wf = waveform;
    final line = Paint()
      ..color = waveColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    if (wf == null || wf.peaks.isEmpty) {
      canvas.drawLine(Offset(0, mid), Offset(w, mid), line);
      return;
    }

    // One bar per 2 px column: the loudest peak under that column, mirrored
    // around the centre line. Quiet passages are lifted by a power curve so
    // they stay visible next to loud ones.
    const colW = 2.0;
    final half = trackH / 2 - 4;
    final bar = Paint()
      ..color = waveColor.withValues(alpha: 0.85)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final usPerPx = viewSpanUs / w;
    for (var x = 0.0; x < w; x += colW) {
      final t0 = (viewStartUs + x * usPerPx).round();
      final t1 = (viewStartUs + (x + colW) * usPerPx).round();
      if (t0 >= durationUs) break;
      // Not decoded yet: leave the flat centre line, don't paint bars of silence over it.
      if (!wf.complete && t0 >= wf.coveredUs) break;
      final peak = wf.peakBetween(t0, t1);
      final h = math.max(1.0, math.pow(peak / 255.0, 0.6).toDouble() * half);
      canvas.drawLine(Offset(x + 1, mid - h), Offset(x + 1, mid + h), bar);
    }
    canvas.drawLine(Offset(0, mid), Offset(w, mid), line);

    // Part of the file the native decode hasn't reached (yet, or ever if it stalled).
    if (!wf.complete) {
      final x = _x(wf.coveredUs, w);
      if (x < w) {
        canvas.drawRect(
          Rect.fromLTRB(math.max(x, 0.0), trackTop, w, trackTop + trackH),
          Paint()..color = trackColor.withValues(alpha: 0.6),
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
      old.waveColor != waveColor ||
      !identical(old.segments, segments) ||
      !identical(old.waveform, waveform);
}
