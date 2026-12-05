import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/widgets/full_screen_drag_drawer.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_drag_session.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_pane_scope.dart';
import 'package:vaultexplorer/features/browser/widgets/item_grab_area.dart';
import 'package:vaultexplorer/features/browser/widgets/marquee_exclusion_area.dart';

/// A custom scale recognizer that prioritizes pinch-to-zoom over single-finger scrolling.
/// A custom scale recognizer that prioritizes pinch-to-zoom over single-finger scrolling
/// without leaking pointer IDs.
class _PinchScaleGestureRecognizer extends ScaleGestureRecognizer {
  _PinchScaleGestureRecognizer({super.debugOwner});

  final Set<int> _activePointers = <int>{};
  VoidCallback? onPinchEnd;

  /// True while no further finger may join (a drag is in progress, or this
  /// viewport is only a drop target for a drag started elsewhere).
  ValueGetter<bool>? isFrozen;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    if (isFrozen?.call() ?? false) return false;
    // A mouse cannot pinch, and a scale recognizer accepts after only ~2 px
    // of mouse travel (the "precise pointer" pan slop). That beat every item
    // drag, which starts a little later, and swallowed the gesture. Trackpad
    // pinches arrive as pan/zoom events, which are unaffected.
    if (event.kind == PointerDeviceKind.mouse) return false;
    return super.isPointerAllowed(event);
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _activePointers.add(event.pointer);
    if (_activePointers.length >= 2) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _activePointers.remove(event.pointer);
    }
    super.handleEvent(event);
  }

  @override
  void stopTrackingPointer(int pointer) {
    _activePointers.remove(pointer);
    super.stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _activePointers.clear();
    super.didStopTrackingLastPointer(pointer);
    onPinchEnd?.call();
  }

  @override
  void rejectGesture(int pointer) {
    _activePointers.remove(pointer);
    super.rejectGesture(pointer);
  }

  @override
  void dispose() {
    _activePointers.clear();
    super.dispose();
  }
}

/// The hold-to-select recognizer.
///
/// A stock [LongPressGestureRecognizer] with a shorter deadline than the
/// tiles' own (500 ms) one, and a per-pointer filter so it only takes part in
/// the gesture arena for touches that land on a real, non-placeholder item.
///
/// Living in the arena is what makes tap and hold mutually exclusive: if the
/// finger lifts before [duration], the tile's tap wins and nothing is
/// selected; once [duration] passes this recognizer accepts, which rejects the
/// tile's tap (and its own, later, long-press), so the release can never fire
/// a tap that toggles the fresh selection back off.
class _HoldSelectGestureRecognizer extends LongPressGestureRecognizer {
  _HoldSelectGestureRecognizer({super.duration, super.debugOwner});

  /// Returns whether a touch starting with [PointerDownEvent] may become a hold.
  bool Function(PointerDownEvent event)? pointerFilter;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    final filter = pointerFilter;
    if (filter != null && !filter(event)) return false;
    return super.isPointerAllowed(event);
  }
}

/// Carries the item index and [RawEntry] model in the render tree for
/// high-performance hit testing during hold range selection.
class HoldSelectMetadata {
  final int index;
  final RawEntry entry;

  /// Whether a mouse press on this item but off its [ItemGrabArea] (beside
  /// the name, in the details table) starts a marquee selection.
  final bool gapStartsMarquee;

  const HoldSelectMetadata({
    required this.index,
    required this.entry,
    this.gapStartsMarquee = false,
  });
}

/// Wraps an individual item (file or directory cell/tile) in a zero-overhead
/// [MetaData] box so [HoldRangeSelectContainer] can locate it in $O(1)$ time during
/// hold gestures.
class HoldSelectableItem extends StatelessWidget {
  final int index;
  final RawEntry entry;
  final Widget child;

  /// See [HoldSelectMetadata.gapStartsMarquee].
  final bool gapStartsMarquee;

  const HoldSelectableItem({
    super.key,
    required this.index,
    required this.entry,
    required this.child,
    this.gapStartsMarquee = false,
  });

  @override
  Widget build(BuildContext context) {
    return MetaData(
      metaData: HoldSelectMetadata(
        index: index,
        entry: entry,
        gapStartsMarquee: gapStartsMarquee,
      ),
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

/// How long a finger must rest on an item before hold-select fires.
///
/// Must stay *below* [kLongPressTimeout] (500 ms). Every tile also carries a
/// long-press recognizer with that deadline (an `InkWell` `onLongPress`, a
/// no-op in the browser views); the hold recognizer has to accept first, since
/// the first recognizer to accept wins the arena, and a longer delay here
/// would let the tile's no-op win and hold-select never fire.
const Duration kHoldSelectDelay = Duration(milliseconds: 400);

/// Wheel distance (logical px) that counts as one Ctrl+scroll zoom step. A
/// mouse notch is well above it (about 53 px on Linux, 100+ on Windows), so
/// each notch is one step, while free-spinning or high-resolution wheels with
/// tiny deltas accumulate up to it.
const double _kWheelZoomStepDistance = 40.0;

/// Scale handed to the pinch handlers for one wheel step. It must clear the
/// grid/masonry column thresholds (1.18 in, 0.82 out) in both directions, and
/// is a comfortable step for the list's continuous zoom.
const double _kWheelZoomStepScale = 1.3;

/// Quiet time after the last wheel step before the zoom gesture is ended
/// (this is when the list persists its zoom level).
const Duration _kWheelZoomIdle = Duration(milliseconds: 300);

/// A container that coordinates hold-to-select and hold-to-range-select across
/// any layout (List, Compact, Grid, Masonry) without interfering with native scrolling.
///
/// Features:
///  • Hold an item when [isSelectionMode] is false (selects initial item and enters selection mode).
///  • Hold another item when [isSelectionMode] is true (selects all items in range between anchor and held item).
///  • Moving the finger (past the touch slop) before the hold completes hands
///    the touch to native scrolling instead.
///  • A release before the hold completes is a plain tap; a completed hold
///    selects and the release does not also fire a tap (arena-exclusive).
///  • Seamless coexistence with pinch-to-zoom (2+ fingers).
class HoldRangeSelectContainer extends StatefulWidget {
  final Widget child;
  final List<RawEntry> items;
  final Set<RawEntry> selectedItems;
  final bool isSelectionMode;
  final ValueChanged<Set<RawEntry>> onSelectionChanged;
  final void Function(RawEntry entry)? onLongPressSelect;
  final bool enableHoldDrag;
  final bool enableMouseMarquee;

  /// Width of a strip along the right edge that belongs to a scrollbar
  /// handle. A mouse press there is a scroll gesture, not the start of a
  /// marquee or a hold selection.
  final double trailingMouseGutter;
  final GestureScaleStartCallback? onScaleStart;
  final GestureScaleUpdateCallback? onScaleUpdate;
  final GestureScaleEndCallback? onScaleEnd;
  final Duration holdDelay;

  const HoldRangeSelectContainer({
    super.key,
    required this.child,
    required this.items,
    required this.selectedItems,
    required this.isSelectionMode,
    required this.onSelectionChanged,
    this.onLongPressSelect,
    this.enableHoldDrag = false,
    this.enableMouseMarquee = false,
    this.trailingMouseGutter = 0,
    this.onScaleStart,
    this.onScaleUpdate,
    this.onScaleEnd,
    this.holdDelay = kHoldSelectDelay,
  });

  @override
  State<HoldRangeSelectContainer> createState() =>
      _HoldRangeSelectContainerState();
}

class _HoldRangeSelectContainerState extends State<HoldRangeSelectContainer> {
  final GlobalKey _containerKey = GlobalKey();

  Offset? _pointerDownPosition;
  HoldSelectMetadata? _pointerDownItem;
  RawEntry? _lastInteractedEntry;
  int? _lastInteractedIndex;
  bool _hasMoved = false;
  final Set<int> _downPointers = <int>{};
  final Set<int> _scrollInterruptPointers = <int>{};
  bool _scaleStarted = false;
  bool _wheelZoomActive = false;
  double _wheelZoomAccum = 0.0;
  Timer? _wheelZoomTimer;
  bool _isScrollActive = false;
  bool _scrollEndPending = false;
  bool _scrollEndResetScheduled = false;
  int? _rangeHoldPointer;
  int? _mouseMarqueePointer;
  Offset? _mouseMarqueeStart;
  Offset? _mouseMarqueeCurrent;
  bool _mouseMarqueeMoved = false;
  bool _mouseMarqueeAdditive = false;

  /// The marquee started on a row's empty stretch, not on blank list space: a
  /// plain click there belongs to the row (it selects or opens it), so letting
  /// go without moving must not clear the selection.
  bool _mouseMarqueeFromRowGap = false;
  bool _mouseMarqueeBlocksDrawer = false;
  Set<RawEntry> _mouseMarqueeBaseSelection = const {};

  /// The mouse pointer that went down on a [MarqueeExclusionArea] (the details
  /// table's header) and is keeping the drawer from taking its drag.
  int? _exclusionDrawerPointer;
  ValueChanged<bool>? _setDrawerDragBlocked;

  int? get _effectiveAnchorIndex {
    if (_lastInteractedEntry != null &&
        widget.selectedItems.contains(_lastInteractedEntry)) {
      final idx = widget.items.indexOf(_lastInteractedEntry!);
      if (idx >= 0) return idx;
    }
    if (_lastInteractedIndex != null &&
        _lastInteractedIndex! >= 0 &&
        _lastInteractedIndex! < widget.items.length &&
        widget.selectedItems.contains(widget.items[_lastInteractedIndex!])) {
      return _lastInteractedIndex;
    }
    if (widget.selectedItems.isEmpty) return null;
    final lastSelected = widget.selectedItems.last;
    final idx = widget.items.indexOf(lastSelected);
    return idx >= 0 ? idx : null;
  }

  @override
  void initState() {
    super.initState();
    assert(
      widget.holdDelay < kLongPressTimeout,
      'holdDelay must be shorter than kLongPressTimeout so the hold recognizer '
      'wins the gesture arena before the tiles\' own long-press does.',
    );
  }

  @override
  void didUpdateWidget(covariant HoldRangeSelectContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isSelectionMode || widget.selectedItems.isEmpty) {
      _lastInteractedIndex = null;
      _lastInteractedEntry = null;
    }
  }

  @override
  void dispose() {
    _wheelZoomTimer?.cancel();
    _wheelZoomTimer = null;
    if (_rangeHoldPointer != null) {
      _setDrawerDragBlocked?.call(false);
      _rangeHoldPointer = null;
    }
    if (_mouseMarqueeBlocksDrawer) {
      _setDrawerDragBlocked?.call(false);
      _mouseMarqueeBlocksDrawer = false;
    }
    if (_exclusionDrawerPointer != null) {
      _setDrawerDragBlocked?.call(false);
      _exclusionDrawerPointer = null;
    }
    super.dispose();
  }

  HoldSelectMetadata? _findItemAt(Offset globalPosition) {
    final renderBox =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || !renderBox.attached) {
      return null;
    }
    final localPosition = renderBox.globalToLocal(globalPosition);
    if (!renderBox.paintBounds.contains(localPosition)) return null;

    final result = BoxHitTestResult();
    renderBox.hitTest(result, position: localPosition);
    for (final hit in result.path) {
      final target = hit.target;
      if (target is RenderMetaData && target.metaData is HoldSelectMetadata) {
        return target.metaData as HoldSelectMetadata;
      }
    }
    return null;
  }

  /// Whether a press at [globalPosition] on [item] lands beside the item's
  /// grab area (its icon and name) on a row that allows a marquee there.
  bool _isRowGapPress(Offset globalPosition, HoldSelectMetadata item) {
    if (!item.gapStartsMarquee) return false;
    final renderBox =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || !renderBox.attached) {
      return false;
    }
    final result = BoxHitTestResult();
    renderBox.hitTest(
      result,
      position: renderBox.globalToLocal(globalPosition),
    );
    return !hitPathHasItemGrabArea(result);
  }

  // ── Gestures ───────────────────────────────────────────────────────────────

  /// Pointer filter for [_HoldSelectGestureRecognizer]: only touches that land
  /// on a real item may become a hold. A press that interrupts scrolling only
  /// stops the scroll; it must be released before a hold can select an item.
  /// Whether touches must not select or zoom right now: a drag of items is in
  /// progress (a second finger must not start another selection or gesture),
  /// or another viewport owns the drag and this one is only a drop target.
  bool _isFrozen() {
    if (!mounted) return false;
    if (BrowserPaneScope.peek(context)?.interactionLocked ?? false) return true;
    try {
      return ProviderScope.containerOf(
        context,
        listen: false,
      ).read(browserDragSessionProvider).isActive;
    } catch (_) {
      // Not under a ProviderScope (isolated widget tests): no drag can exist.
      return false;
    }
  }

  bool _shouldTrackHold(PointerDownEvent event) {
    if (_isFrozen()) return false;
    if (_isScrollActive || _scrollEndPending) {
      _scrollInterruptPointers.add(event.pointer);
      return false;
    }

    final item = _findItemAt(event.position);
    if (item == null || item.entry.isPlaceholder) return false;

    // A mouse never selects by holding: clicks, modifier clicks and the
    // marquee select, and pressing then moving drags the item.
    if (event.kind == PointerDeviceKind.mouse) return false;

    // A first hold is left to the item's drag recognizer (BrowserItemDragItem):
    // it selects the item at the hold delay and starts the drag a moment
    // later. In selection mode a hold on an already-selected item drags the
    // whole selection. Unselected items still use the hold recognizer for
    // range selection.
    if (widget.enableHoldDrag &&
        (!widget.isSelectionMode ||
            widget.selectedItems.contains(item.entry))) {
      return false;
    }
    return true;
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      _isScrollActive = true;
      _scrollEndPending = false;
    } else if (notification is ScrollEndNotification) {
      _isScrollActive = false;
      _scrollEndPending = true;

      // A press can itself end a ballistic scroll. Keep the activity visible
      // through the current frame so that press is still treated as the one
      // that stopped scrolling, even if ScrollEnd arrives before its hold
      // recognizer checks the pointer.
      if (!_scrollEndResetScheduled) {
        _scrollEndResetScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollEndPending = false;
          _scrollEndResetScheduled = false;
        });
      }
    }

    return false;
  }

  bool _isInScrollbarGutter(PointerDownEvent event) {
    if (widget.trailingMouseGutter <= 0 ||
        event.kind != PointerDeviceKind.mouse) {
      return false;
    }
    final box = _containerKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final local = box.globalToLocal(event.position);
    return local.dx >= box.size.width - widget.trailingMouseGutter;
  }

  /// Whether the press lands on a [MarqueeExclusionArea]: the header of the
  /// details table, which is inside this container but is not an item.
  bool _isInMarqueeExclusion(PointerDownEvent event) {
    final box = _containerKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final result = BoxHitTestResult();
    box.hitTest(result, position: box.globalToLocal(event.position));
    return hitPathHasMarqueeExclusion(result);
  }

  void _releaseExclusionDrawerBlock(int pointer) {
    if (_exclusionDrawerPointer != pointer) return;
    _exclusionDrawerPointer = null;
    _setDrawerDragBlocked?.call(false);
  }

  void _handlePointerDown(PointerDownEvent event) {
    _downPointers.add(event.pointer);
    if (_downPointers.length > 1) return;

    _hasMoved = false;
    _pointerDownPosition = event.position;
    if (_isInScrollbarGutter(event)) {
      // The scrollbar handle owns this press: no item, no marquee.
      _pointerDownItem = null;
      return;
    }
    if (_isInMarqueeExclusion(event)) {
      // The details table's header: resizing a column or clicking a label to
      // sort is not a selection gesture. No marquee, and letting go does not
      // clear the selection. A mouse drag there used to start a marquee that
      // also kept the drawer from taking the drag, so keep doing that.
      _pointerDownItem = null;
      if (event.kind == PointerDeviceKind.mouse && !_isFrozen()) {
        _exclusionDrawerPointer = event.pointer;
        _setDrawerDragBlocked?.call(true);
      }
      return;
    }
    _pointerDownItem = _findItemAt(event.position);
    final downItem = _pointerDownItem;
    final onRowGap =
        downItem != null &&
        event.kind == PointerDeviceKind.mouse &&
        _isRowGapPress(event.position, downItem);
    if (widget.enableMouseMarquee &&
        event.kind == PointerDeviceKind.mouse &&
        (event.buttons & kPrimaryButton) != 0 &&
        (downItem == null || onRowGap) &&
        !_isFrozen()) {
      _mouseMarqueeFromRowGap = onRowGap;
      _mouseMarqueePointer = event.pointer;
      _mouseMarqueeStart = event.position;
      _mouseMarqueeCurrent = event.position;
      _mouseMarqueeMoved = false;
      _mouseMarqueeAdditive =
          HardwareKeyboard.instance.isControlPressed ||
          HardwareKeyboard.instance.isMetaPressed ||
          HardwareKeyboard.instance.isShiftPressed;
      _mouseMarqueeBaseSelection = _mouseMarqueeAdditive
          ? Set<RawEntry>.from(widget.selectedItems)
          : const {};
      _mouseMarqueeBlocksDrawer = true;
      _setDrawerDragBlocked?.call(true);
    }
  }

  /// Called by the hold recognizer once the finger has rested on the item for
  /// the full hold delay (the arena has already been won at this point).
  void _handleHoldStart(LongPressStartDetails details) {
    if (!mounted || _downPointers.length != 1) return;
    final touchedItem = _pointerDownItem;
    if (touchedItem == null || touchedItem.entry.isPlaceholder) return;
    _rangeHoldPointer = _downPointers.single;
    _setDrawerDragBlocked?.call(true);

    if (!widget.isSelectionMode) {
      _lastInteractedIndex = touchedItem.index;
      _lastInteractedEntry = touchedItem.entry;
      HapticFeedback.selectionClick();
      widget.onLongPressSelect?.call(touchedItem.entry);
    } else {
      final anchorIndex = _effectiveAnchorIndex;
      if (anchorIndex != null && anchorIndex != touchedItem.index) {
        final minIndex = math.min(anchorIndex, touchedItem.index);
        final maxIndex = math.max(anchorIndex, touchedItem.index);

        final newSelection = Set<RawEntry>.from(widget.selectedItems);
        for (int i = minIndex; i <= maxIndex && i < widget.items.length; i++) {
          if (!widget.items[i].isPlaceholder) {
            newSelection.add(widget.items[i]);
          }
        }

        _lastInteractedIndex = touchedItem.index;
        _lastInteractedEntry = touchedItem.entry;
        HapticFeedback.selectionClick();
        widget.onSelectionChanged(newSelection);
      } else {
        _lastInteractedIndex = touchedItem.index;
        _lastInteractedEntry = touchedItem.entry;
        final newSelection = Set<RawEntry>.from(widget.selectedItems)
          ..add(touchedItem.entry);
        HapticFeedback.selectionClick();
        widget.onSelectionChanged(newSelection);
      }
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_downPointers.length != 1) return;

    if (_mouseMarqueePointer == event.pointer) {
      _mouseMarqueeCurrent = event.position;
      final start = _mouseMarqueeStart;
      if (start != null && (event.position - start).distance > 4.0) {
        _mouseMarqueeMoved = true;
        _updateMouseMarqueeSelection();
        setState(() {});
      }
      return;
    }

    final startPos = _pointerDownPosition;
    if (startPos != null && (event.position - startPos).distance > 12.0) {
      _hasMoved = true;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    _finishMouseMarquee(event.pointer);
    _releaseExclusionDrawerBlock(event.pointer);
    _downPointers.remove(event.pointer);
    if (_rangeHoldPointer == event.pointer) {
      _rangeHoldPointer = null;
      _setDrawerDragBlocked?.call(false);
    }
    final interruptedScroll = _scrollInterruptPointers.remove(event.pointer);
    if (!interruptedScroll && !_hasMoved && _pointerDownItem != null) {
      _lastInteractedIndex = _pointerDownItem!.index;
      _lastInteractedEntry = _pointerDownItem!.entry;
    }
    _pointerDownPosition = null;
    _pointerDownItem = null;
    _hasMoved = false;
    _checkScaleFinished();
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _finishMouseMarquee(event.pointer, cancelled: true);
    _releaseExclusionDrawerBlock(event.pointer);
    _downPointers.remove(event.pointer);
    if (_rangeHoldPointer == event.pointer) {
      _rangeHoldPointer = null;
      _setDrawerDragBlocked?.call(false);
    }
    _scrollInterruptPointers.remove(event.pointer);
    _pointerDownPosition = null;
    _pointerDownItem = null;
    _hasMoved = false;
    _checkScaleFinished();
  }

  void _finishMouseMarquee(int pointer, {bool cancelled = false}) {
    if (_mouseMarqueePointer != pointer) return;
    if (!cancelled &&
        !_mouseMarqueeMoved &&
        !_mouseMarqueeAdditive &&
        !_mouseMarqueeFromRowGap) {
      widget.onSelectionChanged(const <RawEntry>{});
    }
    if (_mouseMarqueeBlocksDrawer) {
      _setDrawerDragBlocked?.call(false);
    }
    _mouseMarqueePointer = null;
    _mouseMarqueeStart = null;
    _mouseMarqueeCurrent = null;
    _mouseMarqueeMoved = false;
    _mouseMarqueeAdditive = false;
    _mouseMarqueeFromRowGap = false;
    _mouseMarqueeBlocksDrawer = false;
    _mouseMarqueeBaseSelection = const {};
    if (mounted) setState(() {});
  }

  void _updateMouseMarqueeSelection() {
    final start = _mouseMarqueeStart;
    final current = _mouseMarqueeCurrent;
    if (start == null || current == null) return;
    final selectionRect = Rect.fromPoints(start, current);
    final nextSelection = Set<RawEntry>.from(_mouseMarqueeBaseSelection);
    final root = _containerKey.currentContext?.findRenderObject();
    if (root == null || !root.attached) return;

    void visit(RenderObject child) {
      if (child is RenderMetaData &&
          child.metaData is HoldSelectMetadata &&
          child.attached &&
          child.hasSize) {
        final item = child.metaData as HoldSelectMetadata;
        final itemRect = child.localToGlobal(Offset.zero) & child.size;
        if (!item.entry.isPlaceholder && selectionRect.overlaps(itemRect)) {
          nextSelection.add(item.entry);
        }
      }
      child.visitChildren(visit);
    }

    root.visitChildren(visit);
    if (nextSelection.length == widget.selectedItems.length &&
        nextSelection.containsAll(widget.selectedItems)) {
      return;
    }
    widget.onSelectionChanged(nextSelection);
  }

  Rect? _localMouseMarqueeRect() {
    final start = _mouseMarqueeStart;
    final current = _mouseMarqueeCurrent;
    final box = _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (start == null ||
        current == null ||
        box == null ||
        !box.attached ||
        !box.hasSize) {
      return null;
    }
    return Rect.fromPoints(
      box.globalToLocal(start),
      box.globalToLocal(current),
    );
  }

  void _checkScaleFinished() {
    if (_scaleStarted && _downPointers.length < 2) {
      _scaleStarted = false;
      widget.onScaleEnd?.call(ScaleEndDetails());
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    if (details.pointerCount >= 2) {
      _scaleStarted = true;
      widget.onScaleStart?.call(details);
    }
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount >= 2) {
      if (!_scaleStarted) {
        _scaleStarted = true;
        widget.onScaleStart?.call(
          ScaleStartDetails(
            focalPoint: details.focalPoint,
            localFocalPoint: details.localFocalPoint,
            pointerCount: details.pointerCount,
          ),
        );
      }
      widget.onScaleUpdate?.call(details);
    } else if (_scaleStarted && details.pointerCount < 2) {
      // One finger was lifted: immediately finish scaling so the remaining finger
      // can scroll natively without getting locked out.
      _scaleStarted = false;
      widget.onScaleEnd?.call(
        ScaleEndDetails(pointerCount: details.pointerCount),
      );
    }
  }

  // ── Ctrl + mouse wheel zoom ────────────────────────────────────────────────

  /// Ctrl+scroll is the desktop pinch: it drives the same scale callbacks as a
  /// two-finger gesture, one step per wheel notch.
  ///
  /// The event is registered with the pointer-signal resolver, which hands it
  /// to the first registrant only. This listener is stacked above the scroll
  /// view (see [build]), so it is reached before the scrollable and wins; a
  /// plain wheel is never registered here and still scrolls.
  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (widget.onScaleUpdate == null) return;
    if (!HardwareKeyboard.instance.isControlPressed) return;
    // A touch pinch owns the zoom, or items are being dragged.
    if (_scaleStarted || _isFrozen()) return;
    // Horizontal-only wheel: leave it to the scrollable.
    if (event.scrollDelta.dy == 0.0) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (PointerSignalEvent e) => _applyWheelZoom(e as PointerScrollEvent),
    );
  }

  void _applyWheelZoom(PointerScrollEvent event) {
    if (!mounted) return;
    final dy = event.scrollDelta.dy;
    // Reversing direction drops what was accumulated the other way.
    if (_wheelZoomAccum != 0.0 && (_wheelZoomAccum > 0.0) != (dy > 0.0)) {
      _wheelZoomAccum = 0.0;
    }
    _wheelZoomAccum += dy;
    if (_wheelZoomAccum.abs() >= _kWheelZoomStepDistance) {
      // Wheel up (negative dy) zooms in, like pinching out.
      final zoomIn = _wheelZoomAccum < 0.0;
      _wheelZoomAccum = 0.0;
      _wheelZoomActive = true;
      // Each step is its own start + update so every view measures it from
      // its current zoom: nothing accumulates past a limit, and reversing is
      // instant. The gesture is ended once, after the wheel goes quiet.
      widget.onScaleStart?.call(
        ScaleStartDetails(
          focalPoint: event.position,
          localFocalPoint: event.localPosition,
          pointerCount: 2,
        ),
      );
      final scale = zoomIn ? _kWheelZoomStepScale : 1.0 / _kWheelZoomStepScale;
      widget.onScaleUpdate?.call(
        ScaleUpdateDetails(
          focalPoint: event.position,
          localFocalPoint: event.localPosition,
          scale: scale,
          horizontalScale: scale,
          verticalScale: scale,
          pointerCount: 2,
        ),
      );
    }
    _wheelZoomTimer?.cancel();
    _wheelZoomTimer = Timer(_kWheelZoomIdle, _endWheelZoom);
  }

  void _endWheelZoom() {
    _wheelZoomTimer = null;
    _wheelZoomAccum = 0.0;
    if (!_wheelZoomActive) return;
    _wheelZoomActive = false;
    if (!mounted) return;
    widget.onScaleEnd?.call(ScaleEndDetails(pointerCount: 0));
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (_scaleStarted) {
      _scaleStarted = false;
      widget.onScaleEnd?.call(details);
    }
  }

  @override
  Widget build(BuildContext context) {
    _setDrawerDragBlocked = FullScreenDragDrawerScope.maybeOf(
      context,
    )?.setDrawerDragBlocked;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: RawGestureDetector(
        key: _containerKey,
        behavior: HitTestBehavior.translucent,
        gestures: <Type, GestureRecognizerFactory>{
          _HoldSelectGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                _HoldSelectGestureRecognizer
              >(
                () => _HoldSelectGestureRecognizer(duration: widget.holdDelay),
                (_HoldSelectGestureRecognizer instance) {
                  instance
                    ..pointerFilter = _shouldTrackHold
                    ..onLongPressStart = _handleHoldStart;
                },
              ),
          _PinchScaleGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                _PinchScaleGestureRecognizer
              >(() => _PinchScaleGestureRecognizer(), (
                _PinchScaleGestureRecognizer instance,
              ) {
                instance
                  ..isFrozen = _isFrozen
                  ..onStart = _handleScaleStart
                  ..onUpdate = _handleScaleUpdate
                  ..onEnd = _handleScaleEnd
                  ..onPinchEnd = _checkScaleFinished;
              }),
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: _handleScrollNotification,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              if (_mouseMarqueeMoved)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _MouseMarqueePainter(
                        rect: _localMouseMarqueeRect(),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              // Last child = hit-tested first. Translucent, so it never blocks
              // taps or hover below it, but its pointer-signal handler runs
              // before the scrollable's and can claim Ctrl+wheel for zoom.
              if (widget.onScaleUpdate != null)
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerSignal: _handlePointerSignal,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MouseMarqueePainter extends CustomPainter {
  final Rect? rect;
  final Color color;

  const _MouseMarqueePainter({required this.rect, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final selectionRect = rect;
    if (selectionRect == null) return;
    canvas.drawRect(
      selectionRect,
      Paint()..color = color.withValues(alpha: 0.14),
    );
    canvas.drawRect(
      selectionRect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _MouseMarqueePainter oldDelegate) =>
      oldDelegate.rect != rect || oldDelegate.color != color;
}
