import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/app/app_navigator_key.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/features/camera/audio_capture_screen.dart';
import 'package:vaultexplorer/features/camera/background/background_audio_recording.dart';
import 'package:vaultexplorer/features/camera/background/background_capture_host.dart';
import 'package:vaultexplorer/features/camera/background/background_video_recording.dart';
import 'package:vaultexplorer/features/camera/camera_capture_screen.dart';
import 'package:vaultexplorer/features/camera/vault_audio_recorder_controller.dart'
    show formatAudioDuration;

/// Wraps the app (inside `MaterialApp.builder`, like `PictureInPictureLayer`)
/// and draws the small recording bar over everything while a recording carries
/// on without its capture screen.
///
/// The bar shows what is being recorded and for how long, can pause and stop
/// the recording, and takes the person back to the capture screen when it is
/// tapped. It can be dragged out of the way.
///
/// Mounted above the navigator, so, as with the floating video player, there are
/// no tooltips here (a tooltip needs an `Overlay`, which lives below this
/// widget): the buttons carry semantic labels instead.
class BackgroundCaptureLayer extends ConsumerStatefulWidget {
  const BackgroundCaptureLayer({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackgroundCaptureLayer> createState() =>
      _BackgroundCaptureLayerState();
}

class _BackgroundCaptureLayerState
    extends ConsumerState<BackgroundCaptureLayer> {
  @override
  void initState() {
    super.initState();
    BackgroundCaptureHost.instance.reopenHandler = _reopen;
  }

  @override
  void dispose() {
    final host = BackgroundCaptureHost.instance;
    if (host.reopenHandler == _reopen) host.reopenHandler = null;
    super.dispose();
  }

  /// Opens the capture screen that takes [session] back. The screen releases
  /// the session from the host itself, as it starts.
  bool _reopen(BackgroundCaptureSession session) {
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return false;
    switch (session.kind) {
      case BackgroundCaptureKind.video:
        unawaited(
          navigator
              .push<CameraCaptureResult>(
                MaterialPageRoute(
                  builder: (_) => CameraCaptureScreen(
                    container: session.container,
                    targetDirPath: session.targetDirPath,
                    resumeRecording: session as BackgroundVideoRecording,
                  ),
                ),
              )
              .then(_onCameraResult),
        );
      case BackgroundCaptureKind.audio:
        unawaited(
          navigator
              .push<String>(
                MaterialPageRoute(
                  builder: (_) => AudioCaptureScreen(
                    container: session.container,
                    targetDirPath: session.targetDirPath,
                    resumeRecording: session as BackgroundAudioRecording,
                  ),
                ),
              )
              .then(_onAudioResult),
        );
    }
    return true;
  }

  /// The browser view that started the capture is not waiting for this result
  /// (it was left behind when the recording went to the background), so the
  /// follow-up it would have done happens here.
  void _onCameraResult(CameraCaptureResult? captured) {
    if (captured == null || !mounted) return;
    BackgroundCaptureHost.followSaves(
      captured.backgroundSaves,
      ref.read(fileOperationServiceProvider),
    );
    final stillSaving = captured.backgroundSaves.any(
      (op) =>
          op.status == FileOperationStatus.pending ||
          op.status == FileOperationStatus.running,
    );
    final l10n = context.l10n;
    BackgroundCaptureHost.instance.showMessage(
      stillSaving
          ? l10n.savingLabel
          : captured.isVideo
          ? l10n.videoCapturedEncrypted
          : l10n.photoCapturedEncrypted,
    );
  }

  void _onAudioResult(String? savedName) {
    if (savedName == null || !mounted) return;
    BackgroundCaptureHost.instance.showMessage(
      context.l10n.audioCapturedEncrypted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        ValueListenableBuilder<BackgroundCaptureSession?>(
          valueListenable: BackgroundCaptureHost.instance.sessionListenable,
          builder: (context, session, _) {
            if (session == null) return const SizedBox.shrink();
            return Positioned.fill(
              // The key restarts the bar's own state (position, timer) for
              // each new recording.
              child: _RecordingBar(key: ObjectKey(session), session: session),
            );
          },
        ),
      ],
    );
  }
}

class _RecordingBar extends StatefulWidget {
  const _RecordingBar({super.key, required this.session});

  final BackgroundCaptureSession session;

  @override
  State<_RecordingBar> createState() => _RecordingBarState();
}

class _RecordingBarState extends State<_RecordingBar> {
  /// Where the bar sits inside the safe area: top centre until dragged.
  Alignment _alignment = const Alignment(0, -1);
  final GlobalKey _barKey = GlobalKey();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // The elapsed time changes without the session announcing it.
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _drag(DragUpdateDetails details, Size area) {
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(200, 44);
    final freeWidth = area.width - size.width;
    final freeHeight = area.height - size.height;
    setState(() {
      _alignment = Alignment(
        freeWidth <= 0
            ? 0
            : (_alignment.x + details.delta.dx / (freeWidth / 2)).clamp(
                -1.0,
                1.0,
              ),
        freeHeight <= 0
            ? -1
            : (_alignment.y + details.delta.dy / (freeHeight / 2)).clamp(
                -1.0,
                1.0,
              ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: _alignment,
              child: GestureDetector(
                onPanUpdate: (details) => _drag(details, constraints.biggest),
                child: ListenableBuilder(
                  listenable: session,
                  builder: (context, _) =>
                      _buildBar(context, session, key: _barKey),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBar(
    BuildContext context,
    BackgroundCaptureSession session, {
    Key? key,
  }) {
    final l10n = context.l10n;
    final isVideo = session.kind == BackgroundCaptureKind.video;
    final busy = session.isStopping;
    final reviewing = session.needsReview;
    final paused = session.isPaused;
    final canAct = !busy && !reviewing;

    final label = isVideo
        ? l10n.backgroundRecordingVideoLabel
        : l10n.backgroundRecordingAudioLabel;
    final pauseLabel = paused
        ? (isVideo
              ? l10n.cameraResumeRecordingTooltip
              : l10n.audioRecordingResumeTooltip)
        : (isVideo
              ? l10n.cameraPauseRecordingTooltip
              : l10n.audioRecordingPauseTooltip);

    return Material(
      key: key,
      color: Colors.black87,
      elevation: 8,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            // Not while a stop is in flight: the screen taking the recording
            // back in the middle of it would have nothing consistent to take.
            onTap: busy ? null : BackgroundCaptureHost.instance.reopen,
            child: Semantics(
              button: true,
              label: '$label. ${l10n.backgroundRecordingReturnLabel}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 14,
                  end: 8,
                  top: 10,
                  bottom: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      paused
                          ? Icons.pause_circle_filled_rounded
                          : Icons.fiber_manual_record_rounded,
                      size: 14,
                      color: paused ? Colors.amber : Colors.redAccent,
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isVideo ? Icons.videocam_rounded : Icons.mic_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatAudioDuration(session.elapsed.inMilliseconds),
                      style: TextStyle(
                        color: paused ? Colors.amber : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canAct) ...[
            _BarButton(
              icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              label: pauseLabel,
              onPressed: () => unawaited(session.togglePause()),
            ),
            _BarButton(
              icon: Icons.stop_rounded,
              label: l10n.backgroundRecordingStopLabel,
              color: Colors.redAccent,
              onPressed: () => unawaited(session.stopAndSave()),
            ),
            const SizedBox(width: 4),
          ] else
            const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // No tooltip (there is no Overlay above this widget); the icon's semantic
    // label is what a screen reader announces for the button.
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, semanticLabel: label),
      iconSize: 22,
      color: color,
      visualDensity: VisualDensity.compact,
    );
  }
}
