import 'dart:io' show Platform;
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/windowing/desktop_windowing.dart';
import 'package:vaultexplorer/core/windowing/tray/linux_tray.dart';
import 'package:vaultexplorer/core/windowing/tray/tray_models.dart';
import 'package:vaultexplorer/core/windowing/tray/windows_tray.dart';

export 'package:vaultexplorer/core/windowing/tray/tray_models.dart'
    show TrayAction, TrayLabels;

const String _kLogTag = 'DesktopTray';

/// The system tray icon of the desktop app, and whether it is there.
///
/// This is what "close to tray" rests on: while [isActive], closing the main
/// window hides it instead of ending the app (see `AppWindows`). The icon is
/// put there when the setting is on and the platform really has a tray, and
/// [isActive] is true only then, so a platform without one (GNOME without its
/// AppIndicator extension, say) keeps closing windows the old way instead of
/// hiding the app behind an icon nobody can see.
///
/// Holds no window rules itself: it reports what the person picks in the tray
/// through [onAction] and tells [onStopped] when the icon went away, and
/// `AppWindows` does the rest.
class DesktopTray {
  DesktopTray._(this._createPlatform);

  /// A tray over [createPlatform], for tests.
  @visibleForTesting
  DesktopTray.forTesting(TrayPlatform? Function() createPlatform)
    : _createPlatform = createPlatform;

  static final DesktopTray instance = DesktopTray._(_defaultPlatform);

  final TrayPlatform? Function() _createPlatform;

  TrayPlatform? _platform;
  TrayLabels? _labels;
  bool _active = false;

  // One change at a time, each applying the setting as it is when its turn
  // comes.
  Future<void> _queue = Future<void>.value();

  /// Called when the person clicks the icon or picks a menu entry.
  void Function(TrayAction action)? onAction;

  /// Called after the icon was taken away (the setting was turned off), so a
  /// window hidden in the tray can be brought back.
  void Function()? onStopped;

  /// Whether the icon is in the tray right now.
  bool get isActive => _active;

  static TrayPlatform? _defaultPlatform() {
    if (!DesktopWindowing.isSupportedPlatform) return null;
    // The tray hides *native* windows; with the single-window fallback there
    // is only the runner's window and closing it ends the app.
    if (!DesktopWindowing.ensureReady()) return null;
    if (Platform.isWindows) return WindowsTray();
    if (Platform.isLinux) return LinuxTray();
    return null;
  }

  /// Puts the icon in the tray ([enabled]) or takes it away, in the words of
  /// [locale] (null: the system's). Safe to call again with the same values.
  Future<void> apply({required bool enabled, Locale? locale}) {
    final TrayLabels labels = TrayLabels.forLocale(locale);
    return _queue = _queue.then((_) => _apply(enabled, labels));
  }

  Future<void> _apply(bool enabled, TrayLabels labels) async {
    try {
      if (!enabled) {
        await _stop();
        return;
      }
      if (_active) {
        if (labels != _labels) {
          _labels = labels;
          await _platform?.updateLabels(labels);
        }
        return;
      }
      final TrayPlatform? platform = _createPlatform();
      if (platform == null) return;
      final bool started = await platform.start(labels, _dispatch);
      if (!started) {
        VeLog.w(_kLogTag, 'No tray here; windows close as usual');
        return;
      }
      _platform = platform;
      _labels = labels;
      _active = true;
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not change the tray', error);
    }
  }

  Future<void> _stop() async {
    final TrayPlatform? platform = _platform;
    if (platform == null) return;
    _active = false;
    _platform = null;
    _labels = null;
    try {
      await platform.stop();
    } catch (error) {
      VeLog.w(_kLogTag, 'Could not remove the tray icon', error);
    }
    onStopped?.call();
  }

  void _dispatch(TrayAction action) => onAction?.call(action);
}
