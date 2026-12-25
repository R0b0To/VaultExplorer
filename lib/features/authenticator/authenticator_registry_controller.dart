// The Authenticator screen's cross-vault aggregation: watches which vaults
// are currently mounted (dashboard's own state -- see
// vaultDashboardControllerProvider) and, for each one, keeps a
// [VaultItemSlice] of the vault-item files in its filesystem. Every item goes
// into [AuthenticatorRegistryState.items] (the Items tab); those carrying a non-empty `totp_secret` -- a dedicated
// authenticator entry, or a `password` item with its optional 2FA field
// filled in -- are also listed in [AuthenticatorRegistryState.entries] (the
// Codes tab).
//
// Items (secrets included) are held in memory only while their vault is
// mounted.
library;

import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/vault_items_changed_signal.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_slice.dart';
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

class _Vault {
  _Vault(this.container, this.slice);

  final MountedContainer container;
  final VaultItemSlice<VaultItemEntry> slice;

  /// The vault's contents changed while nothing was showing its items.
  bool stale = false;

  Future<void> rescan({bool force = false}) {
    stale = false;
    return slice.scan(force: force);
  }
}

@Riverpod(keepAlive: true)
class AuthenticatorRegistry extends _$AuthenticatorRegistry {
  /// Items appear in batches while a vault is read, not one rebuild per item.
  static const _publishDelay = Duration(milliseconds: 120);

  // Keyed by volId so that one vault's changes never touch another's items.
  final Map<int, _Vault> _vaults = {};
  Timer? _publishTimer;
  int _viewers = 0;
  bool _subscribed = false;

  // Behind the last state's lists, so a vault that locks can be emptied out of
  // them even when that state can't be replaced yet.
  List<VaultItemEntry> _published = [];
  List<VaultItemEntry> _publishedCodes = [];

  @override
  AuthenticatorRegistryState build() {
    final mounted = ref.watch(
      vaultDashboardControllerProvider.select((s) => s.mounted),
    );
    final enabled = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings.enableAuthenticator),
    );

    if (!enabled) {
      _dropVaults(const []);
      return const AuthenticatorRegistryState();
    }

    _subscribe();
    ref.onDispose(() {
      _publishTimer?.cancel();
      _publishTimer = null;
    });

    _dropVaults(mounted);
    for (final container in mounted) {
      if (_vaults.containsKey(container.volId)) continue;
      final vault = _vaults[container.volId] = _openVault(container);
      unawaited(vault.rescan());
    }
    return _snapshot();
  }

  /// Once for this notifier's life, and never undone in onDispose: that also
  /// runs when a dependency changes, while the rebuild can wait until something
  /// is listening again, and changes made in between must not be missed.
  void _subscribe() {
    if (_subscribed) return;
    _subscribed = true;
    ref
        .read(fileOperationServiceProvider)
        .addVolumeContentChangedListener(_onVolumeContentChanged);
    ref.read(vaultEngineEventsProvider).addContainerLockedListener(_onContainerLocked);
    VaultItemsChangedSignal.changed.addListener(_onItemsChanged);
  }

  /// Forgets every vault that is not in [mounted], including one whose volId
  /// slot now holds a different vault.
  void _dropVaults(List<MountedContainer> mounted) {
    final uris = {for (final c in mounted) c.volId: c.uri};
    _vaults.removeWhere((volId, vault) {
      if (uris[volId] == vault.container.uri) return false;
      vault.slice.dispose();
      return true;
    });
  }

  _Vault _openVault(MountedContainer container) {
    final scanner = VaultFileScanner(ref.read(vaultFileIoApiProvider));
    final itemsService = ref.read(vaultItemsServiceProvider);
    return _Vault(
      container,
      VaultItemSlice<VaultItemEntry>(
        walk: (incomplete) => scanner
            .scan(container, onDirectoryError: (_, _) => incomplete())
            .where((file) => _looksLikeVaultItem(file.name))
            .map((file) => (
                  path: file.relativePath,
                  size: file.sizeBytes,
                  modified: file.modifiedSecs,
                )),
        load: (path, size) async {
          final item = await itemsService.loadItem(container, path, sizeHint: size);
          if (item == null) return null;
          return VaultItemEntry(container: container, relativePath: path, item: item);
        },
        onChanged: _schedulePublish,
      ),
    );
  }

  /// Drops a locked vault's items there and then: build() may not run again
  /// until the items are next shown.
  void _onContainerLocked(int volId) {
    final vault = _vaults.remove(volId);
    if (vault == null) return;
    vault.slice.dispose();
    _published.removeWhere((e) => e.container.volId == volId);
    _publishedCodes.removeWhere((e) => e.container.volId == volId);
    if (ref.mounted) state = _snapshot();
  }

  AuthenticatorRegistryState _snapshot() {
    _published = [for (final vault in _vaults.values) ...vault.slice.items];
    _publishedCodes = _published.where((e) => e.hasTotp).toList();
    return AuthenticatorRegistryState(
      items: UnmodifiableListView(_published),
      entries: UnmodifiableListView(_publishedCodes),
      scanningVolIds: Set.unmodifiable({
        for (final MapEntry(:key, :value) in _vaults.entries)
          if (value.slice.isScanning) key,
      }),
    );
  }

  void _schedulePublish() {
    _publishTimer ??= Timer(_publishDelay, () {
      _publishTimer = null;
      if (!ref.mounted) return;
      // A lock may not have rebuilt this provider yet, if nothing is showing.
      _dropVaults(ref.read(vaultDashboardControllerProvider).mounted);
      state = _snapshot();
    });
  }

  /// A file operation, editor or capture changed a vault. Walking it is only
  /// worth it while someone is looking; otherwise it waits for [watchVaults].
  void _onVolumeContentChanged(VolumeContentChange change) {
    final vault = _vaults[change.volId];
    if (vault == null) return;
    vault.stale = true;
    if (_viewers > 0) unawaited(vault.rescan());
  }

  /// Items were written or removed by the app itself.
  void _onItemsChanged() {
    final change = VaultItemsChangedSignal.changed.value;
    if (change == null) return;
    final vault = _vaults[change.container.volId];
    if (vault == null || vault.container.uri != change.container.uri) return;
    final paths = change.paths;
    if (paths == null) {
      unawaited(vault.rescan());
    } else {
      for (final path in paths) {
        unawaited(vault.slice.reload(path));
      }
    }
  }

  /// Called by a screen that shows the items, to catch up on changed vaults
  /// now and follow later ones. Call the result when it goes away.
  void Function() watchVaults() {
    _viewers++;
    for (final vault in _vaults.values) {
      if (vault.stale) unawaited(vault.rescan());
    }
    var released = false;
    return () {
      if (released) return;
      released = true;
      _viewers--;
    };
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

  /// Reads every item of every mounted vault again, including those that look
  /// unchanged -- backs pull-to-refresh on the Authenticator screen.
  Future<void> refreshAll() async {
    if (!ref.read(appSettingsControllerProvider).settings.enableAuthenticator) return;
    final scans = [for (final vault in _vaults.values) vault.rescan(force: true)];
    _schedulePublish();
    await Future.wait(scans);
  }
}
