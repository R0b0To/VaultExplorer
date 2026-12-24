import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_pdf_api.dart' show PdfPageSize;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/pdf_render_scale.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_load_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/zoom_scroll_handoff.dart';
import 'package:vaultexplorer/features/browser/viewer/zoom_snap_back.dart'
    show kZoomInteractionEndFriction;

/// Legacy PDF viewer: used only on devices without the sandboxed AndroidX viewer. Pages are rendered by
/// `android.graphics.pdf.PdfRenderer` inside an isolated process (IsolatedPdfRendererService), never in the
/// app's own process.
class PdfViewerBase extends ConsumerStatefulWidget {
  final MountedContainer? container;
  final String? pdfPath;
  final String? localUri;
  final Map<String, dynamic>? creationParams;
  final String title;
  final bool isLocked;
  final VoidCallback? onPrint;
  final Widget Function(Widget child)? titleBuilder;
  final Widget Function(Widget child)? pageCounterBuilder;
  final List<Widget> Function()? extraActionsBuilder;

  const PdfViewerBase({
    super.key,
    this.container,
    this.pdfPath,
    this.localUri,
    this.creationParams,
    required this.title,
    this.isLocked = false,
    this.onPrint,
    this.titleBuilder,
    this.pageCounterBuilder,
    this.extraActionsBuilder,
  });

  @override
  ConsumerState<PdfViewerBase> createState() => _PdfViewerBaseState();
}

class _PdfViewerBaseState extends ConsumerState<PdfViewerBase> {
  static const _chromeAnimationDuration = Duration(milliseconds: 220);
  static const _chromeAutoHideDelay = Duration(seconds: 3);
  static const _pageHorizontalMargin = 14.0;
  static const _pageSpacing = 16.0;

  int _currentPage = 1;

  bool _showChrome = true;
  Timer? _hideTimer;
  bool _isUserDraggingSlider = false;

  final ScrollController _scrollController = ScrollController();
  late final TransformationController _zoomController;
  TapDownDetails? _doubleTapDetails;

  // ---- Zoom versus scroll ---------------------------------------------------
  //
  // The pages are a ListView drawn through an InteractiveViewer, so the two
  // fight over every touch in the gesture arena: the list's vertical drag
  // wins any gesture that starts moving vertically, which is why a vertical or
  // diagonal pinch never zoomed and why a zoomed page only panned along one
  // axis at a time. Two rules settle it (the same one the media viewer and
  // the comic reader use):
  //  - the list stops taking drags the instant a second finger lands, and for
  //    as long as the view is zoomed in;
  //  - while zoomed in, the viewer pans freely in both axes, and whatever
  //    vertical pan would leave the list's viewport is handed to the list's
  //    scroll position (see [_onZoomTransformChanged]), so the document can
  //    still be scrolled through, top to bottom, at any zoom.
  final Set<int> _activePointers = <int>{};
  final ValueNotifier<bool> _listScrollLocked = ValueNotifier<bool>(false);
  Size _zoomViewport = Size.zero;
  double _lastZoomScale = 1.0;
  bool _isZoomedIn = false;
  bool _settlingZoom = false;
  int _interactionPointers = 0;

  // ---- Sharpness while zoomed ---------------------------------------------
  //
  // Pages are rendered once for the 1x screen, so zooming in only magnifies
  // that bitmap. Once the zoom has settled, the pages in view are rendered
  // again at [_renderStep] times the resolution (within a pixel budget, see
  // [pdfRenderWidthPx]); the sharper image replaces the old one in place.
  // Only the pages overlapping the zoomed window are upgraded: the renderer
  // handles one page at a time, so rendering every built page would hold up
  // the ones the user is waiting for.
  static const _renderScaleSettleDelay = Duration(milliseconds: 300);
  Timer? _renderScaleTimer;
  int _renderStep = 1;
  int _hiResFirst = -1;
  int _hiResLast = -1;
  double _listTopPadding = 0.0;

  final Map<int, PdfPageSize> _pageSizes = {};
  final PdfImageCache _imageCache = PdfImageCache();

  MountedContainer? _effectiveContainer;
  String? _effectivePdfPath;
  String? _effectiveLocalUri;
  late final String _identityKey;

  double _lastLayoutWidth = 0.0;

  int get _pageCount =>
      ref.read(pdfViewerLoadProvider(_identityKey)).pageCount;

  @override
  void initState() {
    super.initState();
    _zoomController = TransformationController();
    _zoomController.addListener(_onZoomTransformChanged);
    _scrollController.addListener(_onScroll);
    _resolveSourceAndOpen();
  }

  void _onScroll() {
    if (_isZoomedIn || _renderStep > 1) _scheduleRenderScaleUpdate();
    if (!_scrollController.hasClients || _isUserDraggingSlider) return;
    if (_lastLayoutWidth <= 0 || _pageCount <= 0) return;

    final offset = _scrollController.offset;
    final pageWidth = (_lastLayoutWidth - _pageHorizontalMargin * 2)
        .clamp(80.0, _lastLayoutWidth)
        .toDouble();

    double accumulated = 0;
    int page = 1;

    for (int i = 0; i < _pageCount; i++) {
      final size = _pageSizes[i];
      double ar = 0.707;
      if (size != null && size.width > 0 && size.height > 0) {
        ar = size.width / size.height;
      }
      final pageHeight = (pageWidth / ar) + _pageSpacing;

      if (offset < accumulated + pageHeight / 2) {
        page = i + 1;
        break;
      }
      accumulated += pageHeight;
      page = i + 1;
    }

    if (_currentPage != page) {
      setState(() => _currentPage = page);
    }
  }

  void _scrollToPage(int targetPage, {bool animate = false}) {
    if (!_scrollController.hasClients || _lastLayoutWidth <= 0) return;
    final targetIndex = (targetPage - 1).clamp(0, _pageCount - 1);
    final pageWidth = (_lastLayoutWidth - _pageHorizontalMargin * 2)
        .clamp(80.0, _lastLayoutWidth)
        .toDouble();

    double targetOffset = 0;
    for (int i = 0; i < targetIndex; i++) {
      final size = _pageSizes[i];
      double ar = 0.707;
      if (size != null && size.width > 0 && size.height > 0) {
        ar = size.width / size.height;
      }
      targetOffset += (pageWidth / ar) + _pageSpacing;
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final finalOffset = targetOffset.clamp(0.0, maxScroll);

    if (animate) {
      _scrollController.animateTo(
        finalOffset,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.jumpTo(finalOffset);
    }
  }

  /// The isolated renderer process died under a page request. Every other page of this document is now
  /// unrenderable too, so replace the viewer with the crash message rather than a wall of broken-image icons.
  void _onRendererCrashed() {
    if (!mounted) return;
    ref
        .read(pdfViewerLoadProvider(_identityKey).notifier)
        .markRendererCrashed(context.l10n);
  }

  void _resolveSourceAndOpen() {
    _effectiveContainer = widget.container;
    _effectivePdfPath = widget.pdfPath;
    _effectiveLocalUri = widget.localUri;

    if (_effectiveContainer == null &&
        _effectivePdfPath == null &&
        _effectiveLocalUri == null &&
        widget.creationParams != null) {
      _effectiveLocalUri = widget.creationParams!['localUri'] as String?;
      _effectivePdfPath = widget.creationParams!['pdfPath'] as String?;
    }

    // Only the identity key is computed synchronously here (needed before
    // the first build() call, which watches pdfViewerLoadProvider(_identityKey)).
    // The actual open call needs context.l10n for its error strings, which
    // isn't safe to read synchronously this early in initState -- deferred
    // to a microtask.
    if (_effectiveContainer != null && _effectivePdfPath != null) {
      _identityKey = '${_effectiveContainer!.volId}:$_effectivePdfPath';
    } else if (_effectiveLocalUri != null && _effectiveLocalUri!.isNotEmpty) {
      _identityKey = 'local:$_effectiveLocalUri';
    } else {
      _identityKey = 'none:${widget.title}';
    }

    Future.microtask(() {
      if (!mounted) return;
      final l10n = context.l10n;
      final notifier = ref.read(pdfViewerLoadProvider(_identityKey).notifier);
      if (_effectiveContainer != null && _effectivePdfPath != null) {
        notifier.openVaultPdf(_effectiveContainer!, _effectivePdfPath!, l10n);
      } else if (_effectiveLocalUri != null && _effectiveLocalUri!.isNotEmpty) {
        notifier.openLocalPdf(_effectiveLocalUri!, l10n);
      } else {
        notifier.setNoSourceError(l10n.pdfViewerNoSourceProvided);
      }
    });
  }

  Future<void> _showGoToPageDialog() async {
    if (_pageCount <= 0) return;
    _hideTimer?.cancel();
    final targetPageStr = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => PdfGoToPageDialog(
        currentPage: _currentPage,
        pageCount: _pageCount,
      ),
    );
    _scheduleAutoHideChrome();
    if (targetPageStr == null || targetPageStr.trim().isEmpty) return;
    final targetPage = int.tryParse(targetPageStr.trim());
    if (targetPage != null && targetPage >= 1 && targetPage <= _pageCount) {
      _scrollToPage(targetPage, animate: true);
    }
  }

  void _toggleChrome() {
    HapticFeedback.lightImpact();
    setState(() => _showChrome = !_showChrome);
    if (_showChrome) {
      _scheduleAutoHideChrome();
    } else {
      _hideTimer?.cancel();
    }
  }

  void _scheduleAutoHideChrome() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_chromeAutoHideDelay, () {
      if (mounted && _showChrome) {
        setState(() => _showChrome = false);
      }
    });
  }

  void _onPointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    _updateListScrollLock();
  }

  void _onPointerEnd(PointerEvent event) {
    _activePointers.remove(event.pointer);
    _updateListScrollLock();
  }

  /// Desktop keeps the list scrollable at all times: there the mouse wheel
  /// scrolls it, and with the list locked the viewer would take the wheel and
  /// zoom instead.
  void _updateListScrollLock() {
    final locked =
        !PlatformFeatures.isDesktop &&
        (_activePointers.length >= 2 || _isZoomedIn);
    if (_listScrollLocked.value == locked) return;
    // Zoom changes can be reported from layout; notifying then would rebuild
    // an ancestor mid-frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateListScrollLock();
      });
    } else {
      _listScrollLocked.value = locked;
    }
  }

  /// Runs on every change of the zoom transform: keeps the zoomed window
  /// inside the list's viewport, and carries a pan that went past the
  /// viewport's top or bottom over into the list's scroll position.
  void _onZoomTransformChanged() {
    if (_settlingZoom || !mounted) return;

    final matrix = _zoomController.value;
    final scaleUnchanged =
        (zoomMatrixScale(matrix) - _lastZoomScale).abs() < 1e-4;
    final result = settleZoomTransform(
      matrix,
      _zoomViewport,
      // Only a plain pan or its glide: while a pinch is changing the zoom, the
      // translation also compensates for the scale and is not the user
      // dragging towards other pages.
      chainPan: scaleUnchanged && _interactionPointers <= 1,
    );

    if (result.changed) {
      _settlingZoom = true;
      _zoomController.value = result.matrix;
      _settlingZoom = false;
    }
    _lastZoomScale = zoomMatrixScale(result.matrix);

    scrollListBy(_scrollController, result.scrollDelta);

    final zoomed = _lastZoomScale > kZoomedInThreshold;
    if (zoomed != _isZoomedIn) {
      _isZoomedIn = zoomed;
      _updateListScrollLock();
      // Pan is only enabled on the viewer while zoomed in.
      setState(() {});
    }
    if (_isZoomedIn || _renderStep > 1) _scheduleRenderScaleUpdate();
  }

  void _scheduleRenderScaleUpdate() {
    _renderScaleTimer?.cancel();
    _renderScaleTimer = Timer(_renderScaleSettleDelay, _applyRenderScale);
  }

  double get _pageContentWidth => (_lastLayoutWidth - _pageHorizontalMargin * 2)
      .clamp(80.0, _lastLayoutWidth)
      .toDouble();

  double _aspectRatioOf(int index) {
    final size = _pageSizes[index];
    if (size != null && size.width > 0 && size.height > 0) {
      return size.width / size.height;
    }
    return kPdfFallbackAspectRatio;
  }

  /// Decides, once the zoom has stopped changing, which pages get the sharper
  /// render and at what step; the pages themselves react to the new values.
  void _applyRenderScale() {
    _renderScaleTimer = null;
    if (!mounted) return;

    final step = _isZoomedIn ? pdfZoomRenderStep(_lastZoomScale) : 1;
    var first = -1;
    var last = -1;
    if (step > 1 && _scrollController.hasClients && _zoomViewport.height > 0) {
      // The part of the list that is on screen, in the list's own pixels.
      final scale = _lastZoomScale;
      final ty = _zoomController.value.storage[13];
      final top = -ty / scale;
      final bottom = (_zoomViewport.height - ty) / scale;
      // A little either side, so a page about to come into view is ready.
      final margin = (bottom - top) * 0.25;
      final range = visiblePdfPageRange(
        scrollOffset: _scrollController.offset,
        windowTop: top - margin,
        windowBottom: bottom + margin,
        listTopPadding: _listTopPadding,
        pageWidth: _pageContentWidth,
        pageSpacing: _pageSpacing,
        pageCount: _pageCount,
        aspectRatioOf: _aspectRatioOf,
      );
      if (range != null) {
        first = range.first;
        last = range.last;
      }
    }

    if (step == _renderStep && first == _hiResFirst && last == _hiResLast) {
      return;
    }
    setState(() {
      _renderStep = step;
      _hiResFirst = first;
      _hiResLast = last;
    });
  }

  int _zoomStepFor(int pageIndex) =>
      _renderStep > 1 && pageIndex >= _hiResFirst && pageIndex <= _hiResLast
      ? _renderStep
      : 1;

  void _resetZoom() {
    if (_zoomController.value.isIdentity()) return;
    _zoomController.value = Matrix4.identity();
  }

  void _handleDoubleTap() {
    HapticFeedback.lightImpact();
    if (zoomMatrixScale(_zoomController.value) > 1.05) {
      _resetZoom();
      return;
    }
    const targetScale = 2.5;
    final vw = _zoomViewport.width;
    final vh = _zoomViewport.height;
    final position = _doubleTapDetails?.localPosition;
    // Zoom in around the tapped point, kept inside the screen.
    final dx = position == null || vw <= 0
        ? 0.0
        : (-position.dx * (targetScale - 1))
              .clamp(vw - vw * targetScale, 0.0)
              .toDouble();
    final dy = position == null || vh <= 0
        ? 0.0
        : (-position.dy * (targetScale - 1))
              .clamp(vh - vh * targetScale, 0.0)
              .toDouble();
    _zoomController.value = zoomMatrix(dx, dy, targetScale);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _renderScaleTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _zoomController.removeListener(_onZoomTransformChanged);
    _zoomController.dispose();
    _listScrollLocked.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLocked) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(),
      );
    }

    final loadState = ref.watch(pdfViewerLoadProvider(_identityKey));
    ref.listen<PdfViewerLoadState>(pdfViewerLoadProvider(_identityKey), (
      previous,
      next,
    ) {
      if (previous?.isReady != true && next.isReady) {
        _scheduleAutoHideChrome();
      }
    });

    final cs = Theme.of(context).colorScheme;
    final isReady = loadState.isReady;

    if (!isReady) {
      return Scaffold(
        appBar: AppBar(title: _buildPlainTitle()),
        body: _buildStatusBody(cs, loadState),
      );
    }

    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: _canvasColor(context),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildDocumentView(loadState),
          AnimatedPositioned(
            duration: _chromeAnimationDuration,
            curve: Curves.easeOut,
            top: _showChrome ? 0 : -140,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_showChrome,
              child: _buildTopBar(context),
            ),
          ),
          if (loadState.pageCount > 1)
            AnimatedPositioned(
              duration: _chromeAnimationDuration,
              curve: Curves.easeOut,
              top: topPadding + 70,
              bottom: bottomPadding + 80,
              right: _showChrome ? 12 : -80,
              child: IgnorePointer(
                ignoring: !_showChrome,
                child: _buildVerticalScrubber(context, cs, loadState.pageCount),
              ),
            ),
          AnimatedPositioned(
            duration: _chromeAnimationDuration,
            curve: Curves.easeOut,
            left: 0,
            right: 0,
            bottom: _showChrome ? 0 : -120,
            child: IgnorePointer(
              ignoring: !_showChrome,
              child: _buildBottomBar(context, loadState.pageCount),
            ),
          ),
        ],
      ),
    );
  }

  Color _canvasColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF161616)
        : const Color(0xFFE6E6EA);
  }

  Widget _buildPlainTitle() {
    final title = Text(widget.title, overflow: TextOverflow.ellipsis);
    return widget.titleBuilder?.call(title) ?? title;
  }

  Widget _buildTopBar(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = Text(
      widget.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.titleMedium?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 8,
        bottom: 20,
        left: 12,
        right: 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.80),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          _PdfChromeButton(
            icon: Icons.arrow_back_rounded,
            tooltip: context.l10n.backTooltip,
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).maybePop();
            },
          ),
          const SizedBox(width: 12),
          Expanded(child: widget.titleBuilder?.call(title) ?? title),
          if (widget.onPrint != null) ...[
            const SizedBox(width: 8),
            _PdfChromeButton(
              icon: Icons.print_rounded,
              tooltip: context.l10n.pdfViewerPrintTooltip,
              onPressed: widget.onPrint!,
            ),
          ],
          ...?widget.extraActionsBuilder?.call(),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, int pageCount) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final cs = Theme.of(context).colorScheme;

    final counterPill = InkWell(
      onTap: _showGoToPageDialog,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: cs.inverseSurface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          context.l10n.xOfYCounter(_currentPage, pageCount),
          style: TextStyle(
            color: cs.onInverseSurface,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: bottomPadding + 14,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.80),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: widget.pageCounterBuilder?.call(counterPill) ?? counterPill,
      ),
    );
  }

  Widget _buildVerticalScrubber(
    BuildContext context,
    ColorScheme cs,
    int pageCount,
  ) {
    return ListenableBuilder(
      listenable: _scrollController,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final trackHeight = constraints.maxHeight;
            const thumbHeight = 44.0;
            const thumbWidth = 8.0;
            const railWidth = 32.0;

            if (trackHeight <= thumbHeight) {
              return const SizedBox.shrink();
            }

            final maxTravel =
                (trackHeight - thumbHeight).clamp(0.0, double.infinity);

            double scrollFraction = 0.0;
            if (_scrollController.hasClients &&
                _scrollController.position.hasContentDimensions &&
                _scrollController.position.maxScrollExtent > 0) {
              scrollFraction = (_scrollController.offset /
                      _scrollController.position.maxScrollExtent)
                  .clamp(0.0, 1.0);
            }

            final thumbTop = scrollFraction * maxTravel;

            return SizedBox(
              width: railWidth,
              height: trackHeight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (details) {
                  _isUserDraggingSlider = true;
                  _hideTimer?.cancel();
                  _updateScrubFromDrag(
                      details.localPosition.dy, maxTravel, thumbHeight);
                },
                onVerticalDragUpdate: (details) {
                  _updateScrubFromDrag(
                      details.localPosition.dy, maxTravel, thumbHeight);
                },
                onVerticalDragEnd: (_) {
                  _isUserDraggingSlider = false;
                  _scheduleAutoHideChrome();
                },
                onVerticalDragCancel: () {
                  _isUserDraggingSlider = false;
                  _scheduleAutoHideChrome();
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: (railWidth - 2) / 2,
                      top: thumbHeight / 2,
                      height: maxTravel,
                      width: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                    if (_isUserDraggingSlider)
                      Positioned(
                        top: thumbTop + (thumbHeight - 28) / 2,
                        right: railWidth + 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cs.inverseSurface.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Text(
                            '$_currentPage / $pageCount',
                            style: TextStyle(
                              color: cs.onInverseSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: thumbTop,
                      left: (railWidth - thumbWidth) / 2,
                      width: thumbWidth,
                      height: thumbHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(
                              alpha: _isUserDraggingSlider ? 1.0 : 0.85),
                          borderRadius: BorderRadius.circular(thumbWidth / 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _updateScrubFromDrag(
      double localY, double maxTravel, double thumbHeight) {
    if (!_scrollController.hasClients ||
        !_scrollController.position.hasContentDimensions ||
        maxTravel <= 0) {
      return;
    }
    final clampedY = (localY - thumbHeight / 2).clamp(0.0, maxTravel);
    final fraction = clampedY / maxTravel;
    final targetOffset =
        fraction * _scrollController.position.maxScrollExtent;

    _scrollController.jumpTo(targetOffset);
    _onScroll();
  }

  Widget _buildStatusBody(ColorScheme cs, PdfViewerLoadState loadState) {
    if (loadState.hasError) {
      return Container(
        color: cs.surface,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, color: cs.error, size: 48),
                const SizedBox(height: 16),
                Text(
                  context.l10n.pdfViewerCannotOpenTitle,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  loadState.errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(context.l10n.goBack),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (loadState.isLoading) {
      return Container(
        color: cs.surface,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(strokeWidth: 2.5),
              const SizedBox(height: 16),
              Text(context.l10n.pdfViewerLoadingDocument),
            ],
          ),
        ),
      );
    }

    return Container(
      color: cs.surface,
      child: Center(child: Text(context.l10n.pdfViewerNoDocumentLoaded)),
    );
  }

  Widget _buildDocumentView(PdfViewerLoadState loadState) {
    final handle = loadState.handle!;

    return LayoutBuilder(
      builder: (context, constraints) {
        _lastLayoutWidth = constraints.maxWidth;
        final pageWidth = (constraints.maxWidth - _pageHorizontalMargin * 2)
            .clamp(80.0, constraints.maxWidth)
            .toDouble();
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final renderWidthPx = (pageWidth * dpr).clamp(1, 2200).round();

        final topInset = MediaQuery.paddingOf(context).top + 60;
        final bottomInset = MediaQuery.paddingOf(context).bottom + 60;
        _listTopPadding = topInset;

        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        if (viewport != _zoomViewport) {
          final resized = _zoomViewport != Size.zero;
          _zoomViewport = viewport;
          if (resized && !_zoomController.value.isIdentity()) {
            // A zoom is only valid for the screen it was made on.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _resetZoom();
            });
          }
        }

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _toggleChrome,
            onDoubleTapDown: (d) => _doubleTapDetails = d,
            onDoubleTap: _handleDoubleTap,
            child: InteractiveViewer(
              transformationController: _zoomController,
              minScale: 1.0,
              maxScale: 4.0,
              interactionEndFrictionCoefficient: kZoomInteractionEndFriction,
              // Kept inside the list's viewport by _onZoomTransformChanged, which
              // also needs to see the pan that would leave it.
              boundaryMargin: const EdgeInsets.all(double.infinity),
              // One finger scrolls the list; once zoomed in it pans the zoomed
              // window in both axes instead.
              panEnabled: _isZoomedIn,
              panAxis: PanAxis.free,
              onInteractionStart: (details) =>
                  _interactionPointers = details.pointerCount,
              onInteractionUpdate: (details) =>
                  _interactionPointers = details.pointerCount,
              onInteractionEnd: (_) => _interactionPointers = 0,
              child: ValueListenableBuilder<bool>(
                valueListenable: _listScrollLocked,
                builder: (context, locked, _) => ListView.builder(
                  controller: _scrollController,
                  physics: locked ? const NeverScrollableScrollPhysics() : null,
                  padding: EdgeInsets.only(
                    top: topInset,
                    bottom: bottomInset,
                    left: _pageHorizontalMargin,
                    right: _pageHorizontalMargin,
                  ),
                  itemCount: loadState.pageCount,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: _pageSpacing),
                      child: RepaintBoundary(
                        child: Center(
                          child: PdfPageView(
                            key: ValueKey('pdf_page_${handle}_$index'),
                            handle: handle,
                            pageIndex: index,
                            pageWidth: pageWidth,
                            renderWidthPx: renderWidthPx,
                            zoomStep: _zoomStepFor(index),
                            pageSizeCache: _pageSizes,
                            imageCache: _imageCache,
                            onSizeKnown: () {
                              if (mounted) setState(() {});
                            },
                            onRendererCrashed: _onRendererCrashed,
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
      },
    );
  }
}

class PdfImageCache {
  PdfImageCache() : capacity = 8;
  final int capacity;
  final Map<String, Uint8List> _entries = {};
  final List<String> _order = [];

  Uint8List? get(String key) => _entries[key];

  void put(String key, Uint8List bytes) {
    if (_entries.containsKey(key)) {
      _order.remove(key);
    } else if (_entries.length >= capacity) {
      final oldest = _order.removeAt(0);
      _entries.remove(oldest);
    }
    _entries[key] = bytes;
    _order.add(key);
  }
}

class PdfPageView extends ConsumerStatefulWidget {
  const PdfPageView({
    super.key,
    required this.handle,
    required this.pageIndex,
    required this.pageWidth,
    required this.renderWidthPx,
    this.zoomStep = 1,
    required this.pageSizeCache,
    required this.imageCache,
    this.onSizeKnown,
    this.onRendererCrashed,
  });

  final int handle;
  final int pageIndex;
  final double pageWidth;

  /// The width the page needs at 1x.
  final int renderWidthPx;

  /// How many times [renderWidthPx] to render at while the view is zoomed in
  /// on this page; see [pdfRenderWidthPx].
  final int zoomStep;
  final Map<int, PdfPageSize> pageSizeCache;
  final PdfImageCache imageCache;
  final VoidCallback? onSizeKnown;
  final VoidCallback? onRendererCrashed;

  @override
  ConsumerState<PdfPageView> createState() => _PdfPageViewState();
}

class _PdfPageViewState extends ConsumerState<PdfPageView> {
  Uint8List? _bytes;
  // Width, in pixels, that [_bytes] was rendered at.
  int? _bytesWidthPx;
  bool _hasError = false;
  double _aspectRatio = kPdfFallbackAspectRatio;
  // Bumped by every load; a load that finds it has moved on stops, so a slow
  // render can never replace the image of a newer request.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PdfPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final otherPage =
        oldWidget.pageIndex != widget.pageIndex ||
        oldWidget.handle != widget.handle;
    if (otherPage ||
        oldWidget.renderWidthPx != widget.renderWidthPx ||
        oldWidget.zoomStep != widget.zoomStep) {
      // A change of resolution keeps showing the current image until the new
      // one is ready; only a different page starts from nothing.
      if (otherPage) {
        _bytes = null;
        _bytesWidthPx = null;
      }
      _hasError = false;
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    bool superseded() => !mounted || generation != _generation;

    final pdfApi = ref.read(vaultPdfApiProvider);
    PdfPageSize size;
    final cachedSize = widget.pageSizeCache[widget.pageIndex];
    try {
      if (cachedSize != null) {
        size = cachedSize;
      } else {
        size = await pdfApi.getPdfPageSize(
          widget.handle,
          widget.pageIndex,
        );
        widget.pageSizeCache[widget.pageIndex] = size;
        widget.onSizeKnown?.call();
      }
    } catch (e) {
      if (!superseded()) setState(() => _hasError = true);
      if (isPdfRendererCrash(e)) widget.onRendererCrashed?.call();
      return;
    }
    if (superseded()) return;
    setState(() {
      if (size.width > 0 && size.height > 0) {
        _aspectRatio = size.width / size.height;
      } else {
        _aspectRatio = kPdfFallbackAspectRatio;
      }
    });

    final targetWidthPx = pdfRenderWidthPx(
      baseWidthPx: widget.renderWidthPx,
      zoomStep: widget.zoomStep,
      aspectRatio: _aspectRatio,
    );
    if (_bytes != null && _bytesWidthPx == targetWidthPx) return;

    // A page with nothing to show yet gets the quick 1x render first, then
    // the sharper one replaces it.
    if (_bytes == null && targetWidthPx != widget.renderWidthPx) {
      if (!await _renderAndShow(widget.renderWidthPx, generation)) return;
    }
    await _renderAndShow(targetWidthPx, generation);
  }

  /// Renders (or fetches from the cache) the page at [widthPx] and shows it.
  /// False if that did not end with the image on screen: the render failed, or
  /// a newer load took over meanwhile.
  Future<bool> _renderAndShow(int widthPx, int generation) async {
    final pdfApi = ref.read(vaultPdfApiProvider);
    final heightPx = (widthPx / _aspectRatio).round();
    final cacheKey = '${widget.handle}:${widget.pageIndex}:$widthPx';
    var bytes = widget.imageCache.get(cacheKey);
    if (bytes == null) {
      try {
        bytes = await pdfApi.renderPdfPage(
          widget.handle,
          widget.pageIndex,
          widthPx,
          heightPx,
        );
        widget.imageCache.put(cacheKey, bytes);
      } catch (e) {
        // A failed sharper render leaves the image already on screen alone.
        if (mounted && generation == _generation && _bytes == null) {
          setState(() => _hasError = true);
        }
        if (isPdfRendererCrash(e)) widget.onRendererCrashed?.call();
        return false;
      }
    }
    if (!mounted || generation != _generation) return false;
    final shown = bytes;
    setState(() {
      _bytes = shown;
      _bytesWidthPx = widthPx;
      _hasError = false;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    double ar = _aspectRatio;
    if (ar <= 0 || ar.isNaN || ar.isInfinite) {
      ar = kPdfFallbackAspectRatio;
    }
    final pageHeight = (widget.pageWidth / ar).clamp(10.0, 20000.0);

    Widget inner;
    if (_hasError) {
      inner = Center(
        child: Icon(Icons.broken_image_outlined, color: cs.error, size: 40),
      );
    } else if (_bytes == null) {
      inner = const Center(
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    } else {
      inner = Image.memory(
        _bytes!,
        // Stable across resolutions of the same page, with gapless playback,
        // so a sharper render replaces the old image without a blank frame.
        key: ValueKey('pdf_bytes_${widget.handle}_${widget.pageIndex}'),
        width: widget.pageWidth,
        height: pageHeight,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      );
    }

    return Container(
      width: widget.pageWidth,
      height: pageHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: inner,
    );
  }
}

class _PdfChromeButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _PdfChromeButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class PdfGoToPageDialog extends StatefulWidget {
  final int currentPage;
  final int pageCount;

  const PdfGoToPageDialog({
    super.key,
    required this.currentPage,
    required this.pageCount,
  });

  @override
  State<PdfGoToPageDialog> createState() => _GoToPageDialogState();
}

class _GoToPageDialogState extends State<PdfGoToPageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentPage.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.pdfViewerGoToPageTitle),
      content: TextField(
        enableIMEPersonalizedLearning: false,
        controller: _controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          hintText: context.l10n.pdfViewerPageNumberHint(widget.pageCount),
          labelText: context.l10n.pdfViewerPageLabel,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(context.l10n.pdfViewerGoButton),
        ),
      ],
    );
  }
}