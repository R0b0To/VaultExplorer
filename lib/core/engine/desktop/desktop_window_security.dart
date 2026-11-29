/// Sends a call to the window channel of the desktop runner and returns its answer.
typedef WindowChannelCall = Future<Object?> Function(String method, Map<String, Object?> arguments);

/// Keeps the app's windows out of screenshots and screen recordings: the desktop counterpart of Android's
/// `FLAG_SECURE`, which the app switches with the `setSecureScreen` channel method (the "secure screen" setting and
/// Decoy Mode).
///
/// Windows: the runner applies `SetWindowDisplayAffinity` to every window of the app (`WDA_EXCLUDEFROMCAPTURE`, or
/// `WDA_MONITOR` before Windows 10 version 2004), and to the windows opened later. Linux: X11 and Wayland give an
/// application no way to exclude its own window from a capture (that is left to the compositor), so nothing is
/// attempted there and [setProtected] answers `false`, the same "not applied" answer the Android API gives when the
/// call fails. Never throws.
class DesktopWindowSecurity {
  DesktopWindowSecurity({required this.isWindows, required this.call, void Function(String message, Object error)? onError})
      : _onError = onError;

  /// Only Windows has the feature.
  final bool isWindows;
  final WindowChannelCall call;
  final void Function(String message, Object error)? _onError;

  bool _protected = false;

  /// What the runner last accepted.
  bool get isProtected => _protected;

  /// Switches the protection on or off. True when the runner applied it to the windows, false when this platform
  /// has no such protection or the runner refused (an older runner without the call included).
  Future<bool> setProtected(bool enabled) async {
    if (!isWindows) return false;
    try {
      final applied = await call('setCaptureProtection', <String, Object?>{'enabled': enabled});
      final ok = applied == true;
      if (ok) _protected = enabled;
      return ok;
    } catch (error) {
      _onError?.call('Could not set the window capture protection', error);
      return false;
    }
  }
}
