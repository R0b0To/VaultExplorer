import 'dart:async';

import 'package:vaultexplorer/core/utils/ve_log.dart';

const String _kTag = 'PreviewPlayback';

/// The inline players of the desktop preview pane, as far as the app's single
/// native player is concerned.
///
/// Everything that wants to play (the media viewer, the music library through
/// its viewer bootstrap, the video / audio editors, the capture review) asks
/// `BackgroundPlaybackHost.needsRelease` and, if so, awaits
/// `BackgroundPlaybackHost.closeAndWait()` before it starts a player of its
/// own. A player the preview pane started is not a background session, so the
/// host used to know nothing about it: it kept playing underneath whatever
/// started next (and, with music mode on, underneath a file listing that is
/// only hidden, never disposed).
///
/// A preview player registers itself here while it holds the native player,
/// and the host folds this registry into `needsRelease` / `closeAndWait`, so
/// starting any other playback stops the preview first.
///
/// A plain Dart singleton, like the host: it is touched from `State.dispose`,
/// where provider state must not be modified.
class PreviewPlaybackRegistry {
  PreviewPlaybackRegistry._();

  static final PreviewPlaybackRegistry instance = PreviewPlaybackRegistry._();

  final Map<Object, Future<void> Function()> _stops =
      <Object, Future<void> Function()>{};

  /// The release in progress, if any. Until it completes the native player may
  /// not be free yet, so [hasActive] stays true.
  Future<void>? _stopping;

  /// True while a preview player holds the native player, or is still being
  /// released after [stopAll].
  bool get hasActive => _stops.isNotEmpty || _stopping != null;

  /// [owner] now holds a player. [stop] must stop it and release the native
  /// player; the returned future completes once the release has finished.
  /// Registering the same owner again replaces its callback.
  void register(Object owner, Future<void> Function() stop) {
    _stops[owner] = stop;
  }

  /// [owner] no longer holds a player (it released it itself, or handed it to
  /// the background playback host). Does not call the owner's stop callback.
  void unregister(Object owner) {
    _stops.remove(owner);
  }

  /// Stops every registered player. The returned future completes once all of
  /// them are released, so the caller can safely start another player. Safe to
  /// call repeatedly; a call made while a release is running waits for it too.
  Future<void> stopAll() {
    if (_stops.isNotEmpty) {
      final stops = _stops.values.toList(growable: false);
      // Cleared first: a stop callback must not be called twice, and it may
      // unregister its owner while it runs.
      _stops.clear();
      final previous = _stopping;
      late final Future<void> future;
      future =
          Future.wait<void>(<Future<void>>[
            ?previous,
            for (final stop in stops) _run(stop),
          ]).then<void>((_) {}).whenComplete(() {
            if (identical(_stopping, future)) _stopping = null;
          });
      _stopping = future;
    }
    return _stopping ?? Future<void>.value();
  }

  Future<void> _run(Future<void> Function() stop) async {
    try {
      await stop();
    } catch (e) {
      VeLog.w(_kTag, 'Stopping a preview player failed', e);
    }
  }

  /// Forgets everything, for tests.
  void resetForTesting() {
    _stops.clear();
    _stopping = null;
  }
}
