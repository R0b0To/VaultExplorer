import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/features/browser/viewer/panorama/device_orientation_sensor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/core/locking/active_recording_registry.dart';
import 'background/background_video_recording.dart';
import 'background_video_save.dart';
import 'camera_vault_service.dart';
import 'camera_capture_controls_controller.dart';
import 'camera_capture_lock_controller.dart';
import 'camera_capture_session_controller.dart';
import 'camera_ui_components.dart';
import 'capture_screen_mixin.dart';
import 'camera_media_review_view.dart';
import 'scan/document_quad_overlay.dart';
import 'scan/document_scan_api.dart';
import 'scan/document_scan_editor_screen.dart';
import 'scan/scan_geometry.dart';
import 'panorama/panorama_capture_controller.dart';
import 'panorama/panorama_capture_overlay.dart';
import 'panorama/panorama_channel.dart';
import 'qr/qr_actions.dart';
import 'qr/qr_detection.dart';
import 'qr/qr_payload.dart';
import 'qr/qr_result_card.dart';
import 'vault_camera_controller.dart';

/// What [CameraCaptureScreen] pops with after a successful save.
///
/// Photos are written before the screen closes. Videos are not: they are
/// handed to the file-operation system and keep saving after the screen is
/// gone, so a long recording never holds the user on the capture screen.
/// [backgroundSaves] holds those operations, for the caller to watch.
typedef CameraCaptureResult = ({
  String savedName,
  bool isVideo,
  List<FileOperation> backgroundSaves,
});

class CameraCaptureScreen extends ConsumerStatefulWidget {
  final MountedContainer container;
  final String targetDirPath;

  /// A recording that carried on in the background after this screen was left
  /// (see [BackgroundVideoRecording]). When set, the screen takes it back
  /// instead of opening the camera afresh, so the person returns to the
  /// recording exactly where it is.
  final BackgroundVideoRecording? resumeRecording;

  const CameraCaptureScreen({
    super.key,
    required this.container,
    required this.targetDirPath,
    this.resumeRecording,
  });

  @override
  ConsumerState<CameraCaptureScreen> createState() =>
      _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends ConsumerState<CameraCaptureScreen>
    with WidgetsBindingObserver, CaptureScreenStateMixin<CameraCaptureScreen> {
  @override
  String get captureControlsKey => _captureControlsKey;

  @override
  String get captureLogTag => 'CameraCaptureScreen';

  @override
  void enterReviewing() {
    _isReviewingMedia = true;
  }

  late CameraVaultService _vaultService;

  late final ActiveRecordingRegistry _activeRecordingRegistry;

  /// Video saves handed to the file-operation system so far. Kept for the
  /// whole life of the screen, not per save attempt: a later attempt that
  /// fails on a photo and is retried must still report the videos that were
  /// already handed off.
  final List<FileOperation> _backgroundSaves = [];
  late final SessionLockController _sessionLockController;
  late final VaultDashboardController _dashboardController;
  bool _autoLockPausedForRecording = false;

  bool _backgroundRecordingActive = false;

  String? _firstSavedCaptureName;

  bool _hasSavedVideoCapture = false;

  bool _isReviewingMedia = false;

  bool _lockedRouteDismissalScheduled = false;

  // --- Recording that carries on without this screen -------------------------

  /// Set while the screen is taking a background recording back: the camera is
  /// not shown and the screen cannot be left until it has finished.
  bool _adopting = false;

  /// The recording was handed to a [BackgroundVideoRecording] and this screen
  /// is on its way out. [dispose] then leaves everything the recording uses
  /// (camera, holds, lock callback) to the session.
  bool _handedOff = false;

  bool _minimizing = false;

  // --- Segmented video recording ------------------------------------------
  // With a part length chosen, a recording is cut into parts that are handed
  // to a background save the moment each one closes. There is no review: the
  // user starts and stops like any recording, and only the part in progress
  // is ever at risk.

  /// True while the recording in progress is segmented.
  bool _segmentedRecording = false;

  /// Timestamp shared by the names of every part of this recording.
  DateTime? _segmentGroupStart;

  /// Number of parts handed to a background save so far.
  int _segmentIndex = 0;

  /// Shows the "vault full" message once per recording, not once per part.
  bool _segmentSpaceWarned = false;

  /// Runs part collection one at a time, so the event nudges and the final
  /// stop never overlap and parts are always numbered in order.
  Future<void> _segmentChain = Future<void>.value();

  // --- Panorama / photo sphere --------------------------------------------
  PanoramaCaptureController? _pano;
  bool _panoActive = false;

  @override
  bool get supportsPanorama => true;

  @override
  bool get capturePanoramaActive => _panoActive;

  @override
  bool get capturePanoramaRunning {
    final phase = _pano?.phase;
    return phase == PanoramaPhase.capturing || phase == PanoramaPhase.stitching;
  }

  @override
  Future<void> setPanoramaMode(bool enable) async {
    if (enable == _panoActive ||
        captureIsRecording ||
        isEncrypting ||
        captureIsCountingDown ||
        isStartingVideo) {
      return;
    }
    if (!enable) {
      await _leavePanorama();
      return;
    }
    if (!await DeviceOrientationSensor.isAvailable()) {
      if (mounted) showErrorToast(context.l10n.panoramaNoMotionSensorError);
      return;
    }
    if (captureActiveFacing == 'front') {
      if (mounted) showErrorToast(context.l10n.panoramaRearCameraRequiredError);
      return;
    }
    if (_isScanMode) await setDocumentScanMode(false);
    if (captureControls.isVideoMode) {
      await setVideoMode(false);
      if (captureControls.isVideoMode) return;
    }
    // Frames are placed using the lens' field of view, so shoot at 1x.
    if ((captureCurrentZoom - 1.0).abs() > 0.01) {
      final zoom = 1.0.clamp(captureMinZoom, captureMaxZoom).toDouble();
      captureSessionController.setZoom(zoom);
      await applyZoomLogged(cameraController, zoom, logTag: captureLogTag);
    }
    await cameraController.setPanoramaMode(true);
    if (!mounted) return;
    final tanHalfLong = await cameraController.getFieldOfView();
    final rotation = await computePreviewRotationDegrees();
    final photoAspect = _parsePhotoAspectRatio();
    final controller = PanoramaCaptureController(
      capture: _capturePanoramaFrame,
      onFeedback: HapticFeedback.lightImpact,
      onResult: _onPanoramaResult,
      onCapturingChanged: (capturing) {
        unawaited(cameraController.setPanoramaCaptureActive(capturing));
      },
    );
    await controller.open(
      fovHalfTangentLong: tanHalfLong,
      rotationDegrees: rotation,
      photoAspectRatio: photoAspect,
    );
    if (!mounted) {
      controller.dispose();
      unawaited(cameraController.setPanoramaMode(false));
      return;
    }
    setState(() {
      _pano = controller;
      _panoActive = true;
    });
  }

  double _parsePhotoAspectRatio() {
    final res = captureSession.currentPhotoResolution;
    if (res != null) {
      final parts = res.toLowerCase().split('x');
      if (parts.length == 2) {
        final w = int.tryParse(parts[0].trim());
        final h = int.tryParse(parts[1].trim());
        if (w != null && h != null && w > 0 && h > 0) {
          return w > h ? w / h : h / w;
        }
      }
    }
    return 4 / 3;
  }

  Future<void> _leavePanorama() async {
    final controller = _pano;
    if (mounted) {
      setState(() {
        _pano = null;
        _panoActive = false;
      });
    }
    unawaited(cameraController.setPanoramaCaptureActive(false));
    if (controller != null) {
      await controller.close();
      controller.dispose();
    }
    await cameraController.setPanoramaMode(false);
  }

  @override
  Future<void> takePanoramaShutter() async {
    final controller = _pano;
    if (controller == null) return;
    switch (controller.phase) {
      case PanoramaPhase.ready:
        controller.start();
      case PanoramaPhase.capturing:
        await controller.finish();
      case PanoramaPhase.stitching:
        break;
    }
  }

  Future<PanoramaShotCaptureResult> _capturePanoramaFrame(int _) async {
    if (!cameraController.isInitialized) {
      return (ok: false, pose: null, motionRad: null);
    }
    final degrees = await computePreviewRotationDegrees();
    final result = await cameraController.capturePanoramaPhoto(
      orientationDegrees: degrees,
    );
    return (
      ok: result.success,
      pose: result.pose,
      motionRad: result.motionRad,
    );
  }

  void _onPanoramaResult(PanoramaResult result) {
    if (!mounted) return;
    if (!result.success) {
      showErrorToast(
        result.error == 'too few frames'
            ? context.l10n.panoramaNotEnoughPhotosError
            : context.l10n.panoramaStitchFailedError,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final isFirstMedia = capturedMedia.isEmpty;
    setState(() {
      capturedMedia.add(
        CapturedMediaItem.photo(
          photoBytes: result.bytes!,
          thumbnailBytes: result.thumbnail!,
        ),
      );
      if (isFirstMedia && captureOpensReviewOnFirstMedia) {
        enterReviewing();
      }
    });
    scrollToEndOfTray();
  }

  // --- Document scanning --------------------------------------------------
  final _scanApi = const DocumentScanApi();

  bool _isScanMode = false;

  /// Save scanned pages as one PDF (true) or as separate images (false).
  bool _scanAsPdf = true;

  /// True from the shutter press until the editor opens.
  bool _isProcessingScan = false;

  /// Latest outline from the live detector, in the camera's natural frame.
  final ValueNotifier<ScanQuad?> _liveQuad = ValueNotifier<ScanQuad?>(null);

  Timer? _liveQuadExpiry;

  // --- QR codes -------------------------------------------------------------
  final _qr = QrDetection();

  /// Codes are only offered while the camera is plainly in photo mode.
  bool get _offersQrCodes =>
      !_isScanMode &&
      !_panoActive &&
      !_isReviewingMedia &&
      !captureControls.isVideoMode &&
      !captureIsRecording &&
      !captureIsCountingDown &&
      !isEncrypting;

  /// Tells the native analysis what to look for in the current mode.
  Future<void> _syncAnalysisMode() async {
    _qr.clear();
    await cameraController.setScanMode(
      _isScanMode || !captureControls.isVideoMode,
      kind: _isScanMode ? 'document' : 'qr',
    );
  }

  @override
  void onQrCodeEvent(String text) {
    if (!mounted || !_offersQrCodes || !_isOwnRouteCurrent) return;
    if (_qr.see(text)) unawaited(HapticFeedback.mediumImpact());
  }

  Future<void> _runQrAction(QrAction action, QrPayload payload) async {
    if (_qr.busy) return;
    final runner = QrActionRunner(
      context: context,
      ref: ref,
      container: widget.container,
      targetDirPath: widget.targetDirPath,
      vaultService: _vaultService,
    );
    final handled = await _qr.whileBusy(() => runner.run(action, payload));
    if (handled && mounted) _qr.dismiss();
  }

  Future<void> _showQrDetails(QrPayload payload) async {
    if (_qr.busy) return;
    final action = await _qr.whileBusy(() => showQrDetailsSheet(context, payload));
    if (action != null && mounted) await _runQrAction(action, payload);
  }

  Widget _buildQrResult() {
    return ValueListenableBuilder<QrPayload?>(
      valueListenable: _qr,
      builder: (context, payload, _) {
        if (payload == null || !_offersQrCodes) return const SizedBox.shrink();
        return Center(
          heightFactor: 1,
          child: QrResultCard(
            payload: payload,
            onAction: (action) => unawaited(_runQrAction(action, payload)),
            onDetails: () => unawaited(_showQrDetails(payload)),
            onDismiss: _qr.dismiss,
          ),
        );
      },
    );
  }

  static const String _captureControlsKey = 'camera_capture';

  @override
  String get captureSessionKey =>
      '${widget.container.uri}\u0000${widget.targetDirPath}';

  @override
  bool get captureIsCountingDown => captureSession.isCountingDown;

  void _onBackgroundRecordingStopRequestedEvent(int volId) {
    if (volId == widget.container.volId && captureIsRecording) {
      unawaited(stopVideoRecording());
    }
  }

  @override
  void initState() {
    super.initState();
    captureFileIoApi = ref.read(vaultFileIoApiProvider);
    captureLifecycleApi = ref.read(vaultLifecycleApiProvider);
    engineEvents = ref.read(vaultEngineEventsProvider);
    _activeRecordingRegistry = ref.read(activeRecordingRegistryProvider);
    _sessionLockController = ref.read(sessionLockControllerProvider);
    _dashboardController = ref.read(vaultDashboardControllerProvider.notifier);

    // Taking a background recording back: its live camera is reused, so it is
    // never reopened (which would end the recording). A recording that ended
    // while this screen was gone has no camera left to reuse; it only has
    // something waiting to be reviewed. Decided before takeBack() changes the
    // session's phase.
    final resumed = widget.resumeRecording;
    final resumeLive = resumed != null && !resumed.needsReview;
    final Future<VideoRecordingHandback>? handback = resumed?.takeBack();
    cameraController = resumeLive
        ? resumed.controller
        : VaultCameraController(engineEvents);

    engineEvents.addBackgroundRecordingStopRequestedListener(
      _onBackgroundRecordingStopRequestedEvent,
    );
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _vaultService = CameraVaultService(
      container: widget.container,
      targetDirPath: widget.targetDirPath,
      fileIoApi: captureFileIoApi,
      lifecycleApi: captureLifecycleApi,
    );
    WidgetsBinding.instance.addObserver(this);

    cameraEventSubscription = cameraController.events.listen(
      handleCameraEvent,
    );
    if (handback != null) {
      _adopting = true;
      unawaited(_adoptBackgroundRecording(handback, live: resumeLive));
    } else {
      initCamera();
    }
    startSensorListener();
    unawaited(refreshDisplayRotation());
  }

  @override
  void didChangeMetrics() {
    unawaited(refreshDisplayRotation());
  }

  bool get _isOwnRouteCurrent => ModalRoute.of(context)?.isCurrent ?? false;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (!_isOwnRouteCurrent) return false;
    if (_isReviewingMedia && capturedMedia.isNotEmpty) {
      return true;
    }
    if (_adopting ||
        captureIsRecording ||
        isEncrypting ||
        captureIsCountingDown ||
        pendingPhotoCount > 0) {
      return true;
    }
    if (capturedMedia.isNotEmpty) {
      return true;
    }
    return false;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {}

  @override
  void handleCancelBackGesture() {}

  @override
  void handleCommitBackGesture() {
    if (!_isOwnRouteCurrent) return;
    if (_isReviewingMedia && capturedMedia.isNotEmpty) {
      setState(() => _isReviewingMedia = false);
    } else if (captureIsRecording) {
      // Back while recording does not end the recording: it carries on in the
      // background.
      unawaited(_minimizeRecording());
    } else if (capturedMedia.isNotEmpty) {
      HapticFeedback.lightImpact();
      _backWithCapturedMedia();
    }
  }

  /// Back from the camera while photos or videos wait in the tray. Normally
  /// that discards them. With "keep shooting" on, the user may never have seen
  /// the review screen, so back opens it instead and the explicit discard
  /// stays there.
  void _backWithCapturedMedia() {
    if (captureControls.continuousCapture) {
      setState(() => _isReviewingMedia = true);
    } else {
      _discardAllMedia();
    }
  }

  /// Leaves the screen while the recording carries on in the background.
  ///
  /// The native camera session does not depend on this screen, so what has to
  /// survive is the Dart side of the recording. It moves to a
  /// [BackgroundVideoRecording] (the live camera controller, the clock, the
  /// part bookkeeping of a segmented recording, and the holds that keep the
  /// vault from locking), and the app shows a recording bar until the person
  /// comes back to it or stops it from there.
  Future<void> _minimizeRecording() async {
    if (_minimizing || _handedOff || _adopting || !captureIsRecording) return;
    if (isEncrypting || isStartingVideo) return;
    _minimizing = true;
    try {
      // Work still in flight on this screen would land on a screen that is
      // gone: a photo being taken during the recording, a pause or resume.
      var waits = 0;
      while ((pendingPhotoCount > 0 || isTogglingPause) &&
          mounted &&
          waits < 30) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        waits++;
      }
      if (!mounted || !captureIsRecording) return;
      // A part being picked up must finish first, so its number is final.
      await _segmentChain;
      if (!mounted || !captureIsRecording || isEncrypting) return;
      // A sheet or dialog may have opened over the screen meanwhile; popping
      // then would close that instead.
      if (!_isOwnRouteCurrent) return;

      final session = BackgroundVideoRecording(
        controller: cameraController,
        container: widget.container,
        targetDirPath: widget.targetDirPath,
        vaultService: _vaultService,
        fileIoApi: captureFileIoApi,
        engineEvents: engineEvents,
        registry: _activeRecordingRegistry,
        sessionLock: _sessionLockController,
        dashboard: _dashboardController,
        opService: ref.read(fileOperationServiceProvider),
        l10n: context.l10n,
        cameraState: captureSession,
        clock: exportRecordingClock(),
        capturedMedia: capturedMedia,
        backgroundSaves: _backgroundSaves,
        snapshotAvailable: captureSnapshotAvailable,
        snapshotCount: recordingSnapshotCount,
        segmented: _segmentedRecording,
        segmentGroupStart: _segmentGroupStart,
        segmentIndex: _segmentIndex,
        segmentSpaceWarned: _segmentSpaceWarned,
        firstSavedName: _firstSavedCaptureName,
        hasSavedVideo: _hasSavedVideoCapture,
      );

      // Nothing below awaits, so the recording has exactly one owner at every
      // moment. This screen stops listening first (the session listens from
      // here on), then gives up the holds it took when the recording started.
      engineEvents.removeBackgroundRecordingStopRequestedListener(
        _onBackgroundRecordingStopRequestedEvent,
      );
      unawaited(cameraEventSubscription?.cancel());
      cameraEventSubscription = null;
      timer?.cancel();
      _handedOff = true;
      _autoLockPausedForRecording = false;
      _backgroundRecordingActive = false;
      session.attach();
      Navigator.of(context).pop();
    } finally {
      _minimizing = false;
    }
  }

  /// Takes back a recording that carried on without this screen.
  ///
  /// While it is still running, the screen picks it up where it is: the same
  /// live camera, the clock, the part bookkeeping, and the holds. After a stop
  /// that needed the person's say (photos taken during the recording, a vault
  /// without room), what comes back is the media waiting to be reviewed, and
  /// the camera is opened afresh as usual.
  Future<void> _adoptBackgroundRecording(
    Future<VideoRecordingHandback> pending, {
    required bool live,
  }) async {
    VideoRecordingHandback? handback;
    try {
      handback = await pending;
    } catch (e) {
      logSwallowed('adoptBackgroundRecording', e);
    }
    if (!mounted) return;

    if (handback == null) {
      setState(() => _adopting = false);
      if (!live) await initCamera();
      return;
    }

    capturedMedia.addAll(handback.capturedMedia);
    _backgroundSaves.addAll(handback.backgroundSaves);
    _firstSavedCaptureName = handback.firstSavedName;
    _hasSavedVideoCapture = handback.hasSavedVideo;

    if (live) {
      _segmentedRecording = handback.segmented;
      _segmentGroupStart = handback.segmentGroupStart;
      _segmentIndex = handback.segmentIndex;
      _segmentSpaceWarned = handback.segmentSpaceWarned;

      captureSessionController.restore(handback.cameraState);
      importRecordingClock(
        handback.clock,
        snapshotAvailable: handback.snapshotAvailable,
        snapshotCount: handback.snapshotCount,
      );
      // The holds the session was keeping come back with the recording; they
      // are not taken again (they are counted).
      _autoLockPausedForRecording = true;
      _backgroundRecordingActive = true;
      unawaited(captureFileIoApi.setKeepScreenOn(true));
      _activeRecordingRegistry.register(
        widget.container.uri,
        stopVideoRecording,
      );
      setState(() {
        captureIsRecording = true;
        _adopting = false;
      });
      // A part may have closed while nobody was listening.
      if (_segmentedRecording) unawaited(_collectVideoSegments());
    } else {
      setState(() {
        if (capturedMedia.isNotEmpty) _isReviewingMedia = true;
        _adopting = false;
      });
      await initCamera();
    }
  }

  @override
  void dispose() {
    // A recording handed to a BackgroundVideoRecording keeps its holds (the
    // auto-lock pause and recording service flags were cleared on hand-over),
    // its lock-time stop callback and its camera. None of them is this
    // screen's to release any more.
    _resumeAutoLockAfterRecording();
    engineEvents.removeBackgroundRecordingStopRequestedListener(
      _onBackgroundRecordingStopRequestedEvent,
    );
    WidgetsBinding.instance.removeObserver(this);
    trayScrollController.dispose();
    timer?.cancel();
    exposureHideTimer?.cancel();
    _liveQuadExpiry?.cancel();
    _liveQuad.dispose();
    sensorSubscription?.cancel();
    cameraEventSubscription?.cancel();
    final panoController = _pano;
    if (panoController != null) {
      unawaited(cameraController.setPanoramaCaptureActive(false));
      unawaited(cameraController.setPanoramaMode(false));
      unawaited(panoController.close());
      panoController.dispose();
    }
    if (!_handedOff) {
      unawaited(cameraController.dispose());
    }

    if (captureIsRecording && !_handedOff) {
      unawaited(captureFileIoApi.setKeepScreenOn(false));
    }
    if (!_handedOff) {
      _activeRecordingRegistry.unregister(widget.container.uri);
    }
    if (_backgroundRecordingActive) {
      unawaited(captureFileIoApi.stopBackgroundRecording());
    }

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    _qr.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    lastLifecycleState = state;

    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      backgroundingFuture = _handleGoingBackground();
    } else if (state == AppLifecycleState.resumed && backgroundingFuture != null) {
      unawaited(_handleResumed());
    }
  }

  void _pauseAutoLockForRecording() {
    if (_autoLockPausedForRecording) return;
    _autoLockPausedForRecording = true;
    _sessionLockController.pauseVaultAutoLock();
    _dashboardController.pauseAutoCloseForActivity(widget.container.volId);
  }

  void _resumeAutoLockAfterRecording() {
    if (!_autoLockPausedForRecording) return;
    _autoLockPausedForRecording = false;
    _dashboardController.resumeAutoCloseAfterActivity(widget.container.volId);
    _sessionLockController.resumeVaultAutoLock();
  }

  Future<void> _handleGoingBackground() async {
    if (captureIsRecording) return;
    await cameraController.close();
    if (mounted) {
      captureSessionController.setUninitialized();
    }
  }

  Future<void> _handleResumed() async {
    final bgFuture = backgroundingFuture;
    backgroundingFuture = null;
    unawaited(refreshDisplayRotation());
    if (bgFuture != null) {
      await bgFuture;
    }
    if (!mounted) return;
    if (_backgroundRecordingActive) {
      unawaited(_resumeFromBackgroundRecording());
    } else if (!cameraController.isInitialized) {
      await initCamera(
        cameraId: selectedCameraId.isNotEmpty ? selectedCameraId : null,
      );
      if (mounted && _panoActive && cameraController.isInitialized) {
        await cameraController.setPanoramaMode(true);
      }
    }
  }

  Future<void> _resumeFromBackgroundRecording() async {}

  @override
  Future<void> initCamera({String? cameraId}) async {
    if (isOpeningCamera) return;
    isOpeningCamera = true;
    try {
      await captureControlsController.loadPersisted();

      final hasPerms = await VaultCameraController.hasPermissions();
      if (!hasPerms) {
        final granted = await cameraController.requestPermissions();
        if (!granted) {
          if (mounted) {
            captureSessionController.setPermissionError(
              context.l10n.cameraPermissionsRequiredMessage,
            );
          }
          return;
        }
      }

      final info = await cameraController.open(
        cameraId: cameraId,
        facing: captureControls.preferredFacing,
        quality: captureControls.videoQuality,
        photoResolution: captureControls.photoResolution,
        scanMode: _isScanMode || !captureControls.isVideoMode,
        scanKind: _isScanMode ? 'document' : 'qr',
        passiveQr: true,
      );

      if (!mounted) return;

      if (lastLifecycleState == AppLifecycleState.paused ||
          lastLifecycleState == AppLifecycleState.hidden) {
        await cameraController.close();
        return;
      }

      captureSessionController.setCameraOpened(info);
      await cameraController.setFlash(captureControls.flashMode);
      await cameraController.setZoom(captureCurrentZoom);
    } catch (e) {
      if (mounted) {
        captureSessionController.setPermissionError(
          context.l10n.cameraErrorMessage('$e'),
        );
      }
    } finally {
      isOpeningCamera = false;
    }
  }

  void _onTapToFocus(TapDownDetails details, BoxConstraints constraints) async {
    if (!cameraController.isInitialized || (_panoActive && capturePanoramaRunning)) {
      return;
    }

    final natural = cameraDisplayPointToNatural(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
      captureDisplayRotation,
    );
    final nx = natural.x;
    final ny = natural.y;

    setState(() {
      captureFocusPoint = details.localPosition;
    });
    captureSessionController.setShowExposureSlider(true);

    await applyFocusAndExposurePoint(cameraController, nx, ny, logTag: 'CameraCaptureScreen');

    exposureHideTimer?.cancel();
    exposureHideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        captureSessionController.setShowExposureSlider(false);
        setState(() {
          captureFocusPoint = null;
        });
        unawaited(cameraController.resetFocusAndExposure());
      }
    });
  }

  @override
  Future<void> setVideoMode(bool videoMode) async {
    if (captureIsRecording ||
        isEncrypting ||
        captureIsCountingDown ||
        isStartingVideo ||
        captureControls.isVideoMode == videoMode) {
      return;
    }

    captureControlsController.setVideoMode(videoMode);
    await applyFlash(cameraController, captureControls.flashMode, logTag: 'CameraCaptureScreen');
    await _syncAnalysisMode();
  }

  // --- Document scanning --------------------------------------------------

  @override
  bool get supportsDocumentScan => true;

  @override
  bool get captureIsScanMode => _isScanMode;

  @override
  Future<void> setDocumentScanMode(bool enable) async {
    if (enable == _isScanMode ||
        captureIsRecording ||
        isEncrypting ||
        captureIsCountingDown ||
        isStartingVideo) {
      return;
    }
    if (enable && _panoActive) await setPanoramaMode(false);
    if (enable && captureControls.isVideoMode) {
      await setVideoMode(false);
      if (captureControls.isVideoMode) return;
    }
    if (!mounted) return;
    setState(() => _isScanMode = enable);
    _liveQuadExpiry?.cancel();
    _liveQuad.value = null;
    await _syncAnalysisMode();
  }

  @override
  void onDocumentQuadEvent(Map<String, dynamic> event) {
    if (!mounted || !_isScanMode) return;
    final points = event['points'];
    if (event['found'] == true && points is List && points.length == 8) {
      final next = ScanQuad.fromPoints([for (final v in points) (v as num).toDouble()]);
      final previous = _liveQuad.value;
      // Smooth small jitter; jump straight there when the document moved a lot.
      _liveQuad.value = previous != null && previous.maxCornerDistance(next) < 0.08
          ? previous.lerp(next, 0.5)
          : next;
      _liveQuadExpiry?.cancel();
      _liveQuadExpiry = Timer(const Duration(milliseconds: 700), () => _liveQuad.value = null);
    } else {
      _liveQuadExpiry?.cancel();
      _liveQuad.value = null;
    }
  }

  @override
  Future<void> takeScanPage() async {
    if (!cameraController.isInitialized || isEncrypting || isTakingPhoto || _isProcessingScan) {
      return;
    }
    isTakingPhoto = true;
    triggerShutterFlash();
    setState(() => _isProcessingScan = true);

    try {
      final orientationDegrees = await computePreviewRotationDegrees();
      final shot = await cameraController.capturePhoto(
        orientationDegrees: orientationDegrees,
      );
      final jpeg = shot.bytes;
      if (!shot.success || jpeg == null) {
        if (mounted) {
          showErrorToast(shot.error ?? context.l10n.cameraPhotoCaptureFailedMessage);
        }
        return;
      }

      final detection = await _scanApi.detect(jpeg);
      if (!mounted) return;
      setState(() => _isProcessingScan = false);

      final page = await Navigator.push<ScanPage>(
        context,
        MaterialPageRoute(
          builder: (_) => DocumentScanEditorScreen(
            original: jpeg,
            detection: detection,
            api: _scanApi,
            volId: widget.container.volId,
          ),
        ),
      );
      if (page == null || !mounted) return;

      unawaited(HapticFeedback.lightImpact());
      final isFirstMedia = capturedMedia.isEmpty;
      setState(() {
        capturedMedia.add(
          CapturedMediaItem.scanPage(pageBytes: page.bytes, thumbnailBytes: page.thumbnail),
        );
        if (isFirstMedia && captureOpensReviewOnFirstMedia) {
          enterReviewing();
        }
      });
      scrollToEndOfTray();
    } catch (_) {
      if (mounted) showErrorToast(context.l10n.scanProcessingFailed);
    } finally {
      isTakingPhoto = false;
      if (mounted) setState(() => _isProcessingScan = false);
    }
  }

  /// Camera preview and document outline cropped to the selected frame ratio.
  Widget _buildScanPreview({required bool isLandscapeFrame}) {
    final sourceAspect = cameraPreviewDisplayAspect(
      previewWidth: cameraController.previewWidth,
      previewHeight: cameraController.previewHeight,
      sensorOrientation: cameraController.sensorOrientation,
      displayRotation: captureDisplayRotation,
    );
    final frameAspect = cameraPreviewFrameAspectRatio(
      isLandscape: isLandscapeFrame,
    );
    return AspectRatio(
      aspectRatio: frameAspect,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreviewView(
              textureId: cameraController.textureId!,
              previewWidth: cameraController.previewWidth,
              previewHeight: cameraController.previewHeight,
              sensorOrientation: cameraController.sensorOrientation,
              displayRotation: captureDisplayRotation,
              frameAspectRatio: frameAspect,
              showShutterFlash: captureShowShutterFlash,
            ),
            // The front camera's preview is mirrored, so the outline would be too.
            if (captureControls.preferredFacing != 'front')
              IgnorePointer(
                child: DocumentQuadOverlay(
                  quad: _liveQuad,
                  displayRotation: captureDisplayRotation,
                  sourceAspectRatio: sourceAspect,
                  frameAspectRatio: frameAspect,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanStatusBar() {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ValueListenableBuilder<ScanQuad?>(
          valueListenable: _liveQuad,
          builder: (context, quad, _) => _ScanPill(
            text: quad == null ? l10n.scanHintSearching : l10n.scanHintFound,
            highlight: quad != null,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _scanAsPdf = !_scanAsPdf);
          },
          child: _ScanPill(
            text: _scanAsPdf ? l10n.scanOutputPdf : l10n.scanOutputImages,
            icon: _scanAsPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
          ),
        ),
      ],
    );
  }

  /// Saves [pages] as one PDF. Returns its file name, or null on failure.
  Future<({String? name, bool insufficientSpace})> _saveScansAsPdf(
    List<CapturedMediaItem> pages,
  ) async {
    String? virtualPath;
    try {
      final pdf = await _scanApi.buildPdf([for (final p in pages) p.fullPhotoBytes!]);
      if (!await _vaultService.hasEnoughSpaceFor(pdf.length)) {
        return (name: null, insufficientSpace: true);
      }
      final name = await _vaultService.nextAvailableScanPdfName();
      virtualPath = _vaultService.buildVirtualPath(name);
      final ok = widget.container.isLocalStorage
          ? await captureFileIoApi.writeWholeFile(
              widget.container,
              virtualPath,
              pdf,
            )
          : await cameraController.savePhotoToVault(
              bytes: pdf,
              volId: widget.container.volId,
              virtualPath: virtualPath,
            );
      if (!ok || !await _vaultService.finalizeVaultWrite(virtualPath)) {
        await _vaultService.deleteFile(virtualPath);
        return (name: null, insufficientSpace: false);
      }
      return (name: name, insufficientSpace: false);
    } catch (_) {
      if (virtualPath != null) await _vaultService.deleteFile(virtualPath);
      return (name: null, insufficientSpace: false);
    }
  }

  void _removeAlreadySavedMedia(
    CapturedMediaItem item,
    List<CapturedMediaItem> mediaToSave,
  ) {
    mediaToSave.remove(item);
    capturedMedia.remove(item);
  }

  void _handleSaveFailure(
    List<CapturedMediaItem> mediaToSave,
    List<CapturedMediaItem> successfullySaved,
    String message,
  ) {
    for (final item in successfullySaved) {
      _removeAlreadySavedMedia(item, mediaToSave);
    }
    if (mounted) {
      setState(() {});
      showErrorToast(message);
    }
  }

  /// Hands one recorded video to the file-operation system and returns the
  /// operation. The save (trim, write into the vault, wipe of the plaintext
  /// copy) runs in the background, so the caller can leave this screen at once
  /// and the progress shows in the usual transfer UI.
  FileOperation _enqueueBackgroundVideoSave({
    required FileOperationService opSvc,
    required CapturedMediaItem item,
    required String name,
    required String virtualPath,
    required int estimatedBytes,
  }) {
    return enqueueBackgroundVideoSave(
      opSvc: opSvc,
      container: widget.container,
      targetDirPath: widget.targetDirPath,
      vaultService: _vaultService,
      fileIoApi: captureFileIoApi,
      sessionLock: _sessionLockController,
      dashboard: _dashboardController,
      l10n: context.l10n,
      videoPath: item.videoPath!,
      trimStartMs: item.trimStartMs,
      trimEndMs: item.trimEndMs,
      durationMs: item.videoDurationMs,
      name: name,
      virtualPath: virtualPath,
      estimatedBytes: estimatedBytes,
    );
  }

  Future<void> _commitAllMediaToVault(List<CapturedMediaItem> mediaToSave) async {
    if (mediaToSave.isEmpty) return;

    captureSessionController.setEncrypting(
      true,
      label: context.l10n.savingLabel,
    );
    await Future.delayed(const Duration(milliseconds: 50));

    final successfullySaved = <CapturedMediaItem>[];
    // Videos are written after this screen is gone, so their names are not in
    // the folder yet. Keep them out of the pool for the next name.
    final opSvc = ref.read(fileOperationServiceProvider);
    final reservedNames = <String>{
      for (final e in opSvc.getActivePlaceholders(
        widget.container.volId,
        widget.targetDirPath,
      ))
        e.name,
    };
    try {
      String? firstName;
      bool hasVideo = false;

      // Scanned pages become one PDF when that output is selected; everything
      // else is saved individually as before.
      final scanPages = [
        for (final m in mediaToSave)
          if (m.isScan && m.isPhoto && m.fullPhotoBytes != null) m,
      ];
      final bundleScansAsPdf = _scanAsPdf && scanPages.isNotEmpty;
      if (bundleScansAsPdf) {
        final pdfResult = await _saveScansAsPdf(scanPages);
        if (pdfResult.name == null) {
          // Keep everything on screen so nothing is lost; the user can retry or
          // switch to saving images.
          if (mounted) {
            _handleSaveFailure(
              mediaToSave,
              successfullySaved,
              pdfResult.insufficientSpace
                  ? context.l10n.cameraNotEnoughVaultSpaceMessage
                  : context.l10n.scanPdfFailed,
            );
          }
          return;
        }
        firstName = pdfResult.name!;
        _firstSavedCaptureName ??= pdfResult.name;
        successfullySaved.addAll(scanPages);
      }

      for (final item in List<CapturedMediaItem>.from(mediaToSave)) {
        if (item.isPhoto && item.fullPhotoBytes != null) {
          if (bundleScansAsPdf && item.isScan) continue;
          final bytes = item.fullPhotoBytes!;
          if (!await _vaultService.hasEnoughSpaceFor(bytes.length)) {
            if (mounted) {
              _handleSaveFailure(
                mediaToSave,
                successfullySaved,
                context.l10n.cameraNotEnoughVaultSpaceMessage,
              );
            }
            return;
          }
          final name = item.isScan
              ? await _vaultService.nextAvailableScanImageName()
              : await _vaultService.nextAvailableName(isPhoto: true);
          final virtualPath = _vaultService.buildVirtualPath(name);
          final ok = widget.container.isLocalStorage
              ? await captureFileIoApi.writeWholeFile(
                  widget.container,
                  virtualPath,
                  bytes,
                )
              : await cameraController.savePhotoToVault(
                  bytes: bytes,
                  volId: widget.container.volId,
                  virtualPath: virtualPath,
                );
          if (!ok || !await _vaultService.finalizeVaultWrite(virtualPath)) {
            await _vaultService.deleteFile(virtualPath);
            if (mounted) {
              _handleSaveFailure(
                mediaToSave,
                successfullySaved,
                context.l10n.cameraCouldNotSaveCaptureMessage,
              );
            }
            return;
          }
          firstName ??= name;
          _firstSavedCaptureName ??= name;
          successfullySaved.add(item);
        } else if (item.isVideo && item.videoPath != null) {
          // Check space while the capture is still on screen, so a full vault
          // is reported with the video intact and retryable. Anything that
          // goes wrong after the hand-off below can only be reported in the
          // transfer UI.
          final sourceBytes = await _vaultService.localFileSize(
            item.videoPath!,
          );
          final estimatedBytes = sourceBytes == null
              ? 0
              : BackgroundVideoSave.estimateBytes(
                  sourceBytes: sourceBytes,
                  trimStartMs: item.trimStartMs,
                  trimEndMs: item.trimEndMs,
                  durationMs: item.videoDurationMs,
                );
          if (estimatedBytes > 0 &&
              !await _vaultService.hasEnoughSpaceFor(estimatedBytes)) {
            if (mounted) {
              _handleSaveFailure(
                mediaToSave,
                successfullySaved,
                context.l10n.cameraNotEnoughVaultSpaceMessage,
              );
            }
            return;
          }
          final name = await _vaultService.nextAvailableName(
            isPhoto: false,
            reserved: reservedNames,
          );
          reservedNames.add(name);
          final virtualPath = _vaultService.buildVirtualPath(name);
          _backgroundSaves.add(
            _enqueueBackgroundVideoSave(
              opSvc: opSvc,
              item: item,
              name: name,
              virtualPath: virtualPath,
              estimatedBytes: estimatedBytes,
            ),
          );
          firstName ??= name;
          hasVideo = true;
          _firstSavedCaptureName ??= name;
          _hasSavedVideoCapture = true;
          // From here on the operation owns the recording, so it must leave
          // the tray: a later failure in this loop must not offer it again.
          successfullySaved.add(item);
        }
      }

      if (mounted) {
        // Declare the type: in an untyped record literal,
        // List.unmodifiable(...) infers List<dynamic>, which is not a
        // CameraCaptureResult, so Navigator.pop throws a TypeError and the
        // save is reported as failed even though it is running.
        final CameraCaptureResult captured = (
          savedName: _firstSavedCaptureName ?? firstName ?? 'media',
          isVideo: _hasSavedVideoCapture || hasVideo,
          backgroundSaves: List<FileOperation>.unmodifiable(_backgroundSaves),
        );
        Navigator.pop(context, captured);
      }
    } catch (_) {
      if (mounted) {
        _handleSaveFailure(
          mediaToSave,
          successfullySaved,
          context.l10n.cameraCouldNotSaveCaptureMessage,
        );
      }
    } finally {
      if (successfullySaved.any((item) => item.isPhoto)) {
        opSvc.notifyVolumeContentChanged(widget.container.volId);
      }
      if (mounted) captureSessionController.setEncrypting(false);
    }
  }

  @override
  Future<void> startVideoRecording() async {
    if (!cameraController.isInitialized ||
        isEncrypting ||
        captureIsRecording ||
        isStartingVideo) {
      return;
    }

    captureSessionController.setStartingVideo(true);

    try {
      final name = await _vaultService.nextAvailableName(isPhoto: false);
      final virtualPath = _vaultService.buildVirtualPath(name);

      final segmentSeconds = captureControls.segmentMinutes * 60;
      _segmentedRecording = segmentSeconds > 0;
      _segmentIndex = 0;
      _segmentSpaceWarned = false;
      _segmentGroupStart = null;
      if (_segmentedRecording) {
        // Parts are named after one shared start time, checked against the
        // folder (and saves still in flight) once, up front.
        final opSvc = ref.read(fileOperationServiceProvider);
        _segmentGroupStart = await _vaultService.segmentGroupStart(
          prefix: 'VID_',
          ext: '.mp4',
          at: DateTime.now(),
          reserved: {
            for (final e in opSvc.getActivePlaceholders(
              widget.container.volId,
              widget.targetDirPath,
            ))
              e.name,
          },
        );
      }

      await cameraController.setOrientationDegrees(
        await computePreviewRotationDegrees(),
      );

      final result = await cameraController.startVideoRecording(
        volId: widget.container.volId,
        virtualPath: virtualPath,
        segmentSeconds: segmentSeconds,
        frameRate: effectiveVideoFrameRate(
          captureControls.videoFrameRate,
          captureSession.videoFrameRates,
        ),
      );

      if (!result.success) {
        _segmentedRecording = false;
        if (!mounted) return;
        showErrorToast(
          result.error ?? context.l10n.cameraRecordingFailedMessage,
        );
        return;
      }

      recordingStart = DateTime.now();
      startRecordingClock(snapshotAvailable: result.snapshotAvailable);
      setState(() => captureIsRecording = true);
      _pauseAutoLockForRecording();

      if (!mounted) return;
      captureSessionController.startRecording();
      unawaited(captureFileIoApi.setKeepScreenOn(true));
      _activeRecordingRegistry.register(
        widget.container.uri,
        stopVideoRecording,
      );

      _backgroundRecordingActive = true;
      unawaited(
        captureFileIoApi.startBackgroundRecording(
          volId: widget.container.volId,
          containerName: widget.container.displayName,
        ),
      );
    } catch (e) {
      _segmentedRecording = false;
      showErrorToast(
        context.l10n.cameraRecordingFailedWithReasonMessage('$e'),
      );
    } finally {
      captureSessionController.setStartingVideo(false);
      if (pendingStopAfterStart) {
        pendingStopAfterStart = false;
        if (captureIsRecording) unawaited(stopVideoRecording());
      }
    }
  }

  @override
  Future<void> stopVideoRecording() async {
    if (!cameraController.isInitialized || !captureIsRecording) return;

    // Time actually recorded, pauses not counted.
    final recordedMs = stopRecordingClock();
    recordingStart = null;
    setState(() => captureIsRecording = false);
    _resumeAutoLockAfterRecording();

    try {
      // Photos taken during the recording are already in the tray; they do not
      // make the video any less the first thing the user is leaving with.
      final isFirstMedia = trayHoldsOnlyRecordingSnapshots;
      final result = await cameraController.stopVideoRecordingForReview();

      if (_segmentedRecording) {
        await _finishSegmentedRecording(
          success: result.success,
          videoPath: result.videoPath,
          durationMs: result.durationMs,
        );
        return;
      }

      final elapsedMs = recordedMs;
      if (elapsedMs < 500 || !result.success || result.videoPath == null) {
        if (result.videoPath != null) {
          await cameraController.discardVideo(result.videoPath!);
        }
        if (mounted) {
          showErrorToast(context.l10n.cameraRecordingTooShortMessage);
        }
        return;
      }

      setState(() {
        capturedMedia.add(
          CapturedMediaItem.video(
            videoPath: result.videoPath!,
            videoDurationMs: result.durationMs,
            thumbnailBytes: result.thumbnail ?? Uint8List(0),
          ),
        );
        if (isFirstMedia && captureOpensReviewOnFirstMedia) {
          _isReviewingMedia = true;
        }
      });
    } catch (e) {
      if (mounted) {
        showErrorToast(
          context.l10n.cameraCouldNotSaveRecordingWithReasonMessage('$e'),
        );
      }
    } finally {
      _segmentedRecording = false;
      unawaited(captureFileIoApi.setKeepScreenOn(false));
      _activeRecordingRegistry.unregister(widget.container.uri);
      if (_backgroundRecordingActive) {
        _backgroundRecordingActive = false;
        unawaited(captureFileIoApi.stopBackgroundRecording());
      }
    }
  }

  // --- Segmented recording: collecting and saving parts ----------------------

  @override
  void onVideoSegmentEvent() {
    if (!_segmentedRecording) return;
    unawaited(_collectVideoSegments());
  }

  /// Picks up every part the recorder has closed and hands each to a
  /// background save. Safe to call at any time; calls queue up and run in turn.
  Future<void> _collectVideoSegments() {
    final next = _segmentChain.then((_) async {
      final parts = await cameraController.takeVideoSegments();
      for (final part in parts) {
        await _handOffVideoSegment(
          path: part.path,
          durationMs: part.durationMs,
        );
      }
    }).catchError((Object e) {
      logSwallowed('collectVideoSegments', e);
    });
    _segmentChain = next;
    return next;
  }

  /// Hands one finished part to a background save under the next part name.
  /// Returns false when it could not be handed over because the vault has no
  /// room; the part then waits in the tray so it can still be saved.
  Future<bool> _handOffVideoSegment({
    required String path,
    required int durationMs,
  }) async {
    if (!mounted) {
      // Nothing can be saved without the screen; do not leave plaintext behind.
      unawaited(CapturedVideoChannel.discard(path));
      return false;
    }
    final item = CapturedMediaItem.video(
      videoPath: path,
      videoDurationMs: durationMs,
      thumbnailBytes: Uint8List(0),
    );
    final estimatedBytes = await _vaultService.localFileSize(path) ?? 0;
    if (estimatedBytes > 0 &&
        !await _vaultService.hasEnoughSpaceFor(estimatedBytes)) {
      _keepSegmentForReview(item);
      return false;
    }
    if (!mounted) {
      unawaited(CapturedVideoChannel.discard(path));
      return false;
    }
    final index = ++_segmentIndex;
    final name = _vaultService.segmentName(
      prefix: 'VID_',
      ext: '.mp4',
      groupStart: _segmentGroupStart ?? DateTime.now(),
      index: index,
    );
    _backgroundSaves.add(
      _enqueueBackgroundVideoSave(
        opSvc: ref.read(fileOperationServiceProvider),
        item: item,
        name: name,
        virtualPath: _vaultService.buildVirtualPath(name),
        estimatedBytes: estimatedBytes,
      ),
    );
    _firstSavedCaptureName ??= name;
    _hasSavedVideoCapture = true;
    return true;
  }

  /// A part the vault has no room for. It is kept (nothing is lost) and the
  /// recording stops, since every further part would fail the same way; the
  /// review screen then lets the user free up space and save, or discard.
  void _keepSegmentForReview(CapturedMediaItem item) {
    if (!mounted) {
      final path = item.videoPath;
      if (path != null) unawaited(CapturedVideoChannel.discard(path));
      return;
    }
    setState(() => capturedMedia.add(item));
    if (!_segmentSpaceWarned) {
      _segmentSpaceWarned = true;
      showErrorToast(context.l10n.cameraSegmentSpaceMessage);
    }
    if (captureIsRecording) unawaited(stopVideoRecording());
  }

  /// Ends a segmented recording: the parts closed since the last pickup, then
  /// the last part, all go to background saves; there is no review. Closes the
  /// screen like a finished save would, unless some part had to be kept.
  Future<void> _finishSegmentedRecording({
    required bool success,
    required String? videoPath,
    required int durationMs,
  }) async {
    await _collectVideoSegments();
    var savedAny = _segmentIndex > 0;
    if (success && videoPath != null) {
      // A short last part is still real footage, so it is kept.
      if (await _handOffVideoSegment(path: videoPath, durationMs: durationMs)) {
        savedAny = true;
      }
    } else if (videoPath != null) {
      await cameraController.discardVideo(videoPath);
    }
    if (!mounted) return;
    if (!savedAny && capturedMedia.isEmpty) {
      showErrorToast(context.l10n.cameraRecordingTooShortMessage);
      return;
    }
    if (capturedMedia.isNotEmpty) {
      setState(() => _isReviewingMedia = true);
      return;
    }
    final CameraCaptureResult captured = (
      savedName: _firstSavedCaptureName ?? 'video',
      isVideo: true,
      backgroundSaves: List<FileOperation>.unmodifiable(_backgroundSaves),
    );
    Navigator.pop(context, captured);
  }

  void _discardAllMedia() {
    for (final item in capturedMedia) {
      if (item.isVideo && item.videoPath != null) {
        cameraController.discardVideo(item.videoPath!);
      }
    }
    setState(() {
      capturedMedia.clear();
      _isReviewingMedia = false;
    });
  }

  void _dismissRouteAfterContainerLock() {
    if (_lockedRouteDismissalScheduled) return;
    _lockedRouteDismissalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      final navigator = Navigator.of(context);
      navigator.popUntil((candidate) => candidate == route);
      if (route.isActive) navigator.removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    ref.watch(cameraCaptureControlsProvider(_captureControlsKey));
    ref.watch(cameraCaptureSessionProvider(captureSessionKey));
    final lockProvider = cameraCaptureLockProvider(widget.container.volId);
    ref.listen<bool>(lockProvider, (previous, locked) {
      if (locked && previous != true) {
        _dismissRouteAfterContainerLock();
      }
    });
    final isContainerLocked = ref.watch(lockProvider);
    if (isContainerLocked) {
      _dismissRouteAfterContainerLock();
      return const Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(),
      );
    }
    if (_isReviewingMedia && capturedMedia.isNotEmpty) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          setState(() => _isReviewingMedia = false);
        },
        child: CameraMediaReviewView(
          initialMedia: capturedMedia,
          iconTurns: captureIconTurns,
          onMediaChanged: (updated) {
            setState(() {
              capturedMedia
                ..clear()
                ..addAll(updated);
            });
          },
          onDiscard: _discardAllMedia,
          onTakeMoreMedia: () {
            setState(() => _isReviewingMedia = false);
          },
          onSaveMedia: _commitAllMediaToVault,
        ),
      );
    }

    return PopScope(
      canPop: !_adopting && !captureIsRecording && !isEncrypting && !captureIsCountingDown && capturedMedia.isEmpty && pendingPhotoCount == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (captureIsRecording) {
          // Back while recording does not end the recording: it carries on in
          // the background, behind whatever the person opens next.
          unawaited(_minimizeRecording());
        } else if (capturedMedia.isNotEmpty) {
          HapticFeedback.lightImpact();
          _backWithCapturedMedia();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (isInitialized && cameraController.textureId != null)
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isLandscapeFrame =
                      constraints.maxWidth > constraints.maxHeight;

                  return GestureDetector(
                    onScaleStart: (_) => baseZoom = captureCurrentZoom,
                    onScaleUpdate: (d) async {
                      if (_panoActive) return;
                      double target = (baseZoom * d.scale).clamp(
                        captureMinZoom,
                        captureMaxZoom,
                      );
                      if (target != captureCurrentZoom) {
                        captureSessionController.setZoom(target);
                        await applyZoomSilent(cameraController, target);
                      }
                    },
                    onTapDown: (details) => _onTapToFocus(details, constraints),
                    child: Center(
                      child: _isScanMode
                          ? _buildScanPreview(
                              isLandscapeFrame: isLandscapeFrame,
                            )
                          : CameraPreviewView(
                              textureId: cameraController.textureId!,
                              previewWidth: cameraController.previewWidth,
                              previewHeight: cameraController.previewHeight,
                              sensorOrientation: cameraController.sensorOrientation,
                              displayRotation: captureDisplayRotation,
                              frameAspectRatio: _panoActive
                                  ? (isLandscapeFrame
                                      ? _parsePhotoAspectRatio()
                                      : 1 / _parsePhotoAspectRatio())
                                  : cameraPreviewFrameAspectRatio(
                                      isLandscape: isLandscapeFrame,
                                    ),
                              showShutterFlash: captureShowShutterFlash,
                            ),
                    ),
                  );
                },
              )
            else if (permissionError != null)
              Center(
                child: Text(
                  permissionError!,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            CameraFocusExposureOverlay(
              focusPoint: captureFocusPoint,
              showExposureSlider: captureShowExposureSlider,
              currentExposureEv: captureCurrentExposureEv,
              minExposureEv: captureMinExposureEv,
              maxExposureEv: captureMaxExposureEv,
              onExposureChanged: (val) async {
                captureSessionController.setExposureEv(val);
                await applyExposureOffsetSilent(cameraController, val);
              },
            ),

            if (_panoActive && _pano != null)
              Positioned.fill(
                child: Builder(
                  builder: (context) {
                    // The upright frame swaps its edges when the screen turns.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _pano?.updateRotation((captureDisplayRotation % 4) * 90);
                    });
                    return PanoramaCaptureOverlay(
                      controller: _pano!,
                      onCancel: () => unawaited(_pano!.cancel()),
                      onFinish: () => unawaited(_pano!.finish()),
                    );
                  },
                ),
              ),

            if (_isScanMode && isInitialized)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 72,
                left: 0,
                right: 0,
                child: _buildScanStatusBar(),
              ),

            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CameraTopControlsBar(
                isPanoramaMode: _panoActive,
                isVideoMode: captureControls.isVideoMode,
                isRecording: captureIsRecording,
                isPaused: captureIsPaused,
                isCountingDown: captureIsCountingDown,
                timerText: captureTimerText,
                videoQuality: captureControls.videoQuality,
                photoResolution: captureControls.photoResolution,
                photoResolutions: captureSession.photoResolutions,
                videoQualities: captureSession.videoQualities,
                currentPhotoResolution: captureSession.currentPhotoResolution,
                currentVideoResolution: captureSession.currentVideoResolution,
                selectedAspectRatio: captureControls.aspectRatio,
                onAspectRatioChanged: captureControlsController.selectAspectRatio,
                timerDelaySeconds: captureControls.timerDelaySeconds,
                flashMode: captureControls.flashMode,
                hasFlash: captureHasFlash,
                iconTurns: captureIconTurns,
                onClose: () {
                  if (_adopting) return;
                  // While recording, closing the screen keeps the recording
                  // going in the background (it used to tear the camera down
                  // and lose the take).
                  if (captureIsRecording) {
                    unawaited(_minimizeRecording());
                  } else {
                    Navigator.pop(context);
                  }
                },
                recordingCloseIcon: Icons.keyboard_arrow_down_rounded,
                onVideoQualityChanged: changeQuality,
                onPhotoResolutionChanged: changePhotoResolution,
                onCycleTimerDelay: captureControlsController.cycleTimerDelay,
                continuousCapture: captureControls.continuousCapture,
                onToggleContinuousCapture:
                    captureControlsController.toggleContinuousCapture,
                segmentMinutes: captureControls.segmentMinutes,
                onSegmentMinutesChanged:
                    captureControlsController.selectSegmentMinutes,
                videoFrameRate: effectiveVideoFrameRate(
                  captureControls.videoFrameRate,
                  captureSession.videoFrameRates,
                ),
                videoFrameRates: captureSession.videoFrameRates,
                onVideoFrameRateChanged:
                    captureControlsController.selectVideoFrameRate,
                onCycleFlashMode: () {
                  final nextMode = captureControlsController.cyclePhotoFlashMode();
                  unawaited(applyFlash(cameraController, nextMode, logTag: 'CameraCaptureScreen'));
                },
                onPhotoTorchActivated: () {
                  final mode = captureControlsController.activatePhotoTorch();
                  if (mode != null) {
                    unawaited(applyFlash(cameraController, mode, logTag: 'CameraCaptureScreen'));
                  }
                },
              ),
            ),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_buildQrResult(), buildBottomControls()],
              ),
            ),

            if (isLandscape && (capturedMedia.isNotEmpty || pendingPhotoCount > 0) && !captureIsRecording && !captureIsCountingDown)
              Positioned(
                left: 16.0 + MediaQuery.paddingOf(context).left,
                bottom: 76.0 + MediaQuery.paddingOf(context).bottom,
                child: buildCapturedMediaTray(),
              ),

            if (captureIsCountingDown)
              Center(
                child: buildRotatedWidget(
                  iconTurns: captureIconTurns,
                  child: Text(
                    '$countdownValue',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 120,
                      shadows: [Shadow(blurRadius: 20)],
                    ),
                  ),
                ),
              ),

            if (_isProcessingScan)
              Container(
                color: Colors.black45,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.scanDetectingEdges,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (isEncrypting)
              Container(
                color: Colors.black54,
                child: Center(
                  child: buildRotatedWidget(
                    iconTurns: captureIconTurns,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 20),
                        Text(
                          busyLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Small rounded label used on the scan overlay.
class _ScanPill extends StatelessWidget {
  const _ScanPill({required this.text, this.icon, this.highlight = false});

  final String text;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? Colors.amber : Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: highlight ? Colors.amber : Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: highlight ? Colors.black : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
