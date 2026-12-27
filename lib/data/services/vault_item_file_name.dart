/// The file-name stem a vault item titled [title] is stored under.
///
/// A title is free text, but it becomes a file name inside the vault, and the
/// FAT, exFAT and NTFS filesystems most vaults use refuse `\ / : * ? " < > |`
/// and control characters, and names ending in a dot or a space. Those are
/// replaced (the item keeps its real title inside the file), so that a login
/// called `host:8080` or `a/b` can be saved at all. `/` matters on every
/// filesystem: left in, it would be read as a folder separator.
String vaultItemFileStem(String title) {
  final cleaned = title
      .replaceAll(_forbidden, '_')
      .replaceAll(_trailingDotsAndSpaces, '')
      .trimLeft();
  return cleaned.isEmpty ? '(untitled)' : cleaned;
}

final _forbidden = RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F]');
final _trailingDotsAndSpaces = RegExp(r'[. ]+$');
