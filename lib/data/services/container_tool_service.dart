import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_hash_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/api/vault_repair_api.dart';
import 'package:vaultexplorer/core/api/vault_split_join_api.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/crypto_scratch.dart';
import 'package:vaultexplorer/core/utils/numbered_names.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';

part 'container_tool_service.g.dart';

@Riverpod(keepAlive: true)
ContainerToolService containerToolService(Ref ref) =>
    NativeContainerToolService(
      ref.watch(vaultEngineEventsProvider),
      ref.watch(vaultFileIoApiProvider),
      ref.watch(vaultLifecycleApiProvider),
      ref.watch(vaultSplitJoinApiProvider),
      ref.watch(vaultRepairApiProvider),
      ref.watch(vaultHashApiProvider),
    );

abstract class ContainerToolService {
  Future<void> splitContainer({
    required String sourceUri,
    required String destinationPath,
    String? destinationTreeUri,
    required int chunkSizeBytes,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  });

  Future<void> joinContainer({
    required String firstPartUri,
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  });

  /// Returns false when [deleteOriginalAfter] was requested but the original could not be overwritten and
  /// removed. The encrypted copy exists either way.
  Future<bool> encryptFile({
    required String sourceUri,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    bool deleteOriginalAfter = false,
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  });

  Future<void> decryptFile({
    required String sourceUri,
    required String passphrase,
    List<String> keyfilePaths = const [],
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  });

  /// Encrypts [data] to a new file named after [fileName] in the destination
  /// folder. The plaintext is never written anywhere.
  Future<void> encryptBytes({
    required Uint8List data,
    required String fileName,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  });

  /// Decrypts [source] into memory; no decrypted file is created. Fails with a
  /// TOO_LARGE platform error when the content is longer than [maxBytes].
  Future<Uint8List> decryptSourceToMemory({
    required CryptoSourceItem source,
    required String passphrase,
    required List<String> keyfilePaths,
    required int maxBytes,
  });

  Future<RepairDiagnosis> diagnoseTarget(
    RepairTarget target, {
    void Function(String message)? onLogLine,
  });

  Future<bool> restoreBackupHeader(
    RepairTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  });
  Future<bool> runFilesystemCheck(
    MountedVolumeTarget target, {
    void Function(String message)? onLogLine,
  });

  Future<FolderVaultTarget?> pickFolderVaultForRepair();

  Future<FolderVaultCheckReport> checkFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  });

  Future<FolderVaultRepairReport> repairFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  });

  // ── Header Backup tool ──────────────────────────────────────────────

  /// Exports [target]'s header/keyslot region (see container_repair.cpp)
  /// into a [HeaderBackupFile], ready for [saveHeaderBackupFile]. Callers
  /// should [diagnoseTarget] first and confirm with the person before
  /// exporting an unhealthy container -- there's no native-side gate
  /// against it, but backing up an already-corrupted header defeats the
  /// tool's purpose.
  Future<HeaderBackupFile> exportContainerHeader(
    UnmountedFileTarget target, {
    void Function(String message)? onLogLine,
  });

  /// Exports [target]'s entire config/masterkey file (gocryptfs.conf /
  /// cryfs.config / masterkey.cryptomator) into a [HeaderBackupFile].
  /// Throws [FolderVaultInvalidException] if that file isn't currently
  /// there to back up.
  Future<HeaderBackupFile> exportFolderVaultConfig(FolderVaultTarget target);

  /// Restores [backup] (which must be a [HeaderBackupKind.containerHeader]
  /// backup) onto [target]. [pim] and [keyfiles] only matter for a
  /// VeraCrypt [backup] -- passed straight through to
  /// [VaultRepairApi.restoreContainerHeaderRegion], see its doc comment for
  /// why a hidden volume's restore needs both. See
  /// [VaultRepairApi.restoreContainerHeaderRegion] for the exceptions this
  /// can throw.
  Future<bool> restoreContainerHeader(
    UnmountedFileTarget target,
    HeaderBackupFile backup, {
    String? password,
    int? pim,
    List<KeyfileRef> keyfiles = const [],
    void Function(String message)? onLogLine,
  });

  /// Restores [backup] (which must be a [HeaderBackupKind.folderVaultConfig]
  /// backup) onto [target]'s vault root, replacing (or recreating) its
  /// config/masterkey file.
  Future<void> restoreFolderVaultConfig(FolderVaultTarget target, HeaderBackupFile backup);

  /// Reads and fully validates (envelope structure + checksum) the Header
  /// Backup file at [uri]. Throws [HeaderBackupInvalidException] if it
  /// isn't a genuine, intact Header Backup file.
  Future<HeaderBackupFile> loadHeaderBackupFile(String uri);

  /// Encodes [backup] and writes it to [fileName] under the folder
  /// identified by the (path, treeUri) pair from [VaultLifecycleApi.pickExtractFolder].
  Future<void> saveHeaderBackupFile(
    HeaderBackupFile backup, {
    required String? destinationPath,
    required String? destinationTreeUri,
    required String fileName,
  });

  Future<BatchCryptoBatchResult> runBatchFileCrypto({
    required CryptoDirection direction,
    required List<CryptoSourceItem> sources,
    required CryptoDestination destination,
    required StandaloneCipher cipher,
    required String passphrase,
    required List<String> keyfilePaths,
    required bool deleteOriginal,
    void Function(int currentIndex, int totalFiles)? onFileStart,
    void Function(int bytesDone, int bytesTotal)? onFileProgress,
  });
}

class DefaultContainerToolService implements ContainerToolService {
  DefaultContainerToolService({
    this._fileIoApi,
    this._lifecycleApi,
  });

  final VaultFileIoApi? _fileIoApi;
  final VaultLifecycleApi? _lifecycleApi;

  VaultFileIoApi get _fileIo =>
      _fileIoApi ??
      (throw StateError(
        'VaultFileIoApi is required for vault batch-crypto operations.',
      ));

  VaultLifecycleApi get _lifecycle =>
      _lifecycleApi ??
      (throw StateError(
        'VaultLifecycleApi is required for vault batch-crypto operations.',
      ));

  @override
  Future<void> splitContainer({
    required String sourceUri,
    required String destinationPath,
    String? destinationTreeUri,
    required int chunkSizeBytes,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) => throw UnimplementedError('splitContainer is not implemented yet.');

  @override
  Future<void> joinContainer({
    required String firstPartUri,
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) => throw UnimplementedError('joinContainer is not implemented yet.');

  @override
  Future<bool> encryptFile({
    required String sourceUri,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    bool deleteOriginalAfter = false,
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) => throw UnimplementedError('encryptFile is not implemented yet.');

  @override
  Future<void> decryptFile({
    required String sourceUri,
    required String passphrase,
    List<String> keyfilePaths = const [],
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) => throw UnimplementedError('decryptFile is not implemented yet.');

  @override
  Future<RepairDiagnosis> diagnoseTarget(
    RepairTarget target, {
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('diagnoseTarget is not implemented yet.');

  @override
  Future<bool> restoreBackupHeader(
    RepairTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('restoreBackupHeader is not implemented yet.');

  @override
  Future<bool> runFilesystemCheck(
    MountedVolumeTarget target, {
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('runFilesystemCheck is not implemented yet.');

  @override
  Future<FolderVaultTarget?> pickFolderVaultForRepair() =>
      throw UnimplementedError(
        'pickFolderVaultForRepair is not implemented yet.',
      );

  @override
  Future<FolderVaultCheckReport> checkFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('checkFolderVault is not implemented yet.');

  @override
  Future<FolderVaultRepairReport> repairFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('repairFolderVault is not implemented yet.');

  @override
  Future<HeaderBackupFile> exportContainerHeader(
    UnmountedFileTarget target, {
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('exportContainerHeader is not implemented yet.');

  @override
  Future<HeaderBackupFile> exportFolderVaultConfig(FolderVaultTarget target) =>
      throw UnimplementedError('exportFolderVaultConfig is not implemented yet.');

  @override
  Future<bool> restoreContainerHeader(
    UnmountedFileTarget target,
    HeaderBackupFile backup, {
    String? password,
    int? pim,
    List<KeyfileRef> keyfiles = const [],
    void Function(String message)? onLogLine,
  }) => throw UnimplementedError('restoreContainerHeader is not implemented yet.');

  @override
  Future<void> restoreFolderVaultConfig(FolderVaultTarget target, HeaderBackupFile backup) =>
      throw UnimplementedError('restoreFolderVaultConfig is not implemented yet.');

  @override
  Future<HeaderBackupFile> loadHeaderBackupFile(String uri) =>
      throw UnimplementedError('loadHeaderBackupFile is not implemented yet.');

  @override
  Future<void> saveHeaderBackupFile(
    HeaderBackupFile backup, {
    required String? destinationPath,
    required String? destinationTreeUri,
    required String fileName,
  }) => throw UnimplementedError('saveHeaderBackupFile is not implemented yet.');

  @override
  Future<void> encryptBytes({
    required Uint8List data,
    required String fileName,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) => throw UnimplementedError('encryptBytes is not implemented yet.');

  /// The engine's decrypt into memory, for a file it can read.
  Future<Uint8List> decryptUriToMemory({
    required String sourceUri,
    required String passphrase,
    required List<String> keyfilePaths,
    required int maxBytes,
  }) => throw UnimplementedError('decryptUriToMemory is not implemented yet.');

  @override
  Future<Uint8List> decryptSourceToMemory({
    required CryptoSourceItem source,
    required String passphrase,
    required List<String> keyfilePaths,
    required int maxBytes,
  }) async {
    final (uri, scratch) = await _stageEncrypted(source);
    try {
      return await decryptUriToMemory(
        sourceUri: uri,
        passphrase: passphrase,
        keyfilePaths: keyfilePaths,
        maxBytes: maxBytes,
      );
    } finally {
      await scratch?.dispose();
    }
  }

  /// A file URI the engine can read for [source]. A vault file is extracted and
  /// pasted text is written out, into a scratch folder the caller disposes.
  /// Text to be encrypted never comes through here.
  Future<(String, CryptoScratch?)> _stageEncrypted(CryptoSourceItem source) async {
    if (!source.isFromVault && !source.isText) return (source.externalUri!, null);
    final scratch = await CryptoScratch.create();
    try {
      final file = File(p.join(scratch.directory.path, source.displayName));
      if (source.isText) {
        await file.writeAsBytes(source.textBytes!);
      } else {
        final extracted = await _fileIo.decryptFile(source.container!, source.relativePath!, file.path);
        if (!extracted || !file.existsSync()) {
          throw Exception('Failed to extract file from source vault');
        }
      }
      return (Uri.file(file.path).toString(), scratch);
    } catch (_) {
      await scratch.dispose();
      rethrow;
    }
  }

  @override
  Future<BatchCryptoBatchResult> runBatchFileCrypto({
    required CryptoDirection direction,
    required List<CryptoSourceItem> sources,
    required CryptoDestination destination,
    required StandaloneCipher cipher,
    required String passphrase,
    required List<String> keyfilePaths,
    required bool deleteOriginal,
    void Function(int currentIndex, int totalFiles)? onFileStart,
    void Function(int bytesDone, int bytesTotal)? onFileProgress,
  }) async {
    final failedNames = <String>[];
    final originalsNotDeleted = <String>[];
    var succeeded = 0;
    String? failureCode;
    String? failureMessage;

    for (var i = 0; i < sources.length; i++) {
      final source = sources[i];
      onFileStart?.call(i + 1, sources.length);

      CryptoScratch? scratchIn;
      CryptoScratch? scratchOut;

      try {
        // Text being encrypted goes to the engine from memory: it has no URI.
        final fromMemory = source.isText && direction == CryptoDirection.encrypt;
        var effectiveSourceUri = '';
        if (!fromMemory) {
          (effectiveSourceUri, scratchIn) = await _stageEncrypted(source);
        }

        String? effectiveDestPath;
        String? effectiveTreeUri;

        if (destination.isVault) {
          scratchOut = await CryptoScratch.create();
          effectiveDestPath = scratchOut.directory.path;
          effectiveTreeUri = null;
        } else {
          effectiveDestPath =
              destination.externalPath ?? destination.externalTreeUri;
          effectiveTreeUri = destination.externalTreeUri;
        }

        if (fromMemory) {
          await encryptBytes(
            data: source.textBytes!,
            fileName: source.displayName,
            cipher: cipher,
            passphrase: passphrase,
            keyfilePaths: keyfilePaths,
            destinationPath: effectiveDestPath ?? '',
            destinationTreeUri: effectiveTreeUri,
            onProgress: onFileProgress,
          );
        } else if (direction == CryptoDirection.encrypt) {
          final originalRemoved = await encryptFile(
            sourceUri: effectiveSourceUri,
            cipher: cipher,
            passphrase: passphrase,
            keyfilePaths: keyfilePaths,
            deleteOriginalAfter: source.isFromVault ? false : deleteOriginal,
            destinationPath: effectiveDestPath,
            destinationTreeUri: effectiveTreeUri,
            onProgress: onFileProgress,
          );
          if (!originalRemoved) originalsNotDeleted.add(source.displayName);
        } else {
          await decryptFile(
            sourceUri: effectiveSourceUri,
            passphrase: passphrase,
            keyfilePaths: keyfilePaths,
            destinationPath: effectiveDestPath,
            destinationTreeUri: effectiveTreeUri,
            onProgress: onFileProgress,
          );
        }

        if (destination.isVault && scratchOut != null) {
          final generatedFiles = scratchOut.directory
              .listSync()
              .whereType<File>()
              .toList();
          if (generatedFiles.isEmpty) {
            throw Exception('No output file generated by crypto engine');
          }
          // writeBackFile replaces whatever has the name, so take a free one.
          // A listing that failed or was cut short cannot rule a name out.
          final listing = await _fileIo.listDirectoryEntriesForBrowser(
            destination.container!,
            destination.relativePath!,
            refresh: true,
          );
          if (listing == null || listing.truncated) {
            throw Exception('Cannot list the target folder');
          }
          final taken = {
            for (final entry in listing.entries) entry.name.toLowerCase(),
          };
          for (final outFile in generatedFiles) {
            final producedName = p.basename(outFile.path);
            final outFileName = numberedNames(
              producedName,
              appended: direction == CryptoDirection.encrypt
                  ? p.extension(producedName)
                  : '',
            ).firstWhere((name) => !taken.contains(name.toLowerCase()));
            taken.add(outFileName.toLowerCase());
            final vaultPath = destination.relativePath!.isEmpty
                ? outFileName
                : '${destination.relativePath!}/$outFileName';
            final wroteBack = await _fileIo.writeBackFile(
              destination.container!,
              vaultPath,
              outFile.path,
            );
            if (!wroteBack) {
              throw Exception('Failed to write output file to target vault');
            }
            await _lifecycle.finishWrite(destination.container!, vaultPath);
          }
        }

        if (deleteOriginal &&
            direction == CryptoDirection.encrypt &&
            source.isFromVault) {
          await _fileIo.deleteFile(source.container!, source.relativePath!);
        }

        succeeded++;
      } on UnimplementedError {
        return BatchCryptoBatchResult(
          abortReason: BatchCryptoAbortReason.notImplemented,
          succeeded: succeeded,
          totalFiles: sources.length,
          failedNames: failedNames,
          originalsNotDeleted: originalsNotDeleted,
        );
      } on PlatformException catch (e) {
        if (e.code == 'AUTH_FAIL') {
          return BatchCryptoBatchResult(
            abortReason: BatchCryptoAbortReason.authFailure,
            succeeded: succeeded,
            totalFiles: sources.length,
            failedNames: failedNames,
            originalsNotDeleted: originalsNotDeleted,
          );
        }
        failedNames.add(source.displayName);
        failureCode ??= e.code;
        failureMessage ??= e.message;
      } catch (e) {
        failureMessage ??= '$e';
        failedNames.add(source.displayName);
      } finally {
        await scratchIn?.dispose();
        await scratchOut?.dispose();
      }
    }

    return BatchCryptoBatchResult(
      succeeded: succeeded,
      totalFiles: sources.length,
      failedNames: failedNames,
      originalsNotDeleted: originalsNotDeleted,
      failureCode: failureCode,
      failureMessage: failureMessage,
    );
  }
}

class NativeContainerToolService extends DefaultContainerToolService {
  NativeContainerToolService(
    this._engineEvents,
    VaultFileIoApi fileIoApi,
    VaultLifecycleApi lifecycleApi,
    this._splitJoinApi,
    this._repairApi,
    this._hashApi,
  ) : super(fileIoApi: fileIoApi, lifecycleApi: lifecycleApi);

  final VaultEngineEvents _engineEvents;
  final VaultSplitJoinApi _splitJoinApi;
  final VaultRepairApi _repairApi;
  final VaultHashApi _hashApi;

  int _opIdCounter = 0;
  int _nextOpId() => ++_opIdCounter;

  Future<T> _withProgressListener<T>(
    void Function(int bytesDone, int bytesTotal)? onProgress,
    int opId,
    Future<T> Function() body,
  ) async {
    if (onProgress == null) return body();
    void listener(SplitJoinProgress progress) {
      if (progress.opId == opId) {
        onProgress(progress.bytesDone, progress.bytesTotal);
      }
    }

    _engineEvents.addSplitJoinProgressListener(listener);
    try {
      return await body();
    } finally {
      _engineEvents.removeSplitJoinProgressListener(listener);
    }
  }

  Future<T> _withLogListener<T>(
    void Function(String message)? onLogLine,
    int opId,
    Future<T> Function() body,
  ) async {
    if (onLogLine == null) return body();
    void listener(RepairLogLine line) {
      if (line.opId == opId) onLogLine(line.message);
    }

    _engineEvents.addRepairLogListener(listener);
    try {
      return await body();
    } finally {
      _engineEvents.removeRepairLogListener(listener);
    }
  }

  @override
  Future<void> splitContainer({
    required String sourceUri,
    required String destinationPath,
    String? destinationTreeUri,
    required int chunkSizeBytes,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) {
    final opId = _nextOpId();
    return _withProgressListener(onProgress, opId, () {
      return _splitJoinApi.splitContainer(
        sourceUri: sourceUri,
        destinationPath: destinationPath,
        destinationTreeUri: destinationTreeUri,
        chunkSizeBytes: chunkSizeBytes,
        opId: opId,
      );
    });
  }

  @override
  Future<void> joinContainer({
    required String firstPartUri,
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) {
    final opId = _nextOpId();
    return _withProgressListener(onProgress, opId, () {
      return _splitJoinApi.joinContainer(
        firstPartUri: firstPartUri,
        destinationPath: destinationPath,
        destinationTreeUri: destinationTreeUri,
        opId: opId,
      );
    });
  }

  @override
  Future<bool> encryptFile({
    required String sourceUri,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    bool deleteOriginalAfter = false,
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) {
    final opId = _nextOpId();
    return _withProgressListener(onProgress, opId, () {
      return _splitJoinApi.encryptSingleFile(
        sourceUri: sourceUri,
        cipherIndex: cipher.engineId,
        passphrase: passphrase,
        keyfilePaths: keyfilePaths,
        deleteOriginalAfter: deleteOriginalAfter,
        destinationPath: destinationPath,
        destinationTreeUri: destinationTreeUri,
        opId: opId,
      );
    });
  }

  @override
  Future<void> encryptBytes({
    required Uint8List data,
    required String fileName,
    required StandaloneCipher cipher,
    required String passphrase,
    List<String> keyfilePaths = const [],
    required String destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) {
    final opId = _nextOpId();
    return _withProgressListener(onProgress, opId, () {
      return _splitJoinApi.encryptSingleFileFromMemory(
        data: data,
        fileName: fileName,
        cipherIndex: cipher.engineId,
        passphrase: passphrase,
        keyfilePaths: keyfilePaths,
        destinationPath: destinationPath,
        destinationTreeUri: destinationTreeUri,
        opId: opId,
      );
    });
  }

  @override
  Future<Uint8List> decryptUriToMemory({
    required String sourceUri,
    required String passphrase,
    required List<String> keyfilePaths,
    required int maxBytes,
  }) => _splitJoinApi.decryptSingleFileToMemory(
    sourceUri: sourceUri,
    passphrase: passphrase,
    keyfilePaths: keyfilePaths,
    maxBytes: maxBytes,
  );

  @override
  Future<void> decryptFile({
    required String sourceUri,
    required String passphrase,
    List<String> keyfilePaths = const [],
    String? destinationPath,
    String? destinationTreeUri,
    void Function(int bytesDone, int bytesTotal)? onProgress,
  }) {
    final opId = _nextOpId();
    return _withProgressListener(onProgress, opId, () {
      return _splitJoinApi.decryptSingleFile(
        sourceUri: sourceUri,
        passphrase: passphrase,
        keyfilePaths: keyfilePaths,
        destinationPath: destinationPath,
        destinationTreeUri: destinationTreeUri,
        opId: opId,
      );
    });
  }

  RepairDiagnosis _diagnosisFromCode(int code) {
    if (code >= 0 && code < RepairDiagnosis.values.length) {
      return RepairDiagnosis.values[code];
    }
    return RepairDiagnosis.headerCorrupted;
  }

  @override
  Future<RepairDiagnosis> diagnoseTarget(
    RepairTarget target, {
    void Function(String message)? onLogLine,
  }) {
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () async {
      final result = switch (target) {
        UnmountedFileTarget(:final uri) =>
          await _repairApi.diagnoseUnmountedContainerFile(uri, opId: opId),
        MountedVolumeTarget(:final volId) =>
          await _repairApi.diagnoseMountedVolumeFilesystem(volId, opId: opId),
        FolderVaultTarget() => throw UnimplementedError(
          'Folder vaults (gocryptfs/CryFS/Cryptomator) use checkFolderVault, not diagnoseTarget.',
        ),
      };
      return _diagnosisFromCode(result.diagnosisCode);
    });
  }

  @override
  Future<bool> restoreBackupHeader(
    RepairTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) {
    if (target is! UnmountedFileTarget) {
      throw const RepairUnsupportedFormatException();
    }
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () {
      return _repairApi.restoreBackupHeaderUnmounted(
        uri: target.uri,
        password: password,
        opId: opId,
      );
    });
  }

  @override
  Future<bool> runFilesystemCheck(
    MountedVolumeTarget target, {
    void Function(String message)? onLogLine,
  }) {
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () {
      return _repairApi.runMountedVolumeFilesystemCheck(
        target.volId,
        opId: opId,
      );
    });
  }

  @override
  Future<FolderVaultTarget?> pickFolderVaultForRepair() async {
    final picked = await _repairApi.pickFolderVaultForRepair();
    if (picked == null) return null;
    if (picked.format == null) {
      throw FolderVaultInvalidException(
        'No gocryptfs.conf, cryfs.config, or masterkey.cryptomator found in "${picked.displayName}".',
      );
    }
    return FolderVaultTarget(
      treeUri: picked.uri,
      displayName: picked.displayName,
      format: picked.format!,
    );
  }

  @override
  Future<FolderVaultCheckReport> checkFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) {
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () {
      return _repairApi.checkFolderVault(
        target,
        password: password,
        opId: opId,
      );
    });
  }

  @override
  Future<FolderVaultRepairReport> repairFolderVault(
    FolderVaultTarget target, {
    String? password,
    void Function(String message)? onLogLine,
  }) {
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () {
      return _repairApi.repairFolderVault(
        target,
        password: password,
        opId: opId,
      );
    });
  }

  @override
  Future<HeaderBackupFile> exportContainerHeader(
    UnmountedFileTarget target, {
    void Function(String message)? onLogLine,
  }) {
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () async {
      final exported = await _repairApi.exportContainerHeader(target.uri, opId: opId);
      final sha256Hex = await _hashApi.hashBytesSha256(exported.bytes);
      return HeaderBackupFile(
        kind: HeaderBackupKind.containerHeader,
        format: exported.format,
        payload: exported.bytes,
        sha256Hex: sha256Hex,
        containerSizeBytes: null,
        exportedAtMs: DateTime.now().millisecondsSinceEpoch,
        sourceName: target.displayName,
      );
    });
  }

  @override
  Future<HeaderBackupFile> exportFolderVaultConfig(FolderVaultTarget target) async {
    final resolved = await _repairApi.resolveFolderVaultConfigFile(uri: target.treeUri, format: target.format);
    if (!resolved.exists || resolved.uri == null) {
      throw FolderVaultInvalidException(
        'No ${resolved.fileName} found in "${target.displayName}" -- nothing to back up.',
      );
    }
    final bytes = await _hashApi.readExternalFileBytes(resolved.uri!);
    if (bytes == null) {
      throw FolderVaultInvalidException('Could not read ${resolved.fileName}.');
    }
    final sha256Hex = await _hashApi.hashBytesSha256(bytes);
    return HeaderBackupFile(
      kind: HeaderBackupKind.folderVaultConfig,
      format: target.format,
      payload: bytes,
      sha256Hex: sha256Hex,
      containerSizeBytes: null,
      exportedAtMs: DateTime.now().millisecondsSinceEpoch,
      sourceName: target.displayName,
    );
  }

  @override
  Future<bool> restoreContainerHeader(
    UnmountedFileTarget target,
    HeaderBackupFile backup, {
    String? password,
    int? pim,
    List<KeyfileRef> keyfiles = const [],
    void Function(String message)? onLogLine,
  }) {
    if (backup.kind != HeaderBackupKind.containerHeader) {
      throw const HeaderBackupInvalidException('This backup file is for a folder vault, not a container.');
    }
    final opId = _nextOpId();
    return _withLogListener(onLogLine, opId, () {
      return _repairApi.restoreContainerHeaderRegion(
        uri: target.uri,
        format: backup.format,
        bytes: backup.payload,
        password: password,
        pim: pim ?? 0,
        keyfilePaths: keyfiles.map((k) => k.uri).toList(),
        opId: opId,
      );
    });
  }

  @override
  Future<void> restoreFolderVaultConfig(FolderVaultTarget target, HeaderBackupFile backup) {
    if (backup.kind != HeaderBackupKind.folderVaultConfig) {
      throw const HeaderBackupInvalidException('This backup file is for a container, not a folder vault.');
    }
    return _repairApi.restoreFolderVaultConfig(
      uri: target.treeUri,
      format: backup.format,
      bytes: backup.payload,
    );
  }

  @override
  Future<HeaderBackupFile> loadHeaderBackupFile(String uri) async {
    final raw = await _hashApi.readExternalFileBytes(uri);
    if (raw == null) {
      throw const HeaderBackupInvalidException('Could not read this backup file.');
    }
    final parsed = HeaderBackupFile.decode(raw);
    // A bare desktop-style VeraCrypt backup has no envelope and so no checksum; it is verified
    // by decrypting it with the volume password when it is restored.
    if (parsed.sha256Hex.isEmpty) return parsed;
    final actualSha256Hex = await _hashApi.hashBytesSha256(parsed.payload);
    if (actualSha256Hex.toLowerCase() != parsed.sha256Hex.toLowerCase()) {
      throw const HeaderBackupInvalidException('This backup file appears corrupted (checksum mismatch).');
    }
    return parsed;
  }

  @override
  Future<void> saveHeaderBackupFile(
    HeaderBackupFile backup, {
    required String? destinationPath,
    required String? destinationTreeUri,
    required String fileName,
  }) {
    return _hashApi.writeExternalFileBytes(
      destinationPath: destinationPath,
      destinationTreeUri: destinationTreeUri,
      fileName: fileName,
      bytes: backup.encode(),
    );
  }
}