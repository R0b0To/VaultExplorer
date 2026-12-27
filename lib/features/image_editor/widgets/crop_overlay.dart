import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/image_editor/widgets/crop_geometry.dart';

/// Interactive crop rectangle drawn on top of the image editor's preview.
///
/// The widget must cover the displayed image ([imageSize]) plus [touchMargin]
/// on every side, so a handle on the photo's edge can also be grabbed from just
/// outside it. The crop rect stays in image-local coordinates, never
/// normalized. The image editor screen later converts the committed rect into a
/// fraction of the working image's pixel size.
class CropOverlay extends StatefulWidget {
  final Size imageSize;

  /// The current crop rect, in the same coordinate space as [imageSize].
  /// Read live and written to on every drag; the caller reads
  /// [rectNotifier.value] when the user taps "Apply crop".
  final ValueNotifier<Rect> rectNotifier;

  /// Locked width/height ratio, or null for a free-form crop.
  final double? aspectRatio;

  /// Rotation angle of the underlying image in radians.
  final double angleRad;

  /// Called with the new angle in degrees (not yet snapped or clamped) while
  /// the user drags sideways outside the crop box.
  final ValueChanged<double>? onAngleChanged;

  final double touchMargin;

  const CropOverlay({
    super.key,
    required this.imageSize,
    required this.rectNotifier,
    this.aspectRatio,
    this.angleRad = 0.0,
    this.onAngleChanged,
    this.touchMargin = 0,
  });

  @override
  State<CropOverlay> createState() => _CropOverlayState();
}

class _CropOverlayState extends State<CropOverlay> {
  static const double _degreesPerPixel = 0.15;

  /// The one finger being followed; others are ignored.
  int? _pointer;

  /// Null when that finger landed outside the box, which rotates.
  CropGrab? _grab;
  Offset _downPosition = Offset.zero;
  Rect _startRect = Rect.zero;
  double _startDegrees = 0;

  /// Horizontal travel at which rotation started, once past the touch slop.
  double? _rotationOrigin;

  @override
  void didUpdateWidget(CropOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The box was rebuilt for another layout: a box drag's start no longer
    // means anything. Rotation doesn't depend on it.
    if (_grab != null &&
        (oldWidget.rectNotifier != widget.rectNotifier ||
            oldWidget.imageSize != widget.imageSize)) {
      _pointer = null;
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_pointer != null || event.buttons & kPrimaryButton == 0) return;
    _pointer = event.pointer;
    _downPosition = event.localPosition;
    _startRect = widget.rectNotifier.value;
    _grab = cropGrabAt(
      _startRect,
      _downPosition - Offset(widget.touchMargin, widget.touchMargin),
    );
    _startDegrees = widget.angleRad * 180 / math.pi;
    _rotationOrigin = null;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final drag = event.localPosition - _downPosition;
    final grab = _grab;
    if (grab != null) {
      widget.rectNotifier.value = dragCropRect(
        start: _startRect,
        grab: grab,
        drag: drag,
        imageSize: widget.imageSize,
        angleRad: widget.angleRad,
        aspectRatio: widget.aspectRatio,
      );
      return;
    }

    // Rotation keeps a threshold, so a stray tap doesn't reset the crop box.
    var origin = _rotationOrigin;
    if (origin == null) {
      final slop =
          MediaQuery.maybeGestureSettingsOf(context)?.touchSlop ?? kTouchSlop;
      if (drag.dx.abs() <= slop || drag.dx.abs() < drag.dy.abs()) return;
      origin = _rotationOrigin = drag.dx.sign * slop;
    }
    widget.onAngleChanged?.call(
      _startDegrees + (drag.dx - origin) * _degreesPerPixel,
    );
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer == _pointer) _pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      // Claims the finger as it lands, so neither the surrounding
      // InteractiveViewer nor a drag threshold delays the crop box.
      gestures: {
        EagerGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
              EagerGestureRecognizer.new,
              (_) {},
            ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerEnd,
        onPointerCancel: _onPointerEnd,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _CropScrimPainter(
              rectNotifier: widget.rectNotifier,
              bounds: widget.imageSize,
              margin: widget.touchMargin,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _CropScrimPainter extends CustomPainter {
  final ValueNotifier<Rect> rectNotifier;
  final Size bounds;
  final double margin;

  /// Repaints on every change of [rectNotifier] without rebuilding any widget.
  _CropScrimPainter({
    required this.rectNotifier,
    required this.bounds,
    required this.margin,
  }) : super(repaint: rectNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = rectNotifier.value;
    // Draw in image coordinates; the canvas also covers the touch margin.
    canvas.translate(margin, margin);
    final maxDim = math.max(bounds.width, bounds.height) * 3.0;
    final center = Offset(bounds.width / 2.0, bounds.height / 2.0);
    final full = Rect.fromCenter(center: center, width: maxDim, height: maxDim);
    final scrimPath = Path()
      ..addRect(full)
      ..addRect(rect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Bounding crop rectangle
    canvas.drawRect(
      rect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Rule of thirds grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = rect.left + rect.width * i / 3;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), gridPaint);
      final y = rect.top + rect.height * i / 3;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
    }

    // Bold corner accents
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.square;
    const cornerLen = 18.0;
    final cl = math.min(cornerLen, math.min(rect.width, rect.height) / 3);

    // Top-left
    canvas.drawLine(rect.topLeft, rect.topLeft + Offset(cl, 0), cornerPaint);
    canvas.drawLine(rect.topLeft, rect.topLeft + Offset(0, cl), cornerPaint);
    // Top-right
    canvas.drawLine(rect.topRight, rect.topRight - Offset(cl, 0), cornerPaint);
    canvas.drawLine(rect.topRight, rect.topRight + Offset(0, cl), cornerPaint);
    // Bottom-left
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + Offset(cl, 0), cornerPaint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft - Offset(0, cl), cornerPaint);
    // Bottom-right
    canvas.drawLine(rect.bottomRight, rect.bottomRight - Offset(cl, 0), cornerPaint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight - Offset(0, cl), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _CropScrimPainter oldDelegate) =>
      oldDelegate.rectNotifier != rectNotifier ||
      oldDelegate.bounds != bounds ||
      oldDelegate.margin != margin;
}
