import 'dart:async';

import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/audio_recording_quality.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/camera/active_recording_registry.dart';
import 'package:vaultexplorer/features/camera/audio_part_save.dart';
import 'package:vaultexplorer/features/camera/background/background_capture_host.dart';
import 'package:vaultexplorer/features/camera/camera_vault_service.dart';
import 'package:vaultexplorer/features/camera/vault_audio_recorder_controller.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

const String _tag = 'BackgroundAudioRecording';

/// Anything shorter than this is treated as an accidental tap, same as the
/// capture screen.
const int _minRecordingMs = 500;

/// How often finished parts of a segmented recording are collected and saved.
const Duration _segmentPollInterval = Duration(seconds: 3);

enum _Phase { running, awaitingReview, handedBack, finished }

/// What a capture screen gets back when it takes over a
/// [BackgroundAudioRecording].
class AudioRecordingHandback {
  const AudioRecordingHandback({
    required this.isRecording,
    required this.isPaused,
    required this.clock,
    required this.startedAt,
    required this.quality,
    required this.segmented,
    required this.segmentGroupStart,
    required this.segmentIndex,
    required this.firstSegmentName,
    required this.unsavedSegments,
    required this.unsavedNotEnoughSpace,
    required this.recordedLevels,
    this.reviewPath,
    this.reviewDurationMs = 0,
  });

  /// True while the recording is still running. When false the recording has
  /// ended and either [reviewPath] (one take) or [unsavedSegments] (parts of a
  /// segmented take) is waiting for the person to decide.
  final bool isRecording;
  final bool isPaused;

  /// The recording's stopwatch, still counting if it was running.
  final Stopwatch clock;
  final DateTime? startedAt;
  final AudioRecordingQuality? quality;

  final bool segmented;
  final DateTime? segmentGroupStart;
  final int segmentIndex;
  final String? firstSegmentName;

  /// Parts that closed but could not be saved, oldest first.
  final List<AudioSegment> unsavedSegments;

  /// Why the last part could not be saved: the vault is full (true) or the
  /// write failed (false). Only meaningful when [unsavedSegments] is not empty.
  final bool unsavedNotEnoughSpace;

  /// The level meter's history, for the review waveform.
  final List<double> recordedLevels;

  /// A finished single take that could not be saved, as a plaintext temp file.
  final String? reviewPath;
  final int reviewDurationMs;
}

/// An audio recording that carries on without its capture screen.
///
/// The recording itself lives natively (`VaultAudioRecorder`) and the Dart
/// recorder controller is a stateless wrapper over it, so what has to survive
/// is the bookkeeping around it: the stopwatch, the segment numbering, the
/// polling that saves finished parts, and the holds that keep the vault from
/// locking. See [BackgroundVideoRecording] for the same idea on the camera
/// side.
///
/// Stopping from here saves straight into the vault with no review. A take that
/// cannot be saved (no room, a failed write) goes back to the capture screen
/// intact, so it can be reviewed, retried or discarded there.
class BackgroundAudioRecording extends BackgroundCaptureSession {
  BackgroundAudioRecording({
    required this.recorder,
    required this.container,
    required this.targetDirPath,
    required this.vaultService,
    required this.fileIo,
    required this.engineEvents,
    required this.registry,
    required this.sessionLock,
    required this.dashboard,
    required this.opService,
    required this.l10n,
    required this.clock,
    required this.startedAt,
    required this.quality,
    required bool paused,
    required this.segmented,
    required this.segmentGroupStart,
    required int segmentIndex,
    required String? firstSegmentName,
    required List<AudioSegment> unsavedSegments,
    required List<double> recordedLevels,
  }) : _paused = paused,
       _segmentIndex = segmentIndex,
       _firstSegmentName = firstSegmentName,
       _unsaved = List<AudioSegment>.of(unsavedSegments),
       _recordedLevels = recordedLevels;

  final VaultAudioRecorderController recorder;
  @override
  final MountedContainer container;
  @override
  final String targetDirPath;

  final CameraVaultService vaultService;
  final VaultFileIoApi fileIo;
  final VaultEngineEvents engineEvents;
  final ActiveRecordingRegistry registry;
  final SessionLockController sessionLock;
  final VaultDashboardController dashboard;
  final FileOperationService opService;

  /// Captured when the screen let go; a session has no `BuildContext`.
  final AppLocalizations l10n;

  final Stopwatch clock;
  final DateTime? startedAt;
  final AudioRecordingQuality? quality;
  final bool segmented;
  final DateTime? segmentGroupStart;

  bool _paused;
  int _segmentIndex;
  String? _firstSegmentName;
  final List<AudioSegment> _unsaved;
  final List<double> _recordedLevels;
  bool _lastFailureNotEnoughSpace = false;

  _Phase _phase = _Phase.running;
  bool _stopRequested = false;
  bool _busy = false;
  bool _holdingResources = false;
  Future<void>? _stopFuture;
  Future<void> _segmentChain = Future<void>.value();
  Timer? _segmentTimer;

  String? _reviewPath;
  int _reviewDurationMs = 0;

  @override
  BackgroundCaptureKind get kind => BackgroundCaptureKind.audio;

  @override
  Duration get elapsed => clock.elapsed;

  @override
  bool get isPaused => _paused;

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
    unawaited(fileIo.setKeepScreenOn(false));
    engineEvents.addBackgroundRecordingStopRequestedListener(
      _onStopRequestedFromNotification,
    );
    engineEvents.addContainerLockedListener(_onContainerLocked);
    if (segmented) {
      _segmentTimer = Timer.periodic(
        _segmentPollInterval,
        (_) => unawaited(_collectSegments()),
      );
    }
    BackgroundCaptureHost.instance.adopt(this);
  }

  void _detach() {
    _segmentTimer?.cancel();
    _segmentTimer = null;
    engineEvents.removeBackgroundRecordingStopRequestedListener(
      _onStopRequestedFromNotification,
    );
    engineEvents.removeContainerLockedListener(_onContainerLocked);
  }

  /// The person is back on the capture screen: gives the recording to it.
  Future<AudioRecordingHandback> takeBack() async {
    final wasRunning = _phase == _Phase.running;
    _phase = _Phase.handedBack;
    _detach();
    BackgroundCaptureHost.instance.release(this);
    // A part being saved in the instant the person returned must finish first,
    // so two owners never number parts at once.
    await _segmentChain;
    if (wasRunning) _holdingResources = false;
    notifyListeners();
    return AudioRecordingHandback(
      isRecording: wasRunning,
      isPaused: _paused,
      clock: clock,
      startedAt: startedAt,
      quality: quality,
      segmented: segmented,
      segmentGroupStart: segmentGroupStart,
      segmentIndex: _segmentIndex,
      firstSegmentName: _firstSegmentName,
      unsavedSegments: List<AudioSegment>.of(_unsaved),
      unsavedNotEnoughSpace: _lastFailureNotEnoughSpace,
      recordedLevels: _recordedLevels,
      reviewPath: _reviewPath,
      reviewDurationMs: _reviewDurationMs,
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

  // --- Pause ----------------------------------------------------------------

  @override
  Future<void> togglePause() async {
    if (_phase != _Phase.running || _stopRequested || _busy) return;
    _busy = true;
    try {
      if (_paused) {
        if (await recorder.resume() && _phase == _Phase.running) {
          clock.start();
          _paused = false;
          notifyListeners();
        }
      } else {
        if (await recorder.pause() && _phase == _Phase.running) {
          clock.stop();
          _paused = true;
          notifyListeners();
        }
      }
    } catch (e) {
      VeLog.w(_tag, 'pause or resume failed', e);
    } finally {
      _busy = false;
    }
  }

  // --- Segments -------------------------------------------------------------

  /// Picks up the parts the recorder has closed and saves them. Safe to call
  /// at any time; calls queue up and run one after another.
  Future<void> _collectSegments() => _runSegmentSave(null);

  /// Runs one save pass: first anything still unsaved from before, then
  /// [extra], or, with null, whatever the recorder has closed since last time.
  Future<void> _runSegmentSave(List<AudioSegment>? extra) {
    final next = _segmentChain
        .then((_) async {
          final fresh = extra ?? await recorder.takeSegments();
          _unsaved.addAll(fresh);
          while (_unsaved.isNotEmpty) {
            if (!await _saveSegment(_unsaved.first)) break;
            _unsaved.removeAt(0);
          }
        })
        .catchError((Object e) {
          VeLog.w(_tag, 'saving segments failed', e);
        });
    _segmentChain = next;
    return next;
  }

  Future<bool> _saveSegment(AudioSegment part) async {
    final index = _segmentIndex + 1;
    final name = vaultService.segmentName(
      prefix: 'AUD_',
      ext: '.m4a',
      groupStart: segmentGroupStart ?? startedAt ?? DateTime.now(),
      index: index,
    );
    final result = await saveAudioPart(
      container: container,
      vaultService: vaultService,
      fileIo: fileIo,
      recorder: recorder,
      path: part.path,
      name: name,
    );
    switch (result) {
      case AudioPartSaveResult.saved:
        _segmentIndex = index;
        _firstSegmentName ??= name;
        return true;
      case AudioPartSaveResult.notEnoughSpace:
        _noteSegmentFailure(notEnoughSpace: true);
        return false;
      case AudioPartSaveResult.failed:
        _noteSegmentFailure(notEnoughSpace: false);
        return false;
    }
  }

  /// A part could not be saved while recording continues: tell the person once
  /// and stop, since every further part would most likely fail the same way.
  /// The unsaved parts are kept and offered again on the capture screen.
  void _noteSegmentFailure({required bool notEnoughSpace}) {
    _lastFailureNotEnoughSpace = notEnoughSpace;
    if (_phase != _Phase.running || _stopRequested) return;
    BackgroundCaptureHost.instance.showMessage(
      notEnoughSpace
          ? l10n.cameraNotEnoughVaultSpaceMessage
          : l10n.cameraCouldNotSaveRecordingMessage,
      error: true,
    );
    unawaited(stopAndSave());
  }

  void _wipeUnsaved() {
    for (final part in _unsaved) {
      unawaited(recorder.discard(part.path));
    }
    _unsaved.clear();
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
    _segmentTimer?.cancel();
    clock.stop();

    var res = const AudioRecordingResult(success: false);
    try {
      res = await recorder.stop();
    } catch (e) {
      VeLog.w(_tag, 'stop failed', e);
      res = AudioRecordingResult(success: false, error: '$e');
    }

    try {
      if (segmented) {
        await _finishSegmented(res, forLock: forLock);
      } else {
        await _finishSingle(res, forLock: forLock);
      }
    } catch (e) {
      VeLog.w(_tag, 'finishing the background recording failed', e);
      if (_phase == _Phase.running) await _finish();
    }
  }

  Future<void> _finishSingle(
    AudioRecordingResult res, {
    required bool forLock,
  }) async {
    final path = res.path;
    if (!res.success || path == null) {
      if (!forLock) {
        BackgroundCaptureHost.instance.showMessage(
          l10n.cameraRecordingFailedWithReasonMessage(res.error ?? ''),
          error: true,
        );
      }
      await _finish();
      return;
    }
    if (res.durationMs < _minRecordingMs) {
      await recorder.discard(path);
      if (!forLock) {
        BackgroundCaptureHost.instance.showMessage(
          l10n.cameraRecordingTooShortMessage,
          error: true,
        );
      }
      await _finish();
      return;
    }

    final name = await vaultService.nextAvailableAudioName(at: startedAt);
    final result = await saveAudioPart(
      container: container,
      vaultService: vaultService,
      fileIo: fileIo,
      recorder: recorder,
      path: path,
      name: name,
    );
    if (result == AudioPartSaveResult.saved) {
      opService.notifyVolumeContentChanged(container.volId);
      if (!forLock) {
        BackgroundCaptureHost.instance.showMessage(l10n.audioCapturedEncrypted);
      }
      await _finish();
      return;
    }

    // Could not be saved. With a person to ask, the take goes back to the
    // capture screen intact; at a lock there is nobody, and plaintext must not
    // outlive the recording.
    if (forLock) {
      await recorder.discard(path);
      await _finish();
      return;
    }
    BackgroundCaptureHost.instance.showMessage(
      result == AudioPartSaveResult.notEnoughSpace
          ? l10n.cameraNotEnoughVaultSpaceMessage
          : l10n.cameraCouldNotSaveRecordingMessage,
      error: true,
    );
    _reviewPath = path;
    _reviewDurationMs = res.durationMs;
    await _awaitReview();
  }

  Future<void> _finishSegmented(
    AudioRecordingResult res, {
    required bool forLock,
  }) async {
    _segmentTimer?.cancel();
    if (!res.success) {
      // Nothing was ever closed, so there is nothing to keep -- but parts that
      // closed earlier may still be waiting to be saved.
      await _runSegmentSave(const []);
      await _finishSegmentedOutcome(forLock: forLock, failedError: res.error);
      return;
    }
    final parts = <AudioSegment>[
      ...res.segments,
      if (res.path != null)
        AudioSegment(path: res.path!, durationMs: res.durationMs),
    ];
    if (parts.isEmpty && _segmentIndex == 0 && _unsaved.isEmpty) {
      if (!forLock) {
        BackgroundCaptureHost.instance.showMessage(
          l10n.cameraRecordingTooShortMessage,
          error: true,
        );
      }
      await _finish();
      return;
    }
    await _runSegmentSave(parts);
    await _finishSegmentedOutcome(forLock: forLock);
  }

  Future<void> _finishSegmentedOutcome({
    required bool forLock,
    String? failedError,
  }) async {
    if (_unsaved.isNotEmpty && !forLock) {
      await _awaitReview();
      return;
    }
    _wipeUnsaved();
    if (_segmentIndex > 0) {
      opService.notifyVolumeContentChanged(container.volId);
      if (!forLock) {
        BackgroundCaptureHost.instance.showMessage(l10n.audioCapturedEncrypted);
      }
    } else if (failedError != null && !forLock) {
      BackgroundCaptureHost.instance.showMessage(
        l10n.cameraRecordingFailedWithReasonMessage(failedError),
        error: true,
      );
    }
    await _finish();
  }

  // --- Ending ---------------------------------------------------------------

  /// Stopped with something to decide: lets go of the holds (the recording is
  /// over) and brings the capture screen back to show it.
  Future<void> _awaitReview() async {
    _teardown();
    _phase = _Phase.awaitingReview;
    notifyListeners();
    BackgroundCaptureHost.instance.reopen();
  }

  Future<void> _finish() async {
    _teardown();
    _phase = _Phase.finished;
    BackgroundCaptureHost.instance.finish(this);
    notifyListeners();
  }

  /// Stops the recording and throws away what it recorded.
  @override
  Future<void> abort() async {
    if (_phase == _Phase.handedBack || _phase == _Phase.finished) return;
    _stopRequested = true;
    _segmentTimer?.cancel();
    clock.stop();
    try {
      await recorder.cancel();
      final review = _reviewPath;
      if (review != null) await recorder.discard(review);
    } catch (e) {
      VeLog.w(_tag, 'abort failed', e);
    }
    _reviewPath = null;
    _wipeUnsaved();
    await _finish();
  }

  /// Gives back everything the recording held: the recording service, the
  /// vault auto-lock pause and the lock-time stop callback.
  void _teardown() {
    _detach();
    if (!_holdingResources) return;
    _holdingResources = false;
    registry.unregister(container.uri);
    unawaited(fileIo.setKeepScreenOn(false));
    unawaited(fileIo.stopBackgroundRecording());
    dashboard.resumeAutoCloseAfterActivity(container.volId);
    sessionLock.resumeVaultAutoLock();
  }
}
