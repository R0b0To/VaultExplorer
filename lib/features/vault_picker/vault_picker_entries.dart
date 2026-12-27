import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/sort_mixin.dart';

/// What a vault picker lists for one folder: [raw] narrowed to folders when
/// [foldersOnly] and to names containing [query], folders first, then sorted
/// the same way as the file browser.
List<RawEntry> pickerEntries(
  List<RawEntry> raw, {
  bool foldersOnly = false,
  String query = '',
  SortBy sortBy = SortBy.name,
  bool sortAscending = true,
}) {
  final needle = query.trim().toLowerCase();
  return raw
      .where(
        (e) =>
            (!foldersOnly || e.isDir) &&
            (needle.isEmpty || e.lowercaseName.contains(needle)),
      )
      .toList()
    ..sort(
      (a, b) => compareEntriesWithPinned(
        a,
        b,
        sortBy: sortBy,
        sortAscending: sortAscending,
        directoriesFirst: true,
      ),
    );
}

/// Path of [name] inside the folder [dirPath] ('' is the root).
String pickerPath(String dirPath, String name) =>
    dirPath.isEmpty ? name : '$dirPath/$name';
