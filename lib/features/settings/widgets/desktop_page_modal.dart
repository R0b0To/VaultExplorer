import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart'
    show CaptionTitleHostedScope;
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart'
    show DesktopModalCard, showDesktopModal;

/// Builds the page shown in [showDesktopPageModal]. [close] dismisses the
/// modal; it is null when the page was pushed as a full-screen route instead
/// (a phone or tablet), where the page already has its own back arrow.
typedef DesktopPageModalBuilder =
    Widget Function(BuildContext context, VoidCallback? close);

/// Opens one page as a modal on desktop windows, the same way
/// `showDesktopSettingsModal` opens App settings: a centered card with a
/// blurred backdrop while the window has room around it, and the whole window
/// under the title bar, once it does not. The window's
/// title bar stays usable either way, and the modal follows the window as it is
/// resized. On mobile it is a full-screen route push.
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
  if (!isDesktop) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => builder(pageContext, null),
      ),
    );
    return;
  }

  await showDesktopModal<void>(
    context,
    builder: (dialogContext, captionInset) => _DesktopPageModalDialog(
      builder: builder,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      captionInset: captionInset,
    ),
  );
}

class _DesktopPageModalDialog extends StatefulWidget {
  const _DesktopPageModalDialog({
    required this.builder,
    required this.maxWidth,
    required this.maxHeight,
    required this.captionInset,
  });

  final DesktopPageModalBuilder builder;
  final double maxWidth;
  final double maxHeight;

  /// Height of the window's caption row, which the card stays clear of.
  final double captionInset;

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
          child: DesktopModalCard(
            captionInset: widget.captionInset,
            maxWidth: widget.maxWidth,
            maxHeight: widget.maxHeight,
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
                  // The card is not a window of its own, so the page keeps
                  // its app bar instead of moving into a title bar.
                  child: CaptionTitleHostedScope(
                    child: Navigator(
                      key: _pageNavKey,
                      onGenerateRoute: (settings) => MaterialPageRoute<void>(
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
    );
  }
}
