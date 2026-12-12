import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/background_playback_host.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_screen.dart';
import 'package:vaultexplorer/features/library/controllers/music_hub.dart';
import 'package:vaultexplorer/features/library/index/library_index.dart';
import 'package:vaultexplorer/features/library/models/library_track.dart';
import 'package:vaultexplorer/features/library/widgets/library_cover.dart';
import 'package:vaultexplorer/features/library/widgets/music_covers.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';

// ── Cover keys ──────────────────────────────────────────────────────────────

/// The key a hand-chosen cover for an album is saved under. Album keys come from
/// the tags, so the same album gets the same key in every container.
String albumCoverKey(AlbumGroup album) => 'album|${album.key}';

String artistCoverKey(ArtistGroup artist) => 'artist|${artist.key}';

// ── Labels ──────────────────────────────────────────────────────────────────

String libraryAlbumTitle(BuildContext context, AlbumGroup album) =>
    album.title.isEmpty ? context.l10n.libraryUnknownAlbum : album.title;

String libraryArtistLabel(BuildContext context, String name) =>
    name.isEmpty ? context.l10n.libraryUnknownArtist : name;

String libraryGenreLabel(BuildContext context, String name) =>
    name.isEmpty ? context.l10n.libraryUnknownGenre : name;

/// "Artist", "Various artists" or "Unknown artist" (no year).
String libraryArtistLabelFor(BuildContext context, AlbumGroup album) =>
    album.variousArtists
    ? context.l10n.libraryVariousArtists
    : libraryArtistLabel(context, album.artist);

/// "Artist · 2004", "Various artists", or "Unknown artist".
String libraryAlbumSubtitle(BuildContext context, AlbumGroup album) {
  final artist = album.variousArtists
      ? context.l10n.libraryVariousArtists
      : libraryArtistLabel(context, album.artist);
  return album.year == 0 ? artist : '$artist · ${album.year}';
}

/// "03:07" or "" when the length is unknown.
String libraryDurationLabel(int durationMs) =>
    durationMs <= 0 ? '' : formatClockDuration(Duration(milliseconds: durationMs));

/// Formats duration for album cards (e.g. "29s", "3m 45s", "1h 12m").
String formatAlbumDuration(int durationMs) {
  if (durationMs <= 0) return '';
  final d = Duration(milliseconds: durationMs);
  if (d.inHours > 0) {
    final m = d.inMinutes.remainder(60);
    return m > 0 ? '${d.inHours}h ${m}m' : '${d.inHours}h';
  }
  if (d.inMinutes > 0) {
    final s = d.inSeconds.remainder(60);
    return s > 0 ? '${d.inMinutes}m ${s}s' : '${d.inMinutes}m';
  }
  return '${d.inSeconds}s';
}

/// "1 Track • 29s", "12 Tracks • 42m", etc.
String libraryAlbumDetails(AlbumGroup album) {
  final count = album.tracks.length;
  final trackLabel = count == 1 ? '1 Track' : '$count Tracks';
  final duration = formatAlbumDuration(album.durationMs);
  if (duration.isEmpty) return trackLabel;
  return '$trackLabel • $duration';
}

/// "Artist — Album" for a track row; whichever part exists when one is missing.
String libraryTrackSubtitle(BuildContext context, LibraryTrack t) {
  final artist = t.artists.isEmpty ? '' : t.artists.join(', ');
  final album = t.album;
  if (artist.isNotEmpty && album.isNotEmpty) return '$artist — $album';
  if (artist.isNotEmpty) return artist;
  if (album.isNotEmpty) return album;
  return context.l10n.libraryUnknownArtist;
}

// ── Playback ────────────────────────────────────────────────────────────────

/// The `startingFolder` given to the viewer for every library queue.
///
/// The viewer scopes a playlist to the folder of its first file and, for a
/// queue that all sits in that one folder, lets the user widen it to "All",
/// which rescans the folder and would replace a library queue (an album, an
/// artist, search results) with whatever else lives there. Naming a folder that
/// holds none of the queue's files makes the viewer treat the queue as already
/// spanning folders: it starts on "All" with nothing left to scan, so the queue
/// stays exactly as the library built it. The name starts with a dot, so the
/// library never indexes it and no real folder is expected to use it.
/// `library_queue_test.dart` pins this behavior to `PlaylistController`.
const String libraryQueueFolder = '.library-queue';

/// Starts [tracks] in the mini player at [startIndex], or in a random order with
/// [shuffle].
///
/// The viewer plays from one container at a time, so when the list mixes
/// containers (a merged library) it plays the tracks that live in the starting
/// track's container, in list order, and says so. For a shuffle the starting
/// container is that of a randomly chosen track, so containers come up in
/// proportion to how many tracks they hold. A hidden viewer bootstrap reuses
/// the normal player initialization and hands playback to the mini player.
void playLibraryTracks(
  BuildContext context, {
  required MusicHub hub,
  required List<LibraryTrack> tracks,
  int startIndex = 0,
  bool shuffle = false,
  TabId? tabId,
}) {
  if (tracks.isEmpty) return;
  final first = shuffle
      ? tracks[math.Random().nextInt(tracks.length)]
      : tracks[startIndex.clamp(0, tracks.length - 1)];
  final container = hub.containerOf(first.source);
  if (container == null) return;

  final queue = [
    for (final t in tracks)
      if (t.source == first.source) t,
  ];
  final paths = [for (final t in queue) t.path];
  var index = shuffle ? 0 : queue.indexWhere((t) => identical(t, first));
  if (index < 0) index = 0;
  if (shuffle) paths.shuffle();

  if (queue.length < tracks.length) {
    showAppSnackBar(
      context,
      message: context.l10n.musicPlayPartialNote(queue.length, container.displayName),
    );
  }

  if (BackgroundPlaybackHost.instance.playLibrarySelection(
    container: container,
    paths: paths,
    index: index,
    originTabId: tabId,
  )) {
    return;
  }

  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => MediaViewerScreen(
        container: container,
        mediaFiles: paths,
        initialIndex: index,
        startingFolder: libraryQueueFolder,
        thumbnailCacheMode: ThumbnailCacheMode.appCache,
        mediaFilter: 'audio',
        keepAudioPlayingOnClose: true,
        startInMiniPlayer: true,
        isLibraryPlayback: true,
        originTabId: tabId,
      ),
      transitionsBuilder: (_, _, _, child) => child,
    ),
  );
}

// ── Tiles ───────────────────────────────────────────────────────────────────

class LibraryAlbumTile extends StatelessWidget {
  static const EdgeInsets _textPadding = EdgeInsets.fromLTRB(8, 4, 8, 6);
  static const double _lineGap = 1;

  final AlbumGroup album;
  final MusicCovers covers;
  final VoidCallback onTap;

  /// Starts the album playing; shown as a small button on the cover.
  final VoidCallback? onPlay;

  const LibraryAlbumTile({
    super.key,
    required this.album,
    required this.covers,
    required this.onTap,
    this.onPlay,
  });

  /// Height required for the 3-line text block below the 1:1 cover,
  /// accounting for the current [MediaQuery.textScalerOf] and theme typography.
  static double textAreaHeight(BuildContext context) {
    final text = context.typography;
    final defaultStyle = DefaultTextStyle.of(context);
    final base = defaultStyle.style;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    double lineHeight(TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ag', style: base.merge(style)),
        textDirection: direction,
        textScaler: scaler,
        textHeightBehavior: defaultStyle.textHeightBehavior,
        maxLines: 1,
      )..layout();
      final h = painter.height;
      painter.dispose();
      return h;
    }

    return (_textPadding.vertical +
            lineHeight(text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)) +
            _lineGap +
            lineHeight(text.bodySmall) +
            _lineGap +
            lineHeight(text.labelSmall))
        .ceilToDouble() +
        2;
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    return Material(
      color: cs.surfaceContainer,
      elevation: 1,
      shadowColor: cs.shadow.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textContent = Padding(
              padding: _textPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    libraryAlbumTitle(context, album),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: _lineGap),
                  Text(
                    libraryArtistLabelFor(context, album),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  if (album.tracks.isNotEmpty) ...[
                    const SizedBox(height: _lineGap),
                    Text(
                      libraryAlbumDetails(album),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ],
              ),
            );


            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    LibraryCover(
                      covers: covers,
                      track: album.coverTrack,
                      groupKey: albumCoverKey(album),
                      borderRadius: 0,
                      placeholderIcon: Icons.music_note_outlined,
                      placeholderColor: Colors.transparent,
                    ),
                    if (album.year != 0)
                      Positioned(
                        top: 8,
                        right: 10,
                        child: Text(
                          '${album.year}',
                          style: text.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.7),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (onPlay != null)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: context.l10n.libraryPlayAll,
                          icon: Icon(
                            Icons.play_arrow_outlined,
                            color: cs.onSurface.withValues(alpha: 0.85),
                            size: 26,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.7),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          onPressed: onPlay,
                        ),
                      ),
                  ],
                ),
                if (constraints.hasBoundedHeight)
                  Expanded(child: textContent)
                else
                  textContent,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Builds a track's row, rebuilding when the track starts or stops being the
/// one playing in the background session.
Widget _whenPlaying(
  LibraryTrack track,
  Widget Function(bool isPlaying) build,
) {
  return ValueListenableBuilder<BackgroundPlaybackSession?>(
    valueListenable: BackgroundPlaybackHost.instance.activeSession,
    builder: (context, session, _) {
      if (session == null) return build(false);
      return ListenableBuilder(
        listenable: session.playlist,
        builder: (context, _) => build(
          session.container.uri == track.source &&
              session.playlist.currentFile == track.path,
        ),
      );
    },
  );
}

class LibraryTrackTile extends StatelessWidget {
  final LibraryTrack track;
  final MusicCovers covers;
  final VoidCallback onTap;

  /// The track whose file the picture is read from. Defaults to [track]; pass
  /// the album's cover track so all of an album's rows share one cached read.
  final LibraryTrack? coverTrack;

  /// An album or artist key to look for a hand-chosen cover under first.
  final String? coverGroupKey;

  /// When set, replaces the cover (album views show the track number).
  final String? leadingLabel;

  /// Overrides the default "Artist — Album" line; an empty string hides it.
  final String? subtitle;

  /// Which container the track is in; shown after the subtitle when the library
  /// merges more than one.
  final String? sourceLabel;

  const LibraryTrackTile({
    super.key,
    required this.track,
    required this.covers,
    required this.onTap,
    this.coverTrack,
    this.coverGroupKey,
    this.leadingLabel,
    this.subtitle,
    this.sourceLabel,
  });

  @override
  Widget build(BuildContext context) => _whenPlaying(
    track,
    (isPlaying) => _buildTile(context, isPlaying: isPlaying),
  );

  Widget _buildTile(BuildContext context, {required bool isPlaying}) {
    final cs = context.colors;
    final theme = Theme.of(context);
    final duration = libraryDurationLabel(track.durationMs);
    final base = subtitle ?? libraryTrackSubtitle(context, track);
    final line = sourceLabel == null || sourceLabel!.isEmpty
        ? base
        : (base.isEmpty ? sourceLabel! : '$base · $sourceLabel');
    final titleStyle =
        (theme.listTileTheme.titleTextStyle ??
                context.typography.bodyLarge ??
                theme.textTheme.bodyLarge ??
                const TextStyle())
            .copyWith(color: isPlaying ? cs.primary : cs.onSurface);
    final subtitleStyle =
        (theme.listTileTheme.subtitleTextStyle ??
                context.typography.bodyMedium ??
                theme.textTheme.bodyMedium ??
                const TextStyle())
            .copyWith(
              color: isPlaying
                  ? cs.primary.withValues(alpha: 0.86)
                  : cs.onSurfaceVariant,
            );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        color: isPlaying
            ? cs.primary.withValues(alpha: 0.17)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          selected: isPlaying,
          selectedTileColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          leading: leadingLabel != null
              ? SizedBox(
                  width: 44,
                  child: Center(
                    child: isPlaying
                        ? Icon(
                            Icons.graphic_eq_rounded,
                            size: 22,
                            color: cs.primary,
                          )
                        : Text(
                            leadingLabel!,
                            style: context.typography.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                  ),
                )
              : Stack(
                  children: [
                    LibraryCover(
                      covers: covers,
                      track: coverTrack ?? track,
                      groupKey: coverGroupKey,
                      size: 44,
                    ),
                    if (isPlaying)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.graphic_eq_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
          title: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOutCubic,
            style: titleStyle,
            child: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          subtitle: line.isEmpty
              ? null
              : AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOutCubic,
                  style: subtitleStyle,
                  child: Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          trailing: duration.isEmpty
              ? null
              : Text(
                  duration,
                  style: context.typography.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Desktop track table ─────────────────────────────────────────────────────

/// The row height of [LibraryTrackRow].
const double libraryTrackRowHeight = 40;

// One layout for [LibraryTrackHeader] and [LibraryTrackRow], so each heading
// sits over its column.
const double _tableCover = 28;
const double _tableGap = 12;
const double _tableTimeWidth = 56;
const int _tableTitleFlex = 5;
const int _tableTextFlex = 3;
const EdgeInsets _tablePadding = EdgeInsets.symmetric(horizontal: AppSpacing.md);

/// A track as one compact row of a table (title with a small cover, artist,
/// album, length) for a desktop, where the phone's two-line row is mostly
/// empty space. Tapping plays it.
class LibraryTrackRow extends StatelessWidget {
  final LibraryTrack track;
  final MusicCovers covers;
  final VoidCallback onTap;

  /// As on [LibraryTrackTile].
  final LibraryTrack? coverTrack;
  final String? coverGroupKey;

  /// Which container the track is in; shown after the album when the library
  /// merges more than one.
  final String? sourceLabel;

  /// Whether there is room for the album column.
  final bool showAlbum;

  const LibraryTrackRow({
    super.key,
    required this.track,
    required this.covers,
    required this.onTap,
    this.coverTrack,
    this.coverGroupKey,
    this.sourceLabel,
    this.showAlbum = true,
  });

  @override
  Widget build(BuildContext context) =>
      _whenPlaying(track, (isPlaying) => _buildRow(context, isPlaying));

  Widget _buildRow(BuildContext context, bool isPlaying) {
    final cs = context.colors;
    final body = context.typography.bodyMedium ?? const TextStyle();
    final muted = body.copyWith(
      color: isPlaying
          ? cs.primary.withValues(alpha: 0.86)
          : cs.onSurfaceVariant,
    );
    final artist = track.artists.isEmpty
        ? context.l10n.libraryUnknownArtist
        : track.artists.join(', ');
    final album = [
      track.album,
      ?sourceLabel,
    ].where((part) => part.isNotEmpty).join(' · ');
    Text cell(String text, TextStyle style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    final radius = BorderRadius.circular(8);

    return Material(
      color: isPlaying ? cs.primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: _tablePadding,
          child: Row(
            children: [
              Expanded(
                flex: _tableTitleFlex,
                child: Row(
                  children: [
                    SizedBox(
                      width: _tableCover,
                      height: _tableCover,
                      child: Stack(
                        children: [
                          LibraryCover(
                            covers: covers,
                            track: coverTrack ?? track,
                            groupKey: coverGroupKey,
                            size: _tableCover,
                          ),
                          if (isPlaying)
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _tableGap),
                    Expanded(
                      child: cell(
                        track.title,
                        body.copyWith(
                          color: isPlaying ? cs.primary : cs.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: _tableGap),
              Expanded(flex: _tableTextFlex, child: cell(artist, muted)),
              if (showAlbum) ...[
                const SizedBox(width: _tableGap),
                Expanded(flex: _tableTextFlex, child: cell(album, muted)),
              ],
              const SizedBox(width: _tableGap),
              SizedBox(
                width: _tableTimeWidth,
                child: Text(
                  libraryDurationLabel(track.durationMs),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  style: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The headings above [LibraryTrackRow]s. Clicking one sorts by it; clicking
/// the one already in use reverses the order.
class LibraryTrackHeader extends StatelessWidget {
  /// The [TrackSort] in use, by index, and whether it runs high to low.
  final int sortIndex;
  final bool descending;
  final bool showAlbum;

  /// Called with the [TrackSort] index of the clicked heading.
  final ValueChanged<int> onSort;

  const LibraryTrackHeader({
    super.key,
    required this.sortIndex,
    required this.descending,
    required this.onSort,
    this.showAlbum = true,
  });

  Widget _heading(
    BuildContext context,
    String label,
    TrackSort by, {
    bool end = false,
  }) {
    final cs = context.colors;
    final selected = sortIndex == by.index;
    return InkWell(
      onTap: () => onSort(by.index),
      child: Align(
        alignment: end ? Alignment.centerRight : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.typography.labelMedium?.copyWith(
                  color: selected ? cs.onSurface : cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              Icon(
                descending
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 14,
                color: cs.onSurface,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: context.colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: _tablePadding,
            child: Row(
              children: [
                Expanded(
                  flex: _tableTitleFlex,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: _tableCover + _tableGap,
                    ),
                    child: _heading(
                      context,
                      l10n.librarySortTitle,
                      TrackSort.title,
                    ),
                  ),
                ),
                const SizedBox(width: _tableGap),
                Expanded(
                  flex: _tableTextFlex,
                  child: _heading(
                    context,
                    l10n.librarySortArtist,
                    TrackSort.artist,
                  ),
                ),
                if (showAlbum) ...[
                  const SizedBox(width: _tableGap),
                  Expanded(
                    flex: _tableTextFlex,
                    child: _heading(context, l10n.albumLabel, TrackSort.album),
                  ),
                ],
                const SizedBox(width: _tableGap),
                SizedBox(
                  width: _tableTimeWidth,
                  child: _heading(
                    context,
                    l10n.librarySortLength,
                    TrackSort.duration,
                    end: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
