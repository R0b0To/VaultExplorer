import 'dart:async';
import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;

part 'camera_capture_controls_controller.g.dart';

/// Part lengths offered for segmented recording, in minutes. 0 means off.
const List<int> kSegmentMinuteOptions = [0, 1, 5, 10, 30];

/// Upper bound accepted when reading a persisted value back.
const int kMaxSegmentMinutes = 240;

/// Upper bound accepted when reading a persisted frame rate back.
const int kMaxVideoFrameRate = 240;

/// The frame rate to start a recording with: [chosen] when the camera offers
/// it as a fixed rate, otherwise 0 (the adaptive rate, which is always
/// possible). Guards against a saved choice that this camera does not have,
/// e.g. after switching from the back to the front camera.
int effectiveVideoFrameRate(int chosen, List<int> offered) =>
    chosen > 0 && offered.contains(chosen) ? chosen : 0;

class CameraCaptureControlsState {
  const CameraCaptureControlsState({
    this.isVideoMode = false,
    this.flashMode = 'auto',
    this.videoQuality = 'fhd',
    this.photoResolution = 'max',
    this.timerDelaySeconds = 0,
    this.aspectRatio = 4 / 3,
    this.preferredFacing = 'back',
    this.continuousCapture = false,
    this.segmentMinutes = 0,
    this.videoFrameRate = 0,
  });

  final bool isVideoMode;
  final String flashMode;
  final String videoQuality;
  final String photoResolution;
  final int timerDelaySeconds;
  final double aspectRatio;
  final String preferredFacing;

  /// Stay on the camera after a capture instead of jumping to the review
  /// screen. Everything captured piles up in the tray and is reviewed and
  /// saved in one go whenever the user opens it.
  final bool continuousCapture;

  /// Length of one part of a segmented recording, in minutes. 0 records one
  /// normal file that is reviewed before it is saved.
  final int segmentMinutes;

  /// Frame rate for video recording. 0 is adaptive: up to 30 fps, lower in dim
  /// light so the picture stays bright. Any other value is a fixed rate that
  /// the camera must offer (see [effectiveVideoFrameRate]).
  final int videoFrameRate;

  CameraCaptureControlsState copyWith({
    bool? isVideoMode,
    String? flashMode,
    String? videoQuality,
    String? photoResolution,
    int? timerDelaySeconds,
    double? aspectRatio,
    String? preferredFacing,
    bool? continuousCapture,
    int? segmentMinutes,
    int? videoFrameRate,
  }) => CameraCaptureControlsState(
    isVideoMode: isVideoMode ?? this.isVideoMode,
    flashMode: flashMode ?? this.flashMode,
    videoQuality: videoQuality ?? this.videoQuality,
    photoResolution: photoResolution ?? this.photoResolution,
    timerDelaySeconds: timerDelaySeconds ?? this.timerDelaySeconds,
    aspectRatio: aspectRatio ?? this.aspectRatio,
    preferredFacing: preferredFacing ?? this.preferredFacing,
    continuousCapture: continuousCapture ?? this.continuousCapture,
    segmentMinutes: segmentMinutes ?? this.segmentMinutes,
    videoFrameRate: videoFrameRate ?? this.videoFrameRate,
  );

  Map<String, dynamic> toJson() => {
    'isVideoMode': isVideoMode,
    'flashMode': flashMode,
    'videoQuality': videoQuality,
    'photoResolution': photoResolution,
    'timerDelaySeconds': timerDelaySeconds,
    'aspectRatio': aspectRatio,
    'preferredFacing': preferredFacing,
    'continuousCapture': continuousCapture,
    'segmentMinutes': segmentMinutes,
    'videoFrameRate': videoFrameRate,
  };

  factory CameraCaptureControlsState.fromJson(Map<String, dynamic> json) =>
      CameraCaptureControlsState(
        isVideoMode: json['isVideoMode'] as bool? ?? false,
        flashMode: json['flashMode'] as String? ?? 'auto',
      videoQuality: json['videoQuality'] as String? ?? 'fhd',
      photoResolution: json['photoResolution'] as String? ?? 'max',
      timerDelaySeconds: (json['timerDelaySeconds'] as num?)?.toInt() ?? 0,
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 4 / 3,
      preferredFacing: json['preferredFacing'] as String? ?? 'back',
      continuousCapture: json['continuousCapture'] as bool? ?? false,
      segmentMinutes: ((json['segmentMinutes'] as num?)?.toInt() ?? 0).clamp(
        0,
        kMaxSegmentMinutes,
      ),
      videoFrameRate: ((json['videoFrameRate'] as num?)?.toInt() ?? 0).clamp(
        0,
        kMaxVideoFrameRate,
      ),
    );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CameraCaptureControlsState &&
          runtimeType == other.runtimeType &&
          isVideoMode == other.isVideoMode &&
          flashMode == other.flashMode &&
          videoQuality == other.videoQuality &&
          photoResolution == other.photoResolution &&
          timerDelaySeconds == other.timerDelaySeconds &&
          aspectRatio == other.aspectRatio &&
          preferredFacing == other.preferredFacing &&
          continuousCapture == other.continuousCapture &&
          segmentMinutes == other.segmentMinutes &&
          videoFrameRate == other.videoFrameRate;

  @override
  int get hashCode => Object.hash(
    isVideoMode,
    flashMode,
    videoQuality,
    photoResolution,
    timerDelaySeconds,
    aspectRatio,
    preferredFacing,
    continuousCapture,
    segmentMinutes,
    videoFrameRate,
  );
}

@Riverpod(keepAlive: true)
class CameraCaptureControls extends _$CameraCaptureControls {
  static const String storageKeyPrefix = 'camera_capture_controls_';
  static final Map<String, CameraCaptureControlsState> cachedStates = {};

  /// Overrides for testing without platform channels
  static Future<String?> Function(String key)? storageReadOverride;
  static Future<void> Function(String key, String value)? storageWriteOverride;

  @override
  CameraCaptureControlsState build(String sessionKey) {
    final initial = cachedStates[sessionKey] ?? const CameraCaptureControlsState();
    unawaited(_loadFromStorage(sessionKey));
    return initial;
  }

  Future<void> loadPersisted() async {
    await _loadFromStorage(sessionKey);
  }

  Future<void> _loadFromStorage(String key) async {
    try {
      final String? raw;
      if (storageReadOverride != null) {
        raw = await storageReadOverride!('$storageKeyPrefix$key');
      } else {
        raw = await AppSecureStorage.instance.read(key: '$storageKeyPrefix$key');
      }
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final loaded = CameraCaptureControlsState.fromJson(map);
        cachedStates[key] = loaded;
        state = loaded;
      }
    } catch (e) {
      logSwallowed('_loadFromStorage', e);
    }
  }

  Future<void> _persistState() async {
    cachedStates[sessionKey] = state;
    try {
      final jsonStr = jsonEncode(state.toJson());
      if (storageWriteOverride != null) {
        await storageWriteOverride!('$storageKeyPrefix$sessionKey', jsonStr);
      } else {
        await AppSecureStorage.instance.write(
          key: '$storageKeyPrefix$sessionKey',
          value: jsonStr,
        );
      }
    } catch (e) {
      logSwallowed('_persistState', e);
    }
  }

  void selectVideoQuality(String value) {
    if (state.videoQuality == value) return;
    state = state.copyWith(videoQuality: value);
    _persistState();
  }

  void selectPhotoResolution(String value) {
    if (state.photoResolution == value) return;
    state = state.copyWith(photoResolution: value);
    _persistState();
  }

  void setVideoMode(bool value) {
    if (state.isVideoMode == value) return;
    state = state.copyWith(
      isVideoMode: value,
      flashMode: value ? 'off' : 'auto',
    );
    _persistState();
  }

  /// A photo-mode long press selects and persists constant torch mode.
  String? activatePhotoTorch() {
    if (state.isVideoMode || state.flashMode == 'torch') return null;
    state = state.copyWith(flashMode: 'torch');
    _persistState();
    return 'torch';
  }

  void cycleTimerDelay() {
    final next = switch (state.timerDelaySeconds) {
      0 => 3,
      3 => 10,
      _ => 0,
    };
    state = state.copyWith(timerDelaySeconds: next);
    _persistState();
  }

  /// Photo mode cycles auto -> on -> off. In video mode, the control toggles
  /// the torch on or off.
  String cyclePhotoFlashMode() {
    final next = state.isVideoMode
        ? (state.flashMode == 'torch' ? 'off' : 'torch')
        : switch (state.flashMode) {
            'auto' => 'on',
            'on' => 'off',
            'torch' => 'off',
            _ => 'auto',
          };
    state = state.copyWith(flashMode: next);
    _persistState();
    return next;
  }

  void selectAspectRatio(double value) {
    if ((state.aspectRatio - value).abs() < 0.001) return;
    state = state.copyWith(aspectRatio: value);
    _persistState();
  }

  void setPreferredFacing(String value) {
    if (state.preferredFacing == value) return;
    state = state.copyWith(preferredFacing: value);
    _persistState();
  }

  void toggleContinuousCapture() {
    state = state.copyWith(continuousCapture: !state.continuousCapture);
    _persistState();
  }

  /// Picks the video frame rate (0 = adaptive).
  void selectVideoFrameRate(int value) {
    final clamped = value.clamp(0, kMaxVideoFrameRate);
    if (state.videoFrameRate == clamped) return;
    state = state.copyWith(videoFrameRate: clamped);
    _persistState();
  }

  /// Picks the part length of a segmented recording (0 = off).
  void selectSegmentMinutes(int value) {
    final clamped = value.clamp(0, kMaxSegmentMinutes);
    if (state.segmentMinutes == clamped) return;
    state = state.copyWith(segmentMinutes: clamped);
    _persistState();
  }
}
