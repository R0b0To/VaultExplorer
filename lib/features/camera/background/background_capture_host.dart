import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/app/app_navigator_key.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

/// What a [BackgroundCaptureSession] is recording.
enum BackgroundCaptureKind { video, audio }

/// A recording that carries on while its capture screen is closed.
///
/// The capture screens are routes, and a route cannot outlive its `State`. So
/// when the person leaves a screen mid-recording, the screen hands the live
/// recording over to one of these and pops. The session keeps it going with no
/// UI of its own, answers the floating recording bar ([BackgroundCaptureLayer])
/// and the lock / notification stop paths, and gives the recording back when
/// the person returns to it ([BackgroundCaptureHost.release]).
///
/// Implementations are [BackgroundVideoRecording] and
/// [BackgroundAudioRecording].
abstract class BackgroundCaptureSession extends ChangeNotifier {
  BackgroundCaptureKind get kind;

  /// The vault the recording is being saved into, and the folder in it.
  MountedContainer get container;
  String get targetDirPath;

  /// How much has been recorded so far, pauses not counted.
  Duration get elapsed;

  bool get isPaused;

  /// True from the moment a stop was requested until the session is finished
  /// or has been handed back to a screen. The bar disables its buttons then.
  bool get isStopping;

  /// True when the recording has ended but something is waiting for the
  /// person to decide about it, and the capture screen is on its way back to
  /// show it. The bar offers nothing but a way back then.
  bool get needsReview;

  /// Pauses the recording, or continues it when paused.
  Future<void> togglePause();

  /// Ends the recording and saves it. When it cannot be saved without the
  /// person's say (the vault is full, photos were taken that need reviewing)
  /// it asks the host to bring the capture screen back instead, with
  /// everything kept, so nothing is lost.
  Future<void> stopAndSave();

  /// Ends the recording and saves it, with nobody to ask: the vault is about
  /// to be locked. What cannot be saved is wiped. Completes once the
  /// recording is safe in the vault (or gone), so the lock can go ahead.
  Future<void> stopForLock();

  /// Ends the recording and throws away what was recorded, for when the vault
  /// went away under it (a forced lock) and there is nowhere to save to.
  Future<void> abort();
}

/// Owns the one recording that is running without a capture screen.
///
/// Camera hardware and the microphone can only serve one recording, so there
/// is at most one session. The app's root draws the floating recording bar
/// while [session] is set (see [BackgroundCaptureLayer]).
///
/// A plain Dart singleton rather than a provider on purpose, like
/// `BackgroundPlaybackHost`: it is touched from `State.dispose` paths, where
/// provider state must not be modified.
class BackgroundCaptureHost {
  BackgroundCaptureHost._();

  static final BackgroundCaptureHost instance = BackgroundCaptureHost._();

  BackgroundCaptureSession? _session;
  bool _reopening = false;

  /// The session the floating bar shows, or null. Updated from a microtask:
  /// sessions change from `State.dispose` and `initState`, where a notifier
  /// that widgets listen to must not be touched.
  final ValueNotifier<BackgroundCaptureSession?> sessionListenable =
      ValueNotifier<BackgroundCaptureSession?>(null);

  /// Opens the capture screen on a session (the bar was tapped). Set by
  /// [BackgroundCaptureLayer]. Returns false when it could not.
  bool Function(BackgroundCaptureSession session)? reopenHandler;

  /// The running background recording, or null.
  BackgroundCaptureSession? get session => _session;

  bool get hasSession => _session != null;

  /// Takes a recording the capture screen is leaving. Only one can exist: the
  /// screens refuse to start a second one (see [guardNewRecording]).
  void adopt(BackgroundCaptureSession session) {
    final previous = _session;
    if (previous != null && !identical(previous, session)) {
      // Cannot happen through the screens; keep the newest rather than
      // dropping a live recording on the floor silently.
      assert(false, 'A background capture session is already running');
    }
    _session = session;
    _reopening = false;
    _publish();
  }

  /// A capture screen takes the recording back (it was reopened). Call from the
  /// screen that is about to show it.
  void release(BackgroundCaptureSession session) {
    if (!identical(_session, session)) return;
    _session = null;
    _reopening = false;
    _publish();
  }

  /// The session is over (saved, discarded or aborted). Safe to call twice.
  void finish(BackgroundCaptureSession session) {
    if (!identical(_session, session)) return;
    _session = null;
    _reopening = false;
    _publish();
  }

  /// Brings the capture screen back for the running session: the floating bar
  /// was tapped, or the session needs the person (see
  /// [BackgroundCaptureSession.stopAndSave]).
  void reopen() {
    final current = _session;
    final handler = reopenHandler;
    if (current == null || handler == null || _reopening) return;
    _reopening = true;
    if (!handler(current)) _reopening = false;
  }

  void _publish() {
    final current = _session;
    scheduleMicrotask(() {
      if (sessionListenable.value != current) sessionListenable.value = current;
    });
  }

  /// Decides whether a capture screen of [kind] for [container] may start a
  /// new recording. Returns true when it may.
  ///
  /// When a recording is already running in the background this returns false.
  /// If it is the same kind of recording into the same vault the person is
  /// simply taken back to it (they tapped the button for what they already
  /// have); otherwise they are told why nothing new started.
  bool guardNewRecording(
    BuildContext context, {
    required BackgroundCaptureKind kind,
    required MountedContainer container,
  }) {
    final current = _session;
    if (current == null) return true;
    if (current.kind == kind && current.container.volId == container.volId) {
      reopen();
    } else {
      showMessage(context.l10n.backgroundRecordingBusyMessage, error: true);
    }
    return false;
  }

  /// A snack bar on whatever screen is showing, for sessions that have no
  /// `BuildContext` of their own.
  void showMessage(String message, {bool error = false}) {
    final context = appNavigatorKey.currentContext;
    if (context == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade800 : null,
      ),
    );
  }

  /// Keeps watching video saves that were handed to the file-operation system
  /// after the screen that started them is gone, so each finished save leaves
  /// the transfer list once the folder shows it. A failed or cancelled save
  /// that the person should still read about stays listed.
  ///
  /// This is what the browser does for a save it started itself; a recording
  /// that was stopped from the floating bar has no browser view to do it.
  static void followSaves(
    Iterable<FileOperation> operations,
    FileOperationService service,
  ) {
    for (final op in operations) {
      void listener() {
        final finished =
            op.status != FileOperationStatus.pending &&
            op.status != FileOperationStatus.running;
        if (!finished) return;
        op.removeListener(listener);
        switch (op.status) {
          case FileOperationStatus.completed:
            service.dismissWhenRefreshed(op.id);
          case FileOperationStatus.cancelled:
            service.dismiss(op.id);
          case FileOperationStatus.pending:
          case FileOperationStatus.running:
          case FileOperationStatus.completedWithErrors:
          case FileOperationStatus.diskFull:
          case FileOperationStatus.interrupted:
          case FileOperationStatus.failed:
            // Stays listed, so the error remains readable.
            break;
        }
      }

      final finished =
          op.status != FileOperationStatus.pending &&
          op.status != FileOperationStatus.running;
      if (finished) {
        listener();
      } else {
        op.addListener(listener);
      }
    }
  }
}
