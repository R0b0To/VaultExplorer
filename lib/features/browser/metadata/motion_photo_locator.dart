import 'dart:convert';
import 'dart:typed_data';

import 'image_metadata_reader.dart';
import 'metadata_source.dart';

/// Byte range `[start, end)` of the embedded video inside a motion photo.
class MotionPhotoRange {
  const MotionPhotoRange(this.start, this.end)
    : assert(start >= 0 && end > start);

  /// Inclusive offset of the first byte of the embedded MP4.
  final int start;

  /// Exclusive offset past the last byte of the embedded MP4.
  final int end;

  int get length => end - start;

  @override
  bool operator ==(Object other) =>
      other is MotionPhotoRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'MotionPhotoRange($start..$end, $length bytes)';
}

/// Locates the embedded MP4 video inside Google/Android and Samsung motion
/// photos without copying or decoding the whole file.
///
/// Supported layouts:
///  * Samsung Embedded Format (`SEFH`/`SEFT`) trailers:
///    - versionless/inline `MotionPhoto_Data` (JPEG and older HEIC),
///    - `mpv2` / `mpv3` pointer `MotionPhoto_Data` (newer HEIC/HEIF, including
///      files whose XMP `Item:Length` is bogus).
///  * Google Motion Photo v1 XMP `Container:Directory` (`Item:Semantic` /
///    `Item:Length`).
///  * Legacy Google `GCamera:MicroVideoOffset` / `GCamera:MotionPhotoOffset`.
///
/// Every candidate range is verified to begin with a non-still-image ISO BMFF
/// `ftyp` box before it is returned.
class MotionPhotoLocator {
  const MotionPhotoLocator._();

  static const int _maxSefHeaderBytes = 1 << 20;
  static const int _maxSefEntries = 4096;
  static const int _sefMotionPhotoType = 0x0a30;
  static const String _sefMotionPhotoKey = 'MotionPhoto_Data';

  /// Still-image ISO BMFF major brands that must never be mistaken for the
  /// embedded MP4 video.
  static const Set<String> _imageBrands = {
    'heic',
    'heix',
    'hevc',
    'hevx',
    'heim',
    'heis',
    'hevm',
    'hevs',
    'mif1',
    'msf1',
    'avif',
    'avis',
  };

  static final RegExp _reContainerItem = RegExp(
    r'<(?:Container:Item|rdf:li)\b([^>]*?)(?:/>|>(.*?)</(?:Container:Item|rdf:li)>)',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _reAttr = RegExp(
    r'''([\w.\-]+:[\w.\-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  );
  static final RegExp _reElementValue = RegExp(
    r'<([\w.\-]+:[\w.\-]+)\b[^>]*>([^<]*)</\1>',
  );
  static final RegExp _reDirectoryBlock = RegExp(
    r'<Container:Directory\b[^>]*>(.*?)</Container:Directory>',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _reDescriptionAttr = RegExp(
    r'<rdf:Description\b([^>]*?)/?>',
    dotAll: true,
  );

  /// Returns the embedded MP4 byte range of [source], or `null` when the file
  /// is not a recognized motion photo (or its embedded video cannot be
  /// validated).
  ///
  /// When the caller has already read metadata with [ImageMetadataReader.read],
  /// passing the collected [xmpPackets] avoids re-scanning the file header.
  static Future<MotionPhotoRange?> locate(
    MetadataSource source, {
    List<String>? xmpPackets,
  }) async {
    final fileLength = source.length;
    if (fileLength < 24) return null;

    try {
      // Samsung's SEFH/SEFT trailer is checked first: it is a tiny tail read,
      // detects versionless Samsung HEIC files that have no XMP at all, and
      // takes precedence over bogus XMP lengths seen on some Galaxy HEIF files.
      final samsung = await _locateSamsungSef(source, fileLength);
      if (samsung != null) return samsung;

      final packets = xmpPackets ?? await ImageMetadataReader.readXmpPackets(source);
      for (final xmp in packets) {
        final range = await _locateFromXmp(source, fileLength, xmp);
        if (range != null) return range;
      }
    } catch (_) {
      // Best-effort probe: unreadable or malformed files are treated as
      // non-motion photos.
      return null;
    }
    return null;
  }

  // ── Samsung SEFH/SEFT trailer ─────────────────────────────────────────────

  static Future<MotionPhotoRange?> _locateSamsungSef(
    MetadataSource source,
    int fileLength,
  ) async {
    final tail = await source.read(fileLength - 8, 8);
    if (tail.length < 8) return null;
    if (!_asciiEquals(tail, 4, 'SEFT')) return null;

    final sefhLength = _le32(tail, 0);
    final sefhStart = fileLength - 8 - sefhLength;
    if (sefhLength < 12 || sefhLength > _maxSefHeaderBytes || sefhStart < 0) {
      return null;
    }

    final sefh = await source.read(sefhStart, sefhLength);
    if (sefh.length < 12 || !_asciiEquals(sefh, 0, 'SEFH')) return null;

    final count = _le32(sefh, 8);
    if (count > _maxSefEntries || 12 + count * 12 > sefh.length) return null;

    for (var i = 0; i < count; i++) {
      final pos = 12 + i * 12;
      final type = _le16(sefh, pos + 2);
      if (type != _sefMotionPhotoType) continue;

      final offsetFromHeader = _le32(sefh, pos + 4);
      final entryLength = _le32(sefh, pos + 8);
      final entryStart = sefhStart - offsetFromHeader;
      final entryEnd = entryStart + entryLength;
      if (entryStart < 0 || entryLength < 8 || entryEnd > sefhStart) continue;

      // Read just the entry header, key, and up to 16 bytes of value.
      final probeLen = entryLength < 64 ? entryLength : 64;
      final head = await source.read(entryStart, probeLen);
      if (head.length < 8) continue;

      final keyLength = _le32(head, 4);
      if (keyLength != _sefMotionPhotoKey.length ||
          head.length < 8 + keyLength) {
        continue;
      }
      if (!_asciiEquals(head, 8, _sefMotionPhotoKey)) continue;

      final valueStart = entryStart + 8 + keyLength;
      final valueEnd = entryEnd;
      final valueLength = valueEnd - valueStart;
      if (valueLength <= 0) continue;

      // Samsung mpv2 / mpv3 HEIC & HEIF store a 12-byte pointer:
      // "mpv2" + uint32BE videoOffset + uint32BE videoLength.
      if (valueLength >= 12 && head.length >= 8 + keyLength + 12) {
        final v = 8 + keyLength;
        if (head[v] == 0x6D /* m */ &&
            head[v + 1] == 0x70 /* p */ &&
            head[v + 2] == 0x76 /* v */ &&
            head[v + 3] >= 0x32 /* 2 */ &&
            head[v + 3] <= 0x39 /* 9 */) {
          final videoStart = _be32(head, v + 4);
          final videoLength = _be32(head, v + 8);
          final videoEnd = videoStart + videoLength;
          if (videoStart > 0 &&
              videoLength >= 16 &&
              videoEnd <= sefhStart &&
              await _looksLikeVideoMp4(source, videoStart, videoEnd)) {
            return MotionPhotoRange(videoStart, videoEnd);
          }
          continue;
        }
      }

      // Older / JPEG Samsung motion photos embed the MP4 bytes directly.
      if (valueLength >= 16 &&
          await _looksLikeVideoMp4(source, valueStart, valueEnd)) {
        return MotionPhotoRange(valueStart, valueEnd);
      }
    }
    return null;
  }

  // ── Google Motion Photo XMP ───────────────────────────────────────────────

  static Future<MotionPhotoRange?> _locateFromXmp(
    MetadataSource source,
    int fileLength,
    String xmp,
  ) async {
    final directoryMatch = _reDirectoryBlock.firstMatch(xmp);
    if (directoryMatch != null) {
      final items = _parseDirectoryItems(directoryMatch.group(1)!);
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final semantic = item['semantic']?.toLowerCase();
        final mime = item['mime']?.toLowerCase();
        final isMotionItem =
            semantic == 'motionphoto' ||
            (mime != null && mime.startsWith('video/'));
        if (!isMotionItem) continue;

        final motionLength = int.tryParse(item['length'] ?? '') ?? 0;
        if (motionLength <= 0) continue;

        // Google Motion Photo v1 stores offsets as trailing byte lengths from
        // the end of the file across the MotionPhoto item and any later items.
        var trailing = motionLength;
        for (var j = i + 1; j < items.length; j++) {
          trailing += int.tryParse(items[j]['length'] ?? '') ?? 0;
        }
        final start = fileLength - trailing;
        final end = start + motionLength <= fileLength
            ? start + motionLength
            : fileLength;
        if (start > 0 &&
            start < end &&
            await _looksLikeVideoMp4(source, start, end)) {
          return MotionPhotoRange(start, end);
        }
      }
    }

    // Legacy GCamera:MicroVideoOffset / GCamera:MotionPhotoOffset.
    final attrs = <String, String>{};
    for (final desc in _reDescriptionAttr.allMatches(xmp)) {
      for (final a in _reAttr.allMatches(desc.group(1)!)) {
        final key = a.group(1)!.toLowerCase().split(':').last;
        attrs[key] = (a.group(2) ?? a.group(3) ?? '').trim();
      }
    }
    for (final e in _reElementValue.allMatches(xmp)) {
      final key = e.group(1)!.toLowerCase().split(':').last;
      attrs.putIfAbsent(key, () => e.group(2)!.trim());
    }

    final offset =
        int.tryParse(attrs['motionphotooffset'] ?? '') ??
        int.tryParse(attrs['microvideooffset'] ?? '') ??
        0;
    if (offset > 0 && offset < fileLength) {
      final start = fileLength - offset;
      if (await _looksLikeVideoMp4(source, start, fileLength)) {
        return MotionPhotoRange(start, fileLength);
      }
    }
    return null;
  }

  static List<Map<String, String>> _parseDirectoryItems(String directoryXml) {
    final items = <Map<String, String>>[];
    for (final m in _reContainerItem.allMatches(directoryXml)) {
      final attrText = m.group(1) ?? '';
      final bodyText = m.group(2) ?? '';
      // Skip outer rdf:li wrapper when it contains a Container:Item element;
      // the inner Container:Item carries the actual attributes.
      if (m.group(0)!.toLowerCase().startsWith('<rdf:li') &&
          bodyText.toLowerCase().contains('container:item')) {
        final innerMatches = _reContainerItem.allMatches(bodyText);
        for (final inner in innerMatches) {
          final parsed = _extractItemProps(inner.group(1) ?? '', inner.group(2) ?? '');
          if (parsed.isNotEmpty) items.add(parsed);
        }
        continue;
      }
      final parsed = _extractItemProps(attrText, bodyText);
      if (parsed.isNotEmpty) items.add(parsed);
    }
    return items;
  }

  static Map<String, String> _extractItemProps(String attrs, String body) {
    final map = <String, String>{};
    for (final a in _reAttr.allMatches(attrs)) {
      final key = a.group(1)!.toLowerCase().split(':').last;
      map[key] = (a.group(2) ?? a.group(3) ?? '').trim();
    }
    for (final e in _reElementValue.allMatches(body)) {
      final key = e.group(1)!.toLowerCase().split(':').last;
      map.putIfAbsent(key, () => e.group(2)!.trim());
    }
    return map;
  }

  // ── ISO BMFF video validation ─────────────────────────────────────────────

  static Future<bool> _looksLikeVideoMp4(
    MetadataSource source,
    int start,
    int end,
  ) async {
    if (start < 0 || end - start < 16 || end > source.length) return false;
    final head = await source.read(start, 16);
    if (head.length < 16) return false;
    if (!_asciiEquals(head, 4, 'ftyp')) return false;

    final boxSize = _be32(head, 0);
    if (boxSize < 16 || boxSize > end - start) return false;

    final brand = ascii.decode(head.sublist(8, 12), allowInvalid: true).trim().toLowerCase();
    if (brand.isEmpty || _imageBrands.contains(brand)) return false;
    return true;
  }

  static bool _asciiEquals(Uint8List bytes, int offset, String expected) {
    if (offset < 0 || offset + expected.length > bytes.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (bytes[offset + i] != expected.codeUnitAt(i)) return false;
    }
    return true;
  }

  static int _le16(Uint8List b, int o) => b[o] | (b[o + 1] << 8);

  static int _le32(Uint8List b, int o) =>
      b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);

  static int _be32(Uint8List b, int o) =>
      (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];
}
