// Measuring a file by reading it, for providers whose reported size cannot be
// taken at its word. Pure Dart: the caller supplies the reads.

import 'dart:typed_data';

/// Reads up to `length` bytes at `offset`. Null means the read failed; an empty
/// list means there was nothing at that offset (the end of the file).
typedef ChunkReader = Future<Uint8List?> Function(int offset, int length);

/// What a file that reports a size of 0 really holds.
enum SourceContent {
  /// Nothing to read: a genuinely empty file.
  empty,

  /// Bytes were read, so the reported size of 0 meant "no size given".
  hasContent,

  /// The read failed; whether the file is empty is not known.
  unreadable,
}

/// A file on the storage-access framework reports 0 both when it is empty and
/// when the provider gives no size at all. Copying such a file as "empty" would
/// silently produce an empty copy, and a move would then delete the original.
/// One byte read tells the two apart.
Future<SourceContent> probeSourceContent(ChunkReader read) async {
  try {
    final first = await read(0, 1);
    if (first == null) return SourceContent.unreadable;
    return first.isEmpty ? SourceContent.empty : SourceContent.hasContent;
  } catch (_) {
    return SourceContent.unreadable;
  }
}

/// True only when the file is exactly [size] bytes: its last byte can be read
/// and nothing follows it. For a destination whose reported size is not
/// trusted (0 for a file that was just written), this is what lets a move
/// still be confirmed before the original is removed.
Future<bool> hasExactlyBytes(ChunkReader read, int size) async {
  if (size <= 0) return false;
  try {
    final last = await read(size - 1, 1);
    if (last == null || last.length != 1) return false;
    final after = await read(size, 1);
    return after != null && after.isEmpty;
  } catch (_) {
    return false;
  }
}
