import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/media_viewer_toolbar_config.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/models/video_playback_mode.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/browser/mixins/sort_mixin.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/preview_playback_registry.dart';
import 'package:vaultexplorer/features/browser/viewer/media_playback_paths.dart';
import 'package:vaultexplorer/features/browser/viewer/media_session_bridge.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_constants.dart';
import 'package:vaultexplorer/features/browser/viewer/native_video_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/pip/picture_in_picture_bridge.dart';
import 'package:vaultexplorer/features/browser/viewer/pip/picture_in_picture_coordinator.dart';
import 'package:vaultexplorer/features/browser/viewer/playlist_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/video_playback_manager.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';

const String _kTag = 'BackgroundPlayback';

/// What the media viewer hands over when it is closed while its player must
/// carry on: the live player ([playbackManager]), the playlist it was walking
/// ([playlist]) and the viewer's playback state. Either audio with "keep audio
/// playing after closing" on, video floating in the picture-in-picture window
/// ([pipWindow]), or video floating in the app's own small window
/// ([floatingPlayer]).
class BackgroundPlaybackSession {
  BackgroundPlaybackSession({
    required this.providers,
    required this.container,
    required this.playlist,
    required this.playbackManager,
    required this.playbackMode,
    required this.playbackSpeed,
    required this.isMuted,
    required this.thumbnailQuality,
    required this.thumbnailCacheMode,
    required this.startingFolder,
    required this.mediaFilter,
    required this.sortBy,
    required this.sortAscending,
    required this.pinnedPaths,
    this.libraryPlayback = false,
    this.pipWindow = false,
    this.floatingPlayer = false,
    this.originTabId,
  });

  /// The app's provider container. The viewer's own `ref` is gone once it is
  /// closed, so settings and services are read through this.
  final ProviderContainer providers;
  final MountedContainer container;
  final PlaylistController playlist;
  final VideoPlaybackManager playbackManager;
  final VideoPlaybackMode playbackMode;
  final double playbackSpeed;
  final bool isMuted;

  /// True when the video is showing in the picture-in-picture window: the
  /// session then also steps through video items, and ends with the window.
  final bool pipWindow;

  /// True when the video is showing in the in-app floating player (the viewer
  /// was closed while it played). Like [pipWindow] the session steps through
  /// video items; unlike it the window is the app's own, so this session also
  /// arms the system picture-in-picture window for when the app is left.
  final bool floatingPlayer;

  // The viewer's own arguments, so it can be reopened on this playlist.
  final ThumbnailQuality thumbnailQuality;
  final ThumbnailCacheMode thumbnailCacheMode;
  final String? startingFolder;
  final String? mediaFilter;
  final SortBy sortBy;
  final bool sortAscending;
  final Set<String>? pinnedPaths;

  /// True when this session was started from the music library. The library
  /// can then switch tracks in place without replacing its mini player.
  final bool libraryPlayback;

  /// The workspace tab this playback was started from, or null when it did not
  /// come from one. That tab shows the "playing" indicator while the sound runs
  /// (see [BackgroundPlaybackHost.audibleTabId]). Not final: choosing a track
  /// of the library in another tab switches the running session over to it
  /// (see [BackgroundPlaybackHost.playLibrarySelection]).
  TabId? originTabId;
}

/// A video taking off for the floating player: the viewer announces it as a
/// close that hands the video over begins, so the window can fly out of where
/// the video is on screen while the viewer is still closing (the session itself
/// is only adopted once the viewer is gone).
class FloatingPlayerEntry {
  /// The player whose video is flying; the same one the session will hold.
  final VideoPlaybackManager playbackManager;

  /// Where the video was on screen when the close began, in logical pixels of
  /// the app's view.
  final Rect from;

  const FloatingPlayerEntry({required this.playbackManager, required this.from});
}

/// The floating player being opened back up into the viewer. The window stays
/// on screen, unchanged, until the viewer has drawn the same video at the same
/// rectangle (see `_runExpandFlight` in the viewer), so there is never a frame
/// with the video missing.
class FloatingPlayerExit {
  /// The player the viewer has just taken over; the same one the window shows.
  final VideoPlaybackManager playbackManager;

  /// Where the window's video was on screen when the viewer took the player,
  /// in logical pixels of the app's view.
  final Rect from;

  const FloatingPlayerExit({required this.playbackManager, required this.from});
}

/// How the in-app music controls repeat: nothing, the whole queue, or the
/// current track. Applies to sessions started from the music library only.
enum PlaybackRepeat { off, all, one }

/// Keeps media playing after the media viewer has been closed.
///
/// The viewer normally owns the player and releases it when it goes away.
/// Three cases call [adopt] instead of disposing its [VideoPlaybackManager]:
///  * audio, when "keep audio playing after closing" is on: the same native
///    player and media notification carry on with no screen of their own --
///    the notification's Previous / Next / Stop are the controls;
///  * video in a separate picture-in-picture window (the fallback of the
///    viewer's button, for when the app itself cannot enter PiP): the window
///    shows the video while the app is free to be used;
///  * video in the in-app floating player (closing the viewer while a video
///    plays, with "floating video player" on): a small draggable window over
///    the app, which becomes the system picture-in-picture window when the
///    app is left (see [PictureInPictureCoordinator]).
/// Opening that same item again hands the player back to the viewer
/// ([takeMatching]); tapping the picture-in-picture window does so through
/// [expandHandler].
///
/// Playback ends, and the player is released (and the window closed), when:
/// the notification's Stop is used, the item ends with nothing to advance to,
/// playback errors, the picture-in-picture window is dismissed, the vault it
/// plays from locks or is detached, or the app locks.
///
/// The app has a single native player, so anything else that wants it (another
/// viewer item, the video / audio editor, the capture review) must release
/// this session first: see [needsRelease] and [closeAndWait].
///
/// Plain Dart singleton rather than a provider on purpose: it is touched from
/// `State.dispose`, where provider state must not be modified.
class BackgroundPlaybackHost {
  BackgroundPlaybackHost._() {
    // The tab's indicator follows play / pause as well as the session coming
    // and going.
    playing.addListener(_publishAudibleTab);
  }

  static final BackgroundPlaybackHost instance = BackgroundPlaybackHost._();

  BackgroundPlaybackSession? _session;
  Future<void>? _closing;
  int _viewerCount = 0;

  /// Reopens the media viewer on the running session (the picture-in-picture
  /// window or the floating player was tapped to expand). Set by the app's
  /// root; without one, expanding just ends playback.
  void Function()? expandHandler;

  /// The video flying into the floating player while the viewer closes, or
  /// null. See [beginFloatingEntry].
  final ValueNotifier<FloatingPlayerEntry?> floatingEntry =
      ValueNotifier<FloatingPlayerEntry?>(null);
  Timer? _entryTimer;

  /// The floating player opening up into the viewer, or null. Set when the
  /// viewer takes the running player back ([takeMatching]); see [exit].
  final ValueNotifier<FloatingPlayerExit?> floatingExit =
      ValueNotifier<FloatingPlayerExit?>(null);
  FloatingPlayerExit? _exit;
  Timer? _exitTimer;

  Object? _floatingRectOwner;
  Rect? Function()? _floatingRect;

  bool _audioOnly = false;
  Timer? _activeSessionTransitionTimer;

  /// Whether the floating player is in "audio only": the video is neither
  /// decoded nor drawn, the sound carries on through its media notification,
  /// and the in-app window is hidden. Mirrors [audioOnly] for the UI (updated
  /// from a microtask, like the other notifiers here).
  final ValueNotifier<bool> floatingAudioOnly = ValueNotifier<bool>(false);

  /// The session showing in the in-app floating player, or null. The app's
  /// root listens to this to draw the window. Updated from a microtask: the
  /// session changes from `State.dispose`, where a notifier that widgets
  /// listen to must not be touched.
  final ValueNotifier<BackgroundPlaybackSession?> floatingSession =
      ValueNotifier<BackgroundPlaybackSession?>(null);

  /// The session that owns playback right now, whatever its kind: audio kept
  /// playing after its viewer closed, a floating player, a PiP window. Null
  /// while a viewer owns playback. In-app controls (the music mini player)
  /// follow this. Published from a microtask, like [floatingSession].
  final ValueNotifier<BackgroundPlaybackSession?> activeSession =
      ValueNotifier<BackgroundPlaybackSession?>(null);

  /// The workspace tab whose media is making sound right now, or null. The tab
  /// strip draws its "playing" indicator on that tab, as a browser does. It is
  /// the tab that started the playback (see [BackgroundPlaybackSession.originTabId]),
  /// whether a viewer is still open on it or the sound has been handed to the
  /// background session. Published from a microtask, like [activeSession].
  final ValueNotifier<TabId?> audibleTabId = ValueNotifier<TabId?>(null);

  /// What an open player says about its own sound (a viewer, or the desktop
  /// preview pane playing inline): the tab it was started from while it is
  /// playing something audible, set by [setViewerAudible].
  Object? _viewerAudibleOwner;
  TabId? _viewerAudibleTab;

  /// An open player (a viewer or a preview pane) tells the host whether it is
  /// making sound. [tab] is the tab it was opened from; a player that was not
  /// opened from one (a tool screen, an archive preview) is put on the tab the
  /// person is on when it starts, and stays there. One that stops, is muted or
  /// goes away passes `audible: false`. Only one player holds the native player
  /// at a time, so a single owner is enough; a report from anyone but the
  /// current owner can only take the slot when it is audible.
  void setViewerAudible(Object owner, TabId? tab, {required bool audible}) {
    final isOwner = identical(_viewerAudibleOwner, owner);
    if (audible) {
      final next = tab ?? (isOwner ? _viewerAudibleTab : null) ?? _focusedTab;
      if (next == null) return;
      if (isOwner && _viewerAudibleTab == next) return;
      _viewerAudibleOwner = owner;
      _viewerAudibleTab = next;
    } else if (isOwner) {
      _viewerAudibleOwner = null;
      _viewerAudibleTab = null;
    } else {
      return;
    }
    _publishAudibleTab();
  }

  // --- Which tab the sound belongs to ---

  /// The tab each tab workspace (the main window's, and each file manager
  /// window's own) has in front of the person. The order is the order they were
  /// last in use: the most recently used workspace is last.
  final Map<Object, TabId> _activeByWorkspace = <Object, TabId>{};

  /// The tabs each workspace has open, as last reported.
  final Map<Object, Set<TabId>> _tabsByWorkspace = <Object, Set<TabId>>{};

  /// The tab the person is on: the one in front in the workspace used last.
  /// Playback that did not come from a tab is put on this one.
  TabId? get _focusedTab =>
      _activeByWorkspace.isEmpty ? null : _activeByWorkspace.values.last;

  /// Closed tab -> the tab that took over its sound (null when none did).
  /// Sound keeps playing after the tab that started it is closed, for instance
  /// in the mini player; the indicator moves to the tab the person lands on,
  /// and on again if that one is closed later.
  final Map<TabId, TabId?> _successors = <TabId, TabId?>{};

  /// A tab workspace reports its tabs and the one in front, whenever either
  /// changes. Reporting makes it the workspace used last.
  void noteWorkspace(Object workspace, Iterable<TabId> tabs, TabId? active) {
    _tabsByWorkspace[workspace] = Set<TabId>.of(tabs);
    _activeByWorkspace.remove(workspace);
    if (active != null) _activeByWorkspace[workspace] = active;
  }

  /// How many tab strips are showing each workspace, and the pending checks
  /// for workspaces whose last strip has gone. A workspace is on screen exactly
  /// while one of its strips is, which is a better sign of its window being
  /// open than the life of its provider (something else may hold that alive
  /// after the window has closed).
  final Map<Object, int> _stripCount = <Object, int>{};
  final Map<Object, Timer> _detachTimers = <Object, Timer>{};

  /// A tab strip started showing [workspace].
  void workspaceAttached(
    Object workspace,
    Iterable<TabId> tabs,
    TabId? active,
  ) {
    _stripCount[workspace] = (_stripCount[workspace] ?? 0) + 1;
    _detachTimers.remove(workspace)?.cancel();
    noteWorkspace(workspace, tabs, active);
  }

  /// A tab strip stopped showing [workspace]. When it was the last one the
  /// window is gone, unless a strip comes back at once (the layout was rebuilt,
  /// for instance when the window crossed a breakpoint).
  void workspaceDetached(Object workspace) {
    final left = (_stripCount[workspace] ?? 1) - 1;
    if (left > 0) {
      _stripCount[workspace] = left;
      return;
    }
    _stripCount.remove(workspace);
    _detachTimers.remove(workspace)?.cancel();
    _detachTimers[workspace] = Timer(const Duration(milliseconds: 400), () {
      _detachTimers.remove(workspace);
      if (!_stripCount.containsKey(workspace)) workspaceGone(workspace);
    });
  }

  /// The workspace is gone altogether (its window was closed): so are its tabs.
  void workspaceGone(Object workspace) {
    _detachTimers.remove(workspace)?.cancel();
    final tabs = _tabsByWorkspace.remove(workspace) ?? const <TabId>{};
    _activeByWorkspace.remove(workspace);
    if (tabs.isNotEmpty) tabsClosed(workspace, tabs);
  }

  /// Tabs of [workspace] were closed. [takenOverBy] is the tab the person is on
  /// in that workspace now; it inherits the sound of any closed tab that had
  /// some. When the workspace has no tab left (its window is closing), the tab
  /// in front in the workspace used last takes it, so the sound is not left
  /// without a tab while another window is open.
  void tabsClosed(
    Object workspace,
    Iterable<TabId> closed, {
    TabId? takenOverBy,
  }) {
    final gone = closed.toSet();
    TabId? heir = takenOverBy;
    if (heir == null) {
      for (final entry in _activeByWorkspace.entries.toList().reversed) {
        if (identical(entry.key, workspace) || gone.contains(entry.value)) {
          continue;
        }
        heir = entry.value;
        break;
      }
    }
    var touched = false;
    for (final tab in gone) {
      if (tab == heir) continue;
      _successors[tab] = heir;
      touched = true;
    }
    if (touched) _publishAudibleTab();
  }

  /// [tab], or the tab that has taken over its sound if it was closed.
  TabId? _resolveTab(TabId? tab) {
    var current = tab;
    // Bounded: a chain is as long as the tabs closed one after the other.
    for (var i = 0; i < 64 && current != null; i++) {
      if (!_successors.containsKey(current)) return current;
      current = _successors[current];
    }
    return current;
  }

  void _publishAudibleTab() => scheduleMicrotask(_updateAudibleTab);

  void _updateAudibleTab() {
    final session = _session;
    final next = _resolveTab(
      _viewerAudibleTab ??
          (session != null && playing.value ? session.originTabId : null),
    );
    if (audibleTabId.value != next) audibleTabId.value = next;
  }

  /// Repeat mode of the music controls (see [PlaybackRepeat]). Kept between
  /// sessions, like the shuffle and repeat buttons of any music player.
  final ValueNotifier<PlaybackRepeat> repeat = ValueNotifier<PlaybackRepeat>(
    PlaybackRepeat.off,
  );

  /// Whether playback is running, for the play / pause buttons of the music
  /// controls. Unlike the player's own flag it does not flip while the next or
  /// previous track is loading: the new player starts out not playing, and
  /// showing that would make the button blink on every skip.
  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);

  /// While a track is loading after a skip, "not playing" reports are ignored
  /// until it really plays (or this moment passes).
  int _holdPlayingUntilMs = 0;

  /// Level chosen on the desktop player bar; null until it is touched.
  final ValueNotifier<int?> barVolume = ValueNotifier<int?>(null);

  /// The level [session]'s player should be at.
  int volumeFor(BackgroundPlaybackSession session) =>
      barVolume.value ?? (session.isMuted ? 0 : 100);

  void setBarVolume(int volume) {
    barVolume.value = volume;
    final controller = _tickController;
    if (controller != null && !controller.isDisposed) {
      unawaited(controller.setVolume(volume));
    }
  }

  /// Whether the library queue was shuffled with [toggleLibraryShuffle].
  final ValueNotifier<bool> libraryShuffled = ValueNotifier<bool>(false);
  List<String>? _unshuffledQueue;

  StreamSubscription<MediaSessionAction>? _actionSubscription;
  StreamSubscription<String>? _windowSubscription;
  bool _pipWindowOpen = false;
  ({int width, int height})? _lastWindowRatio;
  void Function(int volId)? _lockedListener;
  void Function(int volId)? _detachedListener;
  NativeVideoController? _tickController;
  Timer? _advanceTimer;
  bool _advancing = false;
  bool? _reportedPlaying;
  String? _lastSavedFile;
  Duration _lastSavedPosition = Duration.zero;

  /// True while a session exists or is still being torn down, i.e. whenever
  /// the native player may not be free yet. That includes an inline player of
  /// the desktop preview pane (see [PreviewPlaybackRegistry]): it holds the
  /// native player like a session does, only without being one.
  bool get needsRelease =>
      _session != null ||
      _closing != null ||
      PreviewPlaybackRegistry.instance.hasActive;

  /// The running session, if any.
  BackgroundPlaybackSession? get session => _session;

  /// Keeps the mini-player source available underneath a library viewer while
  /// its closing route transition returns playback to the background host.
  void previewMiniPlayerTransition(BackgroundPlaybackSession session) {
    _activeSessionTransitionTimer?.cancel();
    activeSession.value = session;
    _activeSessionTransitionTimer = Timer(
      const Duration(milliseconds: 500),
      () {
        _activeSessionTransitionTimer = null;
        if (identical(activeSession.value, session) &&
            !identical(_session, session)) {
          activeSession.value = _session;
        }
      },
    );
  }

  /// Starts a selected library track in the current library session without
  /// tearing down and recreating the mini player. Returns false if the active
  /// session belongs to another source or wasn't started from the library.
  bool playLibrarySelection({
    required MountedContainer container,
    required List<String> paths,
    required int index,
    TabId? originTabId,
  }) {
    final session = _session;
    if (session == null ||
        !session.libraryPlayback ||
        session.container.uri != container.uri ||
        session.container.volId != container.volId ||
        session.floatingPlayer ||
        session.pipWindow ||
        paths.isEmpty) {
      return false;
    }

    final targetIndex = index.clamp(0, paths.length - 1).toInt();
    final targetPath = paths[targetIndex];
    // The sound now belongs to the tab the track was chosen in.
    if (originTabId != null && session.originTabId != originTabId) {
      session.originTabId = originTabId;
      _publishAudibleTab();
    }
    // Selecting the current row should not restart playback, even if the
    // player is still preparing or currently paused.
    if (session.playlist.currentFile == targetPath) return true;

    _unshuffledQueue = null;
    libraryShuffled.value = false;
    session.playlist.replaceLibraryQueue(paths, index: targetIndex);
    unawaited(_playIndex(session, targetIndex));
    return true;
  }

  /// Pauses or resumes the running player, for the music controls. The shown
  /// state flips at once, and a skip that is still loading no longer overrides
  /// it.
  Future<void> togglePlayback() async {
    final controller = _tickController;
    if (controller == null || controller.isDisposed) return;
    final wasPlaying = playing.value;
    _holdPlayingUntilMs = 0;
    playing.value = !wasPlaying;
    try {
      if (wasPlaying) {
        await controller.pause();
      } else {
        await controller.play();
      }
    } catch (e) {
      VeLog.w(_kTag, 'Could not toggle playback', e);
    }
  }

  /// Jumps to [index] of the current library queue without replacing it, as
  /// a tap on a row of the queue list does. False when there is no library
  /// session or the index is out of range.
  bool playQueueIndex(int index) {
    final session = _session;
    if (session == null || !session.libraryPlayback) return false;
    final count = session.playlist.playlist.length;
    if (index < 0 || index >= count) return false;
    if (index == session.playlist.currentIndex) return true;
    unawaited(_playIndex(session, index));
    return true;
  }

  /// Shuffles the rest of the library queue (the current track stays first),
  /// or puts the queue back in the order it had before. The track that is
  /// playing keeps playing either way.
  void toggleLibraryShuffle() {
    final session = _session;
    if (session == null || !session.libraryPlayback) return;
    final playlist = session.playlist;
    final current = playlist.currentFile;
    if (current.isEmpty) return;
    if (!libraryShuffled.value) {
      _unshuffledQueue = List<String>.of(playlist.playlist);
      final rest = List<String>.of(playlist.playlist)
        ..remove(current)
        ..shuffle();
      playlist.replaceLibraryQueue(<String>[current, ...rest], index: 0);
      libraryShuffled.value = true;
    } else {
      final original = _unshuffledQueue;
      _unshuffledQueue = null;
      libraryShuffled.value = false;
      if (original == null || original.isEmpty) return;
      final at = original.indexOf(current);
      playlist.replaceLibraryQueue(original, index: at < 0 ? 0 : at);
    }
    _syncNavigation(session);
  }

  /// Brings the full viewer back on the running session. Without a root to do
  /// it, there is nothing to show the video in, so playback ends.
  void expand() {
    final handler = expandHandler;
    if (handler == null) {
      unawaited(closeAndWait());
    } else {
      handler();
    }
  }

  /// Opens the active background item from a tap on its media notification.
  /// A viewer that is already open owns the player directly and needs no
  /// second route pushed over it.
  void openFromNotification() {
    if (_session == null || _viewerCount > 0) return;
    expand();
  }

  /// The viewer is closing and handing its playing video to the floating
  /// player: the window appears now, taking off from [entry]'s rectangle, and
  /// carries on as the session once the viewer has gone and [adopt]ed it.
  void beginFloatingEntry(FloatingPlayerEntry entry) {
    floatingEntry.value = entry;
    // If the viewer never gets as far as handing over, the window must not
    // stay up showing a player nobody holds.
    _entryTimer?.cancel();
    _entryTimer = Timer(const Duration(seconds: 3), endFloatingEntry);
  }

  /// The flight is over: the viewer is gone and the session has been adopted
  /// (or nothing came of it). Queued behind the session's own publication, so
  /// the window never has a frame with neither.
  void endFloatingEntry() {
    _entryTimer?.cancel();
    _entryTimer = null;
    scheduleMicrotask(() {
      if (floatingEntry.value != null) floatingEntry.value = null;
    });
  }

  bool get audioOnly => _audioOnly;

  /// The floating player's "audio only" button.
  /// On, the video stops being decoded and drawn while the sound carries on
  /// (the media notification still steers it), and leaving the app no longer
  /// turns it into the picture-in-picture window: there is nothing to show in
  /// one. Off, the video is back.
  void setAudioOnly(bool enabled) {
    final session = _session;
    if (session == null || !session.floatingPlayer || _audioOnly == enabled) {
      return;
    }
    _audioOnly = enabled;
    _publishAudioOnly();
    final controller = _tickController;
    if (controller == null || controller.isDisposed) return;
    unawaited(controller.setAudioOnly(enabled));
    if (enabled) {
      PictureInPictureCoordinator.instance.detach(this);
    } else {
      PictureInPictureCoordinator.instance.attach(
        this,
        controller,
        autoEnter: true,
      );
    }
  }

  void _publishAudioOnly() {
    scheduleMicrotask(() {
      if (floatingAudioOnly.value != _audioOnly) {
        floatingAudioOnly.value = _audioOnly;
      }
    });
  }

  /// Whether the running session has a next / previous video to go to: the
  /// answer the media notification and the PiP window's buttons are given.
  bool get canStepNext => _hasNext;
  bool get canStepPrevious => _hasPrevious;

  /// Moves the running session to the next ([direction] 1) or previous (-1)
  /// video, as the notification's buttons do. The floating player's own
  /// buttons call this; nothing happens when there is no such video.
  Future<void> stepItem(int direction) => _step(direction);

  /// The floating window says how to find out where its video is on screen
  /// right now (animation and drag included). Only the window that registered
  /// can take itself off again.
  void registerFloatingRect(Object owner, Rect? Function() measure) {
    _floatingRectOwner = owner;
    _floatingRect = measure;
  }

  void unregisterFloatingRect(Object owner) {
    if (!identical(_floatingRectOwner, owner)) return;
    _floatingRectOwner = null;
    _floatingRect = null;
  }

  /// Where the floating window's video is on screen now (logical pixels), or
  /// null when there is no window to ask.
  Rect? measureFloatingWindow() => _floatingRect?.call();

  /// The floating player that the viewer has just taken back, as of this
  /// moment (the notifier trails it by a microtask): the viewer reads it right
  /// after [takeMatching] to start growing out of the window. Null when the
  /// session was not a floating one or the window could not be measured.
  FloatingPlayerExit? get exit => _exit;

  /// The viewer has its own copy of the video up: the window can go.
  void endFloatingExit() {
    _exitTimer?.cancel();
    _exitTimer = null;
    _exit = null;
    _publishFloatingExit();
  }

  void _publishFloatingExit() {
    scheduleMicrotask(() {
      if (!identical(floatingExit.value, _exit)) floatingExit.value = _exit;
    });
  }

  void _publishFloatingSession({
    BackgroundPlaybackSession? retainedMiniPlayer,
    Duration retainMiniPlayerFor = Duration.zero,
  }) {
    scheduleMicrotask(() {
      final current = _session;
      final next = current != null && current.floatingPlayer ? current : null;
      if (!identical(floatingSession.value, next)) floatingSession.value = next;
      _activeSessionTransitionTimer?.cancel();
      _activeSessionTransitionTimer = null;
      final active = retainedMiniPlayer ?? current;
      if (!identical(activeSession.value, active)) activeSession.value = active;
      _updateAudibleTab();
      if (retainedMiniPlayer != null && retainMiniPlayerFor > Duration.zero) {
        _activeSessionTransitionTimer = Timer(retainMiniPlayerFor, () {
          _activeSessionTransitionTimer = null;
          if (identical(activeSession.value, retainedMiniPlayer) &&
              !identical(_session, retainedMiniPlayer)) {
            activeSession.value = _session;
          }
        });
      }
    });
  }

  /// Viewers tell the host they are open: a viewer answers the notification's
  /// Previous / Next for its own playlist, so the host must not as well.
  void registerViewer() => _viewerCount++;

  void unregisterViewer() {
    if (_viewerCount > 0) _viewerCount--;
  }

  // --- Hand-off ---

  /// Takes over the player from a closing viewer. Returns false (and leaves
  /// the player to the caller, who must dispose it) when the app is locked.
  bool adopt(BackgroundPlaybackSession session) {
    final lockController = session.providers.read(
      sessionLockControllerProvider,
    );
    if (lockController.isAppLocked) return false;

    // Playback that did not come from a tab belongs to the one the person is
    // on, so its sound can still be told apart there.
    session.originTabId ??= _focusedTab;

    final previous = _session;
    if (previous != null && !identical(previous, session)) {
      // The viewer releases any earlier session before it plays something of
      // its own, so this should not happen. If it does, the single native
      // player has already been replaced; disposing the old Dart controller
      // now would release the *new* player, so only let go of the listeners.
      _detach(previous);
    }
    _session = session;
    // A viewer that was muted hands over a muted player.
    if (session.isMuted) barVolume.value = null;
    _attach(session);
    _publishFloatingSession();
    return true;
  }

  /// Gives the session back to a viewer that is opening on the very item it
  /// plays, so the audio carries on instead of restarting. The player keeps
  /// playing; only this host's listeners are removed.
  BackgroundPlaybackSession? takeMatching(
    MountedContainer container,
    String file,
  ) {
    final session = _session;
    if (session == null) return null;
    if (session.container.uri != container.uri ||
        session.container.volId != container.volId) {
      return null;
    }
    if (session.playbackManager.currentFileName != file) return null;
    final controller = session.playbackManager.activeController;
    if (controller == null || controller.isDisposed) return null;
    if (_audioOnly) {
      // The viewer shows the video: it must be decoded again.
      _audioOnly = false;
      _publishAudioOnly();
      unawaited(controller.setAudioOnly(false));
    }
    if (session.floatingPlayer) {
      // Measured now: this runs inside the viewer's initState, so the window
      // is still on screen and laid out; it is removed from the tree a frame
      // later. Kept up (through [floatingExit]) until the viewer has drawn the
      // video where the window had it.
      final from = measureFloatingWindow();
      if (from != null && !from.isEmpty) {
        _exit = FloatingPlayerExit(
          playbackManager: session.playbackManager,
          from: from,
        );
        // If the viewer never gets as far as ending it, the window must not
        // stay up over it.
        _exitTimer?.cancel();
        _exitTimer = Timer(const Duration(seconds: 3), endFloatingExit);
      }
    }
    _detach(session);
    _session = null;
    if (session.libraryPlayback &&
        !session.floatingPlayer &&
        !session.pipWindow) {
      // Keep the mini player's cover in the source route long enough for the
      // expanding viewer's Hero transition to capture and fly it forward.
      _publishFloatingSession(
        retainedMiniPlayer: session,
        retainMiniPlayerFor: const Duration(milliseconds: 420),
      );
    } else {
      _publishFloatingSession();
    }
    _publishFloatingExit();
    // The viewer shows the video again: the window has nothing left to do.
    _closePipWindow();
    return session;
  }

  void _closePipWindow() {
    if (!_pipWindowOpen) return;
    _pipWindowOpen = false;
    unawaited(PictureInPictureBridge.closeWindow());
  }

  /// Stops playback, releases the native player and the notification. The
  /// returned future completes once the native release has finished, so the
  /// caller can safely start another player. Safe to call repeatedly.
  ///
  /// Also stops the inline player of the desktop preview pane, if one is
  /// playing: whoever wants the native player gets it, whichever of the two
  /// held it.
  Future<void> closeAndWait() {
    final previews = PreviewPlaybackRegistry.instance.stopAll();
    final session = _closeSession();
    return Future.wait<void>(<Future<void>>[
      previews,
      session,
    ]).then<void>((_) {});
  }

  Future<void> _closeSession() {
    final pending = _closing;
    if (pending != null) return pending;
    final session = _session;
    if (session == null) return Future<void>.value();
    late final Future<void> future;
    future = _teardown(session).whenComplete(() {
      if (identical(_closing, future)) _closing = null;
    });
    _closing = future;
    return future;
  }

  Future<void> _teardown(BackgroundPlaybackSession session) async {
    // The player is released below, which ends it natively too.
    _unshuffledQueue = null;
    // Listeners are widgets; this may run while the tree is being torn down.
    _holdPlayingUntilMs = 0;
    scheduleMicrotask(() {
      libraryShuffled.value = false;
      playing.value = false;
    });
    _audioOnly = false;
    _publishAudioOnly();
    _detach(session);
    if (identical(_session, session)) _session = null;
    _publishFloatingSession();
    try {
      session.providers.read(sessionLockControllerProvider).setMediaPlaying(
        false,
      );
    } catch (e) {
      VeLog.w(_kTag, 'Could not clear the media-playing flag', e);
    }
    unawaited(PlaybackThrottleController.setActive(false));
    _closePipWindow();
    final manager = session.playbackManager;
    final file = manager.currentFileName;
    final value = manager.activeController?.value;
    if (file != null && value != null && value.isInitialized) {
      await _savePosition(session, file, value.position, value.duration);
    }
    try {
      manager.pauseActive();
      await manager.invalidateActive();
    } catch (e) {
      VeLog.w(_kTag, 'Releasing the player failed', e);
    }
    manager.dispose();
  }

  // --- Wiring ---

  void _attach(BackgroundPlaybackSession session) {
    final events = session.providers.read(vaultEngineEventsProvider);
    void onVolumeGone(int volId) {
      if (volId == session.container.volId && identical(_session, session)) {
        VeLog.i(_kTag, 'Container went away; ending background playback');
        unawaited(closeAndWait());
      }
    }

    _lockedListener = onVolumeGone;
    _detachedListener = onVolumeGone;
    events.addContainerLockedListener(onVolumeGone);
    events.addUsbContainerDetachedListener(onVolumeGone);

    _actionSubscription = MediaSessionBridge.actions.listen(_onSessionAction);
    session.playbackManager.activeControllerNotifier.addListener(
      _onActiveControllerChanged,
    );
    if (session.pipWindow) {
      _pipWindowOpen = true;
      _windowSubscription = PictureInPictureBridge.windowEvents.listen(
        _onWindowEvent,
      );
    }

    _advancing = false;
    _reportedPlaying = null;
    _lastWindowRatio = null;
    _lastSavedFile = null;
    _lastSavedPosition = Duration.zero;
    unawaited(PlaybackThrottleController.setActive(true));
    _bindController(session);
    _syncNavigation(session);
  }

  void _detach(BackgroundPlaybackSession session) {
    // A no-op unless this host is the one arming picture-in-picture.
    PictureInPictureCoordinator.instance.detach(this);
    _advanceTimer?.cancel();
    _advanceTimer = null;
    _advancing = false;
    unawaited(_actionSubscription?.cancel());
    _actionSubscription = null;
    unawaited(_windowSubscription?.cancel());
    _windowSubscription = null;
    final tick = _tickController;
    if (tick != null) {
      try {
        tick.removeListener(_onTick);
      } catch (_) {
        // The controller may already be disposed; the reference is dropped
        // either way.
      }
    }
    _tickController = null;
    try {
      session.playbackManager.activeControllerNotifier.removeListener(
        _onActiveControllerChanged,
      );
    } catch (_) {
      // Notifier already disposed along with its manager.
    }
    final events = session.providers.read(vaultEngineEventsProvider);
    final locked = _lockedListener;
    final detached = _detachedListener;
    if (locked != null) events.removeContainerLockedListener(locked);
    if (detached != null) events.removeUsbContainerDetachedListener(detached);
    _lockedListener = null;
    _detachedListener = null;
  }

  void _onActiveControllerChanged() {
    final session = _session;
    if (session == null) return;
    _bindController(session);
  }

  void _bindController(BackgroundPlaybackSession session) {
    final previous = _tickController;
    if (previous != null) {
      try {
        previous.removeListener(_onTick);
      } catch (_) {
        // Disposed with its manager; nothing to unhook.
      }
    }
    final controller = session.playbackManager.activeController;
    _tickController = controller;
    _advancing = false;
    _reportedPlaying = null;
    if (controller == null || controller.isDisposed) {
      if (session.floatingPlayer) {
        PictureInPictureCoordinator.instance.detach(this);
      }
      return;
    }
    controller.addListener(_onTick);
    // Every item gets its own native controller, which starts at the default
    // volume: re-apply the mute choice, as the viewer does.
    unawaited(controller.setVolume(volumeFor(session)));
    // The same goes for "audio only": it belongs to the player it was set on.
    if (session.floatingPlayer && _audioOnly) {
      unawaited(controller.setAudioOnly(true));
    }
    _reportPlaying(session, controller.value.isPlaying);
    if (session.floatingPlayer && !_audioOnly) {
      // Leaving the app (home, recents, another app) while the floating player
      // plays turns the app into the picture-in-picture window. This does not
      // depend on the viewer's "automatic picture-in-picture" setting: having
      // the floating player on is the person asking for exactly that. (Not in
      // audio only, when there is no video to put in the window.)
      PictureInPictureCoordinator.instance.attach(
        this,
        controller,
        autoEnter: true,
      );
    }
  }

  MediaViewerToolbarConfig _config(BackgroundPlaybackSession session) => session
      .providers
      .read(fileManagerToolbarSettingsProvider(null))
      .config
      .mediaViewerToolbarConfig;

  void _reportPlaying(BackgroundPlaybackSession session, bool isPlaying) {
    if (_reportedPlaying == isPlaying) return;
    _reportedPlaying = isPlaying;
    // Same signal the viewer's player widget gives: inactivity timers are
    // held off while media plays.
    session.providers.read(sessionLockControllerProvider).setMediaPlaying(
      isPlaying,
    );
  }

  void _publishPlaying(NativeVideoValue value) {
    var isPlaying = value.isPlaying;
    if (isPlaying) {
      _holdPlayingUntilMs = 0;
    } else if (!value.isInitialized ||
        DateTime.now().millisecondsSinceEpoch < _holdPlayingUntilMs) {
      // Still loading what was just skipped to: keep showing "playing".
      if (playing.value) return;
      isPlaying = false;
    }
    if (playing.value != isPlaying) playing.value = isPlaying;
  }

  void _onTick() {
    final session = _session;
    final controller = _tickController;
    if (session == null || controller == null || controller.isDisposed) return;
    final value = controller.value;
    if (value.hasError) {
      VeLog.w(_kTag, 'Playback error; ending background playback');
      unawaited(closeAndWait());
      return;
    }
    _publishPlaying(value);
    _reportPlaying(session, value.isPlaying);
    if (!value.isInitialized) return;

    if (session.pipWindow && _pipWindowOpen) {
      // The window keeps the shape of what it shows (the next item may differ).
      final ratio = pictureInPictureRatio(value.aspectRatio);
      if (ratio != _lastWindowRatio) {
        _lastWindowRatio = ratio;
        unawaited(
          PictureInPictureBridge.setWindowRatio(
            width: ratio.width,
            height: ratio.height,
          ),
        );
      }
    }

    final position = value.position;
    final duration = value.duration;
    final file = session.playbackManager.currentFileName;
    if (file != null && duration > Duration.zero) {
      if (_lastSavedFile != file) {
        _lastSavedFile = file;
        _lastSavedPosition = Duration.zero;
      }
      if (position.inSeconds - _lastSavedPosition.inSeconds >= 5) {
        _lastSavedPosition = position;
        unawaited(_savePosition(session, file, position, duration));
      }
    }
    if (duration <= Duration.zero) return;

    if (session.playbackMode == VideoPlaybackMode.loop ||
        (session.libraryPlayback && repeat.value == PlaybackRepeat.one)) {
      if (value.isPlaying && position >= duration) {
        unawaited(controller.seekTo(Duration.zero));
        unawaited(controller.play());
      }
      return;
    }
    if (_advancing || position < duration) return;
    _advancing = true;
    unawaited(controller.pause());
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 300), () {
      _advanceTimer = null;
      unawaited(_onItemEnded(session));
    });
  }

  /// The item ran to its end: on to the next one in play-and-advance mode,
  /// otherwise there is nothing left to keep alive.
  Future<void> _onItemEnded(BackgroundPlaybackSession session) async {
    if (!identical(_session, session)) return;
    if (session.playbackMode == VideoPlaybackMode.playAndAdvance) {
      final target = _neighbour(1);
      if (target != null) {
        await _playIndex(session, target);
        return;
      }
    }
    await closeAndWait();
  }

  // --- Picture-in-picture window ---

  void _onWindowEvent(String event) {
    switch (event) {
      case 'closed':
        // Dismissed by the person: the video does not carry on without it.
        _pipWindowOpen = false;
        unawaited(closeAndWait());
      case 'expanded':
        // Tapped to go back to the app: reopen the viewer on this session.
        _pipWindowOpen = false;
        expand();
      case 'audioOnly':
        // The window's "audio only" button: the window has closed itself and
        // the sound carries on from the media notification, whose Previous /
        // Next / Stop now steer the session. Nothing is stopped here.
        _pipWindowOpen = false;
    }
  }

  // --- Navigation ---

  void _onSessionAction(MediaSessionAction action) {
    // While a viewer is open it handles Previous / Next for its own playlist;
    // answering too would move two playlists at once. Stop always applies: the
    // native side has already ended playback.
    if (action != MediaSessionAction.stop && _viewerCount > 0) return;
    switch (action) {
      case MediaSessionAction.next:
        unawaited(_step(1));
      case MediaSessionAction.previous:
        unawaited(_step(-1));
      case MediaSessionAction.stop:
        unawaited(closeAndWait());
    }
  }

  bool get _hasNext => _neighbour(1) != null;
  bool get _hasPrevious => _neighbour(-1) != null;

  /// Index of the closest item this session can play in [direction], wrapping
  /// around only when "loop playlist" is on; null when there is none. Audio
  /// sessions play audio only; a picture-in-picture window and the floating
  /// player play video only (audio and images have nothing to show in them).
  int? _neighbour(int direction) {
    final session = _session;
    if (session == null) return null;
    final playlist = session.playlist;
    final count = playlist.playlist.length;
    if (count <= 1) return null;
    final loop = _config(session).loopPlaylist ||
        (session.libraryPlayback && repeat.value == PlaybackRepeat.all);
    var index = playlist.currentIndex;
    for (var i = 0; i < count - 1; i++) {
      var candidate = index + direction;
      if (candidate < 0 || candidate >= count) {
        if (!loop) return null;
        candidate = (candidate + count) % count;
      }
      index = candidate;
      final file = playlist.playlist[index];
      final playable = session.pipWindow || session.floatingPlayer
          ? MediaViewerConstants.isVideo(file)
          : MediaViewerConstants.isAudio(file);
      if (playable) return index;
    }
    return null;
  }

  Future<void> _step(int direction) async {
    final session = _session;
    if (session == null) return;
    final target = _neighbour(direction);
    if (target == null) {
      _advancing = false;
      return;
    }
    await _playIndex(session, target);
  }

  Future<void> _playIndex(BackgroundPlaybackSession session, int index) async {
    final manager = session.playbackManager;
    final previousFile = manager.currentFileName;
    final previousValue = manager.activeController?.value;
    if (previousFile != null &&
        previousValue != null &&
        previousValue.isInitialized) {
      unawaited(
        _savePosition(
          session,
          previousFile,
          previousValue.position,
          previousValue.duration,
        ),
      );
    }
    // Skipping always plays the new track, so the buttons keep saying so.
    _holdPlayingUntilMs = DateTime.now().millisecondsSinceEpoch + 4000;
    if (!playing.value) playing.value = true;
    session.playlist.updateIndex(index);
    final file = session.playlist.currentFile;
    final config = _config(session);
    try {
      await manager.activate(
        fileName: file,
        volId: session.container.volId,
        filePath: nativePlaybackPathFor(session.container, file),
        isLocalStorage: session.container.isLocalStorage,
        autoPlay: true,
        playbackSpeed: session.playbackSpeed,
        looping: session.playbackMode == VideoPlaybackMode.loop,
        videoDecoderMode: config.videoDecoderMode,
        audioDecoderMode: config.audioDecoderMode,
        volumeBoostEnabled: config.volumeBoostEnabled,
        volumeBoostGainMb: config.volumeBoostGainMb,
        equalizer: config.equalizer,
        mediaSession: true,
      );
    } catch (e) {
      VeLog.w(_kTag, 'Could not switch item; ending background playback', e);
      unawaited(closeAndWait());
      return;
    }
    _advancing = false;
    if (identical(_session, session)) _syncNavigation(session);
  }

  /// Tells the media notification whether Previous / Next can act, like the
  /// viewer does for its own playlist.
  void _syncNavigation(BackgroundPlaybackSession session) {
    final count = session.playlist.playlist.length;
    unawaited(
      MediaSessionBridge.setNavigation(
        hasPrevious: _hasPrevious,
        hasNext: _hasNext,
        currentPosition: count > 1 ? session.playlist.currentIndex + 1 : 0,
        totalItems: count > 1 ? count : 0,
      ),
    );
  }

  // --- Resume position ---

  Future<void> _savePosition(
    BackgroundPlaybackSession session,
    String file,
    Duration position,
    Duration? duration,
  ) async {
    try {
      final key = await mediaResumePositionKey(
        session.providers.read(vaultHashApiProvider),
        session.container.uri,
        file,
      );
      if (isResumePositionWorthKeeping(position, duration)) {
        await AppSecureStorage.instance.write(
          key: key,
          value: position.inMilliseconds.toString(),
        );
      } else {
        await AppSecureStorage.instance.delete(key: key);
      }
    } catch (e) {
      VeLog.w(_kTag, 'Could not save playback position', e);
    }
  }
}