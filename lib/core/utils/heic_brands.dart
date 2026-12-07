import 'dart:math' as math;
import 'dart:typed_data';

/// Whether [data] starts like a HEIC / HEIF still: an ISO base media file whose `ftyp` box names a HEVC brand (`heic`,
/// `heix`, `hevc`, `hevx`, `heim`, `heis`) or, as most writers label the file, the generic still-picture brand `mif1` /
/// `msf1` with no AVIF brand. A file that lists `avif` / `avis` is an AVIF, whatever else it lists; an MP4 video
/// (`isom`, `mp42`, ...) is neither. Looks at the first bytes only: true does not mean the picture will decode.
///
/// The same test the engine makes before it picks its HEIC decoder (imaging/heic_decode.cpp, looksLikeHeic), so the two
/// sides agree about which files go to it.
bool looksLikeHeic(Uint8List data) {
  final brands = _ftypBrands(data);
  if (brands == null) return false;
  if (brands.contains('avif') || brands.contains('avis')) return false;
  return brands.any(_heicBrands.contains);
}

/// Whether [fileName] is a HEIC / HEIF picture by its extension.
bool hasHeicExtension(String fileName) {
  final lower = fileName.toLowerCase();
  return lower.endsWith('.heic') || lower.endsWith('.heif');
}

const _heicBrands = {'heic', 'heix', 'hevc', 'hevx', 'heim', 'heis', 'mif1', 'msf1'};

/// The brands of the `ftyp` box at the start of [data]: the major brand, then the compatible ones. Null when [data] does
/// not start with one.
List<String>? _ftypBrands(Uint8List data) {
  if (data.length < 16) return null;
  // size (4 bytes), 'ftyp', major brand, minor version, compatible brands...
  if (data[4] != 0x66 || data[5] != 0x74 || data[6] != 0x79 || data[7] != 0x70) return null;
  final declared = (data[0] << 24) | (data[1] << 16) | (data[2] << 8) | data[3];
  // A size of 0 / 1 (to the end of the file / 64-bit size) or one that is nonsense: look at a bounded stretch.
  final end = (declared >= 16 && declared <= data.length) ? declared : math.min(data.length, 64);
  String brandAt(int o) => String.fromCharCodes(data.sublist(o, o + 4));
  final brands = [brandAt(8)];
  for (var o = 16; o + 4 <= end; o += 4) {
    brands.add(brandAt(o));
  }
  return brands;
}
