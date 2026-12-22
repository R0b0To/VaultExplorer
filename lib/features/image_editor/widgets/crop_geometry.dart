/// The geometry behind the crop overlay: which part of the crop box a finger
/// grabs, and the box that results from dragging it.
///
/// Every coordinate is local to the displayed image (0,0 is its top left).
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

/// The part of the crop box a drag started on. [x] and [y] say which edge
/// moves on each axis: -1 left/top, 1 right/bottom, 0 neither.
enum CropGrab {
  topLeft(-1, -1),
  top(0, -1),
  topRight(1, -1),
  left(-1, 0),
  move(0, 0),
  right(1, 0),
  bottomLeft(-1, 1),
  bottom(0, 1),
  bottomRight(1, 1);

  const CropGrab(this.x, this.y);

  final int x;
  final int y;
}

/// How far outside an edge a finger still grabs it.
const double cropOuterReach = 32;

/// How far inside; less on a small box, so its middle can still be dragged.
const double _innerReach = 24;

const double _minSize = 40;

/// The part of [rect] under [point], or null when the finger is clear of the
/// box. The whole length of each side counts, not just its middle.
CropGrab? cropGrabAt(Rect rect, Offset point) {
  if (!rect.inflate(cropOuterReach).contains(point)) return null;
  final innerX = math.min(_innerReach, rect.width / 4);
  final innerY = math.min(_innerReach, rect.height / 4);
  final x = point.dx <= rect.left + innerX
      ? -1
      : (point.dx >= rect.right - innerX ? 1 : 0);
  final y = point.dy <= rect.top + innerY
      ? -1
      : (point.dy >= rect.bottom - innerY ? 1 : 0);
  return CropGrab.values.firstWhere((grab) => grab.x == x && grab.y == y);
}

/// The crop box after the finger that grabbed [grab] of [start] has travelled
/// [drag] from where it landed.
///
/// Always computed from [start], never from the previous event, so no movement
/// is lost when several events arrive between frames, and the edge comes back
/// under the finger after it has overshot a limit.
Rect dragCropRect({
  required Rect start,
  required CropGrab grab,
  required Offset drag,
  required Size imageSize,
  required double angleRad,
  double? aspectRatio,
}) {
  if (grab == CropGrab.move) {
    return _moveInside(start.shift(drag), imageSize, angleRad);
  }

  if (aspectRatio != null && aspectRatio > 0) {
    final target = _resizeLocked(
      start,
      grab,
      drag,
      imageSize,
      angleRad,
      aspectRatio,
    );
    return _stopAtPhotoEdge(start, target, imageSize, angleRad);
  }

  // Free crop: one axis at a time, so a corner stopped by one side of the photo
  // still follows the finger along the other.
  final minWidth = math.min(_minSize, start.width);
  final minHeight = math.min(_minSize, start.height);
  var rect = start;
  if (grab.x != 0) {
    final target = Rect.fromLTRB(
      grab.x < 0
          ? math.min(rect.left + drag.dx, rect.right - minWidth)
          : rect.left,
      rect.top,
      grab.x > 0
          ? math.max(rect.right + drag.dx, rect.left + minWidth)
          : rect.right,
      rect.bottom,
    );
    rect = _stopAtPhotoEdge(rect, target, imageSize, angleRad);
  }
  if (grab.y != 0) {
    final target = Rect.fromLTRB(
      rect.left,
      grab.y < 0
          ? math.min(rect.top + drag.dy, rect.bottom - minHeight)
          : rect.top,
      rect.right,
      grab.y > 0
          ? math.max(rect.bottom + drag.dy, rect.top + minHeight)
          : rect.bottom,
    );
    rect = _stopAtPhotoEdge(rect, target, imageSize, angleRad);
  }
  return rect;
}

Rect _resizeLocked(
  Rect start,
  CropGrab grab,
  Offset drag,
  Size image,
  double angleRad,
  double ratio,
) {
  // The height the finger asks for; the width follows from the ratio.
  final double wanted;
  if (grab.x != 0 && grab.y != 0) {
    // A corner follows the finger along its diagonal, so horizontal and
    // vertical movement both resize.
    wanted =
        start.height +
        (drag.dx * grab.x * ratio + drag.dy * grab.y) / (ratio * ratio + 1);
  } else if (grab.y != 0) {
    wanted = start.height + drag.dy * grab.y;
  } else {
    wanted = start.height + drag.dx * grab.x / ratio;
  }

  final minHeight = math.min(
    start.height,
    math.max(_minSize, _minSize / ratio),
  );
  var height = math.max(wanted, minHeight);
  if (angleRad == 0) {
    // The axis the finger isn't on can't outgrow the photo.
    if (grab.x == 0) height = math.min(height, image.width / ratio);
    if (grab.y == 0) height = math.min(height, image.height);
  }
  final width = height * ratio;

  var left = grab.x < 0
      ? start.right - width
      : (grab.x > 0 ? start.left : start.center.dx - width / 2);
  var top = grab.y < 0
      ? start.bottom - height
      : (grab.y > 0 ? start.top : start.center.dy - height / 2);
  // An edge drag grows the other axis around the centre. On an upright photo,
  // slide it back inside instead of stopping at the side it reaches first.
  if (angleRad == 0) {
    if (grab.x == 0 && width <= image.width) {
      left = left.clamp(0.0, image.width - width);
    }
    if (grab.y == 0 && height <= image.height) {
      top = top.clamp(0.0, image.height - height);
    }
  }
  return Rect.fromLTWH(left, top, width, height);
}

/// [to], or the point on the way there from [from] where a corner first leaves
/// the photo, which is rotated by [angleRad] about the image centre.
Rect _stopAtPhotoEdge(Rect from, Rect to, Size image, double angleRad) {
  final cos = math.cos(angleRad);
  final sin = math.sin(angleRad);
  // Each corner as (u, v) along the rotated photo's own axes.
  List<double> project(Rect rect) => [
    for (final corner in [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) ...[
      (corner.dx - image.width / 2) * cos +
          (corner.dy - image.height / 2) * sin,
      (corner.dy - image.height / 2) * cos -
          (corner.dx - image.width / 2) * sin,
    ],
  ];

  final a = project(from);
  final b = project(to);
  var t = 1.0;
  for (var i = 0; i < a.length; i++) {
    final half = (i.isEven ? image.width : image.height) / 2 + 1e-6;
    if (b[i].abs() <= half) continue;
    final limit = b[i] > 0 ? half : -half;
    // Only movement towards that limit is restricted.
    if ((b[i] - a[i]) * limit <= 0) continue;
    t = math.min(t, math.max(0.0, (limit - a[i]) / (b[i] - a[i])));
  }
  return t >= 1 ? to : Rect.lerp(from, to, t)!;
}

/// [rect] with its size kept and its centre pulled back inside the photo.
Rect _moveInside(Rect rect, Size image, double angleRad) {
  final cos = math.cos(angleRad);
  final sin = math.sin(angleRad);
  final halfW = rect.width / 2;
  final halfH = rect.height / 2;
  final spanU = halfW * cos.abs() + halfH * sin.abs();
  final spanV = halfW * sin.abs() + halfH * cos.abs();
  final limitU = math.max(0.0, image.width / 2 - spanU);
  final limitV = math.max(0.0, image.height / 2 - spanV);

  final cx = rect.center.dx - image.width / 2;
  final cy = rect.center.dy - image.height / 2;
  final u = (cx * cos + cy * sin).clamp(-limitU, limitU);
  final v = (cy * cos - cx * sin).clamp(-limitV, limitV);

  return Rect.fromCenter(
    center: Offset(
      image.width / 2 + u * cos - v * sin,
      image.height / 2 + u * sin + v * cos,
    ),
    width: rect.width,
    height: rect.height,
  );
}
