import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ve_desktop_transfer/ve_desktop_transfer.dart'
    show DesktopPrintOutcome, VeDesktopPrint;
import 'package:vaultexplorer/core/api/vault_pdf_api.dart'
    show PdfPageLink, PdfPageSize;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart'
    show AppBannerTone;
import 'package:vaultexplorer/core/widgets/pdf_desktop_overlays.dart';
import 'package:vaultexplorer/core/widgets/pdf_desktop_text_controller.dart';
import 'package:vaultexplorer/core/widgets/pdf_page_text.dart';
import 'package:vaultexplorer/core/widgets/pdf_render_scale.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_base.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_load_controller.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/features/settings/keyboard_shortcuts_screen.dart';

/// The PDF viewer on Linux and Windows.
///
/// Pages come through the same calls as Android's fallback viewer ([PdfViewerBase]), answered by the desktop engine;
/// this is what differs: a mouse, a keyboard and a wide window. Zooming changes the width pages are laid out and
/// rendered at, so text stays sharp. There is no `InteractiveViewer` here: it takes every wheel notch as a zoom.
///
/// What Android's sandboxed viewer brings with it (selecting and copying text, finding in the document, links,
/// passwords) is done here over the text the renderer reads from each page; see [PdfDesktopTextController].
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
  static const _findDelay = Duration(milliseconds: 250);
  static const _scrollbarWidth = 14.0;
  static const _autoScrollEdge = 32.0;
  static const _multiClickDistance = 6.0;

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

  PdfDesktopTextController? _text;

  // Find in document.
  final _findText = TextEditingController();
  final _findFocus = FocusNode(debugLabel: 'pdf-find');
  bool _findOpen = false;
  Timer? _findTimer;
  int _revealed = 0;

  // Selecting with the mouse.
  int? _dragPointer;
  Offset _downAt = Offset.zero;
  Offset _dragAt = Offset.zero;
  bool _dragged = false;
  int _clicks = 0;
  Duration _lastClickTime = Duration.zero;
  (PdfTextPosition, PdfTextPosition)? _anchorRange;
  PdfPageLink? _pressedLink;
  Timer? _autoScroll;
  MouseCursor _cursor = MouseCursor.defer;
  String? _hoveredUri;

  // Printing.
  bool _printing = false;
  bool _cancelPrint = false;
  int? _printingPage;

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
    Future.microtask(_open);
  }

  void _open([String? password]) {
    if (!mounted) return;
    final l10n = context.l10n;
    final notifier = ref.read(pdfViewerLoadProvider(_sessionKey).notifier);
    final container = widget.container;
    final path = widget.pdfPath;
    final localUri = widget.localUri;
    if (container != null && path != null) {
      notifier.openVaultPdf(container, path, l10n, password: password);
    } else if (localUri != null && localUri.isNotEmpty) {
      notifier.openLocalPdf(localUri, l10n, password: password);
    } else {
      notifier.setNoSourceError(l10n.pdfViewerNoSourceProvided);
    }
  }

  @override
  void dispose() {
    _cancelPrint = true;
    _settleTimer?.cancel();
    _findTimer?.cancel();
    _autoScroll?.cancel();
    _text?.dispose();
    _findText.dispose();
    _findFocus.dispose();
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

  // ── text: pointing, selecting, copying ────────────────────────────────────

  PdfDesktopTextController _textFor(int handle, int pageCount) {
    final known = _text;
    if (known != null && known.handle == handle) return known;
    known?.dispose();
    final created = PdfDesktopTextController(
      api: ref.read(vaultPdfApiProvider),
      handle: handle,
      pageCount: pageCount,
      onError: (e) {
        if (isPdfRendererCrash(e)) _onRendererCrashed();
      },
    )..addListener(_onTextChanged);
    _text = created;
    _revealed = 0;
    // The title bar's shortcuts work from the start; the document's need it focused.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
    return created;
  }

  void _onTextChanged() {
    final text = _text;
    if (text == null || text.reveals == _revealed) return;
    _revealed = text.reveals;
    final match = text.currentMatch;
    if (match != null) unawaited(_reveal(match));
  }

  /// Where the left edge of the pages is within the horizontally scrolled content.
  double get _contentPageLeft =>
      (math.max(_viewport.width, _pageWidth + _margin * 2) - _pageWidth) / 2;

  /// The page under [local] (a point of the view) and where on it, as fractions of the page. Off the page, the
  /// fractions are outside 0..1.
  ({int page, double x, double y})? _hit(Offset local) {
    if (!_vertical.hasClients || _pageCount <= 0) return null;
    final contentY = _vertical.offset + local.dy;
    final page = _locate(contentY).$1;
    final left =
        _contentPageLeft - (_horizontal.hasClients ? _horizontal.offset : 0);
    return (
      page: page,
      x: (local.dx - left) / _pageWidth,
      y: (contentY - _offsetOf(page)) / _pageHeight(page),
    );
  }

  PdfPageLink? _linkAt(({int page, double x, double y}) hit) {
    for (final link in _text?.linksOn(hit.page) ?? const <PdfPageLink>[]) {
      if (hit.x >= link.left &&
          hit.x <= link.right &&
          hit.y >= link.top &&
          hit.y <= link.bottom) {
        return link;
      }
    }
    return null;
  }

  bool _onScrollbar(Offset local) {
    bool scrolls(ScrollController c) =>
        c.hasClients && c.position.maxScrollExtent > 0;
    return (local.dx > _viewport.width - _scrollbarWidth &&
            scrolls(_vertical)) ||
        (local.dy > _viewport.height - _scrollbarWidth && scrolls(_horizontal));
  }

  void _onPointerDown(PointerDownEvent event) {
    _focus.requestFocus();
    // Fingers and pens scroll; only the mouse selects.
    if (event.kind != PointerDeviceKind.mouse) return;
    if (event.buttons == kSecondaryMouseButton) {
      unawaited(_showContextMenu(event.position));
      return;
    }
    if (event.buttons != kPrimaryMouseButton ||
        _onScrollbar(event.localPosition)) {
      return;
    }
    final hit = _hit(event.localPosition);
    if (hit == null) return;

    final again =
        event.timeStamp - _lastClickTime < kDoubleTapTimeout &&
        (event.localPosition - _downAt).distance < _multiClickDistance;
    _clicks = again ? _clicks % 3 + 1 : 1;
    _lastClickTime = event.timeStamp;
    _dragPointer = event.pointer;
    _downAt = _dragAt = event.localPosition;
    _dragged = false;
    final extend = HardwareKeyboard.instance.isShiftPressed;
    _pressedLink = _clicks == 1 && !extend ? _linkAt(hit) : null;
    _startSelection(hit, extend: extend);
  }

  void _startSelection(
    ({int page, double x, double y}) hit, {
    required bool extend,
  }) {
    final controller = _text;
    if (controller == null) return;
    final text = controller.placed(hit.page);
    final caret = text?.caretAt(hit.x, hit.y);
    if (text == null || caret == null) {
      _anchorRange = null;
      if (!extend) controller.clearSelection();
      return;
    }
    final here = PdfTextPosition(hit.page, caret);
    final anchor = controller.anchor;
    if (extend && anchor != null) {
      _anchorRange = (anchor, anchor);
      controller.select(anchor, here);
      return;
    }
    var range = (here, here);
    if (_clicks > 1) {
      // A double click takes the word, a triple click the line.
      final index = text.charAt(hit.x, hit.y) ?? math.max(0, caret - 1);
      final unit = _clicks == 2 ? text.wordAt(index) : text.lineAt(index);
      range = (
        PdfTextPosition(hit.page, unit.start),
        PdfTextPosition(hit.page, unit.end),
      );
    }
    _anchorRange = range;
    controller.select(range.$1, range.$2);
  }

  void _extendSelection() {
    final controller = _text;
    final anchored = _anchorRange;
    final hit = _hit(_dragAt);
    if (controller == null || anchored == null || hit == null) return;
    final text = controller.placed(hit.page);
    if (text == null) {
      controller.ensure(hit.page);
      return;
    }
    // A page without text is taken whole or not at all.
    final caret = text.caretAt(hit.x, hit.y) ?? (hit.y < 0.5 ? 0 : text.length);
    var start = caret;
    var end = caret;
    if (_clicks > 1 && text.length > 0) {
      final index = text.charAt(hit.x, hit.y) ?? math.max(0, caret - 1);
      final unit = _clicks == 2 ? text.wordAt(index) : text.lineAt(index);
      start = unit.start;
      end = unit.end;
    }
    final from = PdfTextPosition(hit.page, start);
    final to = PdfTextPosition(hit.page, end);
    final (first, last) = anchored;
    if (from.compareTo(first) < 0) {
      controller.select(last, from);
    } else {
      controller.select(first, to.compareTo(last) > 0 ? to : last);
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _dragPointer) return;
    _dragAt = event.localPosition;
    if (!_dragged && (_dragAt - _downAt).distance < 4) return;
    _dragged = true;
    _extendSelection();
    if (_edgeOverrun == Offset.zero) {
      _autoScroll?.cancel();
      _autoScroll = null;
    } else {
      _autoScroll ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
        final overrun = _edgeOverrun;
        _scrollBy(_vertical, overrun.dy / 2);
        _scrollBy(_horizontal, overrun.dx / 2);
        _extendSelection();
      });
    }
  }

  /// How far the mouse is past the edge strips of the view, while dragging.
  Offset get _edgeOverrun {
    double past(double at, double size) {
      if (at < _autoScrollEdge) return at - _autoScrollEdge;
      if (at > size - _autoScrollEdge) return at - (size - _autoScrollEdge);
      return 0;
    }

    return Offset(
      past(_dragAt.dx, _viewport.width),
      past(_dragAt.dy, _viewport.height),
    );
  }

  void _onPointerUp(PointerUpEvent event) {
    if (event.pointer != _dragPointer) return;
    final link = _dragged ? null : _pressedLink;
    _endDrag();
    if (link != null) unawaited(_follow(link));
  }

  void _endDrag() {
    _dragPointer = null;
    _pressedLink = null;
    _autoScroll?.cancel();
    _autoScroll = null;
  }

  void _onHover(PointerHoverEvent event) {
    final hit = _onScrollbar(event.localPosition)
        ? null
        : _hit(event.localPosition);
    final link = hit == null ? null : _linkAt(hit);
    final onText =
        hit != null &&
        link == null &&
        _text?.placed(hit.page)?.charAt(hit.x, hit.y) != null;
    _setCursor(
      link != null
          ? SystemMouseCursors.click
          : onText
          ? SystemMouseCursors.text
          : MouseCursor.defer,
      link?.uri,
    );
  }

  void _setCursor(MouseCursor cursor, String? uri) {
    if (cursor == _cursor && uri == _hoveredUri) return;
    setState(() {
      _cursor = cursor;
      _hoveredUri = uri;
    });
  }

  Future<void> _showContextMenu(Offset globalPosition) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final l10n = context.l10n;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        overlay.globalToLocal(globalPosition) & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          value: 'copy',
          enabled: _text?.hasSelection ?? false,
          child: Text(l10n.copy),
        ),
        PopupMenuItem(value: 'all', child: Text(l10n.selectAll)),
      ],
    );
    if (!mounted) return;
    _focus.requestFocus();
    if (choice == 'copy') await _copySelection();
    if (choice == 'all') _text?.selectAll();
  }

  Future<void> _copySelection() async {
    final text = await _text?.selectedText();
    if (!mounted || text == null || text.isEmpty) return;
    await _copy(text);
  }

  Future<void> _copy(String value) async {
    // What comes out of a vault stays out of the clipboard's history and cloud sync where the system allows it.
    if (widget.container != null &&
        await ref
            .read(vaultFileIoApiProvider)
            .setSensitiveClipboardText(value)) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: value));
  }

  // ── links ─────────────────────────────────────────────────────────────────

  Future<void> _follow(PdfPageLink link) async {
    final page = link.page;
    if (page != null) {
      _goToPage(page + 1);
      return;
    }
    final uri = link.uri;
    if (uri == null) return;
    final l10n = context.l10n;
    // Asked first: opening it tells another program, and the network, something about the document.
    final choice = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.openAction),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SelectableText(uri),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop('copy'),
            child: Text(l10n.copy),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop('open'),
            child: Text(l10n.openAction),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _focus.requestFocus();
    if (choice == 'copy') {
      await _copy(uri);
    } else if (choice == 'open') {
      final opened = await ref.read(vaultFileIoApiProvider).launchUrl(uri);
      if (!opened && mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.couldNotOpenLinkMessage,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  // ── find ──────────────────────────────────────────────────────────────────

  void _openFind() {
    if (_text == null) return;
    setState(() => _findOpen = true);
    _findText.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _findText.text.length,
    );
    _findFocus.requestFocus();
    if (_findText.text.isNotEmpty && _text?.query != _findText.text) {
      _runSearch();
    }
  }

  void _closeFind() {
    _findTimer?.cancel();
    _text?.clearSearch();
    setState(() => _findOpen = false);
    _focus.requestFocus();
  }

  void _onFindChanged(String _) {
    _findTimer?.cancel();
    _findTimer = Timer(_findDelay, _runSearch);
  }

  void _runSearch() {
    _findTimer?.cancel();
    final controller = _text;
    if (controller != null) {
      unawaited(controller.search(_findText.text, fromPage: _page - 1));
    }
  }

  void _findStep(int direction) {
    final controller = _text;
    if (controller == null) return;
    if (!_findOpen) {
      _openFind();
    } else if (controller.query != _findText.text) {
      _runSearch(); // Enter before the delay is up
    } else if (direction > 0) {
      controller.next();
    } else {
      controller.previous();
    }
  }

  Future<void> _reveal(PdfMatch match) async {
    final controller = _text;
    if (controller == null) return;
    final text = await controller.loadPlaced(match.page);
    if (!mounted || controller.currentMatch != match || !_vertical.hasClients) {
      return;
    }
    final rects = text.rectsBetween(match.start, match.end);
    final rect = rects.isEmpty
        ? (left: 0.0, top: 0.0, right: 0.0, bottom: 0.0)
        : rects.first;

    final height = _pageHeight(match.page);
    final top = _offsetOf(match.page) + rect.top * height;
    final bottom = _offsetOf(match.page) + rect.bottom * height;
    final vertical = _vertical.position;
    // The find bar covers the top of the view.
    if (top < vertical.pixels + 64 ||
        bottom > vertical.pixels + _viewport.height - 40) {
      _vertical.jumpTo(
        (top - _viewport.height * 0.35)
            .clamp(0.0, vertical.maxScrollExtent)
            .toDouble(),
      );
    }
    if (_horizontal.hasClients && _horizontal.position.maxScrollExtent > 0) {
      final left = _contentPageLeft + rect.left * _pageWidth;
      final right = _contentPageLeft + rect.right * _pageWidth;
      if (left < _horizontal.offset ||
          right > _horizontal.offset + _viewport.width) {
        _horizontal.jumpTo(
          (left - _viewport.width / 2)
              .clamp(0.0, _horizontal.position.maxScrollExtent)
              .toDouble(),
        );
      }
    }
  }

  // ── print ─────────────────────────────────────────────────────────────────

  Future<void> _print() async {
    final state = ref.read(pdfViewerLoadProvider(_sessionKey));
    if (!state.isReady || _printing) return;
    final handle = state.handle!;
    final api = ref.read(vaultPdfApiProvider);
    _cancelPrint = false;
    setState(() => _printing = true);

    final outcome = await VeDesktopPrint.instance.printPages(
      viewId: View.of(context).viewId,
      jobName: 'VaultExplorer - ${widget.title}', // as on Android
      pageCount: state.pageCount,
      currentPage: _page - 1,
      render: (page, areaWidth, areaHeight) async {
        if (!mounted || _cancelPrint) return null;
        setState(() => _printingPage = page);
        try {
          final size = await api.getPdfPageSize(handle, page);
          final fit = pdfPrintSize(
            pageWidth: size.width,
            pageHeight: size.height,
            areaWidth: areaWidth,
            areaHeight: areaHeight,
          );
          final png = await api.renderPdfPage(
            handle,
            page,
            fit.width,
            fit.height,
            forPrint: true,
            turned: fit.turned,
          );
          return !mounted || _cancelPrint ? null : png;
        } catch (e) {
          if (mounted && isPdfRendererCrash(e)) _onRendererCrashed();
          rethrow;
        }
      },
    );

    if (!mounted) return;
    setState(() {
      _printing = false;
      _printingPage = null;
    });
    _focus.requestFocus();
    if (outcome == DesktopPrintOutcome.failed) {
      showAppSnackBar(
        context,
        message: context.l10n.pdfViewerPrintFailed,
        tone: AppBannerTone.error,
      );
    }
  }

  // ── keyboard ──────────────────────────────────────────────────────────────

  void _onEscape() {
    if (_printing) {
      setState(() => _cancelPrint = true);
    } else if (_findOpen) {
      _closeFind();
    } else if (_text?.hasSelection ?? false) {
      _text?.clearSelection();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  /// Work wherever the focus is in the viewer, the find field included.
  Map<ShortcutActivator, VoidCallback> _buildViewerShortcuts(
    KeyboardShortcutBindings bindings, {
    required bool isMac,
  }) {
    void zoomIn() => _setZoom(_zoom * _zoomFactor);
    void zoomOut() => _setZoom(_zoom / _zoomFactor);
    void fit() => _setZoom(1);

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.escape): _onEscape,
    };
    bindings.addActivators(
      shortcuts,
      ShortcutAction.appShowShortcuts,
      () => unawaited(
        showKeyboardShortcutsModal(
          context,
          initialGroup: ShortcutGroup.pdfViewer,
        ),
      ),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfFind,
      _openFind,
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfPrint,
      () => unawaited(_print()),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfFindNext,
      () => _findStep(1),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfFindPrevious,
      () => _findStep(-1),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfZoomIn,
      zoomIn,
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfZoomOut,
      zoomOut,
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfFitZoom,
      fit,
      isMac: isMac,
    );
    return shortcuts;
  }

  /// Only while the document has the focus: in the find field these keys edit the query.
  Map<ShortcutActivator, VoidCallback> _buildDocumentShortcuts(
    KeyboardShortcutBindings bindings, {
    required bool isMac,
  }) {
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

    void copy() => unawaited(_copySelection());

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          _scrollBy(_vertical, _arrowStep),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          _scrollBy(_vertical, -_arrowStep),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => sideways(1),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => sideways(-1),
    };
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfCopy,
      copy,
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfSelectAll,
      () => _text?.selectAll(),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfPageNext,
      () => screen(1),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfPagePrevious,
      () => screen(-1),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfFirstPage,
      () => _goToPage(1),
      isMac: isMac,
    );
    bindings.addActivators(
      shortcuts,
      ShortcutAction.pdfLastPage,
      () => _scrollBy(_vertical, double.maxFinite),
      isMac: isMac,
    );
    return shortcuts;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pdfViewerLoadProvider(_sessionKey));
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;

    return ValueListenableBuilder<KeyboardShortcutBindings>(
      valueListenable: appShortcutsNotifier,
      builder: (context, bindings, child) => CallbackShortcuts(
        bindings: _buildViewerShortcuts(bindings, isMac: isMac),
        child: child!,
      ),
      child: Focus(
        autofocus: true,
        child: CaptionScaffold(
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: state.isReady
              ? [
                  IconButton(
                    icon: const Icon(Icons.search_rounded),
                    tooltip: l10n.textEditorFindTooltip,
                    onPressed: _openFind,
                  ),
                  IconButton(
                    icon: const Icon(Icons.print_rounded),
                    tooltip: l10n.pdfViewerPrintTooltip,
                    onPressed: _printing ? null : () => unawaited(_print()),
                  ),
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
          body: state.isReady
              ? _buildReader(state)
              : state.needsPassword
              ? PdfPasswordPrompt(
                  rejected: state.passwordRejected,
                  onSubmit: _open,
                )
              : _buildStatus(state),
        ),
      ),
    );
  }

  Widget _buildReader(PdfViewerLoadState state) {
    final text = _textFor(state.handle!, state.pageCount);
    final uri = _hoveredUri;
    final printingPage = _printingPage;
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder<KeyboardShortcutBindings>(
          valueListenable: appShortcutsNotifier,
          builder: (context, bindings, child) => CallbackShortcuts(
            bindings: _buildDocumentShortcuts(
              bindings,
              isMac: Theme.of(context).platform == TargetPlatform.macOS,
            ),
            child: child!,
          ),
          child: Focus(focusNode: _focus, child: _buildDocument(state)),
        ),
        if (_findOpen)
          Positioned(
            top: 8,
            right: 24,
            child: PdfFindBar(
              controller: text,
              text: _findText,
              focusNode: _findFocus,
              onChanged: _onFindChanged,
              onStep: _findStep,
              onClose: _closeFind,
            ),
          ),
        // Where a link leads, as a browser shows it.
        if (uri != null)
          Positioned(
            left: 8,
            bottom: 8,
            child: IgnorePointer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      uri,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (printingPage != null)
          PdfPrintingOverlay(
            page: printingPage,
            pageCount: state.pageCount,
            onCancel: _cancelPrint
                ? null
                : () => setState(() => _cancelPrint = true),
          ),
      ],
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
                child: Stack(
                  children: [
                    PdfPageView(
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
                    Positioned.fill(
                      child: PdfPageHighlights(controller: _text!, page: index),
                    ),
                  ],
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
            MouseRegion(
              opaque: false,
              cursor: _cursor,
              onHover: _onHover,
              onExit: (_) => _setCursor(MouseCursor.defer, null),
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUp,
                onPointerCancel: (_) => _endDrag(),
                onPointerSignal: _onPointerSignal,
                onPointerPanZoomStart: (_) => _pinchStartZoom = _zoom,
                onPointerPanZoomUpdate: (e) {
                  if (e.scale != 1) {
                    _setZoom(
                      _pinchStartZoom * e.scale,
                      anchor: e.localPosition,
                    );
                  }
                },
              ),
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
