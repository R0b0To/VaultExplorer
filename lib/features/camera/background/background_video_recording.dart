import 'dart:async';
import 'dart:typed_data';

import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart'
    show logSwallowed;
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/camera/active_recording_registry.dart';
import 'package:vaultexplorer/features/camera/background/background_capture_host.dart';
import 'package:vaultexplorer/features/camera/background/recording_clock.dart';
import 'package:vaultexplorer/features/camera/background_video_save.dart';
import 'package:vaultexplorer/features/camera/camera_capture_session_controller.dart';
import 'package:vaultexplorer/features/camera/camera_media_review_view.dart';
import 'package:vaultexplorer/features/camera/camera_vault_service.dart';
import 'package:vaultexplorer/features/camera/vault_camera_controller.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

const String _tag = 'BackgroundVideoRecording';

/// Anything shorter than this is treated as an accidental tap, same as the
/// capture screen.
const int _minRecordingMs = 500;

/// Longest a lock waits for the video it just stopped to land in the vault.
const Duration _lockSaveTimeout = Duration(minutes: 30);

/// What [VaultCameraController.stopVideoRecordingForReview] reports.
typedef _StopResult = ({
  bool success,
  String? videoPath,
  int durationMs,
  Uint8List? thumbnail,
  String? error,
});

enum _Phase {
  /// Recording (or paused) with no screen.
  running,

  /// Stopped, with something the person has to decide about. It waits for the
  /// capture screen to take it back (see [BackgroundVideoRecording.takeBack]).
  awaitingReview,

  /// Gave the recording back to a capture screen.
  handedBack,

  /// Saved or discarded; nothing left to do.
  finished,
}

/// What a capture screen gets back when it takes over a
/// [BackgroundVideoRecording]. Everything is plain data: the screen puts it
/// back into its own fields and carries on as if it had never left.
class VideoRecordingHandback {
  const VideoRecordingHandback({
    required this.controller,
    required this.cameraState,
    required this.clock,
    required this.capturedMedia,
    required this.backgroundSaves,
    required this.firstSavedName,
    required this.hasSavedVideo,
    required this.segmented,
    required this.segmentGroupStart,
    required this.segmentIndex,
    required this.segmentSpaceWarned,
    required this.snapshotAvailable,
    required this.snapshotCount,
  });

  /// The live camera, while the recording is still running; null when the
  /// recording has ended and only [capturedMedia] is left to review (the
  /// screen then opens the camera afresh).
  final VaultCameraController? controller;

  /// What the screen's session state looked like when it let go, to put back.
  final CameraCaptureSessionState cameraState;

  /// Where the recording's clock stands.
  final RecordingClockState clock;

  /// Photos taken during the recording, and videos that could not be saved.
  final List<CapturedMediaItem> capturedMedia;

  /// Video saves already handed to the file-operation system.
  final List<FileOperation> backgroundSaves;
  final String? firstSavedName;
  final bool hasSavedVideo;

  final bool segmented;
  final DateTime? segmentGroupStart;
  final int segmentIndex;
  final bool segmentSpaceWarned;

  final bool snapshotAvailable;
  final int snapshotCount;

  /// True while the recording is still running.
  bool get isRecording => controller != null;
}

/// A video recording that carries on without its capture screen.
///
/// Created by [CameraCaptureScreen] when the person leaves it mid-recording.
/// The native camera session lives in the activity's camera plugin and does
/// not depend on any screen, so all that has to survive is the Dart side: the
/// [VaultCameraController] (kept open), the clock, the part bookkeeping of a
/// segmented recording, and the holds that keep the vault from locking and the
/// process from being suspended. This class owns those until the recording is
/// stopped or the screen takes it back.
///
/// While it runs, the preview texture simply has no widget showing it; the
/// recording does not need the preview.
///
/// Stopping from here saves the video straight into the vault, with no review
/// (the person asked to stop from a small bar, not from the camera). Anything
/// that needs a decision first -- photos taken during the recording, a vault
/// without room -- goes back to the capture screen instead, intact.
class BackgroundVideoRecording extends BackgroundCaptureSession {
  BackgroundVideoRecording({
    required this.controller,
    required this.container,
    required this.targetDirPath,
    required this.vaultService,
    required this.fileIoApi,
    required this.engineEvents,
    required this.registry,
    required this.sessionLock,
    required this.dashboard,
    required this.opService,
    required this.l10n,
    required this.cameraState,
    required RecordingClockState clock,
    required List<CapturedMediaItem> capturedMedia,
    required List<FileOperation> backgroundSaves,
    required this.snapshotAvailable,
    required this.snapshotCount,
    required this.segmented,
    required this.segmentGroupStart,
    required int segmentIndex,
    required bool segmentSpaceWarned,
    required String? firstSavedName,
    required bool hasSavedVideo,
  }) : _clock = RecordingClock(clock),
       _tray = List<CapturedMediaItem>.of(capturedMedia),
       _saves = List<FileOperation>.of(backgroundSaves),
       _segmentIndex = segmentIndex,
       _segmentSpaceWarned = segmentSpaceWarned,
       _firstSavedName = firstSavedName,
       _hasSavedVideo = hasSavedVideo;

  final VaultCameraController controller;
  @override
  final MountedContainer container;
  @override
  final String targetDirPath;

  final CameraVaultService vaultService;
  final VaultFileIoApi fileIoApi;
  final VaultEngineEvents engineEvents;
  final ActiveRecordingRegistry registry;
  final SessionLockController sessionLock;
  final VaultDashboardController dashboard;
  final FileOperationService opService;

  /// Captured when the screen let go. Messages are shown from here because a
  /// session has no `BuildContext`.
  final AppLocalizations l10n;

  final CameraCaptureSessionState cameraState;
  final bool snapshotAvailable;
  final int snapshotCount;
  final bool segmented;
  final DateTime? segmentGroupStart;

  final RecordingClock _clock;
  final List<CapturedMediaItem> _tray;
  final List<FileOperation> _saves;
  int _segmentIndex;
  bool _segmentSpaceWarned;
  String? _firstSavedName;
  bool _hasSavedVideo;

  _Phase _phase = _Phase.running;
  bool _stopRequested = false;
  bool _togglingPause = false;
  bool _holdingResources = false;
  Future<void>? _stopFuture;
  Future<void> _segmentChain = Future<void>.value();
  StreamSubscription<Map<String, dynamic>>? _eventSubscription;

  @override
  BackgroundCaptureKind get kind => BackgroundCaptureKind.video;

  @override
  Duration get elapsed => _clock.elapsed;

  @override
  bool get isPaused => _clock.isPaused;

  @override
  bool get isStopping => _stopRequested && _phase == _Phase.running;

  @override
  bool get needsReview => _phase == _Phase.awaitingReview;

  // --- Taking over ----------------------------------------------------------

  /// Starts looking after the recording. The caller (the screen) has just
  /// transferred ownership of the holds it took when the recording started:
  /// the auto-lock pause, the recording service and the lock-time stop
  /// callback. This session releases them when it is done.
  void attach() {
    _holdingResources = true;
    registry.register(container.uri, stopForLock);
    // The screen was kept on for the recording; with no screen to look at, the
    // device may sleep as usual. Recording carries on (the recording service
    // holds the camera and a wake lock).
    unawaited(fileIoApi.setKeepScreenOn(false));
    engineEvents.addBackgroundRecordingStopRequestedListener(
      _onStopRequestedFromNotification,
    );
    engineEvents.addContainerLockedListener(_onContainerLocked);
    _eventSubscription = controller.events.listen(_onCameraEvent);
    BackgroundCaptureHost.instance.adopt(this);
  }

  void _detach() {
    engineEvents.removeBackgroundRecordingStopRequestedListener(
      _onStopRequestedFromNotification,
    );
    engineEvents.removeContainerLockedListener(_onContainerLocked);
    unawaited(_eventSubscription?.cancel());
    _eventSubscription = null;
  }

  /// The person is back on the capture screen: gives the recording to it.
  ///
  /// While the recording runs this hands over the live camera and the holds
  /// (nothing is released, so the vault never gets a chance to lock in
  /// between). After a stop that needs review it hands over what is waiting.
  Future<VideoRecordingHandback> takeBack() async {
    final wasRunning = _phase == _Phase.running;
    _phase = _Phase.handedBack;
    _detach();
    BackgroundCaptureHost.instance.release(this);
    // A part saved in the instant the person returned must finish first, so
    // two owners never number parts at once.
    await _segmentChain;
    if (wasRunning) {
      // Ownership of the holds moves with the recording.
      _holdingResources = false;
    }
    notifyListeners();
    return VideoRecordingHandback(
      controller: wasRunning ? controller : null,
      cameraState: cameraState,
      clock: _clock.state,
      capturedMedia: List<CapturedMediaItem>.of(_tray),
      backgroundSaves: List<FileOperation>.of(_saves),
      firstSavedName: _firstSavedName,
      hasSavedVideo: _hasSavedVideo,
      segmented: segmented,
      segmentGroupStart: segmentGroupStart,
      segmentIndex: _segmentIndex,
      segmentSpaceWarned: _segmentSpaceWarned,
      snapshotAvailable: snapshotAvailable,
      snapshotCount: snapshotCount,
    );
  }

  // --- Events ---------------------------------------------------------------

  void _onStopRequestedFromNotification(int volId) {
    if (volId != container.volId || _phase != _Phase.running) return;
    unawaited(stopAndSave());
  }

  void _onContainerLocked(int volId) {
    if (volId != container.volId) return;
    if (_phase != _Phase.running && _phase != _Phase.awaitingReview) return;
    // The vault went away without going through lockContainer (which would
    // have saved first): there is nowhere to save to.
    unawaited(abort());
  }

  void _onCameraEvent(Map<String, dynamic> event) {
    if (_phase != _Phase.running) return;
    final name = event['event'];
    if (name == 'video_segment') {
      if (segmented) unawaited(_collectSegments());
    } else if (name == 'error') {
      // The camera went away (disconnected, taken by another app). Keep what
      // exists rather than leaving a recording bar for something that is gone.
      VeLog.w(_tag, 'camera error while recording in the background: $event');
      unawaited(stopAndSave());
    }
  }

  // --- Pause ----------------------------------------------------------------

  @override
  Future<void> togglePause() async {
    if (_phase != _Phase.running || _stopRequested || _togglingPause) return;
    _togglingPause = true;
    final pausing = !_clock.isPaused;
    try {
      final result = pausing
          ? await controller.pauseVideoRecording()
          : await controller.resumeVideoRecording();
      // The recording may have ended while the call was in flight.
      if (_phase != _Phase.running || _stopRequested) return;
      if (!result.success) {
        BackgroundCaptureHost.instance.showMessage(
          l10n.cameraPauseFailedMessage,
          error: true,
        );
        return;
      }
      if (pausing) {
        _clock.pause();
      } else {
        _clock.resume();
      }
      notifyListeners();
    } catch (e) {
      logSwallowed('bgVideoTogglePause', e);
      if (_phase == _Phase.running) {
        BackgroundCaptureHost.instance.showMessage(
          l10n.cameraPauseFailedMessage,
          error: true,
        );
      }
    } finally {
      _togglingPause = false;
    }
  }

  // --- Stopping -------------------------------------------------------------

  @override
  Future<void> stopAndSave() => _stop(forLock: false);

  @override
  Future<void> stopForLock() => _stop(forLock: true);

  Future<void> _stop({required bool forLock}) {
    if (_phase == _Phase.handedBack || _phase == _Phase.finished) {
      return Future<void>.value();
    }
    // A second request (the notification, then a lock) joins the stop that is
    // already running rather than racing it.
    return _stopFuture ??= _runStop(forLock: forLock);
  }

  Future<void> _runStop({required bool forLock}) async {
    _stopRequested = true;
    notifyListeners();
    final recordedMs = _clock.elapsed.inMilliseconds;

    _StopResult result = (
      success: false,
      videoPath: null,
      durationMs: 0,
      thumbnail: null,
      error: null,
    );
    try {
      result = await controller.stopVideoRecordingForReview();
    } catch (e) {
      logSwallowed('bgVideoStop', e);
    }

    var tooShort = false;
    try {
      if (segmented) {
        // Parts that closed since the last pickup, then the last one. There is
        // no review: only a part that cannot be saved is kept.
        await _collectSegments();
        final path = result.videoPath;
        if (result.success && path != null) {
          await _handOffSegment(path, result.durationMs);
        } else if (path != null) {
          await controller.discardVideo(path);
        }
        tooShort = _segmentIndex == 0 && _tray.isEmpty;
      } else {
        final path = result.videoPath;
        if (recordedMs < _minRecordingMs || !result.success || path == null) {
          if (path != null) await controller.discardVideo(path);
          tooShort = true;
        } else {
          final item = CapturedMediaItem.video(
            videoPath: path,
            videoDurationMs: result.durationMs,
            thumbnailBytes: result.thumbnail ?? Uint8List(0),
          );
          // Photos taken during the recording are waiting to be looked at: the
          // video joins them, and the person decides on the capture screen.
          if (_tray.isNotEmpty || !await _saveVideo(item)) {
            _tray.add(item);
          }
        }
      }
    } catch (e) {
      VeLog.w(_tag, 'stopping the background recording failed', e);
      logSwallowed('bgVideoStopSave', e);
    }

    if (_tray.isNotEmpty) {
      if (forLock) {
        // The vault is about to lock: nobody can review, and plaintext must not
        // outlive the recording.
        await _discardTray();
      } else {
        await _awaitReview();
        return;
      }
    }

    if (tooShort) {
      BackgroundCaptureHost.instance.showMessage(
        l10n.cameraRecordingTooShortMessage,
        error: true,
      );
    } else if (!forLock && _saves.isNotEmpty) {
      BackgroundCaptureHost.instance.showMessage(l10n.savingLabel);
    }
    if (forLock) await _waitForSaves();
    await _finish();
  }

  /// Hands a finished video to a background save. False when the vault has no
  /// room for it: the caller keeps it for review.
  Future<bool> _saveVideo(CapturedMediaItem item) async {
    final path = item.videoPath!;
    final bytes = await vaultService.localFileSize(path) ?? 0;
    if (bytes > 0 && !await vaultService.hasEnoughSpaceFor(bytes)) return false;
    final reserved = <String>{
      for (final e in opService.getActivePlaceholders(
        container.volId,
        targetDirPath,
      ))
        e.name,
    };
    final name = await vaultService.nextAvailableName(
      isPhoto: false,
      reserved: reserved,
    );
    _saves.add(_enqueue(item, name, bytes));
    _firstSavedName ??= name;
    _hasSavedVideo = true;
    return true;
  }

  FileOperation _enqueue(CapturedMediaItem item, String name, int bytes) {
    return enqueueBackgroundVideoSave(
      opSvc: opService,
      container: container,
      targetDirPath: targetDirPath,
      vaultService: vaultService,
      fileIoApi: fileIoApi,
      sessionLock: sessionLock,
      dashboard: dashboard,
      l10n: l10n,
      videoPath: item.videoPath!,
      trimStartMs: item.trimStartMs,
      trimEndMs: item.trimEndMs,
      durationMs: item.videoDurationMs,
      name: name,
      virtualPath: vaultService.buildVirtualPath(name),
      estimatedBytes: bytes,
    );
  }

  // --- Segmented recording ----------------------------------------------------

  /// Picks up every part the recorder has closed and hands each to a
  /// background save. Safe to call at any time; calls queue and run in turn.
  Future<void> _collectSegments() {
    final next = _segmentChain
        .then((_) async {
          final parts = await controller.takeVideoSegments();
          for (final part in parts) {
            await _handOffSegment(part.path, part.durationMs);
          }
        })
        .catchError((Object e) {
          logSwallowed('bgCollectVideoSegments', e);
        });
    _segmentChain = next;
    return next;
  }

  /// Hands one finished part to a background save under the next part name.
  /// A part the vault has no room for is kept (nothing is lost) and the
  /// recording stops, since every further part would fail the same way.
  Future<bool> _handOffSegment(String path, int durationMs) async {
    final item = CapturedMediaItem.video(
      videoPath: path,
      videoDurationMs: durationMs,
      thumbnailBytes: Uint8List(0),
    );
    final bytes = await vaultService.localFileSize(path) ?? 0;
    if (bytes > 0 && !await vaultService.hasEnoughSpaceFor(bytes)) {
      _keepForReview(item);
      return false;
    }
    final index = ++_segmentIndex;
    final name = vaultService.segmentName(
      prefix: 'VID_',
      ext: '.mp4',
      groupStart: segmentGroupStart ?? DateTime.now(),
      index: index,
    );
    _saves.add(_enqueue(item, name, bytes));
    _firstSavedName ??= name;
    _hasSavedVideo = true;
    return true;
  }

  void _keepForReview(CapturedMediaItem item) {
    _tray.add(item);
    if (!_segmentSpaceWarned) {
      _segmentSpaceWarned = true;
      BackgroundCaptureHost.instance.showMessage(
        l10n.cameraSegmentSpaceMessage,
        error: true,
      );
    }
    if (_phase == _Phase.running && !_stopRequested) {
      unawaited(stopAndSave());
    }
  }

  // --- Ending ---------------------------------------------------------------

  /// Stopped with something to decide: lets go of the camera and the holds
  /// (the recording is over) and brings the capture screen back to show it.
  Future<void> _awaitReview() async {
    await _teardown();
    _phase = _Phase.awaitingReview;
    notifyListeners();
    BackgroundCaptureHost.instance.reopen();
  }

  Future<void> _finish() async {
    await _teardown();
    _phase = _Phase.finished;
    BackgroundCaptureHost.followSaves(_saves, opService);
    BackgroundCaptureHost.instance.finish(this);
    notifyListeners();
  }

  /// Stops the recording and throws away what it recorded.
  @override
  Future<void> abort() async {
    if (_phase == _Phase.handedBack || _phase == _Phase.finished) return;
    _stopRequested = true;
    try {
      final result = await controller.stopVideoRecordingForReview();
      final path = result.videoPath;
      if (path != null) await controller.discardVideo(path);
      for (final part in await controller.takeVideoSegments()) {
        await controller.discardVideo(part.path);
      }
    } catch (e) {
      logSwallowed('bgVideoAbort', e);
    }
    await _discardTray();
    await _finish();
  }

  Future<void> _discardTray() async {
    for (final item in _tray) {
      final path = item.videoPath;
      if (item.isVideo && path != null) await controller.discardVideo(path);
    }
    _tray.clear();
  }

  /// Gives back everything the recording held: the camera, the recording
  /// service, the vault auto-lock pause and the lock-time stop callback.
  Future<void> _teardown() async {
    _detach();
    if (_holdingResources) {
      _holdingResources = false;
      registry.unregister(container.uri);
      unawaited(fileIoApi.stopBackgroundRecording());
      dashboard.resumeAutoCloseAfterActivity(container.volId);
      sessionLock.resumeVaultAutoLock();
    }
    try {
      await controller.dispose();
    } catch (e) {
      logSwallowed('bgVideoControllerDispose', e);
    }
  }

  /// Completes once every video save of this recording has ended, so a lock
  /// that is waiting for the recording does not unmount the vault mid-write.
  Future<void> _waitForSaves() async {
    final pending = <Future<void>>[];
    for (final op in _saves) {
      if (op.status != FileOperationStatus.pending &&
          op.status != FileOperationStatus.running) {
        continue;
      }
      final done = Completer<void>();
      void listener() {
        if (op.status == FileOperationStatus.pending ||
            op.status == FileOperationStatus.running) {
          return;
        }
        op.removeListener(listener);
        if (!done.isCompleted) done.complete();
      }

      op.addListener(listener);
      pending.add(done.future);
    }
    if (pending.isEmpty) return;
    await Future.wait(pending)
        .timeout(_lockSaveTimeout, onTimeout: () => <void>[]);
  }
}
