import 'dart:async' show unawaited;
import 'dart:ui' show FontFeature;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/background_playback_host.dart';
import 'package:vaultexplorer/features/browser/viewer/native_video_controller.dart';
import 'package:vaultexplorer/features/library/controllers/music_hub.dart';
import 'package:vaultexplorer/features/library/widgets/library_cover.dart';
import 'package:vaultexplorer/features/library/widgets/music_covers.dart';
import 'package:vaultexplorer/features/library/widgets/now_playing_info.dart';
import 'package:vaultexplorer/features/library/widgets/now_playing_panel.dart';

/// The docked player of a wide desktop window: the track on the left,
/// transport and seeking in the middle, volume on the right. Nothing here
/// needs a drag or a swipe. The full player opens from the track or the
/// expand button.
class DesktopPlayerBar extends StatefulWidget {
  const DesktopPlayerBar({
    super.key,
    required this.host,
    required this.session,
    required this.controller,
    required this.path,
    required this.hub,
    required this.covers,
  });

  /// Narrower than this keeps the compact mini player.
  static const double minWidth = 640;

  final BackgroundPlaybackHost host;
  final BackgroundPlaybackSession session;
  final NativeVideoController? controller;
  final String path;
  final MusicHub hub;
  final MusicCovers covers;

  @override
  State<DesktopPlayerBar> createState() => _DesktopPlayerBarState();
}

class _DesktopPlayerBarState extends State<DesktopPlayerBar> {
  final GlobalKey _barKey = GlobalKey();
  int _beforeMute = 100;

  void _openPlayer() {
    final box = _barKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    NowPlayingPanel.open(
      context,
      hub: widget.hub,
      covers: widget.covers,
      miniRect: box.localToGlobal(Offset.zero) & box.size,
      expand: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final theme = Theme.of(context);
    final info = NowPlayingInfo.resolve(widget.hub, widget.session, widget.path);

    final bar = Padding(
      padding: kMiniPlayerMargin,
      child: Material(
        key: _barKey,
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(kMiniPlayerRadius),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(
            iconButtonTheme: IconButtonThemeData(
              style: IconButton.styleFrom(
                minimumSize: const Size(34, 34),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            sliderTheme: theme.sliderTheme.copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
            ),
          ),
          child: SizedBox(
            height: 76,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(flex: 3, child: _track(info)),
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _transport(),
                        SizedBox(
                          height: 24,
                          child: _SeekRow(controller: widget.controller),
                        ),
                      ],
                    ),
                  ),
                  Expanded(flex: 3, child: _volumeAndWindow()),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // The full player takes the bar's place while it is open.
    return ValueListenableBuilder<bool>(
      valueListenable: NowPlayingPanel.isOpen,
      child: bar,
      builder: (context, open, child) => IgnorePointer(
        ignoring: open,
        child: Opacity(opacity: open ? 0 : 1, child: child),
      ),
    );
  }

  Widget _track(NowPlayingInfo info) {
    final text = context.typography;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: _openPlayer,
      child: Row(
        children: [
          LibraryCover(
            key: ValueKey<String>(widget.path),
            covers: widget.covers,
            track: info.coverTrack,
            groupKey: info.coverKey,
            size: 52,
            borderRadius: 6,
            fallbackContainer: widget.session.container,
            fallbackPath: widget.path,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                if (info.artist.isNotEmpty)
                  Text(
                    info.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _transport() {
    final host = widget.host;
    final library = widget.session.libraryPlayback;
    final l10n = context.l10n;
    final accent = context.colors.primary;
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.session.playlist,
        host.playing,
        host.repeat,
        host.libraryShuffled,
      ]),
      builder: (context, _) {
        final repeat = host.repeat.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (library)
              IconButton(
                tooltip: l10n.nowPlayingShuffle,
                isSelected: host.libraryShuffled.value,
                color: host.libraryShuffled.value ? accent : null,
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                onPressed: host.toggleLibraryShuffle,
              ),
            IconButton(
              tooltip: l10n.musicMiniPrevious,
              icon: const Icon(Icons.skip_previous_rounded),
              onPressed: host.canStepPrevious
                  ? () => unawaited(host.stepItem(-1))
                  : null,
            ),
            IconButton.filled(
              tooltip: host.playing.value
                  ? l10n.musicMiniPause
                  : l10n.musicMiniPlay,
              icon: Icon(
                host.playing.value
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 22,
              ),
              onPressed: () => unawaited(host.togglePlayback()),
            ),
            IconButton(
              tooltip: l10n.musicMiniNext,
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: host.canStepNext
                  ? () => unawaited(host.stepItem(1))
                  : null,
            ),
            if (library)
              IconButton(
                tooltip: switch (repeat) {
                  PlaybackRepeat.off => l10n.nowPlayingRepeatOff,
                  PlaybackRepeat.all => l10n.nowPlayingRepeatAll,
                  PlaybackRepeat.one => l10n.nowPlayingRepeatOne,
                },
                color: repeat == PlaybackRepeat.off ? null : accent,
                icon: Icon(
                  repeat == PlaybackRepeat.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
                  size: 18,
                ),
                onPressed: () => host.repeat.value = switch (repeat) {
                  PlaybackRepeat.off => PlaybackRepeat.all,
                  PlaybackRepeat.all => PlaybackRepeat.one,
                  PlaybackRepeat.one => PlaybackRepeat.off,
                },
              ),
          ],
        );
      },
    );
  }

  Widget _volumeAndWindow() {
    final host = widget.host;
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: ValueListenableBuilder<int?>(
            valueListenable: host.barVolume,
            builder: (context, _, _) {
              final volume = host.volumeFor(widget.session);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: volume == 0
                        ? l10n.unmuteTooltip
                        : l10n.muteTooltip,
                    icon: Icon(
                      volume == 0
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      size: 20,
                    ),
                    onPressed: () {
                      if (volume > 0) _beforeMute = volume;
                      host.setBarVolume(volume > 0 ? 0 : _beforeMute);
                    },
                  ),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Slider(
                        value: volume.toDouble(),
                        max: 100,
                        onChanged: (v) => host.setBarVolume(v.round()),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).collapsedIconTapHint,
          icon: const Icon(Icons.open_in_full_rounded, size: 18),
          onPressed: _openPlayer,
        ),
        IconButton(
          tooltip: l10n.musicMiniStop,
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () => unawaited(host.closeAndWait()),
        ),
      ],
    );
  }
}

class _SeekRow extends StatefulWidget {
  const _SeekRow({required this.controller});

  final NativeVideoController? controller;

  @override
  State<_SeekRow> createState() => _SeekRowState();
}

class _SeekRowState extends State<_SeekRow> {
  /// Where the thumb is while it is being dragged, in milliseconds.
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller == null || controller.isDisposed) {
      return const Slider(value: 0, onChanged: null);
    }
    final style = context.typography.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ValueListenableBuilder<NativeVideoValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final total = value.duration.inMilliseconds.toDouble();
        final at = (_drag ?? value.position.inMilliseconds.toDouble())
            .clamp(0.0, total > 0 ? total : 0.0)
            .toDouble();
        return Row(
          children: [
            Text(
              formatClockDuration(Duration(milliseconds: at.round())),
              style: style,
            ),
            Expanded(
              child: Slider(
                value: at,
                max: total > 0 ? total : 1,
                onChanged: total > 0
                    ? (v) => setState(() => _drag = v)
                    : null,
                onChangeEnd: (v) {
                  unawaited(
                    controller.seekTo(Duration(milliseconds: v.round())),
                  );
                  setState(() => _drag = null);
                },
              ),
            ),
            Text(formatClockDuration(value.duration), style: style),
          ],
        );
      },
    );
  }
}
