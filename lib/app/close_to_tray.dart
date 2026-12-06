import 'dart:async';

import 'package:vaultexplorer/app/vault_explorer_app.dart';
import 'package:vaultexplorer/core/windowing/desktop_tray.dart';
import 'package:vaultexplorer/core/windowing/desktop_windowing.dart';

bool _enabled = false;
bool _followingLanguage = false;

/// Applies the "Close to tray" setting: puts the tray icon in the system tray
/// (or takes it away), in the language the person picked. Does nothing off
/// Linux and Windows.
///
/// Called wherever the setting is read or changed (startup, an import of
/// settings, the switch itself); calling it again with the same value is
/// harmless. The tray's words follow the app's language from here on.
Future<void> applyCloseToTray(bool enabled) {
  if (!DesktopWindowing.isSupportedPlatform) return Future<void>.value();
  _enabled = enabled;
  if (!_followingLanguage) {
    _followingLanguage = true;
    appLocaleNotifier.addListener(() {
      unawaited(
        DesktopTray.instance.apply(
          enabled: _enabled,
          locale: appLocaleNotifier.value,
        ),
      );
    });
  }
  return DesktopTray.instance.apply(
    enabled: enabled,
    locale: appLocaleNotifier.value,
  );
}
