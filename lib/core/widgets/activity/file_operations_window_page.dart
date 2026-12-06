import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/activity/file_operation_windows.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_title_bar.dart';
import 'package:vaultexplorer/core/windowing/secondary_windows.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';

/// The content of the file operations window on desktop: a small, quiet panel
/// that says how each running operation is doing and gets out of the way.
///
/// Each operation is one slim card (see `_OperationCard`): what is being
/// worked on, a thin progress bar with the percentage, and the speed, the time
/// and the items left as short figures with an icon each. The cards are
/// stacked, oldest first.
///
/// The window is as tall as its cards (up to [maxVisibleCards] of them, then
/// they scroll) where the runner can resize it (Windows); the person never
/// can. It sits in the corner of the screen, like a notification.
///
/// A card's height is worked out from the text it holds, at the system's text
/// size up to [maxTextScale] (see [runningCardHeight]). A fixed number would
/// cut the last line off as soon as a font or a text size needed a little
/// more room.
///
/// The window's title shows the percentage of a single operation, so it reads
/// in the taskbar, and says that transfers are in progress when there are
/// several.
///
/// An operation that ends with a problem keeps its card: it turns into a short
/// result with a button that dismisses it. Any other ending removes the card
/// (see `FileOperationWindows`).
class FileOperationsWindowPage extends StatefulWidget {
  const FileOperationsWindowPage({super.key, required this.manager});

  final FileOperationWindows manager;

  /// The width of the window.
  static const double windowWidth = 380;

  /// How many cards show before the list scrolls.
  static const int maxVisibleCards = 3;

  /// The most the window enlarges text. The window cannot grow with it (it is
  /// fixed in size and docked in a corner), so beyond this the cards would
  /// not fit their own contents.
  static const double maxTextScale = 1.3;

  static const double _resultCardHeight = 92;

  /// The text scale this window lays out with: the system's, up to
  /// [maxTextScale].
  static TextScaler textScalerOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxTextScale);

  /// The height of a card that shows progress. It is the sum of what the card
  /// holds (see `_OperationCardState._buildProgress`), with the text taking
  /// the room that [textScaler] gives it, so that the content always fits.
  static double runningCardHeight([
    TextScaler textScaler = TextScaler.noScaling,
  ]) {
    final titleRow = math.max(
      _kCloseButtonSize,
      _lineHeight(textScaler, _kTitleFontSize, _kTitleLineHeight) *
          _kTitleMaxLines,
    );
    final barRow = math.max(
      _kBarThickness,
      _lineHeight(textScaler, _kPercentFontSize, _kPercentLineHeight),
    );
    final statsRow = _statsRowHeight(textScaler);
    final content =
        _kCardPaddingTop +
        titleRow +
        _kTitleToBarGap +
        barRow +
        _kBarToStatsGap +
        statsRow +
        _kCardPaddingBottom;
    // A little over, so rounding in the window's size never cuts a line.
    return content.ceilToDouble() + 2;
  }

  static double _statsRowHeight(TextScaler textScaler) => math.max(
    _kStatIconSize,
    _lineHeight(textScaler, _kStatFontSize, _kStatLineHeight),
  );

  static double _cardHeight(FileOperation op, TextScaler textScaler) =>
      _isRunning(op) ? runningCardHeight(textScaler) : _resultCardHeight;

  /// The height of the cards (dividers included) for [operations], at least
  /// one card and at most [maxVisibleCards] of them.
  static double listHeightFor(
    List<FileOperation> operations, [
    TextScaler textScaler = TextScaler.noScaling,
  ]) {
    var height = 0.0;
    for (final op in operations.take(maxVisibleCards)) {
      height += _cardHeight(op, textScaler) + 1;
    }
    return math.max(runningCardHeight(textScaler), height - 1);
  }

  @override
  State<FileOperationsWindowPage> createState() =>
      _FileOperationsWindowPageState();
}

class _FileOperationsWindowPageState extends State<FileOperationsWindowPage> {
  String? _lastTitle;
  double? _lastHeight;

  void _updateWindowTitle(List<FileOperation> operations) {
    if (!mounted || operations.isEmpty) return;
    final l10n = context.l10n;
    final String title;
    if (operations.length > 1) {
      title = l10n.fileOpsTransfersInProgressTitle;
    } else {
      final op = operations.single;
      final fraction = op.progressFraction;
      title = _isRunning(op) && fraction != null
          ? l10n.fileOpWinPercentComplete(
              (fraction * 100).floor().clamp(0, 100),
            )
          : op.shortSummary;
    }
    if (title == _lastTitle) return;
    _lastTitle = title;
    SecondaryWindowScope.maybeOf(context)?.setTitle(title);
  }

  /// Makes the window as tall as its cards (Windows only; elsewhere it keeps
  /// the height it was opened with).
  void _updateWindowHeight(List<FileOperation> operations) {
    if (!mounted || operations.isEmpty) return;
    final caption = NativeWindowChrome.of(context)
        ? 0.0
        : kDesktopTitleBarHeight;
    final height =
        FileOperationsWindowPage.listHeightFor(
          operations,
          FileOperationsWindowPage.textScalerOf(context),
        ) +
        caption;
    if (height == _lastHeight) return;
    _lastHeight = height;
    final viewId = View.maybeOf(context)?.viewId;
    if (viewId != null) setWindowContentHeight(viewId, height);
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = FileOperationsWindowPage.textScalerOf(context);
    return MediaQuery(
      // The cards are laid out for this scale (see runningCardHeight).
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: Scaffold(
        body: ListenableBuilder(
          // The window follows the list of operations, and (for its title)
          // the progress of each.
          listenable: Listenable.merge(<Listenable>[
            widget.manager,
            ...widget.manager.shown,
          ]),
          builder: (context, _) {
            final operations = widget.manager.shown;
            // The title and the height are set after this frame, and only
            // when they changed.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _updateWindowTitle(operations);
              _updateWindowHeight(operations);
            });
            if (operations.isEmpty) return const SizedBox.shrink();
            return Scrollbar(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: operations.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final op = operations[index];
                  return SizedBox(
                    height: FileOperationsWindowPage._cardHeight(
                      op,
                      textScaler,
                    ),
                    child: _OperationCard(
                      key: ValueKey<int>(op.id),
                      operation: op,
                      manager: widget.manager,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Layout of a card that shows progress ────────────────────────────────────
//
// The text here is set for a small desktop panel, not for touch: the theme's
// body and label styles carry the loose letter spacing and the sizes that
// Material uses on phones, which reads as oversized and ragged at this size.
// Every line has an explicit line height so that the card's height (see
// `FileOperationsWindowPage.runningCardHeight`) can be worked out exactly.

const double _kCardPaddingTop = 10;
const double _kCardPaddingBottom = 12;
const double _kTitleToBarGap = 4;
const double _kBarToStatsGap = 8;
const double _kCloseButtonSize = 28;
const double _kBarThickness = 5;
const double _kStatIconSize = 14;

const double _kTitleFontSize = 13;
const double _kTitleLineHeight = 1.3;

/// The name of the file being worked on is long and has no spaces; two lines
/// keep the end of it (its extension) from being cut off.
const int _kTitleMaxLines = 2;

const double _kPercentFontSize = 12;
const double _kPercentLineHeight = 1.2;
const double _kStatFontSize = 12;
const double _kStatLineHeight = 1.3;

double _lineHeight(TextScaler scaler, double fontSize, double lineHeight) =>
    scaler.scale(fontSize) * lineHeight;

bool _isRunning(FileOperation op) =>
    op.status == FileOperationStatus.pending ||
    op.status == FileOperationStatus.running;

/// One operation in the window: its progress while it runs, a short result
/// when it ended with a problem.
class _OperationCard extends StatefulWidget {
  const _OperationCard({
    super.key,
    required this.operation,
    required this.manager,
  });

  final FileOperation operation;
  final FileOperationWindows manager;

  @override
  State<_OperationCard> createState() => _OperationCardState();
}

class _OperationCardState extends State<_OperationCard> {
  /// How often the speed is measured at most.
  static const Duration _sampleEvery = Duration(milliseconds: 400);

  DateTime? _lastSampleAt;
  int _lastSampleBytes = 0;
  double? _speed;

  FileOperation get _op => widget.operation;

  @override
  void initState() {
    super.initState();
    _lastSampleBytes = _op.transferredBytes;
    _op.addListener(_measureSpeed);
  }

  @override
  void dispose() {
    _op.removeListener(_measureSpeed);
    super.dispose();
  }

  /// The speed over the last moments, smoothed, as opposed to the operation's
  /// own figure, which is the average since it started.
  void _measureSpeed() {
    if (_op.status != FileOperationStatus.running) return;
    final now = DateTime.now();
    final last = _lastSampleAt;
    final bytes = _op.transferredBytes;
    if (last == null) {
      _lastSampleAt = now;
      _lastSampleBytes = bytes;
      return;
    }
    final elapsed = now.difference(last);
    if (elapsed < _sampleEvery) return;
    final instant =
        (bytes - _lastSampleBytes) / (elapsed.inMicroseconds / 1000000.0);
    _lastSampleAt = now;
    _lastSampleBytes = bytes;
    if (instant < 0) return;
    final previous = _speed;
    _speed = previous == null ? instant : previous * 0.6 + instant * 0.4;
  }

  int? get _percent {
    final fraction = _op.progressFraction;
    if (fraction == null) return null;
    return (fraction * 100).floor().clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _op,
      builder: (context, _) =>
          _isRunning(_op) ? _buildProgress(context) : _buildResult(context),
    );
  }

  // ── While it runs ─────────────────────────────────────────────────────────

  Widget _buildProgress(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final percent = _percent;
    final hasSize = _op.totalBytes > 0;

    final remainingBytes = math.max(0, _op.totalBytes - _op.transferredBytes);
    final total = _op.totalCount > 0 ? _op.totalCount : _op.items.length;
    final done = _op.doneCount + _op.failCount + _op.skipCount;
    final remainingItems = math.max(0, total - done);
    final eta = _op.estimatedTimeRemaining;
    final etaText = eta == null ? '…' : formatDuration(eta);
    // Nothing is left to count down (the last bytes are being finished off):
    // "… · 0 · 0 B" says nothing then, so only the speed stays.
    final finishing = hasSize && remainingItems == 0 && remainingBytes == 0;

    final activity = _op.currentActivity.isNotEmpty
        ? _op.currentActivity
        : _op.shortSummary;

    // The theme's text styles are the phone ones (size, and a letter spacing
    // of 0.25 to 0.5), which looks big and loose in a panel this small.
    final titleStyle = text.bodyMedium?.copyWith(
      fontSize: _kTitleFontSize,
      fontWeight: FontWeight.w600,
      height: _kTitleLineHeight,
      letterSpacing: 0,
    );
    final percentStyle = text.labelLarge?.copyWith(
      fontSize: _kPercentFontSize,
      height: _kPercentLineHeight,
      letterSpacing: 0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final muted = text.bodySmall?.copyWith(
      fontSize: _kStatFontSize,
      height: _kStatLineHeight,
      letterSpacing: 0,
      color: cs.onSurfaceVariant,
    );

    final speed = hasSize && _speed != null
        ? _Stat(
            icon: Icons.speed_rounded,
            label: '${formatBytes(_speed!.round())}/s',
            tooltip: l10n.fileOpWinSpeed(formatBytes(_speed!.round())),
            style: muted,
          )
        : null;
    final timeLeft = hasSize && !finishing
        ? _Stat(
            icon: Icons.schedule_rounded,
            label: etaText,
            tooltip: l10n.fileOpWinTimeRemaining(
              eta == null ? l10n.fileOpWinCalculating : etaText,
            ),
            style: muted,
          )
        : null;
    final itemsLeft = finishing
        ? null
        : _Stat(
            icon: Icons.insert_drive_file_outlined,
            label: hasSize
                ? '$remainingItems · ${formatBytes(remainingBytes)}'
                : '$remainingItems',
            tooltip: hasSize
                ? l10n.fileOpWinItemsRemaining(
                    remainingItems,
                    formatBytes(remainingBytes),
                  )
                : l10n.fileOpWinItemsRemainingNoSize(remainingItems),
            style: muted,
          );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        _kCardPaddingTop,
        6,
        _kCardPaddingBottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: _summary(context),
                  child: Text(
                    activity,
                    style: titleStyle,
                    maxLines: _kTitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(
                width: _kCloseButtonSize,
                height: _kCloseButtonSize,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  iconSize: 16,
                  padding: EdgeInsets.zero,
                  tooltip: l10n.fileOpsCancelTooltip,
                  onPressed: _op.cancelRequested ? null : _op.requestCancel,
                ),
              ),
            ],
          ),
          const SizedBox(height: _kTitleToBarGap),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: _op.progressFraction,
                      minHeight: _kBarThickness,
                      backgroundColor: cs.surfaceContainerHighest,
                      color: cs.primary,
                    ),
                  ),
                ),
                if (percent != null) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$percent%',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      style: percentStyle,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: _kBarToStatsGap),
          // One line, always the same height: a figure that is too long for
          // the room shortens instead of wrapping onto a second line, which
          // would push the card past its height.
          SizedBox(
            height: FileOperationsWindowPage._statsRowHeight(
              MediaQuery.textScalerOf(context),
            ),
            child: Row(
              children: [
                if (speed != null) speed,
                if (timeLeft != null) ...[
                  if (speed != null) const SizedBox(width: 16),
                  timeLeft,
                ],
                if (itemsLeft != null) ...[
                  if (speed != null || timeLeft != null)
                    const SizedBox(width: 16),
                  Flexible(child: itemsLeft),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Copying 3 items from A to B", or the shorter forms for operations that
  /// only have a source (delete, export, extract) or only a destination
  /// (import). Shown when hovering the card's first line.
  String _summary(BuildContext context) {
    final l10n = context.l10n;
    final items = l10n.fileOpItemsCount(_op.items.length);
    final verb = _op.verbIng;
    if (_op.isTransfer) {
      return l10n.fileOpWinFromTo(
        verb,
        items,
        _op.sourceDisplayName,
        _op.destDisplayName,
      );
    }
    if (_op.isImport) {
      return l10n.fileOpWinTo(verb, items, _op.destDisplayName);
    }
    return l10n.fileOpWinFrom(verb, items, _op.sourceDisplayName);
  }

  // ── When it ended with a problem ──────────────────────────────────────────

  Widget _buildResult(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final failed = _op.itemStatuses
        .where((s) => s.result == FileItemResult.failed)
        .toList();
    final stopped = _op.status == FileOperationStatus.interrupted;
    final headline =
        (_op.status == FileOperationStatus.failed ||
            _op.status == FileOperationStatus.diskFull ||
            stopped)
        // A paused transfer says why (the lock, the app closing) first.
        ? (_op.errorSummary ?? _op.stopReasonText ?? _op.completionSummary)
        : _op.completionSummary;
    // Hovering the count lists what failed. File names from a vault that is
    // locked are not shown.
    final details = _op.namesHidden
        ? ''
        : failed
              .take(8)
              .map(
                (s) => s.errorMessage == null
                    ? s.item.name
                    : '${s.item.name}: ${s.errorMessage}',
              )
              .join('\n');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // How far a stopped transfer got; resuming it is done from
                // the transfers list in the main window.
                if (stopped && _op.manifest != null)
                  Text(
                    _op.completionSummary,
                    style: text.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else if (failed.isNotEmpty)
                  Tooltip(
                    message: details,
                    child: Text(
                      l10n.fileOpsItemsFailedLabel(failed.length),
                      style: text.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 28,
            height: 28,
            child: IconButton(
              icon: const Icon(Icons.close_rounded),
              iconSize: 16,
              padding: EdgeInsets.zero,
              tooltip: l10n.closeButton,
              onPressed: () => widget.manager.dismissResult(_op),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small figure with an icon, such as the speed or the time left. Hovering
/// it says in words what it is.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.style,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: _kStatIconSize, color: style?.color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: style,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
