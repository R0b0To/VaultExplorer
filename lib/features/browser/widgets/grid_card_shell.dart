import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/theme/file_manager_skin_scope.dart';
import 'package:vaultexplorer/core/theme/skin/file_manager_skin.dart';
import 'package:vaultexplorer/data/models/long_file_name_display_mode.dart';
import 'package:vaultexplorer/features/browser/widgets/file_name_label.dart';
import 'package:vaultexplorer/features/browser/widgets/picker_selection_scope.dart';

/// Shared utility methods for grid and masonry views.
abstract final class GridCardUtils {
  /// Dynamically computes responsive icon size based on tile width and column count.
  static double calculateIconSize(
    BuildContext context,
    int columns, {
    double spacing = 8,
    double? viewportWidth,
  }) {
    final width = viewportWidth ?? MediaQuery.sizeOf(context).width;
    final tileWidth = (width - 20 - (columns - 1) * spacing) / columns;

    final factor = switch (columns) {
      1 => 0.85,
      2 => 0.58, // ~105px in portrait
      3 => 0.50, // ~58px
      4 => 0.46, // ~42px
      _ => 0.42, // ~32-36px for 5+ columns
    };

    return (tileWidth * factor).clamp(32.0, 200.0);
  }

  static Color folderCardColor(ColorScheme cs, {required bool isMounted}) {
    return isMounted
        ? cs.tertiaryContainer.withValues(alpha: 0.32)
        : cs.secondaryContainer.withValues(alpha: 0.32);
  }
}

/// Selection checkmark badge.
class GridCheckBadge extends StatelessWidget {
  final Color color;
  final Color onColor;

  const GridCheckBadge({
    super.key,
    required this.color,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(
          Icons.check_rounded,
          size: AppIconSize.inline,
          color: onColor,
        ),
      );
}

/// Unified card container for both [FileGridView] and [FileMasonryView].
class GridCardShell extends StatelessWidget {
  final Widget preview;
  final String label;

  /// The item's real name, when [label] may leave out its extension.
  final String? renameKey;
  final String? searchQuery;
  final bool isSelected;
  final bool isSelectionMode;
  final bool showFileName;
  final LongFileNameDisplayMode longFileNameMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback? onMoreTap;

  /// Whether the 3-dots button is offered at all. Mirrors the list layout's
  /// `showItemActionsMenu` setting; the button also needs [onMoreTap] and is
  /// hidden while selecting (except on desktop) and on placeholders. It sits at the end of the
  /// file name row, so it is hidden whenever the name is ([showFileName]).
  final bool showMoreButton;
  final bool isPinned;
  final bool isBookmark;
  final bool isShortcut;
  final bool isDocumentProviderMounted;
  final bool isSynced;
  final bool isPlaceholder;
  final Color? cardColor;

  /// Whether this card represents a folder rather than a file. Lets the active
  /// skin style the two independently (see [FileManagerSkin]).
  final bool isFolder;

  /// Pass [aspectRatio] for Masonry items. Leave null for standard GridView items.
  final double? aspectRatio;

  /// Corner radius of the card (and so of the clipped preview). 12 is the
  /// default rounded look; 0 gives square cards.
  final double cornerRadius;

  /// When non-null, skips the footer [LayoutBuilder] used to detect narrow
  /// cards (`tileWidth < 100`).
  final bool? compactFooter;

  const GridCardShell({
    super.key,
    required this.preview,
    required this.label,
    this.renameKey,
    this.searchQuery,
    required this.isSelected,
    required this.isSelectionMode,
    this.showFileName = true,
    this.longFileNameMode = LongFileNameDisplayMode.ellipsizeEnd,
    required this.onTap,
    required this.onLongPress,
    this.onMoreTap,
    this.showMoreButton = true,
    this.isPinned = false,
    this.isBookmark = false,
    this.isShortcut = false,
    this.isDocumentProviderMounted = false,
    this.isSynced = false,
    this.isPlaceholder = false,
    this.cardColor,
    this.isFolder = false,
    this.aspectRatio,
    this.cornerRadius = 12.0,
    this.compactFooter,
  });
  @override
  Widget build(BuildContext context) {
    final perfT0 = PerfTrace.begin();
    final built = _buildCard(context);
    PerfTrace.end('ui.grid_card.build', perfT0);
    return built;
  }

  Widget _buildCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final skin = FileManagerSkinScope.of(context);
    final inPicker = PickerSelectionScope.of(context);

    // The button lives in the name row, so it goes away with the name. The
    // row keeps a slot for it even while the icon is hidden (selecting,
    // placeholders), so the name does not shift and a masonry card does not
    // change height.
    final hasMoreSlot = showFileName && showMoreButton && onMoreTap != null;
    // Desktop selects with a plain click and opening the menu selects the
    // card too, so there the button stays while selecting.
    final moreVisible =
        hasMoreSlot &&
        (!isSelectionMode || PlatformFeatures.isDesktop) &&
        !isPlaceholder;

    Widget previewStack = Stack(
      fit: StackFit.expand,
      children: [
          // Keep preview paint, including folder badges, out of the name row.
        if (showFileName) ClipRect(child: preview) else preview,
        if (isSelected)
          DecoratedBox(
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
            ),
          ),
        // The status badges stay while selected: the checkmark sits at the
        // opposite corner, so the two never overlap.
        if (isShortcut || isPinned || isBookmark || isDocumentProviderMounted || isSynced)
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isShortcut)
                      Icon(
                        Icons.shortcut_rounded,
                        size: 13,
                        color: cs.primary,
                      ),
                    if (isPinned) ...[
                      if (isShortcut) const SizedBox(width: 3),
                      Icon(
                        Icons.push_pin_rounded,
                        size: 13,
                        color: cs.primary,
                      ),
                    ],
                    if (isBookmark) ...[
                      if (isPinned || isShortcut) const SizedBox(width: 3),
                      Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: context.semanticColors.bookmark,
                      ),
                    ],
                    if (isDocumentProviderMounted) ...[
                      if (isPinned || isBookmark || isShortcut) const SizedBox(width: 3),
                      Icon(
                        Icons.folder_shared_rounded,
                        size: 13,
                        color: cs.tertiary,
                      ),
                    ],
                    if (isSynced) ...[
                      if (isPinned || isBookmark || isShortcut || isDocumentProviderMounted)
                        const SizedBox(width: 3),
                      Icon(
                        Icons.sync_rounded,
                        size: 13,
                        color: cs.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        // Desktop selects with click / ctrl / shift / marquee, so the checkmark
        // is noise there; the border, card tint and preview overlay already
        // highlight the card. Touch keeps the badge as its selection cue.
        // A picker always shows it: there a plain click toggles.
        if (isSelected && (inPicker || !PlatformFeatures.isDesktop))
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: GridCheckBadge(
                color: cs.primary,
                onColor: cs.onPrimary,
              ),
            ),
          ),
        // In a picker, an empty circle says a file can be ticked.
        if (inPicker &&
            isSelectionMode &&
            !isSelected &&
            !isFolder &&
            !isPlaceholder)
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                width: AppIconSize.inline + 8,
                height: AppIconSize.inline + 8,
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outline, width: 2),
                ),
              ),
            ),
          ),
        if (isPlaceholder)
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.0,
                    color: cs.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final nameLabel = FileNameLabel(
      text: label,
      renameKey: renameKey ?? label,
      query: searchQuery,
      mode: longFileNameMode,
      style: skin.nameStyle(
        textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
        isDir: isFolder,
      ),
    );

     Widget buildMoreFooter(bool compact) {
      final size = compact ? 24.0 : 28.0;
      return Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          compact ? 8 : 10,
          compact ? 4 : 3,
          2,
          compact ? 4 : 3,
        ),
        child: Row(
          children: [
            Expanded(child: Center(child: nameLabel)),
            SizedBox(
              width: size,
              height: size,
              child: moreVisible
                  ? IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: compact ? 18 : 20,
                      color: cs.onSurfaceVariant,
                      icon: const Icon(Icons.more_vert_rounded),
                      onPressed: onMoreTap,
                    )
                  : null,
            ),
          ],
        ),
      );
    }

    Widget footer = hasMoreSlot
        ? (compactFooter != null
            ? buildMoreFooter(compactFooter!)
            : LayoutBuilder(
                builder: (context, constraints) =>
                    buildMoreFooter(constraints.maxWidth < 100),
              ))
        : Container(
            alignment: Alignment.center,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: nameLabel,
          );

    Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: aspectRatio != null ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (aspectRatio != null)
          AspectRatio(aspectRatio: aspectRatio!, child: previewStack)
        else
          Expanded(child: previewStack),
        if (showFileName) footer,
      ],
    );

    // The card behind the preview: tinted (classic), a thin outline, or no
    // box at all, per the active skin. Selection always wins so it stays
    // visible whatever the skin.
    Color fill = Colors.transparent;
    BorderSide side = BorderSide.none;
    if (isSelected) {
      fill = cs.primaryContainer.withValues(alpha: 0.3);
      side = BorderSide(color: cs.primary, width: 2.0);
    } else {
      switch (skin.styleFor(isDir: isFolder).container) {
        case SkinContainerStyle.filled:
          fill = cardColor ?? GridCardUtils.folderCardColor(cs, isMounted: false);
          side = BorderSide.none;
        case SkinContainerStyle.outlined:
          fill = Colors.transparent;
          side = BorderSide(color: cs.outlineVariant, width: 1.2);
        case SkinContainerStyle.none:
          break;
      }
    }

     Widget cell = Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        side: side,
      ),
      color: fill,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // Right-click opens the same menu as the more button.
        onSecondaryTap: isPlaceholder ? null : onMoreTap,
        child: body,
      ),
    );

   if (isPlaceholder) {
      cell = Opacity(opacity: 0.5, child: cell);
    }
    return RepaintBoundary(child: cell);
  }
}
