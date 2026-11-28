import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/layout/resizable_split_pane.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/features/browser/mixins/sort_mixin.dart';

/// The details table: the compact list on a wide window, drawn the way a
/// desktop file manager draws it, with the date, size and type columns at
/// fixed widths so they line up from row to row, under a header whose labels
/// sort the folder when clicked.
///
/// The rows ([FileRowShell]) and the [FileDetailsHeader] read their column
/// widths from here, which is what keeps them aligned.
abstract final class FileDetailsTable {
  /// Height of the header row, before the list's zoom.
  static const double headerHeight = 30;

  /// The width a column gets at normal text size.
  static double columnWidth(FileDetailColumn column) => switch (column) {
    FileDetailColumn.date => 150,
    FileDetailColumn.size => 84,
    FileDetailColumn.type => 110,
  };

  /// Narrowest and widest a column can be dragged to, at normal text size.
  static const double minColumnWidth = 48;
  static const double maxColumnWidth = 480;

  /// The name keeps at least this much room (at normal text size) however
  /// the columns are widened.
  static const double minNameWidth = 120;

  static double clampWidth(double width) =>
      width.clamp(minColumnWidth, maxColumnWidth).toDouble();

  /// The most the columns can take together, in the same units as
  /// [columnWidth], for a list [availableWidth] pixels wide. [factor] is the
  /// text scale the rows are drawn at, and [fixedPixels] what the row spends
  /// on everything but the name and the columns.
  static double maxColumnsWidth({
    required double availableWidth,
    required double factor,
    required double fixedPixels,
  }) {
    if (factor <= 0) return double.infinity;
    final pixels = availableWidth - fixedPixels - minNameWidth * factor;
    return pixels / factor;
  }

  /// Whether a column's text sits against the right edge (numbers) or the
  /// left (everything else).
  static bool alignsEnd(FileDetailColumn column) =>
      column == FileDetailColumn.size;

  /// The sort a click on [column]'s header applies.
  static SortBy sortFor(FileDetailColumn column) => switch (column) {
    FileDetailColumn.date => SortBy.date,
    FileDetailColumn.size => SortBy.size,
    FileDetailColumn.type => SortBy.extension,
  };

  /// Whether the list draws the details table: only in the compact layout
  /// (the densest of the list layouts), only with columns to show, and only
  /// when the window is wide enough for the columns, the name and the rest.
  static bool enabled(
    BuildContext context, {
    required bool isCompact,
    required List<FileDetailColumn> columns,
  }) => isCompact && columns.isNotEmpty && context.screen.useWideLayout;
}

/// The widths the user dragged the columns to. Header and rows both read them
/// through [FileDetailColumnScope], which is what keeps them aligned while a
/// divider is being dragged.
class FileDetailColumnWidths extends ChangeNotifier {
  FileDetailColumnWidths([Map<FileDetailColumn, double> initial = const {}])
    : _overrides = {
        for (final e in initial.entries)
          e.key: FileDetailsTable.clampWidth(e.value),
      };

  final Map<FileDetailColumn, double> _overrides;

  double widthOf(FileDetailColumn column) =>
      _overrides[column] ?? FileDetailsTable.columnWidth(column);

  /// Only the columns whose width the user changed.
  Map<FileDetailColumn, double> get overrides => Map.unmodifiable(_overrides);

  void setWidth(FileDetailColumn column, double width) {
    final value = FileDetailsTable.clampWidth(width);
    if (_overrides[column] == value) return;
    _overrides[column] = value;
    notifyListeners();
  }

  /// Back to the default width.
  void reset(FileDetailColumn column) {
    if (_overrides.remove(column) != null) notifyListeners();
  }

  /// Takes the widths the saved settings now hold (another pane or the
  /// settings screen changed them).
  void replaceAll(Map<FileDetailColumn, double> next) {
    final clamped = {
      for (final e in next.entries) e.key: FileDetailsTable.clampWidth(e.value),
    };
    if (mapEquals(_overrides, clamped)) return;
    _overrides
      ..clear()
      ..addAll(clamped);
    notifyListeners();
  }
}

/// Hands the column widths to the header and the rows below it.
///
/// When the columns together would leave the name less than its minimum room
/// (a narrow window, or a column dragged very wide), every column shrinks by
/// the same factor, so rows never overflow.
class FileDetailColumnScope extends InheritedNotifier<FileDetailColumnWidths> {
  const FileDetailColumnScope({
    super.key,
    required FileDetailColumnWidths widths,
    required this.columns,
    required this.maxColumnsWidth,
    required super.child,
  }) : super(notifier: widths);

  final List<FileDetailColumn> columns;

  /// The most the columns may take together, or null for no limit.
  final double? maxColumnsWidth;

  FileDetailColumnWidths get widths => notifier!;

  /// 1, or less when the columns have to shrink to fit.
  double get fit {
    final limit = maxColumnsWidth;
    if (limit == null || columns.isEmpty) return 1;
    var total = 0.0;
    for (final column in columns) {
      total += widths.widthOf(column);
    }
    if (total <= 0 || total <= limit) return 1;
    return math.max(0.4, limit / total);
  }

  double widthOf(FileDetailColumn column) => widths.widthOf(column) * fit;

  static FileDetailColumnScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FileDetailColumnScope>();

  /// The width of [column] to draw, at normal text size.
  static double columnWidthOf(BuildContext context, FileDetailColumn column) =>
      maybeOf(context)?.widthOf(column) ?? FileDetailsTable.columnWidth(column);

  @override
  bool updateShouldNotify(FileDetailColumnScope oldWidget) =>
      oldWidget.notifier != notifier ||
      oldWidget.maxColumnsWidth != maxColumnsWidth ||
      !listEquals(oldWidget.columns, columns);
}

/// The header of the details table. Clicking a label sorts by it; clicking
/// the sorted label again reverses the order, and an arrow shows both.
class FileDetailsHeader extends StatefulWidget {
  const FileDetailsHeader({
    super.key,
    required this.columns,
    required this.sortBy,
    required this.sortAscending,
    required this.onSortBy,
    required this.zoomLevel,
    required this.trailingSlotWidth,
    this.largeThumbnail = false,
    this.widths,
    this.onResizeEnd,
  });

  final List<FileDetailColumn> columns;
  final SortBy sortBy;
  final bool sortAscending;
  final ValueChanged<SortBy> onSortBy;

  /// The list's zoom, so the columns scale with the rows below.
  final double zoomLevel;

  /// Whether the rows draw large thumbnails, which makes their leading icon
  /// bigger.
  final bool largeThumbnail;

  /// Room the rows keep at their right edge for the item menu button or the
  /// selection indicator, so the last column ends where the rows' does.
  final double trailingSlotWidth;

  /// The column widths the dividers change. Without them the dividers are
  /// not drawn and the columns keep their default widths.
  final FileDetailColumnWidths? widths;

  /// Called when a divider is let go, to save the widths.
  final VoidCallback? onResizeEnd;

  @override
  State<FileDetailsHeader> createState() => _FileDetailsHeaderState();
}

class _FileDetailsHeaderState extends State<FileDetailsHeader> {
  final GlobalKey _nameKey = GlobalKey();

  /// Moves the divider on [column]'s left edge by [dxPixels]. The columns sit
  /// right of the name, so dragging left widens the column and takes room from
  /// the name; the name keeps its minimum.
  void _resize(
    FileDetailColumn column,
    double dxPixels,
    double factor,
    double fit,
  ) {
    final widths = widget.widths;
    final unit = factor * fit;
    if (widths == null || unit <= 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Positive: the divider moved towards the columns' edge, so narrower.
    var shrink = rtl ? -dxPixels : dxPixels;
    if (shrink < 0) {
      final nameWidth = _nameKey.currentContext?.size?.width;
      if (nameWidth != null) {
        final room = math.max(
          0.0,
          nameWidth - FileDetailsTable.minNameWidth * factor,
        );
        shrink = math.max(shrink, -room);
      }
    }
    widths.setWidth(column, widths.widthOf(column) - shrink / unit);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final columns = widget.columns;
    final zoomLevel = widget.zoomLevel;
    // The rows are drawn under a text scale of the system's times the zoom.
    final factor = MediaQuery.textScalerOf(context).scale(1.0) * zoomLevel;
    final fit = FileDetailColumnScope.maybeOf(context)?.fit ?? 1.0;
    // The row's leading icon (compact size, clamped) plus the gap after it.
    final leadingWidth = widget.largeThumbnail
        ? (54.0 * zoomLevel).clamp(36.0, 80.0) + 10.0
        : (32.0 * zoomLevel).clamp(24.0, 64.0) + 10.0;

    final borderColor = cs.outlineVariant.withValues(alpha: 0.6);
    return BleedRight(
      fill: cs.surfaceContainerLow,
      bottomBorder: borderColor,
      child: Material(
        color: cs.surfaceContainerLow,
        child: Container(
          height: FileDetailsTable.headerHeight,
          // 1 px of row margin plus 12 px of row padding on each side.
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Row(
            children: [
              SizedBox(width: leadingWidth),
              Expanded(
                child: KeyedSubtree(
                  key: _nameKey,
                  child: _HeaderCell(
                    label: l10n.sortFieldName,
                    sorted: widget.sortBy == SortBy.name,
                    ascending: widget.sortAscending,
                    alignEnd: false,
                    onTap: () => widget.onSortBy(SortBy.name),
                  ),
                ),
              ),
              for (final column in columns) ...[
                if (widget.widths == null)
                  const SizedBox(width: 8)
                else
                  _ColumnDivider(
                    onDrag: (dx) => _resize(column, dx, factor, fit),
                    onEnd: () => widget.onResizeEnd?.call(),
                    onReset: () {
                      widget.widths!.reset(column);
                      widget.onResizeEnd?.call();
                    },
                  ),
                SizedBox(
                  width:
                      FileDetailColumnScope.columnWidthOf(context, column) *
                      factor,
                  child: _HeaderCell(
                    label: column.getLocalizedLabel(l10n),
                    sorted: widget.sortBy == FileDetailsTable.sortFor(column),
                    ascending: widget.sortAscending,
                    alignEnd: FileDetailsTable.alignsEnd(column),
                    onTap: () =>
                        widget.onSortBy(FileDetailsTable.sortFor(column)),
                  ),
                ),
              ],
              SizedBox(width: widget.trailingSlotWidth),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 8 px gap before a column, which doubles as its resize handle: drag to
/// resize, double-click to go back to the default width.
class _ColumnDivider extends StatefulWidget {
  const _ColumnDivider({
    required this.onDrag,
    required this.onEnd,
    required this.onReset,
  });

  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;
  final VoidCallback onReset;

  @override
  State<_ColumnDivider> createState() => _ColumnDividerState();
}

class _ColumnDividerState extends State<_ColumnDivider> {
  var _dragStarted = false;

  void _finishDrag() {
    if (!_dragStarted) return;
    _dragStarted = false;
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: (_) => _dragStarted = true,
        onHorizontalDragUpdate: (details) => widget.onDrag(details.delta.dx),
        onHorizontalDragEnd: (_) => _finishDrag(),
        onHorizontalDragCancel: _finishDrag,
        onDoubleTap: widget.onReset,
        child: SizedBox(
          width: 8,
          height: double.infinity,
          child: Center(
            child: Container(
              width: 1,
              height: 14,
              color: cs.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.label,
    required this.sorted,
    required this.ascending,
    required this.alignEnd,
    required this.onTap,
  });

  final String label;
  final bool sorted;
  final bool ascending;
  final bool alignEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: sorted ? cs.primary : cs.onSurfaceVariant,
      fontWeight: sorted ? FontWeight.w700 : FontWeight.w600,
    );
    final arrow = sorted
        ? Icon(
            ascending
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 14,
            color: cs.primary,
          )
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisAlignment: alignEnd
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (alignEnd && arrow != null) ...[arrow, const SizedBox(width: 2)],
          Flexible(
            child: Text(
              label,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
          if (!alignEnd && arrow != null) ...[const SizedBox(width: 2), arrow],
        ],
      ),
    );
  }
}
