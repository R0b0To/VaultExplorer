import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_find_bar.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_parser.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_search.dart';

/// Documents up to this size are parsed where they are; a larger one goes to
/// a background isolate so the screen keeps animating while it is read.
const int _kParseInlineLimit = 256 * 1024;

/// Maximum size of a document offered for in-memory preview.
const int kRtfPreviewMaxFileBytes = 256 * 1024 * 1024;

/// Pictures with more pixels than this are not decoded (a tiny file can claim
/// an enormous canvas).
const int _kMaxPicturePixels = 100 * 1000 * 1000;

/// The widest the text column gets on a large window.
const double _kMaxColumnWidth = 860;

/// Shows an RTF file given as bytes: parses it, then draws it with
/// [RtfBodyView]. Read-only.
///
/// Taking bytes instead of a vault path is what lets one widget serve every
/// place an `.rtf` can be opened from: a file in a vault, a file on device
/// storage in Mask Mode, and an entry extracted from an archive.
class RtfBytesView extends StatefulWidget {
  const RtfBytesView({
    super.key,
    required this.bytes,
    required this.fileName,
    this.onLinkTap,
    this.findController,
    this.scrollController,
  });

  final Uint8List bytes;

  /// Only used in the message shown when the bytes are not readable RTF.
  final String fileName;

  /// Called with a hyperlink's target when it is tapped. The default copies
  /// the address: the app has no network access and opens nothing itself.
  final ValueChanged<String>? onLinkTap;

  /// Drives "find in page". A screen that offers a find button passes its own
  /// and calls [RtfFindController.open]; without one the view still answers
  /// Ctrl+F by itself.
  final RtfFindController? findController;
  final ScrollController? scrollController;

  @override
  State<RtfBytesView> createState() => _RtfBytesViewState();
}

class _RtfBytesViewState extends State<RtfBytesView> {
  RtfDocument? _document;
  bool _failed = false;
  RtfFindController? _ownFindController;
  final FocusNode _pageFocus = FocusNode(debugLabel: 'RtfBytesView');

  RtfFindController get _find => widget.findController ?? (_ownFindController ??= RtfFindController());

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void dispose() {
    _ownFindController?.dispose();
    _pageFocus.dispose();
    super.dispose();
  }

  void _closeFind() {
    _find.close();
    // Back to the page, so Ctrl+F keeps working after Escape.
    _pageFocus.requestFocus();
  }

  @override
  void didUpdateWidget(covariant RtfBytesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) {
      _document = null;
      _failed = false;
      _parse();
    }
  }

  void _parse() {
    final bytes = widget.bytes;
    if (bytes.length <= _kParseInlineLimit) {
      try {
        _document = parseRtf(bytes);
      } catch (_) {
        _failed = true;
      }
      return;
    }
    compute(parseRtf, bytes).then(
      (document) {
        if (!mounted || !identical(bytes, widget.bytes)) return;
        setState(() => _document = document);
      },
      onError: (Object _) {
        if (!mounted || !identical(bytes, widget.bytes)) return;
        setState(() => _failed = true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      final cs = Theme.of(context).colorScheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.description_outlined, size: 56, color: cs.outline),
              const SizedBox(height: 16),
              Text(
                context.l10n.couldNotOpenFile(widget.fileName),
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }
    final document = _document;
    if (document == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }
    final find = _find;
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;
    return ValueListenableBuilder<KeyboardShortcutBindings>(
      valueListenable: appShortcutsNotifier,
      builder: (context, bindings, child) {
        final shortcuts = <ShortcutActivator, VoidCallback>{};
        bindings.addActivators(
          shortcuts,
          ShortcutAction.editorFind,
          find.open,
          isMac: isMac,
        );
        bindings.addActivators(
          shortcuts,
          ShortcutAction.editorFindNext,
          find.next,
          isMac: isMac,
        );
        bindings.addActivators(
          shortcuts,
          ShortcutAction.editorFindPrevious,
          find.previous,
          isMac: isMac,
        );
        return CallbackShortcuts(bindings: shortcuts, child: child!);
      },
      child: Focus(
        focusNode: _pageFocus,
        autofocus: true,
        child: ListenableBuilder(
          listenable: find,
          builder: (context, _) => Column(
            children: [
              if (find.isOpen) RtfFindBar(controller: find, onClose: _closeFind),
              Expanded(
                child: RtfBodyView(
                  document: document,
                  scrollController: widget.scrollController,
                  onLinkTap: widget.onLinkTap,
                  searchQuery: find.isOpen ? find.query : null,
                  searchCaseSensitive: find.caseSensitive,
                  searchMatchIndex: find.currentIndex,
                  onMatchesFound: find.reportMatches,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws a parsed RTF document as a scrolling, selectable page.
///
/// With a [searchQuery] every occurrence is highlighted, the one at
/// [searchMatchIndex] more strongly, and the page scrolls to keep that one in
/// view. The same three parameters, with the same meaning, as the Markdown
/// view's search.
class RtfBodyView extends StatefulWidget {
  const RtfBodyView({
    super.key,
    required this.document,
    this.onLinkTap,
    this.scrollController,
    this.searchQuery,
    this.searchCaseSensitive = false,
    this.searchMatchIndex = 0,
    this.onMatchesFound,
  });

  final RtfDocument document;
  final ValueChanged<String>? onLinkTap;
  final ScrollController? scrollController;

  /// Text to find, taken literally. Null or empty: no search.
  final String? searchQuery;
  final bool searchCaseSensitive;

  /// Which match is the current one, counted from 0 in reading order.
  final int searchMatchIndex;

  /// Called with the number of matches whenever the query, its case option or
  /// the document changes.
  final ValueChanged<int>? onMatchesFound;

  @override
  State<RtfBodyView> createState() => _RtfBodyViewState();
}

class _RtfBodyViewState extends State<RtfBodyView> {
  ScrollController? _ownScrollController;
  ScrollController get _scrollController =>
      widget.scrollController ?? (_ownScrollController ??= ScrollController());

  RtfSearchResult _search = RtfSearchResult.none;

  /// On the paragraph that holds the current match, to find where it was laid
  /// out.
  final GlobalKey<_RtfParagraphViewState> _activeParagraphKey = GlobalKey();

  /// Indexes of the blocks the lazy list has built right now.
  final Set<int> _builtBlocks = {};
  int _revealRequest = 0;

  @override
  void initState() {
    super.initState();
    _runSearch(reveal: true);
  }

  @override
  void didUpdateWidget(covariant RtfBodyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final searchChanged =
        !identical(oldWidget.document, widget.document) ||
        (oldWidget.searchQuery ?? '') != (widget.searchQuery ?? '') ||
        oldWidget.searchCaseSensitive != widget.searchCaseSensitive;
    if (searchChanged) {
      _runSearch(reveal: true);
    } else if (oldWidget.searchMatchIndex != widget.searchMatchIndex) {
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _ownScrollController?.dispose();
    super.dispose();
  }

  RtfSearchMatch? get _activeMatch {
    if (_search.isEmpty) return null;
    return _search.matches[widget.searchMatchIndex.clamp(0, _search.length - 1)];
  }

  void _runSearch({required bool reveal}) {
    final previous = _search;
    _search = RtfSearchResult.find(
      widget.document,
      widget.searchQuery ?? '',
      caseSensitive: widget.searchCaseSensitive,
    );
    if (identical(previous, _search)) return; // still no query
    final count = _search.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMatchesFound?.call(count);
    });
    if (reveal) _scheduleReveal();
  }

  void _scheduleReveal() {
    final request = ++_revealRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(request, 0));
  }

  /// Scrolls the current match into view. The list is lazy, so the paragraph
  /// that holds it may not exist yet: the first step jumps to where it should
  /// roughly be, and later ones walk a screen at a time towards it until it
  /// has been built and its exact place is known.
  void _reveal(int request, int attempt) {
    if (!mounted || request != _revealRequest) return;
    final match = _activeMatch;
    final controller = _scrollController;
    if (match == null || !controller.hasClients) return;
    final position = controller.position;

    final located = _activeParagraphKey.currentState?.locateActiveMatch();
    if (located != null) {
      final (renderObject, rect) = located;
      final viewport = RenderAbstractViewport.of(renderObject);
      final atTop = viewport.getOffsetToReveal(renderObject, 0, rect: rect).offset;
      final atBottom = viewport.getOffsetToReveal(renderObject, 1, rect: rect).offset;
      // Already fully on screen: leave the page where the reader has it.
      if (position.pixels <= atTop && position.pixels >= atBottom) return;
      final target = viewport
          .getOffsetToReveal(renderObject, 0.2, rect: rect)
          .offset
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      controller.animateTo(target, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
      return;
    }

    if (attempt >= 60) return;
    final blockCount = widget.document.blocks.length;
    if (attempt == 0 || _builtBlocks.isEmpty) {
      final fraction = blockCount <= 1 ? 0.0 : match.blockIndex / (blockCount - 1);
      controller.jumpTo(position.maxScrollExtent * fraction);
    } else {
      final first = _builtBlocks.reduce(math.min);
      final last = _builtBlocks.reduce(math.max);
      final step = position.viewportDimension * 0.9;
      if (match.blockIndex < first) {
        controller.jumpTo((position.pixels - step).clamp(position.minScrollExtent, position.maxScrollExtent));
      } else if (match.blockIndex > last) {
        controller.jumpTo((position.pixels + step).clamp(position.minScrollExtent, position.maxScrollExtent));
      }
      // Otherwise its block is built and the paragraph lays out this frame.
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(request, attempt + 1));
  }

  void _defaultLinkTap(BuildContext context, String url) {
    Clipboard.setData(ClipboardData(text: url));
    showAppSnackBar(context, message: context.l10n.labelCopiedToClipboard(url));
  }

  @override
  Widget build(BuildContext context) {
    final blocks = widget.document.blocks;
    final onLink = widget.onLinkTap ?? (String url) => _defaultLinkTap(context, url);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final highlight = _RtfHighlight(_search, _activeMatch, _activeParagraphKey);
    return SelectionArea(
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
        itemCount: blocks.length,
        itemBuilder: (context, index) {
          final block = blocks[index];
          return _BuiltBlockProbe(
            index: index,
            built: _builtBlocks,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _kMaxColumnWidth),
                child: SizedBox(
                  width: double.infinity,
                  child: switch (block) {
                    RtfParagraph() => _RtfParagraphView(
                      key: highlight.keyFor(block),
                      paragraph: block,
                      onLinkTap: onLink,
                      highlight: highlight,
                    ),
                    RtfTable() => _RtfTableView(
                      table: block,
                      onLinkTap: onLink,
                      highlight: highlight,
                    ),
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What a paragraph needs to mark search matches: the matches, which one is
/// current, and the key the paragraph holding the current one carries.
class _RtfHighlight {
  const _RtfHighlight(this.search, this.active, this.activeParagraphKey);

  final RtfSearchResult search;
  final RtfSearchMatch? active;
  final GlobalKey<_RtfParagraphViewState> activeParagraphKey;

  bool holdsActive(RtfParagraph paragraph) {
    final active = this.active;
    if (active == null) return false;
    for (final match in search.matchesIn(paragraph)) {
      if (match.index == active.index) return true;
    }
    return false;
  }

  Key? keyFor(RtfParagraph paragraph) => holdsActive(paragraph) ? activeParagraphKey : null;
}

/// Records, while it is mounted, that the lazy list has built block [index].
class _BuiltBlockProbe extends StatefulWidget {
  const _BuiltBlockProbe({required this.index, required this.built, required this.child});

  final int index;
  final Set<int> built;
  final Widget child;

  @override
  State<_BuiltBlockProbe> createState() => _BuiltBlockProbeState();
}

class _BuiltBlockProbeState extends State<_BuiltBlockProbe> {
  @override
  void initState() {
    super.initState();
    widget.built.add(widget.index);
  }

  @override
  void didUpdateWidget(covariant _BuiltBlockProbe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      oldWidget.built.remove(oldWidget.index);
      widget.built.add(widget.index);
    }
  }

  @override
  void dispose() {
    widget.built.remove(widget.index);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

double _twipsToPixels(int twips) => twips / kRtfTwipsPerLogicalPixel;

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The Flutter style for a run of RTF text.
///
/// Documents are written for white paper and usually name their text colour
/// outright (black). Shown as written on a dark theme that is black on black,
/// so a colour too close to [surface] gives way to the theme's own text
/// colour; colours that do stand out (a red warning, a blue heading) stay.
@visibleForTesting
TextStyle rtfTextStyle(
  RtfCharStyle style, {
  required Color surface,
  required Color onSurface,
  required Color linkColor,
}) {
  Color? background;
  Color? color;
  if (style.background != null) {
    background = Color(0xFF000000 | style.background!);
    color = style.color != null
        ? Color(0xFF000000 | style.color!)
        : (background.computeLuminance() > 0.4 ? Colors.black : Colors.white);
    if (_contrast(color, background) < 2.0) {
      color = background.computeLuminance() > 0.4 ? Colors.black : Colors.white;
    }
  } else if (style.color != null) {
    final wanted = Color(0xFF000000 | style.color!);
    color = _contrast(wanted, surface) >= 2.5 ? wanted : onSurface;
  } else if (style.link != null) {
    color = linkColor;
  }

  final points = style.fontSizeHalfPoints / 2;
  var size = (points * 4 / 3).clamp(8.0, 96.0);
  if (style.superscript || style.subscript) size *= 0.7;

  final underline = style.underline || style.link != null;
  return TextStyle(
    color: color ?? onSurface,
    backgroundColor: background,
    fontSize: size,
    height: 1.4,
    fontWeight: style.bold ? FontWeight.bold : FontWeight.normal,
    fontStyle: style.italic ? FontStyle.italic : FontStyle.normal,
    fontFamily: style.monospace ? 'monospace' : null,
    decoration: TextDecoration.combine([
      if (underline) TextDecoration.underline,
      if (style.strikethrough) TextDecoration.lineThrough,
    ]),
    decorationColor: color ?? onSurface,
  );
}

/// How a search match is drawn: the same colours the Markdown view uses, the
/// current match in orange and bold, the others in yellow, both with black
/// text so they read on a light and on a dark theme.
TextStyle _matchStyle(TextStyle base, {required bool current}) => current
    ? base.copyWith(backgroundColor: Colors.orange, color: Colors.black, fontWeight: FontWeight.bold)
    : base.copyWith(backgroundColor: Colors.yellow.withValues(alpha: 0.7), color: Colors.black);

class _RtfParagraphView extends StatefulWidget {
  const _RtfParagraphView({
    super.key,
    required this.paragraph,
    required this.onLinkTap,
    required this.highlight,
  });

  final RtfParagraph paragraph;
  final ValueChanged<String> onLinkTap;
  final _RtfHighlight highlight;

  @override
  State<_RtfParagraphView> createState() => _RtfParagraphViewState();
}

class _RtfParagraphViewState extends State<_RtfParagraphView> {
  /// One per linked run, by the run's index in the paragraph. Gesture
  /// recognizers have to be disposed, so they live here and not in `build`.
  final Map<int, TapGestureRecognizer> _linkRecognizers = {};

  /// On the paragraph's text, and where in it the current search match was
  /// put (offsets into the built span, where a picture or other inline widget
  /// counts as one character). Null when this paragraph does not hold it.
  final GlobalKey _textKey = GlobalKey();
  int? _activeSpanStart;
  int? _activeSpanEnd;

  /// The laid-out text and the rectangle of the current match inside it, or
  /// null if this paragraph does not hold the match or is not laid out yet.
  (RenderObject, Rect)? locateActiveMatch() {
    final start = _activeSpanStart;
    final end = _activeSpanEnd;
    final renderObject = _textKey.currentContext?.findRenderObject();
    if (start == null || end == null || renderObject is! RenderParagraph) return null;
    if (!renderObject.attached || !renderObject.hasSize) return null;
    final boxes = renderObject.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end));
    if (boxes.isEmpty) return (renderObject, Offset.zero & renderObject.size);
    var rect = boxes.first.toRect();
    for (final box in boxes.skip(1)) {
      rect = rect.expandToInclude(box.toRect());
    }
    return (renderObject, rect);
  }

  /// [text] (a run that starts at [runStart] in the paragraph's display text)
  /// cut at the edges of [matches], with the matched pieces marked.
  List<TextSpan> _pieces(
    String text,
    int runStart,
    List<RtfSearchMatch> matches,
    TextStyle style, {
    TapGestureRecognizer? recognizer,
    MouseCursor? mouseCursor,
  }) {
    TextSpan piece(int from, int to, TextStyle pieceStyle) => TextSpan(
      text: text.substring(from, to),
      style: pieceStyle,
      recognizer: recognizer,
      mouseCursor: mouseCursor,
    );

    final runEnd = runStart + text.length;
    final activeIndex = widget.highlight.active?.index;
    final pieces = <TextSpan>[];
    var at = 0;
    for (final match in matches) {
      if (match.end <= runStart) continue;
      if (match.start >= runEnd) break;
      final from = math.max(match.start, runStart) - runStart;
      final to = math.min(match.end, runEnd) - runStart;
      if (from > at) pieces.add(piece(at, from, style));
      pieces.add(piece(from, to, _matchStyle(style, current: match.index == activeIndex)));
      at = to;
    }
    if (at < text.length) pieces.add(piece(at, text.length, style));
    return pieces;
  }

  @override
  void initState() {
    super.initState();
    _createRecognizers();
  }

  @override
  void didUpdateWidget(covariant _RtfParagraphView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.paragraph, widget.paragraph)) {
      _disposeRecognizers();
      _createRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _createRecognizers() {
    final inlines = widget.paragraph.inlines;
    for (var i = 0; i < inlines.length; i++) {
      final inline = inlines[i];
      if (inline is! RtfText) continue;
      final link = inline.style.link;
      if (link == null) continue;
      _linkRecognizers[i] = TapGestureRecognizer()
        ..onTap = () => widget.onLinkTap(link);
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _linkRecognizers.values) {
      recognizer.dispose();
    }
    _linkRecognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final paragraph = widget.paragraph;
    final style = paragraph.style;

    TextStyle styleOf(RtfCharStyle chr) => rtfTextStyle(
      chr,
      surface: cs.surface,
      onSurface: cs.onSurface,
      linkColor: cs.primary,
    );

    final matches = widget.highlight.search.matchesIn(paragraph);
    final active = widget.highlight.active;
    _activeSpanStart = null;
    _activeSpanEnd = null;
    // Where the next run starts: in the paragraph's display text (what the
    // search offsets count), and in the span being built (what the laid-out
    // text counts, where every inline widget is one character).
    var textOffset = 0;
    var spanOffset = 0;

    final spans = <InlineSpan>[];
    final hasMarker = paragraph.listMarker != null;
    if (!hasMarker && style.firstLineIndent > 0) {
      spans.add(
        WidgetSpan(
          child: SizedBox(
            width: _twipsToPixels(style.firstLineIndent).clamp(0.0, 96.0),
          ),
        ),
      );
      spanOffset += 1;
    }
    RtfCharStyle? firstTextStyle;
    for (var i = 0; i < paragraph.inlines.length; i++) {
      final inline = paragraph.inlines[i];
      switch (inline) {
        case RtfText():
          firstTextStyle ??= inline.style;
          final textStyle = styleOf(inline.style);
          final text = rtfDisplayText(inline);
          final runEnd = textOffset + text.length;
          final activeHere = active != null && active.start < runEnd && active.end > textOffset && matches.contains(active);
          if (inline.style.superscript || inline.style.subscript) {
            final shift = (textStyle.fontSize ?? 12) * 0.45;
            final raised = textStyle.copyWith(height: 1.0);
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Transform.translate(
                  offset: Offset(0, inline.style.superscript ? -shift : shift * 0.4),
                  child: matches.isEmpty
                      ? Text(text, style: raised)
                      : Text.rich(TextSpan(children: _pieces(text, textOffset, matches, raised))),
                ),
              ),
            );
            if (activeHere) {
              _activeSpanStart ??= spanOffset;
              _activeSpanEnd = spanOffset + 1;
            }
            spanOffset += 1;
          } else {
            final recognizer = _linkRecognizers[i];
            final cursor = inline.style.link != null ? SystemMouseCursors.click : null;
            if (matches.isEmpty) {
              spans.add(
                TextSpan(
                  text: text,
                  style: textStyle,
                  recognizer: recognizer,
                  mouseCursor: cursor,
                ),
              );
            } else {
              spans.addAll(
                _pieces(text, textOffset, matches, textStyle, recognizer: recognizer, mouseCursor: cursor),
              );
            }
            if (activeHere) {
              _activeSpanStart ??= spanOffset + math.max<int>(active.start, textOffset) - textOffset;
              _activeSpanEnd = spanOffset + math.min<int>(active.end, runEnd) - textOffset;
            }
            spanOffset += text.length;
          }
          textOffset = runEnd;
        case RtfImage():
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.bottom,
              child: _RtfImageView(image: inline),
            ),
          );
          spanOffset += 1;
      }
    }
    final baseStyle = styleOf(firstTextStyle ?? const RtfCharStyle());
    if (spans.isEmpty) {
      // An empty paragraph is a blank line of its own height.
      spans.add(TextSpan(text: ' ', style: baseStyle));
    }

    final direction = style.rightToLeft ? TextDirection.rtl : TextDirection.ltr;
    Widget body = Text.rich(
      TextSpan(children: spans),
      key: _textKey,
      textDirection: direction,
      textAlign: switch (style.alignment) {
        RtfAlignment.left => TextAlign.start,
        RtfAlignment.center => TextAlign.center,
        RtfAlignment.right => TextAlign.end,
        RtfAlignment.justify => TextAlign.justify,
      },
    );

    // A list item hangs its bullet or number in the space the negative
    // first-line indent leaves to the left of the text.
    var leading = _twipsToPixels(style.leftIndent + math.min(style.firstLineIndent, 0));
    if (hasMarker) {
      final hang = _twipsToPixels(-math.min(style.firstLineIndent, 0));
      final markerStyle = styleOf(
        (firstTextStyle ?? const RtfCharStyle()).copyWith(
          underline: false,
          strikethrough: false,
          superscript: false,
          subscript: false,
          background: () => null,
          link: () => null,
        ),
      );
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: direction,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: hang.clamp(24.0, 72.0)),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Text(paragraph.listMarker!, style: markerStyle),
            ),
          ),
          Expanded(child: body),
        ],
      );
    }
    leading = leading.clamp(0.0, 240.0);
    final trailing = _twipsToPixels(style.rightIndent).clamp(0.0, 160.0);
    return Directionality(
      textDirection: direction,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: leading,
          end: trailing,
          top: _twipsToPixels(style.spaceBefore).clamp(0.0, 48.0),
          bottom: _twipsToPixels(style.spaceAfter).clamp(0.0, 48.0),
        ),
        child: body,
      ),
    );
  }
}

class _RtfImageView extends StatelessWidget {
  const _RtfImageView({required this.image});

  final RtfImage image;

  Widget _placeholder(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Icon(
      Icons.image_not_supported_outlined,
      size: 20,
      color: Theme.of(context).colorScheme.outline,
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (image.format == RtfImageFormat.unsupported) return _placeholder(context);
    final natural = extractImageDimensionsFromBytes(image.bytes);
    if (natural == null) return _placeholder(context);
    final (naturalWidth, naturalHeight) = natural;
    if (naturalWidth <= 0 ||
        naturalHeight <= 0 ||
        naturalWidth * naturalHeight > _kMaxPicturePixels) {
      return _placeholder(context);
    }

    final aspect = naturalWidth / naturalHeight;
    double width;
    double height;
    if (image.widthTwips != null && image.heightTwips != null) {
      width = _twipsToPixels(image.widthTwips!);
      height = _twipsToPixels(image.heightTwips!);
    } else if (image.widthTwips != null) {
      width = _twipsToPixels(image.widthTwips!);
      height = width / aspect;
    } else if (image.heightTwips != null) {
      height = _twipsToPixels(image.heightTwips!);
      width = height * aspect;
    } else {
      width = naturalWidth.toDouble();
      height = naturalHeight.toDouble();
    }
    if (width < 1 || height < 1) return _placeholder(context);

    // Decode no larger than it is drawn: a phone photo pasted into a letter
    // would otherwise cost its full resolution in memory.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final drawnWidth = math.min(width, _kMaxColumnWidth);
    final wantedPixels = (drawnWidth * dpr).ceil();
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: AspectRatio(
        aspectRatio: width / height,
        child: Image.memory(
          image.bytes,
          fit: BoxFit.fill,
          cacheWidth: wantedPixels < naturalWidth ? wantedPixels : null,
          gaplessPlayback: true,
          errorBuilder: (context, _, _) => _placeholder(context),
        ),
      ),
    );
  }
}

class _RtfTableView extends StatelessWidget {
  const _RtfTableView({
    required this.table,
    required this.onLinkTap,
    required this.highlight,
  });

  final RtfTable table;
  final ValueChanged<String> onLinkTap;
  final _RtfHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final border = TableBorder.all(
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    // A Flutter table needs the same number of cells in every row; RTF rows
    // each define their own (merged cells). Rows are grouped into runs that
    // agree, one table per run.
    final tables = <Widget>[];
    var start = 0;
    final rows = table.rows;
    while (start < rows.length) {
      final count = rows[start].cells.length;
      var end = start + 1;
      while (end < rows.length && rows[end].cells.length == count) {
        end++;
      }
      tables.add(
        Table(
          border: border,
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          columnWidths: _columnWidths(rows[start], count),
          children: [
            for (final row in rows.getRange(start, end))
              TableRow(
                children: [
                  for (final cell in row.cells)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final paragraph in cell.paragraphs)
                            _RtfParagraphView(
                              key: highlight.keyFor(paragraph),
                              paragraph: paragraph,
                              onLinkTap: onLinkTap,
                              highlight: highlight,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      );
      start = end;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: tables,
      ),
    );
  }

  static Map<int, TableColumnWidth> _columnWidths(RtfTableRow row, int count) {
    final widths = <int, TableColumnWidth>{};
    var previous = 0;
    for (var i = 0; i < count; i++) {
      var width = 0;
      if (i < row.cellRightEdges.length) {
        width = row.cellRightEdges[i] - previous;
        previous = row.cellRightEdges[i];
      }
      // A missing or nonsensical edge gets an ordinary share of the width.
      widths[i] = FlexColumnWidth(width > 0 ? width.toDouble() : 1440);
    }
    return widths;
  }
}
