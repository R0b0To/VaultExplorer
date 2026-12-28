/// Just enough ZIP for the formats that are one: reading an entry, and writing
/// stored (uncompressed) entries, optionally behind a password.
library;

import 'dart:convert';
import 'dart:io' show RawZLibFilter;
import 'dart:math';
import 'dart:typed_data';

/// A larger entry than this isn't inflated.
const _maxEntryBytes = 64 * 1024 * 1024;

bool isZip(Uint8List b) => b.length > 4 && b[0] == 0x50 && b[1] == 0x4b && b[2] == 3 && b[3] == 4;

/// The content of the entry called [name], or null if there is none that can be
/// read (encrypted entries can't). Throws [FormatException] for a damaged one.
Uint8List? readZipEntry(Uint8List zip, String name) {
  final data = ByteData.sublistView(zip);
  int u16(int at) => data.getUint16(at, Endian.little);
  int u32(int at) => data.getUint32(at, Endian.little);

  // The end record sits behind a comment of at most 64 KiB.
  var end = zip.length - 22;
  final lowest = max(0, end - 0xffff);
  while (end >= lowest && u32(end) != 0x06054b50) {
    end--;
  }
  if (end < lowest) return null;

  var at = u32(end + 16);
  for (var i = u16(end + 10); i > 0; i--) {
    if (at + 46 > zip.length || u32(at) != 0x02014b50) return null;
    final nameLength = u16(at + 28);
    final next = at + 46 + nameLength + u16(at + 30) + u16(at + 32);
    if (next > zip.length) return null;
    final found = utf8.decode(
      Uint8List.sublistView(zip, at + 46, at + 46 + nameLength),
      allowMalformed: true,
    );
    if (found == name) {
      final encrypted = u16(at + 8) & 1 != 0;
      final method = u16(at + 10);
      final stored = u32(at + 20);
      final local = u32(at + 42);
      if (encrypted ||
          u32(at + 24) > _maxEntryBytes ||
          local + 30 > zip.length ||
          u32(local) != 0x04034b50) {
        return null;
      }
      final start = local + 30 + u16(local + 26) + u16(local + 28);
      if (start + stored > zip.length) return null;
      final body = Uint8List.sublistView(zip, start, start + stored);
      if (method == 0) return body;
      if (method == 8) return _inflateBounded(body, _maxEntryBytes);
      return null;
    }
    at = next;
  }
  return null;
}

/// Inflates raw DEFLATE bytes, stopping as soon as output exceeds [maxBytes]
/// so a zip bomb with a forged declared size can't exhaust memory.
Uint8List? _inflateBounded(Uint8List body, int maxBytes) {
  const chunkSize = 16 * 1024;
  final filter = RawZLibFilter.inflateFilter(raw: true);
  final out = BytesBuilder(copy: false);
  var offset = 0;
  var total = 0;
  while (true) {
    if (offset < body.length) {
      final end = min(offset + chunkSize, body.length);
      filter.process(body, offset, end);
      offset = end;
    }
    final flush = offset >= body.length;
    List<int>? chunk;
    var drained = false;
    while ((chunk = filter.processed(flush: flush)) != null) {
      total += chunk!.length;
      if (total > maxBytes) return null;
      out.add(chunk);
      drained = true;
    }
    if (flush && !drained) return out.takeBytes();
  }
}

/// A ZIP of [entries], stored. With [password] each is encrypted with the
/// traditional PKWARE scheme: weak, but what some importers require.
Uint8List storedZip(Map<String, Uint8List> entries, {String? password}) {
  final out = BytesBuilder(copy: false);
  final directory = BytesBuilder(copy: false);
  final now = DateTime.now();
  final time = (now.hour << 11) | (now.minute << 5) | (now.second ~/ 2);
  final date = ((now.year - 1980) << 9) | (now.month << 5) | now.day;
  final encrypt = password != null && password.isNotEmpty;

  Uint8List header(int length, void Function(ByteData) fill) {
    final bytes = Uint8List(length);
    fill(ByteData.sublistView(bytes));
    return bytes;
  }

  entries.forEach((name, content) {
    final nameBytes = utf8.encode(name);
    final crc = crc32(content);
    final body = encrypt ? _zipCrypto(content, utf8.encode(password), crc) : content;
    // Bit 0: encrypted. Bit 11: the name is UTF-8.
    final flags = (encrypt ? 1 : 0) | 0x800;
    final offset = out.length;

    // The fields a local header and a directory record share.
    void common(ByteData h, int at) {
      h.setUint16(at, 20, Endian.little); // version needed
      h.setUint16(at + 2, flags, Endian.little);
      h.setUint16(at + 4, 0, Endian.little); // stored
      h.setUint16(at + 6, time, Endian.little);
      h.setUint16(at + 8, date, Endian.little);
      h.setUint32(at + 10, crc, Endian.little);
      h.setUint32(at + 14, body.length, Endian.little);
      h.setUint32(at + 18, content.length, Endian.little);
      h.setUint16(at + 22, nameBytes.length, Endian.little);
    }

    out.add(header(30, (h) {
      h.setUint32(0, 0x04034b50, Endian.little);
      common(h, 4);
    }));
    out.add(nameBytes);
    out.add(body);
    directory.add(header(46, (h) {
      h.setUint32(0, 0x02014b50, Endian.little);
      h.setUint16(4, 20, Endian.little); // made by
      common(h, 6);
      h.setUint32(42, offset, Endian.little);
    }));
    directory.add(nameBytes);
  });

  final start = out.length;
  final records = directory.takeBytes();
  out.add(records);
  out.add(header(22, (h) {
    h.setUint32(0, 0x06054b50, Endian.little);
    h.setUint16(8, entries.length, Endian.little);
    h.setUint16(10, entries.length, Endian.little);
    h.setUint32(12, records.length, Endian.little);
    h.setUint32(16, start, Endian.little);
  }));
  return out.takeBytes();
}

final List<int> _crcTable = List.generate(256, (i) {
  var c = i;
  for (var bit = 0; bit < 8; bit++) {
    c = c & 1 != 0 ? 0xedb88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crcStep(int crc, int byte) => _crcTable[(crc ^ byte) & 0xff] ^ (crc >> 8);

int crc32(List<int> bytes) {
  var crc = 0xffffffff;
  for (final b in bytes) {
    crc = _crcStep(crc, b);
  }
  return crc ^ 0xffffffff;
}

/// PKWARE's "ZipCrypto": a 12-byte random header ending in the top CRC byte,
/// then the content, all through the same keystream.
Uint8List _zipCrypto(Uint8List content, List<int> password, int crc) {
  var k0 = 0x12345678, k1 = 0x23456789, k2 = 0x34567890;
  void update(int byte) {
    k0 = _crcStep(k0, byte);
    k1 = ((k1 + (k0 & 0xff)) * 134775813 + 1) & 0xffffffff;
    k2 = _crcStep(k2, k1 >> 24);
  }

  password.forEach(update);
  final random = Random.secure();
  final out = Uint8List(12 + content.length);
  for (var i = 0; i < out.length; i++) {
    final plain = i < 11
        ? random.nextInt(256)
        : i == 11
            ? crc >> 24
            : content[i - 12];
    final t = (k2 | 2) & 0xffff;
    out[i] = plain ^ (((t * (t ^ 1)) >> 8) & 0xff);
    update(plain);
  }
  return out;
}
