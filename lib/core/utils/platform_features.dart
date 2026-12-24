import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Which optional features the current platform can offer.
///
/// The app was written for Android first. Several features sit directly on
/// Android-only mechanisms (Quick Settings tiles, foreground services, the
/// activity-alias used for Mask Mode, SAF, USB host mode, ...). On the Linux /
/// Windows desktop builds those have no counterpart, so their UI is hidden
/// there instead of being shown and failing.
///
/// Every getter is `true` on Android and `false` on desktop (and on any other platform) unless noted. UI
/// code should ask for the *feature* it is about to show rather than testing
/// the platform, so that a feature can later be ported (flip one getter) or
/// hidden on another platform without touching every call site.
///
/// This only decides what is *shown*. The code behind a hidden feature is left
/// in place, and Android behaviour is unchanged.
abstract final class PlatformFeatures {
  /// Test hook: pretend to be desktop (`true`) or Android (`false`). `null`
  /// uses the real platform.
  @visibleForTesting
  static bool? debugIsDesktopOverride;

  /// Linux, Windows or macOS.
  /// Video and audio trimming: Android's editors over MediaExtractor / MediaMuxer, the desktop's over the engine's
  /// FFmpeg (mediaedit/, `ve_media_*`). Only Android and the desktop builds have either.
  static bool get mediaTrimming => isAndroid || isDesktop;

  static bool get isDesktop {
    final override = debugIsDesktopOverride;
    if (override != null) return override;
    if (kIsWeb) return false;
    return Platform.isLinux || Platform.isWindows || Platform.isMacOS;
  }

  /// Android itself, not "anything that is not desktop": iOS is neither, and has none of the Android mechanisms
  /// the getters below stand for (activity aliases, foreground services, SAF, USB host mode, ...), so they must stay
  /// off there until each is ported. [debugIsDesktopOverride] set to `false` makes this `true`, as before.
  static bool get isAndroid {
    final override = debugIsDesktopOverride;
    if (override != null) return !override;
    return !kIsWeb && Platform.isAndroid;
  }

  /// Test hook: pretend to be Windows (`true`) or non-Windows (`false`). `null`
  /// uses the real platform.
  @visibleForTesting
  static bool? debugIsWindowsOverride;

  /// Windows can host custom caption controls alongside the browser tabs.
  static bool get isWindows {
    final override = debugIsWindowsOverride;
    if (override != null) return override;
    return !kIsWeb && Platform.isWindows;
  }

  /// Icon for the device's own storage ("Local storage"): a phone on Android,
  /// a computer on desktop.
  static IconData get localStorageIcon =>
      isDesktop ? Icons.home_rounded : Icons.phone_android_rounded;

  /// Icon for the Home page. Not a house on desktop, where that is already the
  /// icon of the home-folder storage ([localStorageIcon]).
  static IconData get homeIcon =>
      isDesktop ? Icons.space_dashboard_rounded : Icons.space_dashboard_rounded;

  /// Icon for an extra storage location: an SD card on Android, a drive on
  /// desktop.
  static IconData get externalStorageIcon =>
      isDesktop ? Icons.storage_rounded : Icons.sd_card_rounded;

  // ── Security & privacy ────────────────────────────────────────────────────

  /// Mask Mode: swaps the launcher identity (activity alias, icon and label)
  /// for a decoy file manager.
  static bool get maskMode => isAndroid;

  /// Panic responder: panic tiers, the panic Quick Settings tile, "wipe on
  /// reboot", the PanicKit (Guardian Project) trigger intents and the duress
  /// credentials that fire a panic.
  static bool get panicResponder => isAndroid;

  /// Quick Capture: capture straight into a vault from its Quick Settings
  /// tile or launcher shortcut without opening the app.
  static bool get quickCapture => isAndroid;

  /// Screenshot and screen-recording protection: `FLAG_SECURE` +
  /// recents-snapshot blocking on Android, and `SetWindowDisplayAffinity`
  /// (`WDA_EXCLUDEFROMCAPTURE` / `WDA_MONITOR`) on Windows. Linux X11/Wayland
  /// offers no app-controlled capture exclusion API.
  static bool get screenshotBlocking => isAndroid || isWindows;

  /// A desktop whose "the user locked the session / the machine is going to sleep" event the app listens to: Windows
  /// (session change and power notifications) and Linux (screen savers and systemd-logind). macOS has no source yet.
  static bool get hasDesktopSessionLock {
    final override = debugIsDesktopOverride;
    if (override != null) return override;
    return !kIsWeb && (Platform.isWindows || Platform.isLinux);
  }

  /// Locking when the device screen turns off (Android's ACTION_SCREEN_OFF) or, on desktop, when the user's session
  /// locks or the computer goes to sleep ([hasDesktopSessionLock]). The settings that say "screen off" / "screen
  /// lock" mean that event on both.
  static bool get lockOnScreenOff => isAndroid || hasDesktopSessionLock;

  /// Caching a derived vault key in the Android Keystore.
  static bool get derivedKeyCache => isAndroid;

  // ── Vault & storage integration ───────────────────────────────────────────

  /// Per-vault automation: Tasker / broadcast intents that unlock, lock or
  /// open a vault from other apps.
  static bool get automation => isAndroid;

  /// Foreground service + notification that keeps unlocked vaults alive while
  /// the app is in the background.
  static bool get backgroundService => isAndroid;

  /// WorkManager / AlarmManager based scheduled sync and exact-alarm
  /// auto-close while the app is not running.
  static bool get backgroundScheduling => isAndroid;

  /// A daily scheduled sync run exists: Android schedules it natively ([backgroundScheduling]); on desktop the sync
  /// coordinator starts it while the vault is unlocked and the app is open.
  static bool get scheduledSync => backgroundScheduling || isDesktop;

  /// USB mass-storage devices opened through Android's USB host API (also what formatting a drive into a container
  /// needs). Mounting an existing encrypted drive is [driveMount].
  static bool get usbHost => isAndroid;

  /// Mounting an encrypted disk or partition (BitLocker, VeraCrypt, LUKS) picked from a drive list: on Android
  /// through the USB host API, on desktop by opening the disk straight from the OS (needs root / the disk group on
  /// Linux, an elevated process on Windows).
  static bool get driveMount => usbHost || isDesktop;

  /// "All files access" / legacy storage permission.
  static bool get storagePermission => isAndroid;

  /// Android's share sheet as an entry point (ACTION_SEND / SEND_MULTIPLE).
  static bool get shareTarget => isAndroid;

  /// The "Key Storage & System Access" settings page. Everything on it is one
  /// of the Android-only items above, so the page itself is hidden when none of
  /// them is available.
  static bool get storageIntegrationSettings =>
      storagePermission || backgroundService || usbHost || shareTarget;

  // ── Appearance / behaviour ────────────────────────────────────────────────

  /// Android 13+ predictive back gesture animations.
  static bool get predictiveBack => isAndroid;

  /// The in-app viewer for the Android `logcat` buffer.
  static bool get logcat => isAndroid;

  // ── Media & capture ───────────────────────────────────────────────────────

  /// Camera photo/video capture and the document scanner.
  static bool get camera => isAndroid;

  /// Microphone voice recorder.
  static bool get audioRecorder => isAndroid;

  /// Getting a QR code into the app (a TOTP code, a Google Authenticator transfer code, a password export). Android
  /// scans it live through the camera; the desktop reads it out of a picture (a file, or a screenshot on the
  /// clipboard) with the engine: `scanQrCode` in `qr_code_source.dart` picks the way.
  static bool get qrScan => isAndroid || isDesktop;

  // ── Viewers ───────────────────────────────────────────────────────────────

  /// The in-app HTML viewer. It is an Android WebView platform view (`AndroidView`), which does not exist on
  /// desktop; there an HTML file opens in the text editor instead (Phase 6, "HTML", gives it a desktop viewer).
  static bool get htmlViewer => isAndroid;

  /// The in-app EPUB reader, the same kind of Android WebView platform view as [htmlViewer]; on desktop an EPUB goes
  /// through the "Open with" choice (Phase 6, "comic and EPUB", gives it a desktop reader).
  static bool get epubReader => isAndroid;

  /// Keeping the screen on while media is viewed (`FLAG_KEEP_SCREEN_ON`, set
  /// through the `setKeepScreenOn` channel call). The desktop engine answers
  /// that call with "unsupported", so the settings that control it are hidden
  /// there.
  static bool get keepScreenOn => isAndroid;
}
