import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';

import 'camera_vault_service.dart';
import 'vault_audio_recorder_controller.dart';

const String _tag = 'AudioPartSave';

/// How [saveAudioPart] ended.
enum AudioPartSaveResult {
  /// In the vault; the plaintext temp file has been wiped.
  saved,

  /// The vault has no room for it. The temp file is left in place.
  notEnoughSpace,

  /// The write failed. Nothing is left under the destination name, and the
  /// temp file is left in place so the caller can retry.
  failed,
}

/// Writes one finished recording (or one part of a segmented one) from its
/// plaintext temp file at [path] into the vault under [name], and wipes the
/// temp file once the write is final.
///
/// Used by the audio capture screen for the parts of a segmented recording and
/// by `BackgroundAudioRecording` for everything it saves, so a recording ends
/// up in the vault the same way whether or not its screen is still open.
///
/// Never throws.
Future<AudioPartSaveResult> saveAudioPart({
  required MountedContainer container,
  required CameraVaultService vaultService,
  required VaultFileIoApi fileIo,
  required VaultAudioRecorderController recorder,
  required String path,
  required String name,
}) async {
  final bytes = await vaultService.localFileSize(path);
  if (bytes != null && !await vaultService.hasEnoughSpaceFor(bytes)) {
    return AudioPartSaveResult.notEnoughSpace;
  }
  final virtualPath = vaultService.buildVirtualPath(name);
  try {
    final ok = container.isLocalStorage
        ? await fileIo.writeFileFromLocalPath(container, virtualPath, path)
        : await recorder.saveToVault(
            path: path,
            volId: container.volId,
            virtualPath: virtualPath,
          );
    if (!ok || !await vaultService.finalizeVaultWrite(virtualPath)) {
      await vaultService.deleteFile(virtualPath);
      return AudioPartSaveResult.failed;
    }
  } catch (e) {
    VeLog.w(_tag, 'saving an audio file failed', e);
    await vaultService.deleteFile(virtualPath);
    return AudioPartSaveResult.failed;
  }
  await recorder.discard(path);
  return AudioPartSaveResult.saved;
}
