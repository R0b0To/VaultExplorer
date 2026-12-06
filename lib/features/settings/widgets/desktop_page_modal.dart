import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart'
    show CaptionTitleHostedScope;

/// Builds the page shown in [showDesktopPageModal]. [close] dismisses the
/// modal; it is null when the page was pushed as a full-screen route instead
/// (mobile, narrow window), where the page already has its own back arrow.
typedef DesktopPageModalBuilder =
    Widget Function(BuildContext context, VoidCallback? close);

/// Opens one page as a centered modal card with a blurred backdrop on desktop
/// windows (`width >= 700`), the same way `showDesktopSettingsModal` opens App
/// settings, and falls back to a full-screen route push on mobile or narrow
/// layouts.
///
/// The page lives in a Navigator of its own inside the card, so any screen it
/// pushes (a sub-page, a picker) stays inside the card, and Esc steps back
/// through those pages before it closes the modal. Completes when the modal
/// (or the pushed page) is dismissed.
Future<void> showDesktopPageModal(
  BuildContext context, {
  required DesktopPageModalBuilder builder,
  double maxWidth = 760,
  double maxHeight = 720,
}) async {
  final platform = Theme.of(context).platform;
  final isDesktop =
      platform == TargetPlatform.windows ||
      platform == TargetPlatform.linux ||
      platform == TargetPlatform.macOS;
  if (!isDesktop || MediaQuery.sizeOf(context).width < 700) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => builder(pageContext, null),
      ),
    );
    return;
  }

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.42),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, _) => _DesktopPageModalDialog(
      builder: builder,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    ),
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final sigma = 8.0 * curved.value;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (sigma > 0.05)
            IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: const SizedBox.expand(),
              ),
            ),
          FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

class _DesktopPageModalDialog extends StatefulWidget {
  const _DesktopPageModalDialog({
    required this.builder,
    required this.maxWidth,
    required this.maxHeight,
  });

  final DesktopPageModalBuilder builder;
  final double maxWidth;
  final double maxHeight;

  @override
  State<_DesktopPageModalDialog> createState() =>
      _DesktopPageModalDialogState();
}

class _DesktopPageModalDialogState extends State<_DesktopPageModalDialog> {
  final GlobalKey<NavigatorState> _pageNavKey = GlobalKey<NavigatorState>();

  void _close() => Navigator.of(context).maybePop();

  /// Esc: leave a page pushed inside the card first, then the modal itself.
  void _dismiss() {
    final pageNav = _pageNavKey.currentState;
    if (pageNav != null && pageNav.canPop()) {
      pageNav.maybePop();
      return;
    }
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final viewport = MediaQuery.sizeOf(context);
    final width = math.min(
      widget.maxWidth,
      math.max(320.0, viewport.width - 48),
    );
    final height = math.min(
      widget.maxHeight,
      math.max(320.0, viewport.height - 48),
    );

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _dismiss();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Center(
            child: SizedBox(
              width: width,
              height: height,
              child: Material(
                color: cs.surface,
                elevation: 12,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: cs.outlineVariant),
                ),
                // The page lays itself out for the card, not for the window
                // behind it, and has no system insets of its own to avoid.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final media = MediaQuery.of(context);
                    return MediaQuery(
                      data: media.copyWith(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                      ),
                      // The card is not a window of its own, so the page
                      // keeps its app bar instead of moving into a title bar.
                      child: CaptionTitleHostedScope(
                        child: Navigator(
                          key: _pageNavKey,
                          onGenerateRoute: (settings) =>
                              MaterialPageRoute<void>(
                                settings: settings,
                                builder: (pageContext) =>
                                    widget.builder(pageContext, _close),
                              ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
