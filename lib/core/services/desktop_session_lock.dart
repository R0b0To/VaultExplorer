import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';

const String _kLogTag = 'DesktopSessionLock';

/// Receives "the user's session locked / the computer is going to sleep" from the desktop runner and passes it on,
/// so desktop locks the app and the vaults at the moment Android does when the screen turns off.
///
/// The event comes from the `ve_desktop_transfer` plugin's session-lock watcher (Windows: session change and power
/// notifications; Linux: screen-saver signals and systemd-logind), once per lock. This class only listens: the plugin
/// sends `sessionLocked` with a reason string (for the log), and what to lock, and when, is decided by the existing
/// screen-off settings in `SessionLockController.handleScreenOff`.
class DesktopSessionLockSource {
  DesktopSessionLockSource({required this.onLock, MethodChannel channel = const MethodChannel(channelName)})
    : _channel = channel;

  /// The platform channel the runner's plugin sends on.
  static const String channelName = 'vaultexplorer/session_lock';

  /// Called on every reported lock.
  final void Function() onLock;
  final MethodChannel _channel;

  void start() => _channel.setMethodCallHandler(handleCall);

  void stop() => _channel.setMethodCallHandler(null);

  /// The native call handler; public so a test can deliver a call without a running engine.
  Future<Object?> handleCall(MethodCall call) async {
    if (call.method != 'sessionLocked') {
      throw MissingPluginException('Unknown session lock call: ${call.method}');
    }
    VeLog.i(_kLogTag, 'session locked (${call.arguments})');
    onLock();
    return null;
  }
}
