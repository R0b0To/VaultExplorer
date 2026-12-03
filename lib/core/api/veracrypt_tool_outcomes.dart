// What the Volume tools screen (expand a container, grow its file system, add a hidden volume to an existing one) is
// told when the engine answers with a number.
//
// The native layer answers every one of these calls with a plain outcome code (ve_engine.h, "container tools"): 0 is
// success, anything else is a refusal. Android's JNI bridge and the desktop FFI engine return the SAME codes, and both
// platform channels pass them on untouched as `outcome` in the success map; `VeraCryptToolsApi` turns them into the
// error code and the user-readable message here. This table used to be written twice (VeraCryptToolsHandlers.kt and
// desktop_volume_tools.dart); it lives only here now.
//
// Success maps on the channel (both platforms):
//   expand* / grow*FileSystem:     {outcome, fsStatus, fsKind}   fsStatus: FsGrowStatus (fs_grow.h), -1 = not run
//   analyzeHiddenVolumeHost:       {outcome, fsKind, clusterSize, maxHiddenBytes}
//   createHiddenVolumeInExisting:  {outcome}
// A PlatformException is still how a call that never reached the engine fails (INVALID_ARGS, IO_ERROR).

/// Which container format an expand / grow call targets. The index is the `kind` the desktop worker op takes, so the
/// order is part of the engine contract.
enum VolumeToolKind { veracrypt, luks, bitlocker }

/// The error code and message of a refused call.
typedef VolumeToolFailure = ({String code, String message});

/// An answer the channel gave when the engine never produced a code: the call counts as an I/O error.
const int volumeToolIoOutcome = 4;

/// The failure for a non-zero expand / grow outcome.
VolumeToolFailure expandFailure(VolumeToolKind kind, int outcome) {
  final bitlocker = kind == VolumeToolKind.bitlocker;
  switch (outcome) {
    case 1:
      return (code: 'PASSWORD_INCORRECT', message: 'Incorrect password');
    case 2:
      return (
        code: 'NOT_EXPANDABLE',
        message: switch (kind) {
          VolumeToolKind.bitlocker =>
            "This BitLocker volume can't be expanded. It must be a fully encrypted Windows 7 or later volume in the classic layout (not BitLocker To Go, and not the encrypt-on-write / used-space-only layout) that fits inside its file.",
          VolumeToolKind.luks => 'This LUKS container uses an unsupported segment layout or inconsistent metadata.',
          VolumeToolKind.veracrypt => 'Only a standard volume that fills its container can be expanded.',
        },
      );
    case 3:
      return (code: 'NOT_LARGER', message: 'The new size must be larger than the current size.');
    case 5:
      return (code: 'KEYFILE_ERROR', message: 'A keyfile could not be read.');
    case 6:
      return (code: 'NOT_LUKS', message: 'The selected file is not a LUKS container.');
    case 7:
      return (
        code: 'INVALID_HEADER',
        message: bitlocker
            ? 'The BitLocker metadata is damaged, failed verification or uses an unsupported layout, so nothing was changed.'
            : 'The LUKS header is damaged or unsupported.',
      );
    case 8:
      return (
        code: 'CONTAINER_IN_USE',
        message: 'Close the unlocked volume before expanding or growing its file system.',
      );
    case 9:
      return (
        code: 'NOT_BITLOCKER',
        message:
            'No BitLocker volume was found. The file must be a raw BitLocker volume, or a fixed/dynamic VHD or VHDX with a BitLocker partition (or a BitLocker volume that fills the whole virtual disk).',
      );
    case 10:
      return (
        code: 'DISK_UNSUPPORTED',
        message:
            "This virtual disk can't be grown in place: differencing disks, VHDX files with a pending log, 4096-byte logical sectors, or a disk whose allocation table has no room for the added space are not supported. Nothing was changed.",
      );
    case 11:
      return (
        code: 'PARTITION_UNSUPPORTED',
        message:
            "The BitLocker partition can't be grown: it must be the last partition of an MBR or GPT disk (no extended partitions). Nothing was changed.",
      );
    default:
      return (
        code: 'IO_ERROR',
        message: bitlocker
            ? 'Could not complete the volume operation (code $outcome). If the container was already expanded, use "Grow file system only" to finish.'
            : 'Could not complete the volume operation (code $outcome)',
      );
  }
}

/// The failure for a non-zero hidden-volume outcome (analyze and create share one table).
VolumeToolFailure hiddenFailure(int outcome) => switch (outcome) {
      1 => (code: 'PASSWORD_INCORRECT', message: 'Incorrect password'),
      2 => (
          code: 'UNSUPPORTED_FS',
          message: "The outer volume's file system must be FAT, exFAT or NTFS to host a hidden volume.",
        ),
      3 => (
          code: 'NO_SPACE',
          message: 'There is not enough free space at the end of the outer volume for a hidden volume of that size.',
        ),
      5 => (code: 'KEYFILE_ERROR', message: 'A keyfile could not be read.'),
      6 => (
          code: 'INVALID_VOLUME',
          message:
              'Only a standard volume that fills its container can host a hidden volume, and the hidden password must differ from the outer one.',
        ),
      _ => (code: 'IO_ERROR', message: 'Operation failed (code $outcome)'),
    };

/// The name of the file system kind code the native side reports (fsKindCode in container_lifecycle_bridge.cpp and
/// ve_tools.cpp): "NTFS", "ext4", ... or empty when it was not recognised.
String fileSystemKindName(int kind) => switch (kind) {
      1 => 'FAT12',
      2 => 'FAT16',
      3 => 'FAT32',
      4 => 'exFAT',
      5 => 'NTFS',
      6 => 'ext2',
      7 => 'ext3',
      8 => 'ext4',
      _ => '',
    };
