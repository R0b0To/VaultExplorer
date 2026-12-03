// The rules the desktop import follows, as pure functions (no engine, no I/O), so they can be tested without a
// native library and compared with Android's `ImportExportHandlers.kt` case for case.
//
// Dart owns import policy (docs/architecture.md, invariant 12): the case sensitivity of the destination is decided
// here and sent with each pick, and the native side does not re-derive it. Android implements the same rules in
// Kotlin (`uniqueNameAgainst`, `fitsWithinSafetyMargin`, the child-collision walk in `importEntryRecursive`); the
// shared known-answer table in test/fixtures/import_policy.tsv is read by the Dart tests and by the Kotlin tests,
// so the two cannot drift apart unnoticed.
import 'package:vaultexplorer/core/filesystem/filesystem_type.dart';
import 'package:vaultexplorer/core/filesystem/name_validation.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

/// Share of the free space held back for filesystem overhead (ImportExportHandlers.SPACE_SAFETY_MARGIN).
const double kSpaceSafetyMargin = 0.01;

/// True if [totalBytes] fits in [available] once [kSpaceSafetyMargin] is held back
/// (ImportExportHandlers.fitsWithinSafetyMargin; both truncate the margin-adjusted space toward zero).
bool fitsWithinSafetyMargin(int totalBytes, int available) =>
    totalBytes <= (available * (1.0 - kSpaceSafetyMargin)).toInt();

/// The form of [name] used to compare names on a destination with the given case sensitivity.
String foldName(String name, bool caseSensitive) => caseSensitive ? name : name.toLowerCase();

/// "name" -> "name (1)" -> "name (2)" ..., keeping the extension (ImportExportHandlers.uniqueNameAgainst).
/// [existingFolded] holds names already folded with [foldName]. A leading dot is not an extension separator, and
/// neither is a trailing one.
String uniqueNameAgainst(Set<String> existingFolded, String desiredName, {bool caseSensitive = false}) {
  if (!existingFolded.contains(foldName(desiredName, caseSensitive))) return desiredName;
  final dot = desiredName.lastIndexOf('.');
  final hasExt = dot > 0 && dot < desiredName.length - 1;
  final base = hasExt ? desiredName.substring(0, dot) : desiredName;
  final ext = hasExt ? desiredName.substring(dot) : '';
  for (var n = 1;; n++) {
    final candidate = '$base ($n)$ext';
    if (!existingFolded.contains(foldName(candidate, caseSensitive))) return candidate;
  }
}

/// Destination names for [names] written side by side into one folder of a case-insensitive destination, which is
/// what a host folder is treated as for export (ImportExportHandlers.resolveCaseCollisions; the shared golden table
/// has `collide` rows). The first claimant of each lower-cased name keeps it; every later one that differs only by
/// case gets a unique "name (1)" that also avoids every other name in the list, so no entry replaces another and
/// nothing is dropped. The result has the same size and order as [names].
List<String> resolveCaseCollisions(List<String> names) {
  final claimed = <String>{};
  final taken = <String>{for (final n in names) n.toLowerCase()};
  final result = <String>[];
  for (final n in names) {
    if (claimed.add(n.toLowerCase())) {
      result.add(n);
      continue;
    }
    final unique = uniqueNameAgainst(taken, n, caseSensitive: false);
    taken.add(unique.toLowerCase());
    claimed.add(unique.toLowerCase());
    result.add(unique);
  }
  return result;
}

/// [name] with every problem a Windows file system (FAT32, exFAT, NTFS: the same character, reserved-name and
/// trailing-character rules) has with it repaired, for an export to a Windows folder. A vault can hold names such as
/// `a:b`, `CON.txt` or `notes.` that the host cannot create; without this the export of that entry fails. Characters
/// the rules forbid (and control characters) become `_`, a reserved device name gets a leading `_`, and trailing
/// spaces and dots become `_` (Windows would strip them silently). The rules are the shared ones of
/// `FilesystemRules` / `isReservedDeviceName` (name_validation.dart checks the same table), not a copy. A name that
/// needs no repair is returned unchanged. Names over the length limit are left alone (a vault name of at most 255
/// UTF-8 bytes is never over 255 UTF-16 units).
///
/// The Windows shell code (drag-out, clipboard paste) needs the same repair without a round trip to Dart, so it has a
/// C++ twin: `packages/ve_desktop_transfer/windows/ve_host_safe_name.h`. Both are checked against the known-answer
/// table test/fixtures/host_safe_name_golden.tsv; change a rule here and in the header, and add a row.
String hostSafeExportName(String name) {
  final rules = FilesystemRules.of(FilesystemType.ntfs);
  final out = StringBuffer();
  for (final code in name.codeUnits) {
    final control = rules.disallowControlChars && (code <= 0x1F || code == 0x7F);
    out.writeCharCode(rules.illegalCharCodes.contains(code) || control ? 0x5F : code);
  }
  var safe = out.toString();
  if (safe.isEmpty) return '_';
  if (rules.disallowReservedDeviceNames && isReservedDeviceName(safe)) safe = '_$safe';
  if (rules.disallowTrailingSpaceOrDot) {
    safe = safe.replaceFirstMapped(RegExp(r'[ .]+$'), (m) => '_' * m.group(0)!.length);
  }
  return safe;
}

/// The names the children of one exported vault folder get in the host folder, in order: first made holdable by a
/// Windows host ([windowsHost], via [hostSafeExportName]), then kept apart where they differ only by case
/// ([resolveCaseCollisions]), so two names that repair to the same text (`a:b` and `a_b`) cannot replace each other.
List<String> planExportNames(List<String> names, {required bool windowsHost}) =>
    resolveCaseCollisions(windowsHost ? [for (final n in names) hostSafeExportName(n)] : names);

final AppLocalizationsEn _english = AppLocalizationsEn();

/// Why [name] cannot be created under the rule set [fsType], one English sentence per problem; empty when it
/// can. [fsType] is `encryptedVault` for a folder vault and `unknownConservative` for a disk-image container
/// (Android's `FilesystemNameValidator.kindFor`); `null` skips the check.
List<String> importNameIssues(String name, FilesystemType? fsType, {required bool isDir}) {
  if (fsType == null) return const <String>[];
  final result = validateEntryName(
    name,
    fsType,
    entryType: isDir ? EntryType.folder : EntryType.file,
    l10n: _english,
  );
  return [for (final issue in result.issues) issue.message];
}

/// One child of a folder being imported.
class ImportChild {
  const ImportChild(this.name, {required this.isDir});
  final String name;
  final bool isDir;
}

/// What to do with one child: import it as [destName], or skip it for [skipReasons].
class ChildImportPlan {
  const ChildImportPlan.importAs(this.sourceName, String this.destName) : skipReasons = const <String>[];
  const ChildImportPlan.skip(this.sourceName, this.skipReasons) : destName = null;

  final String sourceName;

  /// The name to create it under; null when the child is skipped.
  final String? destName;
  final List<String> skipReasons;

  bool get isSkipped => destName == null;
}

/// Plans the children of one imported folder, in order (the walk in ImportExportHandlers.importEntryRecursive):
///
///  * a child whose name the destination cannot hold is skipped, with the reasons;
///  * on a destination that treats "Notes" and "notes" as one name ([caseSensitive] false), a child whose name
///    collides with an earlier sibling is imported under a unique name ("notes (1)") instead of silently
///    replacing it. The unique name avoids every source sibling and everything in [existingFolded] (names the
///    folder already holds, folded to lower case).
List<ChildImportPlan> planChildImports(
  List<ImportChild> children, {
  required FilesystemType? fsType,
  required bool caseSensitive,
  Set<String> existingFolded = const <String>{},
}) {
  final plans = <ChildImportPlan>[];
  final claimed = <String>{};
  Set<String>? taken;
  for (final child in children) {
    final issues = importNameIssues(child.name, fsType, isDir: child.isDir);
    if (issues.isNotEmpty) {
      plans.add(ChildImportPlan.skip(child.name, issues));
      continue;
    }
    var destName = child.name;
    if (!caseSensitive && !claimed.add(child.name.toLowerCase())) {
      final names = taken ??= <String>{
        for (final c in children) c.name.toLowerCase(),
        ...existingFolded,
      };
      destName = uniqueNameAgainst(names, child.name, caseSensitive: false);
      names.add(destName.toLowerCase());
      claimed.add(destName.toLowerCase());
    }
    plans.add(ChildImportPlan.importAs(child.name, destName));
  }
  return plans;
}

/// True when both digests are the same length and hold the same bytes.
bool digestsEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
