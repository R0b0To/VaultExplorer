import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:vaultexplorer/core/engine/desktop/book_zip.dart';

/// One entry of a test archive.
class ZipSpec {
  const ZipSpec(this.name, this.data, {this.deflate = true});

  final String name;
  final List<int> data;
  final bool deflate;
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _le16(int v) => [v & 0xFF, (v >> 8) & 0xFF];
List<int> _le32(int v) => [v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF];
List<int> _le64(int v) => [..._le32(v & 0xFFFFFFFF), ..._le32(v >> 32)];

/// A valid ZIP archive of [entries]. With [zip64] the central directory carries the Zip64 extra fields and the archive
/// ends with a Zip64 end-of-central-directory record, the way an archive over 4 GiB does.
Uint8List buildZip(List<ZipSpec> entries, {bool zip64 = false, String comment = ''}) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  for (final e in entries) {
    final name = utf8.encode(e.name);
    final raw = e.data;
    final stored = e.deflate && raw.isNotEmpty ? ZLibEncoder(raw: true, level: 6).convert(raw) : raw;
    final method = e.deflate && raw.isNotEmpty ? 8 : 0;
    final crc = crc32(raw);
    final offset = out.length;

    out
      ..add(_le32(0x04034b50))
      ..add(_le16(20))
      ..add(_le16(0x0800))
      ..add(_le16(method))
      ..add(_le16(0))
      ..add(_le16(0x21))
      ..add(_le32(crc))
      ..add(_le32(stored.length))
      ..add(_le32(raw.length))
      ..add(_le16(name.length))
      ..add(_le16(0))
      ..add(name)
      ..add(stored);

    final extra = zip64 ? [..._le16(0x0001), ..._le16(24), ..._le64(raw.length), ..._le64(stored.length), ..._le64(offset)] : <int>[];
    central
      ..add(_le32(0x02014b50))
      ..add(_le16(45))
      ..add(_le16(zip64 ? 45 : 20))
      ..add(_le16(0x0800))
      ..add(_le16(method))
      ..add(_le16(0))
      ..add(_le16(0x21))
      ..add(_le32(crc))
      ..add(_le32(zip64 ? 0xFFFFFFFF : stored.length))
      ..add(_le32(zip64 ? 0xFFFFFFFF : raw.length))
      ..add(_le16(name.length))
      ..add(_le16(extra.length))
      ..add(_le16(0))
      ..add(_le16(0))
      ..add(_le16(0))
      ..add(_le32(0))
      ..add(_le32(zip64 ? 0xFFFFFFFF : offset))
      ..add(name)
      ..add(extra);
  }
  final cdOffset = out.length;
  final cdBytes = central.toBytes();
  out.add(cdBytes);
  final zip64EocdAt = out.length;
  if (zip64) {
    out
      ..add(_le32(0x06064b50))
      ..add(_le64(44))
      ..add(_le16(45))
      ..add(_le16(45))
      ..add(_le32(0))
      ..add(_le32(0))
      ..add(_le64(entries.length))
      ..add(_le64(entries.length))
      ..add(_le64(cdBytes.length))
      ..add(_le64(cdOffset))
      ..add(_le32(0x07064b50))
      ..add(_le32(0))
      ..add(_le64(zip64EocdAt))
      ..add(_le32(1));
  }
  final commentBytes = utf8.encode(comment);
  out
    ..add(_le32(0x06054b50))
    ..add(_le16(0))
    ..add(_le16(0))
    ..add(_le16(zip64 ? 0xFFFF : entries.length))
    ..add(_le16(zip64 ? 0xFFFF : entries.length))
    ..add(_le32(zip64 ? 0xFFFFFFFF : cdBytes.length))
    ..add(_le32(zip64 ? 0xFFFFFFFF : cdOffset))
    ..add(_le16(commentBytes.length))
    ..add(commentBytes);
  return out.toBytes();
}

/// Bytes in memory as a [BookByteSource] that counts what was read from it and can be told to answer in small pieces.
class MemorySource implements BookByteSource {
  MemorySource(this.bytes, {this.maxChunk = 1 << 30});

  final Uint8List bytes;

  /// The most bytes one read call answers (a short read, as a vault stream may give).
  final int maxChunk;
  int bytesRead = 0;
  int reads = 0;
  bool closed = false;

  @override
  int get size => bytes.length;

  @override
  Future<Uint8List> read(int offset, int length) async {
    if (length <= 0 || offset < 0 || offset >= size) return Uint8List(0);
    final n = [length, size - offset, maxChunk].reduce((a, b) => a < b ? a : b);
    bytesRead += n;
    reads++;
    return Uint8List.sublistView(bytes, offset, offset + n);
  }

  @override
  Future<void> close() async => closed = true;
}
