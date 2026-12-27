import 'dart:typed_data';

/// Reads an image's pixel width/height directly from its own header bytes
/// -- no codec, no decode, just parsing the handful of bytes each format
/// stores its dimensions in (JPEG's SOF marker, PNG's IHDR chunk, GIF's
/// logical screen descriptor, BMP's DIB header, WebP's VP8/VP8L/VP8X chunk).
///
/// [bytes] only needs to cover the file's leading header -- for JPEG that
/// can be a little further in behind a large embedded EXIF thumbnail or
/// ICC profile, but never anywhere near the whole file. Returns null if
/// [bytes] isn't a recognized format or doesn't contain enough of the
/// header to find the dimensions.
///
/// Extracted from `ImagePageItem`'s own (formerly private,
/// widget-state-scoped) copy so `MediaPrefetchController` can run the same
/// parsing directly against a small chunk read from the original file --
/// letting the continuous-scroll playlist learn real aspect ratios on a
/// genuinely cold open (nothing decoded or cached yet anywhere), rather
/// than only once each item has actually had a thumbnail generated for it.
(int width, int height)? extractImageDimensionsFromBytes(Uint8List bytes) {
  if (bytes.length < 4) return null;
  // Each parser answers null for a file that is not its format (or whose header
  // is incomplete). BMP is tried before HEIF because bytes 4-7 of a BMP (the top
  // half of its file size and a reserved field) could in principle spell "ftyp".
  return _jpegDimensions(bytes) ??
      _pngDimensions(bytes) ??
      _gifDimensions(bytes) ??
      _webpDimensions(bytes) ??
      _bmpDimensions(bytes) ??
      (bytes.length >= 12 && _hasTag(bytes, 4, 'ftyp')
          ? _heifPrimaryDimensions(bytes)
          : null);
}

(int, int)? _nonEmpty(int width, int height) =>
    width > 0 && height > 0 ? (width, height) : null;

/// Whether the bytes at [offset] spell [tag].
bool _hasTag(Uint8List bytes, int offset, String tag) {
  if (offset + tag.length > bytes.length) return false;
  for (var i = 0; i < tag.length; i++) {
    if (bytes[offset + i] != tag.codeUnitAt(i)) return false;
  }
  return true;
}

/// The size from the start-of-frame marker, turned as the EXIF orientation says.
(int, int)? _jpegDimensions(Uint8List bytes) {
  if (bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  var orientation = 1;
  (int, int)? dims;
  var i = 2;
  while (i < bytes.length - 1) {
    if (bytes[i] != 0xFF) {
      i++;
      continue;
    }
    while (i < bytes.length && bytes[i] == 0xFF) {
      i++;
    }
    if (i >= bytes.length) break;
    final marker = bytes[i++];

    // Standalone markers (TEM, RSTn, SOI, EOI) carry no payload.
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD9)) continue;
    // SOS: compressed image data follows, so the metadata is over.
    if (marker == 0xDA || i + 1 >= bytes.length) break;
    final length = (bytes[i] << 8) | bytes[i + 1];
    if (length < 2) break;

    // SOF0-SOF15, without DHT (C4), JPG (C8) and DAC (CC).
    final isStartOfFrame = marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isStartOfFrame) {
      if (i + 6 < bytes.length) {
        final height = (bytes[i + 3] << 8) | bytes[i + 4];
        final width = (bytes[i + 5] << 8) | bytes[i + 6];
        dims = _nonEmpty(width, height) ?? dims;
      }
    } else if (marker == 0xE1 && _hasTag(bytes, i + 2, 'Exif\x00\x00')) {
      orientation = _exifOrientation(bytes, i + 8) ?? orientation;
    }

    if (dims != null && orientation != 1) break;
    i += length;
  }

  if (dims == null) return null;
  // Orientations 5-8 are the quarter turns.
  return orientation >= 5 && orientation <= 8 ? (dims.$2, dims.$1) : dims;
}

/// IFD0's orientation tag in the TIFF block at [tiff], or null without one.
int? _exifOrientation(Uint8List bytes, int tiff) {
  if (tiff + 8 > bytes.length) return null;
  final Endian endian;
  if (_hasTag(bytes, tiff, 'II')) {
    endian = Endian.little;
  } else if (_hasTag(bytes, tiff, 'MM')) {
    endian = Endian.big;
  } else {
    return null;
  }
  final data = ByteData.sublistView(bytes);
  final ifd = tiff + data.getUint32(tiff + 4, endian);
  if (ifd + 2 > bytes.length) return null;
  final entryCount = data.getUint16(ifd, endian);
  for (var e = 0; e < entryCount; e++) {
    final entry = ifd + 2 + e * 12;
    if (entry + 10 > bytes.length) break;
    if (data.getUint16(entry, endian) == 0x0112) {
      return data.getUint16(entry + 8, endian);
    }
  }
  return null;
}

(int, int)? _pngDimensions(Uint8List bytes) {
  if (bytes.length < 24 || !_hasTag(bytes, 0, '\x89PNG')) return null;
  return _nonEmpty(_readUint32(bytes, 16), _readUint32(bytes, 20));
}

(int, int)? _gifDimensions(Uint8List bytes) {
  if (bytes.length < 10 || !_hasTag(bytes, 0, 'GIF')) return null;
  return _nonEmpty(bytes[6] | (bytes[7] << 8), bytes[8] | (bytes[9] << 8));
}

(int, int)? _webpDimensions(Uint8List bytes) {
  if (bytes.length < 30 || !_isRiffWebp(bytes)) return null;
  if (_hasTag(bytes, 12, 'VP8 ')) {
    // Lossy: two 14-bit fields.
    return _nonEmpty(
      ((bytes[27] & 0x3F) << 8) | bytes[26],
      ((bytes[29] & 0x3F) << 8) | bytes[28],
    );
  }
  if (_hasTag(bytes, 12, 'VP8L') && bytes[16] == 0x2F) {
    // Lossless: two packed 14-bit "size minus one" fields.
    return (
      1 + (((bytes[18] & 0x3F) << 8) | bytes[17]),
      1 + (((bytes[20] & 0x0F) << 10) | (bytes[19] << 2) | ((bytes[18] & 0xC0) >> 6)),
    );
  }
  if (_hasTag(bytes, 12, 'VP8X')) {
    // Extended: two 24-bit "size minus one" fields.
    return (
      1 + (bytes[24] | (bytes[25] << 8) | (bytes[26] << 16)),
      1 + (bytes[27] | (bytes[28] << 8) | (bytes[29] << 16)),
    );
  }
  return null;
}

bool _isRiffWebp(Uint8List bytes) =>
    _hasTag(bytes, 0, 'RIFF') && _hasTag(bytes, 8, 'WEBP');

/// "BM", a 14-byte file header, then the DIB header whose first field is its own
/// size. The old 12-byte BITMAPCOREHEADER stores unsigned 16-bit width/height;
/// every later header (40 bytes and up) stores signed 32-bit ones, a negative
/// height meaning the rows run top-down.
///
/// This matters for more than layout: a run-length-encoded BMP is a few KB on
/// disk yet can declare billions of pixels, so the inline pixel budget
/// (FullResImageCache) and the raw thumbnail fallback need the real count.
(int, int)? _bmpDimensions(Uint8List bytes) {
  if (bytes.length < 22 || !_hasTag(bytes, 0, 'BM')) return null;
  final dibSize = _readUint32Le(bytes, 14);
  if (dibSize == 12) {
    return _nonEmpty(bytes[18] | (bytes[19] << 8), bytes[20] | (bytes[21] << 8));
  }
  if (dibSize < 40 || bytes.length < 26) return null;
  return _nonEmpty(
    _readInt32Le(bytes, 18).abs(),
    _readInt32Le(bytes, 22).abs(),
  );
}

/// Whether [bytes] start an *animated* WebP: a RIFF/WEBP container whose
/// first chunk is `VP8X` with the animation flag set.
///
/// A still WebP is either a bare `VP8 ` / `VP8L` chunk or a `VP8X` without
/// that flag, so a WebP is only animated when its header says so; the file
/// extension alone cannot tell the two apart. The VP8X chunk always comes
/// first in an extended WebP, so the 21 leading bytes are enough.
bool isAnimatedWebp(Uint8List bytes) {
  // VP8X, then its size (4 bytes), then the flags byte: ICC 0x20, alpha
  // 0x10, EXIF 0x08, XMP 0x04, animation 0x02.
  return bytes.length >= 21 &&
      _isRiffWebp(bytes) &&
      _hasTag(bytes, 12, 'VP8X') &&
      (bytes[20] & 0x02) != 0;
}

typedef _BmffBox = ({String type, int payload, int end});

_BmffBox? _readBmffBox(Uint8List bytes, int offset, int parentEnd) {
  if (offset < 0 || parentEnd - offset < 8 || parentEnd > bytes.length) {
    return null;
  }
  final size32 = _readUint32(bytes, offset);
  final type = String.fromCharCodes(bytes, offset + 4, offset + 8);
  var headerSize = 8;
  var boxSize = size32;
  if (size32 == 1) {
    if (parentEnd - offset < 16) return null;
    boxSize = 0;
    for (var i = 0; i < 8; i++) {
      boxSize = (boxSize << 8) | bytes[offset + 8 + i];
    }
    headerSize = 16;
  } else if (size32 == 0) {
    boxSize = parentEnd - offset;
  }
  if (boxSize < headerSize || boxSize > parentEnd - offset) return null;
  return (type: type, payload: offset + headerSize, end: offset + boxSize);
}

int _readUint32(Uint8List bytes, int offset) =>
    (bytes[offset] << 24) |
    (bytes[offset + 1] << 16) |
    (bytes[offset + 2] << 8) |
    bytes[offset + 3];

int _readUint32Le(Uint8List bytes, int offset) =>
    bytes[offset] |
    (bytes[offset + 1] << 8) |
    (bytes[offset + 2] << 16) |
    (bytes[offset + 3] << 24);

/// Little-endian signed 32-bit (BMP width/height are signed).
int _readInt32Le(Uint8List bytes, int offset) {
  final v = _readUint32Le(bytes, offset);
  return v >= 0x80000000 ? v - 0x100000000 : v;
}

/// The boxes laid end to end in [start]..[end], stopping at the first bad one.
List<_BmffBox> _readBmffBoxes(Uint8List bytes, int start, int end) {
  final boxes = <_BmffBox>[];
  var offset = start;
  while (offset + 8 <= end && boxes.length < 4096) {
    final box = _readBmffBox(bytes, offset, end);
    if (box == null || box.end <= offset) break;
    boxes.add(box);
    offset = box.end;
  }
  return boxes;
}

_BmffBox? _boxOfType(List<_BmffBox> boxes, String type) =>
    boxes.where((box) => box.type == type).firstOrNull;

/// Dimensions belong to the primary image item, and HEIF may rotate that item
/// with an associated `irot` property. A free scan for the first `ispe` can pick
/// an auxiliary image's dimensions and ignores the primary image's rotation,
/// which makes the viewer refit portrait images after their full-resolution
/// bytes load.
(int, int)? _heifPrimaryDimensions(Uint8List bytes) {
  final meta = _boxOfType(_readBmffBoxes(bytes, 0, bytes.length), 'meta');
  if (meta == null || meta.end - meta.payload < 4) return null;

  final children = _readBmffBoxes(bytes, meta.payload + 4, meta.end);
  final primaryItemBox = _boxOfType(children, 'pitm');
  final propertiesBox = _boxOfType(children, 'iprp');
  if (primaryItemBox == null || propertiesBox == null) return null;
  final primaryItemId = _primaryItemId(bytes, primaryItemBox);
  if (primaryItemId == null) return null;

  final propertyChildren = _readBmffBoxes(
    bytes,
    propertiesBox.payload,
    propertiesBox.end,
  );
  final propertyContainer = _boxOfType(propertyChildren, 'ipco');
  final associationsBox = _boxOfType(propertyChildren, 'ipma');
  if (propertyContainer == null || associationsBox == null) return null;

  final properties = _readBmffBoxes(
    bytes,
    propertyContainer.payload,
    propertyContainer.end,
  );
  final indexes = _propertyIndexesOf(bytes, associationsBox, primaryItemId);
  if (indexes == null) return null;

  int? width;
  int? height;
  var rotation = 0;
  for (final index in indexes) {
    if (index <= 0 || index > properties.length) continue;
    final property = properties[index - 1];
    if (property.type == 'ispe' && property.end - property.payload >= 12) {
      width = _readUint32(bytes, property.payload + 4);
      height = _readUint32(bytes, property.payload + 8);
    } else if (property.type == 'irot' &&
        property.end - property.payload >= 1) {
      rotation = bytes[property.payload] & 0x03;
    }
  }
  if (width == null || height == null || width <= 0 || height <= 0) {
    return null;
  }
  if (rotation == 1 || rotation == 3) return (height, width);
  return (width, height);
}

/// The item id in a `pitm` box: 16-bit in version 0, 32-bit in version 1.
int? _primaryItemId(Uint8List bytes, _BmffBox pitm) {
  final size = pitm.end - pitm.payload;
  if (size < 6) return null;
  final version = bytes[pitm.payload];
  if (version == 0) {
    return (bytes[pitm.payload + 4] << 8) | bytes[pitm.payload + 5];
  }
  if (version == 1 && size >= 8) return _readUint32(bytes, pitm.payload + 4);
  return null;
}

/// The 1-based property indexes that the `ipma` box [ipma] gives [itemId].
List<int>? _propertyIndexesOf(Uint8List bytes, _BmffBox ipma, int itemId) {
  final start = ipma.payload;
  if (ipma.end - start < 8) return null;
  final version = bytes[start];
  final flags =
      (bytes[start + 1] << 16) | (bytes[start + 2] << 8) | bytes[start + 3];
  final entryCount = _readUint32(bytes, start + 4);
  if (entryCount > 10000 || (version != 0 && version != 1)) return null;

  final wide = (flags & 1) != 0;
  final itemIdSize = version == 0 ? 2 : 4;
  final indexSize = wide ? 2 : 1;
  var cursor = start + 8;
  for (var entry = 0; entry < entryCount; entry++) {
    if (cursor + itemIdSize + 1 > ipma.end) return null;
    final id = itemIdSize == 2
        ? (bytes[cursor] << 8) | bytes[cursor + 1]
        : _readUint32(bytes, cursor);
    cursor += itemIdSize;
    final count = bytes[cursor++];
    if (cursor + count * indexSize > ipma.end) return null;
    if (id == itemId) {
      return [
        for (var i = 0; i < count; i++)
          wide
              ? ((bytes[cursor + i * 2] << 8) | bytes[cursor + i * 2 + 1]) & 0x7FFF
              : bytes[cursor + i] & 0x7F,
      ];
    }
    cursor += count * indexSize;
  }
  return null;
}
