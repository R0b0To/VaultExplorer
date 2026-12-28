import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/lock/lock_gate_screen.dart';
import 'package:vaultexplorer/features/share_import/share_destination_sheet.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'camera_vault_service.dart';
import 'camera_capture_controls_controller.dart';
import 'camera_capture_session_controller.dart';
import 'camera_ui_components.dart';
import 'capture_screen_mixin.dart';
import 'camera_media_review_view.dart';
import 'quick_capture_save_target_sheet.dart';
import 'vault_camera_controller.dart';

const _quickCaptureControlsKey = 'camera_capture';
const _quickCaptureSessionKey = 'quick_capture';

/// Volume id the Quick Capture recording service is started with: a capture
/// is made before any vault is chosen, so there is none to name.
const _kQuickCaptureVolId = -1;

class QuickCaptureScreen extends ConsumerStatefulWidget {
  const QuickCaptureScreen({super.key});

  @override
  ConsumerState<QuickCaptureScreen> createState() =>
      _QuickCaptureScreenState();
}

enum _Phase { camera, reviewing, saving }

class _QuickCaptureScreenState extends ConsumerState<QuickCaptureScreen>
    with WidgetsBindingObserver, CaptureScreenStateMixin<QuickCaptureScreen> {
  @override
  String get captureControlsKey => _quickCaptureControlsKey;

  @override
  String get captureSessionKey => _quickCaptureSessionKey;

  @override
  String get captureLogTag => 'QuickCaptureScreen';

  @override
  void enterReviewing() {
    _phase = _Phase.reviewing;
  }

  // --- Capture and stash --------------------------------------------------------
  // With "save to app storage right after each shot" on, a finished photo or
  // video never waits for a review: it is sealed into the inbox at once and the
  // camera stays ready for the next one. Read once when the screen opens; the
  // setting lives behind the app lock, so it cannot change while this is open.

  bool _stashOnShutter = false;

  /// What Save offers (read when the screen opens, refreshed by the quick
  /// switch); null until read, which keeps the quick switch hidden.
  QuickCaptureSaveTargets? _saveTargets;

  /// Items whose save is in flight. They stay in the tray until the native
  /// save succeeded, so a failure loses nothing, and the clean-up that normally
  /// discards the tray (back, dispose) must leave them alone meanwhile or it
  /// would destroy a video's key under the save's feet.
  final Set<CapturedMediaItem> _stashing = {};

  Future<void> _loadSaveTargets() async {
    final targets = await _quickCaptureApi.getQuickCaptureSaveTargets();
    if (!mounted) return;
    setState(() {
      _saveTargets = targets;
      _stashOnShutter = targets.stashOnShutter;
    });
  }

  /// The quick switch in the top bar: change what Save does without leaving the
  /// camera. It can only choose among targets already switched on in settings
  /// (see [showQuickCaptureBehaviorSheet]).
  Future<void> _openSaveBehaviorSheet() async {
    final targets = _saveTargets;
    if (targets == null) return;
    await showQuickCaptureBehaviorSheet(
      context: context,
      targets: targets,
      onChanged: (mode, stash) async {
        final stored = await _quickCaptureApi.setQuickCaptureSaveBehavior(
          defaultMode: mode,
          stashOnShutter: stash,
        );
        if (stored) await _loadSaveTargets();
        return stored;
      },
    );
  }

  ({IconData icon, bool active}) _saveBehaviorIndicator(
    QuickCaptureSaveTargets t,
  ) {
    if (t.stashOnShutter) return (icon: Icons.bolt_rounded, active: true);
    return switch (t.defaultMode) {
      'app' => (icon: Icons.inventory_2_outlined, active: true),
      'device' => (icon: Icons.folder_open_rounded, active: true),
      'vault' => (icon: Icons.lock_open_rounded, active: true),
      'last' => (icon: Icons.history_rounded, active: true),
      _ => (icon: Icons.save_outlined, active: false),
    };
  }

  @override
  bool get captureOpensReviewOnFirstMedia =>
      !_stashOnShutter && !captureControls.continuousCapture;

  @override
  bool get captureStashesInstantly => _stashOnShutter;

  @override
  Future<void> stashCapturedItem(CapturedMediaItem item) async {
    _stashing.add(item);
    String? id;
    try {
      id = await _sealIntoInbox(item);
    } catch (e) {
      logSwallowed('QuickCapture.stashCapturedItem', e);
    }
    _stashing.remove(item);
    if (!mounted) return;

    if (id == null) {
      // Not saved: it is still in the tray, so show it with the usual retry.
      setState(() => _phase = _Phase.reviewing);
      showErrorToast(context.l10n.cameraCouldNotSaveCaptureMessage);
      return;
    }
    final sealedId = id;
    setState(() => capturedMedia.remove(item));
    showAppSnackBar(
      context,
      message: context.l10n.quickCaptureStashSavedToast,
      tone: AppBannerTone.success,
      action: SnackBarAction(
        label: context.l10n.undo,
        onPressed: () => unawaited(_quickCaptureApi.deleteInboxItem(sealedId)),
      ),
    );
  }

  late final QuickCaptureApi _quickCaptureApi;
  late final SessionLockController _sessionLockController;
  late final VaultDashboardController _dashboardController;
  bool _autoLockPausedForRecording = false;

  /// The foreground service that keeps the camera and microphone running when
  /// the app leaves the screen (or the screen locks) is running for the
  /// recording in progress. Without it Android would cut the camera, so a
  /// recording not covered by it is stopped and kept when the app goes away.
  bool _backgroundRecordingActive = false;

  /// Volume id the running service was started with, which the notification's
  /// Stop button reports back: [_kQuickCaptureVolId] for a plain capture, the
  /// chosen vault's for a segmented one.
  int _backgroundRecordingVolId = _kQuickCaptureVolId;

  _Phase _phase = _Phase.camera;

  /// The scratchpad session opened for the recording in progress. When the
  /// recording stops, its encrypted video joins the tray under a
  /// `scratchpad://<token>/<version>` handle (see [ScratchpadHandle]) -- that
  /// handle, not this field, is what keeps the session reachable afterwards,
  /// so several videos can wait in the tray at once, each with its own key.
  ScratchpadSession? _recordingScratchpad;

  /// Where an unfinished save of an item may have left a partial file. It is
  /// removed before the item is written again (the vault may have been locked
  /// when the save failed, so the delete cannot always happen right away).
  final Map<CapturedMediaItem, ({String containerUri, String virtualPath})>
  _incompleteWrites = {};

  // --- Segmented video recording ---------------------------------------------
  // Quick capture normally lets the person pick the vault after shooting. A
  // segmented recording saves each part as soon as it closes, so it needs the
  // vault up front: it is asked for (and unlocked if needed) when recording
  // starts, every part goes straight into it, and there is no review.

  /// True while the recording in progress is segmented.
  bool _segmentedRecording = false;

  /// Where the parts of the segmented recording are saved.
  CryptoDestination? _segmentDestination;
  CameraVaultService? _segmentVaultService;

  /// Timestamp shared by the names of every part of this recording.
  DateTime? _segmentGroupStart;

  /// Number of parts saved into the vault so far.
  int _segmentIndex = 0;

  /// Name of the first saved part, shown in the "saved" toast.
  String? _firstSegmentName;

  /// Shows the "vault full" message once per recording, not once per part.
  bool _segmentSpaceWarned = false;

  /// Runs part collection one at a time, so event nudges and the final stop
  /// never overlap and parts are always numbered in order.
  Future<void> _segmentChain = Future<void>.value();

  @override
  bool get captureIsCountingDown => captureSession.countdownValue > 0 && captureSession.isCountingDown;

  /// The notification's "Stop & save" button. A plain Quick Capture has no
  /// vault yet when it records, so its service is started without one
  /// (volume -1); a segmented one is started with the vault it saves into.
  void _onBackgroundRecordingStopRequestedEvent(int volId) {
    if (volId == _backgroundRecordingVolId && captureIsRecording) {
      unawaited(stopVideoRecording());
    }
  }

  @override
  void initState() {
    super.initState();
    captureFileIoApi = ref.read(vaultFileIoApiProvider);
    captureLifecycleApi = ref.read(vaultLifecycleApiProvider);
    engineEvents = ref.read(vaultEngineEventsProvider);
    _quickCaptureApi = ref.read(quickCaptureApiProvider);
    unawaited(_loadSaveTargets());
    _sessionLockController = ref.read(sessionLockControllerProvider);
    _dashboardController = ref.read(vaultDashboardControllerProvider.notifier);
    cameraController = VaultCameraController(engineEvents);

    engineEvents.addBackgroundRecordingStopRequestedListener(
      _onBackgroundRecordingStopRequestedEvent,
    );
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    WidgetsBinding.instance.addObserver(this);
    cameraEventSubscription = cameraController.events.listen(
      handleCameraEvent,
    );
    initCamera();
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
    if (_phase == _Phase.reviewing && capturedMedia.isNotEmpty) {
      return true;
    }
    if (captureIsRecording ||
        isEncrypting ||
        captureIsCountingDown ||
        _phase == _Phase.saving ||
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
    if (_phase == _Phase.reviewing && capturedMedia.isNotEmpty) {
      setState(() => _phase = _Phase.camera);
    } else if (capturedMedia.isNotEmpty) {
      HapticFeedback.lightImpact();
      _backWithCapturedMedia();
    }
  }

  /// Back from the camera while captures wait in the tray: discards them, or,
  /// with "keep shooting" on (the user may never have seen the review
  /// screen), opens the review so the discard stays an explicit choice.
  void _backWithCapturedMedia() {
    if (captureControls.continuousCapture) {
      setState(() => _phase = _Phase.reviewing);
    } else {
      _discardAllMedia();
    }
  }

  @override
  void dispose() {
    _resumeAutoLockAfterRecording();
    engineEvents.removeBackgroundRecordingStopRequestedListener(
      _onBackgroundRecordingStopRequestedEvent,
    );
    WidgetsBinding.instance.removeObserver(this);
    trayScrollController.dispose();
    timer?.cancel();
    exposureHideTimer?.cancel();
    sensorSubscription?.cancel();
    cameraEventSubscription?.cancel();
    unawaited(cameraController.dispose());

    if (captureIsRecording) {
      unawaited(captureFileIoApi.setKeepScreenOn(false));
    }
    if (_backgroundRecordingActive) {
      _backgroundRecordingActive = false;
      unawaited(captureFileIoApi.stopBackgroundRecording());
    }

    // Whatever has not been saved dies with the screen: the session of a
    // recording in progress, and every video still waiting in the tray
    // (encrypted ones lose their key, plaintext fallbacks are wiped).
    final recording = _recordingScratchpad;
    _recordingScratchpad = null;
    if (recording != null) {
      unawaited(_quickCaptureApi.discardSession(recording.sessionToken));
    }
    for (final item in capturedMedia) {
      if (_stashing.contains(item)) continue;
      final path = item.videoPath;
      if (item.isVideo && path != null) _discardVideoPath(path);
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
    super.dispose();
  }

 @override

  void didChangeAppLifecycleState(AppLifecycleState state) {
    lastLifecycleState = state;
    if (_phase != _Phase.camera) return;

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
    _dashboardController.pauseAutoCloseTimersForActivity();
  }

  void _resumeAutoLockAfterRecording() {
    if (!_autoLockPausedForRecording) return;
    _autoLockPausedForRecording = false;
    _dashboardController.resumeAutoCloseTimersAfterActivity();
    _sessionLockController.resumeVaultAutoLock();
  }

  Future<void> _handleGoingBackground() async {
    if (captureIsRecording) {
      // The app leaving the screen (Home, another app, the screen locking)
      // must not end a recording that the foreground service is keeping
      // alive: the camera stays open and the recording carries on, as it does
      // in the vault camera. Only a recording the service could not be started
      // for is stopped here, so what was recorded so far is kept instead of
      // being lost when Android cuts the camera.
      if (_backgroundRecordingActive) return;
      await stopVideoRecording();
    }
    await cameraController.close();
    if (mounted && _phase == _Phase.camera) {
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
    if (!mounted || _phase != _Phase.camera) return;
    if (!cameraController.isInitialized) {
      await initCamera(
        cameraId: selectedCameraId.isNotEmpty ? selectedCameraId : null,
      );
    }
  }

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
      );

      if (!mounted) return;

      if (_phase != _Phase.camera ||
          lastLifecycleState == AppLifecycleState.paused ||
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
    if (!cameraController.isInitialized) return;

    final natural = cameraDisplayPointToNatural(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
      captureDisplayRotation,
    );
    final nx = natural.x;
    final ny = natural.y;

    setState(() => captureFocusPoint = details.localPosition);
    captureSessionController.setShowExposureSlider(true);

    await applyFocusAndExposurePoint(cameraController, nx, ny, logTag: 'QuickCaptureScreen');

    exposureHideTimer?.cancel();
    exposureHideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        captureSessionController.setShowExposureSlider(false);
        setState(() => captureFocusPoint = null);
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
    await applyFlash(cameraController, captureControls.flashMode, logTag: 'QuickCaptureScreen');
  }

  /// Quick Capture opens without the app lock gate. If this launch skipped
  /// it, the person has to pass it before choosing a destination or writing
  /// anything; once passed it isn't asked again for this capture session.
  Future<bool> _ensureAppUnlockedForSave() async {
    final launch = ref.read(pendingQuickCaptureLaunchProvider);
    if (!launch.appUnlockRequired) return true;
    final unlocked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const LockGateScreen(popOnSuccess: true),
      ),
    );
    if (unlocked != true) return false;
    launch.markAppUnlocked();
    return true;
  }

  /// Throws away a video of the tray: an encrypted one loses its scratchpad
  /// and key, a plain temp file is wiped. Both are idempotent.
  void _discardVideoPath(String path) {
    final token = ScratchpadHandle.tokenOf(path);
    if (token != null) {
      unawaited(_quickCaptureApi.discardSession(token));
    } else {
      unawaited(cameraController.discardVideo(path));
    }
  }

  /// Discards the videos of the tray that the review screen has dropped.
  void _discardRemovedVideos(List<CapturedMediaItem> remaining) {
    for (final item in capturedMedia) {
      final path = item.videoPath;
      if (item.isVideo && path != null && !remaining.contains(item)) {
        _discardVideoPath(path);
        _incompleteWrites.remove(item);
      }
    }
  }

  /// Removes the partial file a failed earlier save of [item] may have left in
  /// the vault, so a retry starts clean.
  Future<void> _clearIncompleteWrite(
    CapturedMediaItem item,
    String containerUri,
    CameraVaultService vaultService,
  ) async {
    final stale = _incompleteWrites.remove(item);
    if (stale == null || stale.containerUri != containerUri) return;
    await vaultService.deleteFile(stale.virtualPath);
  }

  /// Entry point of the review's Save button. Where the capture goes:
  ///  - nothing but a vault on offer: the vault, as it always was;
  ///  - a default target the person set (or "same as last time"): that one,
  ///    without a question, unless it cannot be used right now;
  ///  - otherwise (or when [chooseTarget], i.e. Save was held) the sheet, shown
  ///    before anything is unlocked so the no-unlock options stay quick.
  Future<void> _commitAllMediaToVault(
    List<CapturedMediaItem> mediaToSave, {
    bool chooseTarget = false,
  }) async {
    if (mediaToSave.isEmpty) return;

    final targets = await _quickCaptureApi.getQuickCaptureSaveTargets();
    if (!mounted) return;
    final QuickCaptureSaveTarget? withoutAsking =
        quickCaptureOffersExtraTargets(targets)
        ? (chooseTarget ? null : quickCaptureTargetWithoutAsking(targets))
        : QuickCaptureSaveTarget.vault;
    var target = withoutAsking;
    if (target == null) {
      target = await showQuickCaptureSaveTargetSheet(
        context: context,
        targets: targets,
      );
      if (target == null || !mounted) return;
      // Only a deliberate pick is remembered for "same as last time".
      unawaited(
        _quickCaptureApi.setQuickCaptureLastSaveTarget(
          quickCaptureSaveTargetKey(target),
        ),
      );
    }
    switch (target) {
      case QuickCaptureSaveTarget.appStorage:
        await _saveToAppStorage(mediaToSave);
        return;
      case QuickCaptureSaveTarget.deviceFolder:
        await _saveToDeviceFolder(mediaToSave, targets);
        return;
      case QuickCaptureSaveTarget.vault:
        break;
    }

    await _commitMediaToVault(mediaToSave);
  }

  // --- Saving without a vault ------------------------------------------------
  // Neither path below asks for the app lock or a vault: that is what they are
  // for. Reading back what the inbox holds, and moving it into a vault, stays
  // behind the lock (see CaptureInboxScreen). Like the vault path, both only
  // ever write: an item is dropped from the tray after it was written, never
  // before, and a failure returns to the review with the rest intact.

  /// Applies the trim chosen in the review to a video of the tray before it is
  /// saved anywhere. Returns false only when a scratchpad video could not be
  /// cut: saving something other than what was trimmed would be wrong. (A plain
  /// temp file that fails to trim is saved untrimmed, as the vault path does.)
  Future<bool> _applyTrim(CapturedMediaItem item) async {
    final path = item.videoPath;
    if (path == null) return false;
    final hasTrim =
        item.trimStartMs > 0 ||
        (item.trimEndMs > 0 && item.trimEndMs < item.videoDurationMs);
    if (!hasTrim) return true;

    final token = ScratchpadHandle.tokenOf(path);
    if (token != null) {
      final cutMs = item.trimEndMs - item.trimStartMs;
      final trimmed = await _quickCaptureApi.trimSession(
        sessionToken: token,
        startMs: item.trimStartMs,
        endMs: item.trimEndMs,
      );
      if (!trimmed.success) return false;
      item.videoPath = ScratchpadHandle.nextVersion(path);
      item.videoDurationMs = trimmed.durationMs > 0 ? trimmed.durationMs : cutMs;
      item.trimStartMs = 0;
      item.trimEndMs = item.videoDurationMs;
    } else {
      final trimmed = await cameraController.trimVideo(
        videoPath: path,
        startMs: item.trimStartMs,
        endMs: item.trimEndMs,
      );
      if (trimmed != null) {
        item.videoPath = trimmed;
        item.trimStartMs = 0;
        item.trimEndMs = item.videoDurationMs;
      }
    }
    return true;
  }

  /// Seals one item into the encrypted app-storage inbox. Returns the entry's
  /// id, or null when nothing was saved (the item is then still intact).
  Future<String?> _sealIntoInbox(CapturedMediaItem item) async {
    if (item.isPhoto) {
      final bytes = item.fullPhotoBytes;
      if (bytes == null) return null;
      final saved = await _quickCaptureApi.saveToInbox(
        isVideo: false,
        photoBytes: bytes,
        thumbnail: item.thumbnailBytes,
      );
      return saved.success ? saved.id : null;
    }
    if (!item.isVideo || item.videoPath == null) return null;
    if (!await _applyTrim(item)) return null;
    final path = item.videoPath!;
    final token = ScratchpadHandle.tokenOf(path);
    // An encrypted video is adopted as it is (its session ends with the save);
    // only a recording that could not be encrypted arrives as a plain path.
    final saved = await _quickCaptureApi.saveToInbox(
      isVideo: true,
      sessionToken: token,
      videoPath: token == null ? path : null,
      thumbnail: item.thumbnailBytes,
      durationMs: item.videoDurationMs,
    );
    return saved.success ? saved.id : null;
  }

  Future<void> _saveToAppStorage(List<CapturedMediaItem> mediaToSave) async {
    setState(() => _phase = _Phase.saving);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    final saved = <CapturedMediaItem>[];
    var anyVideo = false;
    try {
      for (final item in List<CapturedMediaItem>.from(mediaToSave)) {
        if (await _sealIntoInbox(item) == null) {
          if (mounted) {
            _returnToReviewWithError(
              context.l10n.cameraCouldNotSaveCaptureMessage,
              mediaToSave,
              saved,
            );
          }
          return;
        }
        anyVideo = anyVideo || item.isVideo;
        saved.add(item);
      }
      if (!mounted) return;
      await _finishWithoutVault(
        toast: context.l10n.quickCaptureSavedToAppStorageToast,
        isVideo: anyVideo,
      );
    } catch (e) {
      logSwallowed('QuickCapture._saveToAppStorage', e);
      if (mounted) {
        _returnToReviewWithError(
          context.l10n.cameraCouldNotSaveCaptureMessage,
          mediaToSave,
          saved,
        );
      }
    }
  }

  /// Name of a file in the device folder: the same `IMG_`/`VID_` convention
  /// the vault uses, so nothing in a gallery says which app made it.
  String _deviceFileName(CapturedMediaItem item, DateTime at, int index) {
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${at.year}${two(at.month)}${two(at.day)}_${two(at.hour)}${two(at.minute)}${two(at.second)}';
    final suffix = index > 0 ? '_$index' : '';
    return item.isPhoto ? 'IMG_$stamp$suffix.jpg' : 'VID_$stamp$suffix.mp4';
  }

  Future<void> _saveToDeviceFolder(
    List<CapturedMediaItem> mediaToSave,
    QuickCaptureSaveTargets targets,
  ) async {
    final treeUri = targets.deviceFolderUri;
    if (treeUri == null || !targets.deviceFolderUsable) {
      showErrorToast(context.l10n.quickCaptureSaveTargetDeviceUnusable);
      return;
    }

    setState(() => _phase = _Phase.saving);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    final saved = <CapturedMediaItem>[];
    var anyVideo = false;
    var index = 0;
    final now = DateTime.now();
    try {
      for (final item in List<CapturedMediaItem>.from(mediaToSave)) {
        final name = _deviceFileName(item, now, index);
        var ok = false;
        if (item.isPhoto) {
          final bytes = item.fullPhotoBytes;
          if (bytes != null) {
            ok = (await _quickCaptureApi.saveToDeviceFolder(
              treeUri: treeUri,
              displayName: name,
              mimeType: 'image/jpeg',
              photoBytes: bytes,
            )).success;
          }
        } else if (item.isVideo && item.videoPath != null) {
          ok = await _applyTrim(item);
          if (ok) {
            final path = item.videoPath!;
            final token = ScratchpadHandle.tokenOf(path);
            ok = (await _quickCaptureApi.saveToDeviceFolder(
              treeUri: treeUri,
              displayName: name,
              mimeType: 'video/mp4',
              sessionToken: token,
              videoPath: token == null ? path : null,
            )).success;
            // Written: only now is the encrypted original destroyed and its key
            // forgotten (or the plain temp file wiped).
            if (ok) _discardVideoPath(path);
          }
        }
        if (!ok) {
          if (mounted) {
            _returnToReviewWithError(
              context.l10n.cameraCouldNotSaveCaptureMessage,
              mediaToSave,
              saved,
            );
          }
          return;
        }
        anyVideo = anyVideo || item.isVideo;
        saved.add(item);
        index++;
      }
      if (!mounted) return;
      await _finishWithoutVault(
        toast: context.l10n.quickCaptureSavedToDeviceToast(
          targets.deviceFolderName ?? '',
        ),
        isVideo: anyVideo,
      );
    } catch (e) {
      logSwallowed('QuickCapture._saveToDeviceFolder', e);
      if (mounted) {
        _returnToReviewWithError(
          context.l10n.cameraCouldNotSaveCaptureMessage,
          mediaToSave,
          saved,
        );
      }
    }
  }

  /// Tells the person and closes the screen after a save that involved no vault
  /// (so there is nothing to re-lock).
  Future<void> _finishWithoutVault({
    required String toast,
    required bool isVideo,
  }) async {
    if (!mounted) return;
    await _quickCaptureApi.showToast(toast);
    if (mounted) {
      Navigator.pop(context, (savedName: 'media', isVideo: isVideo));
    }
  }

  Future<void> _commitMediaToVault(List<CapturedMediaItem> mediaToSave) async {
    if (!await _ensureAppUnlockedForSave() || !mounted) return;

    final destination = await Navigator.push<CryptoDestination>(
      context,
      MaterialPageRoute(builder: (_) => const ShareDestinationSheet()),
    );
    if (destination == null || !mounted) return;
    if (!destination.isVault ||
        destination.container == null ||
        destination.relativePath == null) {
      return;
    }

    setState(() => _phase = _Phase.saving);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    final container = destination.container!;
    final vaultService = CameraVaultService(
      container: container,
      targetDirPath: destination.relativePath!,
      fileIoApi: captureFileIoApi,
      lifecycleApi: captureLifecycleApi,
    );

    final successfullySaved = <CapturedMediaItem>[];
    final opService = ref.read(fileOperationServiceProvider);
    try {
      String? firstName;
      bool hasVideo = false;

      for (final item in List<CapturedMediaItem>.from(mediaToSave)) {
        if (item.isPhoto && item.fullPhotoBytes != null) {
          final bytes = item.fullPhotoBytes!;
          if (!await vaultService.hasEnoughSpaceFor(bytes.length)) {
            if (mounted) {
              _returnToReviewWithError(
                context.l10n.cameraNotEnoughVaultSpaceMessage,
                mediaToSave,
                successfullySaved,
              );
            }
            return;
          }
          final name = await vaultService.nextAvailableName(isPhoto: true);
          final virtualPath = vaultService.buildVirtualPath(name);
          final ok = await cameraController.savePhotoToVault(
            bytes: bytes,
            volId: container.volId,
            virtualPath: virtualPath,
          );
          if (!ok || !await vaultService.finalizeVaultWrite(virtualPath)) {
            await vaultService.deleteFile(virtualPath);
            if (mounted) {
              _returnToReviewWithError(
                context.l10n.cameraCouldNotSaveCaptureMessage,
                mediaToSave,
                successfullySaved,
              );
            }
            return;
          }
          firstName ??= name;
          successfullySaved.add(item);
        } else if (item.isVideo && item.videoPath != null) {
          // An encrypted video is a scratchpad handle; a plain path only
          // appears when a recording could not be encrypted.
          final scratchpadToken = ScratchpadHandle.tokenOf(item.videoPath!);
          final hasTrim =
              item.trimStartMs > 0 ||
              (item.trimEndMs > 0 && item.trimEndMs < item.videoDurationMs);
          if (hasTrim) {
            if (scratchpadToken != null) {
              // Cut inside the scratchpad: the source is read decrypted in
              // memory, the result is re-encrypted and swapped in. If this
              // fails the untrimmed capture is untouched and nothing is saved
              // (saving something other than what was trimmed would be wrong).
              final cutMs = item.trimEndMs - item.trimStartMs;
              final trimmed = await _quickCaptureApi.trimSession(
                sessionToken: scratchpadToken,
                startMs: item.trimStartMs,
                endMs: item.trimEndMs,
              );
              if (!trimmed.success) {
                if (mounted) {
                  _returnToReviewWithError(
                    context.l10n.cameraCouldNotSaveCaptureMessage,
                    mediaToSave,
                    successfullySaved,
                  );
                }
                return;
              }
              item.videoPath = ScratchpadHandle.nextVersion(item.videoPath!);
              item.videoDurationMs = trimmed.durationMs > 0
                  ? trimmed.durationMs
                  : cutMs;
              item.trimStartMs = 0;
              item.trimEndMs = item.videoDurationMs;
            } else {
              final trimmed = await cameraController.trimVideo(
                videoPath: item.videoPath!,
                startMs: item.trimStartMs,
                endMs: item.trimEndMs,
              );
              if (trimmed != null) {
                item.videoPath = trimmed;
                item.trimStartMs = 0;
                item.trimEndMs = item.videoDurationMs;
              }
            }
          }
          final videoPath = item.videoPath!;
          final videoToken = ScratchpadHandle.tokenOf(videoPath);
          final videoBytes = videoToken != null
              ? await _quickCaptureApi.scratchpadSize(videoToken)
              : await vaultService.localFileSize(videoPath);
          if (videoBytes != null &&
              !await vaultService.hasEnoughSpaceFor(videoBytes)) {
            if (mounted) {
              _returnToReviewWithError(
                context.l10n.cameraNotEnoughVaultSpaceMessage,
                mediaToSave,
                successfullySaved,
              );
            }
            return;
          }
          // A failed earlier attempt may have left a partial file behind.
          await _clearIncompleteWrite(item, container.uri, vaultService);
          final name = await vaultService.nextAvailableName(isPhoto: false);
          final virtualPath = vaultService.buildVirtualPath(name);
          _incompleteWrites[item] = (
            containerUri: container.uri,
            virtualPath: virtualPath,
          );

          // Stage one: write the capture into the vault, then complete the
          // vault's own finishWrite. The encrypted original and its key are
          // not touched by either, so a failure here can always be retried.
          final written = videoToken != null
              ? (await _quickCaptureApi.finalizeSession(
                  sessionToken: videoToken,
                  volId: container.volId,
                  virtualPath: virtualPath,
                )).success
              : await cameraController.saveVideoToVault(
                  videoPath: videoPath,
                  volId: container.volId,
                  virtualPath: virtualPath,
                );
          if (!written || !await vaultService.finalizeVaultWrite(virtualPath)) {
            // Remove the incomplete destination file. If that cannot be done
            // now it stays recorded and is retried before the next attempt.
            if (await vaultService.deleteFile(virtualPath)) {
              _incompleteWrites.remove(item);
            }
            if (mounted) {
              _returnToReviewWithError(
                context.l10n.cameraCouldNotSaveCaptureMessage,
                mediaToSave,
                successfullySaved,
              );
            }
            return;
          }

          // Stage two: only now that the video is safely in the vault is the
          // encrypted original destroyed and its key forgotten.
          _incompleteWrites.remove(item);
          if (videoToken != null) {
            await _quickCaptureApi.discardSession(videoToken);
          } else {
            await cameraController.discardVideo(videoPath);
          }
          firstName ??= name;
          hasVideo = true;
          successfullySaved.add(item);
        }
      }

      await _relockAndFinish(
        destination: destination,
        savedName: firstName ?? 'media',
        isVideo: hasVideo,
      );
    } catch (_) {
      if (mounted) {
        _returnToReviewWithError(
          context.l10n.cameraCouldNotSaveCaptureMessage,
          mediaToSave,
          successfullySaved,
        );
      }
    } finally {
      if (successfullySaved.isNotEmpty) {
        opService.notifyVolumeContentChanged(container.volId);
      }
    }
  }

  void _returnToReviewWithError(
    String message,
    List<CapturedMediaItem> mediaToSave,
    List<CapturedMediaItem> successfullySaved,
  ) {
    for (final item in successfullySaved) {
      mediaToSave.remove(item);
      capturedMedia.remove(item);
    }
    if (!mounted) return;
    showErrorToast(message);
    setState(() => _phase = _Phase.reviewing);
  }

  /// Applies the "after saving" lock policy to the vault the capture was
  /// saved into, tells the person, and closes the screen.
  Future<void> _relockAndFinish({
    required CryptoDestination destination,
    required String savedName,
    required bool isVideo,
  }) async {
    final container = destination.container!;
    final settings = await ref.read(appSettingsServiceProvider).loadSettings();
    final shouldRelock = switch (settings.quickActionLockMode) {
      QuickActionLockMode.alwaysLock => true,
      QuickActionLockMode.leaveAsFound => destination.wasInitiallyLocked,
      QuickActionLockMode.leaveOpen => false,
    };

    if (shouldRelock) {
      await captureLifecycleApi.lockContainer(container.uri);
    }

    if (mounted) {
      await _quickCaptureApi.showToast(
        context.l10n.quickCaptureSavedToast(savedName, destination.displayName),
      );
      if (!mounted) return;
      Navigator.pop(context, (savedName: savedName, isVideo: isVideo));
    }
  }

  /// Asks for the vault a segmented recording saves into, unlocking the app
  /// and the vault if needed. Null when the person backs out.
  Future<CryptoDestination?> _pickSegmentDestination() async {
    if (!await _ensureAppUnlockedForSave() || !mounted) return null;
    final destination = await Navigator.push<CryptoDestination>(
      context,
      MaterialPageRoute(builder: (_) => const ShareDestinationSheet()),
    );
    if (destination == null || !mounted) return null;
    if (!destination.isVault ||
        destination.container == null ||
        destination.relativePath == null) {
      return null;
    }
    return destination;
  }

  @override
  Future<void> startVideoRecording() async {
    if (!cameraController.isInitialized ||
        isEncrypting ||
        captureIsRecording ||
        isStartingVideo) {
      return;
    }

    if (captureControls.segmentMinutes > 0) {
      await _startSegmentedRecording();
      return;
    }

    captureSessionController.setStartingVideo(true);
    try {
      final session = await _quickCaptureApi.openSession();
      if (session == null) {
        if (!mounted) return;
        showErrorToast(context.l10n.cameraRecordingFailedMessage);
        return;
      }
      _recordingScratchpad = session;

      await cameraController.setOrientationDegrees(
        await computePreviewRotationDegrees(),
      );

      final result = await cameraController.startVideoRecordingToScratchpad(
        sessionToken: session.sessionToken,
        scratchpadPath: session.scratchpadPath,
        frameRate: effectiveVideoFrameRate(
          captureControls.videoFrameRate,
          captureSession.videoFrameRates,
        ),
      );

      if (!result.success) {
        await _quickCaptureApi.discardSession(session.sessionToken);
        _recordingScratchpad = null;
        if (!mounted) return;
        showErrorToast(
          result.error ?? context.l10n.cameraRecordingFailedMessage,
        );
        return;
      }

      recordingStart = DateTime.now();
      startRecordingClock(snapshotAvailable: result.snapshotAvailable);
      captureIsRecording = true;
      if (!mounted) return;
      _pauseAutoLockForRecording();
      captureSessionController.startRecording();
      unawaited(captureFileIoApi.setKeepScreenOn(true));

      // Keeps the camera and microphone alive when the app leaves the screen
      // or the screen locks. Started now, while the app is still in front:
      // Android does not allow it from the background.
      _backgroundRecordingVolId = _kQuickCaptureVolId;
      _backgroundRecordingActive = await captureFileIoApi.startBackgroundRecording(
        volId: _kQuickCaptureVolId,
        containerName: '',
      );
    } catch (e) {
      if (mounted) {
        showErrorToast(
          context.l10n.cameraRecordingFailedWithReasonMessage('$e'),
        );
      }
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
    final wasRecordingInBackground = _backgroundRecordingActive;
    recordingStart = null;
    if (mounted) {
      setState(() => captureIsRecording = false);
    } else {
      captureIsRecording = false;
    }
    _resumeAutoLockAfterRecording();

    // A plain recording is encrypted into its scratchpad as it stops, which
    // takes a moment for a long video: block the controls and say so meanwhile.
    final encryptsOnStop = !_segmentedRecording;
    if (encryptsOnStop && mounted) {
      captureSessionController.setEncrypting(
        true,
        label: context.l10n.savingLabel,
      );
    }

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

      final session = _recordingScratchpad;
      _recordingScratchpad = null;
      if (elapsedMs < 500 || !result.success || result.videoPath == null) {
        if (session != null) {
          await _quickCaptureApi.discardSession(session.sessionToken);
        }
        if (result.videoPath != null) {
          final path = result.videoPath!;
          final token = ScratchpadHandle.tokenOf(path);
          if (token != null) {
            await _quickCaptureApi.discardSession(token);
          } else {
            await cameraController.discardVideo(path);
          }
        }
        if (mounted) {
          showErrorToast(context.l10n.cameraRecordingTooShortMessage);
        }
        return;
      }

      // Normally the video comes back as an encrypted scratchpad handle. If
      // the native side could not encrypt it, the recording is handed on as a
      // plain temp file instead (so it is not lost) and the scratchpad opened
      // for it is not needed.
      if (session != null && !ScratchpadHandle.isHandle(result.videoPath!)) {
        await _quickCaptureApi.discardSession(session.sessionToken);
      }

      final recorded = CapturedMediaItem.video(
        videoPath: result.videoPath!,
        videoDurationMs: result.durationMs,
        thumbnailBytes: result.thumbnail ?? Uint8List(0),
      );
      setState(() {
        capturedMedia.add(recorded);
        if (isFirstMedia && captureOpensReviewOnFirstMedia) {
          _phase = _Phase.reviewing;
        }
      });
      if (captureStashesInstantly) unawaited(stashCapturedItem(recorded));
    } catch (e) {
      final session = _recordingScratchpad;
      if (session != null) {
        await _quickCaptureApi.discardSession(session.sessionToken);
      }
      _recordingScratchpad = null;
      if (mounted) {
        showErrorToast(
          context.l10n.cameraCouldNotSaveRecordingWithReasonMessage('$e'),
        );
      }
    } finally {
      if (encryptsOnStop && mounted) {
        captureSessionController.setEncrypting(false);
      }
      _segmentedRecording = false;
      unawaited(captureFileIoApi.setKeepScreenOn(false));
      if (_backgroundRecordingActive) {
        _backgroundRecordingActive = false;
        unawaited(captureFileIoApi.stopBackgroundRecording());
      }
      if (wasRecordingInBackground &&
          (lastLifecycleState == AppLifecycleState.paused ||
              lastLifecycleState == AppLifecycleState.hidden)) {
        // The recording ended while the app was away (the notification's Stop
        // button). The service that protected the camera is gone now, so let
        // the camera go as well, as when the app left the screen, and reopen it
        // when the user comes back.
        backgroundingFuture = _handleGoingBackground();
      }
    }
  }

  // --- Segmented recording: destination, collecting and saving parts ----------

  Future<void> _startSegmentedRecording() async {
    final segmentSeconds = captureControls.segmentMinutes * 60;
    captureSessionController.setStartingVideo(true);
    try {
      final destination = await _pickSegmentDestination();
      // Unlocking the vault can take the app to the background, which closes
      // the camera; a new tap on record starts over once it has reopened.
      if (destination == null || !mounted || !cameraController.isInitialized) {
        return;
      }
      final container = destination.container!;
      final vaultService = CameraVaultService(
        container: container,
        targetDirPath: destination.relativePath!,
        fileIoApi: captureFileIoApi,
        lifecycleApi: captureLifecycleApi,
      );
      final groupStart = await vaultService.segmentGroupStart(
        prefix: 'VID_',
        ext: '.mp4',
        at: DateTime.now(),
      );
      if (!mounted) return;

      await cameraController.setOrientationDegrees(
        await computePreviewRotationDegrees(),
      );
      final result = await cameraController.startVideoRecording(
        volId: container.volId,
        virtualPath: vaultService.buildVirtualPath(
          vaultService.segmentName(
            prefix: 'VID_',
            ext: '.mp4',
            groupStart: groupStart,
            index: 1,
          ),
        ),
        segmentSeconds: segmentSeconds,
        frameRate: effectiveVideoFrameRate(
          captureControls.videoFrameRate,
          captureSession.videoFrameRates,
        ),
      );
      if (!result.success) {
        if (!mounted) return;
        showErrorToast(
          result.error ?? context.l10n.cameraRecordingFailedMessage,
        );
        return;
      }

      _segmentedRecording = true;
      _segmentDestination = destination;
      _segmentVaultService = vaultService;
      _segmentGroupStart = groupStart;
      _segmentIndex = 0;
      _firstSegmentName = null;
      _segmentSpaceWarned = false;
      _segmentChain = Future<void>.value();

      recordingStart = DateTime.now();
      startRecordingClock(snapshotAvailable: result.snapshotAvailable);
      captureIsRecording = true;
      if (!mounted) return;
      _pauseAutoLockForRecording();
      captureSessionController.startRecording();
      unawaited(captureFileIoApi.setKeepScreenOn(true));

      // Keeps the camera and microphone alive when the app leaves the screen
      // or the screen locks. Started now, while the app is still in front.
      // The vault is known here, so the notification can name it.
      _backgroundRecordingVolId = container.volId;
      _backgroundRecordingActive = await captureFileIoApi.startBackgroundRecording(
        volId: container.volId,
        containerName: container.displayName,
      );
    } catch (e) {
      _segmentedRecording = false;
      if (mounted) {
        showErrorToast(
          context.l10n.cameraRecordingFailedWithReasonMessage('$e'),
        );
      }
    } finally {
      captureSessionController.setStartingVideo(false);
      if (pendingStopAfterStart) {
        pendingStopAfterStart = false;
        if (captureIsRecording) unawaited(stopVideoRecording());
      }
    }
  }

  @override
  void onVideoSegmentEvent() {
    if (!_segmentedRecording) return;
    unawaited(_collectVideoSegments());
  }

  /// Picks up every part the recorder has closed and saves each into the
  /// chosen vault. Safe to call at any time; calls queue up and run in turn.
  Future<void> _collectVideoSegments() {
    final next = _segmentChain.then((_) async {
      final parts = await cameraController.takeVideoSegments();
      for (final part in parts) {
        await _saveVideoSegment(path: part.path, durationMs: part.durationMs);
      }
    }).catchError((Object e) {
      logSwallowed('quickCollectVideoSegments', e);
    });
    _segmentChain = next;
    return next;
  }

  /// Saves one finished part into the vault under the next part name and
  /// wipes its temp file. Returns false when it could not be saved; the part
  /// then waits in the tray (nothing is lost) and the recording stops, since
  /// every further part would most likely fail the same way. The review
  /// screen lets the person free up space and save it, or discard it.
  Future<bool> _saveVideoSegment({
    required String path,
    required int durationMs,
  }) async {
    final service = _segmentVaultService;
    final container = _segmentDestination?.container;
    if (service == null || container == null || !mounted) {
      unawaited(cameraController.discardVideo(path));
      return false;
    }

    final bytes = await service.localFileSize(path);
    final enoughSpace =
        bytes == null || await service.hasEnoughSpaceFor(bytes);
    var saved = false;
    String? name;
    if (enoughSpace) {
      final index = _segmentIndex + 1;
      name = service.segmentName(
        prefix: 'VID_',
        ext: '.mp4',
        groupStart: _segmentGroupStart ?? DateTime.now(),
        index: index,
      );
      final virtualPath = service.buildVirtualPath(name);
      saved = await cameraController.saveVideoToVault(
            videoPath: path,
            volId: container.volId,
            virtualPath: virtualPath,
          ) &&
          await service.finalizeVaultWrite(virtualPath);
      if (!saved) await service.deleteFile(virtualPath);
    }

    if (saved && name != null) {
      await cameraController.discardVideo(path);
      _segmentIndex++;
      _firstSegmentName ??= name;
      return true;
    }

    if (!mounted) {
      unawaited(cameraController.discardVideo(path));
      return false;
    }
    setState(() {
      capturedMedia.add(
        CapturedMediaItem.video(
          videoPath: path,
          videoDurationMs: durationMs,
          thumbnailBytes: Uint8List(0),
        ),
      );
    });
    if (!_segmentSpaceWarned) {
      _segmentSpaceWarned = true;
      showErrorToast(
        enoughSpace
            ? context.l10n.cameraCouldNotSaveCaptureMessage
            : context.l10n.cameraSegmentSpaceMessage,
      );
    }
    if (captureIsRecording) unawaited(stopVideoRecording());
    return false;
  }

  /// Ends a segmented recording: every part closed since the last pickup,
  /// then the last one, is saved into the vault chosen at the start, with no
  /// review. Then the vault gets the usual after-quick-capture lock policy
  /// and the screen closes. A part that could not be saved goes to the review
  /// screen instead.
  Future<void> _finishSegmentedRecording({
    required bool success,
    required String? videoPath,
    required int durationMs,
  }) async {
    if (mounted) setState(() => _phase = _Phase.saving);
    await _collectVideoSegments();
    if (success && videoPath != null) {
      // A short last part is still real footage, so it is kept.
      await _saveVideoSegment(path: videoPath, durationMs: durationMs);
    } else if (videoPath != null) {
      await cameraController.discardVideo(videoPath);
    }
    final destination = _segmentDestination;
    final savedName = _firstSegmentName;
    if (!mounted) return;

    if (capturedMedia.isNotEmpty) {
      setState(() => _phase = _Phase.reviewing);
      return;
    }
    if (savedName == null || destination == null) {
      setState(() => _phase = _Phase.camera);
      showErrorToast(context.l10n.cameraRecordingTooShortMessage);
      return;
    }
    await _relockAndFinish(
      destination: destination,
      savedName: savedName,
      isVideo: true,
    );
  }

  void _discardAllMedia() {
    for (final item in capturedMedia) {
      if (_stashing.contains(item)) continue;
      if (item.isVideo && item.videoPath != null) {
        _discardVideoPath(item.videoPath!);
      }
    }
    _incompleteWrites.clear();
    final session = _recordingScratchpad;
    _recordingScratchpad = null;
    if (session != null) {
      unawaited(_quickCaptureApi.discardSession(session.sessionToken));
    }
    setState(() {
      capturedMedia.removeWhere((item) => !_stashing.contains(item));
      _phase = _Phase.camera;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    ref.watch(cameraCaptureControlsProvider(_quickCaptureControlsKey));
    ref.watch(cameraCaptureSessionProvider(_quickCaptureSessionKey));

    final isReviewing = _phase == _Phase.reviewing && capturedMedia.isNotEmpty;
    final canPop = !isReviewing &&
        !captureIsRecording &&
        !isEncrypting &&
        !captureIsCountingDown &&
        _phase != _Phase.saving &&
        capturedMedia.isEmpty &&
        pendingPhotoCount == 0;

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (isReviewing) {
          setState(() => _phase = _Phase.camera);
        } else if (capturedMedia.isNotEmpty) {
          HapticFeedback.lightImpact();
          _backWithCapturedMedia();
        }
      },
      child: isReviewing
          ? CameraMediaReviewView(
              initialMedia: capturedMedia,
              iconTurns: captureIconTurns,
              onMediaChanged: (updated) {
                _discardRemovedVideos(updated);
                setState(() {
                  capturedMedia
                    ..clear()
                    ..addAll(updated);
                  if (capturedMedia.isEmpty) {
                    _phase = _Phase.camera;
                  }
                });
              },
              onDiscard: _discardAllMedia,
              onTakeMoreMedia: () {
                setState(() => _phase = _Phase.camera);
              },
              onSaveMedia: _commitAllMediaToVault,
              onSaveMediaAskingWhere: (media) =>
                  _commitAllMediaToVault(media, chooseTarget: true),
            )
          : Scaffold(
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
                            child: CameraPreviewView(
                              textureId: cameraController.textureId!,
                              previewWidth: cameraController.previewWidth,
                              previewHeight: cameraController.previewHeight,
                              sensorOrientation: cameraController.sensorOrientation,
                              displayRotation: captureDisplayRotation,
                              frameAspectRatio: cameraPreviewFrameAspectRatio(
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

                  if (_phase == _Phase.camera)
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

                  if (_phase == _Phase.camera) ...[
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: CameraTopControlsBar(
                        isVideoMode: captureControls.isVideoMode,
                        isRecording: captureIsRecording,
                        isPaused: captureIsPaused,
                        isCountingDown: captureIsCountingDown,
                        timerText: captureTimerText,
                        videoQuality: captureControls.videoQuality,
                        photoResolution: captureControls.photoResolution,
                        photoResolutions: captureSession.photoResolutions,
                        videoQualities: captureSession.videoQualities,
                        selectedAspectRatio: captureControls.aspectRatio,
                        onAspectRatioChanged: captureControlsController.selectAspectRatio,
                        timerDelaySeconds: captureControls.timerDelaySeconds,
                        flashMode: captureControls.flashMode,
                        hasFlash: captureHasFlash,
                        iconTurns: captureIconTurns,
                        onClose: () {
                          if (_phase == _Phase.saving) return;
                          Navigator.pop(context);
                        },
                        onVideoQualityChanged: changeQuality,
                        onPhotoResolutionChanged: changePhotoResolution,
                        onCycleTimerDelay: captureControlsController.cycleTimerDelay,
                        continuousCapture: captureControls.continuousCapture,
                        onToggleContinuousCapture:
                            captureControlsController.toggleContinuousCapture,
                        onOpenSaveBehavior:
                            _saveTargets != null &&
                                quickCaptureOffersExtraTargets(_saveTargets!)
                            ? _openSaveBehaviorSheet
                            : null,
                        saveBehaviorIcon: _saveTargets == null
                            ? Icons.save_outlined
                            : _saveBehaviorIndicator(_saveTargets!).icon,
                        saveBehaviorActive: _saveTargets != null &&
                            _saveBehaviorIndicator(_saveTargets!).active,
                        saveBehaviorTooltip:
                            context.l10n.quickCaptureDefaultTargetTitle,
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
                          unawaited(applyFlash(cameraController, nextMode, logTag: 'QuickCaptureScreen'));
                        },
                        onPhotoTorchActivated: () {
                          final mode = captureControlsController.activatePhotoTorch();
                          if (mode != null) {
                            unawaited(applyFlash(cameraController, mode, logTag: 'QuickCaptureScreen'));
                          }
                        },
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: buildBottomControls(),
                    ),

                    if (isLandscape && (capturedMedia.isNotEmpty || pendingPhotoCount > 0) && !captureIsRecording && !captureIsCountingDown)
                      Positioned(
                        left: 16.0 + MediaQuery.paddingOf(context).left,
                        bottom: 76.0 + MediaQuery.paddingOf(context).bottom,
                        child: buildCapturedMediaTray(),
                      ),
                  ],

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

                  if (isEncrypting || _phase == _Phase.saving)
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
                                _phase == _Phase.saving
                                    ? context.l10n.savingLabel
                                    : busyLabel,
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
