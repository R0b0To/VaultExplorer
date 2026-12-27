import 'dart:typed_data';

import 'package:vaultexplorer/core/tags/byte_source.dart';

/// Reads the icon Windows shows for a program out of the PE file itself
/// (`.exe`, `.dll`, `.scr`, `.cpl`).
///
/// Only the headers, the resource directory and one icon image are fetched, so
/// a large installer costs a few small reads. The file is never executed or
/// written out: a Windows shell API would need a real path, which for vault
/// content means a decrypted copy on disk.
///
/// The input is untrusted. Every offset is range-checked by [BufferedReader],
/// and counts and sizes are capped.
class PeIconReader {
  PeIconReader._();

  static const int _typeIcon = 3;
  static const int _typeGroupIcon = 14;
  static const int _maxSections = 96;
  static const int _maxEntries = 4096;
  static const int _maxGroupImages = 64;
  static const int _maxImageBytes = 1024 * 1024;

  /// The program's icon as either a PNG or a one-image ICO, or null when the
  /// file is not a PE image or carries no icon.
  ///
  /// Like Explorer, this takes the first icon group in the file; from it, the
  /// smallest image at least [preferredSize] wide, otherwise the largest.
  static Future<Uint8List?> read(
    ByteSource source, {
    int preferredSize = 192,
  }) async {
    try {
      final res = await _Resources.open(
        BufferedReader(source, chunkSize: 4096, maxReads: 128),
      );
      if (res == null) return null;

      final group = await res.firstData(await res.directory(0, _typeGroupIcon));
      if (group == null || group.length < 6 || _u16(group, 2) != 1) return null;
      final count = _u16(group, 4);
      if (count == 0 || count > _maxGroupImages) return null;
      if (group.length < 6 + count * 14) return null;

      final images = <_Image>[
        for (var i = 0; i < count; i++) _Image(group, 6 + i * 14),
      ]..sort((a, b) => _compare(a, b, preferredSize));

      final icons = await res.directory(0, _typeIcon);
      if (icons == null) return null;
      for (final image in images) {
        final data = await res.firstData(
          await res.directory(icons, image.resourceId),
        );
        if (data == null || data.length < 8) continue;
        return _isPng(data) ? data : _wrapInIco(image, data);
      }
      return null;
    } on RangeError {
      return null;
    }
  }

  static int _compare(_Image a, _Image b, int wanted) {
    final aFits = a.width >= wanted;
    final bFits = b.width >= wanted;
    if (aFits != bFits) return aFits ? -1 : 1;
    if (a.width != b.width) {
      return aFits ? a.width - b.width : b.width - a.width;
    }
    return b.bitCount - a.bitCount;
  }

  static bool _isPng(Uint8List b) =>
      Bytes.startsWith(b, 0, const [0x89, 0x50, 0x4E, 0x47]);

  /// A `.ico` holding just [data] (a device-independent bitmap), which the
  /// image decoder understands where a bare bitmap would not be.
  static Uint8List _wrapInIco(_Image image, Uint8List data) {
    const headerSize = 6 + 16;
    final out = Uint8List(headerSize + data.length);
    final view = ByteData.sublistView(out);
    view.setUint16(2, 1, Endian.little); // type: icon
    view.setUint16(4, 1, Endian.little); // one image
    out.setRange(6, 6 + 8, image.header); // size, colours, planes, bit count
    view.setUint32(14, data.length, Endian.little);
    view.setUint32(18, headerSize, Endian.little);
    out.setRange(headerSize, out.length, data);
    return out;
  }

  static int _u16(Uint8List b, int o) => Bytes.u16le(b, o);
}

/// One entry of an icon group (`GRPICONDIRENTRY`).
class _Image {
  /// The first 8 bytes, which an `.ico` directory entry shares.
  final Uint8List header;
  final int width;
  final int bitCount;
  final int resourceId;

  _Image(Uint8List group, int o)
    : header = Uint8List.sublistView(group, o, o + 8),
      width = group[o] == 0 ? 256 : group[o],
      bitCount = Bytes.u16le(group, o + 6),
      resourceId = Bytes.u16le(group, o + 12);
}

typedef _Section = ({int address, int size, int offset});

/// The resource tree of a PE image. Directory offsets are relative to the
/// start of the tree, as they are in the file.
class _Resources {
  final BufferedReader _r;
  final List<_Section> _sections;

  /// File offset of the root resource directory.
  final int _base;

  _Resources._(this._r, this._sections, this._base);

  static Future<_Resources?> open(BufferedReader r) async {
    final dos = await r.bytes(0, 64);
    if (dos == null || !Bytes.startsWith(dos, 0, const [0x4D, 0x5A])) {
      return null;
    }
    final peAt = Bytes.u32le(dos, 0x3C);
    final head = await r.bytes(peAt, 24);
    if (head == null || !Bytes.startsWith(head, 0, const [0x50, 0x45, 0, 0])) {
      return null;
    }
    final sectionCount = Bytes.u16le(head, 6);
    final optionalSize = Bytes.u16le(head, 20);
    if (sectionCount == 0 || sectionCount > PeIconReader._maxSections) {
      return null;
    }

    final optional = await r.bytes(peAt + 24, optionalSize);
    if (optional == null || optional.length < 2) return null;
    final magic = Bytes.u16le(optional, 0);
    final int directories;
    if (magic == 0x10B) {
      directories = 96; // PE32
    } else if (magic == 0x20B) {
      directories = 112; // PE32+
    } else {
      return null;
    }
    // Data directory 2 is the resource table; the count sits just before them.
    final resourceEntry = directories + 2 * 8;
    if (optional.length < resourceEntry + 8 ||
        Bytes.u32le(optional, directories - 4) < 3) {
      return null;
    }
    final resourceAddress = Bytes.u32le(optional, resourceEntry);
    if (resourceAddress == 0) return null;

    final table = await r.bytes(peAt + 24 + optionalSize, sectionCount * 40);
    if (table == null) return null;
    final sections = <_Section>[
      for (var i = 0; i < sectionCount; i++)
        (
          address: Bytes.u32le(table, i * 40 + 12),
          size: Bytes.u32le(table, i * 40 + 16),
          offset: Bytes.u32le(table, i * 40 + 20),
        ),
    ];
    final base = _fileOffset(sections, resourceAddress);
    return base == null ? null : _Resources._(r, sections, base);
  }

  static int? _fileOffset(List<_Section> sections, int address) {
    for (final s in sections) {
      if (address >= s.address && address < s.address + s.size) {
        return s.offset + (address - s.address);
      }
    }
    return null;
  }

  /// The entries of the directory at [dir]: id (null for a named entry),
  /// target offset and whether the target is itself a directory.
  Future<List<({int? id, int target, bool isDirectory})>?> _entries(
    int dir,
  ) async {
    final head = await _r.bytes(_base + dir, 16);
    if (head == null) return null;
    final count = Bytes.u16le(head, 12) + Bytes.u16le(head, 14);
    if (count == 0 || count > PeIconReader._maxEntries) return null;
    final body = await _r.bytes(_base + dir + 16, count * 8);
    if (body == null) return null;
    return [
      for (var i = 0; i < count; i++)
        () {
          final name = Bytes.u32le(body, i * 8);
          final target = Bytes.u32le(body, i * 8 + 4);
          return (
            id: name >= 0x80000000 ? null : name,
            target: target % 0x80000000,
            isDirectory: target >= 0x80000000,
          );
        }(),
    ];
  }

  /// The subdirectory of [dir] whose id is [id], or null.
  Future<int?> directory(int dir, int id) async {
    for (final e in await _entries(dir) ?? const []) {
      if (e.id == id && e.isDirectory) return e.target;
    }
    return null;
  }

  /// The bytes of the first leaf under [dir] (name, then language levels).
  Future<Uint8List?> firstData(int? dir) async {
    var at = dir;
    for (var depth = 0; depth < 2 && at != null; depth++) {
      final entries = await _entries(at);
      if (entries == null) return null;
      final first = entries.first;
      if (first.isDirectory) {
        at = first.target;
        continue;
      }
      final leaf = await _r.bytes(_base + first.target, 16);
      if (leaf == null) return null;
      final size = Bytes.u32le(leaf, 4);
      if (size == 0 || size > PeIconReader._maxImageBytes) return null;
      final offset = _fileOffset(_sections, Bytes.u32le(leaf, 0));
      return offset == null ? null : _r.bytes(offset, size);
    }
    return null;
  }
}
