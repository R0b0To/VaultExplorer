import 'dart:typed_data';

import 'dart:developer' as developer;

import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/core/models/crypto_algorithms.dart';

typedef KeyfileRef = ({String uri, String displayName});

/// Merges [picked] into [existing], skipping any entry whose [KeyfileRef.uri]
/// is already present. Used by every "pick keyfiles/carriers" flow (the
/// unlock and container-creation controllers alike) -- the merge-by-uri
/// semantics are identical regardless of what the picked files represent.
List<KeyfileRef> mergeKeyfilesByUri(
  List<KeyfileRef> existing,
  List<KeyfileRef> picked,
) {
  final seenUris = existing.map((k) => k.uri).toSet();
  final merged = List<KeyfileRef>.from(existing);
  for (final k in picked) {
    if (seenUris.add(k.uri)) merged.add(k);
  }
  return merged;
}

/// Removes a single entry by value equality. Used by every "remove
/// keyfile" action. (Composite's carrier removal is index-based instead,
/// since carrier order is meaningful, and is intentionally left as its own
/// implementation rather than forced through this helper.)
List<KeyfileRef> removeKeyfileByValue(
  List<KeyfileRef> keyfiles,
  KeyfileRef toRemove,
) => keyfiles.where((k) => k != toRemove).toList();

/// What a Cryptomator vault folder looks like from its files alone, without the password (see
/// `VaultLifecycleApi.probeCryptomatorVault`). Only [legacy7] may be offered the format upgrade;
/// [configMissing] is the "vault.cryptomator has not synced yet" case and must never be upgraded.
enum CryptomatorVaultFormat {
  /// Not a readable Cryptomator vault, or the folder could not be read right now.
  unknown,

  /// Format 7: a version-7 key file and no vault.cryptomator. Migratable.
  legacy7,

  /// vault.cryptomator exists: nothing to upgrade.
  current,

  /// No vault.cryptomator, but the key file says format 8 or newer (config not synced yet).
  configMissing,

  /// A key file older than format 7; the app cannot upgrade it.
  tooOld;

  /// Maps the native probe code (0 unknown, 7, 8, -8, 6). Anything unexpected is [unknown], never [legacy7].
  static CryptomatorVaultFormat fromProbeCode(int? code) => switch (code) {
    7 => legacy7,
    8 => current,
    -8 => configMissing,
    6 => tooOld,
    _ => unknown,
  };
}

typedef UnlockProgress = ({
  int volId,
  int attempted,
  int total,
  int hashId,
  int cipherId,
  String containerFormat,
  int slot,
});

typedef ImportProgress = ({
  int opId,
  int done,
  int total,
  String currentName,
  int transferredBytes,
  int totalBytes,
});

/// What one picked item of an import is going to write: its files and
/// folders, parent before contents, as `(path inside the item, isDir, size)`
/// (the item itself has the empty path). Long lists arrive in several chunks;
/// [last] marks the final one.
typedef ImportPlanChunk = ({
  int opId,
  int itemIndex,
  List<({String path, bool isDir, int sizeBytes})> entries,
  bool last,
});

/// One file or folder of an import that is done or could not be written.
/// [itemDest] is where the picked item went in the vault; [srcRel] is this
/// entry's path inside the item. [errorCode] is a short stable code, never a
/// path.
typedef ImportFileResult = ({
  int itemIndex,
  String srcRel,
  String itemDest,
  bool isDir,
  bool success,
  String? errorCode,
});

typedef ImportFilesFinished = ({int opId, List<ImportFileResult> files});

typedef ImportItemFinished = ({
  int opId,
  String sourceName,
  String resolvedName,
  bool isDir,
  bool success,
});

enum CarrierTier {
  high(0, 'Spec-Guaranteed Padding'),
  medium(1, 'Metadata Segment'),
  low(2, 'Trailing Append');

  final int id;
  final String label;
  const CarrierTier(this.id, this.label);

  static CarrierTier fromId(int id) => switch (id) {
    0 => CarrierTier.high,
    1 => CarrierTier.medium,
    _ => CarrierTier.low,
  };
}

typedef CarrierBudget = ({
  int fileIndex,
  int inputIndex,
  String path,
  String detectedFormat,
  int fileSize,
  int payloadOffset,
  int allocatableBytes,
  CarrierTier tier,
});

typedef CapacityProfile = ({
  int totalAllocatableBytes,
  List<CarrierBudget> carriers,
});

/// Converts the carrier payload budget into the VeraCrypt data area size.
/// Composite creation rounds the full volume down to 4 KiB, then reserves a
/// 128 KiB header region at each end.
int compositeUsableCapacityBytes(int allocatableBytes) {
  final volumeBytes = (allocatableBytes ~/ 4096) * 4096;
  const headerRegionsBytes = 2 * 128 * 1024;
  return volumeBytes > headerRegionsBytes
      ? volumeBytes - headerRegionsBytes
      : 0;
}

/// Export-side counterpart to [ImportProgress] -- see ExportProgressBridge.kt.
typedef ExportProgress = ({
  int opId,
  int done,
  int total,
  String currentName,
  int transferredBytes,
  int totalBytes,
});

/// Export-side counterpart to [ImportItemFinished]. No `resolvedName` --
/// export never renames an entry the way import's conflict resolution can.
typedef ExportItemFinished = ({
  int opId,
  String sourceName,
  bool isDir,
  bool success,
});

typedef ImportPickConflict = ({String name, bool destIsDir});

typedef ImportPickResult = ({
  int pickToken,
  List<ImportPickConflict> conflicts,
  List<ClipboardItem> items,
});

/// One file/item the person shared into the app from another app via the
/// Android Share Sheet (ACTION_SEND/ACTION_SEND_MULTIPLE), before a
/// destination vault/folder has been chosen -- see
/// IncomingShareBridge.kt/ShareIntentHandlers.kt and
/// `lib/features/share_import/`. [uri] is native's content:// URI as a
/// string, opaque to Dart; it's only ever round-tripped back into
/// `VaultFileIoApi.prepareShareImport`'s native counterpart, never parsed
/// here.
///
/// Also reused as-is by `DisguiseModeApi`'s local-share-receipt methods
/// (`lib/features/decoy/local/decoy_share_import_flow.dart`) -- the wire
/// shape LocalIncomingShareBridge.kt sends is identical, and this is
/// purely an inert data shape plus a pure parsing function, so sharing it
/// doesn't pull any vault-session code into the decoy's isolated code
/// path the way reusing an actual bridge/handler class would.
typedef IncomingShareItem = ({
  String uri,
  String displayName,
  int sizeBytes,
  String? mimeType,
});

typedef IncomingShareRequest = ({List<IncomingShareItem> items});

/// Shared by [VaultEngineEvents]'s `onIncomingShareRequest` push handler and
/// `VaultFileIoApi.checkPendingShareRequest`'s pull -- both receive the same
/// `{"uri", "displayName", "sizeBytes", "mimeType"}` wire shape from
/// IncomingShareBridge.kt and should parse it identically. Returns `null`
/// for an entry with no usable `uri` rather than throwing, so one
/// unresolvable item doesn't take the rest of the share request down with
/// it.
IncomingShareItem? incomingShareItemFromWire(Map<Object?, Object?> map) {
  final uri = map['uri'] as String?;
  if (uri == null || uri.isEmpty) return null;
  return (
    uri: uri,
    displayName: (map['displayName'] as String?) ?? uri.split('/').last,
    sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
    mimeType: map['mimeType'] as String?,
  );
}

typedef SplitJoinProgress = ({int opId, int bytesDone, int bytesTotal});

typedef ExternalReadCopyProgress = ({int opId, int bytesDone, int bytesTotal});

/// One tick of a Video Editor export. [phase] is `'cutting'` or `'saving'`;
/// [fraction] is 0..1 within that phase for output [outputIndex] (0-based)
/// of [outputCount].
typedef VideoEditProgress = ({
  int opId,
  int outputIndex,
  int outputCount,
  String phase,
  double fraction,
});

/// One tick of Audio Editor work. [phase] is `'waveform'` (decoding the file
/// to draw its waveform), `'cutting'` or `'saving'`; [fraction] is 0..1 within
/// that phase for output [outputIndex] (0-based) of [outputCount]. Waveform
/// ticks always report output 0 of 1.
typedef AudioEditProgress = ({
  int opId,
  int outputIndex,
  int outputCount,
  String phase,
  double fraction,
});

/// A finished stretch of an audio waveform, sent by the native side while the
/// file is still being decoded (event `onAudioWaveformChunk`). [peaks] holds
/// peaks `[start, start + peaks.length)` of a final array of [total] peaks, at
/// [peaksPerSecond] per second. Lets the Audio Editor draw the waveform as it
/// grows instead of waiting for the end of a very long file.
typedef AudioWaveformChunk = ({
  int opId,
  int start,
  int total,
  double peaksPerSecond,
  Uint8List peaks,
});

typedef CopyProgress = ({int opId, int bytesDelta});

typedef HashProgress = ({int opId, int bytesDone, int bytesTotal});

typedef RepairLogLine = ({int opId, String message});

String hashAlgorithmName(int hashId) => HashAlgo.nameFor(hashId);
String cipherAlgorithmName(int cipherId) => CipherAlgo.nameFor(cipherId);

/// Error sink for channel failures that callers deliberately don't
/// surface to the UI (they only need a bool/null/default back, and
/// showing every transient failure would be noise). Was a no-op kept from
/// the pre-migration code (see git history on the old
/// VaultExplorerApi._logSwallowed) -- callers already pass the failed
/// method name + error here specifically so a future implementation could
/// wire in real logging without touching every one of those call sites
/// again. This is that wiring: routes through `dart:developer.log` under
/// the 'swallowed' name so these failures are still visible in
/// `flutter logs`/DevTools and in the app's own in-app log viewer (see
/// LogcatService) instead of vanishing with no trace. [expected] failures
/// (e.g. a picker the user cancelled) log at FINE rather than WARNING so
/// they don't drown out genuine ones when scanning the log.
void logSwallowed(String method, Object error, {bool expected = false}) {
  developer.log(
    '$method: $error',
    name: 'swallowed',
    level: expected ? 500 : 900,
  );
}


/// Live state of the device-level permissions the Automation screen lists.
///
/// Every field defaults to `true`: before the first check completes, and
/// whenever a check fails, the screen shows nothing to fix rather than a
/// warning the person cannot resolve.
class AutomationPermissionStatus {
  final bool camera;
  final bool microphone;
  final bool notifications;
  final bool overlay;
  final bool allFiles;
  final bool battery;

  const AutomationPermissionStatus({
    this.camera = true,
    this.microphone = true,
    this.notifications = true,
    this.overlay = true,
    this.allFiles = true,
    this.battery = true,
  });
}

/// Runtime permissions that can be requested one at a time with the system
/// prompt. The enum [name] is the wire value of the native `kind` argument.
enum AutomationRuntimePermission { camera, microphone }

/// How an attempt to lock a container ended.
enum LockResult {
  /// The container is locked.
  locked,

  /// It could not be locked and nothing was lost: it is not mounted, another
  /// lock is already running, or an unexpected error occurred.
  failed,

  /// A USB device would not accept the final write-back. The container stays
  /// open with its unwritten data still pending, so the lock can be retried;
  /// `force: true` locks anyway and discards that data.
  flushRefused,
}
