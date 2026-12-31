import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/transfer_lock_barrier_provider.dart';
import 'package:vaultexplorer/core/locking/active_recording_registry.dart';
import 'package:vaultexplorer/core/locking/sync_lock_barrier.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';

import '../api/vault_archive_api.dart';
import '../api/vault_automation_api.dart';
import '../api/vault_crypto_api.dart';
import '../api/vault_engine_channel.dart';
import '../api/vault_engine_events.dart';
import '../api/vault_file_io_api.dart';
import '../api/vault_hash_api.dart';
import '../api/vault_lifecycle_api.dart';
import '../api/vault_local_share_api.dart';
import '../api/vault_panic_api.dart';
import '../api/vault_pdf_api.dart';
import '../api/vault_qr_api.dart';
import '../api/vault_repair_api.dart';
import '../api/vault_split_join_api.dart';
import '../api/vault_composite_api.dart';
import '../api/quick_capture_api.dart';

part 'vault_engine_providers.g.dart';

/// The single platform channel every VaultXxxApi class talks over --
/// matches the `const _channel = MethodChannel(...)` top-level constant the
/// pre-migration VaultExplorerApi used, but resolvable/overridable through
/// Riverpod instead of being a bare global.
@Riverpod(keepAlive: true)
MethodChannel vaultEngineChannel(Ref ref) => kVaultEngineChannel;

/// Cross-cutting native-event listener registries + the method-call
/// dispatch that used to live as static state directly on VaultExplorerApi.
/// `keepAlive: true` + registering the handler exactly once here reproduces
/// the old "single static handler for the process lifetime" behaviour
/// (previously wired up by `VaultExplorerApi.initMethodCallHandler()` in
/// `main()` -- see lib/main.dart, which should call
/// `ref.read(vaultEngineEventsProvider)` once at startup instead once all
/// consumers have migrated off the old static listener methods).
@Riverpod(keepAlive: true)
VaultEngineEvents vaultEngineEvents(Ref ref) {
  final events = VaultEngineEvents();
  // A picked app in any open-with or share chooser tells the session lock the
  // launch it was told about is under way (read at call time, never held).
  events.onAppPicked = (requestId, packageName) =>
      ref.read(sessionLockHooksProvider)?.confirmExternalHandoffPick();
  events.registerHandler(ref.watch(vaultEngineChannelProvider));
  return events;
}

@Riverpod(keepAlive: true)
VaultCryptoApi vaultCryptoApi(Ref ref) =>
    VaultCryptoApi(ref.watch(vaultEngineChannelProvider));

/// The file-IO API reports every launch of another app that will read from an
/// unlocked vault (open with, share, install) to the session lock, so a
/// container set to "Immediately" -- locked the moment the app is left -- is
/// kept until the person is back instead of being locked under that app. The
/// lock controller is read at call time, never held.
@Riverpod(keepAlive: true)
VaultFileIoApi vaultFileIoApi(Ref ref) => VaultFileIoApi(
  ref.watch(vaultEngineChannelProvider),
  events: ref.watch(vaultEngineEventsProvider),
  onExternalHandoff: (event) =>
      ref.read(sessionLockHooksProvider)?.reportExternalHandoff(event),
);

@Riverpod(keepAlive: true)
VaultHashApi vaultHashApi(Ref ref) =>
    VaultHashApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultLifecycleApi vaultLifecycleApi(Ref ref) => VaultLifecycleApi(
  ref.watch(vaultEngineChannelProvider),
  ref.watch(vaultEngineEventsProvider),
  ref.watch(activeRecordingRegistryProvider),
  ref.watch(syncLockBarrierProvider),
  ref.watch(transferLockBarrierProvider),
);

@Riverpod(keepAlive: true)
VaultPdfApi vaultPdfApi(Ref ref) =>
    VaultPdfApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultQrApi vaultQrApi(Ref ref) =>
    VaultQrApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultRepairApi vaultRepairApi(Ref ref) =>
    VaultRepairApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultSplitJoinApi vaultSplitJoinApi(Ref ref) =>
    VaultSplitJoinApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultAutomationApi vaultAutomationApi(Ref ref) =>
    VaultAutomationApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultLocalShareApi vaultLocalShareApi(Ref ref) =>
    VaultLocalShareApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultArchiveApi vaultArchiveApi(Ref ref) =>
    VaultArchiveApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultCompositeApi vaultCompositeApi(Ref ref) =>
    VaultCompositeApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
VaultPanicApi vaultPanicApi(Ref ref) =>
    VaultPanicApi(ref.watch(vaultEngineChannelProvider));

@Riverpod(keepAlive: true)
QuickCaptureApi quickCaptureApi(Ref ref) =>
    QuickCaptureApi(ref.watch(vaultEngineChannelProvider));