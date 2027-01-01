import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/data/models/media_viewer_action.dart';
import 'package:vaultexplorer/data/models/media_viewer_toolbar_config.dart';
import 'package:vaultexplorer/data/models/playlist_scroll_mode.dart';
import 'package:vaultexplorer/data/models/playlist_transition_effect.dart';
import 'package:vaultexplorer/features/browser/viewer/playlist_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/media_viewer_action_button.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/media_viewer_action_glyph.dart';
import 'package:vaultexplorer/core/widgets/menus/back_dismissible_menu_anchor.dart';

enum _MoreMenuSelection { toggleSpherical, customizeControls }

class MediaViewerTopBar extends StatelessWidget {
  final PlaylistController playlistController;
  final String currentFileName;
  final int totalCount;
  final MediaViewerToolbarConfig toolbarConfig;
  final PlaylistTransitionEffect currentTransitionEffect;
  final ValueChanged<PlaylistTransitionEffect> onTransitionEffectChanged;
  final PlaylistScrollMode currentScrollMode;
  final ValueChanged<PlaylistScrollMode> onScrollModeChanged;
  final ValueChanged<MediaViewerAction> onExecuteAction;
  final VoidCallback onCustomizeControls;
  final bool isBookmark;
  final bool isMuted;
  final VoidCallback onPlaylistChanged;
  final VoidCallback? onMenuOpened;
  final VoidCallback? onMenuClosed;
  final bool isImage;
  final bool isAudio;
  final bool isSphericalMode;
  final VoidCallback? onToggleSphericalMode;

  /// Desktop only: puts the window into fullscreen and back. Null hides the
  /// button.
  final VoidCallback? onToggleFullscreen;
  final bool isFullscreen;

  /// Desktop only: the bar is drawn inside the window's title bar (between the
  /// window edge and the minimize / maximize / close buttons) instead of as a
  /// gradient strip over the media. It is compact, has no backdrop of its own
  /// and leaves empty stretches to the title bar's drag area.
  final bool inTitleBar;

  const MediaViewerTopBar({
    super.key,
    required this.playlistController,
    required this.currentFileName,
    required this.totalCount,
    required this.toolbarConfig,
    required this.currentTransitionEffect,
    required this.onTransitionEffectChanged,
    this.currentScrollMode = PlaylistScrollMode.horizontal,
    required this.onScrollModeChanged,
    required this.onExecuteAction,
    required this.onCustomizeControls,
    required this.isBookmark,
    required this.isMuted,
    required this.onPlaylistChanged,
    this.onMenuOpened,
    this.onMenuClosed,
    required this.isImage,
    required this.isAudio,
    this.isSphericalMode = false,
    this.onToggleSphericalMode,
    this.onToggleFullscreen,
    this.isFullscreen = false,
    this.inTitleBar = false,
  });

  double get _buttonSize => inTitleBar ? 30.0 : 40.0;
  double get _iconSize =>
      inTitleBar ? AppIconSize.small : AppIconSize.standard;
  double get _gap => inTitleBar ? 4.0 : 6.0;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final topInset = MediaQuery.paddingOf(context).top;

    final pinnedTopActions = toolbarConfig.topBarActions.where((action) {
      return action.isApplicable(
        isImage: isImage,
        isAudio: isAudio,
        isPlaylistMode: playlistController.isPlaylistMode,
      );
    }).toList();

    final moreActions = toolbarConfig.moreMenuActions.where((action) {
      return action.isApplicable(
        isImage: isImage,
        isAudio: isAudio,
        isPlaylistMode: playlistController.isPlaylistMode,
      );
    }).toList();

    final actions = _buildActions(context, cs, pinnedTopActions, moreActions);

    if (inTitleBar) {
      return Row(
        children: [
          const SizedBox(width: AppSpacing.sm),
          _buildBackButton(context),
          const SizedBox(width: AppSpacing.sm),
          // Not hit-testable, so a press on the name drags the window like
          // the rest of the title bar.
          Expanded(
            child: IgnorePointer(child: _buildTitle(context, textTheme)),
          ),
          const SizedBox(width: AppSpacing.sm),
          ...actions,
          const SizedBox(width: AppSpacing.sm),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.only(
        top: topInset + AppSpacing.sm,
        bottom: AppSpacing.lg,
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.85),
            Colors.black.withValues(alpha: 0.45),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          _buildBackButton(context),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _buildTitle(context, textTheme)),
          const SizedBox(width: AppSpacing.sm),
          ...actions,
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) => MediaViewerActionButton(
    action: MediaViewerAction.playPause,
    customIcon: Icons.arrow_back_rounded,
    customTooltip: context.l10n.backLabel,
    size: _buttonSize,
    iconSize: _iconSize,
    flat: inTitleBar,
    // maybePop, not pop: the viewer tells a deliberate close (which
    // may keep audio playing in the background) from a forced one by it.
    onTap: () => Navigator.maybePop(context),
  );

  String? _positionLabel(BuildContext context) {
    if (!playlistController.isPlaylistMode &&
        !playlistController.isScanningSubfolders) {
      return null;
    }
    if (!playlistController.isPlaylistMode) {
      return context.l10n.mediaViewerScanningLabel;
    }
    return playlistController.isScanningSubfolders
        ? context.l10n.mediaViewerPlaylistPositionScanningLabel(
            playlistController.currentIndex + 1,
            totalCount,
          )
        : context.l10n.mediaViewerPlaylistPositionLabel(
            playlistController.currentIndex + 1,
            totalCount,
          );
  }

  Widget _buildTitle(BuildContext context, TextTheme textTheme) {
    final name = currentFileName.split('/').last;
    final position = _positionLabel(context);

    if (inTitleBar) {
      // One line: the name, then the playlist position next to it.
      return Row(
        children: [
          Flexible(
            child: Text(
              name,
              style: textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (position != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              position,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.65),
              ),
              maxLines: 1,
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (position != null) ...[
          const SizedBox(height: 2),
          Text(
            position,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    ColorScheme cs,
    List<MediaViewerAction> pinnedTopActions,
    List<MediaViewerAction> moreActions,
  ) {
    return [
      ...pinnedTopActions.map((action) {
        if (action == MediaViewerAction.playlistMenu) {
          return Padding(
            padding: EdgeInsets.only(left: _gap),
            child: _buildPlaylistMenu(context, cs),
          );
        }
        if (action == MediaViewerAction.screenOrientation) {
          return Padding(
            padding: EdgeInsets.only(left: _gap),
            child: MediaViewerActionButton(
              action: action,
              size: _buttonSize,
              iconSize: _iconSize,
              flat: inTitleBar,
              onTap: () => onExecuteAction(action),
            ),
          );
        }

        final isMute = action == MediaViewerAction.mute;
        return Padding(
          padding: EdgeInsets.only(left: _gap),
          child: MediaViewerActionButton(
            action: action,
            size: _buttonSize,
            iconSize: _iconSize,
            flat: inTitleBar,
            isHighlighted:
                (action == MediaViewerAction.bookmark && isBookmark) ||
                (isMute && isMuted),
            highlightColor: isMute ? cs.error : context.semanticColors.bookmark,
            customIcon: isMute
                ? (isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded)
                : null,
            onTap: () => onExecuteAction(action),
          ),
        );
      }),
      if (onToggleFullscreen != null)
        Padding(
          padding: EdgeInsets.only(left: _gap),
          child: MediaViewerActionButton(
            action: MediaViewerAction.playPause,
            size: _buttonSize,
            iconSize: _iconSize,
            flat: inTitleBar,
            customIcon: isFullscreen
                ? Icons.fullscreen_exit_rounded
                : Icons.fullscreen_rounded,
            customTooltip: isFullscreen
                ? 'Esc'
                : '${context.l10n.enterFullscreenMenu} (F)',
            onTap: onToggleFullscreen!,
          ),
        ),
      // More MenuAnchor
      Padding(
        padding: EdgeInsets.only(left: _gap),
        child: _buildMoreMenu(context, cs, moreActions),
      ),
    ];
  }

  Widget _buildMoreMenu(
    BuildContext context,
    ColorScheme cs,
    List<MediaViewerAction> actions,
  ) {
    return PopupMenuButton<Object>(
      tooltip: 'More',
      onOpened: () {
        HapticFeedback.lightImpact();
        onMenuOpened?.call();
      },
      onCanceled: onMenuClosed,
      onSelected: (selection) {
        onMenuClosed?.call();
        HapticFeedback.lightImpact();
        if (selection is MediaViewerAction) {
          onExecuteAction(selection);
        } else if (selection == _MoreMenuSelection.toggleSpherical) {
          onToggleSphericalMode?.call();
        } else {
          onCustomizeControls();
        }
      },
      itemBuilder: (context) => [
        ...actions.map((action) {
          final isDelete = action == MediaViewerAction.delete;
          final isBookmarkAction = action == MediaViewerAction.bookmark;
          final isMuteAction = action == MediaViewerAction.mute;

          IconData icon = action.icon;
          Color? iconColor = isDelete ? cs.error : cs.onSurfaceVariant;

          if (isBookmarkAction && isBookmark) {
            iconColor = context.semanticColors.bookmark;
          } else if (isMuteAction) {
            icon = isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded;
            if (isMuted) iconColor = cs.error;
          }

          return PopupMenuItem<Object>(
            value: action,
            child: Row(
              children: [
                MediaViewerActionGlyph(
                  action: action,
                  icon: icon,
                  size: AppIconSize.small,
                  color: iconColor,
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  action.getLocalizedLabel(context.l10n),
                  style: isDelete || (isMuteAction && isMuted)
                      ? TextStyle(color: cs.error)
                      : null,
                ),
              ],
            ),
          );
        }),
        if (!isImage && !isAudio && onToggleSphericalMode != null) ...[
          const PopupMenuDivider(),
          PopupMenuItem<Object>(
            value: _MoreMenuSelection.toggleSpherical,
            child: Row(
              children: [
                Icon(
                  Icons.explore_outlined,
                  size: AppIconSize.small,
                  color: isSphericalMode ? cs.primary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    '360° view',
                    style: isSphericalMode
                        ? TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.bold,
                          )
                        : null,
                  ),
                ),
                if (isSphericalMode) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Icons.check_rounded,
                    size: AppIconSize.small,
                    color: cs.primary,
                  ),
                ],
              ],
            ),
          ),
        ],
        const PopupMenuDivider(),
        PopupMenuItem<Object>(
          value: _MoreMenuSelection.customizeControls,
          child: Row(
            children: [
              Icon(
                Icons.dashboard_customize_rounded,
                size: AppIconSize.small,
                color: cs.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                context.l10n.mediaViewerCustomizeControls,
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
      child: SizedBox(
        width: _buttonSize,
        height: _buttonSize,
        child: Material(
          color: inTitleBar
              ? Colors.transparent
              : Colors.white.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: MediaViewerActionGlyph(
              action: MediaViewerAction.advancedSettings,
              icon: Icons.more_vert_rounded,
              size: _iconSize,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylistMenu(BuildContext context, ColorScheme cs) {
    final isPlaylist = playlistController.isPlaylistMode;
    final folderScope = playlistController.selectedFolder;
    final isThisFolderSelected =
        isPlaylist && folderScope == 'Current Folder Only';
    final isAllSelected = isPlaylist && folderScope == 'All';

    return BackDismissibleMenuAnchor(
      onOpen: onMenuOpened,
      onClose: onMenuClosed,
      builder: (ctx, controller, child) => MediaViewerActionButton(
        action: MediaViewerAction.playlistMenu,
        size: _buttonSize,
        iconSize: _iconSize,
        flat: inTitleBar,
        customIcon: isPlaylist
            ? Icons.playlist_play_rounded
            : Icons.playlist_add_rounded,
        isHighlighted: isPlaylist,
        highlightColor: cs.primary,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        MenuItemButton(
          style: MenuItemButton.styleFrom(
            foregroundColor: isThisFolderSelected ? cs.primary : null,
          ),
          onPressed: () async {
            final targetFile = playlistController.currentFile;
            if (isThisFolderSelected) {
              playlistController.disablePlaylist();
            } else {
              await playlistController.enablePlaylist('Current Folder Only');
            }
            final newIndex = playlistController.playlist.indexOf(targetFile);
            if (newIndex != -1) playlistController.updateIndex(newIndex);
            onPlaylistChanged();
          },
          leadingIcon: isThisFolderSelected
              ? Icon(Icons.check_rounded,
                  size: AppIconSize.small, color: cs.primary)
              : const SizedBox(width: AppIconSize.small),
          child: Text(context.l10n.thisFolderMenu),
        ),
        MenuItemButton(
          style: MenuItemButton.styleFrom(
            foregroundColor: isAllSelected ? cs.primary : null,
          ),
          onPressed: () async {
            final targetFile = playlistController.currentFile;
            if (isAllSelected) {
              playlistController.disablePlaylist();
            } else {
              await playlistController.enablePlaylist('All');
            }
            final newIndex = playlistController.playlist.indexOf(targetFile);
            if (newIndex != -1) playlistController.updateIndex(newIndex);
            onPlaylistChanged();
          },
          leadingIcon: isAllSelected
              ? Icon(Icons.check_rounded,
                  size: AppIconSize.small, color: cs.primary)
              : const SizedBox(width: AppIconSize.small),
          child: Text(context.l10n.allInclSubfoldersMenu),
        ),
        if (playlistController.isPlaylistMode) ...[
          const PopupMenuDivider(),
          MenuItemButton(
            style: MenuItemButton.styleFrom(
              foregroundColor:
                  playlistController.isShuffled ? cs.primary : null,
            ),
            onPressed: () {
              final targetFile = playlistController.currentFile;
              playlistController.toggleShuffle();
              final newIndex = playlistController.playlist.indexOf(targetFile);
              if (newIndex != -1) playlistController.updateIndex(newIndex);
              onPlaylistChanged();
            },
            leadingIcon: Icon(
              Icons.shuffle_rounded,
              size: AppIconSize.small,
              color: playlistController.isShuffled
                  ? cs.primary
                  : cs.onSurfaceVariant,
            ),
            child: Text(
              playlistController.isShuffled
                  ? context.l10n.disableShuffleMenu
                  : context.l10n.shufflePlaylistMenu,
            ),
          ),
          SubmenuButton(
            leadingIcon: Icon(
              currentScrollMode.icon,
              size: AppIconSize.small,
              color: cs.onSurfaceVariant,
            ),
            menuChildren: PlaylistScrollMode.values.map((mode) {
              final isSelected = mode == currentScrollMode;
              return MenuItemButton(
                onPressed: () => onScrollModeChanged(mode),
                leadingIcon: isSelected
                    ? Icon(Icons.check_rounded,
                        size: AppIconSize.small, color: cs.primary)
                    : SizedBox(
                        width: AppIconSize.small,
                        child: Icon(mode.icon,
                            size: 16,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.7)),
                      ),
                child: Text(mode.getLocalizedLabel(context.l10n)),
              );
            }).toList(),
            child: Text(context.l10n.playlistScrollModeMenu),
          ),
          SubmenuButton(
            leadingIcon: Icon(
              currentTransitionEffect.icon,
              size: AppIconSize.small,
              color: cs.onSurfaceVariant,
            ),
            menuChildren: PlaylistTransitionEffect.values.map((effect) {
              final isSelected = effect == currentTransitionEffect;
              return MenuItemButton(
                onPressed: () => onTransitionEffectChanged(effect),
                leadingIcon: isSelected
                    ? Icon(Icons.check_rounded,
                        size: AppIconSize.small, color: cs.primary)
                    : SizedBox(
                        width: AppIconSize.small,
                        child: Icon(effect.icon,
                            size: 16,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.7)),
                      ),
                child: Text(effect.getLocalizedLabel(context.l10n)),
              );
            }).toList(),
            child: Text(context.l10n.playlistTransitionMenu),
          ),
        ],
      ],
    );
  }
}
