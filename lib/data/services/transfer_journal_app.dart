import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/services/app_cache_encryption.dart';
import 'package:vaultexplorer/data/transfer/transfer_journal.dart';

/// Seals transfer-journal frames with AES-256-GCM under the app's
/// Keystore-backed cache key, through the same native layer the thumbnail
/// cache uses (`nonce(12) || ciphertext || tag(16)`).
///
/// If the key or the native call is unavailable, [seal] returns null and the
/// journal writes nothing: there is no plaintext fallback.
class AppTransferJournalCipher implements TransferJournalCipher {
  AppTransferJournalCipher(this._crypto);

  final VaultCryptoApi _crypto;

  static const int _nonceSize = 12;
  static const int _tagSize = 16;

  @override
  Future<Uint8List?> seal(Uint8List plain) async {
    try {
      final key = await AppCacheEncryption.getEncryptionKey();
      final rng = Random.secure();
      final iv = Uint8List(_nonceSize);
      for (var i = 0; i < _nonceSize; i++) {
        iv[i] = rng.nextInt(256);
      }
      final sealed = await _crypto.aesGcmEncrypt(
        key: key,
        iv: iv,
        plaintext: plain,
      );
      if (sealed == null || sealed.length < _tagSize) return null;
      final out = Uint8List(_nonceSize + sealed.length);
      out.setRange(0, _nonceSize, iv);
      out.setRange(_nonceSize, out.length, sealed);
      return out;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Uint8List?> open(Uint8List sealed) async {
    if (sealed.length <= _nonceSize + _tagSize) return null;
    try {
      final key = await AppCacheEncryption.getEncryptionKey();
      return await _crypto.aesGcmDecrypt(
        key: key,
        iv: Uint8List.sublistView(sealed, 0, _nonceSize),
        ciphertextAndTag: Uint8List.sublistView(sealed, _nonceSize),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Opens the journal in the app's private support directory (not the cache
/// directory, which the system may clear, and not shared storage).
///
/// Returns null where the platform offers no such directory; recovery across
/// restarts is then simply unavailable.
Future<TransferJournalStore?> openAppTransferJournalStore(
  VaultCryptoApi crypto,
) async {
  try {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(
      '${support.path}${Platform.pathSeparator}transfer_journal',
    );
    return TransferJournalStore(
      directory: dir,
      cipher: AppTransferJournalCipher(crypto),
      // Only codes and types are logged, never names or paths.
      log: (message) => VeLog.d('TransferJournal', message),
    );
  } catch (e) {
    VeLog.w('TransferJournal', 'journal unavailable: ${e.runtimeType}');
    return null;
  }
}
