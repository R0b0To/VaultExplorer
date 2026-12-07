import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart'
    show AppBannerTone;

/// The short message the audio and video editors flash near the top of the
/// screen (for example when a segment edit has no room).
///
/// It sits at the top, not at the bottom like `showAppSnackBar`, because the
/// editors keep their timeline and tools down there and a message must never
/// cover the control that was just pressed. It is drawn with the same
/// [ToastPill] and obeys the same "Pop-up messages" setting. Showing a new one
/// replaces the current one; it removes itself after a few seconds and never
/// takes a touch.
class EditorToast {
  OverlayEntry? _entry;
  Timer? _timer;

  void show(
    BuildContext context,
    String message, {
    AppBannerTone tone = AppBannerTone.info,
  }) {
    clear();
    final mode = appToastModeNotifier.value;
    if (!AppToastPolicy.allows(mode, tone)) {
      VeLog.i('Toast', 'Hidden by setting (${mode.name}, ${tone.name}): $message');
      return;
    }
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight + 8;
    _entry = OverlayEntry(
      builder: (_) => Positioned(
        top: top,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              liveRegion: true,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 150),
                builder: (context, t, child) => Opacity(opacity: t, child: child),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: ToastPill(message, tone: tone),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
    _timer = Timer(AppToastPolicy.durationFor(message, tone), clear);
  }

  void clear() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}
