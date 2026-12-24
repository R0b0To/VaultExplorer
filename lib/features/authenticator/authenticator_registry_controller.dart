// The Authenticator screen's cross-vault aggregation: watches which vaults
// are currently mounted (dashboard's own state -- see
// vaultDashboardControllerProvider) and, for each one, walks its filesystem
// for vault-item files. Every item goes into [AuthenticatorRegistryState.items]
// (the Items tab); those carrying a non-empty `totp_secret` -- a dedicated
// authenticator entry, or a `password` item with its optional 2FA field
// filled in -- are also listed in [AuthenticatorRegistryState.entries] (the
// Codes tab).
//
// Items (secrets included) are held in memory only while their vault is
// mounted.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/vault_items_changed_signal.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/tools/services/vault_file_scanner.dart';

part 'authenticator_registry_controller.g.dart';

/// One vault item, plus enough context (which vault, which path) to reload,
/// edit, or delete it later.
@immutable
class VaultItemEntry {
  final MountedContainer container;

  /// Vault-relative path (see [VaultFile.relativePath]) -- needed to
  /// reload or navigate to the underlying item.
  final String relativePath;

  final VaultItem item;

  const VaultItemEntry({
    required this.container,
    required this.relativePath,
    required this.item,
  });

  /// Stable identity across rescans -- a given file within a given mounted
  /// vault. (Not across lock/unlock: a volume slot can be reused by a
  /// different vault, same as everywhere else volId is treated as
  /// ephemeral.)
  String get id => '${container.volId}:$relativePath';

  bool get hasTotp => (item.fields['totp_secret'] ?? '').trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is VaultItemEntry && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

@immutable
class AuthenticatorRegistryState {
  /// Every vault item found so far, across every currently mounted vault.
  /// Populated incrementally as each vault's scan completes, so the screen
  /// can show items from a fast-scanning small vault before a much larger
  /// one finishes.
  final List<VaultItemEntry> items;

  /// The subset of [items] that can produce one-time codes.
  final List<VaultItemEntry> entries;

  /// Vaults whose scan is currently in flight -- lets the UI show a subtle
  /// per-vault loading state instead of pretending a vault has nothing in it
  /// while it's still being walked.
  final Set<int> scanningVolIds;

  const AuthenticatorRegistryState({
    this.items = const [],
    this.entries = const [],
    this.scanningVolIds = const {},
  });
}

@Riverpod(keepAlive: true)
class AuthenticatorRegistry extends _$AuthenticatorRegistry {
  // Keyed by volId rather than flattened into `state.items` directly so
  // a rescan of one vault (refreshContainer) can replace just that
  // vault's slice without disturbing entries from every other mounted
  // vault -- and so a lock/unlock of vault A can't accidentally touch
  // vault B's already-scanned results.
  final Map<int, List<VaultItemEntry>> _byVolId = {};
  final Set<int> _scanning = {};

  // Which vault each volId slot held when it was last synced, so a slot
  // reused by another vault never inherits the previous one's items.
  final Map<int, String> _uriByVolId = {};

  @override
  AuthenticatorRegistryState build() {
    final mounted = ref.watch(
      vaultDashboardControllerProvider.select((s) => s.mounted),
    );
    final enabled = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.enableAuthenticator),
    );

    if (!enabled) {
      _byVolId.clear();
      _scanning.clear();
      _uriByVolId.clear();
      return const AuthenticatorRegistryState();
    }

    void onItemsChanged() {
      final change = VaultItemsChangedSignal.changed.value;
      if (change != null) unawaited(refreshContainer(change.container));
    }

    VaultItemsChangedSignal.changed.addListener(onItemsChanged);
    ref.onDispose(() => VaultItemsChangedSignal.changed.removeListener(onItemsChanged));

    _syncWithMounted(mounted);
    return _snapshot();
  }

  void _syncWithMounted(List<MountedContainer> mounted) {
    final enabled = ref.read(appSettingsControllerProvider).settings.enableAuthenticator;
    if (!enabled) return;

    final currentUris = {for (final c in mounted) c.volId: c.uri};

    _uriByVolId.removeWhere((volId, uri) {
      if (currentUris[volId] == uri) return false;
      _byVolId.remove(volId);
      _scanning.remove(volId);
      return true;
    });

    for (final container in mounted) {
      _uriByVolId[container.volId] = container.uri;
      if (!_byVolId.containsKey(container.volId) && !_scanning.contains(container.volId)) {
        _scanning.add(container.volId);
        scheduleMicrotask(() => _runAndPublish(container));
      }
    }
  }

  AuthenticatorRegistryState _snapshot() {
    final items = [for (final list in _byVolId.values) ...list];
    return AuthenticatorRegistryState(
      items: List.unmodifiable(items),
      entries: List.unmodifiable(items.where((e) => e.hasTotp)),
      scanningVolIds: Set.unmodifiable(_scanning),
    );
  }

  void _publish() {
    state = _snapshot();
  }

  bool _isStillMounted(MountedContainer container) => ref
      .read(vaultDashboardControllerProvider)
      .mounted
      .any((c) => c.volId == container.volId && c.uri == container.uri);

  /// Runs a scan whose "now scanning" flag was already claimed by the
  /// caller (both callers below claim it synchronously first) and
  /// publishes the result. The only difference between the two callers is
  /// *when* this runs relative to the current build() -- see their own
  /// comments.
  Future<void> _runAndPublish(MountedContainer container) async {
    final results = await _scan(container);
    if (!ref.mounted) return;
    // Locked while the scan was running: drop what it read.
    if (!_isStillMounted(container)) return;
    _scanning.remove(container.volId);
    _byVolId[container.volId] = results;
    _publish();
  }

  /// Used by [refreshContainer]/[refreshAll] -- callers reached from a user
  /// action or another controller's hook, never from within this
  /// Notifier's own build(), so publishing the "now scanning" flag
  /// immediately (rather than deferring, as _syncWithMounted must) is safe
  /// and gives the UI an instant loading indicator.
  Future<void> _scheduleScan(MountedContainer container) async {
    _scanning.add(container.volId);
    _publish();
    await _runAndPublish(container);
  }

  Future<List<VaultItemEntry>> _scan(MountedContainer container) async {
    final fileIo = ref.read(vaultFileIoApiProvider);
    final itemsService = ref.read(vaultItemsServiceProvider);
    final scanner = VaultFileScanner(fileIo);
    final results = <VaultItemEntry>[];
    try {
      await for (final file in scanner.scan(container)) {
        if (!ref.mounted) break;
        if (!_looksLikeVaultItem(file.name)) continue;
        VaultItem? item;
        try {
          item = await itemsService.loadItem(container, file.relativePath);
        } catch (_) {
          // A single unreadable/corrupt item shouldn't abort the whole
          // vault's scan -- skip it, same tolerance VaultFileScanner
          // itself applies to a directory that fails to list.
          continue;
        }
        if (item == null) continue;
        results.add(VaultItemEntry(container: container, relativePath: file.relativePath, item: item));
      }
    } catch (_) {
      // Vault became unavailable mid-scan (e.g. lost USB connection) --
      // return whatever was found before the error rather than losing it.
    }
    return results;
  }

  /// Same file-extension check used elsewhere for Item Vault entries
  /// (see file_browser_predicates.dart's isVaultItemFileName /
  /// password_interchange_service.dart's private _typeForFileName) --
  /// kept as its own small copy here rather than importing across from
  /// the browser feature, consistent with how those two already duplicate
  /// it rather than share one helper.
  bool _looksLikeVaultItem(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return false;
    final ext = fileName.substring(dot + 1).toLowerCase();
    return VaultItemType.values.any((t) => t.name.toLowerCase() == ext);
  }

  /// Re-scans a single already-mounted vault -- call after a vault item is
  /// saved or deleted so the Authenticator screen reflects
  /// the change immediately, without waiting for a lock/unlock cycle. Safe
  /// to call for a vault this registry doesn't currently know about, or
  /// one that's since been locked (a no-op either way -- guards against
  /// resurrecting a stale entry under a volId a different vault may have
  /// since reused).
  Future<void> refreshContainer(MountedContainer container) async {
    if (!ref.read(appSettingsControllerProvider).settings.enableAuthenticator) return;
    if (_scanning.contains(container.volId)) return;
    if (!_isStillMounted(container)) return;
    await _scheduleScan(container);
  }

  /// Moves an HOTP entry's counter forward by one and writes it back to its
  /// vault -- what "generate the next code" means for a counter-based
  /// entry. Re-reads the item from the vault first so a concurrent edit
  /// isn't overwritten with this entry's possibly-stale copy, and updates
  /// just this entry in place (no whole-vault rescan) so the tile shows the
  /// new code straight away.
  ///
  /// Returns false, changing nothing, if the vault is read-only or the write
  /// fails -- the counter must never appear to advance in the UI without
  /// having been saved, or the next unlock would show an already-used code.
  Future<bool> advanceHotpCounter(VaultItemEntry entry) async {
    if (entry.container.readOnly) return false;
    final itemsService = ref.read(vaultItemsServiceProvider);
    final fresh =
        await itemsService.loadItem(entry.container, entry.relativePath) ?? entry.item;
    final base = TotpConfig.fromFields(fresh.fields).counter;
    final newFields = Map<String, String>.from(fresh.fields)
      ..['hotp_counter'] = '${base + 1}';
    final updated = fresh.copyWithFields(newFields, fresh.title);
    final saved =
        await itemsService.saveItem(entry.container, entry.relativePath, updated);
    if (!saved || !ref.mounted) return saved;

    final list = _byVolId[entry.container.volId];
    if (list != null) {
      final index = list.indexWhere((e) => e.relativePath == entry.relativePath);
      if (index >= 0) {
        list[index] = VaultItemEntry(
          container: entry.container,
          relativePath: entry.relativePath,
          item: updated,
        );
        _publish();
      }
    }
    return true;
  }

  /// Full manual re-scan of every currently mounted vault -- backs
  /// pull-to-refresh on the Authenticator screen.
  Future<void> refreshAll() async {
    if (!ref.read(appSettingsControllerProvider).settings.enableAuthenticator) return;
    final mounted = ref.read(vaultDashboardControllerProvider).mounted;
    await Future.wait(mounted.map(_scheduleScan));
  }
}
