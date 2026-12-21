import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';

/// Whether sheets opened from [context] show as centered dialogs.
///
/// Always on a desktop OS, whatever the window size (a bottom sheet is a touch
/// idiom, and in a small desktop window it still reads as a phone screen), and
/// on any other window large enough for the docked sidebar (tablet landscape,
/// unfolded foldable).
bool prefersSheetDialog(BuildContext context) =>
    PlatformFeatures.isDesktop || context.prefersDialogs;

/// Space the desktop dialog leaves above a sheet that would show a drag handle
/// as a bottom sheet (see [showAdaptiveSheet]).
const double kAdaptiveSheetDialogTopGap = 20;

/// Shows [builder]'s content as a bottom sheet on a phone or small tablet and
/// as a centered modal dialog on a desktop or large window.
///
/// A drop-in for `showModalBottomSheet`. The sheet-only options
/// ([showDragHandle], [enableDrag], [isScrollControlled], [useSafeArea]) apply
/// to the bottom sheet only; the dialog draws its own rounded surface, is
/// dismissed with Escape or by tapping outside as long as [isDismissible]
/// allows it, and takes [dialogMaxWidth] as its width limit.
///
/// In the dialog, the content sees the dialog's own size as the window size
/// (`MediaQuery.size`, zero safe-area padding). Sheets that choose a
/// portrait/landscape or compact/wide layout from the media query (the PIN and
/// pattern pads, the reader settings) therefore lay out for the 560 px dialog
/// they are in, not for the whole desktop window behind it.
///
/// [constraints] caps the dialog too: its `maxWidth` lowers [dialogMaxWidth]
/// and its `maxHeight` lowers the dialog's height limit.
///
/// [dialogAlignment] places the dialog. Leave it centered for ordinary
/// sheets; a panel that should stay clear of the content behind it (a reader's
/// settings over the book, with a transparent [barrierColor]) can anchor to
/// `Alignment.bottomCenter`, where it sits flush with the bottom edge like the
/// sheet it replaces. A transparent [backgroundColor] gives a dialog with no
/// surface of its own, for content that draws its own.
///
/// For a sheet built on `DraggableScrollableSheet`, put
/// [AdaptiveDraggableSheet] in the builder instead: the dialog has no drag
/// extent to resize.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool? showDragHandle,
  bool enableDrag = true,
  bool isDismissible = true,
  bool useRootNavigator = false,
  Color? backgroundColor,
  Color? barrierColor,
  double? elevation,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  double dialogMaxWidth = 560,
  AlignmentGeometry dialogAlignment = Alignment.center,
}) {
  if (!prefersSheetDialog(context)) {
    return showModalBottomSheet<T>(
      context: context,
      builder: builder,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      useRootNavigator: useRootNavigator,
      backgroundColor: backgroundColor,
      barrierColor: barrierColor,
      elevation: elevation,
      shape: shape,
      constraints: constraints,
    );
  }

  final theme = Theme.of(context);
  final transparent = backgroundColor == Colors.transparent;
  final surface =
      backgroundColor ??
      theme.bottomSheetTheme.modalBackgroundColor ??
      theme.bottomSheetTheme.backgroundColor ??
      theme.colorScheme.surfaceContainerLow;
  final windowHeight = MediaQuery.sizeOf(context).height;
  final maxWidth = math.min(
    dialogMaxWidth,
    constraints?.maxWidth ?? double.infinity,
  );
  final maxHeight = math.min(
    math.max(240.0, windowHeight - 48),
    constraints?.maxHeight ?? double.infinity,
  );
  final anchoredBottom = dialogAlignment == Alignment.bottomCenter;
  // A bottom sheet's drag handle is also its top margin: sheets that show one
  // start their content at the very top (top padding 0). The dialog has no
  // handle, so it gives that room itself, or the title touches the top edge.
  final handleGap =
      !transparent &&
          (showDragHandle ?? theme.bottomSheetTheme.showDragHandle ?? false)
      ? kAdaptiveSheetDialogTopGap
      : 0.0;

  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    barrierColor: barrierColor ?? Colors.black54,
    useRootNavigator: useRootNavigator,
    builder: (dialogContext) => Dialog(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: transparent ? 0.0 : elevation,
      shadowColor: transparent ? Colors.transparent : null,
      clipBehavior: transparent ? Clip.none : Clip.antiAlias,
      alignment: dialogAlignment,
      insetPadding: EdgeInsets.fromLTRB(24, 24, 24, anchoredBottom ? 0 : 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: LayoutBuilder(
          builder: (context, box) {
            final media = MediaQuery.of(context);
            // A dialog is a portrait-shaped surface. In a window about 600 px
            // high a 560 px dialog is a few pixels wider than the 552 px it
            // has left, which made every sheet that picks its layout from the
            // orientation switch to the cramped phone-landscape one. A dialog
            // that tall has the room for the normal layout, so report it as
            // just narrower than it is tall (the 1 px is not visible to any
            // width based decision). A genuinely short dialog stays landscape.
            final reportedWidth =
                box.maxWidth > box.maxHeight &&
                    box.maxHeight >= AppBreakpoints.compactLandscapeMaxHeight
                ? box.maxHeight - 1
                : box.maxWidth;
            return MediaQuery(
              data: media.copyWith(
                size: Size(reportedWidth, box.maxHeight - handleGap),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: handleGap == 0
                  ? Builder(builder: builder)
                  : Padding(
                      padding: EdgeInsets.only(top: handleGap),
                      child: Builder(builder: builder),
                    ),
            );
          },
        ),
      ),
    ),
  );
}

/// A drop-in for `DraggableScrollableSheet(expand: false, ...)` inside a
/// [showAdaptiveSheet] builder.
///
/// On a phone it is the draggable sheet, unchanged. Where [showAdaptiveSheet]
/// opens a dialog there is nothing to drag, so the content gets a fixed-height
/// panel instead: [initialChildSize] of the dialog's available height, between
/// 360 px and [dialogMaxHeight], with an ordinary scroll controller for the
/// content's list.
class AdaptiveDraggableSheet extends StatefulWidget {
  const AdaptiveDraggableSheet({
    super.key,
    required this.builder,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 1.0,
    this.dialogMaxHeight = 720,
  });

  final ScrollableWidgetBuilder builder;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;

  /// Tallest the panel grows in a dialog.
  final double dialogMaxHeight;

  @override
  State<AdaptiveDraggableSheet> createState() => _AdaptiveDraggableSheetState();
}

class _AdaptiveDraggableSheetState extends State<AdaptiveDraggableSheet> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!prefersSheetDialog(context)) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: widget.initialChildSize,
        minChildSize: widget.minChildSize,
        maxChildSize: widget.maxChildSize,
        builder: widget.builder,
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final available = box.maxHeight.isFinite
            ? box.maxHeight
            : MediaQuery.sizeOf(context).height;
        final wanted = math.min(
          widget.dialogMaxHeight,
          available * widget.initialChildSize,
        );
        final height = math.min(available, math.max(360.0, wanted));
        return SizedBox(
          height: height,
          child: widget.builder(context, _controller),
        );
      },
    );
  }
}
