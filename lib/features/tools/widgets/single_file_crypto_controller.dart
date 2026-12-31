import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/core/utils/age_armor.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/data/services/container_tool_service.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'single_file_crypto_controller.g.dart';

class SingleFileCryptoResult {
  final int succeeded;
  final int totalFiles;
  final int failedCount;

  /// Encrypted files whose original could not be overwritten and removed.
  final int originalsNotDeletedCount;

  /// Set instead of a written file when the result was decrypted to the screen.
  /// Whoever receives it clears it.
  final Uint8List? plaintext;
  final String? plaintextName;

  bool get isFullSuccess => failedCount == 0;

  const SingleFileCryptoResult({
    required this.succeeded,
    required this.totalFiles,
    required this.failedCount,
    this.originalsNotDeletedCount = 0,
    this.plaintext,
    this.plaintextName,
  });
}

class SingleFileCryptoState {
  final CryptoDirection direction;
  final StandaloneCipher cipher;
  final List<CryptoSourceItem> sources;
  final CryptoDestination? destination;
  final List<KeyfileRef> keyfiles;
  final bool pickingKeyfiles;
  final bool deleteOriginal;

  /// Decrypting one item shows it instead of saving it. Ignored for a batch.
  final bool viewOnScreen;
  final bool busy;
  final String? error;
  final int currentIndex;
  final int? progressDone;
  final int? progressTotal;

  /// The destination folder saved for this tool, if any, usable or not.
  final ToolDefaultFolder? defaultFolder;

  /// A default is saved but its folder can no longer be written to.
  final bool defaultFolderUnavailable;

  /// The selected destination is the saved default folder.
  bool get destinationIsDefault {
    final dest = destination;
    final saved = defaultFolder;
    if (dest == null || saved == null || dest.isVault) return false;
    return saved.matches(path: dest.externalPath, treeUri: dest.externalTreeUri);
  }

  const SingleFileCryptoState({
    this.direction = CryptoDirection.encrypt,
    this.cipher = StandaloneCipher.xChaCha20Poly1305,
    this.sources = const [],
    this.destination,
    this.keyfiles = const [],
    this.pickingKeyfiles = false,
    this.deleteOriginal = false,
    this.viewOnScreen = false,
    this.busy = false,
    this.error,
    this.currentIndex = 0,
    this.progressDone,
    this.progressTotal,
    this.defaultFolder,
    this.defaultFolderUnavailable = false,
  });

  SingleFileCryptoState _copy({
    CryptoDirection? direction,
    StandaloneCipher? cipher,
    List<CryptoSourceItem>? sources,
    CryptoDestination? destination,
    bool setDestination = false,
    List<KeyfileRef>? keyfiles,
    bool? pickingKeyfiles,
    bool? deleteOriginal,
    bool? viewOnScreen,
    bool? busy,
    String? error,
    bool clearError = false,
    int? currentIndex,
    int? progressDone,
    int? progressTotal,
    bool resetProgress = false,
    ToolDefaultFolder? defaultFolder,
    bool setDefaultFolder = false,
    bool? defaultFolderUnavailable,
  }) => SingleFileCryptoState(
    direction: direction ?? this.direction,
    cipher: cipher ?? this.cipher,
    sources: sources ?? this.sources,
    destination: setDestination ? destination : (destination ?? this.destination),
    keyfiles: keyfiles ?? this.keyfiles,
    pickingKeyfiles: pickingKeyfiles ?? this.pickingKeyfiles,
    deleteOriginal: deleteOriginal ?? this.deleteOriginal,
    viewOnScreen: viewOnScreen ?? this.viewOnScreen,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    currentIndex: currentIndex ?? this.currentIndex,
    progressDone: resetProgress ? progressDone : (progressDone ?? this.progressDone),
    progressTotal: resetProgress ? progressTotal : (progressTotal ?? this.progressTotal),
    defaultFolder: setDefaultFolder ? defaultFolder : (defaultFolder ?? this.defaultFolder),
    defaultFolderUnavailable: defaultFolderUnavailable ?? this.defaultFolderUnavailable,
  );
}

@riverpod
class SingleFileCrypto extends _$SingleFileCrypto {
  /// Holds the (encrypted) files made from scanned QR codes.
  final List<Directory> _scanDirectories = [];

  @override
  SingleFileCryptoState build(
    List<CryptoSourceItem>? initialSources,
    CryptoDestination? initialDestination,
    CryptoDirection? initialDirection,
  ) {
    ref.onDispose(() {
      for (final directory in _scanDirectories) {
        directory.delete(recursive: true).ignore();
      }
    });
    // The saved default folder is read after the first frame of state: it
    // pre-selects the destination unless the caller already supplied one.
    unawaited(
      Future<void>.microtask(
        () => _loadDefaultFolder(preselect: initialDestination == null),
      ),
    );
    return SingleFileCryptoState(
      sources: initialSources != null
          ? List<CryptoSourceItem>.unmodifiable(initialSources)
          : const [],
      destination: initialDestination,
      direction: initialDirection ?? CryptoDirection.encrypt,
    );
  }

  void setDirection(CryptoDirection dir) =>
      state = state._copy(direction: dir, clearError: true);

  void setCipher(StandaloneCipher cipher) =>
      state = state._copy(cipher: cipher);

  void setDeleteOriginal(bool val) =>
      state = state._copy(deleteOriginal: val);

  void setViewOnScreen(bool val) =>
      state = state._copy(viewOnScreen: val, clearError: true);

  Future<void> addExternalSources() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickCryptoFiles();
    if (picked.isEmpty || !ref.mounted) return;
    final existingIds = state.sources.map((f) => f.id).toSet();
    final newSources = List<CryptoSourceItem>.from(state.sources);
    for (final file in picked) {
      final item = CryptoSourceItem.external(
        displayName: file.displayName,
        externalUri: file.uri,
      );
      if (existingIds.add(item.id)) {
        newSources.add(item);
      }
    }
    state = state._copy(sources: newSources, clearError: true);
  }

  void addSources(List<CryptoSourceItem> items) {
    final existingIds = state.sources.map((f) => f.id).toSet();
    final newSources = List<CryptoSourceItem>.from(state.sources);
    for (final item in items) {
      if (existingIds.add(item.id)) {
        newSources.add(item);
      }
    }
    state = state._copy(sources: newSources, clearError: true);
  }

  void removeSource(CryptoSourceItem file) {
    final newSources = state.sources.where((s) => s != file).toList();
    state = state._copy(sources: newSources);
  }

  void clearSources() {
    // "Show on screen" was chosen for what is being cleared.
    state = state._copy(sources: const [], viewOnScreen: false);
  }

  Future<void> pickExternalDestination() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickExtractFolder();
    if (picked == null || !ref.mounted) return;
    state = state._copy(
      setDestination: true,
      destination: CryptoDestination.external(
        displayName: picked.displayName,
        externalPath: picked.path,
        externalTreeUri: picked.treeUri,
      ),
      clearError: true,
    );
  }

  void setDestination(CryptoDestination dest) {
    state = state._copy(setDestination: true, destination: dest, clearError: true);
  }

  static CryptoDestination _destinationFor(ToolDefaultFolder folder) =>
      CryptoDestination.external(
        displayName: folder.displayName,
        externalPath: folder.path,
        externalTreeUri: folder.treeUri,
      );

  Future<void> _loadDefaultFolder({required bool preselect}) async {
    try {
      if (!ref.mounted) return;
      final service = ref.read(toolDefaultFolderServiceProvider);
      final saved = await service.read(ToolFolderScope.singleFileCrypto);
      if (saved == null || !ref.mounted) return;
      final usable = await service.isUsable(saved);
      if (!ref.mounted) return;
      state = state._copy(
        defaultFolder: saved,
        setDefaultFolder: true,
        defaultFolderUnavailable: !usable,
        // Never replaces a folder that is already chosen.
        destination: (preselect && usable && state.destination == null)
            ? _destinationFor(saved)
            : null,
      );
    } catch (e) {
      logSwallowed('SingleFileCrypto._loadDefaultFolder', e);
    }
  }

  /// Saves the selected device folder as this tool's default, or forgets the
  /// saved one. The selected destination stays as it is either way.
  Future<void> setDefaultFolderEnabled(bool enabled) async {
    final service = ref.read(toolDefaultFolderServiceProvider);
    if (enabled) {
      final dest = state.destination;
      if (dest == null || dest.isVault) return;
      final folder = ToolDefaultFolder(
        path: dest.externalPath,
        treeUri: dest.externalTreeUri,
        displayName: dest.displayName,
      );
      final saved = await service.save(ToolFolderScope.singleFileCrypto, folder);
      if (!saved || !ref.mounted) return;
      state = state._copy(
        defaultFolder: folder,
        setDefaultFolder: true,
        defaultFolderUnavailable: false,
      );
    } else {
      await service.clear(ToolFolderScope.singleFileCrypto);
      if (!ref.mounted) return;
      state = state._copy(
        defaultFolder: null,
        setDefaultFolder: true,
        defaultFolderUnavailable: false,
      );
    }
  }

  /// Goes back to the saved default after a different folder was chosen.
  void useDefaultFolder() {
    final saved = state.defaultFolder;
    if (saved == null || state.defaultFolderUnavailable) return;
    state = state._copy(
      destination: _destinationFor(saved),
      clearError: true,
    );
  }

  Future<void> pickKeyfiles() async {
    state = state._copy(pickingKeyfiles: true, clearError: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        final existingUris = state.keyfiles.map((k) => k.uri).toSet();
        final newKeyfiles = List<KeyfileRef>.from(state.keyfiles);
        for (final k in picked) {
          if (existingUris.add(k.uri)) {
            newKeyfiles.add(k);
          }
        }
        state = state._copy(keyfiles: newKeyfiles, pickingKeyfiles: false);
      } else {
        state = state._copy(pickingKeyfiles: false);
      }
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(pickingKeyfiles: false, error: '$e');
      }
    }
  }

  void removeKeyfile(KeyfileRef keyfile) {
    final newKeyfiles = state.keyfiles.where((k) => k != keyfile).toList();
    state = state._copy(keyfiles: newKeyfiles);
  }

  /// [text] is what the text box holds, if it is open. [confirmation] is the
  /// repeated passphrase when encrypting with the passphrase hidden, else null.
  Future<SingleFileCryptoResult?> runCrypto({
    required String passphrase,
    required AppLocalizations l10n,
    String? confirmation,
    CryptoSourceItem? text,
  }) async {
    if (state.busy) return null;
    final decrypting = state.direction == CryptoDirection.decrypt;
    var textSource = text;
    if (textSource != null && textSource.textBytes!.isEmpty) {
      if (state.sources.isEmpty) {
        state = state._copy(error: l10n.cryptoEmptyTextError);
        return null;
      }
      textSource = null;
    }
    if (textSource != null && decrypting) {
      final armored = normalizeAgeArmor(utf8.decode(textSource.textBytes!, allowMalformed: true));
      if (armored == null) {
        state = state._copy(error: l10n.cryptoNotArmoredError);
        return null;
      }
      textSource = CryptoSourceItem.text(
        displayName: textSource.displayName,
        textBytes: utf8.encode(armored),
      );
    }
    final sources = [...state.sources, ?textSource];
    if (sources.isEmpty) {
      state = state._copy(error: l10n.noFileSelectedLabel);
      return null;
    }
    final show = decrypting && state.viewOnScreen && sources.length == 1;
    final dest = state.destination;
    if (!show && dest == null) {
      state = state._copy(error: l10n.noFolderSelectedLabel);
      return null;
    }
    // age has no keyfiles. Any picked for another format stay selected but are
    // not passed on.
    final ageEncrypt = !decrypting && state.cipher.isAge;
    if (ageEncrypt && passphrase.isEmpty) {
      state = state._copy(error: l10n.agePassphraseOnly);
      return null;
    }
    if (passphrase.isEmpty && state.keyfiles.isEmpty) {
      state = state._copy(error: l10n.passwordOrKeyfilesRequired);
      return null;
    }
    if (!decrypting && confirmation != null && confirmation != passphrase) {
      state = state._copy(error: l10n.passwordsDoNotMatch);
      return null;
    }

    state = state._copy(
      busy: true,
      clearError: true,
      currentIndex: 0,
      resetProgress: true,
      progressDone: 0,
      progressTotal: null,
    );

    final keyfilePaths = ageEncrypt
        ? const <String>[]
        : state.keyfiles.map((k) => k.uri).toList();
    if (show) {
      return _decryptToScreen(sources.single, passphrase, keyfilePaths, l10n);
    }
    final result = await ref.read(containerToolServiceProvider).runBatchFileCrypto(
      direction: state.direction,
      sources: sources,
      destination: dest!,
      cipher: state.cipher,
      passphrase: passphrase,
      keyfilePaths: keyfilePaths,
      deleteOriginal: state.deleteOriginal,
      onFileStart: (currentIndex, totalFiles) {
        if (!ref.mounted) return;
        state = state._copy(
          currentIndex: currentIndex,
          resetProgress: true,
          progressDone: 0,
          progressTotal: null,
        );
      },
      onFileProgress: (done, total) {
        if (!ref.mounted) return;
        state = state._copy(
          progressDone: done,
          progressTotal: total,
        );
      },
    );

    if (!ref.mounted) return null;

    if (result.abortReason == BatchCryptoAbortReason.notImplemented) {
      state = state._copy(
        busy: false,
        error: l10n.toolNotImplementedYetMessage,
      );
      return null;
    }
    if (result.abortReason == BatchCryptoAbortReason.authFailure) {
      state = state._copy(
        busy: false,
        error: l10n.incorrectPassword,
      );
      return null;
    }

    if (result.failedNames.isNotEmpty && result.succeeded == 0) {
      state = state._copy(
        busy: false,
        error: switch (result.failureCode) {
          'AGE_NOT_PASSPHRASE' => l10n.ageNotPassphraseError,
          'AGE_WORK_FACTOR' => l10n.ageWorkFactorError,
          _ => l10n.singleFileCryptoPartialFailureMessage(
            result.succeeded,
            result.totalFiles,
            result.failedNames.length,
          ),
        },
      );
      return null;
    }

    state = state._copy(busy: false);
    return SingleFileCryptoResult(
      succeeded: result.succeeded,
      totalFiles: result.totalFiles,
      failedCount: result.failedNames.length,
      originalsNotDeletedCount: result.originalsNotDeleted.length,
    );
  }

  Future<SingleFileCryptoResult?> _decryptToScreen(
    CryptoSourceItem source,
    String passphrase,
    List<String> keyfilePaths,
    AppLocalizations l10n,
  ) async {
    final name = decryptedFileName(source.displayName);
    try {
      final bytes = await ref.read(containerToolServiceProvider).decryptSourceToMemory(
        source: source,
        passphrase: passphrase,
        keyfilePaths: keyfilePaths,
        maxBytes: inMemoryViewLimit(name),
      );
      if (!ref.mounted) {
        bytes.fillRange(0, bytes.length, 0);
        return null;
      }
      state = state._copy(busy: false);
      return SingleFileCryptoResult(
        succeeded: 1,
        totalFiles: 1,
        failedCount: 0,
        plaintext: bytes,
        plaintextName: name,
      );
    } catch (e) {
      if (!ref.mounted) return null;
      state = state._copy(
        busy: false,
        error: switch (e is PlatformException ? e.code : null) {
          'AUTH_FAIL' => l10n.incorrectPassword,
          'AGE_NOT_PASSPHRASE' => l10n.ageNotPassphraseError,
          'AGE_WORK_FACTOR' => l10n.ageWorkFactorError,
          'TOO_LARGE' => l10n.cryptoViewTooLargeError,
          _ => l10n.decryptPromptFailed,
        },
      );
      return null;
    }
  }

  /// Encrypts the one selected file or the typed [text] to armored age text, for
  /// a QR code. Only that ciphertext passes through a temporary file: nothing is
  /// written to the destination and the original is kept. Null on failure, with
  /// [SingleFileCryptoState.error] saying why.
  Future<String?> makeQrCodeText({
    required String passphrase,
    required AppLocalizations l10n,
    String? confirmation,
    CryptoSourceItem? text,
  }) async {
    if (state.busy) return null;
    final sources = [
      ...state.sources,
      if (text != null && text.textBytes!.isNotEmpty) text,
    ];
    if (sources.length != 1) {
      if (sources.isEmpty) state = state._copy(error: l10n.cryptoEmptyTextError);
      return null;
    }
    if (passphrase.isEmpty) {
      state = state._copy(error: l10n.agePassphraseOnly);
      return null;
    }
    if (confirmation != null && confirmation != passphrase) {
      state = state._copy(error: l10n.passwordsDoNotMatch);
      return null;
    }
    state = state._copy(
      busy: true,
      clearError: true,
      currentIndex: 0,
      resetProgress: true,
      progressDone: 0,
      progressTotal: null,
    );
    Directory? directory;
    String? armored;
    String? failure;
    var tooLarge = false;
    try {
      // Spares extracting a large vault file only for the engine to refuse it.
      final source = sources.single;
      tooLarge = source.isText
          ? source.textBytes!.length > ageQrMaxBytes
          : source.isFromVault &&
              await ref.read(vaultFileIoApiProvider).getFileSize(source.container!, source.relativePath!) >
                  ageQrMaxBytes;
      if (!tooLarge) {
        directory = await Directory.systemTemp.createTemp('vx_age_qr_');
        final result = await ref.read(containerToolServiceProvider).runBatchFileCrypto(
          direction: CryptoDirection.encrypt,
          sources: [source],
          destination: CryptoDestination.external(displayName: '', externalPath: directory.path),
          cipher: StandaloneCipher.ageQr,
          passphrase: passphrase,
          keyfilePaths: const [],
          deleteOriginal: false,
        );
        if (result.succeeded == 1) {
          final output = await directory.list().where((e) => e is File).cast<File>().first;
          armored = await output.readAsString();
        } else {
          tooLarge = result.failureCode == 'QR_TOO_LARGE';
          failure = result.failureMessage;
        }
      }
    } catch (e) {
      failure = '$e';
    } finally {
      await directory?.delete(recursive: true);
    }
    if (!ref.mounted) return null;
    state = state._copy(
      busy: false,
      error: armored != null
          ? null
          : tooLarge
          ? l10n.qrBackupFailedError
          : l10n.saveFailedWithError(failure ?? ''),
    );
    return armored;
  }

  /// Adds the age file a scanned QR code carried as a file to decrypt. It is
  /// ciphertext, so a temporary copy of it gives nothing away.
  Future<void> addScannedBackup(String text, AppLocalizations l10n) async {
    if (!text.trimLeft().startsWith('-----BEGIN AGE ENCRYPTED FILE-----')) {
      state = state._copy(error: l10n.qrNotAgeError);
      return;
    }
    final directory = await Directory.systemTemp.createTemp('vx_age_scan_');
    _scanDirectories.add(directory);
    final file = await File(p.join(directory.path, 'paper-backup.age')).writeAsString(text);
    if (!ref.mounted) return;
    addSources([
      CryptoSourceItem.external(displayName: 'paper-backup.age', externalUri: Uri.file(file.path).toString()),
    ]);
    // What a paper backup holds is usually a short secret, to read rather than save.
    state = state._copy(viewOnScreen: true);
  }
}
