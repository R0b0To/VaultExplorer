// Which engine-channel methods the desktop host does NOT answer, and why.
//
// `DesktopEngineHost` answers a method in one of four ways: a `case` in its switch, a primitive handled by
// `DesktopCrypto`, an entry in its `_androidOnlyDefaults` table (a harmless value), or -- for everything
// else -- `null`. Before this file existed, "answers null" covered three very different situations and
// nothing told them apart:
//
//   * the feature is Android-only and has no desktop equivalent        -> [desktopAndroidOnlyMethods]
//   * the feature should exist on desktop and is planned, not done yet -> [desktopPendingMethods]
//   * somebody simply forgot                                           -> the coverage test fails
//
// test/core/engine/desktop/desktop_method_coverage_test.dart diffs `ChannelMethods` against the host, the
// crypto handler, the defaults table and these two sets. A new channel method therefore has to be put
// somewhere on purpose, and a method that gets implemented has to leave its set here (the test fails if a
// method is both handled and listed), so these lists can only shrink as the desktop port progresses.
//
// The phase numbers refer to "VaultExplorer -- Desktop Migration & Agnostic-Layer Implementation Plan".

/// Methods that belong to an Android-only feature. Desktop never implements them; the host answers `null`
/// (callers either treat that as "not available" or are never reached because the feature is hidden).
const Set<String> desktopAndroidOnlyMethods = {
  // Automation API (Tasker / MacroDroid broadcast receiver).
  'getAutomationKeyfiles',
  'getAutomationPermissionStatus',
  'getAutomationPim',
  'getAutomationToken',
  'getAutomationVaultConfig',
  'regenerateAutomationToken',
  'requestAutomationPermission',
  'setAutomationCaptureEnabled',
  'setAutomationKeyfiles',
  'setAutomationPassword',
  'setAutomationPim',
  'setAutomationTier',

  // Panic, PanicKit and the emergency tile.
  'getPanicBootTriggerSettings',
  'getPanicKitStatus',
  'getPanicSettings',
  'setPanicBootTriggerArmed',
  'setPanicBootTriggerTier',
  'setPanicKitEnabled',
  'setPanicKitPairingEnforcement',
  'setPanicLevel2ShredsAppVaults',
  'setPanicTier',
  'setQuickTileEnabled',
  'triggerPanic',
  'unpairPanicKit',

  // Quick Capture (Quick Settings tile / pinned shortcut) and background camera recording.
  'getQuickCaptureSettings',
  'requestPinQuickCaptureShortcut',
  'setQuickCaptureTileEnabled',
  'getQuickCaptureSaveTargets',
  'setQuickCaptureSaveTargets',
  'setQuickCaptureLastSaveTarget',
  'setQuickCaptureSaveBehavior',
  'startBackgroundRecording',
  'stopBackgroundRecording',

  // Android share sheet integration.
  'cancelPendingShareRequest',
  'prepareShareImport',
  'returnToSharingApp',
  'shareFile',
  'shareLocalFile',

  // USB OTG mass storage: formatting a drive into a container. (Mounting an existing encrypted drive is answered on
  // desktop through the raw-disk path: listUsbDevices / requestUsbPermission / unlockUsbContainer.)
  'createUsbContainer',
  'getUsbDeviceCapacity',

  // Storage Access Framework and document providers.
  'safCanListDirectory',
  'safCheckTreeAccess',
  'safCopyFile',
  'safCopyVaultFile',
  'safCreateDirectory',
  'safCreateFile',
  'safDeleteFile',
  'safGetDocumentUri',
  'safGetFileSize',
  'safGetRealPath',
  'safGetSpaceInfo',
  'safListDirectory',
  'safMoveFile',
  'safOpenWithApp',
  'safReadFileChunk',
  'safRenameFile',
  'safShareFiles',
  'safWriteFileChunk',

  // The SAF mirror's read cache (Settings -> Storage cache, Android only). Desktop has no mirror proxy, and the
  // settings entry is hidden there; MirrorCacheApi already degrades a null answer to "unavailable".
  'clearMirrorCache',
  'getMirrorCacheInfo',
  'setMirrorCacheLimit',

  // Android app-private vault storage and relocation. Desktop vaults use user-selected paths.
  'createAppStorageContainer',
  'createAppStorageFolderVault',
  'deleteAppStorageVault',
  'discardRelocationCopy',
  'finalizeRelocation',
  'getAppStorageInfo',
  'relocateFromAppStorage',
  'relocateToAppStorage',

  // Android system integration.
  // Light-mode status reads Android's headless UI policy; elsewhere the API reports disabled.
  'getLightModeStatus',
  // Tile video previews use an Android-only texture player.
  'start',
  'stop',
  'exportLogFile', // the in-app Logcat viewer's export
  'getApkIcon',
  'installApk',
  'onTrimMemory',
  // Keystore-backed biometric sentinel key. On desktop BiometricKeyStatus.fromWire(null) maps to `error`,
  // which never sets `requiresRevert`, so desktop cannot trigger a credential reset.
  'biometricKeyStatus',

  // Android Credential Manager, Autofill Framework, and input method settings. Desktop has no equivalent
  // system credential-provider service or Vault keyboard to query, configure, or launch.
  'getCredentialServicesStatus',
  'openCredentialServiceSettings',
  'setCredentialVerification',

  // The Jetpack (androidx.pdf) viewer fragment. Desktop's PDF viewer is a separate item (Phase 6.1).
  'isJetpackPdfViewerSupported',
  'printPdf',
  'registerJetpackPdfSession',
  'revokeJetpackPdfSession',
};

/// Methods that SHOULD work on desktop and are planned, grouped by the phase that delivers them.
/// Each one answers `null` today; when a phase lands, move its methods out of this set.
const Set<String> desktopPendingMethods = {
  // Phase 1d (split) -- the composite methods are done (desktop_composite.dart). A split container is not a composite
  // one (it is the ordinary volume cut into parts, any VeraCrypt / LUKS format), so it needs its own engine-level joined
  // source feeding the normal unlock; see docs/desktop-port.md.
  'unlockSplitContainer',

  // Phase 6.1 -- PDF viewer.
  'closePdf',
  'getPdfPageSize',
  'openPdf',
  'renderPdfPage',

  // Phase 6.2 -- the comic reader (.cbz) is done (desktop_books.dart). E-books (.epub) are not: they need an XML reader
  // and a surface to render the HTML on, so bookOpen answers the status `unsupported` for them (the app falls back to
  // the archive browser) and bookCover has no cover to give.

  // Phase 6.4 -- audio and video editing.
  'audioEditExport',
  'audioEditProbe',
  'audioEditWaveform',
  'cancelAudioEdit',
  'cancelVideoEdit',
  'videoEditExport',
  'videoEditProbe',
};
