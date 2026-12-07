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
