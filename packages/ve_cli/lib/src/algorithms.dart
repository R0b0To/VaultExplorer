/// Canonical names, parsers, and formatters matching the engine enums in `ve_engine.h` and
/// `lib/core/models/crypto_algorithms.dart` / `lib/core/models/tool_models.dart`.
library;

import 'package:ve_engine/ve_native.dart';

import 'protocol.dart';

const _cipherIds = <String, int>{
  'auto': 255,
  'aes': 0,
  'serpent': 1,
  'twofish': 2,
  'aes-twofish': 3,
  'serpent-aes': 4,
  'twofish-serpent': 5,
  'aes-twofish-serpent': 6,
  'serpent-twofish-aes': 7,
  'camellia': 8,
  'kuznyechik': 9,
  'camellia-kuznyechik': 10,
  'camellia-serpent': 11,
  'kuznyechik-aes': 12,
  'kuznyechik-serpent-camellia': 13,
  'kuznyechik-twofish': 14,
};

const _cipherLabels = <int, String>{
  255: 'auto',
  0: 'AES',
  1: 'Serpent',
  2: 'Twofish',
  3: 'AES-Twofish',
  4: 'Serpent-AES',
  5: 'Twofish-Serpent',
  6: 'AES-Twofish-Serpent',
  7: 'Serpent-Twofish-AES',
  8: 'Camellia',
  9: 'Kuznyechik',
  10: 'Camellia-Kuznyechik',
  11: 'Camellia-Serpent',
  12: 'Kuznyechik-AES',
  13: 'Kuznyechik-Serpent-Camellia',
  14: 'Kuznyechik-Twofish',
};

const _hashIds = <String, int>{
  'auto': 255,
  'sha512': 0,
  'sha-512': 0,
  'sha256': 1,
  'sha-256': 1,
  'whirlpool': 2,
  'streebog': 3,
  'blake2s': 4,
  'blake2s-256': 4,
  'blake2s256': 4,
  'argon2id': 5,
  'argon2': 5,
};

const _hashLabels = <int, String>{
  255: 'auto',
  0: 'SHA-512',
  1: 'SHA-256',
  2: 'Whirlpool',
  3: 'Streebog',
  4: 'BLAKE2s-256',
  5: 'Argon2id',
};

const _standaloneCiphers = <String, int>{
  'xchacha20-poly1305': 0,
  'xchacha20': 0,
  'aes-256-gcm': 1,
  'aes-gcm': 1,
  'aescrypt': 2,
  'aes-crypt': 2,
  'age': 100,
  'age-armored': 101,
  'age-qr': 102,
  'aes': 3,
  'aes-256': 3,
  'serpent': 4,
  'twofish': 5,
  'camellia': 6,
  'kuznyechik': 7,
  'aes-twofish': 8,
  'serpent-aes': 9,
  'twofish-serpent': 10,
  'aes-twofish-serpent': 11,
  'serpent-twofish-aes': 12,
  'camellia-kuznyechik': 13,
  'camellia-serpent': 14,
  'kuznyechik-aes': 15,
  'kuznyechik-serpent-camellia': 16,
  'kuznyechik-twofish': 17,
};

const _archiveFormats = <String, int>{
  'zip': 0,
  '7z': 1,
  'tar': 2,
  'tar.gz': 3,
  'tgz': 3,
  'tar.bz2': 4,
  'tbz2': 4,
  'tbz': 4,
  'tar.xz': 5,
  'txz': 5,
  'tar.zst': 6,
  'tzst': 6,
  'tar.lzma': 7,
  'iso': 8,
  'cpio': 9,
};

const _containerFormats = <String, int>{
  'veracrypt': 0,
  'vc': 0,
  'luks1': 1,
  'luks2': 2,
  'luks': 2,
};

const _folderFormats = <String, int>{
  'gocryptfs': veFvGocryptfs,
  'cryptomator': veFvCryptomator,
  'cryfs': veFvCryfs,
};

const _gocryptfsCiphers = <String, int>{
  'aes-256-gcm': 0,
  'aes-gcm': 0,
  'gcm': 0,
  'xchacha20-poly1305': 1,
  'xchacha20': 1,
  'aes-siv': 2,
  'siv': 2,
};

const _fsNames = {'fat', 'exfat', 'ntfs', 'ext2', 'ext3', 'ext4'};

const _fsKindLabels = <int, String>{
  0: 'unknown',
  1: 'FAT12',
  2: 'FAT16',
  3: 'FAT32',
  4: 'exFAT',
  5: 'NTFS',
  6: 'ext2',
  7: 'ext3',
  8: 'ext4',
};

String cipherName(int id) => _cipherLabels[id] ?? 'unknown($id)';
String hashName(int id) => _hashLabels[id] ?? 'unknown($id)';
String fsKindName(int id) => _fsKindLabels[id] ?? 'unknown($id)';

int parseCipherId(String? raw, {bool allowAuto = true}) {
  if (raw == null || raw.isEmpty) return 255;
  final key = raw.trim().toLowerCase().replaceAll('_', '-');
  final numeric = int.tryParse(key);
  if (numeric != null && (_cipherLabels.containsKey(numeric)) && (allowAuto || numeric != 255)) {
    return numeric;
  }
  final id = _cipherIds[key];
  if (id == null || (!allowAuto && id == 255)) {
    throw ApiError(
      ResultCode.invalidArgs,
      'Unknown cipher "$raw". Choose one of: ${_cipherIds.keys.where((k) => allowAuto || k != 'auto').join(', ')}',
    );
  }
  return id;
}

int parseHashId(String? raw, {bool allowAuto = true}) {
  if (raw == null || raw.isEmpty) return 255;
  final key = raw.trim().toLowerCase().replaceAll('_', '-');
  final numeric = int.tryParse(key);
  if (numeric != null && (_hashLabels.containsKey(numeric)) && (allowAuto || numeric != 255)) {
    return numeric;
  }
  final id = _hashIds[key];
  if (id == null || (!allowAuto && id == 255)) {
    throw ApiError(
      ResultCode.invalidArgs,
      'Unknown hash "$raw". Choose one of: sha512, sha256, whirlpool, streebog, blake2s-256, argon2id${allowAuto ? ', auto' : ''}',
    );
  }
  return id;
}

int parseStandaloneCipher(String? raw) {
  if (raw == null || raw.isEmpty) return 0;
  final key = raw.trim().toLowerCase().replaceAll('_', '-');
  final id = _standaloneCiphers[key];
  if (id == null) {
    throw ApiError(
      ResultCode.invalidArgs,
      'Unknown file cipher "$raw". Choose e.g.: xchacha20-poly1305, aes-256-gcm, aescrypt, age, age-armored, aes-256, serpent, twofish, camellia, kuznyechik',
    );
  }
  return id;
}

int parseArchiveFormat(String raw) {
  final key = raw.trim().toLowerCase();
  final id = _archiveFormats[key];
  if (id == null) {
    throw ApiError(
      ResultCode.invalidArgs,
      'Unknown archive format "$raw". Choose: zip, 7z, tar, tar.gz, tar.bz2, tar.xz, tar.zst, tar.lzma, iso, cpio',
    );
  }
  return id;
}

int? inferArchiveFormatFromPath(String path) {
  final lower = path.toLowerCase();
  for (final entry in const [
    ('.tar.gz', 3),
    ('.tgz', 3),
    ('.tar.bz2', 4),
    ('.tbz2', 4),
    ('.tbz', 4),
    ('.tar.xz', 5),
    ('.txz', 5),
    ('.tar.zst', 6),
    ('.tzst', 6),
    ('.tar.lzma', 7),
    ('.tar', 2),
    ('.zip', 0),
    ('.7z', 1),
    ('.iso', 8),
    ('.cpio', 9),
  ]) {
    if (lower.endsWith(entry.$1)) return entry.$2;
  }
  return null;
}

int parseContainerFormat(String raw) {
  final key = raw.trim().toLowerCase();
  final id = _containerFormats[key];
  if (id == null) {
    throw ApiError(ResultCode.invalidArgs, 'Unknown container format "$raw" (choose veracrypt, luks1 or luks2)');
  }
  return id;
}

int? tryParseFolderFormat(String raw) => _folderFormats[raw.trim().toLowerCase()];

int parseGocryptfsCipher(String? raw) {
  if (raw == null || raw.isEmpty) return 0;
  final key = raw.trim().toLowerCase().replaceAll('_', '-');
  final id = _gocryptfsCiphers[key];
  if (id == null) {
    throw ApiError(ResultCode.invalidArgs, 'Unknown gocryptfs cipher "$raw" (choose aes-256-gcm, xchacha20-poly1305 or aes-siv)');
  }
  return id;
}

String parseFileSystem(String? raw, {String fallback = 'fat'}) {
  final value = (raw == null || raw.isEmpty ? fallback : raw).trim().toLowerCase();
  if (!_fsNames.contains(value)) {
    throw ApiError(ResultCode.invalidArgs, 'Unknown filesystem "$value" (choose fat, exfat, ntfs, ext2, ext3 or ext4)');
  }
  return value;
}

/// Parses byte sizes such as `512M`, `1GiB`, `64K`, `10MB`, or plain byte counts.
int parseSizeBytes(String raw, {String option = 'size'}) {
  final text = raw.trim();
  final match = RegExp(r'^(\d+)([kKmMgGtT]i?[bB]?)?$').firstMatch(text);
  if (match == null) {
    throw ApiError(ResultCode.invalidArgs, 'Invalid $option "$raw" (examples: 64M, 1G, 100MiB, 10485760)');
  }
  final count = int.tryParse(match[1]!);
  if (count == null || count < 0) {
    throw ApiError(ResultCode.invalidArgs, 'Invalid $option "$raw"');
  }
  final suffix = (match[2] ?? '').toLowerCase();
  final mult = switch (suffix) {
    '' || 'b' => 1,
    'k' || 'ki' || 'kib' => 1024,
    'kb' => 1000,
    'm' || 'mi' || 'mib' => 1024 * 1024,
    'mb' => 1000 * 1000,
    'g' || 'gi' || 'gib' => 1024 * 1024 * 1024,
    'gb' => 1000 * 1000 * 1000,
    't' || 'ti' || 'tib' => 1024 * 1024 * 1024 * 1024,
    'tb' => 1000 * 1000 * 1000 * 1000,
    _ => -1,
  };
  if (mult < 0) throw ApiError(ResultCode.invalidArgs, 'Invalid $option unit "$raw"');
  return count * mult;
}

/// Parses a Unix epoch timestamp or ISO-8601 date/time string into seconds since the Unix epoch.
int parseEpochSeconds(String raw) {
  final text = raw.trim();
  final asInt = int.tryParse(text);
  if (asInt != null && asInt >= 0) return asInt;
  final parsed = DateTime.tryParse(text);
  if (parsed == null) {
    throw ApiError(ResultCode.invalidArgs, 'Invalid time "$raw" (use Unix seconds or ISO-8601, e.g. 2026-01-15T10:30:00Z)');
  }
  return parsed.toUtc().millisecondsSinceEpoch ~/ 1000;
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KiB', 'MiB', 'GiB', 'TiB', 'PiB'];
  var value = bytes.toDouble();
  var idx = -1;
  while (value >= 1024 && idx + 1 < units.length) {
    value /= 1024;
    idx++;
  }
  return '${value >= 100 ? value.toStringAsFixed(0) : value.toStringAsFixed(1)} ${units[idx]}';
}
