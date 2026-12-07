import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/windowing/window_caption.dart';
import 'package:ve_desktop_transfer/ve_desktop_transfer.dart';

const String _kLogTag = 'WindowVisibility';

/// Hides the window that shows [viewId], or brings it back: unhidden,
/// restored if it was minimized, and in front.
///
/// Flutter's window API can minimize a window but not hide it, so this goes to
/// the native side: the Windows runner (`setWindowVisible` on
/// [kWindowChannel]) and, on Linux, the desktop plugin. A hidden window keeps
/// its Flutter view, its state and everything running in it; it just has no
/// window on screen and no button in the task bar.
///
/// Answers whether the platform did it. Never throws.
Future<bool> setWindowVisible(int viewId, bool visible) async {
  try {
    if (PlatformFeatures.isWindows) {
      final bool? done = await kWindowChannel.invokeMethod<bool>(
        'setWindowVisible',
        <String, Object?>{'viewId': viewId, 'visible': visible},
      );
      return done ?? false;
    }
    if (!kIsWeb && Platform.isLinux) {
      return await VeDesktopTransfer.instance.setWindowVisible(viewId, visible);
    }
  } on PlatformException catch (error) {
    VeLog.w(_kLogTag, 'Could not change whether the window is shown', error);
  } on MissingPluginException catch (error) {
    VeLog.w(_kLogTag, 'The platform cannot hide a window', error);
  }
  return false;
}
