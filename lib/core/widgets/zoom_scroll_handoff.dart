import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Arithmetic for a scrolling list that is zoomed by being drawn through a
/// transform (an [InteractiveViewer] around a `ListView`).
///
/// In that setup the list keeps its own viewport and scroll offset; "zoomed"
/// only means a window of that viewport is magnified onto the screen. Panning
/// the window can therefore never get past the list viewport's own edges, so
/// to reach the rest of the document the pan that overflows the window has to
/// be handed to the list's scroll position. [settleZoomTransform] works that
/// out.

/// Above this the list counts as zoomed in: the list stops scrolling on its own
/// and the viewer takes over every one-finger pan.
const double kZoomedInThreshold = 1.01;

/// The zoom of [matrix]. The matrices used here are always a translation
/// followed by a uniform scale.
double zoomMatrixScale(Matrix4 matrix) {
  final x = matrix.storage[0];
  final y = matrix.storage[1];
  return math.sqrt(x * x + y * y);
}

/// A translation of [dx], [dy] screen pixels followed by a uniform [scale].
Matrix4 zoomMatrix(double dx, double dy, double scale) => Matrix4.identity()
  ..translateByDouble(dx, dy, 0.0, 1.0)
  ..scaleByDouble(scale, scale, scale, 1.0);

/// What [settleZoomTransform] decided.
class ZoomSettleResult {
  const ZoomSettleResult({
    required this.matrix,
    required this.scrollDelta,
    required this.changed,
  });

  /// The transform to use: [settleZoomTransform]'s input, or a corrected copy
  /// of it when [changed].
  final Matrix4 matrix;

  /// How far the list's scroll offset should move, in the list's own
  /// (unzoomed) pixels. Negative scrolls towards the start of the list. Zero
  /// unless the caller asked for the overflow to be chained.
  final double scrollDelta;

  /// Whether [matrix] differs from the input.
  final bool changed;
}

/// Keeps a zoomed list inside its [viewport] and turns the vertical pan that
/// would have left it into [ZoomSettleResult.scrollDelta].
///
/// - At or below 1x the transform is the identity.
/// - Zoomed in, the window is held inside the viewport on both axes.
/// - With [chainPan], the vertical distance the window was dragged past the
///   viewport's top or bottom comes back as a scroll delta, so a drag carries
///   on through the document once the window reaches its edge. Pass false
///   while the zoom itself is changing: the translation then also compensates
///   for the scale, and what looks like overflow is not the user dragging.
///
/// Horizontal overflow is only clamped: the list has nothing to scroll that
/// way.
ZoomSettleResult settleZoomTransform(
  Matrix4 matrix,
  Size viewport, {
  required bool chainPan,
}) {
  final vw = viewport.width;
  final vh = viewport.height;
  final s = zoomMatrixScale(matrix);
  if (vw <= 0 || vh <= 0 || s <= 0) {
    return ZoomSettleResult(matrix: matrix, scrollDelta: 0.0, changed: false);
  }

  if (s <= 1.0) {
    final alreadyIdentity = matrix.isIdentity();
    return ZoomSettleResult(
      matrix: alreadyIdentity ? matrix : Matrix4.identity(),
      scrollDelta: 0.0,
      changed: !alreadyIdentity,
    );
  }

  final tx = matrix.storage[12];
  final ty = matrix.storage[13];
  final clampedTx = tx.clamp(vw - vw * s, 0.0).toDouble();
  final clampedTy = ty.clamp(vh - vh * s, 0.0).toDouble();

  final overflowY = ty - clampedTy;
  final overflows = overflowY.abs() > 0.001;
  final scrollDelta = chainPan && overflows ? -overflowY / s : 0.0;

  final changed = (tx - clampedTx).abs() > 0.001 || overflows;
  return ZoomSettleResult(
    matrix: changed ? zoomMatrix(clampedTx, clampedTy, s) : matrix,
    scrollDelta: scrollDelta,
    changed: changed,
  );
}

/// Moves [controller] by [delta] list pixels, stopping at the ends of the list.
/// Does nothing for a zero delta or a list that is not laid out yet.
void scrollListBy(ScrollController controller, double delta) {
  if (delta == 0.0 || !controller.hasClients) return;
  final position = controller.position;
  if (!position.hasContentDimensions) return;
  final target = (position.pixels + delta)
      .clamp(position.minScrollExtent, position.maxScrollExtent)
      .toDouble();
  if (target != position.pixels) controller.jumpTo(target);
}
