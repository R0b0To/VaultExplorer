import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_parser.dart';

/// Documents up to this size are parsed where they are; a larger one goes to
/// a background isolate so the screen keeps animating while it is read.
const int _kParseInlineLimit = 256 * 1024;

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
  });

  final Uint8List bytes;

  /// Only used in the message shown when the bytes are not readable RTF.
  final String fileName;

  /// Called with a hyperlink's target when it is tapped. The default copies
  /// the address: the app has no network access and opens nothing itself.
  final ValueChanged<String>? onLinkTap;

  @override
  State<RtfBytesView> createState() => _RtfBytesViewState();
}

class _RtfBytesViewState extends State<RtfBytesView> {
  RtfDocument? _document;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _parse();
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
    return RtfBodyView(document: document, onLinkTap: widget.onLinkTap);
  }
}

/// Draws a parsed RTF document as a scrolling, selectable page.
class RtfBodyView extends StatelessWidget {
  const RtfBodyView({
    super.key,
    required this.document,
    this.onLinkTap,
    this.scrollController,
  });

  final RtfDocument document;
  final ValueChanged<String>? onLinkTap;
  final ScrollController? scrollController;

  void _defaultLinkTap(BuildContext context, String url) {
    Clipboard.setData(ClipboardData(text: url));
    showAppSnackBar(context, message: context.l10n.labelCopiedToClipboard(url));
  }

  @override
  Widget build(BuildContext context) {
    final blocks = document.blocks;
    final onLink = onLinkTap ?? (String url) => _defaultLinkTap(context, url);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SelectionArea(
      child: ListView.builder(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
        itemCount: blocks.length,
        itemBuilder: (context, index) {
          final block = blocks[index];
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _kMaxColumnWidth),
              child: SizedBox(
                width: double.infinity,
                child: switch (block) {
                  RtfParagraph() => _RtfParagraphView(
                    paragraph: block,
                    onLinkTap: onLink,
                  ),
                  RtfTable() => _RtfTableView(table: block, onLinkTap: onLink),
                },
              ),
            ),
          );
        },
      ),
    );
  }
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

class _RtfParagraphView extends StatefulWidget {
  const _RtfParagraphView({required this.paragraph, required this.onLinkTap});

  final RtfParagraph paragraph;
  final ValueChanged<String> onLinkTap;

  @override
  State<_RtfParagraphView> createState() => _RtfParagraphViewState();
}

class _RtfParagraphViewState extends State<_RtfParagraphView> {
  /// One per linked run, by the run's index in the paragraph. Gesture
  /// recognizers have to be disposed, so they live here and not in `build`.
  final Map<int, TapGestureRecognizer> _linkRecognizers = {};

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
    }
    RtfCharStyle? firstTextStyle;
    for (var i = 0; i < paragraph.inlines.length; i++) {
      final inline = paragraph.inlines[i];
      switch (inline) {
        case RtfText():
          firstTextStyle ??= inline.style;
          final textStyle = styleOf(inline.style);
          // Flutter draws a tab as a single space; widen it so tab-separated
          // columns stay apart.
          final text = inline.text.replaceAll('\t', '    ');
          if (inline.style.superscript || inline.style.subscript) {
            final shift = (textStyle.fontSize ?? 12) * 0.45;
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Transform.translate(
                  offset: Offset(0, inline.style.superscript ? -shift : shift * 0.4),
                  child: Text(text, style: textStyle.copyWith(height: 1.0)),
                ),
              ),
            );
          } else {
            spans.add(
              TextSpan(
                text: text,
                style: textStyle,
                recognizer: _linkRecognizers[i],
                mouseCursor: inline.style.link != null
                    ? SystemMouseCursors.click
                    : null,
              ),
            );
          }
        case RtfImage():
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.bottom,
              child: _RtfImageView(image: inline),
            ),
          );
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
  const _RtfTableView({required this.table, required this.onLinkTap});

  final RtfTable table;
  final ValueChanged<String> onLinkTap;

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
                              paragraph: paragraph,
                              onLinkTap: onLinkTap,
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
