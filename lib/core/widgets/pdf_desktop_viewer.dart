import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_pdf_api.dart' show PdfPageSize;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/widgets/pdf_render_scale.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_base.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_load_controller.dart';

/// The PDF viewer on Linux and Windows.
///
/// Pages come through the same calls as Android's fallback viewer ([PdfViewerBase]), answered by the desktop engine;
/// this is what differs: a mouse, a keyboard and a wide window. Zooming changes the width pages are laid out and
/// rendered at, so text stays sharp. There is no `InteractiveViewer` here: it takes every wheel notch as a zoom.
class PdfDesktopViewer extends ConsumerStatefulWidget {
  const PdfDesktopViewer({
    super.key,
    this.container,
    this.pdfPath,
    this.localUri,
    required this.title,
  });

  final MountedContainer? container;
  final String? pdfPath;
  final String? localUri;
  final String title;

  @override
  ConsumerState<PdfDesktopViewer> createState() => _PdfDesktopViewerState();
}

class _PdfDesktopViewerState extends ConsumerState<PdfDesktopViewer> {
  static const _margin = 16.0;
  static const _spacing = 16.0;

  /// At 100% a page is as wide as the window, up to this.
  static const _maxFitWidth = 960.0;
  static const _minZoom = 0.25;
  static const _maxZoom = 5.0;
  static const _zoomFactor = 1.2;
  static const _maxRenderWidthPx = 3000;
  static const _arrowStep = 80.0;
  static const _settleDelay = Duration(milliseconds: 200);

  /// Page sizes are read ahead so scrolling to a page lands on it; past this many, as pages are shown.
  static const _maxSizesReadAhead = 5000;

  static int _serial = 0;

  // A session of its own: the same file open in two tabs must not share (and close) one handle.
  final String _sessionKey = 'desktop-pdf:${_serial++}';

  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  final _focus = FocusNode(debugLabel: 'pdf');
  final _imageCache = PdfImageCache();
  final Map<int, PdfPageSize> _pageSizes = {};

  double _zoom = 1.0;
  int _page = 1;
  Size _viewport = Size.zero;
  int _renderWidthPx = 0;
  int _wantedRenderWidthPx = 0;
  Timer? _settleTimer;
  double _pinchStartZoom = 1.0;
  bool _sizesRequested = false;

  int get _pageCount => ref.read(pdfViewerLoadProvider(_sessionKey)).pageCount;

  double get _fitWidth =>
      math.max(80.0, math.min(_viewport.width - _margin * 2, _maxFitWidth));

  double get _pageWidth => _fitWidth * _zoom;

  double _aspectRatio(int index) {
    final size = _pageSizes[index] ?? _pageSizes[0];
    if (size == null || size.width <= 0 || size.height <= 0) {
      return kPdfFallbackAspectRatio;
    }
    return size.width / size.height;
  }

  double _pageHeight(int index) =>
      (_pageWidth / _aspectRatio(index)).clamp(10.0, 20000.0).toDouble();

  /// Where page [index] starts in the list.
  double _offsetOf(int index) {
    var offset = _margin;
    for (var i = 0; i < index; i++) {
      offset += _pageHeight(i) + _spacing;
    }
    return offset;
  }

  /// The page at [offset] in the list, and how far into it that is, as a fraction of its height.
  (int, double) _locate(double offset) {
    var top = _margin;
    final count = _pageCount;
    for (var i = 0; i < count; i++) {
      final height = _pageHeight(i);
      if (offset < top + height + _spacing || i == count - 1) {
        return (i, ((offset - top) / height).clamp(0.0, 1.0).toDouble());
      }
      top += height + _spacing;
    }
    return (0, 0);
  }

  @override
  void initState() {
    super.initState();
    _vertical.addListener(_onScroll);
    // The error texts come from context.l10n, which initState may not read yet.
    Future.microtask(() {
      if (!mounted) return;
      final l10n = context.l10n;
      final notifier = ref.read(pdfViewerLoadProvider(_sessionKey).notifier);
      final container = widget.container;
      final path = widget.pdfPath;
      final localUri = widget.localUri;
      if (container != null && path != null) {
        notifier.openVaultPdf(container, path, l10n);
      } else if (localUri != null && localUri.isNotEmpty) {
        notifier.openLocalPdf(localUri, l10n);
      } else {
        notifier.setNoSourceError(l10n.pdfViewerNoSourceProvided);
      }
    });
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    _vertical.dispose();
    _horizontal.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _readPageSizes(int handle, int count) async {
    if (!mounted) return;
    final api = ref.read(vaultPdfApiProvider);
    final end = math.min(count, _maxSizesReadAhead);
    for (var i = 0; i < end; i++) {
      if (_pageSizes.containsKey(i)) continue;
      try {
        final size = await api.getPdfPageSize(handle, i);
        if (!mounted) return;
        _pageSizes[i] = size;
      } catch (e) {
        if (mounted && isPdfRendererCrash(e)) _onRendererCrashed();
        break;
      }
      if (i == 0 || i % 200 == 199) setState(() {});
    }
    if (mounted) setState(() {});
  }

  void _onRendererCrashed() {
    if (!mounted) return;
    ref
        .read(pdfViewerLoadProvider(_sessionKey).notifier)
        .markRendererCrashed(context.l10n);
  }

  void _onScroll() {
    if (!_vertical.hasClients || _pageCount <= 0) return;
    final position = _vertical.position;
    // The page a third of the way down is the one being read; at the very end it is the last one.
    final page =
        position.pixels >= position.maxScrollExtent &&
            position.maxScrollExtent > 0
        ? _pageCount
        : _locate(position.pixels + _viewport.height / 3).$1 + 1;
    if (page != _page) setState(() => _page = page);
  }

  void _scrollBy(ScrollController controller, double delta) {
    if (!controller.hasClients) return;
    final position = controller.position;
    controller.jumpTo(
      (position.pixels + delta)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble(),
    );
  }

  void _goToPage(int page) {
    if (!_vertical.hasClients || _pageCount <= 0) return;
    final index = (page - 1).clamp(0, _pageCount - 1);
    final offset = index == 0 ? 0.0 : _offsetOf(index) - _spacing / 2;
    _vertical.jumpTo(
      offset.clamp(0.0, _vertical.position.maxScrollExtent).toDouble(),
    );
  }

  /// Zooms, keeping what is under [anchor] (the middle of the view otherwise) where it is.
  void _setZoom(double zoom, {Offset? anchor}) {
    final next = zoom.clamp(_minZoom, _maxZoom).toDouble();
    if (next == _zoom) return;
    final at = anchor ?? _viewport.center(Offset.zero);
    (int, double)? read;
    var x = 0.0;
    if (_vertical.hasClients) read = _locate(_vertical.offset + at.dy);
    if (_horizontal.hasClients) {
      final width = math.max(_viewport.width, _pageWidth + _margin * 2);
      x = (_horizontal.offset + at.dx) / width;
    }
    setState(() => _zoom = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (read != null && _vertical.hasClients) {
        final (index, fraction) = read;
        final offset = _offsetOf(index) + fraction * _pageHeight(index) - at.dy;
        _vertical.jumpTo(
          offset.clamp(0.0, _vertical.position.maxScrollExtent).toDouble(),
        );
      }
      if (_horizontal.hasClients) {
        final width = math.max(_viewport.width, _pageWidth + _margin * 2);
        _horizontal.jumpTo(
          (x * width - at.dx)
              .clamp(0.0, _horizontal.position.maxScrollExtent)
              .toDouble(),
        );
      }
    });
  }

  void _onPointerSignal(PointerSignalEvent event) {
    final keys = HardwareKeyboard.instance;
    final double factor;
    if (event is PointerScaleEvent) {
      factor = event.scale;
    } else if (event is PointerScrollEvent &&
        (keys.isControlPressed || keys.isMetaPressed)) {
      factor = math.exp(-event.scrollDelta.dy / 500);
    } else {
      return; // the lists scroll
    }
    // This listener is asked before the scroll views under it, so claiming the event keeps them still.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _setZoom(_zoom * factor, anchor: event.localPosition),
    );
  }

  Future<void> _showGoToPageDialog() async {
    final count = _pageCount;
    if (count <= 0) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => PdfGoToPageDialog(currentPage: _page, pageCount: count),
    );
    if (!mounted) return;
    _focus.requestFocus();
    final page = int.tryParse(text?.trim() ?? '');
    if (page != null && page >= 1 && page <= count) _goToPage(page);
  }

  Map<ShortcutActivator, VoidCallback> get _shortcuts {
    void screen(double direction) =>
        _scrollBy(_vertical, direction * _viewport.height * 0.9);
    void sideways(int direction) {
      // Left and right pan a page wider than the window, and turn pages otherwise.
      if (_horizontal.hasClients && _horizontal.position.maxScrollExtent > 0) {
        _scrollBy(_horizontal, direction * _arrowStep);
      } else {
        _goToPage(_page + direction);
      }
    }

    void zoomIn() => _setZoom(_zoom * _zoomFactor);
    void zoomOut() => _setZoom(_zoom / _zoomFactor);
    void fit() => _setZoom(1);

    return {
      const SingleActivator(LogicalKeyboardKey.pageDown): () => screen(1),
      const SingleActivator(LogicalKeyboardKey.pageUp): () => screen(-1),
      const SingleActivator(LogicalKeyboardKey.space): () => screen(1),
      const SingleActivator(LogicalKeyboardKey.space, shift: true): () =>
          screen(-1),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          _scrollBy(_vertical, _arrowStep),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          _scrollBy(_vertical, -_arrowStep),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => sideways(1),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => sideways(-1),
      const SingleActivator(LogicalKeyboardKey.home): () => _goToPage(1),
      const SingleActivator(LogicalKeyboardKey.end): () =>
          _scrollBy(_vertical, double.maxFinite),
      // "+" is its own key on many layouts, and shifted "=" on others.
      const SingleActivator(LogicalKeyboardKey.add, control: true): zoomIn,
      const SingleActivator(LogicalKeyboardKey.add, control: true, shift: true):
          zoomIn,
      const SingleActivator(LogicalKeyboardKey.equal, control: true): zoomIn,
      const SingleActivator(
        LogicalKeyboardKey.equal,
        control: true,
        shift: true,
      ): zoomIn,
      const SingleActivator(LogicalKeyboardKey.numpadAdd, control: true):
          zoomIn,
      const SingleActivator(LogicalKeyboardKey.minus, control: true): zoomOut,
      const SingleActivator(LogicalKeyboardKey.numpadSubtract, control: true):
          zoomOut,
      const SingleActivator(LogicalKeyboardKey.digit0, control: true): fit,
      const SingleActivator(LogicalKeyboardKey.numpad0, control: true): fit,
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          Navigator.of(context).maybePop(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pdfViewerLoadProvider(_sessionKey));
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return CallbackShortcuts(
      bindings: _shortcuts,
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        child: CaptionScaffold(
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: state.isReady
              ? [
                  Tooltip(
                    message: l10n.pdfViewerGoToPageTitle,
                    child: TextButton(
                      onPressed: _showGoToPageDialog,
                      child: Text(l10n.xOfYCounter(_page, state.pageCount)),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_rounded),
                    tooltip: l10n.videoEditorZoomOut,
                    onPressed: _zoom > _minZoom
                        ? () => _setZoom(_zoom / _zoomFactor)
                        : null,
                  ),
                  Tooltip(
                    message: l10n.videoEditorZoomFit,
                    child: TextButton(
                      onPressed: () => _setZoom(1),
                      child: Text('${(_zoom * 100).round()}%'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_rounded),
                    tooltip: l10n.videoEditorZoomIn,
                    onPressed: _zoom < _maxZoom
                        ? () => _setZoom(_zoom * _zoomFactor)
                        : null,
                  ),
                ]
              : null,
          backgroundColor: state.isReady
              ? (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF161616)
                    : const Color(0xFFE6E6EA))
              : cs.surface,
          body: state.isReady ? _buildDocument(state) : _buildStatus(state),
        ),
      ),
    );
  }

  Widget _buildStatus(PdfViewerLoadState state) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: state.hasError
              ? [
                  Icon(Icons.error_outline_rounded, color: cs.error, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    l10n.pdfViewerCannotOpenTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(l10n.goBack),
                  ),
                ]
              : [
                  const CircularProgressIndicator(strokeWidth: 2.5),
                  const SizedBox(height: 16),
                  Text(l10n.pdfViewerLoadingDocument),
                ],
        ),
      ),
    );
  }

  Widget _buildDocument(PdfViewerLoadState state) {
    final handle = state.handle!;
    if (!_sizesRequested) {
      _sizesRequested = true;
      // After this build: the read-ahead calls setState, at once for a document with no pages.
      unawaited(
        Future.microtask(() => _readPageSizes(handle, state.pageCount)),
      );
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        final pageWidth = _pageWidth;
        final wanted = (pageWidth * dpr).round().clamp(1, _maxRenderWidthPx);
        if (_renderWidthPx == 0) {
          _renderWidthPx = _wantedRenderWidthPx = wanted;
        } else if (wanted != _wantedRenderWidthPx) {
          // Render again only once zooming or resizing has stopped; until then the pages are just scaled.
          _wantedRenderWidthPx = wanted;
          _settleTimer?.cancel();
          _settleTimer = Timer(_settleDelay, () {
            if (mounted) setState(() => _renderWidthPx = _wantedRenderWidthPx);
          });
        }

        final count = state.pageCount;
        final pages = ListView.custom(
          controller: _vertical,
          padding: const EdgeInsets.symmetric(vertical: _margin),
          // Known extents let a jump to page 500 skip the 499 before it.
          itemExtentBuilder: (index, _) =>
              index < count ? _pageHeight(index) + _spacing : null,
          childrenDelegate: _PageDelegate(
            (context, index) => Align(
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                child: PdfPageView(
                  key: ValueKey('pdf_page_${handle}_$index'),
                  handle: handle,
                  pageIndex: index,
                  pageWidth: pageWidth,
                  renderWidthPx: _renderWidthPx,
                  pageSizeCache: _pageSizes,
                  imageCache: _imageCache,
                  onSizeKnown: () {
                    if (mounted) setState(() {});
                  },
                  onRendererCrashed: _onRendererCrashed,
                ),
              ),
            ),
            childCount: count,
            totalExtent: _offsetOf(count) - _margin,
          ),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            // The automatic scrollbar would sit at the right edge of the pages, off screen when zoomed in.
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: Scrollbar(
                controller: _vertical,
                notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
                child: Scrollbar(
                  controller: _horizontal,
                  notificationPredicate: (n) =>
                      n.metrics.axis == Axis.horizontal,
                  child: SingleChildScrollView(
                    controller: _horizontal,
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: math.max(
                        constraints.maxWidth,
                        pageWidth + _margin * 2,
                      ),
                      height: constraints.maxHeight,
                      child: pages,
                    ),
                  ),
                ),
              ),
            ),
            Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _focus.requestFocus(),
              onPointerSignal: _onPointerSignal,
              onPointerPanZoomStart: (_) => _pinchStartZoom = _zoom,
              onPointerPanZoomUpdate: (e) {
                if (e.scale != 1) {
                  _setZoom(_pinchStartZoom * e.scale, anchor: e.localPosition);
                }
              },
            ),
          ],
        );
      },
    );
  }
}

/// The list would otherwise guess its length from the pages on screen, and a jump near the end of a document with
/// mixed page sizes would stop short. Every extent is known, so say it.
class _PageDelegate extends SliverChildBuilderDelegate {
  _PageDelegate(
    super.builder, {
    required super.childCount,
    required this.totalExtent,
  });

  final double totalExtent;

  @override
  double? estimateMaxScrollOffset(
    int firstIndex,
    int lastIndex,
    double leadingScrollOffset,
    double trailingScrollOffset,
  ) => totalExtent;
}
