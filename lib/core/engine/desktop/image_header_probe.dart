import 'dart:typed_data';

/// What the first bytes of an image file say about its size (see [probeImageHeader]).
sealed class ImageHeader {
  const ImageHeader();
}

/// The picture is [width] x [height] pixels as it is shown: the EXIF orientation of a JPEG and the rotation property
/// of a HEIC / AVIF are already applied (a portrait photo taken with the phone turned is "portrait" here).
final class ImageSizeKnown extends ImageHeader {
  const ImageSizeKnown(this.width, this.height);
  final int width;
  final int height;

  @override
  bool operator ==(Object other) => other is ImageSizeKnown && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(width, height);

  @override
  String toString() => 'ImageSizeKnown($width x $height)';
}

/// The bytes given end before the answer does: [bytes] bytes from the start of the file are needed at least (the
/// caller reads more and asks again). Never returned when the whole file was given.
final class ImageNeedMore extends ImageHeader {
  const ImageNeedMore(this.bytes);
  final int bytes;

  @override
  String toString() => 'ImageNeedMore($bytes)';
}

/// Not a picture this reader knows (or a damaged one).
final class ImageNotRecognised extends ImageHeader {
  const ImageNotRecognised();

  @override
  String toString() => 'ImageNotRecognised()';
}

/// Reads the pixel size of a picture from its first bytes, without decoding it: the desktop counterpart of Android's
/// `probeImageDimensions` (the gallery lays a folder out with the right tile shapes before any thumbnail exists).
///
/// Knows JPEG (SOF marker, EXIF orientation), PNG, GIF, BMP, WebP (lossy, lossless, extended) and HEIC / HEIF / AVIF
/// (`ispe` and `irot` of the primary item). [head] is the start of the file; [atEnd] says it is the whole file, so a
/// truncated header is "not recognised" instead of "need more". Never throws.
ImageHeader probeImageHeader(Uint8List head, {required bool atEnd}) {
  try {
    return _probe(head, atEnd);
  } on RangeError {
    // Something this reader needed lies beyond the bytes it was given.
    return atEnd ? const ImageNotRecognised() : ImageNeedMore(head.length * 2);
  }
}

ImageHeader _probe(Uint8List b, bool atEnd) {
  ImageHeader need(int bytes) => atEnd ? const ImageNotRecognised() : ImageNeedMore(bytes);
  if (b.length < 12) return need(12);

  // JPEG
  if (b[0] == 0xFF && b[1] == 0xD8) return _jpeg(b, atEnd);
  // PNG
  if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
    if (b.length < 24) return need(24);
    return _size(_u32be(b, 16), _u32be(b, 20));
  }
  // GIF
  if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x38) {
    return _size(_u16le(b, 6), _u16le(b, 8));
  }
  // BMP
  if (b[0] == 0x42 && b[1] == 0x4D) {
    if (b.length < 26) return need(26);
    final dib = _u32le(b, 14);
    if (dib == 12) return _size(_u16le(b, 18), _u16le(b, 20));
    if (dib >= 40) return _size(_i32le(b, 18).abs(), _i32le(b, 22).abs());
    return const ImageNotRecognised();
  }
  // WebP
  if (_tag(b, 0, 'RIFF') && _tag(b, 8, 'WEBP')) return _webp(b, atEnd);
  // HEIC / HEIF / AVIF
  if (_tag(b, 4, 'ftyp')) return _isobmff(b, atEnd);
  return const ImageNotRecognised();
}

ImageHeader _size(int w, int h) => w > 0 && h > 0 ? ImageSizeKnown(w, h) : const ImageNotRecognised();

// ── JPEG ────────────────────────────────────────────────────────────────────

ImageHeader _jpeg(Uint8List b, bool atEnd) {
  ImageHeader need(int bytes) => atEnd ? const ImageNotRecognised() : ImageNeedMore(bytes);
  var i = 2;
  int? orientation;
  while (true) {
    if (i + 4 > b.length) return need(i + 4);
    if (b[i] != 0xFF) return const ImageNotRecognised();
    final marker = b[i + 1];
    if (marker == 0xFF) {
      i++; // fill byte
      continue;
    }
    if (marker == 0xD8 || marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      i += 2; // a marker without a length
      continue;
    }
    if (marker == 0xD9 || marker == 0xDA) return const ImageNotRecognised(); // the picture ends before it has a size
    final length = _u16be(b, i + 2);
    if (length < 2) return const ImageNotRecognised();
    final end = i + 2 + length;
    final isFrameHeader = marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC;
    if (isFrameHeader) {
      if (i + 9 > b.length) return need(i + 9);
      final height = _u16be(b, i + 5);
      final width = _u16be(b, i + 7);
      final swap = orientation != null && orientation >= 5 && orientation <= 8;
      return swap ? _size(height, width) : _size(width, height);
    }
    if (marker == 0xE1 && orientation == null) {
      if (i + 10 > b.length) return need(i + 10);
      if (_tag(b, i + 4, 'Exif') && b[i + 8] == 0 && b[i + 9] == 0) {
        // Read the orientation from the whole segment (at most 64 KiB).
        if (end > b.length) return need(end);
        orientation = _exifOrientation(b, i + 4, end);
      }
    }
    i = end;
  }
}

/// The EXIF orientation (1 to 8) of the TIFF structure that starts 6 bytes after [exifStart] (after "Exif\0\0"), or null.
int? _exifOrientation(Uint8List b, int exifStart, int end) {
  final tiff = exifStart + 6;
  if (end - tiff < 8) return null;
  final bool little;
  if (b[tiff] == 0x49 && b[tiff + 1] == 0x49) {
    little = true;
  } else if (b[tiff] == 0x4D && b[tiff + 1] == 0x4D) {
    little = false;
  } else {
    return null;
  }
  int u16(int o) => little ? _u16le(b, o) : _u16be(b, o);
  int u32(int o) => little ? _u32le(b, o) : _u32be(b, o);
  if (u16(tiff + 2) != 42) return null;
  final ifd = tiff + u32(tiff + 4);
  if (ifd < tiff || ifd + 2 > end) return null;
  final entries = u16(ifd);
  for (var k = 0; k < entries; k++) {
    final entry = ifd + 2 + 12 * k;
    if (entry + 12 > end) return null;
    if (u16(entry) == 0x0112) {
      final value = u16(entry + 8);
      return value >= 1 && value <= 8 ? value : null;
    }
  }
  return null;
}

// ── WebP ────────────────────────────────────────────────────────────────────

ImageHeader _webp(Uint8List b, bool atEnd) {
  ImageHeader need(int bytes) => atEnd ? const ImageNotRecognised() : ImageNeedMore(bytes);
  if (b.length < 30) return need(30);
  if (_tag(b, 12, 'VP8X')) {
    // Extended format: the canvas size, stored minus one in 24 bits.
    return _size(1 + (b[24] | b[25] << 8 | b[26] << 16), 1 + (b[27] | b[28] << 8 | b[29] << 16));
  }
  if (_tag(b, 12, 'VP8L')) {
    if (b[20] != 0x2F) return const ImageNotRecognised();
    final bits = b[21] | b[22] << 8 | b[23] << 16 | b[24] << 24;
    return _size(1 + (bits & 0x3FFF), 1 + ((bits >> 14) & 0x3FFF));
  }
  if (_tag(b, 12, 'VP8 ')) {
    if (b[23] != 0x9D || b[24] != 0x01 || b[25] != 0x2A) return const ImageNotRecognised();
    return _size(_u16le(b, 26) & 0x3FFF, _u16le(b, 28) & 0x3FFF);
  }
  return const ImageNotRecognised();
}

// ── HEIC / HEIF / AVIF (ISO base media file format) ─────────────────────────

const _heifBrands = {'heic', 'heix', 'hevc', 'hevx', 'heim', 'heis', 'mif1', 'msf1', 'avif', 'avis'};

class _Box {
  _Box(this.type, this.start, this.dataStart, this.end);
  final String type;
  final int start;
  final int dataStart;
  final int end;
}

/// The box at [offset] inside [limit], or null when it does not fit the format. A size of 0 means "to the end".
_Box? _boxAt(Uint8List b, int offset, int limit) {
  if (offset + 8 > limit) return null;
  var size = _u32be(b, offset);
  final type = String.fromCharCodes(b.sublist(offset + 4, offset + 8));
  var header = 8;
  if (size == 1) {
    if (offset + 16 > limit) return null;
    final high = _u32be(b, offset + 8);
    if (high != 0) return null; // a box over 4 GiB cannot be a header box
    size = _u32be(b, offset + 12);
    header = 16;
  } else if (size == 0) {
    size = limit - offset;
  }
  if (size < header) return null;
  return _Box(type, offset, offset + header, offset + size);
}

ImageHeader _isobmff(Uint8List b, bool atEnd) {
  ImageHeader need(int bytes) => atEnd ? const ImageNotRecognised() : ImageNeedMore(bytes);
  final ftyp = _boxAt(b, 0, b.length);
  if (ftyp == null || ftyp.type != 'ftyp') return const ImageNotRecognised();
  if (ftyp.end > b.length) return need(ftyp.end);
  var heif = false;
  for (var o = ftyp.dataStart; o + 4 <= ftyp.end; o += 4) {
    if (o == ftyp.dataStart + 4) continue; // the minor version, not a brand
    if (_heifBrands.contains(String.fromCharCodes(b.sublist(o, o + 4)))) heif = true;
  }
  if (!heif) return const ImageNotRecognised();

  var offset = ftyp.end;
  while (true) {
    final box = _boxAt(b, offset, b.length);
    if (box == null) {
      // The next header is not all there (or the box is malformed).
      return offset + 16 > b.length ? need(offset + 16) : const ImageNotRecognised();
    }
    if (box.type == 'meta') {
      if (box.end > b.length) return need(box.end);
      return _meta(b, box);
    }
    if (box.type == 'mdat') return const ImageNotRecognised(); // the data came before the description
    offset = box.end;
  }
}

ImageHeader _meta(Uint8List b, _Box meta) {
  int? primary;
  final properties = <_Box>[];
  final associations = <int, List<int>>{}; // item id -> property indices (1-based)

  var offset = meta.dataStart + 4; // version and flags
  while (true) {
    final box = _boxAt(b, offset, meta.end);
    if (box == null) break;
    if (box.type == 'pitm') {
      final version = b[box.dataStart];
      primary = version == 0 ? _u16be(b, box.dataStart + 4) : _u32be(b, box.dataStart + 4);
    } else if (box.type == 'iprp') {
      var inner = box.dataStart;
      while (true) {
        final child = _boxAt(b, inner, box.end);
        if (child == null) break;
        if (child.type == 'ipco') {
          var p = child.dataStart;
          while (true) {
            final prop = _boxAt(b, p, child.end);
            if (prop == null) break;
            properties.add(prop);
            p = prop.end;
          }
        } else if (child.type == 'ipma') {
          _readAssociations(b, child, associations);
        }
        inner = child.end;
      }
    }
    offset = box.end;
  }

  primary ??= associations.isEmpty ? null : associations.keys.first;
  final mine = primary == null ? null : associations[primary];
  if (mine == null) return const ImageNotRecognised();
  int? width;
  int? height;
  var quarterTurns = 0;
  for (final index in mine) {
    if (index < 1 || index > properties.length) continue;
    final prop = properties[index - 1];
    if (prop.type == 'ispe' && width == null) {
      width = _u32be(b, prop.dataStart + 4);
      height = _u32be(b, prop.dataStart + 8);
    } else if (prop.type == 'irot') {
      quarterTurns = b[prop.dataStart] & 3;
    }
  }
  if (width == null || height == null) return const ImageNotRecognised();
  return quarterTurns.isOdd ? _size(height, width) : _size(width, height);
}

void _readAssociations(Uint8List b, _Box ipma, Map<int, List<int>> into) {
  final version = b[ipma.dataStart];
  final wideIndex = (b[ipma.dataStart + 3] & 1) != 0;
  final count = _u32be(b, ipma.dataStart + 4);
  var o = ipma.dataStart + 8;
  for (var n = 0; n < count && o < ipma.end; n++) {
    final item = version < 1 ? _u16be(b, o) : _u32be(b, o);
    o += version < 1 ? 2 : 4;
    final associationCount = b[o++];
    final indices = <int>[];
    for (var k = 0; k < associationCount; k++) {
      if (wideIndex) {
        indices.add(_u16be(b, o) & 0x7FFF);
        o += 2;
      } else {
        indices.add(b[o] & 0x7F);
        o += 1;
      }
    }
    into.putIfAbsent(item, () => indices);
  }
}

// ── bytes ───────────────────────────────────────────────────────────────────

bool _tag(Uint8List b, int offset, String tag) {
  for (var k = 0; k < tag.length; k++) {
    if (b[offset + k] != tag.codeUnitAt(k)) return false;
  }
  return true;
}

int _u16be(Uint8List b, int o) => (b[o] << 8) | b[o + 1];
int _u16le(Uint8List b, int o) => b[o] | (b[o + 1] << 8);
int _u32be(Uint8List b, int o) => (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];
int _u32le(Uint8List b, int o) => b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);
int _i32le(Uint8List b, int o) {
  final v = _u32le(b, o);
  return v >= 0x80000000 ? v - 0x100000000 : v;
}
