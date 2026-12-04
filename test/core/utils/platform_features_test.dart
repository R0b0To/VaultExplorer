import 'dart:io' show Platform;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';

void main() {
  tearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

  test('Android-only features are hidden on desktop', () {
    PlatformFeatures.debugIsDesktopOverride = true;

    expect(PlatformFeatures.isDesktop, isTrue);
    expect(PlatformFeatures.maskMode, isFalse);
    expect(PlatformFeatures.panicResponder, isFalse);
    expect(PlatformFeatures.quickCapture, isFalse);
    expect(PlatformFeatures.automation, isFalse);
    // Windows supports capture exclusion via SetWindowDisplayAffinity; Linux does not.
    expect(PlatformFeatures.screenshotBlocking, PlatformFeatures.isWindows);
    expect(PlatformFeatures.derivedKeyCache, isFalse);
    expect(PlatformFeatures.backgroundService, isFalse);
    expect(PlatformFeatures.backgroundScheduling, isFalse);
    expect(PlatformFeatures.usbHost, isFalse);
    // ...but an encrypted disk can still be mounted on desktop, straight from the OS.
    expect(PlatformFeatures.driveMount, isTrue);
    expect(PlatformFeatures.camera, isFalse);
    expect(PlatformFeatures.audioRecorder, isFalse);
    expect(PlatformFeatures.logcat, isFalse);
    // The storage page is hidden once every item on it is unavailable.
    expect(PlatformFeatures.storageIntegrationSettings, isFalse);
  });

  test('everything stays available on Android', () {
    PlatformFeatures.debugIsDesktopOverride = false;

    expect(PlatformFeatures.isAndroid, isTrue);
    expect(PlatformFeatures.maskMode, isTrue);
    expect(PlatformFeatures.panicResponder, isTrue);
    expect(PlatformFeatures.automation, isTrue);
    expect(PlatformFeatures.screenshotBlocking, isTrue);
    expect(PlatformFeatures.usbHost, isTrue);
    expect(PlatformFeatures.driveMount, isTrue);
    expect(PlatformFeatures.storageIntegrationSettings, isTrue);
  });

  test('without an override isAndroid is Android, not merely "not desktop"', () {
    PlatformFeatures.debugIsDesktopOverride = null;

    expect(PlatformFeatures.isAndroid, Platform.isAndroid);
    // On a platform that is neither (iOS), none of the Android-only features may switch on.
    if (!PlatformFeatures.isDesktop && !Platform.isAndroid) {
      expect(PlatformFeatures.maskMode, isFalse);
      expect(PlatformFeatures.backgroundService, isFalse);
      expect(PlatformFeatures.usbHost, isFalse);
    }
  });

  test('lock on screen off exists on Android and on desktops that report their session lock', () {
    PlatformFeatures.debugIsDesktopOverride = false;
    expect(PlatformFeatures.lockOnScreenOff, isTrue);

    PlatformFeatures.debugIsDesktopOverride = true;
    expect(PlatformFeatures.hasDesktopSessionLock, isTrue);
    expect(PlatformFeatures.lockOnScreenOff, isTrue);

    PlatformFeatures.debugIsDesktopOverride = null;
    // The real platform: Android, Windows and Linux have a source; macOS (and anything else) does not.
    expect(
      PlatformFeatures.lockOnScreenOff,
      Platform.isAndroid || Platform.isWindows || Platform.isLinux,
    );
  });

  test('a daily scheduled sync exists on Android (native) and on desktop (run by the app)', () {
    PlatformFeatures.debugIsDesktopOverride = false;
    expect(PlatformFeatures.scheduledSync, isTrue);
    expect(PlatformFeatures.backgroundScheduling, isTrue);

    PlatformFeatures.debugIsDesktopOverride = true;
    expect(PlatformFeatures.scheduledSync, isTrue);
    // Desktop has no native scheduler: the coordinator starts the run, so this stays Android-only.
    expect(PlatformFeatures.backgroundScheduling, isFalse);
  });
}
