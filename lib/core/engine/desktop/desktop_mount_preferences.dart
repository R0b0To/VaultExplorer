import 'dart:io' show Platform;

/// Fallback drive letter offered when "Drive letter" is chosen before a
/// specific letter has been stored.
const String kDefaultMountDriveLetter = 'V';

/// How an unlocked vault chooses its desktop OS mount point.
enum DesktopMountMode {
  /// Follow the global default configured in Settings.
  inherit('inherit'),

  /// Let VaultExplorer pick automatically (Z: down on Windows; app data dir on Linux).
  automatic('automatic'),

  /// Prefer a specific drive letter on Windows (`D`..`Z`).
  driveLetter('drive_letter'),

  /// Mount as a sub-folder inside a chosen directory.
  folder('folder');

  const DesktopMountMode(this.storageName);

  final String storageName;

  /// Parses a persisted storage token, falling back to [inherit] for unknown or null values.
  static DesktopMountMode fromStorageName(String? value) {
    for (final mode in values) {
      if (mode.storageName == value) return mode;
    }
    return DesktopMountMode.inherit;
  }
}

/// Concrete strategy used by [DesktopMounts] after resolving [DesktopMountMode.inherit].
enum ResolvedDesktopMountStrategy {
  automatic,
  driveLetter,
  folder,
}

/// Per-vault or per-unlock mount location override passed across IPC and saved
/// in container metadata.
class DesktopMountTarget {
  const DesktopMountTarget({
    this.mode = DesktopMountMode.inherit,
    this.driveLetter,
    this.folder,
  });

  static const DesktopMountTarget inherit = DesktopMountTarget();

  final DesktopMountMode mode;
  final String? driveLetter;
  final String? folder;

  bool get isInherit => mode == DesktopMountMode.inherit;

  /// Returns a copy whose [driveLetter] and [folder] have been normalized.
  DesktopMountTarget normalized() => DesktopMountTarget(
    mode: mode,
    driveLetter: DesktopMountPreferences.normalizeDriveLetter(driveLetter),
    folder: DesktopMountPreferences.normalizeFolder(folder),
  );

  /// Serializes into a compact IPC-friendly map.
  Map<String, Object?> toMap() => {
    'mode': mode.storageName,
    if (driveLetter != null) 'driveLetter': driveLetter,
    if (folder != null) 'folder': folder,
  };

  /// Reconstructs a [DesktopMountTarget] from a map, or returns null when absent.
  static DesktopMountTarget? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final mode = DesktopMountMode.fromStorageName(raw['mode'] as String?);
    final driveLetter = DesktopMountPreferences.normalizeDriveLetter(raw['driveLetter'] as String?);
    final folder = DesktopMountPreferences.normalizeFolder(raw['folder'] as String?);
    return DesktopMountTarget(mode: mode, driveLetter: driveLetter, folder: folder);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DesktopMountTarget &&
          other.mode == mode &&
          other.driveLetter == driveLetter &&
          other.folder == folder;

  @override
  int get hashCode => Object.hash(mode, driveLetter, folder);

  @override
  String toString() =>
      'DesktopMountTarget(mode: $mode, driveLetter: $driveLetter, folder: $folder)';
}

/// Effective desktop mount location produced by [DesktopMountPreferences.resolve].
class ResolvedDesktopMountLocation {
  const ResolvedDesktopMountLocation({
    required this.strategy,
    this.driveLetter,
    this.folder,
  });

  final ResolvedDesktopMountStrategy strategy;
  final String? driveLetter;
  final String? folder;

  /// True when mounting via a Windows drive letter instead of a directory.
  bool mountsAsDriveLetter({bool? isWindows}) =>
      (isWindows ?? Platform.isWindows) &&
      strategy != ResolvedDesktopMountStrategy.folder;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolvedDesktopMountLocation &&
          other.strategy == strategy &&
          other.driveLetter == driveLetter &&
          other.folder == folder;

  @override
  int get hashCode => Object.hash(strategy, driveLetter, folder);

  @override
  String toString() =>
      'ResolvedDesktopMountLocation(strategy: $strategy, driveLetter: $driveLetter, folder: $folder)';
}

/// Where on the desktop an unlocked vault is mounted, as chosen in Settings.
///
/// [DesktopMounts] reads this each time it mounts, the same way
/// `SessionOnlyMode` is read by the record files: the settings code copies the
/// saved values here (at startup, on a live refresh and when the setting is
/// changed) so the engine layer does not have to know about settings.
///
/// * **Windows** -- [driveLetter] picks the letter. Several vaults can be
///   mounted at once, so it is the letter the *first* one asks for; the next
///   ones take the free letters after it (see [driveLetterOrder]). With no
///   letter but a [folder], each vault is mounted as a new sub-folder of it.
///   With neither, letters are tried from Z: downwards.
/// * **Linux** -- [folder] is the folder each vault is mounted under, as a new
///   sub-folder named after the vault. With none, a folder under the app's
///   data directory is used. A drive letter means nothing here and is ignored.
class DesktopMountPreferences {
  DesktopMountPreferences._();

  /// A single upper-case letter from [firstLetter] to [lastLetter], or null
  /// for "choose automatically". Windows only.
  static String? driveLetter;

  /// An absolute folder path, or null for the default location.
  static String? folder;

  /// A, B (floppy drives) and C (the system drive) are never offered.
  static const String firstLetter = 'D';
  static const String lastLetter = 'Z';

  /// Every letter that can be chosen, `D` to `Z`.
  static List<String> get selectableLetters => [
    for (var c = firstLetter.codeUnitAt(0); c <= lastLetter.codeUnitAt(0); c++)
      String.fromCharCode(c),
  ];

  /// Replaces both values at once, dropping anything that is not usable.
  static void apply({String? driveLetter, String? folder}) {
    DesktopMountPreferences.driveLetter = normalizeDriveLetter(driveLetter);
    DesktopMountPreferences.folder = normalizeFolder(folder);
  }

  /// Resolves the global Settings mount preference into an effective strategy.
  static ResolvedDesktopMountLocation resolveGlobal({bool? isWindows}) {
    final windows = isWindows ?? Platform.isWindows;
    final letter = normalizeDriveLetter(driveLetter);
    final dir = normalizeFolder(folder);
    if (windows && letter != null) {
      return ResolvedDesktopMountLocation(
        strategy: ResolvedDesktopMountStrategy.driveLetter,
        driveLetter: letter,
      );
    }
    if (dir != null) {
      return ResolvedDesktopMountLocation(
        strategy: ResolvedDesktopMountStrategy.folder,
        folder: dir,
      );
    }
    return const ResolvedDesktopMountLocation(
      strategy: ResolvedDesktopMountStrategy.automatic,
    );
  }

  /// Resolves [target] against the global defaults for the active platform.
  static ResolvedDesktopMountLocation resolve(
    DesktopMountTarget? target, {
    bool? isWindows,
  }) {
    final windows = isWindows ?? Platform.isWindows;
    if (target == null || target.isInherit) {
      return resolveGlobal(isWindows: windows);
    }
    switch (target.mode) {
      case DesktopMountMode.inherit:
        return resolveGlobal(isWindows: windows);
      case DesktopMountMode.automatic:
        return const ResolvedDesktopMountLocation(
          strategy: ResolvedDesktopMountStrategy.automatic,
        );
      case DesktopMountMode.driveLetter:
        final letter = normalizeDriveLetter(target.driveLetter);
        if (windows && letter != null) {
          return ResolvedDesktopMountLocation(
            strategy: ResolvedDesktopMountStrategy.driveLetter,
            driveLetter: letter,
          );
        }
        return const ResolvedDesktopMountLocation(
          strategy: ResolvedDesktopMountStrategy.automatic,
        );
      case DesktopMountMode.folder:
        return ResolvedDesktopMountLocation(
          strategy: ResolvedDesktopMountStrategy.folder,
          folder: normalizeFolder(target.folder),
        );
    }
  }

  /// `d`, `D`, `D:` and `D:\` all mean `D`. Anything outside `D`-`Z`, or
  /// anything else at all, means "automatic" (null).
  static String? normalizeDriveLetter(String? value) {
    if (value == null) return null;
    var v = value.trim().toUpperCase();
    if (v.length >= 2 && v[1] == ':') {
      final rest = v.substring(2);
      if (rest.isNotEmpty && rest != '\\' && rest != '/') return null;
      v = v[0];
    }
    if (v.length != 1) return null;
    final c = v.codeUnitAt(0);
    if (c < firstLetter.codeUnitAt(0) || c > lastLetter.codeUnitAt(0)) {
      return null;
    }
    return v;
  }

  /// The trimmed path, or null when there is none. No check that it exists:
  /// it is created when the first vault is mounted.
  static String? normalizeFolder(String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return null;
    return v;
  }

  /// The letters to try for a new mount, in order.
  ///
  /// With no [preferred] letter: `Z` down to `D`, so vaults stay out of the way
  /// of the letters people already use. With one: that letter, then upwards to
  /// `Z`, then `D` up to the letter before it, so vaults chosen to live around
  /// `M:` end up together at `M:`, `N:`, `O:` ... rather than scattered.
  static List<String> driveLetterOrder(String? preferred) {
    final all = selectableLetters;
    final start = normalizeDriveLetter(preferred);
    if (start == null) return all.reversed.toList();
    final at = all.indexOf(start);
    return [...all.sublist(at), ...all.sublist(0, at)];
  }
}
