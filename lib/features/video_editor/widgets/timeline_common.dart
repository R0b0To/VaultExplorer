// What the video and audio timelines share: the zoom window and the parts of
// the painting that do not depend on what the track shows.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/edit_segment.dart';
import '../models/video_edit_math.dart';

/// The visible time window of a timeline: zooming, coordinate mapping and
/// following the playhead.
mixin TimelineViewport<W extends StatefulWidget> on State<W> {
  static const int _maxZoomSpanUs = 1000000; // most zoomed-in: 1 s across the width

  int get durationUs;
  ValueListenable<int> playheadOf(W widget);

  @protected
  late int viewStartUs = 0;
  @protected
  late int viewSpanUs = _fullSpan;

  /// Laid-out width of the timeline, set while building.
  @protected
  double viewWidth = 1;

  /// True while the user's finger is on the timeline.
  @protected
  bool gestureActive = false;

  int get _fullSpan => math.max(1, durationUs);

  @protected
  int get minSpanUs => math.min(_fullSpan, _maxZoomSpanUs);
  @protected
  int get fullSpanUs => _fullSpan;

  @override
  void initState() {
    super.initState();
    playheadOf(widget).addListener(_followPlayhead);
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = playheadOf(oldWidget);
    final current = playheadOf(widget);
    if (old != current) {
      old.removeListener(_followPlayhead);
      current.addListener(_followPlayhead);
    }
  }

  @override
  void dispose() {
    playheadOf(widget).removeListener(_followPlayhead);
    super.dispose();
  }

  @protected
  int clampStart(int start, int span) =>
      start.clamp(0, math.max(0, _fullSpan - span)).toInt();

  @protected
  int clampUs(int us) => us.clamp(0, durationUs).toInt();

  @protected
  int xToUs(double x) => (viewStartUs + (x / viewWidth) * viewSpanUs).round();

  /// Zooms by [factor] (>1 zooms in) around the playhead, or the window
  /// centre when the playhead is off-screen.
  void zoomBy(double factor) {
    final playhead = playheadOf(widget).value;
    final visible = playhead >= viewStartUs && playhead <= viewStartUs + viewSpanUs;
    final anchorUs = visible ? playhead : viewStartUs + viewSpanUs ~/ 2;
    final frac = (anchorUs - viewStartUs) / viewSpanUs;
    final span = (viewSpanUs / factor).round().clamp(minSpanUs, _fullSpan).toInt();
    setState(() {
      viewSpanUs = span;
      viewStartUs = clampStart((anchorUs - frac * span).round(), span);
    });
  }

  void resetZoom() => setState(() {
    viewStartUs = 0;
    viewSpanUs = _fullSpan;
  });

  bool get isZoomed => viewSpanUs < _fullSpan;
  Duration get visibleDuration => Duration(microseconds: viewSpanUs);

  /// Keeps the playhead on screen during playback and after seeks made with
  /// the buttons (not while the user's finger is on the timeline).
  void _followPlayhead() {
    if (gestureActive || !isZoomed || !mounted) return;
    final p = playheadOf(widget).value;
    if (p >= viewStartUs && p <= viewStartUs + viewSpanUs) return;
    setState(() {
      viewStartUs = clampStart(p - (viewSpanUs * 0.1).round(), viewSpanUs);
    });
  }
}

const List<int> _stepsUs = [
  100000, 200000, 500000, 1000000, 2000000, 5000000, 10000000, 15000000,
  30000000, 60000000, 120000000, 300000000, 600000000, 900000000,
  1800000000, 3600000000, 7200000000,
];

/// The time ruler above the track: ticks at least 70 px apart, with labels.
void paintTimelineRuler(
  Canvas canvas,
  double w, {
  required int viewStartUs,
  required int viewSpanUs,
  required int durationUs,
  required Color tickColor,
  required TextStyle labelStyle,
}) {
  final pxPerUs = w / viewSpanUs;
  var step = _stepsUs.last;
  for (final s in _stepsUs) {
    if (s * pxPerUs >= 70) {
      step = s;
      break;
    }
  }
  final tick = Paint()
    ..color = tickColor
    ..strokeWidth = 1;
  final first = (viewStartUs / step).ceil() * step;
  for (var t = first; t <= viewStartUs + viewSpanUs; t += step) {
    if (t > durationUs) break;
    final x = (t - viewStartUs) / viewSpanUs * w;
    canvas.drawLine(Offset(x, 12), Offset(x, 19), tick);
    final tp = TextPainter(
      text: TextSpan(
        text: formatTimecode(t, millis: step < 1000000),
        style: labelStyle,
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (x + 3 + tp.width <= w) tp.paint(canvas, Offset(x + 3, 0));
  }
}

/// Darkens and hatches what will not be exported.
void paintTimelineRemovedSections(
  Canvas canvas,
  double w,
  double trackTop,
  double trackH, {
  required List<EditSegment> segments,
  required VideoEditMode mode,
  required int durationUs,
  required int viewStartUs,
  required int viewSpanUs,
}) {
  final merged = mergeOverlapping([for (final s in segments) s.range]);
  final removedRanges = mode == VideoEditMode.keep
      ? invertRanges(merged, durationUs)
      : merged;

  final removedPaint = Paint()..color = Colors.black.withValues(alpha: 0.52);
  final hatchPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.12)
    ..strokeWidth = 1.0;

  for (final gap in removedRanges) {
    final gx0 = (gap.startUs - viewStartUs) / viewSpanUs * w;
    final gx1 = (gap.endUs - viewStartUs) / viewSpanUs * w;
    if (gx1 < 0 || gx0 > w) continue;
    canvas.drawRect(
      Rect.fromLTRB(math.max(gx0, 0.0), trackTop, math.min(gx1, w), trackTop + trackH),
      removedPaint,
    );

    // Diagonal hatching across the removed region.
    const step = 14.0;
    var hx = gx0 - trackH;
    while (hx < gx1 + trackH) {
      final p0 = Offset(math.max(gx0, hx), trackTop + trackH);
      final p1 = Offset(math.min(gx1, hx + trackH), trackTop);
      if (p0.dx <= p1.dx) canvas.drawLine(p0, p1, hatchPaint);
      hx += step;
    }
  }
}

/// The border and the two drag handles of the selected segment, whose edges
/// are at [x0] and [x1]. Drawn outside the track clip so the handles overhang.
void paintTimelineSelection(
  Canvas canvas,
  double w,
  double trackTop,
  double trackH, {
  required double x0,
  required double x1,
  required Color color,
}) {
  canvas.drawRect(
    Rect.fromLTRB(math.max(x0, 0.0), trackTop, math.min(x1, w), trackTop + trackH)
        .deflate(1),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color,
  );
  for (final x in [x0, x1]) {
    if (x < 0 || x > w) continue;
    // A pill with a grip line.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 5, trackTop - 3, 10, trackH + 6),
        const Radius.circular(3),
      ),
      Paint()..color = color,
    );
    canvas.drawLine(
      Offset(x, trackTop + 8),
      Offset(x, trackTop + trackH - 8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 1.2,
    );
  }
}

/// Lightweight top layer that only draws the playhead needle and circle.
class TimelinePlayheadPainter extends CustomPainter {
  TimelinePlayheadPainter({
    required this.viewStartUs,
    required this.viewSpanUs,
    required this.playheadUs,
    required this.playheadColor,
    required this.rulerHeight,
    required this.trackHeight,
  });

  final int viewStartUs;
  final int viewSpanUs;
  final int playheadUs;
  final Color playheadColor;
  final double rulerHeight;
  final double trackHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final trackTop = rulerHeight + 4;
    final w = size.width;

    final px = (playheadUs - viewStartUs) / viewSpanUs * w;
    if (px >= -3 && px <= w + 3) {
      final paint = Paint()
        ..color = playheadColor
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(px, rulerHeight - 2),
        Offset(px, trackTop + trackHeight + 8),
        paint,
      );
      canvas.drawCircle(Offset(px, rulerHeight - 2), 5, paint);
    }
  }

  @override
  bool shouldRepaint(TimelinePlayheadPainter old) =>
      old.playheadUs != playheadUs ||
      old.viewStartUs != viewStartUs ||
      old.viewSpanUs != viewSpanUs ||
      old.playheadColor != playheadColor;
}
