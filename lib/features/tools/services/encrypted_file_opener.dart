import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/crypto_scratch.dart';
import 'package:vaultexplorer/core/utils/numbered_names.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/services/container_tool_service.dart';

enum DecryptFailure {
  wrongPassword,
  notPassphrase,
  workFactor,
  tooLarge,
  failed,
}

class DecryptException implements Exception {
  const DecryptException(this.reason);
  final DecryptFailure reason;
}

final encryptedFileOpenerProvider = Provider<EncryptedFileOpener>(
  EncryptedFileOpener.new,
);

/// Decrypts one encrypted file picked in the browser, wherever it lives (a
/// mounted vault, plain device storage or a SAF location).
class EncryptedFileOpener {
  EncryptedFileOpener(this._ref);

  final Ref _ref;

  static const _tag = 'EncryptedFileOpener';

  Future<Uint8List> decryptToMemory({
    required MountedContainer container,
    required String path,
    required String name,
    required String passphrase,
    required List<String> keyfilePaths,
    required int maxBytes,
  }) async {
    final (uri, staged) = await _stage(container, path, name);
    try {
      return await _ref
          .read(vaultSplitJoinApiProvider)
          .decryptSingleFileToMemory(
            sourceUri: uri,
            passphrase: passphrase,
            keyfilePaths: keyfilePaths,
            maxBytes: maxBytes,
          );
    } on PlatformException catch (e) {
      throw DecryptException(_reasonFor(e.code));
    } finally {
      await staged?.dispose();
    }
  }

  /// Writes the plaintext beside the encrypted file, never over another file.
  /// Returns false only when [deleteEncrypted] was asked for and failed.
  Future<bool> decryptHere({
    required MountedContainer container,
    required String path,
    required String name,
    required String passphrase,
    required List<String> keyfilePaths,
    required bool deleteEncrypted,
    void Function(int done, int total)? onProgress,
  }) async {
    final io = _ref.read(vaultFileIoApiProvider);
    final (uri, staged) = await _stage(container, path, name);
    CryptoScratch? out;
    try {
      final dir = p.posix.dirname(path);
      final parent = dir == '.' || dir == '/' ? '' : dir;
      final CryptoDestination destination;
      if (container.isRawLocal) {
        destination = CryptoDestination.external(
          displayName: '',
          externalPath: container.localPathOrUri(parent),
        );
      } else if (container.isSafStorage) {
        // The engine cannot write into a SAF folder by path: copy it in after.
        out = await CryptoScratch.create();
        destination = CryptoDestination.external(
          displayName: '',
          externalPath: out.directory.path,
        );
      } else {
        destination = CryptoDestination.vault(
          displayName: '',
          container: container,
          relativePath: parent,
        );
      }

      final result = await _ref
          .read(containerToolServiceProvider)
          .runBatchFileCrypto(
            direction: CryptoDirection.decrypt,
            sources: [
              CryptoSourceItem.external(displayName: name, externalUri: uri),
            ],
            destination: destination,
            // Ignored when decrypting: the format is read from the file.
            cipher: StandaloneCipher.xChaCha20Poly1305,
            passphrase: passphrase,
            keyfilePaths: keyfilePaths,
            deleteOriginal: false,
            onFileProgress: onProgress,
          );
      if (result.abortReason == BatchCryptoAbortReason.authFailure) {
        throw const DecryptException(DecryptFailure.wrongPassword);
      }
      if (result.succeeded != 1) {
        throw DecryptException(_reasonFor(result.failureCode));
      }

      if (container.isSafStorage) {
        final produced = p.basename((await _onlyFile(out!.directory)).path);
        final listing = await io.listDirectoryEntriesForBrowser(
          container,
          parent,
          refresh: true,
        );
        if (listing == null || listing.truncated) {
          throw const DecryptException(DecryptFailure.failed);
        }
        final taken = {for (final e in listing.entries) e.name.toLowerCase()};
        final free = numberedNames(
          produced,
          appended: '',
        ).firstWhere((n) => !taken.contains(n.toLowerCase()));
        final copied = await io.copyFile(
          _asStorage(out),
          produced,
          container,
          parent.isEmpty ? free : '$parent/$free',
        );
        if (!copied) throw const DecryptException(DecryptFailure.failed);
      }

      if (!deleteEncrypted) return true;
      try {
        return await io.deleteFile(container, path);
      } catch (e) {
        VeLog.w(_tag, 'Could not delete the encrypted file', e);
        return false;
      }
    } finally {
      await staged?.dispose();
      await out?.dispose();
    }
  }

  /// A file URI the engine can read. Anything that is not already a file on
  /// disk is copied out still encrypted; the caller disposes the scratch.
  Future<(String, CryptoScratch?)> _stage(
    MountedContainer container,
    String path,
    String name,
  ) async {
    if (container.isRawLocal) {
      return (Uri.file(container.localPathOrUri(path)).toString(), null);
    }
    final scratch = await CryptoScratch.create();
    try {
      final io = _ref.read(vaultFileIoApiProvider);
      final target = p.join(scratch.directory.path, name);
      final ok = container.isSafStorage
          ? await io.copyFile(container, path, _asStorage(scratch), name)
          : await io.decryptFile(container, path, target);
      if (!ok) throw const DecryptException(DecryptFailure.failed);
      return (Uri.file(target).toString(), scratch);
    } catch (_) {
      await scratch.dispose();
      rethrow;
    }
  }

  static MountedContainer _asStorage(CryptoScratch scratch) =>
      buildExternalStorageContainer(
        rootPath: scratch.directory.path,
        displayName: '',
        volId: kExternalStorageBaseVolId,
      );

  static Future<File> _onlyFile(Directory directory) =>
      directory.list().where((e) => e is File).cast<File>().first;

  static DecryptFailure _reasonFor(String? code) => switch (code) {
    'AUTH_FAIL' => DecryptFailure.wrongPassword,
    'AGE_NOT_PASSPHRASE' => DecryptFailure.notPassphrase,
    'AGE_WORK_FACTOR' => DecryptFailure.workFactor,
    'TOO_LARGE' => DecryptFailure.tooLarge,
    _ => DecryptFailure.failed,
  };
}
