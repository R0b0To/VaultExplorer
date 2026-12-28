import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/features/browser/widgets/cover_thumbnail_support.dart';
import 'package:vaultexplorer/features/browser/widgets/file_item_actions_sheet.dart'
    show FileThumbnailLeading;
import 'package:vaultexplorer/features/browser/widgets/folder_thumbnail_preview.dart';
import 'package:vaultexplorer/features/browser/widgets/preview_pane_content.dart';
import 'package:vaultexplorer/features/browser/widgets/preview_pane_media.dart';

/// A compact details and thumbnail panel for the file manager's current
/// selection. It sits beside a single pane and below the focused pane in
/// split desktop mode.
class BrowserPreviewPane extends StatelessWidget {
  /// Height left under a full-size preview for the name and the details.
  static const double _detailsExtent = 150;

  final MountedContainer container;
  final Set<RawEntry> selectedItems;
  final List<RawEntry> currentItems;
  final String folderName;
  final int? folderTotalBytes;
  final bool folderStatsLoading;
  final String currentDirPath;
  final ThumbnailCacheMode cacheMode;
  final ThumbnailQuality quality;
  final bool isBottom;
  final ArchiveContext? archiveContext;
  final String? archiveRootPath;

  /// The workspace tab this pane belongs to; a preview that is playing marks
  /// it with the "playing" indicator.
  final TabId? tabId;

  const BrowserPreviewPane({
    super.key,
    required this.container,
    required this.selectedItems,
    required this.currentItems,
    required this.folderName,
    this.folderTotalBytes,
    this.folderStatsLoading = false,
    required this.currentDirPath,
    required this.cacheMode,
    required this.quality,
    this.isBottom = false,
    this.archiveContext,
    this.archiveRootPath,
    this.tabId,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final previewingCurrentFolder = selectedItems.isEmpty;
    final entry = selectedItems.length == 1
        ? selectedItems.first
        : previewingCurrentFolder
        ? RawEntry(name: folderName, isDir: true, sizeBytes: 0, modifiedSecs: 0)
        : null;
    final folderCount = currentItems.where((item) => item.isDir).length;
    final fileCount = currentItems.length - folderCount;
    final listedFileBytes = currentItems.fold<int>(
      0,
      (total, item) => total + (item.isDir ? 0 : item.sizeBytes),
    );
    final folderSize = folderTotalBytes == null
        ? folderStatsLoading
              ? context.l10n.sizeCalculatingLabel
              : formatBytes(listedFileBytes)
        : formatBytes(folderTotalBytes!);
    // Content that is shown for real (full-resolution image, playable video or
    // audio, the start of a text file, a font specimen) gets a larger area than
    // the generic thumbnail. Archives cannot be read through the container
    // path, so they keep the thumbnail only.
    final namedKind =
        entry != null &&
            !entry.isDir &&
            !entry.isPlaceholder &&
            archiveContext == null
        ? previewPaneKindFor(entry.name)
        : PreviewPaneKind.none;
    // Documents and books with a first page or cover to show.
    final hasCoverPreview =
        entry != null &&
        !entry.isDir &&
        !entry.isPlaceholder &&
        archiveContext == null &&
        (namedKind == PreviewPaneKind.none ||
            namedKind == PreviewPaneKind.unknownText) &&
        hasCoverThumbnail(entry.name);
    final previewKind = hasCoverPreview ? PreviewPaneKind.none : namedKind;
    final isRichPreview =
        hasCoverPreview ||
        (previewKind != PreviewPaneKind.none &&
            previewKind != PreviewPaneKind.unknownText);
    final imageExtent = isBottom ? 132.0 : 240.0;

    return Material(
      color: cs.surfaceContainerLow,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: isBottom
                ? BorderSide.none
                : BorderSide(color: cs.outlineVariant),
            top: isBottom
                ? BorderSide(color: cs.outlineVariant)
                : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(isBottom ? 12 : 16),
          child: selectedItems.length > 1
              ? _MultipleSelectionSummary(entries: selectedItems)
              : entry == null
              ? _EmptyPreview()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // Real content fills the pane and grows with it: text
                    // takes the height, pictures and players a square as wide
                    // as the pane. A plain icon or thumbnail stays compact.
                    final double previewHeight;
                    if (!constraints.maxHeight.isFinite) {
                      previewHeight = imageExtent;
                    } else if (isBottom) {
                      previewHeight = constraints.maxHeight;
                    } else if (isRichPreview) {
                      final room = constraints.maxHeight - _detailsExtent;
                      previewHeight = math.max(
                        96.0,
                        previewKind == PreviewPaneKind.text
                            ? room
                            : math.min(room, constraints.maxWidth),
                      );
                    } else {
                      previewHeight = (constraints.maxHeight * 0.45)
                          .clamp(96.0, imageExtent)
                          .toDouble();
                    }
                    final fallbackColor = entry.isDir
                        ? cs.secondary
                        : colorForFile(entry.name);
                    final thumbnailContent = previewingCurrentFolder
                        ? archiveContext == null
                              ? FolderThumbnailPreview(
                                  key: ValueKey<String>(
                                    'desktop_preview_folder:${container.volId}:$currentDirPath',
                                  ),
                                  container: container,
                                  folderPath: currentDirPath,
                                  cacheMode: cacheMode,
                                  quality: quality,
                                  iconSize: 64,
                                  previewSize: 96,
                                  child: Center(
                                    child: Icon(
                                      Icons.folder_rounded,
                                      color: cs.secondary,
                                      size: 64,
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Icon(
                                    Icons.folder_rounded,
                                    color: cs.secondary,
                                    size: 64,
                                  ),
                                )
                        : FileThumbnailLeading(
                            key: ValueKey<String>(
                              'desktop_preview:${container.volId}:$currentDirPath:${entry.name}',
                            ),
                            entry: entry,
                            container: container,
                            currentDirPath: currentDirPath,
                            cacheMode: cacheMode,
                            quality: quality,
                            archiveContext: archiveContext,
                            archiveRootPath: archiveRootPath,
                            fallbackIcon: entry.isDir
                                ? Icons.folder_rounded
                                : iconForFile(entry.name),
                            fallbackIconColor: fallbackColor,
                          );
                    // Images show at full resolution, videos and audio play in
                    // place and text/fonts render their content; the thumbnail
                    // stays as the poster / fallback.
                    final entryPath = currentDirPath.isEmpty
                        ? entry.name
                        : '$currentDirPath/${entry.name}';
                    final contentKey =
                        '${container.volId}:$entryPath:${entry.sizeBytes}:${entry.modifiedSecs}';
                    final Widget previewContent = switch (previewKind) {
                      PreviewPaneKind.none =>
                        hasCoverPreview
                            ? PreviewPanePoster(
                                key: ValueKey<String>(
                                  'desktop_preview_cover:$contentKey',
                                ),
                                container: container,
                                filePath: entryPath,
                                placeholder: thumbnailContent,
                              )
                            : thumbnailContent,
                      PreviewPaneKind.video => PreviewPaneVideo(
                        key: ValueKey<String>(
                          'desktop_preview_video:${container.volId}:$entryPath',
                        ),
                        container: container,
                        filePath: entryPath,
                        poster: PreviewPanePoster(
                          key: ValueKey<String>(
                            'desktop_preview_poster:$contentKey',
                          ),
                          container: container,
                          filePath: entryPath,
                          placeholder: thumbnailContent,
                        ),
                        startingFolder: currentDirPath.isEmpty
                            ? null
                            : currentDirPath,
                        quality: quality,
                        cacheMode: cacheMode,
                        tabId: tabId,
                      ),
                      PreviewPaneKind.image => PreviewPaneImage(
                        container: container,
                        filePath: entryPath,
                        quality: quality,
                        cacheMode: cacheMode,
                      ),
                      PreviewPaneKind.audio => PreviewPaneAudio(
                        key: ValueKey<String>('desktop_preview_audio:$contentKey'),
                        container: container,
                        filePath: entryPath,
                        sizeBytes: entry.sizeBytes,
                        poster: thumbnailContent,
                        startingFolder: currentDirPath.isEmpty
                            ? null
                            : currentDirPath,
                        quality: quality,
                        cacheMode: cacheMode,
                        tabId: tabId,
                      ),
                      PreviewPaneKind.text ||
                      PreviewPaneKind.unknownText => PreviewPaneText(
                        key: ValueKey<String>('desktop_preview_text:$contentKey'),
                        container: container,
                        filePath: entryPath,
                        sizeBytes: entry.sizeBytes,
                        sniff: previewKind == PreviewPaneKind.unknownText,
                        poster: thumbnailContent,
                      ),
                      PreviewPaneKind.font => PreviewPaneFont(
                        key: ValueKey<String>('desktop_preview_font:$contentKey'),
                        container: container,
                        filePath: entryPath,
                        sizeBytes: entry.sizeBytes,
                        poster: thumbnailContent,
                      ),
                    };
                    final thumbnail = DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.35),
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: previewContent,
                        ),
                      ),
                    );

                    // The facts under the name: the side panel lists them below
                    // the thumbnail, the bottom panel in a column of its own.
                    final detailRows = <Widget>[
                      _DetailRow(
                        label: context.l10n.sortFieldType,
                        value: entry.isDir
                            ? context.l10n.nounFolderCapitalized
                            : _fileType(entry.name),
                      ),
                      if (previewingCurrentFolder) ...[
                        _DetailRow(
                          label: context.l10n.contentsLabel,
                          value: context.l10n.folderItemCount(
                            currentItems.length,
                          ),
                        ),
                        if (folderCount > 0)
                          _DetailRow(
                            label: context.l10n.nounFolderCapitalized,
                            value: context.l10n.statsFolderCount(folderCount),
                          ),
                        if (fileCount > 0)
                          _DetailRow(
                            label: context.l10n.nounFileCapitalized,
                            value: context.l10n.statsFileCount(fileCount),
                          ),
                        _DetailRow(
                          label: context.l10n.totalSizeLabel,
                          value: folderSize,
                        ),
                      ] else if (!entry.isDir)
                        _DetailRow(
                          label: context.l10n.sortFieldSize,
                          value: formatBytes(entry.sizeBytes),
                        ),
                      if (entry.modifiedSecs > 0)
                        _DetailRow(
                          label: context.l10n.sortFieldDate,
                          value: formatEntryDate(entry.modifiedSecs, context),
                        ),
                    ];

                    if (isBottom) {
                      // A thumbnail sized to the panel's height rather than to
                      // its width, so a wide panel does not stretch it.
                      // Real content may widen with a taller panel.
                      final maxThumbnailWidth =
                          (constraints.maxWidth * (isRichPreview ? 0.6 : 0.45))
                              .clamp(
                                96.0,
                                isRichPreview
                                    ? math.max(260.0, previewHeight * 16 / 9)
                                    : 260.0,
                              )
                              .toDouble();
                      final thumbnailWidth =
                          (previewHeight * (isRichPreview ? 16 / 9 : 1.25))
                              .clamp(96.0, maxThumbnailWidth)
                              .toDouble();
                      // Wide enough for the details to sit beside the name.
                      final showDetails =
                          constraints.maxWidth - thumbnailWidth - 32 >= 420;
                      return Row(
                        children: [
                          SizedBox(
                            width: thumbnailWidth,
                            height: previewHeight,
                            child: thumbnail,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  previewingCurrentFolder
                                      ? '${context.l10n.folderItemCount(currentItems.length)} · $folderSize'
                                      : entry.isDir
                                      ? context.l10n.nounFolderCapitalized
                                      : '${_fileType(entry.name)}${entry.sizeBytes > 0 ? ' · ${formatBytes(entry.sizeBytes)}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (showDetails) ...[
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 3,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: detailRows,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    }

                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: previewHeight, child: thumbnail),
                          const SizedBox(height: 16),
                          Text(
                            entry.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          ...detailRows,
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  static String _fileType(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return 'File';
    return name.substring(dot + 1).toUpperCase();
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview();

  @override
  Widget build(BuildContext context) => Center(
    child: Icon(
      Icons.preview_outlined,
      size: 40,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _MultipleSelectionSummary extends StatelessWidget {
  final Set<RawEntry> entries;

  const _MultipleSelectionSummary({required this.entries});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final folders = entries.where((e) => e.isDir).length;
    final files = entries.length - folders;
    // Folders have no size of their own here, so the total is the files'.
    final bytes = entries
        .where((e) => !e.isDir)
        .fold<int>(0, (sum, e) => sum + e.sizeBytes);
    final breakdown = [
      if (folders > 0) l10n.statsFolderCount(folders),
      if (files > 0) l10n.statsFileCount(files),
      if (bytes > 0) formatBytes(bytes),
    ].join(' · ');
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 40,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.selectionBarSelectedCount(entries.length),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            breakdown,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
