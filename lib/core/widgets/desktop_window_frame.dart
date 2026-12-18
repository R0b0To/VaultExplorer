import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_title_bar.dart';

enum _FrameSlot { bar, page }

/// Marks a window that keeps its native title bar (a secondary window on
/// Linux, or on Windows when the runner could not hide the OS caption), as
/// opposed to a Windows window whose caption is drawn by Flutter: the main one
/// and, normally, the secondary ones.
///
/// Inside it [DesktopCaptionFrame] draws nothing: a second row of caption
/// buttons would sit under the native ones.
class NativeWindowChrome extends InheritedWidget {
  const NativeWindowChrome({super.key, required super.child});

  /// Whether [context] sits in a window with a native title bar.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NativeWindowChrome>() != null;

  @override
  bool updateShouldNotify(NativeWindowChrome oldWidget) => false;
}

/// Gives a pushed page its own caption row (drag area plus minimize, maximize
/// and close) on Windows, where the runner has no native title bar.
///
/// A page that already draws a [DesktopWindowTitleBar] (the shell, a browser
/// tab host) claims the frame, and the frame's own row collapses to nothing.
/// That is decided at layout time, so no frame is ever drawn with both rows.
class DesktopCaptionFrame extends StatefulWidget {
  final Widget child;

  const DesktopCaptionFrame({super.key, required this.child});

  @override
  State<DesktopCaptionFrame> createState() => _DesktopCaptionFrameState();
}

class _DesktopCaptionFrameState extends State<DesktopCaptionFrame> {
  final DesktopCaptionClaims _claims = DesktopCaptionClaims();

  @override
  void dispose() {
    _claims.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (NativeWindowChrome.of(context)) return widget.child;
    return _buildFrame();
  }

  Widget _buildFrame() => CustomMultiChildLayout(
    delegate: _FrameLayoutDelegate(_claims),
    children: [
      LayoutId(
        id: _FrameSlot.bar,
        child: const ClipRect(
          child: DesktopWindowTitleBar(
            height: kDesktopTitleBarHeight,
            tabs: SizedBox.shrink(),
          ),
        ),
      ),
      LayoutId(
        id: _FrameSlot.page,
        child: DesktopCaptionClaimsScope(
          claims: _claims,
          child: widget.child,
        ),
      ),
    ],
  );
}

class _FrameLayoutDelegate extends MultiChildLayoutDelegate {
  final DesktopCaptionClaims claims;

  _FrameLayoutDelegate(this.claims) : super(relayout: claims);

  @override
  void performLayout(Size size) {
    final barHeight = claims.claimed
        ? 0.0
        : kDesktopTitleBarHeight.clamp(0.0, size.height).toDouble();
    layoutChild(
      _FrameSlot.bar,
      BoxConstraints.tightFor(width: size.width, height: barHeight),
    );
    positionChild(_FrameSlot.bar, Offset.zero);
    layoutChild(
      _FrameSlot.page,
      BoxConstraints.tightFor(width: size.width, height: size.height - barHeight),
    );
    positionChild(_FrameSlot.page, Offset(0, barHeight));
  }

  @override
  bool shouldRelayout(_FrameLayoutDelegate oldDelegate) =>
      oldDelegate.claims != claims;
}

/// Wraps every page the wrapped builder transitions in a [DesktopCaptionFrame].
class DesktopCaptionPageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;

  const DesktopCaptionPageTransitionsBuilder(this.inner);

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Pages pushed on a nested navigator (a settings detail pane, say) sit
    // inside a page that already has its caption row, so only root-navigator
    // routes get a frame.
    final isRootRoute =
        route.navigator == Navigator.maybeOf(context, rootNavigator: true);
    final needsFrame = isRootRoute && !NativeWindowChrome.of(context);
    return inner.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      needsFrame ? DesktopCaptionFrame(child: child) : child,
    );
  }
}

/// Height of the caption row that a modal opened from [context] has to leave
/// uncovered: the Flutter-drawn row of a Windows window without a native title
/// bar. Zero where the OS draws the title bar outside the app's view.
double desktopModalCaptionInset(BuildContext context) =>
    PlatformFeatures.isWindows && !NativeWindowChrome.of(context)
        ? kDesktopTitleBarHeight
        : 0;

/// The route behind the centered Settings / Tools cards on a desktop window.
///
/// Unlike a plain dialog its barrier and its backdrop blur start under the
/// window's caption row ([captionInset]), so the row is neither dimmed nor
/// blurred and still drags the window and takes minimize / maximize / close.
class DesktopModalRoute<T> extends RawDialogRoute<T> {
  DesktopModalRoute({
    required RoutePageBuilder pageBuilder,
    required this.captionInset,
    String? barrierLabel,
    Color barrierColor = const Color(0x6B000000),
    Duration transitionDuration = const Duration(milliseconds: 180),
  }) : super(
         pageBuilder: pageBuilder,
         barrierDismissible: true,
         barrierColor: barrierColor,
         barrierLabel: barrierLabel,
         transitionDuration: transitionDuration,
       );

  /// Height of the strip at the top of the window that stays outside the modal.
  final double captionInset;

  @override
  Widget buildModalBarrier() => Padding(
    padding: EdgeInsets.only(top: captionInset),
    child: super.buildModalBarrier(),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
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
          Positioned.fill(
            top: captionInset,
            child: IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: const SizedBox.expand(),
                ),
              ),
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
  }
}

/// Space left around a modal card on every side while it floats in the window.
const double kDesktopModalMargin = 24;

/// A window narrower than this gives a modal card less than 760 px (what the
/// Settings page needs for its two panes), so the modal fills the window.
const double kDesktopModalFillBelowWidth = 760 + 2 * kDesktopModalMargin;

/// A window (below its caption row) shorter than this gives a modal card less
/// than about 510 px, so the modal fills the window.
const double kDesktopModalFillBelowHeight = 560;

/// Whether a modal in a window of [viewport] has too little room to float as a
/// card and takes the whole window below its caption row instead.
bool desktopModalFillsWindow(Size viewport, double captionInset) =>
    viewport.width < kDesktopModalFillBelowWidth ||
    viewport.height - captionInset < kDesktopModalFillBelowHeight;

/// The surface of a Settings / Tools modal, sized from the window on every
/// build so it follows a resize: a rounded card centred in the window (under
/// the caption row) while there is room around it, and the whole window under
/// the caption row, edge to edge, once there is not.
class DesktopModalCard extends StatelessWidget {
  const DesktopModalCard({
    super.key,
    required this.captionInset,
    required this.maxWidth,
    required this.maxHeight,
    required this.child,
  });

  /// Height of the window's caption row, which the card stays clear of.
  final double captionInset;
  final double maxWidth;
  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final viewport = MediaQuery.sizeOf(context);
    final areaWidth = viewport.width;
    final areaHeight = math.max(0.0, viewport.height - captionInset);
    final fill = desktopModalFillsWindow(viewport, captionInset);
    final width = fill
        ? areaWidth
        : math.min(maxWidth, areaWidth - 2 * kDesktopModalMargin);
    final height = fill
        ? areaHeight
        : math.min(maxHeight, areaHeight - 2 * kDesktopModalMargin);
    return Padding(
      padding: EdgeInsets.only(top: captionInset),
      child: Center(
        child: SizedBox(
          width: width,
          height: height,
          child: Material(
            color: cs.surface,
            elevation: fill ? 0 : 12,
            clipBehavior: Clip.antiAlias,
            shape: fill
                ? const RoundedRectangleBorder()
                : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: cs.outlineVariant),
                  ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Opens [builder] as a [DesktopModalRoute] on the root navigator. [builder]
/// gets the height of the caption row the card must stay clear of.
Future<T?> showDesktopModal<T>(
  BuildContext context, {
  required Widget Function(BuildContext dialogContext, double captionInset)
  builder,
}) {
  final inset = desktopModalCaptionInset(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    DesktopModalRoute<T>(
      captionInset: inset,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      pageBuilder: (dialogContext, _, _) => builder(dialogContext, inset),
    ),
  );
}

/// Counts the dialogs and bottom sheets that are open on the root navigator.
class DesktopModalTracker extends NavigatorObserver {
  int openCount = 0;

  /// A [DesktopModalRoute] leaves the caption row uncovered, so it does not
  /// count: the row takes the drag and the window buttons itself.
  static bool _isModal(Route<dynamic>? route) =>
      (route is RawDialogRoute || route is ModalBottomSheetRoute) &&
      route is! DesktopModalRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isModal(route)) openCount++;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isModal(route) && openCount > 0) openCount--;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isModal(route) && openCount > 0) openCount--;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (_isModal(oldRoute) && openCount > 0) openCount--;
    if (_isModal(newRoute)) openCount++;
  }
}

/// The root navigator's observer; pass it to `MaterialApp.navigatorObservers`.
final DesktopModalTracker desktopModalTracker = DesktopModalTracker();

/// While a dialog or bottom sheet is open its barrier covers the caption row,
/// so the row cannot take the drag. This lets a press that starts in the
/// caption row's strip and then moves still drag the window. It only listens,
/// so nothing under the pointer loses its clicks.
class DesktopModalWindowDrag extends StatefulWidget {
  final Widget child;

  const DesktopModalWindowDrag({super.key, required this.child});

  @override
  State<DesktopModalWindowDrag> createState() => _DesktopModalWindowDragState();
}

class _DesktopModalWindowDragState extends State<DesktopModalWindowDrag> {
  static const _channel = MethodChannel('vaultexplorer/window');
  static const double _slop = 6;

  Offset? _pressStart;

  void _onDown(PointerDownEvent event) {
    final armed =
        desktopModalTracker.openCount > 0 &&
        event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryMouseButton &&
        event.position.dy < kDesktopTitleBarHeight;
    _pressStart = armed ? event.position : null;
  }

  void _onMove(PointerMoveEvent event) {
    final start = _pressStart;
    if (start == null || (event.position - start).distance < _slop) return;
    _pressStart = null;
    unawaited(_startDragging());
  }

  Future<void> _startDragging() async {
    try {
      await _channel.invokeMethod<void>('startDragging');
    } on MissingPluginException {
      // Hosts without the Windows runner keep their native title bar.
    } on PlatformException {
      // A transient runner shutdown should not interrupt the UI.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!PlatformFeatures.isWindows) return widget.child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: (_) => _pressStart = null,
      onPointerCancel: (_) => _pressStart = null,
      child: widget.child,
    );
  }
}

/// Collapses the caption row of the enclosing [DesktopCaptionFrame] while
/// [hidden] (a player in fullscreen), without rebuilding the page under it: the
/// page keeps its state, the row just gets no height.
class DesktopCaptionHider extends StatefulWidget {
  final bool hidden;
  final Widget child;

  const DesktopCaptionHider({
    super.key,
    required this.hidden,
    required this.child,
  });

  @override
  State<DesktopCaptionHider> createState() => _DesktopCaptionHiderState();
}

class _DesktopCaptionHiderState extends State<DesktopCaptionHider> {
  DesktopCaptionClaims? _claims;
  bool _claimed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final claims = DesktopCaptionClaimsScope.maybeOf(context);
    if (!identical(claims, _claims)) {
      _letGo();
      _claims = claims;
    }
    _sync();
  }

  @override
  void didUpdateWidget(DesktopCaptionHider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.hidden && !_claimed) {
      // Claiming relays out the frame, which must not happen mid-build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final claims = _claims;
        if (mounted && widget.hidden && !_claimed && claims != null) {
          claims.claim();
          _claimed = true;
        }
      });
    } else if (!widget.hidden) {
      _letGo();
    }
  }

  void _letGo() {
    if (!_claimed) return;
    _claimed = false;
    _claims?.release();
  }

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
