import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/utils/mask_reveal_window.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/tab_swipe_gestures.dart';
import 'package:vaultexplorer/core/theme/skin/app_skin_preset.dart';
import 'package:vaultexplorer/core/theme/skin/custom_app_skin.dart';
import 'package:vaultexplorer/data/models/audio_recording_quality.dart';
import 'package:vaultexplorer/data/models/delete_after_import_mode.dart';
import 'package:vaultexplorer/core/theme/skin/file_manager_skin.dart';
import 'package:vaultexplorer/data/models/playlist_scroll_mode.dart';
import 'package:vaultexplorer/data/models/video_playback_mode.dart';
import 'package:vaultexplorer/data/models/container_sort_mode.dart';
import 'package:vaultexplorer/data/models/dashboard_layout_mode.dart';
import 'package:vaultexplorer/data/models/drawer_section.dart';
import 'package:vaultexplorer/data/models/home_section.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/data/models/new_tab_behavior.dart';
import 'package:vaultexplorer/core/models/toast_mode.dart';
import 'package:vaultexplorer/core/utils/sort_mixin.dart';
import 'package:vaultexplorer/core/models/file_category.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

export 'container_repository.dart'
    show ContainerRepository, ContainerRecord, ContainerUnlockMethod;

export 'package:vaultexplorer/data/models/audio_recording_quality.dart';
export 'package:vaultexplorer/data/models/delete_after_import_mode.dart';

part 'app_settings_service.g.dart';

const _secure = AppSecureStorage.instance;
const _kMasterHash = 'vc_master_hash_v2';
const _kMasterSalt = 'vc_master_salt_v2';
const _kMasterPatternHash = 'vc_master_pattern_hash_v1';
const _kMasterPinHash = 'vc_master_pin_hash_v1';

/// Light mode ([AppSettings.lightModeEnabled]): how long the app must stay in
/// the background before its interface is released. Matches the range of the
/// shared duration picker (1 minute to 24 hours).
const int kDefaultLightModeDelayMins = 5;
const int kMinLightModeDelayMins = 1;
const int kMaxLightModeDelayMins = 1440;

/// Memory profile ([AppSettings.memoryProfile]): how much memory the image and
/// thumbnail caches may use. [kMemoryProfileAuto] picks a level from the
/// device's capabilities; the others force one (see DeviceCapabilityService).
const String kMemoryProfileAuto = 'auto';
const String kMemoryProfileLow = 'low';
const String kMemoryProfileBalanced = 'balanced';
const String kMemoryProfileHigh = 'high';
const List<String> kMemoryProfiles = [
  kMemoryProfileAuto,
  kMemoryProfileLow,
  kMemoryProfileBalanced,
  kMemoryProfileHigh,
];

/// Returns [raw] if it is a known profile, otherwise [kMemoryProfileAuto].
/// Settings files can be imported or come from a newer/older build.
String normalizeMemoryProfile(Object? raw) =>
    raw is String && kMemoryProfiles.contains(raw) ? raw : kMemoryProfileAuto;

enum AuthenticatorSearchPlacement {
  bottom,
  top;

  String toJson() => name;
  static AuthenticatorSearchPlacement fromJson(String? value) =>
      switch (value) {
        'top' => AuthenticatorSearchPlacement.top,
        _ => AuthenticatorSearchPlacement.bottom,
      };
}

enum QuickActionLockMode {
  leaveAsFound,
  alwaysLock,
  leaveOpen;

  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    QuickActionLockMode.leaveAsFound =>
      l10n.quickActionLockModeLeaveAsFoundLabel,
    QuickActionLockMode.alwaysLock => l10n.quickActionLockModeAlwaysLockLabel,
    QuickActionLockMode.leaveOpen => l10n.quickActionLockModeLeaveOpenLabel,
  };

  String getLocalizedSubtitle(AppLocalizations l10n) => switch (this) {
    QuickActionLockMode.leaveAsFound =>
      l10n.quickActionLockModeLeaveAsFoundSubtitle,
    QuickActionLockMode.alwaysLock =>
      l10n.quickActionLockModeAlwaysLockSubtitle,
    QuickActionLockMode.leaveOpen => l10n.quickActionLockModeLeaveOpenSubtitle,
  };

  String toJson() => name;
  static QuickActionLockMode fromJson(String? value) => switch (value) {
    'alwaysLock' => QuickActionLockMode.alwaysLock,
    'leaveOpen' => QuickActionLockMode.leaveOpen,
    _ => QuickActionLockMode.leaveAsFound,
  };
}

/// How the app-wide lock gate ([LockGateScreen]) accepts unlock input.
///
/// [password], [pin] and [pattern] are credentials in their own right, and
/// each can be the only one: a PIN or a pattern does not need a master
/// password behind it. Any mix of them may be set at the same time; the
/// active method is the one the gate shows first, and the others (if set)
/// are offered as ways to switch.
///
/// [biometrics] is different: it is never a credential, only a prompt in
/// front of the stored ones. It can be the active method only while at least
/// one of [password]/[pin]/[pattern] is set, since that is what the gate
/// falls back to when biometrics are unavailable or have changed (see
/// [BiometricEnrollmentGuard]).
enum MasterUnlockMethod {
  password,
  biometrics,
  pattern,
  pin;

  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    MasterUnlockMethod.password => l10n.unlockMethodManualPassword,
    MasterUnlockMethod.biometrics => l10n.unlockMethodBiometrics,
    MasterUnlockMethod.pattern => l10n.unlockMethodPattern,
    MasterUnlockMethod.pin => l10n.unlockMethodPin,
  };

  String getLocalizedSubtitle(AppLocalizations l10n) => switch (this) {
    MasterUnlockMethod.password => l10n.unlockMethodSubtitlePassword,
    MasterUnlockMethod.biometrics => l10n.unlockMethodSubtitleBiometrics,
    MasterUnlockMethod.pattern => l10n.unlockMethodSubtitlePattern,
    MasterUnlockMethod.pin => l10n.unlockMethodSubtitlePin,
  };

  IconData get icon => switch (this) {
    MasterUnlockMethod.password => Icons.key_rounded,
    MasterUnlockMethod.biometrics => Icons.fingerprint,
    MasterUnlockMethod.pattern => Icons.pattern,
    MasterUnlockMethod.pin => Icons.dialpad_rounded,
  };

  /// The methods that are a credential in their own right -- something the
  /// person knows -- in the order the lock gate offers them as a way in.
  /// [biometrics] is not one of them: it only ever sits in front of at least
  /// one of these.
  static const List<MasterUnlockMethod> credentials = [password, pin, pattern];

  bool get isCredential => this != MasterUnlockMethod.biometrics;

  String toJson() => name;
  static MasterUnlockMethod fromJson(String? value) => switch (value) {
    'password' => MasterUnlockMethod.password,
    'biometrics' => MasterUnlockMethod.biometrics,
    'pattern' => MasterUnlockMethod.pattern,
    'pin' => MasterUnlockMethod.pin,
    _ => MasterUnlockMethod.password,
  };
}

class AppSettings {
  bool useMasterPassword;
  MasterUnlockMethod masterUnlockMethod;
  bool defaultDocumentProvider;
  bool videoAutoPlay;

  /// Keep an encrypted record of unfinished copies and moves between plain
  /// device folders, so they can be finished after the app restarts. Vault
  /// transfers are always recorded.
  bool persistLocalTransferRecords;
  bool blockScreenshots;

  /// Shuffle the PIN pad on unlock and verify screens (never while setting a
  /// PIN). Off by default.
  bool scramblePinPad;

  /// Draw no lines or selected dots while a pattern is entered to unlock or
  /// verify. Off by default.
  bool hidePatternTrace;

  /// Desktop only: keep the vault list, storage locations and similar history in memory for this session
  /// instead of saving them (see SessionOnlyMode). Off by default.
  bool sessionOnlyVaults;

  /// Desktop only: closing the main window hides it in the system tray instead
  /// of ending the app; the tray menu brings it back or quits. Off by default.
  bool closeToTray;
  /// Desktop only (Windows): the drive letter the first mounted vault asks for;
  /// the next ones take the free letters after it. Null = automatic, from Z:
  /// downwards. See DesktopMountPreferences.
  String? mountDriveLetter;

  /// Desktop only: the folder vaults are mounted in, each as a sub-folder named
  /// after the vault. Null = the app's own folder (Linux) or drive letters
  /// (Windows). On Windows a [mountDriveLetter] wins over this.
  String? mountFolder;
  bool keepVaultsRunningInBackground;

  /// Android "Light mode": after the app has been in the background for
  /// [lightModeDelayMins], close its interface (Flutter engine, Dart heap,
  /// image caches) to free memory while unlocked vaults stay available to other
  /// apps. Opt-in because reopening starts the interface from scratch. Native
  /// still refuses while a vault depends on the live UI for auto-lock, or while
  /// an operation, media session or recording is active (HeadlessUiPolicy.kt).
  bool lightModeEnabled;
  int lightModeDelayMins;

  /// Which cache budgets to use: one of [kMemoryProfiles]. Defaults to auto,
  /// which classifies the device (the same behaviour as before this setting).
  String memoryProfile;

  /// Whether opening a category (Images, Videos, ...) may keep an index of the
  /// matching files inside each writable vault, in the vault's own
  /// configuration folder, so the next visit shows them straight away. The
  /// index is encrypted with the vault; nothing is ever written to phone
  /// storage or storage locations.
  bool categoryIndexInVaults;
  bool defaultDerivedKeyCacheEnabled;
  bool lockContainersOnScreenLock;
  int autoLockMins;
  // When true, autoLockMins is ignored for vault auto-lock -- there's no
  // inactivity timer at all (foreground or away-duration-based); the vault
  // only locks on a genuine screen-off/device-lock signal, and explicitly
  // NOT on plain app backgrounding (switching to another app while the
  // screen stays on). Distinct from autoLockMins == 0 ("Immediately"),
  // which locks on both. Mutually exclusive with a positive autoLockMins by
  // construction (the picker only ever sets one at a time) -- see
  // SessionLockController's use of this flag in _scheduleVaultLockTimer,
  // handleScreenOff, and handleAppLifecycleState.
  bool autoLockScreenLockOnly;
  // App-lock behavior below (lockAppOnScreenLock/appLockAfterMins) is
  // intentionally separate from vault auto-lock above
  // (lockContainersOnScreenLock/autoLockMins). Vault auto-lock unmounts
  // open containers -- expensive to reverse (re-decrypt). App lock only
  // re-shows LockGateScreen -- cheap to reverse -- so a container can stay
  // mounted in the background while the app still asks for the master
  // password again, or vice versa. See SessionLockController.
  bool lockAppOnScreenLock;
  int appLockAfterMins;
  bool appLockScreenLockOnly;

  /// Mask Mode only: how long the vault view revealed from the decoy stays in
  /// front after the app is left, so switching to another app and back does not
  /// need the hold-the-title reveal (and the master password) again. Zero is
  /// "Immediately", the original behavior. One of
  /// [kMaskHideAfterOptionsMins]; see [MaskRevealWindow].
  int maskHideAfterMins;
  ContainerSortMode containerSortMode;

  /// How the dashboard lays the vaults out (cards, grid, list, details).
  DashboardLayoutMode dashboardLayoutMode;
  ThemeMode themeMode;
  bool useDynamicColor;
  bool useOledBlackTheme;
  BrowserLayoutMode defaultLayoutMode;
  bool useBrowserTabs;

  /// What opening a new tab does: duplicate the current tab (default), ask
  /// where, or open a fixed storage.
  NewTabBehavior newTabBehavior;

  /// The storage a new tab opens with [NewTabBehavior.specificStorage]:
  /// [kNewTabLocalStorageId] for this device's storage, otherwise the id of an
  /// added external storage location.
  String newTabStorageId;
  bool useDualPaneBrowsing;

  /// Whether the desktop file manager's preview pane is folded away (to a thin
  /// strip under or beside the folder view). Shared by every pane and tab.
  bool desktopPreviewPaneCollapsed;

  /// Whether the navigation sidebar is hidden on windows wide enough to dock
  /// it (tablets in landscape, desktop windows). The content then uses the
  /// full width and a menu button in the app bar brings the sidebar back as a
  /// docked panel. Has no effect where the menu is a modal drawer.
  bool dockedSidebarCollapsed;
  TabSwipeGestures tabSwipeGestures;
  bool appBarAtBottom;

  /// Whether the app's own predictive-back animations (the page transition
  /// that follows the back gesture and the folder preview in the file browser)
  /// are on. Android's system-level Predictive Back is unaffected either way.
  bool predictiveBackAnimations;

  /// Which pop-up messages (toasts) are shown: all, only warnings and errors,
  /// or none. An interface preference; applied live through
  /// `appToastModeNotifier`.
  ToastMode toastMode;
  Map<String, String> extensionPreferences;
  bool autoOpenOnUnlock;
  SortBy defaultFileSortBy;
  bool defaultFileSortAscending;
  bool htmlEnableJavaScript;
  PlaylistScrollMode playlistScrollMode;
  String? languageCode;
  bool debugLoggingEnabled;
  DeleteAfterImportMode deleteAfterImportMode;
  AudioRecordingQuality audioRecordingQuality;
  bool videoMuted;
  bool motionPhotoAutoplay;
  VideoPlaybackMode videoPlaybackMode;
  bool showStorageLocationsInDrawer;

  /// Category shortcuts (Images, Videos, Audio, Documents) in the side drawer.
  /// [categoryShortcutsEnabled] is the master switch; [categoryShortcutOrder]
  /// and [hiddenCategoryShortcuts] hold `FileCategory.storageKey`s. Hiding a
  /// shortcut only removes it from the drawer -- the category itself and the
  /// files it gathers are untouched.
  bool categoryShortcutsEnabled;
  List<String> categoryShortcutOrder;
  List<String> hiddenCategoryShortcuts;

  /// The order of the side menu's blocks (vaults, bookmarks, storage,
  /// categories, authenticator) as `DrawerSection.storageKey`s. Read it through
  /// `DrawerSection.orderedFrom`, which repairs a list that is missing a block
  /// or has one the app no longer knows.
  List<String> drawerSectionOrder;

  /// Order and visibility of the Home page sections (`HomeSection.storageKey`).
  List<String> homeSectionOrder;
  List<String> hiddenHomeSections;

  /// What each category browser last showed, by `FileCategory.storageKey`:
  /// the source (`CategorySourceFilter.storageKey`) and whether the original
  /// folder structure was on (the keys of the categories where it is).
  Map<String, String> categorySources;
  List<String> categoryFolderStructure;

  /// The layout each category browser (and the gallery) was last left in, by
  /// `FileCategory.storageKey`, as [BrowserLayoutMode.toJson]. Without it every
  /// visit started again from the default grid.
  Map<String, String> categoryLayouts;
  bool autoLockOnShareImport;
  QuickActionLockMode quickActionLockMode;
  bool enableAuthenticator;
  bool authenticatorShowNumbers;

  /// Music players draw the track's waveform as their timeline (the ordinary
  /// seek slider when off). Shared by the viewer's player and the library's
  /// Now Playing panel.
  bool useWaveformTimeline;

  /// Music players tint their background with light picked from the cover
  /// (a plain background when off): the viewer's player, the Now Playing
  /// panel and the mini player.
  bool useAmbientBackground;
  AuthenticatorSearchPlacement authenticatorSearchPlacement;
  AppSkinPreset appSkinPreset;
  CustomAppSkin customAppSkin;
  List<CustomAppSkin> customAppSkins;
  FileManagerSkin fileManagerSkin;
  bool fileManagerFollowsAppSkin;
  bool editorFollowsAppSkin;
  Map<String, dynamic> editorAppearancePrefs;
  int appSkinSchemaVersion;
  KeyboardShortcutBindings keyboardShortcuts;
  String? _masterPasswordHash;
  String? _masterPasswordSalt;
  String? _masterPatternHash;
  String? _masterPinHash;

  AppSettings({
    this.useMasterPassword = false,
    this.masterUnlockMethod = MasterUnlockMethod.password,
    this.defaultDocumentProvider = false,
    this.videoAutoPlay = true,
    this.persistLocalTransferRecords = true,
    this.blockScreenshots = true,
    this.scramblePinPad = false,
    this.hidePatternTrace = false,
    this.sessionOnlyVaults = false,
    this.closeToTray = false,
    this.mountDriveLetter,
    this.mountFolder,
    this.keepVaultsRunningInBackground = false,
    this.lightModeEnabled = false,
    this.lightModeDelayMins = kDefaultLightModeDelayMins,
    this.memoryProfile = kMemoryProfileAuto,
    this.categoryIndexInVaults = true,
    this.lockContainersOnScreenLock = true,
    this.defaultDerivedKeyCacheEnabled = false,
    this.autoLockMins = 0,
    this.autoLockScreenLockOnly = false,
    this.lockAppOnScreenLock = true,
    this.appLockAfterMins = 0,
    this.appLockScreenLockOnly = false,
    this.maskHideAfterMins = 0,
    BrowserLayoutMode? defaultLayoutMode,
    this.useBrowserTabs = true,
    this.newTabBehavior = NewTabBehavior.duplicate,
    this.newTabStorageId = kNewTabLocalStorageId,
    this.useDualPaneBrowsing = false,
    this.desktopPreviewPaneCollapsed = false,
    this.dockedSidebarCollapsed = false,
    this.tabSwipeGestures = const TabSwipeGestures(),
    this.appBarAtBottom = false,
    this.predictiveBackAnimations = true,
    this.toastMode = ToastMode.all,
    this.containerSortMode = ContainerSortMode.manual,
    this.dashboardLayoutMode = DashboardLayoutMode.cards,
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = false,
    this.useOledBlackTheme = false,
    this.autoOpenOnUnlock = false,
    this.defaultFileSortBy = SortBy.name,
    this.defaultFileSortAscending = true,
    this.htmlEnableJavaScript = false,
    this.playlistScrollMode = PlaylistScrollMode.horizontal,
    this.languageCode,
    this.debugLoggingEnabled = false,
    this.deleteAfterImportMode = DeleteAfterImportMode.ask,
    this.audioRecordingQuality = AudioRecordingQuality.defaultQuality,
    this.videoMuted = false,
    this.motionPhotoAutoplay = false,
    this.videoPlaybackMode = VideoPlaybackMode.playOnce,
    this.showStorageLocationsInDrawer = true,
    this.categoryShortcutsEnabled = true,
    this.categoryShortcutOrder = FileCategory.defaultOrderKeys,
    this.hiddenCategoryShortcuts = const [],
    this.drawerSectionOrder = DrawerSection.defaultOrderKeys,
    this.homeSectionOrder = HomeSection.defaultOrderKeys,
    this.hiddenHomeSections = const [],
    this.categorySources = const {},
    this.categoryLayouts = const {},
    this.categoryFolderStructure = const [],
    this.autoLockOnShareImport = true,
    this.quickActionLockMode = QuickActionLockMode.leaveAsFound,
    this.enableAuthenticator = true,
    this.authenticatorShowNumbers = true,
    this.useWaveformTimeline = true,
    this.useAmbientBackground = true,
    this.authenticatorSearchPlacement = AuthenticatorSearchPlacement.bottom,
    this.appSkinPreset = AppSkinPreset.defaultSkin,
    this.customAppSkin = const CustomAppSkin(),
    this.customAppSkins = const [],
    this.fileManagerSkin = FileManagerSkin.classic,
    this.fileManagerFollowsAppSkin = true,
    this.editorFollowsAppSkin = true,
    Map<String, dynamic>? editorAppearancePrefs,
    this.appSkinSchemaVersion = 1,
    this.keyboardShortcuts = const KeyboardShortcutBindings(),
    Map<String, String>? extensionPreferences,
    this._masterPasswordHash,
    this._masterPasswordSalt,
    this._masterPatternHash,
    this._masterPinHash,
  }) : extensionPreferences = extensionPreferences ?? {},
       editorAppearancePrefs = editorAppearancePrefs ?? {},
       defaultLayoutMode = defaultLayoutMode ?? platformDefaultLayoutMode;

  /// Compact list on desktop, where a mouse and a big screen favour density;
  /// the two-row detailed list on phones.
  static BrowserLayoutMode get platformDefaultLayoutMode =>
      PlatformFeatures.isDesktop
      ? BrowserLayoutMode.compact
      : BrowserLayoutMode.detailed;

  Axis get playlistScrollDirection => playlistScrollMode.axis;
  set playlistScrollDirection(Axis axis) {
    playlistScrollMode = axis == Axis.vertical
        ? PlaylistScrollMode.verticalPage
        : PlaylistScrollMode.horizontal;
  }

  String? get masterPasswordHash => _masterPasswordHash;
  String? get masterPasswordSalt => _masterPasswordSalt;
  String? get masterPatternHash => _masterPatternHash;
  String? get masterPinHash => _masterPinHash;

  bool get hasMasterPassword => _masterPasswordHash != null;
  bool get hasMasterPin => _masterPinHash != null;
  bool get hasMasterPattern => _masterPatternHash != null;

  /// True when at least one of password/PIN/pattern is stored.
  bool get hasMasterCredential =>
      hasMasterPassword || hasMasterPin || hasMasterPattern;

  /// Whether the app-wide lock gate is actually in force: switched on *and*
  /// something to unlock it with exists. Every place that used to ask
  /// `useMasterPassword && masterPasswordHash != null` asks this instead.
  bool get masterLockActive => useMasterPassword && hasMasterCredential;

  /// Whether [method] is something that can be used to unlock right now.
  /// Biometrics count as unlockable only through the credential behind them,
  /// so they are never reported here.
  bool hasMasterCredentialFor(MasterUnlockMethod method) => switch (method) {
    MasterUnlockMethod.password => hasMasterPassword,
    MasterUnlockMethod.pin => hasMasterPin,
    MasterUnlockMethod.pattern => hasMasterPattern,
    MasterUnlockMethod.biometrics => false,
  };

  /// The credentials that are set, in [MasterUnlockMethod.credentials] order.
  List<MasterUnlockMethod> get configuredMasterCredentials => [
    for (final m in MasterUnlockMethod.credentials)
      if (hasMasterCredentialFor(m)) m,
  ];

  /// A set credential other than [shown], or null when [shown] is all there
  /// is. Pass [MasterUnlockMethod.biometrics] to get the first set credential.
  MasterUnlockMethod? masterFallbackFor(MasterUnlockMethod shown) {
    for (final m in configuredMasterCredentials) {
      if (m != shown) return m;
    }
    return null;
  }

  void _setHashMaterial(String hash, String salt) {
    _masterPasswordHash = hash;
    _masterPasswordSalt = salt;
  }

  void _clearHashMaterial() {
    _masterPasswordHash = null;
    _masterPasswordSalt = null;
  }

  void _setPatternHash(String hash) => _masterPatternHash = hash;
  void _clearPatternHash() => _masterPatternHash = null;
  void _setPinHash(String hash) => _masterPinHash = hash;
  void _clearPinHash() => _masterPinHash = null;

  bool get needsHashUpgrade =>
      _masterPasswordHash != null &&
      (_masterPasswordSalt == null || _masterPasswordSalt!.isEmpty) &&
      _masterPasswordHash!.length == 8;

  AppSettings copyWith({
    bool? useMasterPassword,
    MasterUnlockMethod? masterUnlockMethod,
    bool? defaultDocumentProvider,
    bool? videoAutoPlay,
    bool? persistLocalTransferRecords,
    bool? blockScreenshots,
    bool? scramblePinPad,
    bool? hidePatternTrace,
    bool? sessionOnlyVaults,
    bool? closeToTray,
    String? mountDriveLetter,
    bool clearMountDriveLetter = false,
    String? mountFolder,
    bool clearMountFolder = false,
    bool? keepVaultsRunningInBackground,
    bool? lightModeEnabled,
    int? lightModeDelayMins,
    String? memoryProfile,
    bool? categoryIndexInVaults,
    bool? defaultDerivedKeyCacheEnabled,
    bool? lockContainersOnScreenLock,
    int? autoLockMins,
    bool? autoLockScreenLockOnly,
    bool? lockAppOnScreenLock,
    int? appLockAfterMins,
    bool? appLockScreenLockOnly,
    int? maskHideAfterMins,
    ContainerSortMode? containerSortMode,
    DashboardLayoutMode? dashboardLayoutMode,
    ThemeMode? themeMode,
    bool? useDynamicColor,
    bool? useOledBlackTheme,
    BrowserLayoutMode? defaultLayoutMode,
    bool? useBrowserTabs,
    NewTabBehavior? newTabBehavior,
    String? newTabStorageId,
    bool? useDualPaneBrowsing,
    bool? desktopPreviewPaneCollapsed,
    bool? dockedSidebarCollapsed,
    TabSwipeGestures? tabSwipeGestures,
    bool? appBarAtBottom,
    bool? predictiveBackAnimations,
    ToastMode? toastMode,
    Map<String, String>? extensionPreferences,
    bool? autoOpenOnUnlock,
    String? masterPasswordHash,
    String? masterPasswordSalt,
    String? masterPatternHash,
    String? masterPinHash,
    SortBy? defaultFileSortBy,
    bool? defaultFileSortAscending,
    bool? htmlEnableJavaScript,
    PlaylistScrollMode? playlistScrollMode,
    Axis? playlistScrollDirection,
    String? languageCode,
    bool clearLanguageCode = false,
    bool? debugLoggingEnabled,
    DeleteAfterImportMode? deleteAfterImportMode,
    AudioRecordingQuality? audioRecordingQuality,
    bool? videoMuted,
    bool? motionPhotoAutoplay,
    VideoPlaybackMode? videoPlaybackMode,
    bool? showStorageLocationsInDrawer,
    bool? categoryShortcutsEnabled,
    List<String>? categoryShortcutOrder,
    List<String>? hiddenCategoryShortcuts,
    List<String>? drawerSectionOrder,
    List<String>? homeSectionOrder,
    List<String>? hiddenHomeSections,
    Map<String, String>? categorySources,
    Map<String, String>? categoryLayouts,
    List<String>? categoryFolderStructure,
    bool? autoLockOnShareImport,
    QuickActionLockMode? quickActionLockMode,
    bool? enableAuthenticator,
    bool? authenticatorShowNumbers,
    bool? useWaveformTimeline,
    bool? useAmbientBackground,
    AuthenticatorSearchPlacement? authenticatorSearchPlacement,
    AppSkinPreset? appSkinPreset,
    CustomAppSkin? customAppSkin,
    List<CustomAppSkin>? customAppSkins,
    FileManagerSkin? fileManagerSkin,
    bool? fileManagerFollowsAppSkin,
    bool? editorFollowsAppSkin,
    Map<String, dynamic>? editorAppearancePrefs,
    int? appSkinSchemaVersion,
    KeyboardShortcutBindings? keyboardShortcuts,
  }) {
    return AppSettings(
      useMasterPassword: useMasterPassword ?? this.useMasterPassword,
      masterUnlockMethod: masterUnlockMethod ?? this.masterUnlockMethod,
      defaultDocumentProvider:
          defaultDocumentProvider ?? this.defaultDocumentProvider,
      videoAutoPlay: videoAutoPlay ?? this.videoAutoPlay,
      persistLocalTransferRecords:
          persistLocalTransferRecords ?? this.persistLocalTransferRecords,
      blockScreenshots: blockScreenshots ?? this.blockScreenshots,
      scramblePinPad: scramblePinPad ?? this.scramblePinPad,
      hidePatternTrace: hidePatternTrace ?? this.hidePatternTrace,
      sessionOnlyVaults: sessionOnlyVaults ?? this.sessionOnlyVaults,
      closeToTray: closeToTray ?? this.closeToTray,
      mountDriveLetter: clearMountDriveLetter
          ? null
          : (mountDriveLetter ?? this.mountDriveLetter),
      mountFolder: clearMountFolder ? null : (mountFolder ?? this.mountFolder),
      keepVaultsRunningInBackground:
          keepVaultsRunningInBackground ?? this.keepVaultsRunningInBackground,
      lightModeEnabled: lightModeEnabled ?? this.lightModeEnabled,
      lightModeDelayMins: lightModeDelayMins ?? this.lightModeDelayMins,
      memoryProfile: memoryProfile ?? this.memoryProfile,
      categoryIndexInVaults:
          categoryIndexInVaults ?? this.categoryIndexInVaults,
      defaultDerivedKeyCacheEnabled:
          defaultDerivedKeyCacheEnabled ?? this.defaultDerivedKeyCacheEnabled,
      lockContainersOnScreenLock:
          lockContainersOnScreenLock ?? this.lockContainersOnScreenLock,
      autoLockMins: autoLockMins ?? this.autoLockMins,
      autoLockScreenLockOnly:
          autoLockScreenLockOnly ?? this.autoLockScreenLockOnly,
      lockAppOnScreenLock: lockAppOnScreenLock ?? this.lockAppOnScreenLock,
      appLockAfterMins: appLockAfterMins ?? this.appLockAfterMins,
      appLockScreenLockOnly:
          appLockScreenLockOnly ?? this.appLockScreenLockOnly,
      maskHideAfterMins: maskHideAfterMins ?? this.maskHideAfterMins,
      defaultLayoutMode: defaultLayoutMode ?? this.defaultLayoutMode,
      useBrowserTabs: useBrowserTabs ?? this.useBrowserTabs,
      newTabBehavior: newTabBehavior ?? this.newTabBehavior,
      newTabStorageId: newTabStorageId ?? this.newTabStorageId,
      useDualPaneBrowsing: useDualPaneBrowsing ?? this.useDualPaneBrowsing,
      desktopPreviewPaneCollapsed:
          desktopPreviewPaneCollapsed ?? this.desktopPreviewPaneCollapsed,
      dockedSidebarCollapsed:
          dockedSidebarCollapsed ?? this.dockedSidebarCollapsed,
      tabSwipeGestures: tabSwipeGestures ?? this.tabSwipeGestures,
      appBarAtBottom: appBarAtBottom ?? this.appBarAtBottom,
      predictiveBackAnimations:
          predictiveBackAnimations ?? this.predictiveBackAnimations,
      toastMode: toastMode ?? this.toastMode,
      containerSortMode: containerSortMode ?? this.containerSortMode,
      dashboardLayoutMode: dashboardLayoutMode ?? this.dashboardLayoutMode,
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      useOledBlackTheme: useOledBlackTheme ?? this.useOledBlackTheme,
      extensionPreferences: extensionPreferences ?? this.extensionPreferences,
      autoOpenOnUnlock: autoOpenOnUnlock ?? this.autoOpenOnUnlock,
      masterPasswordHash: masterPasswordHash ?? _masterPasswordHash,
      masterPasswordSalt: masterPasswordSalt ?? _masterPasswordSalt,
      masterPatternHash: masterPatternHash ?? _masterPatternHash,
      masterPinHash: masterPinHash ?? _masterPinHash,
      defaultFileSortBy: defaultFileSortBy ?? this.defaultFileSortBy,
      defaultFileSortAscending:
          defaultFileSortAscending ?? this.defaultFileSortAscending,
      htmlEnableJavaScript: htmlEnableJavaScript ?? this.htmlEnableJavaScript,
      playlistScrollMode:
          playlistScrollMode ??
          (playlistScrollDirection != null
              ? (playlistScrollDirection == Axis.vertical
                    ? PlaylistScrollMode.verticalPage
                    : PlaylistScrollMode.horizontal)
              : this.playlistScrollMode),
      languageCode: clearLanguageCode
          ? null
          : (languageCode ?? this.languageCode),
      debugLoggingEnabled: debugLoggingEnabled ?? this.debugLoggingEnabled,
      deleteAfterImportMode:
          deleteAfterImportMode ?? this.deleteAfterImportMode,
      audioRecordingQuality:
          audioRecordingQuality ?? this.audioRecordingQuality,
      videoMuted: videoMuted ?? this.videoMuted,
      motionPhotoAutoplay: motionPhotoAutoplay ?? this.motionPhotoAutoplay,
      videoPlaybackMode: videoPlaybackMode ?? this.videoPlaybackMode,
      showStorageLocationsInDrawer:
          showStorageLocationsInDrawer ?? this.showStorageLocationsInDrawer,
      categoryShortcutsEnabled:
          categoryShortcutsEnabled ?? this.categoryShortcutsEnabled,
      categoryShortcutOrder:
          categoryShortcutOrder ?? this.categoryShortcutOrder,
      hiddenCategoryShortcuts:
          hiddenCategoryShortcuts ?? this.hiddenCategoryShortcuts,
      drawerSectionOrder: drawerSectionOrder ?? this.drawerSectionOrder,
      homeSectionOrder: homeSectionOrder ?? this.homeSectionOrder,
      hiddenHomeSections: hiddenHomeSections ?? this.hiddenHomeSections,
      categorySources: categorySources ?? this.categorySources,
      categoryLayouts: categoryLayouts ?? this.categoryLayouts,
      categoryFolderStructure:
          categoryFolderStructure ?? this.categoryFolderStructure,
      autoLockOnShareImport:
          autoLockOnShareImport ??
          (quickActionLockMode != null
              ? quickActionLockMode != QuickActionLockMode.leaveOpen
              : this.autoLockOnShareImport),
      quickActionLockMode: quickActionLockMode ?? this.quickActionLockMode,
      enableAuthenticator: enableAuthenticator ?? this.enableAuthenticator,
      authenticatorShowNumbers:
          authenticatorShowNumbers ?? this.authenticatorShowNumbers,
      useWaveformTimeline: useWaveformTimeline ?? this.useWaveformTimeline,
      useAmbientBackground: useAmbientBackground ?? this.useAmbientBackground,
      authenticatorSearchPlacement:
          authenticatorSearchPlacement ?? this.authenticatorSearchPlacement,
      appSkinPreset: appSkinPreset ?? this.appSkinPreset,
      customAppSkin: customAppSkin ?? this.customAppSkin,
      customAppSkins: customAppSkins ?? this.customAppSkins,
      fileManagerSkin: fileManagerSkin ?? this.fileManagerSkin,
      fileManagerFollowsAppSkin:
          fileManagerFollowsAppSkin ?? this.fileManagerFollowsAppSkin,
      editorFollowsAppSkin: editorFollowsAppSkin ?? this.editorFollowsAppSkin,
      editorAppearancePrefs:
          editorAppearancePrefs ?? this.editorAppearancePrefs,
      appSkinSchemaVersion: appSkinSchemaVersion ?? this.appSkinSchemaVersion,
      keyboardShortcuts: keyboardShortcuts ?? this.keyboardShortcuts,
    );
  }

  /// Every persisted field is in exactly one of the three groups below, so a
  /// new setting has to be classified when it is added:
  ///
  /// * [configurationToJson] -- how the app *behaves* (locks, defaults,
  ///   playback/import handling, language). Travels with Settings -> Export.
  /// * [interfaceToJson] -- how the app *looks and is laid out* (theme mode,
  ///   view modes, editor appearance, ...). Travels with both Settings ->
  ///   Export and App skin -> Export ("Skins and interface").
  /// * [skinsToJson] -- the skin library and which skin is active. Owned by
  ///   the App skin screens; Settings -> Export includes the library only
  ///   when asked to.
  Map<String, dynamic> toJson() => {
    ...configurationToJson(),
    ...interfaceToJson(),
    ...skinsToJson(),
  };

  /// Behavior, security and defaults. Never contains the master-password,
  /// pattern or PIN hashes (they live in their own secure-storage keys).
  Map<String, dynamic> configurationToJson() => {
    'useMasterPassword': useMasterPassword,
    'masterUnlockMethod': masterUnlockMethod.toJson(),
    'defaultDocumentProvider': defaultDocumentProvider,
    'videoAutoPlay': videoAutoPlay,
    'persistLocalTransferRecords': persistLocalTransferRecords,
    'blockScreenshots': blockScreenshots,
    'scramblePinPad': scramblePinPad,
    'hidePatternTrace': hidePatternTrace,
    'sessionOnlyVaults': sessionOnlyVaults,
    'closeToTray': closeToTray,
    'mountDriveLetter': mountDriveLetter,
    'mountFolder': mountFolder,
    'keepVaultsRunningInBackground': keepVaultsRunningInBackground,
    'lightModeEnabled': lightModeEnabled,
    'lightModeDelayMins': lightModeDelayMins,
    'memoryProfile': memoryProfile,
    'categoryIndexInVaults': categoryIndexInVaults,
    'defaultDerivedKeyCacheEnabled': defaultDerivedKeyCacheEnabled,
    'lockContainersOnScreenLock': lockContainersOnScreenLock,
    'autoLockMins': autoLockMins,
    'autoLockScreenLockOnly': autoLockScreenLockOnly,
    'lockAppOnScreenLock': lockAppOnScreenLock,
    'appLockAfterMins': appLockAfterMins,
    'appLockScreenLockOnly': appLockScreenLockOnly,
    'maskHideAfterMins': maskHideAfterMins,
    'extensionPreferences': extensionPreferences,
    'useBrowserTabs': useBrowserTabs,
    'newTabBehavior': newTabBehavior.toJson(),
    'newTabStorageId': newTabStorageId,
    'useDualPaneBrowsing': useDualPaneBrowsing,
    'desktopPreviewPaneCollapsed': desktopPreviewPaneCollapsed,
    'tabSwipeGestures': tabSwipeGestures.toJson(),
    'autoOpenOnUnlock': autoOpenOnUnlock,
    'htmlEnableJavaScript': htmlEnableJavaScript,
    'languageCode': languageCode,
    'debugLoggingEnabled': debugLoggingEnabled,
    'deleteAfterImportMode': deleteAfterImportMode.toJson(),
    'audioRecordingQuality': audioRecordingQuality.toJson(),
    'videoMuted': videoMuted,
    'motionPhotoAutoplay': motionPhotoAutoplay,
    'videoPlaybackMode': videoPlaybackMode.name,
    'autoLockOnShareImport': autoLockOnShareImport,
    'quickActionLockMode': quickActionLockMode.toJson(),
    'enableAuthenticator': enableAuthenticator,
    'keyboardShortcuts': keyboardShortcuts.toJson(),
  };

  /// Look and layout: everything the "Appearance & Interface" pages and the
  /// per-screen appearance sheets let the person change.
  Map<String, dynamic> interfaceToJson() => {
    'themeMode': themeMode.index,
    'useDynamicColor': useDynamicColor,
    'defaultLayoutMode': defaultLayoutMode.toJson(),
    'defaultFileSortBy': defaultFileSortBy.toJson(),
    'defaultFileSortAscending': defaultFileSortAscending,
    'containerSortMode': containerSortMode.toJson(),
    'dashboardLayoutMode': dashboardLayoutMode.toJson(),
    'showStorageLocationsInDrawer': showStorageLocationsInDrawer,
    'dockedSidebarCollapsed': dockedSidebarCollapsed,
    'categoryShortcutsEnabled': categoryShortcutsEnabled,
    'categoryShortcutOrder': categoryShortcutOrder,
    'hiddenCategoryShortcuts': hiddenCategoryShortcuts,
    'drawerSectionOrder': drawerSectionOrder,
    'homeSectionOrder': homeSectionOrder,
    'hiddenHomeSections': hiddenHomeSections,
    'categorySources': categorySources,
    'categoryLayouts': categoryLayouts,
    'categoryFolderStructure': categoryFolderStructure,
    'appBarAtBottom': appBarAtBottom,
    'predictiveBackAnimations': predictiveBackAnimations,
    'toastMode': toastMode.toJson(),
    'playlistScrollMode': playlistScrollMode.toJson(),
    'playlistScrollDirection':
        playlistScrollMode == PlaylistScrollMode.verticalPage
        ? 'vertical'
        : (playlistScrollMode == PlaylistScrollMode.verticalContinuous
              ? 'verticalContinuous'
              : 'horizontal'),
    'authenticatorShowNumbers': authenticatorShowNumbers,
    'useWaveformTimeline': useWaveformTimeline,
    'useAmbientBackground': useAmbientBackground,
    'authenticatorSearchPlacement': authenticatorSearchPlacement.toJson(),
    'fileManagerSkin': fileManagerSkin.toJson(),
    'fileManagerFollowsAppSkin': fileManagerFollowsAppSkin,
    'editorFollowsAppSkin': editorFollowsAppSkin,
    'editorAppearancePrefs': editorAppearancePrefs,
  };

  /// The skin library and the active selection. Unlike the other two groups
  /// this is not merged field-by-field: skins are added, selected and removed
  /// through the App skin screens.
  Map<String, dynamic> skinsToJson() => {
    'appSkinPreset': appSkinPreset.id,
    'useOledBlackTheme': useOledBlackTheme,
    'customAppSkin': customAppSkin.toJson(),
    'customAppSkins': customAppSkins.map((skin) => skin.toJson()).toList(),
    'appSkinSchemaVersion': appSkinSchemaVersion,
  };

  /// A copy of this with every *configuration* field taken from [other].
  /// Interface fields, skins and the private hash material stay as they are.
  AppSettings withConfigurationFrom(AppSettings other) => copyWith(
    useMasterPassword: other.useMasterPassword,
    masterUnlockMethod: other.masterUnlockMethod,
    defaultDocumentProvider: other.defaultDocumentProvider,
    videoAutoPlay: other.videoAutoPlay,
    persistLocalTransferRecords: other.persistLocalTransferRecords,
    blockScreenshots: other.blockScreenshots,
    scramblePinPad: other.scramblePinPad,
    hidePatternTrace: other.hidePatternTrace,
    sessionOnlyVaults: other.sessionOnlyVaults,
    closeToTray: other.closeToTray,
    // copyWith can't set a null ("automatic") through the value alone.
    mountDriveLetter: other.mountDriveLetter,
    clearMountDriveLetter: other.mountDriveLetter == null,
    mountFolder: other.mountFolder,
    clearMountFolder: other.mountFolder == null,
    keepVaultsRunningInBackground: other.keepVaultsRunningInBackground,
    lightModeEnabled: other.lightModeEnabled,
    lightModeDelayMins: other.lightModeDelayMins,
    memoryProfile: other.memoryProfile,
    categoryIndexInVaults: other.categoryIndexInVaults,
    defaultDerivedKeyCacheEnabled: other.defaultDerivedKeyCacheEnabled,
    lockContainersOnScreenLock: other.lockContainersOnScreenLock,
    autoLockMins: other.autoLockMins,
    autoLockScreenLockOnly: other.autoLockScreenLockOnly,
    lockAppOnScreenLock: other.lockAppOnScreenLock,
    appLockAfterMins: other.appLockAfterMins,
    appLockScreenLockOnly: other.appLockScreenLockOnly,
    maskHideAfterMins: other.maskHideAfterMins,
    extensionPreferences: other.extensionPreferences,
    useBrowserTabs: other.useBrowserTabs,
    newTabBehavior: other.newTabBehavior,
    newTabStorageId: other.newTabStorageId,
    useDualPaneBrowsing: other.useDualPaneBrowsing,
    desktopPreviewPaneCollapsed: other.desktopPreviewPaneCollapsed,
    tabSwipeGestures: other.tabSwipeGestures,
    autoOpenOnUnlock: other.autoOpenOnUnlock,
    htmlEnableJavaScript: other.htmlEnableJavaScript,
    // copyWith can't set a null language through `languageCode` alone.
    languageCode: other.languageCode,
    clearLanguageCode: other.languageCode == null,
    debugLoggingEnabled: other.debugLoggingEnabled,
    deleteAfterImportMode: other.deleteAfterImportMode,
    audioRecordingQuality: other.audioRecordingQuality,
    videoMuted: other.videoMuted,
    motionPhotoAutoplay: other.motionPhotoAutoplay,
    videoPlaybackMode: other.videoPlaybackMode,
    autoLockOnShareImport: other.autoLockOnShareImport,
    quickActionLockMode: other.quickActionLockMode,
    enableAuthenticator: other.enableAuthenticator,
    keyboardShortcuts: other.keyboardShortcuts,
  );

  /// A copy of this with every *interface* field taken from [other].
  /// Configuration, skins and the private hash material stay as they are.
  AppSettings withInterfaceFrom(AppSettings other) => copyWith(
    themeMode: other.themeMode,
    useDynamicColor: other.useDynamicColor,
    defaultLayoutMode: other.defaultLayoutMode,
    defaultFileSortBy: other.defaultFileSortBy,
    defaultFileSortAscending: other.defaultFileSortAscending,
    containerSortMode: other.containerSortMode,
    dashboardLayoutMode: other.dashboardLayoutMode,
    showStorageLocationsInDrawer: other.showStorageLocationsInDrawer,
    dockedSidebarCollapsed: other.dockedSidebarCollapsed,
    categoryShortcutsEnabled: other.categoryShortcutsEnabled,
    categoryShortcutOrder: other.categoryShortcutOrder,
    hiddenCategoryShortcuts: other.hiddenCategoryShortcuts,
    drawerSectionOrder: other.drawerSectionOrder,
    homeSectionOrder: other.homeSectionOrder,
    hiddenHomeSections: other.hiddenHomeSections,
    categorySources: other.categorySources,
    categoryLayouts: other.categoryLayouts,
    categoryFolderStructure: other.categoryFolderStructure,
    appBarAtBottom: other.appBarAtBottom,
    predictiveBackAnimations: other.predictiveBackAnimations,
    toastMode: other.toastMode,
    playlistScrollMode: other.playlistScrollMode,
    authenticatorShowNumbers: other.authenticatorShowNumbers,
    useWaveformTimeline: other.useWaveformTimeline,
    useAmbientBackground: other.useAmbientBackground,
    authenticatorSearchPlacement: other.authenticatorSearchPlacement,
    fileManagerSkin: other.fileManagerSkin,
    fileManagerFollowsAppSkin: other.fileManagerFollowsAppSkin,
    editorFollowsAppSkin: other.editorFollowsAppSkin,
    editorAppearancePrefs: other.editorAppearancePrefs,
  );

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    useMasterPassword: j['useMasterPassword'] as bool? ?? false,
    // Migrates pre-existing installs: the boolean this replaced only ever
    // meant "biometrics"; a settings file with no 'masterUnlockMethod' key
    // yet is always from before pattern/PIN quick-unlock existed.
    masterUnlockMethod: j['masterUnlockMethod'] != null
        ? MasterUnlockMethod.fromJson(j['masterUnlockMethod'] as String?)
        : (j['masterPasswordIsFingerprint'] as bool? ?? false)
        ? MasterUnlockMethod.biometrics
        : MasterUnlockMethod.password,
    defaultDocumentProvider: j['defaultDocumentProvider'] as bool? ?? false,
    videoAutoPlay: j['videoAutoPlay'] as bool? ?? true,
    persistLocalTransferRecords:
        j['persistLocalTransferRecords'] as bool? ?? true,
    blockScreenshots: j['blockScreenshots'] as bool? ?? true,
    scramblePinPad: j['scramblePinPad'] as bool? ?? false,
    hidePatternTrace: j['hidePatternTrace'] as bool? ?? false,
    sessionOnlyVaults: j['sessionOnlyVaults'] as bool? ?? false,
    closeToTray: j['closeToTray'] as bool? ?? false,
    // A malformed value means "automatic", not a settings file that cannot be read.
    mountDriveLetter: j['mountDriveLetter'] is String
        ? j['mountDriveLetter'] as String
        : null,
    mountFolder: j['mountFolder'] is String ? j['mountFolder'] as String : null,
    keepVaultsRunningInBackground:
        j['keepVaultsRunningInBackground'] as bool? ?? false,
    lightModeEnabled: j['lightModeEnabled'] as bool? ?? false,
    // Settings files can be imported, so never trust the stored range.
    lightModeDelayMins:
        ((j['lightModeDelayMins'] as num?)?.toInt() ??
                kDefaultLightModeDelayMins)
            .clamp(kMinLightModeDelayMins, kMaxLightModeDelayMins)
            .toInt(),
    memoryProfile: normalizeMemoryProfile(j['memoryProfile']),
    categoryIndexInVaults: j['categoryIndexInVaults'] as bool? ?? true,
    defaultDerivedKeyCacheEnabled:
        j['defaultDerivedKeyCacheEnabled'] as bool? ?? false,
    containerSortMode: ContainerSortMode.fromJson(
      j['containerSortMode'] as String?,
    ),
    dashboardLayoutMode: DashboardLayoutMode.fromJson(
      j['dashboardLayoutMode'] as String?,
    ),
    themeMode: j['themeMode'] != null
        ? ThemeMode.values[j['themeMode'] as int]
        : ThemeMode.system,
    useDynamicColor: j['useDynamicColor'] as bool? ?? false,
    useOledBlackTheme: j['useOledBlackTheme'] as bool? ?? false,
    lockContainersOnScreenLock:
        j['lockContainersOnScreenLock'] as bool? ?? true,
    autoLockMins: j['autoLockMins'] as int? ?? 0,
    autoLockScreenLockOnly: j['autoLockScreenLockOnly'] as bool? ?? false,
    // Migrates installs from before App Lock and Vault Auto-Lock had
    // separate timeouts: they used to share lockContainersOnScreenLock/
    // autoLockMins for both. A settings file with no 'lockAppOnScreenLock'/
    // 'appLockAfterMins' key yet is always from before this split, so seed
    // the new app-gate-only settings from the old shared ones once (only
    // when a master password was actually in use -- otherwise there's
    // nothing to preserve), the same way masterUnlockMethod below backfills
    // from the legacy masterPasswordIsFingerprint boolean it replaced.
    lockAppOnScreenLock:
        j['lockAppOnScreenLock'] as bool? ??
        ((j['useMasterPassword'] as bool? ?? false)
            ? (j['lockContainersOnScreenLock'] as bool? ?? true)
            : true),
    appLockAfterMins:
        j['appLockAfterMins'] as int? ??
        ((j['useMasterPassword'] as bool? ?? false)
            ? (j['autoLockMins'] as int? ?? 0)
            : 0),
    appLockScreenLockOnly: j['appLockScreenLockOnly'] as bool? ?? false,
    maskHideAfterMins: normalizeMaskHideAfterMins(j['maskHideAfterMins']),
    defaultLayoutMode:
        BrowserLayoutMode.fromJson(j['defaultLayoutMode'] as String?) ??
        AppSettings.platformDefaultLayoutMode,
    useBrowserTabs: j['useBrowserTabs'] as bool? ?? true,
    newTabBehavior: NewTabBehavior.fromJson(j['newTabBehavior']),
    newTabStorageId: (j['newTabStorageId'] as String?)?.isNotEmpty == true
        ? j['newTabStorageId'] as String
        : kNewTabLocalStorageId,
    useDualPaneBrowsing: j['useDualPaneBrowsing'] as bool? ?? false,
    desktopPreviewPaneCollapsed:
        j['desktopPreviewPaneCollapsed'] as bool? ?? false,
    dockedSidebarCollapsed: j['dockedSidebarCollapsed'] as bool? ?? false,
    // Older versions saved one `tabEdgeSwipe` mode; it still seeds the three
    // gestures until the new value has been saved.
    tabSwipeGestures: TabSwipeGestures.fromJson(
      j['tabSwipeGestures'],
      legacyMode: j['tabEdgeSwipe'] as String?,
    ),
    appBarAtBottom: j['appBarAtBottom'] as bool? ?? false,
    predictiveBackAnimations: j['predictiveBackAnimations'] as bool? ?? true,
    toastMode: ToastMode.fromJson(j['toastMode']),
    extensionPreferences:
        (j['extensionPreferences'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v as String),
        ) ??
        {},
    autoOpenOnUnlock: j['autoOpenOnUnlock'] as bool? ?? false,
    defaultFileSortBy: SortBy.fromJson(j['defaultFileSortBy'] as String?),
    defaultFileSortAscending: j['defaultFileSortAscending'] as bool? ?? true,
    htmlEnableJavaScript: j['htmlEnableJavaScript'] as bool? ?? false,
    playlistScrollMode: PlaylistScrollMode.fromJson(
      j['playlistScrollMode'] as String? ??
          j['playlistScrollDirection'] as String?,
    ),
    languageCode: j['languageCode'] as String?,
    debugLoggingEnabled: j['debugLoggingEnabled'] as bool? ?? false,
    deleteAfterImportMode: DeleteAfterImportMode.fromJson(
      j['deleteAfterImportMode'] as String?,
    ),
    audioRecordingQuality: AudioRecordingQuality.fromJson(
      j['audioRecordingQuality'] as String?,
    ),
    videoMuted: j['videoMuted'] as bool? ?? false,
    motionPhotoAutoplay: j['motionPhotoAutoplay'] as bool? ?? false,
    videoPlaybackMode: VideoPlaybackMode.fromJson(
      j['videoPlaybackMode'] as String?,
    ),
    showStorageLocationsInDrawer:
        j['showStorageLocationsInDrawer'] as bool? ?? true,
    categoryShortcutsEnabled: j['categoryShortcutsEnabled'] as bool? ?? true,
    categoryShortcutOrder:
        (j['categoryShortcutOrder'] as List?)?.whereType<String>().toList() ??
        FileCategory.defaultOrderKeys,
    hiddenCategoryShortcuts:
        (j['hiddenCategoryShortcuts'] as List?)?.whereType<String>().toList() ??
        const [],
    drawerSectionOrder:
        (j['drawerSectionOrder'] as List?)?.whereType<String>().toList() ??
        DrawerSection.defaultOrderKeys,
    homeSectionOrder:
        (j['homeSectionOrder'] as List?)?.whereType<String>().toList() ??
        HomeSection.defaultOrderKeys,
    hiddenHomeSections:
        (j['hiddenHomeSections'] as List?)?.whereType<String>().toList() ??
        const [],
    categorySources: {
      for (final e in ((j['categorySources'] as Map?) ?? const {}).entries)
        if (e.key is String && e.value is String)
          e.key as String: e.value as String,
    },
    categoryLayouts: {
      for (final e in ((j['categoryLayouts'] as Map?) ?? const {}).entries)
        if (e.key is String &&
            e.value is String &&
            BrowserLayoutMode.fromJson(e.value as String) != null)
          e.key as String: e.value as String,
    },
    categoryFolderStructure:
        (j['categoryFolderStructure'] as List?)?.whereType<String>().toList() ??
        const [],
    autoLockOnShareImport: j['autoLockOnShareImport'] as bool? ?? true,
    quickActionLockMode: j['quickActionLockMode'] != null
        ? QuickActionLockMode.fromJson(j['quickActionLockMode'] as String?)
        : (j['autoLockOnShareImport'] as bool? ?? true)
        ? QuickActionLockMode.leaveAsFound
        : QuickActionLockMode.leaveOpen,
    enableAuthenticator: j['enableAuthenticator'] as bool? ?? true,
    authenticatorShowNumbers: j['authenticatorShowNumbers'] as bool? ?? true,
    useWaveformTimeline: j['useWaveformTimeline'] as bool? ?? true,
    useAmbientBackground: j['useAmbientBackground'] as bool? ?? true,
    authenticatorSearchPlacement: AuthenticatorSearchPlacement.fromJson(
      j['authenticatorSearchPlacement'] as String?,
    ),
    appSkinPreset: AppSkinPreset.fromJson(j['appSkinPreset']),
    customAppSkin: CustomAppSkin.fromJson(j['customAppSkin']),
    customAppSkins: j['customAppSkins'] is List
        ? (j['customAppSkins'] as List)
              .whereType<Map>()
              .map(CustomAppSkin.fromJson)
              .toList()
        : const [],
    fileManagerSkin: FileManagerSkin.fromJson(j['fileManagerSkin']),
    fileManagerFollowsAppSkin:
        j['fileManagerFollowsAppSkin'] as bool? ??
        ((j['appSkinSchemaVersion'] as int? ?? 0) >= 1),
    editorFollowsAppSkin:
        j['editorFollowsAppSkin'] as bool? ??
        ((j['appSkinSchemaVersion'] as int? ?? 0) >= 1),
    editorAppearancePrefs: j['editorAppearancePrefs'] is Map
        ? Map<String, dynamic>.from(j['editorAppearancePrefs'] as Map)
        : {},
    appSkinSchemaVersion: j['appSkinSchemaVersion'] as int? ?? 0,
    keyboardShortcuts: KeyboardShortcutBindings.fromJson(
      j['keyboardShortcuts'],
    ),
  );
}

@Riverpod(keepAlive: true)
AppSettingsService appSettingsService(Ref ref) => const AppSettingsService();

/// The lock-input privacy switches as of the last settings load or save.
///
/// Readable synchronously, so a PIN pad or pattern grid is already right on its
/// first frame: waiting for [AppSettingsService.loadSettings] there would draw
/// the ordered pad and then shuffle it under the person's finger.
abstract final class LockInputPrivacy {
  static bool scramblePinPad = false;
  static bool hidePatternTrace = false;

  static void _remember(AppSettings settings) {
    scramblePinPad = settings.scramblePinPad;
    hidePatternTrace = settings.hidePatternTrace;
  }
}

class AppSettingsService {
  const AppSettingsService();

  static Future<void> _writeQueue = Future<void>.value();

  Future<T> _withWriteLock<T>(Future<T> Function() action) {
    final previous = _writeQueue;
    final done = Completer<void>();
    _writeQueue = done.future;
    return () async {
      await previous;
      try {
        return await action();
      } finally {
        done.complete();
      }
    }();
  }

  /// Storage key for the whole [AppSettings] blob (everything [toJson]
  /// covers -- never the master-password hash/salt or pattern/PIN hashes,
  /// which have their own dedicated [_secure] keys above and their own
  /// load/save paths below). Kept behind [AppSecureStorage] rather than a
  /// plain file for the same reason those hashes already were: this is
  /// app-lock/theme/behavior config, not itself secret, but it's cheap to
  /// encrypt at rest and there's no reason to leave it as the one plain-JSON
  /// file sitting next to the (also now-encrypted, see
  /// FileManagerToolbarService) toolbar config.
  static const _kSettingsBlob = 'app_settings_blob_v1';

  /// In-memory copy of the *raw decrypted* settings blob (never the parsed
  /// [AppSettings] -- callers freely mutate the object they get back, so each
  /// [loadSettings] call still builds its own fresh instance from this
  /// string). [loadSettings] has dozens of call sites, several of them on
  /// every cold start and on every file open, and each used to cost a
  /// platform-channel hop plus a Keystore decrypt.
  ///
  /// Only the blob is cached. The master-password hash/salt and the pattern
  /// and PIN hashes keep being read from secure storage every time. The blob
  /// itself is documented above as non-secret app configuration.
  static String? _cachedBlob;

  /// Bumped by every [invalidateCache] so a read that was already in flight
  /// when a write happened can't store its (now stale) result afterwards.
  static int _cacheGeneration = 0;

  /// Drops the cached blob. Called around every write in this class, and by
  /// the app bootstrap when native code wipes secure storage (panic purge),
  /// which this class can't observe on its own.
  static void invalidateCache() {
    _cachedBlob = null;
    _cacheGeneration++;
  }

  Future<String?> _readSettingsBlob() async {
    final cached = _cachedBlob;
    if (cached != null) return cached;
    final generation = _cacheGeneration;
    final blob = await _secure.read(key: _kSettingsBlob);
    // A null read is never cached, so first-run/legacy-migration and
    // post-wipe states are always re-checked against real storage.
    if (blob != null && generation == _cacheGeneration) {
      _cachedBlob = blob;
    }
    return blob;
  }

  /// Where [AppSettings] lived before the switch to [_kSettingsBlob] above.
  /// Consulted only by [_migrateLegacySettings], once per install, to move
  /// an existing user's settings into the encrypted store; deleted once
  /// migrated so plaintext doesn't linger alongside the encrypted copy.
  static Future<File> get _legacySettingsFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/app_settings.json');
  }

  /// One-time migration from [_legacySettingsFile] to [_kSettingsBlob].
  /// Returns null (caller falls back to [AppSettings] defaults) when
  /// there's no legacy file -- i.e. this is a fresh install, not an
  /// upgrade, so there's nothing to migrate.
  Future<AppSettings?> _migrateLegacySettings() async {
    final legacy = await _legacySettingsFile;
    if (!await legacy.exists()) return null;
    final raw = jsonDecode(await legacy.readAsString()) as Map<String, dynamic>;
    final settings = AppSettings.fromJson(raw);
    await _secure.write(
      key: _kSettingsBlob,
      value: jsonEncode(settings.toJson()),
    );
    invalidateCache();
    try {
      await legacy.delete();
    } catch (_) {
      // Best-effort: the encrypted copy written above is the source of
      // truth from here on regardless (loadSettings checks it first, every
      // time), so a failed delete only leaves a stale, never-read plaintext
      // file behind rather than losing anything.
    }
    return settings;
  }

  Future<AppSettings> loadSettings() async {
    AppSettings settings;
    try {
      final blob = await _readSettingsBlob();
      if (blob != null) {
        settings = AppSettings.fromJson(
          jsonDecode(blob) as Map<String, dynamic>,
        );
      } else {
        settings = await _migrateLegacySettings() ?? AppSettings();
      }
      // Only on a successful read: a storage glitch must not switch these off.
      LockInputPrivacy._remember(settings);
    } catch (_) {
      settings = AppSettings();
    }
    if (settings.useMasterPassword) {
      final hash = await _secure.read(key: _kMasterHash);
      final salt = await _secure.read(key: _kMasterSalt) ?? '';
      if (hash != null) {
        settings._setHashMaterial(hash, salt);
      }
      // Every stored credential is loaded: password, PIN and pattern are
      // independent of each other, and the gate offers whichever are set.
      final patternHash = await _secure.read(key: _kMasterPatternHash);
      if (patternHash != null) settings._setPatternHash(patternHash);
      final pinHash = await _secure.read(key: _kMasterPinHash);
      if (pinHash != null) settings._setPinHash(pinHash);
      // The active method must be something that can actually unlock. If it
      // names a credential that is not set (stale settings), use one that is.
      final active = settings.masterUnlockMethod;
      if (active.isCredential && !settings.hasMasterCredentialFor(active)) {
        final replacement = settings.configuredMasterCredentials.firstOrNull;
        if (replacement != null) settings.masterUnlockMethod = replacement;
      }
    }
    return settings;
  }

  /// Saves general settings while retaining skin preferences written by the
  /// dedicated read/modify/write methods below. Several legacy callers build
  /// an AppSettings copy from a screen snapshot, so this protects newer skin
  /// and editor choices from being replaced by that older snapshot.
  Future<void> saveSettings(AppSettings settings) => _withWriteLock(() async {
    final current = await loadSettings();
    await _saveSettings(
      settings.copyWith(
        appSkinPreset: current.appSkinPreset,
        customAppSkin: current.customAppSkin,
        customAppSkins: current.customAppSkins,
        fileManagerSkin: current.fileManagerSkin,
        fileManagerFollowsAppSkin: current.fileManagerFollowsAppSkin,
        editorFollowsAppSkin: current.editorFollowsAppSkin,
        editorAppearancePrefs: current.editorAppearancePrefs,
        appSkinSchemaVersion: current.appSkinSchemaVersion,
      ),
    );
  });

  /// Replaces the complete settings snapshot, used for an explicit import or
  /// a one-time migration where the caller has already resolved all fields.
  Future<void> replaceSettings(AppSettings settings) =>
      _withWriteLock(() => _saveSettings(settings));

  /// Updates one or more settings against the latest persisted snapshot.
  /// Serializing the read/modify/write avoids independent skin and editor
  /// preference changes overwriting each other when they happen together.
  Future<AppSettings> updateSettings(
    AppSettings Function(AppSettings current) updater,
  ) => _withWriteLock(() async {
    final current = await loadSettings();
    final updated = updater(current);
    await _saveSettings(updated);
    return updated;
  });

  Future<void> _saveSettings(AppSettings settings) async {
    LockInputPrivacy._remember(settings);
    // Invalidate on both sides of the write: before, so nothing reads the old
    // blob from cache while the write is in flight; after, so a read that
    // began before the write finished can't have repopulated the cache with
    // the old value (see _cacheGeneration).
    invalidateCache();
    try {
      await _secure.write(
        key: _kSettingsBlob,
        value: jsonEncode(settings.toJson()),
      );
    } catch (_) {
      // Same reasoning as FileManagerToolbarService.save(): the caller's
      // in-memory settings object already reflects the change for this
      // session; a failed write only risks it not surviving a restart.
    } finally {
      invalidateCache();
    }
  }

  /// Stores the master password. With [makeActive] (the default) it also
  /// becomes the method the gate shows first; pass false to set or change it
  /// while another method stays in front.
  Future<void> saveMasterPassword(
    AppSettings settings,
    String hash,
    String salt, {
    bool makeActive = true,
  }) async {
    settings._setHashMaterial(hash, salt);
    if (makeActive) settings.masterUnlockMethod = MasterUnlockMethod.password;
    await _secure.write(key: _kMasterHash, value: hash);
    await _secure.write(key: _kMasterSalt, value: salt);
    await saveSettings(settings);
  }

  /// Turns the whole master lock off: wipes the password, the PIN and the
  /// pattern together. To drop just one of them, use
  /// [clearMasterPasswordCredential], [clearMasterPin] or
  /// [clearMasterPattern].
  Future<void> clearMasterPassword(AppSettings settings) async {
    settings._clearHashMaterial();
    settings._clearPatternHash();
    settings._clearPinHash();
    settings.masterUnlockMethod = MasterUnlockMethod.password;
    await _secure.delete(key: _kMasterHash);
    await _secure.delete(key: _kMasterSalt);
    await _secure.delete(key: _kMasterPatternHash);
    await _secure.delete(key: _kMasterPinHash);
    await saveSettings(settings);
  }

  /// Removes only the master password, leaving the PIN and pattern alone.
  /// The caller makes sure another credential remains and that the active
  /// method does not point at the password afterwards.
  Future<void> clearMasterPasswordCredential(AppSettings settings) async {
    settings._clearHashMaterial();
    await _secure.delete(key: _kMasterHash);
    await _secure.delete(key: _kMasterSalt);
    await saveSettings(settings);
  }

  /// Persists a new master-gate unlock pattern. With [makeActive] (the
  /// default) it also becomes the active [MasterUnlockMethod], the same way
  /// drawing a pattern for a vault makes [ContainerUnlockMethod.pattern] that
  /// container's method; pass false to set or change it while another method
  /// stays in front.
  Future<void> saveMasterPattern(
    AppSettings settings,
    String hash, {
    bool makeActive = true,
  }) async {
    settings._setPatternHash(hash);
    if (makeActive) settings.masterUnlockMethod = MasterUnlockMethod.pattern;
    await _secure.write(key: _kMasterPatternHash, value: hash);
    await saveSettings(settings);
  }

  Future<void> clearMasterPattern(AppSettings settings) async {
    settings._clearPatternHash();
    await _secure.delete(key: _kMasterPatternHash);
    await saveSettings(settings);
  }

  /// Persists a new master-gate unlock PIN, mirroring [saveMasterPattern]
  /// (including [makeActive]).
  Future<void> saveMasterPin(
    AppSettings settings,
    String hash, {
    bool makeActive = true,
  }) async {
    settings._setPinHash(hash);
    if (makeActive) settings.masterUnlockMethod = MasterUnlockMethod.pin;
    await _secure.write(key: _kMasterPinHash, value: hash);
    await saveSettings(settings);
  }

  Future<void> clearMasterPin(AppSettings settings) async {
    settings._clearPinHash();
    await _secure.delete(key: _kMasterPinHash);
    await saveSettings(settings);
  }

  /// Switches which method the lock gate shows first, without touching any
  /// stored hash. The caller makes sure the method can actually be used (its
  /// credential is set, or for biometrics that some credential is).
  Future<void> setMasterUnlockMethod(
    AppSettings settings,
    MasterUnlockMethod method,
  ) async {
    settings.masterUnlockMethod = method;
    await saveSettings(settings);
  }
}
