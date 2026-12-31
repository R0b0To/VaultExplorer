// Extracted from vault_explorer_api_split_join.dart (old mixin) as part of the Riverpod migration, Phase 2.

import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';

import 'vault_engine_types.dart';

class VaultSplitJoinApi {
  final MethodChannel _channel;
  const VaultSplitJoinApi(this._channel);

  Future<void> splitContainer({
    required String sourceUri,
    required String destinationPath,
    String? destinationTreeUri,
    required int chunkSizeBytes,
    required int opId,
  }) async {
    await _channel.invokeMethod(ChannelMethods.splitContainer, {
      'sourceUri': sourceUri,
      'destinationPath': destinationPath,
      'destinationTreeUri': destinationTreeUri,
      'chunkSizeBytes': chunkSizeBytes,
      'opId': opId,
    });
  }

  Future<void> joinContainer({
    required String firstPartUri,
    required String destinationPath,
    String? destinationTreeUri,
    required int opId,
  }) async {
    await _channel.invokeMethod(ChannelMethods.joinContainer, {
      'firstPartUri': firstPartUri,
      'destinationPath': destinationPath,
      'destinationTreeUri': destinationTreeUri,
      'opId': opId,
    });
  }

  /// Returns false when [deleteOriginalAfter] was requested but the original could not be overwritten and
  /// removed. The encrypted copy exists either way.
  Future<bool> encryptSingleFile({
    required String sourceUri,
    required int cipherIndex,
    required String passphrase,
    List<String> keyfilePaths = const [],
    bool deleteOriginalAfter = false,
    String? destinationPath,
    String? destinationTreeUri,
    required int opId,
  }) async {
    final originalGone = await _channel.invokeMethod<bool>(ChannelMethods.encryptSingleFile, {
      'sourceUri': sourceUri,
      'cipherIndex': cipherIndex,
      'passphrase': passphrase,
      'keyfilePaths': keyfilePaths,
      'deleteOriginalAfter': deleteOriginalAfter,
      'destinationPath': destinationPath,
      'destinationTreeUri': destinationTreeUri,
      'opId': opId,
    });
    return originalGone ?? true;
  }

  /// Encrypts [data] to a new file named after [fileName] in the destination folder. The plaintext is handed to
  /// the engine in memory and is never written anywhere.
  Future<void> encryptSingleFileFromMemory({
    required Uint8List data,
    required String fileName,
    required int cipherIndex,
    required String passphrase,
    List<String> keyfilePaths = const [],
    required String destinationPath,
    String? destinationTreeUri,
    required int opId,
  }) async {
    await _channel.invokeMethod(ChannelMethods.encryptSingleFileFromMemory, {
      'data': data,
      'fileName': fileName,
      'cipherIndex': cipherIndex,
      'passphrase': passphrase,
      'keyfilePaths': keyfilePaths,
      'destinationPath': destinationPath,
      'destinationTreeUri': destinationTreeUri,
      'opId': opId,
    });
  }

  Future<void> decryptSingleFile({
    required String sourceUri,
    required String passphrase,
    List<String> keyfilePaths = const [],
    String? destinationPath,
    String? destinationTreeUri,
    required int opId,
  }) async {
    await _channel.invokeMethod(ChannelMethods.decryptSingleFile, {
      'sourceUri': sourceUri,
      'passphrase': passphrase,
      'keyfilePaths': keyfilePaths,
      'destinationPath': destinationPath,
      'destinationTreeUri': destinationTreeUri,
      'opId': opId,
    });
  }

  /// Decrypts into a native memory buffer and returns it; no decrypted file
  /// is created anywhere. Fails with TOO_LARGE above [maxBytes].
  Future<Uint8List> decryptSingleFileToMemory({
    required String sourceUri,
    required String passphrase,
    List<String> keyfilePaths = const [],
    required int maxBytes,
  }) async {
    final bytes = await _channel.invokeMethod<Uint8List>(
      ChannelMethods.decryptSingleFileToMemory,
      {
        'sourceUri': sourceUri,
        'passphrase': passphrase,
        'keyfilePaths': keyfilePaths,
        'maxBytes': maxBytes,
      },
    );
    return bytes!;
  }

  Future<void> cancelSplitJoin(int opId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelSplitJoin, {'opId': opId});
    } catch (e) {
      logSwallowed('cancelSplitJoin', e, expected: true);
    }
  }
}