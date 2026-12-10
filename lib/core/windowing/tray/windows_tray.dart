import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/windowing/tray/tray_models.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart';

const String _kLogTag = 'WindowsTray';

/// The tray on Windows: a notification-area icon the runner owns
/// (`Shell_NotifyIcon`, in `flutter_window.cpp`), with a native pop-up menu.
///
/// It talks over [kWindowChannel], the channel the runner already answers its
/// window calls on. Dart sends the icon's words; the runner calls back
/// `trayAction` when the person clicks the icon or picks a menu entry.
class WindowsTray implements TrayPlatform {
  void Function(TrayAction)? _onAction;

  @override
  Future<bool> start(
    TrayLabels labels,
    void Function(TrayAction) onAction,
  ) async {
    _onAction = onAction;
    kWindowChannel.setMethodCallHandler(_onCall);
    try {
      final bool? created = await kWindowChannel.invokeMethod<bool>(
        'trayCreate',
        _arguments(labels),
      );
      if (created ?? false) return true;
    } on PlatformException catch (error) {
      VeLog.w(_kLogTag, 'The runner could not create the tray icon', error);
    } on MissingPluginException catch (error) {
      // A runner from before the tray existed.
      VeLog.w(_kLogTag, 'The runner has no tray support', error);
    }
    kWindowChannel.setMethodCallHandler(null);
    _onAction = null;
    return false;
  }

  @override
  Future<void> updateLabels(TrayLabels labels) async {
    try {
      await kWindowChannel.invokeMethod<bool>('trayUpdate', _arguments(labels));
    } on PlatformException catch (error) {
      VeLog.w(_kLogTag, 'Could not change the tray words', error);
    }
  }

  @override
  Future<void> stop() async {
    _onAction = null;
    try {
      await kWindowChannel.invokeMethod<void>('trayDestroy');
    } on PlatformException catch (error) {
      VeLog.w(_kLogTag, 'Could not remove the tray icon', error);
    } finally {
      kWindowChannel.setMethodCallHandler(null);
    }
  }

  Map<String, Object?> _arguments(TrayLabels labels) => <String, Object?>{
    'tooltip': labels.tooltip,
    'showLabel': labels.show,
    'newWindowLabel': labels.newWindow,
    'quitLabel': labels.quit,
  };

  Future<Object?> _onCall(MethodCall call) async {
    if (call.method != 'trayAction') return null;
    final Object? arguments = call.arguments;
    final Object? name = arguments is Map ? arguments['action'] : null;
    switch (name) {
      case 'show':
        _onAction?.call(TrayAction.show);
      case 'newWindow':
        _onAction?.call(TrayAction.newWindow);
      case 'quit':
        _onAction?.call(TrayAction.quit);
      default:
        VeLog.w(_kLogTag, 'Unknown tray action: $name');
    }
    return null;
  }
}
