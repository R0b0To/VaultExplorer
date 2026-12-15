import 'package:material_ui/material_ui.dart';

/// Previous / next buttons at the left and right edge of the media viewer, for
/// a mouse: swiping and the arrow keys are the only other ways to move through
/// the files, and neither is visible. They fade in and out with the viewer's
/// other controls and are left out at the ends of the list (unless it loops).
///
/// Everything outside the two buttons lets pointer events through to the media
/// underneath, so tapping, dragging and zooming work as before.
class MediaViewerEdgeArrows extends StatelessWidget {
  final bool visible;
  final bool canPrevious;
  final bool canNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String previousTooltip;
  final String nextTooltip;

  const MediaViewerEdgeArrows({
    super.key,
    required this.visible,
    required this.canPrevious,
    required this.canNext,
    required this.onPrevious,
    required this.onNext,
    required this.previousTooltip,
    required this.nextTooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: Stack(
          children: [
            if (canPrevious)
              Align(
                alignment: Alignment.centerLeft,
                child: _EdgeArrow(
                  icon: Icons.chevron_left_rounded,
                  tooltip: previousTooltip,
                  onPressed: onPrevious,
                ),
              ),
            if (canNext)
              Align(
                alignment: Alignment.centerRight,
                child: _EdgeArrow(
                  icon: Icons.chevron_right_rounded,
                  tooltip: nextTooltip,
                  onPressed: onNext,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EdgeArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _EdgeArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: IconButton(
        icon: Icon(icon, size: 28),
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.45),
          foregroundColor: Colors.white,
          fixedSize: const Size(44, 44),
        ),
      ),
    );
  }
}
