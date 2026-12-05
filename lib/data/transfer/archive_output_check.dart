// Is the archive that was just written really there? Checked before anything
// that was archived is deleted ("delete the originals after archiving"): the
// archiver's own "ok" is not enough to take the only copies away.
//
// Pure Dart: the caller lists the destination folder and passes what it found.

/// One entry of the destination folder's listing.
typedef ArchiveSibling = ({String name, int sizeBytes});

/// Whether the output of an archive called [archiveName] is present with
/// content. A split archive ([split]) has parts named after the archive
/// (`name.z01`, `name.z02`, ... for a zip, `name.7z.001`, ... for a 7z); one
/// non-empty part, or the last part under the archive's own name, is enough to
/// say the writer got that far.
bool archiveOutputPresent({
  required String archiveName,
  required bool split,
  required Iterable<ArchiveSibling> siblings,
}) {
  final lower = archiveName.toLowerCase();
  final stem = lower.endsWith('.zip')
      ? lower.substring(0, lower.length - 4)
      : lower;
  final partName = RegExp(
    '^(${RegExp.escape(stem)}\\.z\\d{2,}|${RegExp.escape(lower)}\\.\\d{3,})\$',
  );
  for (final s in siblings) {
    if (s.sizeBytes <= 0) continue;
    if (s.name == archiveName) return true;
    if (split && partName.hasMatch(s.name.toLowerCase())) return true;
  }
  return false;
}
