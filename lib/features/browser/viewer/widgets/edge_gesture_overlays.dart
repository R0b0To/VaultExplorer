import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/edge_swipe_claim_recognizer.dart';

/// Fades [child] out as a swipe-to-dismiss progresses. With no [progress]
/// (not hosted in a dismissible viewer) [child] is returned untouched.
Widget fadeWhileDismissing(ValueListenable<double>? progress, Widget child) {
  if (progress == null) return child;
  return ValueListenableBuilder<double>(
    valueListenable: progress,
    child: child,
    builder: (context, value, child) => Opacity(
      opacity: (1.0 - value).clamp(0.0, 1.0).toDouble(),
      child: child,
    ),
  );
}

/// The brightness / volume read-out pill shown beside the screen edge while an
/// edge swipe is in progress. Must be placed directly inside a [Stack].
Widget buildEdgeGestureHud({
  required bool isLeft,
  required IconData icon,
  required double level,
  required ValueListenable<double>? dismissProgress,
}) {
  final clampedLevel = level.clamp(0.0, 1.0);
  final percent = (clampedLevel * 100).round();
  return Positioned(
    left: isLeft ? 40 : null,
    right: isLeft ? null : 40,
    child: IgnorePointer(
      child: fadeWhileDismissing(
        dismissProgress,
        Container(
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 8),
              Container(
                height: 72,
                width: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: 1.0,
                    heightFactor: clampedLevel,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A transparent strip along a screen edge that claims vertical drags for the
/// brightness / volume swipe, before parent scrollables can. [canClaim] is
/// asked when a pointer lands, so a strip that would change nothing never
/// blocks the surrounding list or pager. Pass the State's [context] so the
/// platform gesture settings are picked up.
Widget buildEdgeSwipeStrip(
  BuildContext context, {
  required bool Function() canClaim,
  required void Function(EdgeSwipeClaimRecognizer) onClaimCreated,
  required GestureDragStartCallback onDragStart,
  required GestureDragUpdateCallback onDragUpdate,
  required GestureDragEndCallback onDragEnd,
  required VoidCallback onDragCancel,
}) {
  return RawGestureDetector(
    behavior: HitTestBehavior.translucent,
    gestures: <Type, GestureRecognizerFactory>{
      EdgeSwipeClaimRecognizer:
          GestureRecognizerFactoryWithHandlers<EdgeSwipeClaimRecognizer>(
            () {
              final recognizer = EdgeSwipeClaimRecognizer(canClaim: canClaim);
              onClaimCreated(recognizer);
              return recognizer;
            },
            (recognizer) {
              recognizer
                ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                ..onStart = onDragStart
                ..onUpdate = onDragUpdate
                ..onEnd = onDragEnd
                ..onCancel = onDragCancel;
            },
          ),
    },
    // Translucent so the hit-test tree registers the strip across its whole
    // bounds while still letting taps through to what is underneath.
    child: Listener(
      behavior: HitTestBehavior.translucent,
      child: const SizedBox.expand(),
    ),
  );
}
