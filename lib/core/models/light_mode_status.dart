/// Why Light mode would not close the interface right now, as reported by the
/// native side (`HeadlessUiPolicy.Blocker`) plus Dart's own lock-policy check.
///
/// Settings shows the first one under the Light mode toggle so a user who
/// switched it on can see what has to change, instead of it silently doing
/// nothing.
enum LightModeBlocker {
  /// An unlocked vault is governed by the app-wide *timed* inactivity lock, a
  /// timer that only the live interface can run. (Despite the name, "Screen Lock
  /// Only" does not cause this: native locks those vaults on screen-off itself.)
  /// Its auto-close must be "Never" or "Screen Lock Only", or the app-wide
  /// auto-lock "Screen Lock Only" or "Immediately".
  screenLockPolicy,

  /// Vaults are unlocked but nothing keeps their process alive, so closing the
  /// interface could lose them. Needs "Keep vaults running in background" or a
  /// vault shared with other apps.
  keepRunningOff,

  /// A USB vault is unlocked; its unplug handling belongs to the interface.
  usbVault,

  /// Something is running that the interface must outlive: a file operation,
  /// media playback, a recording, a picker, picture-in-picture, or Mask Mode
  /// keeping its vault view for the time set in "Hide vault after leaving".
  busy;

  /// Maps the stable codes sent by native; unknown codes (a newer or older
  /// native build) map to null and are ignored.
  static LightModeBlocker? fromCode(String code) => switch (code) {
    'screen_lock_policy' => screenLockPolicy,
    'keep_running_off' => keepRunningOff,
    'usb_vault' => usbVault,
    'busy' => busy,
    _ => null,
  };
}

class LightModeStatus {
  const LightModeStatus({required this.enabled, this.blockers = const []});

  /// Whether native has a Light mode delay (the toggle is on and has synced).
  final bool enabled;

  /// What currently stops the interface from being released, most important
  /// first. Empty means it will close after the chosen time in the background.
  final List<LightModeBlocker> blockers;

  bool get isReady => enabled && blockers.isEmpty;

  LightModeBlocker? get primaryBlocker =>
      blockers.isEmpty ? null : blockers.first;

  factory LightModeStatus.fromMap(Map<String, Object?>? map) {
    if (map == null) return const LightModeStatus(enabled: false);
    final blockers = <LightModeBlocker>[];
    final codes = map['blockers'];
    if (codes is List) {
      for (final code in codes) {
        final blocker = code is String ? LightModeBlocker.fromCode(code) : null;
        if (blocker != null && !blockers.contains(blocker)) {
          blockers.add(blocker);
        }
      }
    }
    return LightModeStatus(
      enabled: map['enabled'] == true,
      blockers: List.unmodifiable(blockers),
    );
  }

  /// Native's copy of the lock-policy verdict is the last one Dart pushed, which
  /// can lag a setting change by a moment. Dart has the live answer, so it
  /// replaces native's version of that one blocker. Only unlocked vaults can
  /// trigger it, so with none mounted it is dropped.
  LightModeStatus withDartVerdict({
    required bool hasMountedVaults,
    required bool allowsHeadlessUi,
  }) {
    final others = blockers.where((b) => b != LightModeBlocker.screenLockPolicy);
    final blocked = hasMountedVaults && !allowsHeadlessUi;
    return LightModeStatus(
      enabled: enabled,
      blockers: List.unmodifiable([
        if (blocked) LightModeBlocker.screenLockPolicy,
        ...others,
      ]),
    );
  }
}
