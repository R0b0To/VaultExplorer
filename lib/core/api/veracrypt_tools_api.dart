import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/veracrypt_tool_outcomes.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

/// A failure of a VeraCrypt volume tool; [message] is already user-readable (it comes from the native layer).
class VeraCryptToolsException implements Exception {
  const VeraCryptToolsException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Free space at the end of a standard volume, as measured for a hidden volume.
typedef HiddenHostInfo = ({int fsKind, int clusterSize, int maxHiddenBytes});

/// Size of a container file and free space on the storage that holds it ([freeBytes] is null when unknown).
typedef ContainerSizeInfo = ({int sizeBytes, int? freeBytes});

/// What happened to the file system inside a volume after an expand / grow request.
enum FileSystemGrowResult {
  grown,
  alreadyFills,
  unsupported,
  needsCheck,
  busy,
  failed,
  notRun;

  /// The engine's `FsGrowStatus` (fs_grow.h); -1, or a code this build does not know, means the step was not run.
  static FileSystemGrowResult fromCode(int code) => switch (code) {
        0 => grown,
        1 => alreadyFills,
        2 => unsupported,
        3 => needsCheck,
        4 => busy,
        5 => failed,
        _ => notRun,
      };
}

class FileSystemGrowInfo {
  const FileSystemGrowInfo(this.result, this.fileSystemName);

  /// The success map of an expand / grow call: `{outcome, fsStatus, fsKind}` (see veracrypt_tool_outcomes.dart).
  /// A non-zero outcome is the engine refusing the call and is thrown as the error the screen shows.
  factory FileSystemGrowInfo.fromChannel(VolumeToolKind kind, Map<Object?, Object?>? raw) {
    final outcome = (raw?['outcome'] as num?)?.toInt() ?? volumeToolIoOutcome;
    if (outcome != 0) {
      final failure = expandFailure(kind, outcome);
      throw VeraCryptToolsException(failure.code, failure.message);
    }
    return FileSystemGrowInfo(
      FileSystemGrowResult.fromCode((raw?['fsStatus'] as num?)?.toInt() ?? -1),
      fileSystemKindName((raw?['fsKind'] as num?)?.toInt() ?? 0),
    );
  }

  final FileSystemGrowResult result;

  /// "NTFS", "ext4", "exFAT", ... or empty when the file system wasn't recognised.
  final String fileSystemName;
}

/// Desktop-VeraCrypt volume operations on an existing container: volume expansion and
/// creating a hidden volume inside an existing standard volume ("direct mode").
class VeraCryptToolsApi {
  const VeraCryptToolsApi(this._channel);

  final MethodChannel _channel;

  Future<({String uri, String displayName})?> pickContainer() async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.pickContainer);
    if (raw == null) return null;
    return (uri: raw['uri'] as String, displayName: raw['displayName'] as String);
  }

  Future<List<KeyfileRef>> pickKeyfiles() async {
    final raw = await _channel.invokeMethod<List<Object?>>(ChannelMethods.pickKeyfiles);
    if (raw == null) return [];
    return raw
        .cast<Map<Object?, Object?>>()
        .map((m) => (uri: m['uri'] as String, displayName: m['displayName'] as String))
        .toList();
  }

  /// Current size of the container file at [uri] and the free space on the storage holding it.
  Future<ContainerSizeInfo> getContainerSizeInfo(String uri) async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(ChannelMethods.getContainerSizeInfo, {'uri': uri});
      return (
        sizeBytes: (raw?['sizeBytes'] as num?)?.toInt() ?? 0,
        freeBytes: (raw?['freeBytes'] as num?)?.toInt(),
      );
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Grows a standard VeraCrypt file container to [newSizeBytes] and, with [growFileSystem], the file system inside
  /// into the added space (NTFS and ext2/3/4; FAT/exFAT can't be grown in place). The container is expanded even when
  /// the file system step reports anything but [FileSystemGrowResult.grown].
  Future<FileSystemGrowInfo> expandContainer({
    required String uri,
    String password = '',
    int pim = 0,
    int cipherId = 255,
    int hashId = 255,
    List<String> keyfilePaths = const [],
    required int newSizeBytes,
    bool initFreeSpace = true,
    bool growFileSystem = true,
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.expandVeraCryptContainer, {
        'uri': uri,
        'password': password,
        'pim': pim,
        'cipherId': cipherId,
        'hashId': hashId,
        'keyfilePaths': keyfilePaths,
        'newSizeBytes': newSizeBytes,
        'initFreeSpace': initFreeSpace,
        'growFileSystem': growFileSystem,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.veracrypt, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Expands a LUKS1/LUKS2 file container. LUKS keyfiles replace the typed password,
  /// matching cryptsetup semantics. Fixed-size LUKS2 metadata is updated in both copies.
  Future<FileSystemGrowInfo> expandLuksContainer({
    required String uri,
    String password = '',
    List<String> keyfilePaths = const [],
    required int newSizeBytes,
    bool initFreeSpace = true,
    bool growFileSystem = true,
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.expandLuksContainer, {
        'uri': uri,
        'password': password,
        'keyfilePaths': keyfilePaths,
        'newSizeBytes': newSizeBytes,
        'initFreeSpace': initFreeSpace,
        'growFileSystem': growFileSystem,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.luks, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Grows only the file system of a standard volume that was expanded earlier, into the space it doesn't use yet.
  Future<FileSystemGrowInfo> growFileSystem({
    required String uri,
    String password = '',
    int pim = 0,
    int cipherId = 255,
    int hashId = 255,
    List<String> keyfilePaths = const [],
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.growVeraCryptFileSystem, {
        'uri': uri,
        'password': password,
        'pim': pim,
        'cipherId': cipherId,
        'hashId': hashId,
        'keyfilePaths': keyfilePaths,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.veracrypt, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Re-runs only the LUKS file-system grow step. Fixed-size LUKS2 uses its declared segment size.
  Future<FileSystemGrowInfo> growLuksFileSystem({
    required String uri,
    String password = '',
    List<String> keyfilePaths = const [],
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.growLuksFileSystem, {
        'uri': uri,
        'password': password,
        'keyfilePaths': keyfilePaths,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.luks, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Expands a raw single-volume BitLocker file container: the FVE metadata is rewritten and re-sealed so the
  /// encrypted volume covers the added space, then NTFS is grown into it. [password] is a password or a 48-digit
  /// recovery key. Works on raw BitLocker volume files and on fixed/dynamic VHD or VHDX disk images (for those, [newSizeBytes] is the new virtual disk size). Fails with NOT_BITLOCKER when no BitLocker volume is found, NOT_EXPANDABLE for BitLocker To Go or
  /// volumes that are not fully encrypted.
  Future<FileSystemGrowInfo> expandBitLockerContainer({
    required String uri,
    required String password,
    required int newSizeBytes,
    bool initFreeSpace = false,
    bool growFileSystem = true,
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.expandBitLockerContainer, {
        'uri': uri,
        'password': password,
        'newSizeBytes': newSizeBytes,
        'initFreeSpace': initFreeSpace,
        'growFileSystem': growFileSystem,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.bitlocker, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Re-runs only the NTFS grow step of a BitLocker volume whose metadata already records the larger size.
  Future<FileSystemGrowInfo> growBitLockerFileSystem({
    required String uri,
    required String password,
  }) async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(ChannelMethods.growBitLockerFileSystem, {
        'uri': uri,
        'password': password,
      });
      return FileSystemGrowInfo.fromChannel(VolumeToolKind.bitlocker, raw);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Reads the outer volume's cluster map and returns the largest hidden volume that fits at its end.
  Future<HiddenHostInfo> analyzeHiddenHost({
    required String uri,
    String password = '',
    int pim = 0,
    int cipherId = 255,
    int hashId = 255,
    List<String> keyfilePaths = const [],
  }) async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(ChannelMethods.analyzeHiddenVolumeHost, {
        'uri': uri,
        'password': password,
        'pim': pim,
        'cipherId': cipherId,
        'hashId': hashId,
        'keyfilePaths': keyfilePaths,
      });
      _throwIfRefused(raw, hiddenFailure);
      return (
        fsKind: (raw?['fsKind'] as num?)?.toInt() ?? 0,
        clusterSize: (raw?['clusterSize'] as num?)?.toInt() ?? 0,
        maxHiddenBytes: (raw?['maxHiddenBytes'] as num?)?.toInt() ?? 0,
      );
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Adds a hidden volume of [hiddenSizeBytes] to the existing standard volume at [uri].
  Future<void> createHiddenInExisting({
    required String uri,
    String outerPassword = '',
    int outerPim = 0,
    int outerCipherId = 255,
    int outerHashId = 255,
    List<String> outerKeyfilePaths = const [],
    required String hiddenPassword,
    int hiddenPim = 0,
    String hiddenFileSystem = 'exFAT',
    required int hiddenSizeBytes,
    int hiddenCipherId = 0,
    int hiddenHashId = 0,
    List<String> hiddenKeyfilePaths = const [],
    bool quickFormat = false,
  }) async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(ChannelMethods.createHiddenVolumeInExisting, {
        'uri': uri,
        'outerPassword': outerPassword,
        'outerPim': outerPim,
        'outerCipherId': outerCipherId,
        'outerHashId': outerHashId,
        'outerKeyfilePaths': outerKeyfilePaths,
        'hiddenPassword': hiddenPassword,
        'hiddenPim': hiddenPim,
        'hiddenFileSystem': hiddenFileSystem,
        'hiddenSizeBytes': hiddenSizeBytes,
        'hiddenCipherId': hiddenCipherId,
        'hiddenHashId': hiddenHashId,
        'hiddenKeyfilePaths': hiddenKeyfilePaths,
        'quickFormat': quickFormat,
      });
      _throwIfRefused(raw, hiddenFailure);
    } on PlatformException catch (e) {
      throw VeraCryptToolsException(e.code, e.message ?? e.code);
    }
  }

  /// Throws the error for a non-zero `outcome` in a hidden-volume call's success map; a missing map or outcome counts
  /// as an I/O error, so an answer that never came from the engine is never read as success.
  static void _throwIfRefused(Map<Object?, Object?>? raw, VolumeToolFailure Function(int outcome) failureFor) {
    final outcome = (raw?['outcome'] as num?)?.toInt() ?? volumeToolIoOutcome;
    if (outcome == 0) return;
    final failure = failureFor(outcome);
    throw VeraCryptToolsException(failure.code, failure.message);
  }
}
