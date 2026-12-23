// Pure data model for a parsed RTF document: what `parseRtf` produces and
// `RtfBodyView` draws. No Flutter imports, so a document can be built on a
// background isolate and sent back as-is.

import 'dart:typed_data';

/// Twentieths of a point: the unit RTF measures indents, spacing and picture
/// sizes in. 1440 to the inch, so 15 to a logical pixel at 96 dpi.
const double kRtfTwipsPerLogicalPixel = 15.0;

/// RTF's default font size (`\fs24`), in half-points.
const int kRtfDefaultFontSizeHalfPoints = 24;

class RtfDocument {
  const RtfDocument(this.blocks);

  final List<RtfBlock> blocks;

  bool get isEmpty => blocks.isEmpty;

  /// The document's text with formatting dropped: paragraphs on their own
  /// lines, table cells separated by tabs.
  String toPlainText() {
    final out = StringBuffer();
    for (final block in blocks) {
      switch (block) {
        case RtfParagraph():
          out.writeln(block.plainText);
        case RtfTable():
          for (final row in block.rows) {
            out.writeln(
              row.cells
                  .map((c) => c.paragraphs.map((p) => p.plainText).join(' '))
                  .join('\t'),
            );
          }
      }
    }
    return out.toString();
  }
}

sealed class RtfBlock {
  const RtfBlock();
}

enum RtfAlignment { left, center, right, justify }

class RtfParagraphStyle {
  const RtfParagraphStyle({
    this.alignment = RtfAlignment.left,
    this.leftIndent = 0,
    this.rightIndent = 0,
    this.firstLineIndent = 0,
    this.spaceBefore = 0,
    this.spaceAfter = 0,
    this.rightToLeft = false,
  });

  final RtfAlignment alignment;

  /// All in twips. [firstLineIndent] is relative to [leftIndent] and is
  /// negative for a hanging indent (the usual shape of a list item).
  final int leftIndent;
  final int rightIndent;
  final int firstLineIndent;
  final int spaceBefore;
  final int spaceAfter;
  final bool rightToLeft;

  RtfParagraphStyle copyWith({
    RtfAlignment? alignment,
    int? leftIndent,
    int? rightIndent,
    int? firstLineIndent,
    int? spaceBefore,
    int? spaceAfter,
    bool? rightToLeft,
  }) => RtfParagraphStyle(
    alignment: alignment ?? this.alignment,
    leftIndent: leftIndent ?? this.leftIndent,
    rightIndent: rightIndent ?? this.rightIndent,
    firstLineIndent: firstLineIndent ?? this.firstLineIndent,
    spaceBefore: spaceBefore ?? this.spaceBefore,
    spaceAfter: spaceAfter ?? this.spaceAfter,
    rightToLeft: rightToLeft ?? this.rightToLeft,
  );
}

class RtfParagraph extends RtfBlock {
  const RtfParagraph({
    required this.inlines,
    this.style = const RtfParagraphStyle(),
    this.listMarker,
  });

  final List<RtfInline> inlines;
  final RtfParagraphStyle style;

  /// The bullet or number the writer spelled out for readers that do not
  /// build lists themselves (`\listtext` / `\pntext`), e.g. `•` or `1.`.
  final String? listMarker;

  String get plainText {
    final out = StringBuffer();
    if (listMarker != null) out.write('$listMarker ');
    for (final inline in inlines) {
      if (inline is RtfText) out.write(inline.text);
    }
    return out.toString();
  }
}

class RtfTable extends RtfBlock {
  RtfTable(this.rows);

  final List<RtfTableRow> rows;
}

class RtfTableRow {
  const RtfTableRow({required this.cells, required this.cellRightEdges});

  final List<RtfTableCell> cells;

  /// Each cell's right edge in twips from the row's left edge (`\cellx`), in
  /// cell order. May be shorter than [cells] in a malformed file.
  final List<int> cellRightEdges;
}

class RtfTableCell {
  const RtfTableCell(this.paragraphs);

  final List<RtfParagraph> paragraphs;
}

sealed class RtfInline {
  const RtfInline();
}

class RtfCharStyle {
  const RtfCharStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.superscript = false,
    this.subscript = false,
    this.monospace = false,
    this.fontSizeHalfPoints = kRtfDefaultFontSizeHalfPoints,
    this.color,
    this.background,
    this.link,
  });

  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final bool superscript;
  final bool subscript;

  /// The run's font is a fixed-pitch one (`\fmodern`).
  final bool monospace;
  final int fontSizeHalfPoints;

  /// 0xRRGGBB, or null for the reader's own text colour ("auto").
  final int? color;

  /// 0xRRGGBB highlight / shading behind the text, or null for none.
  final int? background;

  /// Target of the hyperlink field this run is the visible text of.
  final String? link;

  RtfCharStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    bool? superscript,
    bool? subscript,
    bool? monospace,
    int? fontSizeHalfPoints,
    int? Function()? color,
    int? Function()? background,
    String? Function()? link,
  }) => RtfCharStyle(
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strikethrough: strikethrough ?? this.strikethrough,
    superscript: superscript ?? this.superscript,
    subscript: subscript ?? this.subscript,
    monospace: monospace ?? this.monospace,
    fontSizeHalfPoints: fontSizeHalfPoints ?? this.fontSizeHalfPoints,
    color: color != null ? color() : this.color,
    background: background != null ? background() : this.background,
    link: link != null ? link() : this.link,
  );

  @override
  bool operator ==(Object other) =>
      other is RtfCharStyle &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.strikethrough == strikethrough &&
      other.superscript == superscript &&
      other.subscript == subscript &&
      other.monospace == monospace &&
      other.fontSizeHalfPoints == fontSizeHalfPoints &&
      other.color == color &&
      other.background == background &&
      other.link == link;

  @override
  int get hashCode => Object.hash(
    bold,
    italic,
    underline,
    strikethrough,
    superscript,
    subscript,
    monospace,
    fontSizeHalfPoints,
    color,
    background,
    link,
  );
}

class RtfText extends RtfInline {
  const RtfText(this.text, this.style);

  final String text;
  final RtfCharStyle style;
}

enum RtfImageFormat {
  png,
  jpeg,

  /// A picture kind the viewer does not draw (WMF, EMF, a device bitmap).
  /// It keeps its place in the text as a placeholder.
  unsupported,
}

class RtfImage extends RtfInline {
  const RtfImage({
    required this.format,
    required this.bytes,
    this.widthTwips,
    this.heightTwips,
  });

  final RtfImageFormat format;

  /// The encoded picture; empty when [format] is unsupported.
  final Uint8List bytes;

  /// The size the document wants the picture shown at, when it says.
  final int? widthTwips;
  final int? heightTwips;
}
