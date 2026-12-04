import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

/// Mirrors PanicTier (Kotlin) by ordinal -- see that enum's own doc
/// comment for what each level's cascade actually purges (each tier
/// re-runs every tier below it). [level] is the exact wire value
/// PanicSettingsHandlers.kt sends and expects back.
enum PanicTier {
  sessionPurge(1),
  credentialPurge(2),
  nuclearWipe(3);

  final int level;
  const PanicTier(this.level);

  static PanicTier fromLevel(int? level) => values.firstWhere(
    (t) => t.level == level,
    orElse: () => PanicTier.sessionPurge,
  );
}

typedef PanicSettingsSnapshot = ({
  PanicTier configuredTier,
  bool quickTileEnabled,
});

typedef PanicKitStatus = ({
  bool responderEnabled,
  bool pairingEnforcementEnabled,
  String? trustedPackage,
  bool hasTrustedCert,
});

typedef PanicTriggerResult = ({
  bool success,
  int containersLocked,
  int keystoreAliasesPurged,
  int filesWiped,
});

typedef PanicBootTriggerSnapshot = ({bool armed, PanicTier armedTier});

class VaultPanicApi {
  final MethodChannel _channel;
  const VaultPanicApi(this._channel);

  /// Falls back to [PanicTier.sessionPurge] / tile disabled on any
  /// failure -- the same defaults PanicSettings.kt itself falls back to
  /// before Settings has ever been visited, so a read failure here never
  /// *looks* more dangerous (or more configured) than what's actually
  /// stored on the native side.
  Future<PanicSettingsSnapshot> getPanicSettings() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getPanicSettings,
      );
      return (
        configuredTier: PanicTier.fromLevel(
          result?['configuredTier'] as int?,
        ),
        quickTileEnabled: result?['quickTileEnabled'] as bool? ?? false,
      );
    } catch (e) {
      logSwallowed('getPanicSettings', e);
      return (configuredTier: PanicTier.sessionPurge, quickTileEnabled: false);
    }
  }

  Future<bool> setPanicTier(PanicTier tier) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicTier,
        {'level': tier.level},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setPanicTier', e);
      return false;
    }
  }

  /// Whether a Level 2 purge also shreds the vaults kept in app storage
  /// (PanicSettings.shredsAppVaultsOnCredentialPurge on the native side).
  /// Read from the same native call as [getPanicSettings] but kept out of
  /// that record, so existing callers and fakes are untouched. Falls back to
  /// false -- how Level 2 has always behaved, and the less destructive
  /// answer -- on any failure.
  Future<bool> getLevel2ShredsAppVaults() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getPanicSettings,
      );
      return result?['level2ShredsAppVaults'] as bool? ?? false;
    } catch (e) {
      logSwallowed('getLevel2ShredsAppVaults', e);
      return false;
    }
  }

  Future<bool> setLevel2ShredsAppVaults(bool enabled) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicLevel2ShredsAppVaults,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setLevel2ShredsAppVaults', e);
      return false;
    }
  }

  /// The settings screen should only report the tile as actually usable
  /// once this returns true *and* the user has manually added it from the
  /// system Quick Settings editor -- this call alone cannot place the
  /// tile there (no non-system-app API can); it only arms
  /// PanicTileService.onClick to treat a tap as a real trigger once it is
  /// added.
  Future<bool> setQuickTileEnabled(bool enabled) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setQuickTileEnabled,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setQuickTileEnabled', e);
      return false;
    }
  }

  /// Falls back to enforcement *on* and nothing paired -- PanicKitSettings.kt's
  /// own defaults -- so a failed read never makes an unpaired trigger
  /// app look accepted, and never makes pairing enforcement look
  /// disabled when it isn't.
  Future<PanicKitStatus> getPanicKitStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getPanicKitStatus,
      );
      return (
        responderEnabled: result?['responderEnabled'] as bool? ?? false,
        pairingEnforcementEnabled:
            result?['pairingEnforcementEnabled'] as bool? ?? true,
        trustedPackage: result?['trustedPackage'] as String?,
        hasTrustedCert: result?['hasTrustedCert'] as bool? ?? false,
      );
    } catch (e) {
      logSwallowed('getPanicKitStatus', e);
      return (
        responderEnabled: false,
        pairingEnforcementEnabled: true,
        trustedPackage: null,
        hasTrustedCert: false,
      );
    }
  }

  Future<bool> setPanicKitEnabled(bool enabled) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicKitEnabled,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setPanicKitEnabled', e);
      return false;
    }
  }

  /// Verifying the paired app's UID and certificate on every trigger
  /// (PanicKitTriggerReceiver.kt) is the only thing standing between "any
  /// app that knows the broadcast action" and "only the one app the user
  /// actually paired" -- turning this off is a real security trade-off
  /// (e.g. for a trigger app that re-signs itself on every build), not a
  /// convenience toggle, and Settings copy for it should say so.
  Future<bool> setPanicKitPairingEnforcement(bool enabled) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicKitPairingEnforcement,
        {'enabled': enabled},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setPanicKitPairingEnforcement', e);
      return false;
    }
  }

  Future<bool> unpairPanicKit() async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.unpairPanicKit,
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('unpairPanicKit', e);
      return false;
    }
  }

  /// Runs [tier] (or, if omitted, whatever PanicSettings.kt has configured)
  /// to completion and reports what it actually did -- see
  /// PanicManager.execute's doc comment on the native side for the full
  /// threading/return contract. In particular: a [PanicTier.nuclearWipe]
  /// call does not return in the normal case at all, since the process
  /// dies partway through -- a caller triggering that tier from an
  /// in-app "wipe now" button should not expect this Future to resolve,
  /// only for the app to disappear out from under it.
  Future<PanicTriggerResult> triggerPanic({PanicTier? tier}) async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.triggerPanic,
        {'level': tier?.level},
      );
      return (
        success: result?['success'] as bool? ?? false,
        containersLocked: result?['containersLocked'] as int? ?? 0,
        keystoreAliasesPurged: result?['keystoreAliasesPurged'] as int? ?? 0,
        filesWiped: result?['filesWiped'] as int? ?? 0,
      );
    } catch (e) {
      logSwallowed('triggerPanic', e);
      return (
        success: false,
        containersLocked: 0,
        keystoreAliasesPurged: 0,
        filesWiped: 0,
      );
    }
  }

  /// Falls back to disarmed / [PanicTier.sessionPurge] on any failure --
  /// same reasoning as [getPanicSettings]: a read failure must never look
  /// more armed, or armed at a more destructive tier, than what is
  /// actually stored on the native side.
  Future<PanicBootTriggerSnapshot> getPanicBootTriggerSettings() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getPanicBootTriggerSettings,
      );
      return (
        armed: result?['armed'] as bool? ?? false,
        armedTier: PanicTier.fromLevel(result?['armedTier'] as int?),
      );
    } catch (e) {
      logSwallowed('getPanicBootTriggerSettings', e);
      return (armed: false, armedTier: PanicTier.sessionPurge);
    }
  }

  Future<bool> setPanicBootTriggerTier(PanicTier tier) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicBootTriggerTier,
        {'level': tier.level},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setPanicBootTriggerTier', e);
      return false;
    }
  }

  /// Arms (or disarms) the "wipe on reboot" trigger -- see
  /// PanicBootReceiver.kt's own doc comment for exactly what armed means
  /// and when it runs. That receiver disarms itself the instant it fires,
  /// so this is the only path that ever arms it; Settings always reflects
  /// a fresh [getPanicBootTriggerSettings] read rather than a value this
  /// class tracks itself.
  Future<bool> setPanicBootTriggerArmed(bool armed) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.setPanicBootTriggerArmed,
        {'armed': armed},
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('setPanicBootTriggerArmed', e);
      return false;
    }
  }
}
