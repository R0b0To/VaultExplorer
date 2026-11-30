import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

typedef QuickCaptureSettingsSnapshot = ({bool tileEnabled});

/// A Quick Capture request that was already pulled from native at cold start,
/// handed from the startup gate (which asks in parallel with its other
/// launch-time calls) to [MainShell], so the shell can open the capture
/// screen on its very first frame instead of building the whole dashboard
/// first and only then discovering why it was launched.
///
/// A plain mutable holder rather than provider state on purpose: the value is
/// written once before any widget reads it and consumed exactly once.
///
/// Quick Capture deliberately opens the camera without the app lock gate (a
/// seamless capture is the point of the shortcut); the gate is enforced when
/// the person saves instead.
class PendingQuickCaptureLaunch {
  bool _pending = false;
  bool _appUnlockRequired = false;

  /// [appUnlockRequired] is true when this launch skipped the app lock gate
  /// (a master password is set) and so still owes one before anything is
  /// saved. See [QuickCaptureScreen]'s save path.
  void markPending({required bool appUnlockRequired}) {
    _pending = true;
    _appUnlockRequired = appUnlockRequired;
  }

  /// Returns whether a request was waiting, and clears it.
  bool take() {
    final was = _pending;
    _pending = false;
    return was;
  }

  /// True while this launch bypassed the app lock gate and the person hasn't
  /// passed it since. Deliberately not cleared by [take].
  bool get appUnlockRequired => _appUnlockRequired;

  void markAppUnlocked() => _appUnlockRequired = false;
}

final pendingQuickCaptureLaunchProvider = Provider<PendingQuickCaptureLaunch>(
  (ref) => PendingQuickCaptureLaunch(),
);

typedef ScratchpadSession = ({String sessionToken, String scratchpadPath});

typedef ScratchpadFinalizeResult = ({bool success, String? error});

typedef ScratchpadTrimResult = ({bool success, int durationMs});

/// The opaque stand-in for an encrypted Quick Capture video, used wherever a
/// video's path is passed around (`CapturedMediaItem.videoPath`, the player,
/// discard): `scratchpad://<token>/<version>`. No plaintext file exists for
/// such a video; native code resolves the handle to the encrypted scratchpad
/// and its RAM-only key. The version changes whenever the scratchpad is
/// replaced (a trim), so a player holding the old handle knows to reopen.
///
/// Mirrors `SCRATCHPAD_HANDLE_PREFIX` / `scratchpadTokenOf` in
/// ScratchpadReader.kt.
abstract final class ScratchpadHandle {
  static const String prefix = 'scratchpad://';

  static bool isHandle(String path) => path.startsWith(prefix);

  static String build(String token, int version) => '$prefix$token/$version';

  /// The session token inside [handle], or null if [handle] is not one.
  static String? tokenOf(String handle) {
    if (!isHandle(handle)) return null;
    final rest = handle.substring(prefix.length);
    final slash = rest.indexOf('/');
    final token = slash < 0 ? rest : rest.substring(0, slash);
    return token.isEmpty ? null : token;
  }

  /// [handle] for the next version of the same scratchpad.
  static String nextVersion(String handle) {
    final token = tokenOf(handle);
    if (token == null) return handle;
    final slash = handle.indexOf('/', prefix.length);
    final current = slash < 0
        ? 0
        : int.tryParse(handle.substring(slash + 1)) ?? 0;
    return build(token, current + 1);
  }
}

/// Everything Dart needs for the Quick Capture flow (see
/// docs/architecture.md, "Capture-First + Encrypted Scratchpad"):
/// settings + the pending-request pull for the Quick Settings tile /
/// pinned shortcut entry point (over the shared engine channel, handled
/// by QuickCaptureSettingsHandlers.kt), and opening/finalizing/discarding
/// an ephemeral-key scratchpad session (over its own dedicated channel,
/// handled by QuickCaptureScratchpadPlugin.kt -- mirrors how
/// VaultCameraController owns its own 'com.aeidolon.vaultexplorer/camera'
/// channel rather than riding the shared one).
///
/// The raw AES key for a session never appears here, or anywhere else in
/// Dart: [openSession] returns only an opaque token,
/// [VaultCameraController.takePhotoToScratchpad]/[VaultCameraController.startVideoRecordingToScratchpad]
/// pass that token straight back to the native camera plugin, which
/// resolves it to the actual key itself (ScratchpadKeyStore, same
/// process, no channel round trip). This class only ever moves the
/// token and the scratchpad file's path.
class QuickCaptureApi {
  final MethodChannel _channel;
  const QuickCaptureApi(this._channel);

  static const MethodChannel _scratchpadChannel = MethodChannel(
    'com.aeidolon.vaultexplorer/quickcapture',
  );

  /// Falls back to disabled on any failure, same reasoning as
  /// VaultPanicApi.getPanicSettings: a read failure must never make the
  /// tile look more enabled than it actually is.
  Future<QuickCaptureSettingsSnapshot> getQuickCaptureSettings() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getQuickCaptureSettings,
      );
      return (tileEnabled: result?['tileEnabled'] as bool? ?? false);
    } catch (e) {
      logSwallowed('getQuickCaptureSettings', e);
      return (tileEnabled: false);
    }
  }

  /// Also pushes/removes the dynamic launcher shortcut to match (see
  /// QuickCaptureShortcuts.kt) -- Settings only needs to flip this one
  /// switch, not two.
  Future<bool> setQuickCaptureTileEnabled(bool enabled) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setQuickCaptureTileEnabled,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setQuickCaptureTileEnabled', e);
      return false;
    }
  }

  /// Asks the launcher to pin a Quick Capture icon to the home screen.
  /// The person still has to accept a system dialog this call gets no
  /// result from -- a `true` return only means the request could be
  /// made at all (a launcher that doesn't support pinning returns
  /// false immediately).
  Future<bool> requestPinQuickCaptureShortcut() async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.requestPinQuickCaptureShortcut,
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('requestPinQuickCaptureShortcut', e);
      return false;
    }
  }

  /// Consumes and returns whether a Quick Capture request (tile tap or
  /// shortcut tap) was already pending before Dart's engine finished
  /// starting up -- see QuickCaptureBridge.kt's doc comment for the
  /// cold-start race this covers. Call once from MainShell.initState,
  /// mirroring VaultFileIoApi.checkPendingShareRequest.
  Future<bool> checkPendingQuickCaptureRequest() async {
    try {
      final pending = await _channel.invokeMethod<bool>(
        ChannelMethods.checkPendingQuickCaptureRequest,
      );
      return pending ?? false;
    } catch (e) {
      logSwallowed('checkPendingQuickCaptureRequest', e);
      return false;
    }
  }

  /// Opens a new scratchpad session: a fresh ephemeral AES-256 key (held
  /// natively, see ScratchpadKeyStore.kt) paired with a not-yet-created
  /// ciphertext file path under the app's cache directory. Returns null
  /// on failure -- callers should treat that the same as the person
  /// cancelling before ever reaching the camera.
  Future<ScratchpadSession?> openSession() async {
    try {
      final result = await _scratchpadChannel.invokeMapMethod<String, dynamic>(
        'openSession',
      );
      final token = result?['sessionToken'] as String?;
      final path = result?['scratchpadPath'] as String?;
      if (token == null || path == null) return null;
      return (sessionToken: token, scratchpadPath: path);
    } catch (e) {
      logSwallowed('openSession', e);
      return null;
    }
  }

  /// Stage one of a save: decrypts the scratchpad for [sessionToken] and
  /// writes it into the already-mounted vault at [virtualPath] (see
  /// ScratchpadTransfer.finalizeIntoVault).
  ///
  /// This never destroys anything. The encrypted scratchpad and its key stay
  /// whether the write succeeds or fails, so a failed save can be retried
  /// without recording again. The caller must then complete the
  /// vault-specific finishWrite (CameraVaultService.finalizeVaultWrite) and,
  /// only once that has succeeded, call [discardSession] to wipe the
  /// scratchpad and forget its key. On failure it removes the incomplete
  /// destination file instead, before any retry.
  Future<ScratchpadFinalizeResult> finalizeSession({
    required String sessionToken,
    required int volId,
    required String virtualPath,
  }) async {
    try {
      final result = await _scratchpadChannel.invokeMapMethod<String, dynamic>(
        'finalizeSession',
        {
          'sessionToken': sessionToken,
          'volId': volId,
          'virtualPath': virtualPath,
        },
      );
      return (
        success: result?['success'] as bool? ?? false,
        error: result?['error'] as String?,
      );
    } catch (e) {
      logSwallowed('finalizeSession', e);
      return (success: false, error: e.toString());
    }
  }

  /// Wipes the scratchpad for [sessionToken] and forgets its key. This is both
  /// stage two of a successful save (after finishWrite) and the way to abandon
  /// a capture. Safe to call even if the session already expired or was
  /// already discarded -- ScratchpadTransfer.destroy is a no-op on a missing
  /// file.
  Future<void> discardSession(String sessionToken) async {
    try {
      await _scratchpadChannel.invokeMethod<void>('discardSession', {
        'sessionToken': sessionToken,
      });
    } catch (e) {
      logSwallowed('discardSession', e, expected: true);
    }
  }

  /// Cuts the encrypted video for [sessionToken] down to [startMs]..[endMs] and
  /// replaces it, re-encrypted, in place (see ScratchpadVideoOps.trim). On
  /// failure the existing scratchpad is untouched and [success] is false. On
  /// success [durationMs] is the new length, and the caller should move the
  /// item to [ScratchpadHandle.nextVersion] of its handle.
  Future<ScratchpadTrimResult> trimSession({
    required String sessionToken,
    required int startMs,
    required int endMs,
  }) async {
    try {
      final result = await _scratchpadChannel.invokeMapMethod<String, dynamic>(
        'trimSession',
        {'sessionToken': sessionToken, 'startMs': startMs, 'endMs': endMs},
      );
      return (
        success: result?['success'] as bool? ?? false,
        durationMs: (result?['durationMs'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      logSwallowed('trimSession', e);
      return (success: false, durationMs: 0);
    }
  }

  /// Size in bytes of the decrypted video, or null when there is no scratchpad
  /// for [sessionToken]. Used for the free-space check before saving.
  Future<int?> scratchpadSize(String sessionToken) async {
    try {
      final size = await _scratchpadChannel.invokeMethod<num>(
        'scratchpadSize',
        {'sessionToken': sessionToken},
      );
      if (size == null || size < 0) return null;
      return size.toInt();
    } catch (e) {
      logSwallowed('scratchpadSize', e, expected: true);
      return null;
    }
  }

  /// A JPEG of the frame at [timeUs], decoded from the encrypted scratchpad in
  /// memory, for the review filmstrip. Null if it could not be read.
  Future<Uint8List?> scratchpadFrame(
    String sessionToken, {
    required int timeUs,
    int targetSize = 100,
    int quality = 45,
  }) async {
    try {
      return await _scratchpadChannel.invokeMethod<Uint8List>(
        'scratchpadFrame',
        {
          'sessionToken': sessionToken,
          'timeUs': timeUs,
          'targetSize': targetSize,
          'quality': quality,
        },
      );
    } catch (e) {
      logSwallowed('scratchpadFrame', e, expected: true);
      return null;
    }
  }

  /// Displays an Android OS toast using the Application context so it
  /// remains visible on the Home Screen even after this Activity is closed.
  Future<void> showToast(String message) async {
    try {
      await _scratchpadChannel.invokeMethod<void>('showToast', {
        'message': message,
      });
    } catch (e) {
      logSwallowed('showToast', e);
    }
  }
}
