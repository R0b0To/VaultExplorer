import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';

/// A sealed record cannot be read or safely replaced because the OS key store is unavailable or the unreadable file
/// could not be quarantined. Callers must not treat this as "nothing stored": a later save could overwrite real data.
class PrivateRecordUnavailable implements Exception {
  const PrivateRecordUnavailable(this.name);
  final String name;

  @override
  String toString() => 'PrivateRecordUnavailable($name)';
}

/// Process-wide "session only" switch for the desktop vault list and its history files. While it is on, nothing
/// that identifies a vault (its path, label, format, unlock method) is written to disk; what the person adds
/// during the session lives in memory and is gone at exit. Set from the app settings.
class SessionOnlyMode {
  SessionOnlyMode._();

  static bool enabled = false;
}

/// One small JSON document kept in a private, non-roaming folder and sealed with AES-256-GCM.
///
/// Where the desktop app used to put the vault list (Documents, which OneDrive Known Folder Move and similar
/// tools copy to the cloud) this keeps it in Local AppData (Windows) or the XDG data directory (Linux), encrypted
/// under a random key that lives in the OS key store (DPAPI / libsecret) -- so a copy of the file that ends up
/// anywhere else is inert, and the file is not readable by backup or indexing tools.
///
/// The OS key store answers `null` both for "no such entry" and for "could not read it", so this class never
/// invents a new key while a sealed file exists, and never overwrites a sealed file it cannot open
/// ([PrivateRecordUnavailable]). If a key cannot be stored at all (a Linux session without a keyring) a new record
/// is kept as plain JSON in the same private folder rather than lost.
class PrivateRecordFile {
  PrivateRecordFile(
    this.name, {
    required VaultCryptoApi cryptoApi,
    Future<Directory> Function()? directory,
    Future<Uint8List?> Function({required bool create})? keyProvider,
    Future<Uint8List?> Function({required Uint8List key, required Uint8List iv, required Uint8List plaintext})? encrypt,
    Future<Uint8List?> Function({required Uint8List key, required Uint8List iv, required Uint8List ciphertextAndTag})?
    decrypt,
  }) : _directory = directory ?? defaultDirectory,
       _keyProvider = keyProvider ?? _secureStoreKey(name),
       _encrypt = encrypt ?? cryptoApi.aesGcmEncrypt,
       _decrypt = decrypt ?? cryptoApi.aesGcmDecrypt;

  /// File stem: `<name>.json` in the private folder.
  final String name;

  final Future<Directory> Function() _directory;
  final Future<Uint8List?> Function({required bool create}) _keyProvider;
  final Future<Uint8List?> Function({required Uint8List key, required Uint8List iv, required Uint8List plaintext})
  _encrypt;
  final Future<Uint8List?> Function({required Uint8List key, required Uint8List iv, required Uint8List ciphertextAndTag})
  _decrypt;

  static const String _sealedMarker = '__ve_sealed';
  static const String _logTag = '[private-record]';

  Future<void> _tail = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// The private data folder: `%LOCALAPPDATA%\VaultExplorer\data` on Windows (never the roaming profile, never
  /// Documents), `$XDG_DATA_HOME/vaultexplorer/data` (default `~/.local/share`) on Linux, and the application
  /// support folder anywhere else.
  static Future<Directory> defaultDirectory() async {
    String? base;
    if (Platform.isWindows) {
      base = Platform.environment['LOCALAPPDATA'];
    } else if (Platform.isLinux) {
      final xdg = Platform.environment['XDG_DATA_HOME'];
      final home = Platform.environment['HOME'];
      if (xdg != null && xdg.isNotEmpty) {
        base = xdg;
      } else if (home != null && home.isNotEmpty) {
        base = p.join(home, '.local', 'share');
      }
    }
    if (base == null || base.isEmpty) return getApplicationSupportDirectory();
    final dir = Directory(p.join(base, Platform.isWindows ? 'VaultExplorer' : 'vaultexplorer', 'data'));
    await dir.create(recursive: true);
    return dir;
  }

  /// A random 256-bit key per record, kept in the OS key store. Only [create]d when asked, i.e. when no sealed
  /// file exists yet; a failed read never causes a replacement.
  static Future<Uint8List?> Function({required bool create}) _secureStoreKey(String name) {
    final entry = 'private_record_key_$name';
    return ({required bool create}) async {
      const storage = AppSecureStorage.instance;
      final stored = await storage.read(key: entry);
      if (stored != null && stored.isNotEmpty) {
        try {
          final bytes = base64Decode(stored);
          if (bytes.length == 32) return Uint8List.fromList(bytes);
        } catch (_) {
          // fall through: treated like a missing key
        }
      }
      if (!create) return null;
      final random = Random.secure();
      final fresh = Uint8List.fromList(List<int>.generate(32, (_) => random.nextInt(256)));
      final ok = await storage.writeVerified(key: entry, value: base64Encode(fresh));
      return ok ? fresh : null;
    };
  }

  Future<File> _file() async {
    final dir = await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return File(p.join(dir.path, '$name.json'));
  }

  /// The envelope if [raw] is a sealed record, null for anything else (plain JSON, or not JSON at all).
  static Map<String, dynamic>? _envelope(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded[_sealedMarker] == 1 && decoded['iv'] is String && decoded['ct'] is String) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // not JSON: plain (and corrupt); the caller's own parsing deals with it
    }
    return null;
  }

  /// The stored text, or null when nothing has been stored. Throws [PrivateRecordUnavailable] if a sealed record
  /// exists but its key cannot be fetched, or the cipher cannot run, at the moment.
  Future<String?> read() => _serialized(() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final raw = await file.readAsString();
    final envelope = _envelope(raw);
    if (envelope == null) return raw;

    final key = await _keyProvider(create: false);
    if (key == null) throw PrivateRecordUnavailable(name);
    Uint8List? plain;
    try {
      plain = await _decrypt(
        key: key,
        iv: base64Decode(envelope['iv'] as String),
        ciphertextAndTag: base64Decode(envelope['ct'] as String),
      );
    } on FormatException {
      // A damaged envelope: quarantined below.
    } catch (e) {
      // The cipher did not run (e.g. the engine library failed to load), which says nothing about the record.
      // A wrong key or tag does not throw; it answers null.
      debugPrint('$_logTag $name: decrypt failed: $e');
      throw PrivateRecordUnavailable(name);
    }
    if (plain == null) {
      // The key answered but this record does not open with it: damaged, or copied from another machine or
      // profile. It is moved aside, not deleted, so nothing is lost silently and saving can continue.
      debugPrint('$_logTag $name: sealed record does not open with the stored key, moving it aside');
      try {
        // rename() replaces an existing file, so never reuse the name of an earlier quarantined record.
        var target = '${file.path}.unreadable';
        for (var i = 1; await File(target).exists(); i++) {
          target = '${file.path}.unreadable.$i';
        }
        await file.rename(target);
      } on FileSystemException catch (error) {
        VeLog.w(
          'PrivateRecordFile',
          '$name: could not quarantine the unreadable record; refusing to overwrite it',
          error,
        );
        throw PrivateRecordUnavailable(name);
      }
      return null;
    }
    return utf8.decode(plain);
  });

  /// Replaces the stored text. Throws [PrivateRecordUnavailable] instead of overwriting a sealed record whose key
  /// cannot be fetched at the moment.
  Future<void> write(String text) => _serialized(() async {
    final file = await _file();
    var existingSealed = false;
    if (await file.exists()) existingSealed = _envelope(await file.readAsString()) != null;

    final key = await _keyProvider(create: !existingSealed);
    String? payload;
    if (key != null) {
      final random = Random.secure();
      final iv = Uint8List.fromList(List<int>.generate(12, (_) => random.nextInt(256)));
      Uint8List? sealed;
      try {
        sealed = await _encrypt(key: key, iv: iv, plaintext: Uint8List.fromList(utf8.encode(text)));
      } catch (e) {
        debugPrint('$_logTag $name: encrypt failed: $e');
      }
      // There is a key, so a failed cipher must not fall through to the plain-text fallback below.
      if (sealed == null) throw PrivateRecordUnavailable(name);
      payload = jsonEncode({_sealedMarker: 1, 'iv': base64Encode(iv), 'ct': base64Encode(sealed)});
    }
    if (payload == null) {
      if (existingSealed) throw PrivateRecordUnavailable(name);
      // No usable key store: keep the record as plain JSON in this private, non-synced folder instead of losing it.
      debugPrint('$_logTag $name: no key available, writing the record unencrypted in the private folder');
      payload = text;
    }

    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(payload, flush: true);
    await tmp.rename(file.path);
  });
}
