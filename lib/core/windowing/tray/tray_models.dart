import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

/// What the person picked in the tray: the icon itself or one of the menu's
/// entries.
enum TrayAction {
  /// Bring the main window back (left click on the icon, or the first menu
  /// entry).
  show,

  /// Open another file manager window, on the Home page, without touching the
  /// ones that are open (the main window stays hidden if it is in the tray).
  newWindow,

  /// End the app, whatever windows are open.
  quit,
}

/// The words the tray shows. They come from the app's translations, but the
/// tray is not a widget and has no `BuildContext`, so they are looked up by
/// locale.
class TrayLabels {
  const TrayLabels({
    required this.tooltip,
    required this.show,
    required this.newWindow,
    required this.quit,
  });

  /// [locale] is the language the person picked in the app, or null to follow
  /// the system. A language the app has no translation for gets English.
  factory TrayLabels.forLocale(Locale? locale) {
    final AppLocalizations l10n = _lookup(
      locale ?? PlatformDispatcher.instance.locale,
    );
    return TrayLabels(
      tooltip: kTrayTooltip,
      show: l10n.trayMenuShow,
      newWindow: l10n.trayMenuNewWindow,
      quit: l10n.trayMenuQuit,
    );
  }

  /// The app's name; the same in every language.
  static const String kTrayTooltip = 'VaultExplorer';

  final String tooltip;
  final String show;
  final String newWindow;
  final String quit;

  static AppLocalizations _lookup(Locale locale) {
    try {
      return lookupAppLocalizations(locale);
    } on FlutterError {
      // A language the app does not have.
      return AppLocalizationsEn();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is TrayLabels &&
      other.tooltip == tooltip &&
      other.show == show &&
      other.newWindow == newWindow &&
      other.quit == quit;

  @override
  int get hashCode => Object.hash(tooltip, show, newWindow, quit);
}

/// One platform's tray icon and menu (Windows: the notification area; Linux:
/// a StatusNotifierItem). [DesktopTray] owns one and decides when it exists.
abstract class TrayPlatform {
  /// Puts the icon in the tray and starts reporting what the person picks
  /// through [onAction]. Returns false, and leaves nothing behind, when the
  /// platform has no tray to put it in.
  Future<bool> start(TrayLabels labels, void Function(TrayAction) onAction);

  /// Changes the words of a tray that is already there (the language changed).
  Future<void> updateLabels(TrayLabels labels);

  /// Takes the icon away.
  Future<void> stop();
}
