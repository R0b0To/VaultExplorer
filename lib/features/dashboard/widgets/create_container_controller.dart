import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_storage_api.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/validation_utils.dart';
import 'package:vaultexplorer/data/models/crypto_algorithms.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/vault_relocation_providers.dart';
import 'package:vaultexplorer/features/dashboard/widgets/container_wizard_shared.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'create_container_controller.g.dart';

class CreateContainerState {
  final int currentStep;
  final bool isFolderVault;
  final CreateFormat format;
  final String folderVaultFormat;
  final String sizeUnit;
  final String fileSystem;
  final int cipherId;
  final int hashId;
  final bool quickFormat;
  final bool enableHiddenVolume;
  final String hiddenSizeUnit;
  final String hiddenFileSystem;
  final int hiddenCipherId;
  final int hiddenHashId;
  final String gocryptfsCipher;
  final bool gocryptfsDeterministicNames;
  final String cryfsCipher;
  final int cryfsBlockSize;
  final String? folderVaultUri;
  final String? folderVaultDisplayName;
  final bool pickingFolderVault;
  final List<KeyfileRef> outerKeyfiles;
  final bool pickingOuterKeyfiles;
  final List<KeyfileRef> hiddenKeyfiles;
  final bool pickingHiddenKeyfiles;
  final bool loading;
  final String? error;
  // Defaults to true on Android (unlike UnlockState.remember, which defaults
  // false): unlocking an arbitrary picked file is often a one-off, but creating
  // a brand new container is almost always something you want to find again on
  // the dashboard afterwards. On desktop it starts off: remembering writes the
  // vault's path, label and format to disk, so it is something the person
  // chooses (see [CreateContainer.build]).
  final bool remember;

  /// Create the vault inside the app's private storage instead of at a location the user picks
  /// (Android only). A vault there is always remembered: there is no file manager to find it in later.
  final bool inAppStorage;

  const CreateContainerState({
    this.currentStep = 0,
    this.isFolderVault = false,
    this.format = CreateFormat.veracrypt,
    this.folderVaultFormat = 'cryptomator',
    this.sizeUnit = 'MB',
    this.fileSystem = 'FAT',
    this.cipherId = 0,
    this.hashId = 0,
    this.quickFormat = true,
    this.enableHiddenVolume = false,
    this.hiddenSizeUnit = 'MB',
    this.hiddenFileSystem = 'FAT',
    this.hiddenCipherId = 0,
    this.hiddenHashId = 0,
    this.gocryptfsCipher = 'aes-256-gcm',
    this.gocryptfsDeterministicNames = false,
    this.cryfsCipher = 'xchacha20-poly1305',
    this.cryfsBlockSize = 32 * 1024,
    this.folderVaultUri,
    this.folderVaultDisplayName,
    this.pickingFolderVault = false,
    this.outerKeyfiles = const [],
    this.pickingOuterKeyfiles = false,
    this.hiddenKeyfiles = const [],
    this.pickingHiddenKeyfiles = false,
    this.loading = false,
    this.error,
    this.remember = true,
    this.inAppStorage = false,
  });

  CreateContainerState _copy({
    int? currentStep,
    bool? isFolderVault,
    CreateFormat? format,
    String? folderVaultFormat,
    String? sizeUnit,
    String? fileSystem,
    int? cipherId,
    int? hashId,
    bool? quickFormat,
    bool? enableHiddenVolume,
    String? hiddenSizeUnit,
    String? hiddenFileSystem,
    int? hiddenCipherId,
    int? hiddenHashId,
    String? gocryptfsCipher,
    bool? gocryptfsDeterministicNames,
    String? cryfsCipher,
    int? cryfsBlockSize,
    String? folderVaultUri,
    bool clearFolderVaultUri = false,
    String? folderVaultDisplayName,
    bool clearFolderVaultDisplayName = false,
    bool? pickingFolderVault,
    List<KeyfileRef>? outerKeyfiles,
    bool? pickingOuterKeyfiles,
    List<KeyfileRef>? hiddenKeyfiles,
    bool? pickingHiddenKeyfiles,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? remember,
    bool? inAppStorage,
  }) => CreateContainerState(
    currentStep: currentStep ?? this.currentStep,
    isFolderVault: isFolderVault ?? this.isFolderVault,
    format: format ?? this.format,
    folderVaultFormat: folderVaultFormat ?? this.folderVaultFormat,
    sizeUnit: sizeUnit ?? this.sizeUnit,
    fileSystem: fileSystem ?? this.fileSystem,
    cipherId: cipherId ?? this.cipherId,
    hashId: hashId ?? this.hashId,
    quickFormat: quickFormat ?? this.quickFormat,
    enableHiddenVolume: enableHiddenVolume ?? this.enableHiddenVolume,
    hiddenSizeUnit: hiddenSizeUnit ?? this.hiddenSizeUnit,
    hiddenFileSystem: hiddenFileSystem ?? this.hiddenFileSystem,
    hiddenCipherId: hiddenCipherId ?? this.hiddenCipherId,
    hiddenHashId: hiddenHashId ?? this.hiddenHashId,
    gocryptfsCipher: gocryptfsCipher ?? this.gocryptfsCipher,
    gocryptfsDeterministicNames: gocryptfsDeterministicNames ?? this.gocryptfsDeterministicNames,
    cryfsCipher: cryfsCipher ?? this.cryfsCipher,
    cryfsBlockSize: cryfsBlockSize ?? this.cryfsBlockSize,
    folderVaultUri: clearFolderVaultUri ? null : (folderVaultUri ?? this.folderVaultUri),
    folderVaultDisplayName: clearFolderVaultDisplayName ? null : (folderVaultDisplayName ?? this.folderVaultDisplayName),
    pickingFolderVault: pickingFolderVault ?? this.pickingFolderVault,
    outerKeyfiles: outerKeyfiles ?? this.outerKeyfiles,
    pickingOuterKeyfiles: pickingOuterKeyfiles ?? this.pickingOuterKeyfiles,
    hiddenKeyfiles: hiddenKeyfiles ?? this.hiddenKeyfiles,
    pickingHiddenKeyfiles: pickingHiddenKeyfiles ?? this.pickingHiddenKeyfiles,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    remember: remember ?? this.remember,
    inAppStorage: inAppStorage ?? this.inAppStorage,
  );
}

@riverpod
class CreateContainer extends _$CreateContainer {
  @override
  CreateContainerState build() =>
      CreateContainerState(remember: !(Platform.isWindows || Platform.isLinux));

  void setCurrentStep(int step) => state = state._copy(currentStep: step);

  void setVaultKind(bool folderVault) =>
      state = state._copy(isFolderVault: folderVault, clearError: true);

  void setRemember(bool val) => state = state._copy(remember: val);

  /// Switching location drops any folder picked for the other mode.
  void setInAppStorage(bool inApp) => state = state._copy(
    inAppStorage: inApp,
    clearFolderVaultUri: true,
    clearFolderVaultDisplayName: true,
    clearError: true,
  );

  void setFormat(CreateFormat format) {
    final defaultFs = (format == CreateFormat.luks1 || format == CreateFormat.luks2) ? 'ext4' : 'FAT';
    final resolved = resolveCipherHashForFormat(
      format,
      currentCipherId: state.cipherId,
      currentHashId: state.hashId,
    );

    state = state._copy(
      format: format,
      fileSystem: defaultFs,
      cipherId: resolved.cipherId,
      hashId: resolved.hashId,
      hiddenFileSystem: 'FAT',
    );
  }

  void setFolderVaultFormat(String format) {
    state = state._copy(
      folderVaultFormat: format,
      clearFolderVaultUri: true,
      clearFolderVaultDisplayName: true,
      clearError: true,
    );
  }

  void setSizeUnit(String unit) => state = state._copy(sizeUnit: unit);

  void setFileSystem(String fs) => state = state._copy(fileSystem: fs);

  void setCipherId(int cipherId) => state = state._copy(cipherId: cipherId);

  void setHashId(int hashId) => state = state._copy(hashId: hashId);

  void setQuickFormat(bool val) => state = state._copy(quickFormat: val);

  void setEnableHiddenVolume(bool val) => state = state._copy(enableHiddenVolume: val);

  void setHiddenSizeUnit(String unit) => state = state._copy(hiddenSizeUnit: unit);

  void setHiddenFileSystem(String fs) => state = state._copy(hiddenFileSystem: fs);

  void setHiddenCipherId(int cipherId) => state = state._copy(hiddenCipherId: cipherId);

  void setHiddenHashId(int hashId) => state = state._copy(hiddenHashId: hashId);

  void setGocryptfsCipher(String cipher) => state = state._copy(gocryptfsCipher: cipher);

  void setGocryptfsDeterministicNames(bool deterministic) =>
      state = state._copy(gocryptfsDeterministicNames: deterministic);

  void setCryfsCipher(String cipher) => state = state._copy(cryfsCipher: cipher);

  void setCryfsBlockSize(int blockSize) => state = state._copy(cryfsBlockSize: blockSize);

  void clearFolderVaultLocation() {
    state = state._copy(
      clearFolderVaultUri: true,
      clearFolderVaultDisplayName: true,
    );
  }

  Future<void> pickFolderVaultLocation(AppLocalizations l10n) async {
    state = state._copy(pickingFolderVault: true, clearError: true);
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    try {
      final result = state.folderVaultFormat == 'cryptomator'
          ? await lifecycle.pickCryptomatorVault()
          : state.folderVaultFormat == 'gocryptfs'
              ? await lifecycle.pickGocryptfsVault()
              : await lifecycle.pickCryfsVault();
      if (result != null && ref.mounted) {
        state = state._copy(
          folderVaultUri: result.uri,
          folderVaultDisplayName: result.displayName,
        );
      }
    } catch (e) {
      if (ref.mounted) state = state._copy(error: l10n.folderPickerFailed('$e'));
    } finally {
      if (ref.mounted) state = state._copy(pickingFolderVault: false);
    }
  }

  Future<void> pickOuterKeyfiles() async {
    state = state._copy(pickingOuterKeyfiles: true, clearError: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        state = state._copy(
          outerKeyfiles: mergeKeyfilesByUri(state.outerKeyfiles, picked),
          pickingOuterKeyfiles: false,
        );
      } else {
        state = state._copy(pickingOuterKeyfiles: false);
      }
    } catch (_) {
      if (ref.mounted) state = state._copy(pickingOuterKeyfiles: false);
    }
  }

  void removeOuterKeyfile(KeyfileRef keyfile) {
    state = state._copy(outerKeyfiles: removeKeyfileByValue(state.outerKeyfiles, keyfile));
  }

  Future<void> pickHiddenKeyfiles() async {
    state = state._copy(pickingHiddenKeyfiles: true, clearError: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        state = state._copy(
          hiddenKeyfiles: mergeKeyfilesByUri(state.hiddenKeyfiles, picked),
          pickingHiddenKeyfiles: false,
        );
      } else {
        state = state._copy(pickingHiddenKeyfiles: false);
      }
    } catch (_) {
      if (ref.mounted) state = state._copy(pickingHiddenKeyfiles: false);
    }
  }

  void removeHiddenKeyfile(KeyfileRef keyfile) {
    state = state._copy(hiddenKeyfiles: removeKeyfileByValue(state.hiddenKeyfiles, keyfile));
  }

  /// [userEntropy]: bytes from the wizard's "Add randomness" step (see
  /// `EntropyPool.takeBytes`); null/empty means the OS generator alone. The
  /// caller owns the array and should wipe it once this returns.
  Future<bool> createFolderVault({
    required String password,
    required String confirmPassword,
    required AppLocalizations l10n,
    Uint8List? userEntropy,
    String appStorageName = '',
  }) async {
    final inApp = state.inAppStorage;
    final appName = appStorageName.trim();
    if (inApp) {
      if (appName.isEmpty) {
        state = state._copy(error: l10n.vaultNameRequired);
        return false;
      }
    } else if (state.folderVaultUri == null) {
      state = state._copy(error: l10n.selectEmptyDestinationFolderFirst);
      return false;
    }
    if (password.isEmpty) {
      state = state._copy(error: l10n.passwordRequired);
      return false;
    }
    if (password != confirmPassword) {
      state = state._copy(error: l10n.passwordsDoNotMatch);
      return false;
    }

    state = state._copy(loading: true, clearError: true);
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    // Held up front: a vault in app storage must be recorded even if this notifier is disposed
    // (the sheet dismissed) while it is being created, or it would exist with no way to reach it.
    final repository = ref.read(containerRepositoryProvider);
    final storage = ref.read(vaultStorageApiProvider);
    final folderVaultFormat = state.folderVaultFormat;

    try {
      String? vaultUri = state.folderVaultUri;
      final bool success;
      if (inApp) {
        vaultUri = await storage.createAppStorageFolderVault(
          format: folderVaultFormat,
          displayName: appName,
          password: password,
          cipher: folderVaultFormat == 'gocryptfs'
              ? state.gocryptfsCipher
              : folderVaultFormat == 'cryfs'
                  ? state.cryfsCipher
                  : '',
          userEntropy: userEntropy,
          deterministicNames: state.gocryptfsDeterministicNames,
          blockSize: state.cryfsBlockSize,
        );
        success = vaultUri != null;
      } else {
        success = folderVaultFormat == 'cryptomator'
            ? await lifecycle.createCryptomatorVault(
                state.folderVaultUri!,
                password,
                userEntropy: userEntropy,
              )
            : folderVaultFormat == 'gocryptfs'
                ? await lifecycle.createGocryptfsVault(
                    state.folderVaultUri!,
                    password,
                    cipher: state.gocryptfsCipher,
                    userEntropy: userEntropy,
                    deterministicNames: state.gocryptfsDeterministicNames,
                  )
                : await lifecycle.createCryfsVault(
                    state.folderVaultUri!,
                    password,
                    cipher: state.cryfsCipher,
                    blockSize: state.cryfsBlockSize,
                    userEntropy: userEntropy,
                  );
      }

      if (!ref.mounted && !inApp) return false;
      if (success) {
        final createdUri = vaultUri!;
        if (inApp || state.remember) {
          try {
            await repository.save(ContainerRecord(
                  uri: createdUri,
                  label: inApp ? appName : (state.folderVaultDisplayName ?? createdUri),
                  rememberPassword: false,
                  unlockMethod: ContainerUnlockMethod.password,
                  containerFormat: folderVaultFormat,
                ));
          } catch (_) {
            // Never leave a vault in app storage that the list does not know about.
            if (inApp) await _discardAppStorageVault(storage, createdUri);
            rethrow;
          }
        }
        if (!ref.mounted) return true;
        state = state._copy(loading: false);
        return true;
      } else {
        if (ref.mounted) {
          state = state._copy(loading: false, error: l10n.vaultCreationFailedEmptyFolder);
        }
        return false;
      }
    } on PlatformException catch (e) {
      if (ref.mounted) {
        state = state._copy(loading: false, error: e.message ?? l10n.unknownErrorOccurred);
      }
      return false;
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(loading: false, error: '$e');
      }
      return false;
    }
  }

  /// [userEntropy]: see [createFolderVault].
  Future<bool> createContainerFile({
    required String nameText,
    required String sizeText,
    required String passwordText,
    required String confirmPasswordText,
    required String pimText,
    required String hiddenPasswordText,
    required String hiddenConfirmPasswordText,
    required String hiddenPimText,
    required String hiddenSizeText,
    required AppLocalizations l10n,
    Uint8List? userEntropy,
  }) async {
    if (nameText.isEmpty) {
      state = state._copy(error: l10n.containerNameRequired);
      return false;
    }
    final sizeVal = double.tryParse(sizeText);
    if (sizeVal == null || sizeVal <= 0) {
      state = state._copy(error: l10n.enterValidSizeGreaterThanZero);
      return false;
    }
    if (passwordText.isEmpty && state.outerKeyfiles.isEmpty) {
      state = state._copy(error: l10n.passwordOrKeyfileRequired);
      return false;
    }
    if (passwordText.isNotEmpty && passwordText != confirmPasswordText) {
      state = state._copy(error: l10n.standardVolumePasswordsDoNotMatch);
      return false;
    }
    if (state.enableHiddenVolume && state.format == CreateFormat.veracrypt) {
      if (hiddenPasswordText.isNotEmpty && hiddenPasswordText != hiddenConfirmPasswordText) {
        state = state._copy(error: l10n.hiddenVolumePasswordsDoNotMatch);
        return false;
      }
    }

    state = state._copy(loading: true, clearError: true);

    try {
      final multiplier = state.sizeUnit == 'GB' ? 1024 * 1024 * 1024 : 1024 * 1024;
      final sizeBytes = (sizeVal * multiplier).round();
      int hiddenSizeBytes = 0;

      if (state.enableHiddenVolume && state.format == CreateFormat.veracrypt) {
        // Shared with UsbCreateContainerController and both wizard sheets'
        // live validation preview -- see container_wizard_shared.dart.
        // sizeText was already confirmed to parse to a valid positive
        // value above, so a null return here would mean this re-parse and
        // the one above disagreed; treat that defensively as invalid
        // rather than assuming success.
        final validation = computeHiddenVolumeValidation(
          sizeText: sizeText,
          sizeUnit: state.sizeUnit,
          pimText: pimText,
          hiddenPimText: hiddenPimText,
          hiddenSizeText: hiddenSizeText,
          hiddenSizeUnit: state.hiddenSizeUnit,
          outerPassword: passwordText,
          hiddenPassword: hiddenPasswordText,
          hasHiddenKeyfiles: state.hiddenKeyfiles.isNotEmpty,
          outerKeyfileUris: state.outerKeyfiles.map((k) => k.uri).toSet(),
          hiddenKeyfileUris: state.hiddenKeyfiles.map((k) => k.uri).toSet(),
          l10n: l10n,
        );

        if (validation == null || !validation.isValid) {
          state = state._copy(
            loading: false,
            error: validation?.error ?? l10n.enterValidSizeGreaterThanZero,
          );
          return false;
        }
        hiddenSizeBytes = validation.hiddenSizeBytes!;
      }

      final pim = clampPim(pimText.isEmpty ? 0 : int.tryParse(pimText) ?? 0);
      // Both take identical arguments; only where the file goes differs (a picked document, or app storage).
      final inApp = state.inAppStorage;
      final repository = ref.read(containerRepositoryProvider);
      final storage = ref.read(vaultStorageApiProvider);
      final createFn = inApp
          ? storage.createAppStorageContainer
          : ref.read(vaultLifecycleApiProvider).createContainer;
      final result = await createFn(
        displayName: nameText,
        sizeBytes: sizeBytes,
        password: passwordText,
        pim: pim,
        fileSystem: state.fileSystem.toLowerCase(),
        containerFormat: state.format.id,
        cipherId: state.cipherId,
        hashId: state.hashId,
        keyfilePaths: state.outerKeyfiles.map((k) => k.uri).toList(),
        quickFormat: state.quickFormat,
        createHiddenVolume: state.enableHiddenVolume && state.format == CreateFormat.veracrypt,
        hiddenPassword: hiddenPasswordText,
        hiddenFileSystem: state.hiddenFileSystem.toLowerCase(),
        hiddenSizeBytes: hiddenSizeBytes,
        hiddenKeyfilePaths: state.hiddenKeyfiles.map((k) => k.uri).toList(),
        hiddenPim: state.enableHiddenVolume
            ? clampPim(hiddenPimText.isEmpty ? 0 : int.tryParse(hiddenPimText) ?? 0)
            : 0,
        hiddenCipherId: state.enableHiddenVolume ? state.hiddenCipherId : 255,
        hiddenHashId: state.enableHiddenVolume ? state.hiddenHashId : 255,
        userEntropy: userEntropy,
      );

      if (!ref.mounted && !inApp) return false;
      if (result.success) {
        if ((inApp || state.remember) && result.uri != null) {
          try {
            await repository.save(ContainerRecord(
                  uri: result.uri!,
                  label: nameText,
                  rememberPassword: false,
                  unlockMethod: ContainerUnlockMethod.password,
                  cipherId: state.cipherId,
                  hashId: state.hashId,
                  containerFormat: state.format.name,
                  keyfiles: state.outerKeyfiles
                      .map((k) => {'uri': k.uri, 'name': k.displayName})
                      .toList(),
                ));
          } catch (_) {
            // Never leave a vault in app storage that the list does not know about.
            if (inApp) await _discardAppStorageVault(storage, result.uri!);
            rethrow;
          }
        }
        if (!ref.mounted) return true;
        state = state._copy(loading: false);
        return true;
      } else {
        if (ref.mounted) {
          state = state._copy(loading: false, error: l10n.containerCreationCancelledOrFailed);
        }
        return false;
      }
    } on PlatformException catch (e) {
      if (ref.mounted) {
        if (e.code == 'INSUFFICIENT_SPACE') {
          final details = e.details;
          final needed = details is Map ? details['neededBytes'] as int? : null;
          final available = details is Map ? details['availableBytes'] as int? : null;
          state = state._copy(
            loading: false,
            error: (needed != null && available != null)
                ? l10n.insufficientSpaceForContainer(formatBytes(needed), formatBytes(available))
                : e.message ?? l10n.unknownErrorOccurred,
          );
        } else {
          state = state._copy(loading: false, error: e.message ?? l10n.unknownErrorOccurred);
        }
      }
      return false;
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(loading: false, error: '$e');
      }
      return false;
    }
  }

  /// Removes a vault just created in app storage whose record could not be saved.
  Future<void> _discardAppStorageVault(VaultStorageApi storage, String uri) async {
    try {
      await storage.deleteAppStorageVault(uri);
    } catch (_) {
      // Best effort: the original failure is what gets reported.
    }
  }
}
