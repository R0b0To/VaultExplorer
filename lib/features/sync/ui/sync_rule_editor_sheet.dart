import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/api/vault_automation_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/dashboard/widgets/automation_settings_screen.dart';
import 'package:vaultexplorer/features/decoy/local/decoy_local_repository.dart';
import 'package:vaultexplorer/features/sync/data/config/sync_config_store.dart';
import 'package:vaultexplorer/features/sync/domain/folder_vault_detector.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_plan.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_rule.dart';
import 'package:vaultexplorer/features/sync/domain/sync_rule_validation.dart';
import 'package:vaultexplorer/features/sync/services/sync_providers.dart';
import 'package:vaultexplorer/features/sync/ui/sync_labels.dart';
// The manual Vault Sync tool has its own, unrelated `SyncDirection`; only
// the picker's result type is needed from that file.
import 'package:vaultexplorer/features/tools/models/vault_sync_models.dart'
    show VaultSyncSide;
import 'package:vaultexplorer/features/tools/widgets/vault_sync_location_picker_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_sync_target_style.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

/// Auto-sync settings for one folder of an unlocked vault: which folder it
/// is kept in step with, in which direction, what happens when both sides
/// changed a file, and when syncing runs.
///
/// One rule per vault folder. Saving writes the rule into the vault's
/// `/.vaultexplorer/sync_config.json` and this device's choice of target
/// into secure storage, then tells the coordinator to pick the change up.
class SyncRuleEditorSheet extends ConsumerStatefulWidget {
  final MountedContainer vault;

  /// The folder inside the vault, relative to its root.
  final String folderPath;
  final String folderName;

  const SyncRuleEditorSheet({
    super.key,
    required this.vault,
    required this.folderPath,
    required this.folderName,
  });

  static Future<void> show(
    BuildContext context, {
    required MountedContainer vault,
    required String folderPath,
    required String folderName,
  }) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SyncRuleEditorSheet(
          vault: vault,
          folderPath: folderPath,
          folderName: folderName,
        ),
      ),
    );
  }

  @override
  ConsumerState<SyncRuleEditorSheet> createState() =>
      _SyncRuleEditorSheetState();
}

class _SyncRuleEditorSheetState extends ConsumerState<SyncRuleEditorSheet> {
  static const _conflictOrder = [
    ConflictStrategy.renameConflict,
    ConflictStrategy.keepNewer,
    ConflictStrategy.vaultWins,
    ConflictStrategy.targetWins,
  ];

  final TextEditingController _ignore = TextEditingController(
    text: SyncRule.defaultIgnorePatterns.join('\n'),
  );
  final TextEditingController _include = TextEditingController();

  bool _loading = true;
  bool _configBroken = false;
  bool _saving = false;

  SyncConfig? _config;
  SyncRule? _existing;
  SyncRunReport? _report;
  SyncRuleProblem? _problem;

  // What this device syncs with (from the rule's binding, or the config's
  // portable default, or a fresh pick).
  String _targetUri = '';
  String _targetSub = '';
  String _targetName = '';
  IconData _targetIcon = Icons.folder_open_rounded;
  bool _targetNotSetHere = false;
  bool _targetIsPrimaryLocalStorageRoot = false;
  bool _localRootDeleteWarningAcknowledged = false;

  SyncDirection _direction = SyncDirection.twoWay;
  ConflictStrategy _conflict = ConflictStrategy.renameConflict;
  bool _onUnlock = true;
  bool _live = false;
  bool _deletes = false;
  bool _deleteSourceAfterImport = false;
  bool _scheduledRun = false;
  bool _scheduleAvailable = false;
  TimeOfDay _scheduledTime = const TimeOfDay(hour: 3, minute: 0);

  String _initialTargetUri = '';
  String _initialTargetSub = '';
  SyncDirection _initialDirection = SyncDirection.twoWay;
  ConflictStrategy _initialConflict = ConflictStrategy.renameConflict;
  bool _initialOnUnlock = true;
  bool _initialLive = false;
  bool _initialDeletes = false;
  bool _initialDeleteSourceAfterImport = false;
  bool _initialScheduledRun = false;
  TimeOfDay _initialScheduledTime = const TimeOfDay(hour: 3, minute: 0);
  String _initialIgnore = '';
  String _initialInclude = '';

  bool get _readOnly => widget.vault.readOnly;
  bool get _canSave => !_readOnly && !_saving;

  bool get _isDirty {
    if (_existing == null) {
      return _targetUri.isNotEmpty ||
          _direction != _initialDirection ||
          _conflict != _initialConflict ||
          _onUnlock != _initialOnUnlock ||
          _live != _initialLive ||
          _deletes != _initialDeletes ||
          _deleteSourceAfterImport != _initialDeleteSourceAfterImport ||
          _scheduledRun != _initialScheduledRun ||
          _scheduledTime != _initialScheduledTime ||
          _ignore.text.trim() != _initialIgnore.trim() ||
          _include.text.trim() != _initialInclude.trim();
    }
    return _targetUri != _initialTargetUri ||
        _targetSub != _initialTargetSub ||
        _direction != _initialDirection ||
        _conflict != _initialConflict ||
        _onUnlock != _initialOnUnlock ||
        _live != _initialLive ||
        _deletes != _initialDeletes ||
        _deleteSourceAfterImport != _initialDeleteSourceAfterImport ||
        _scheduledRun != _initialScheduledRun ||
        _scheduledTime != _initialScheduledTime ||
        _ignore.text.trim() != _initialIgnore.trim() ||
        _include.text.trim() != _initialInclude.trim();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _ignore.addListener(_onFieldChanged);
    _include.addListener(_onFieldChanged);
    unawaited(_load());
  }

  @override
  void dispose() {
    _ignore.removeListener(_onFieldChanged);
    _ignore.dispose();
    _include.removeListener(_onFieldChanged);
    _include.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    SyncConfig config;
    try {
      config = await ref
          .read(syncConfigStoreProvider)
          .loadOrCreate(widget.vault);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _configBroken = true;
      });
      return;
    }

    final folder = normalizeSyncPath(widget.folderPath);
    final existing = config.rules
        .where((r) => r.vaultRelativePath == folder)
        .firstOrNull;
    SyncTargetBinding? binding;
    if (existing != null) {
      binding = await ref
          .read(syncTargetBindingStoreProvider)
          .read(config.vaultSyncId, existing.id);
    }
    final report = existing == null
        ? null
        : ref
              .read(syncCoordinatorServiceProvider)
              .lastReportFor(widget.vault, existing.id);
    final automation = await ref
        .read(vaultAutomationApiProvider)
        .getAutomationVaultConfig(widget.vault.uri);
    String? primaryLocalStorageRoot;
    try {
      primaryLocalStorageRoot =
          (await const DecoyLocalRepository().primaryRoot()).path;
    } catch (_) {
      // A failed lookup only affects the extra warning. The sync picker still
      // identifies the root directly when the user chooses it here.
    }
    if (!mounted) return;

    setState(() {
      _config = config;
      _existing = existing;
      _report = report;
      _targetIsPrimaryLocalStorageRoot = false;
      if (existing != null) {
        _targetUri = binding?.uri ?? existing.targetEndpointUri;
        _targetSub = binding != null
            ? normalizeSyncPath(binding.subPath)
            : existing.targetRelativePath;
        _targetName = (binding?.displayName.isNotEmpty ?? false)
            ? binding!.displayName
            : existing.targetDisplayName;
        _targetNotSetHere =
            binding == null &&
            existing.targetEndpointUri.startsWith('content://');
        _targetIsPrimaryLocalStorageRoot =
            _targetSub.isEmpty &&
            primaryLocalStorageRoot != null &&
            _targetUri == primaryLocalStorageRoot;
        _direction = existing.direction;
        _conflict = existing.conflictStrategy;
        _onUnlock = existing.autoSyncOnUnlock;
        _live = existing.liveWatch;
        _deleteSourceAfterImport = existing.movesSource;
        // "Copy deletions" and "delete the source after copying" must not
        // both be on: a moved file is meant to be gone from its source.
        _deletes = existing.deleteOrphans && !existing.movesSource;
        _scheduledRun = binding?.scheduledRun ?? false;
        final timeMinutes = binding?.scheduledTimeMinutes ?? 180;
        _scheduledTime = TimeOfDay(
          hour: timeMinutes ~/ 60,
          minute: timeMinutes % 60,
        );
        _ignore.text = existing.ignorePatterns.join('\n');
        _include.text = existing.includePatterns.join('\n');
      }
      _initialTargetUri = _targetUri;
      _initialTargetSub = _targetSub;
      _initialDirection = _direction;
      _initialConflict = _conflict;
      _initialOnUnlock = _onUnlock;
      _initialLive = _live;
      _initialDeletes = _deletes;
      _initialDeleteSourceAfterImport = _deleteSourceAfterImport;
      _initialScheduledRun = _scheduledRun;
      _initialScheduledTime = _scheduledTime;
      // Desktop runs it from the open app (no automation password, notifications or alarms involved).
      _scheduleAvailable =
          PlatformFeatures.isDesktop ||
          (automation.tier == AutomationTier.full &&
              automation.hasStoredPassword);
      _initialIgnore = _ignore.text;
      _initialInclude = _include.text;
      _loading = false;
    });
  }

  String get _targetLabel {
    if (_targetName.isNotEmpty) return _targetName;
    final tail = _targetUri.split('/').where((s) => s.isNotEmpty).lastOrNull;
    return tail ?? _targetUri;
  }

  Future<void> _pickTarget() async {
    final containers = ref.read(vaultDashboardControllerProvider).mounted;
    final sideLabel = context.l10n.autoSyncPickerSideLabel;
    final side = await Navigator.push<VaultSyncSide>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultSyncLocationPickerSheet(
          mountedContainers: containers,
          sideLabel: sideLabel,
          // List every storage first (unlocked vaults, local storage, each drive / SD card) so the rule can target
          // any of them, as the Vault Sync screen does. Without it the picker opens straight into one storage and
          // gives no way to switch: on desktop that is the home folder.
          showStorageChooser: true,
          isLeft: false,
        )),
      ),
    );
    if (side == null || !mounted) return;

    final sub = normalizeSyncPath(side.relativePath);
    final targetIsPrimaryLocalStorageRoot =
        side.container.isPrimaryLocalStorage && sub.isEmpty;

    // A vault's own storage folder, reached as plain device storage, is
    // ciphertext: syncing with it would fill this vault with encrypted
    // files and drop plaintext into that one. A vault has to be chosen
    // from the list of unlocked vaults instead, so the engine does the
    // encrypting/decrypting.
    if (!side.isEncrypted) {
      final vaultHit = await findFolderVaultAlong(
        ref.read(vaultFileIoApiProvider),
        side.container,
        sub,
      );
      if (!mounted) return;
      if (vaultHit != null) {
        showAppSnackBar(
          context,
          message: context.l10n.autoSyncProblemTargetIsVault,
          tone: AppBannerTone.error,
        );
        return;
      }
    }

    final needsLocalRootDeleteWarning =
        targetIsPrimaryLocalStorageRoot &&
        _direction == SyncDirection.targetToVault &&
        _deleteSourceAfterImport;
    if (needsLocalRootDeleteWarning &&
        !await _confirmLocalRootDeleteWarning()) {
      return;
    }

    setState(() {
      _targetUri = side.container.uri;
      _targetSub = sub;
      _targetName = sub.isEmpty
          ? side.container.displayName
          : sub.split('/').last;
      _targetIcon = side.kind.icon;
      _targetNotSetHere = false;
      _targetIsPrimaryLocalStorageRoot = targetIsPrimaryLocalStorageRoot;
      _localRootDeleteWarningAcknowledged = needsLocalRootDeleteWarning;
      _problem = null;
    });
  }

  bool get _requiresLocalRootDeleteWarning =>
      _direction == SyncDirection.targetToVault &&
      _targetIsPrimaryLocalStorageRoot &&
      _targetSub.isEmpty &&
      _deleteSourceAfterImport;

  Future<bool> _confirmLocalRootDeleteWarning() async {
    if (!mounted) return false;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.autoSyncLocalRootDeleteWarningTitle),
        content: Text(l10n.autoSyncLocalRootDeleteWarningMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.autoSyncLocalRootDeleteWarningConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;
    _localRootDeleteWarningAcknowledged = true;
    return true;
  }

  Future<bool> _confirmDeleteAfterExportWarning() async {
    if (!mounted) return false;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.autoSyncDeleteAfterExportWarningTitle),
        content: Text(l10n.autoSyncDeleteAfterExportWarningMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.autoSyncLocalRootDeleteWarningConfirm),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  Future<void> _setDeleteSourceAfterImport(bool value) async {
    if (value &&
        _direction == SyncDirection.vaultToTarget &&
        !await _confirmDeleteAfterExportWarning()) {
      return;
    }
    if (value &&
        _direction == SyncDirection.targetToVault &&
        _targetIsPrimaryLocalStorageRoot) {
      if (!await _confirmLocalRootDeleteWarning()) return;
    } else if (!value) {
      _localRootDeleteWarningAcknowledged = false;
    }
    if (!mounted) return;
    setState(() {
      _deleteSourceAfterImport = value;
      // Mutually exclusive with "Copy deletions too".
      if (value) _deletes = false;
    });
  }

  Future<void> _setScheduledRun(bool value) async {
    if (!value || PlatformFeatures.isDesktop) {
      if (mounted) setState(() => _scheduledRun = value);
      return;
    }
    if (!_scheduleAvailable) {
      await _openAutomationSettings();
      return;
    }
    final notificationsAllowed = await ref
        .read(vaultLifecycleApiProvider)
        .requestNotificationPermission();
    if (!mounted) return;
    if (!notificationsAllowed) {
      showAppSnackBar(
        context,
        message: context.l10n.autoSyncScheduleNotificationRequired,
        tone: AppBannerTone.warning,
      );
      return;
    }

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.autoSyncScheduleWarningTitle),
        content: Text(l10n.autoSyncScheduleWarningMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.autoSyncScheduleEnable),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final lifecycleApi = ref.read(vaultLifecycleApiProvider);
    if (!await lifecycleApi.canScheduleExactAlarms()) {
      if (!mounted) return;
      final openSettings = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.autoSyncExactAlarmAccessTitle),
          content: Text(l10n.autoSyncExactAlarmAccessMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.autoSyncExactAlarmAccessOpen),
            ),
          ],
        ),
      );
      if (openSettings == true) {
        final opened = await lifecycleApi.requestExactAlarmAccess();
        if (!opened && mounted) {
          showAppSnackBar(
            context,
            message: l10n.autoSyncExactAlarmAccessUnavailable,
            tone: AppBannerTone.warning,
          );
        }
      }
      return;
    }

    if (mounted) setState(() => _scheduledRun = true);
  }

  Future<void> _pickScheduledTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduledTime,
    );
    if (time != null && mounted) {
      setState(() => _scheduledTime = time);
    }
  }

  Future<void> _openAutomationSettings() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.settings, child: AutomationSettingsScreen(
          uri: widget.vault.uri,
          containerFormat: widget.vault.containerFormat,
        )),
      ),
    );
    if (!mounted) return;
    final automation = await ref
        .read(vaultAutomationApiProvider)
        .getAutomationVaultConfig(widget.vault.uri);
    if (!mounted) return;
    setState(() {
      _scheduleAvailable =
          automation.tier == AutomationTier.full &&
          automation.hasStoredPassword;
    });
  }

  List<String> get _patterns => _patternLines(_ignore);

  List<String> get _includePatterns => _patternLines(_include);

  static List<String> _patternLines(TextEditingController c) => c.text
      .split('\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _save({required bool syncAfter}) async {
    final config = _config;
    if (config == null || !_canSave) return;
    if (_requiresLocalRootDeleteWarning &&
        !_localRootDeleteWarningAcknowledged &&
        !await _confirmLocalRootDeleteWarning()) {
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final existing = _existing;
    final id = existing?.id ?? generateSyncId();

    // What this device will actually sync with -- what gets validated.
    final effective = SyncRule(
      id: id,
      vaultInternalPath: normalizeSyncPath(widget.folderPath),
      targetEndpointUri: _targetUri,
      targetSubPath: _targetSub,
      targetDisplayName: _targetName,
      direction: _direction,
      conflictStrategy: _conflict,
      autoSyncOnUnlock: _onUnlock,
      liveWatch: _live,
      deleteOrphans: _deletes && !_deleteSourceAfterImport,
      deleteSourceAfterImport:
          _deleteSourceAfterImport && _direction != SyncDirection.twoWay,
      ignorePatterns: _patterns,
      includePatterns: _includePatterns,
      lastSyncedAt: existing?.lastSyncedAt,
    );
    final problem = validateSyncRule(
      candidate: effective,
      vaultUri: widget.vault.uri,
      others: config.rules,
    );
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    setState(() {
      _problem = null;
      _saving = true;
    });

    // The config is shared by every device that opens this vault, so the
    // target written into it is only the default set when the rule is
    // created; picking a different folder later changes only this device's
    // binding.
    final stored = existing == null
        ? effective
        : effective.copyWith(
            targetEndpointUri: existing.targetEndpointUri,
            targetSubPath: existing.targetSubPath,
            targetDisplayName: existing.targetDisplayName,
          );
    final rules = existing == null
        ? [...config.rules, stored]
        : [for (final r in config.rules) r.id == id ? stored : r];

    final ok = await ref
        .read(syncConfigStoreProvider)
        .save(widget.vault, config.copyWith(rules: rules));
    var scheduledFailed = false;
    if (ok) {
      var bindingSaved = true;
      try {
        await ref
            .read(syncTargetBindingStoreProvider)
            .write(
              config.vaultSyncId,
              id,
              SyncTargetBinding(
                uri: _targetUri,
                displayName: _targetName,
                subPath: _targetSub,
                scheduledRun: _scheduledRun,
                scheduledTimeMinutes:
                    _scheduledTime.hour * 60 + _scheduledTime.minute,
              ),
            );
      } catch (_) {
        bindingSaved = false;
        // Without a binding the rule falls back to the config's default
        // target, which for a new rule is this same pick.
      }
      // Android schedules the run natively. On desktop the sync coordinator starts it from the binding saved above
      // while the vault is unlocked, so there is nothing to hand to the system.
      final scheduleOk =
          !PlatformFeatures.backgroundScheduling ||
          await ref
              .read(vaultLifecycleApiProvider)
              .scheduleVaultSync(
                enabled: _scheduledRun && bindingSaved,
                vaultUri: widget.vault.uri,
                vaultDisplayName: widget.vault.displayName,
                ruleId: id,
                targetUri: _targetUri,
                targetSubPath: _targetSub,
                targetDisplayName: _targetName,
                scheduledHour: _scheduledTime.hour,
                scheduledMinute: _scheduledTime.minute,
              );
      if (_scheduledRun && (!bindingSaved || !scheduleOk)) {
        scheduledFailed = true;
        _scheduledRun = false;
        try {
          await ref
              .read(syncTargetBindingStoreProvider)
              .write(
                config.vaultSyncId,
                id,
                SyncTargetBinding(
                  uri: _targetUri,
                  displayName: _targetName,
                  subPath: _targetSub,
                  scheduledRun: false,
                  scheduledTimeMinutes:
                      _scheduledTime.hour * 60 + _scheduledTime.minute,
                ),
              );
        } catch (_) {
          // Best-effort: the binding is a local cache entry for the
          // scheduled-sync worker; save and schedule failures are surfaced
          // separately so losing this write is harmless.
        }
      }
      await ref.read(syncCoordinatorServiceProvider).reloadConfig(widget.vault);
      final syncedPaths = rules
          .where((r) => r.autoSyncOnUnlock || r.liveWatch)
          .map((r) => r.vaultRelativePath)
          .toSet();
      ref
          .read(vaultSyncedFolderPathsProvider(widget.vault).notifier)
          .update(syncedPaths);
    }
    if (!mounted) return;

    if (!ok) {
      setState(() => _saving = false);
      showAppSnackBar(
        context,
        message: l10n.autoSyncSaveFailed,
        tone: AppBannerTone.error,
      );
      return;
    }

    var message = scheduledFailed
        ? l10n.autoSyncScheduleFailed
        : (_scheduledRun ? l10n.autoSyncSavedScheduled : l10n.autoSyncSaved);
    var tone = scheduledFailed ? AppBannerTone.warning : AppBannerTone.success;
    if (syncAfter) {
      final started = ref
          .read(syncCoordinatorServiceProvider)
          .syncNow(widget.vault, id);
      message = started ? l10n.autoSyncStarted : l10n.autoSyncUnavailable;
      if (!started) tone = AppBannerTone.warning;
    }
    showAppSnackBar(context, message: message, tone: tone);
    Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final config = _config;
    final existing = _existing;
    if (config == null || existing == null || _readOnly || _saving) return;
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.autoSyncRemoveTitle),
        content: Text(l10n.autoSyncRemoveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    final remainingRules = [
      for (final r in config.rules)
        if (r.id != existing.id) r,
    ];
    final ok = await ref
        .read(syncConfigStoreProvider)
        .save(widget.vault, config.copyWith(rules: remainingRules));
    if (ok) {
      await ref
          .read(vaultLifecycleApiProvider)
          .scheduleVaultSync(
            enabled: false,
            vaultUri: widget.vault.uri,
            vaultDisplayName: widget.vault.displayName,
            ruleId: existing.id,
            targetUri: _targetUri.isNotEmpty
                ? _targetUri
                : existing.targetEndpointUri,
            targetSubPath: _targetSub,
            targetDisplayName: _targetName,
            scheduledHour: _scheduledTime.hour,
            scheduledMinute: _scheduledTime.minute,
            removeTargetBinding: true,
          );
      try {
        await ref
            .read(syncTargetBindingStoreProvider)
            .delete(config.vaultSyncId, existing.id);
      } catch (e) {
        VeLog.w(
          'SyncRuleEditorSheet',
          'Target binding cleanup failed for rule ${existing.id}',
          e,
        );
      }
      await ref.read(syncCoordinatorServiceProvider).reloadConfig(widget.vault);
      final syncedPaths = remainingRules
          .where((r) => r.autoSyncOnUnlock || r.liveWatch)
          .map((r) => r.vaultRelativePath)
          .toSet();
      ref
          .read(vaultSyncedFolderPathsProvider(widget.vault).notifier)
          .update(syncedPaths);
    }
    if (!mounted) return;

    if (!ok) {
      setState(() => _saving = false);
      showAppSnackBar(
        context,
        message: l10n.autoSyncSaveFailed,
        tone: AppBannerTone.error,
      );
      return;
    }
    showAppSnackBar(context, message: l10n.autoSyncRemoved);
    Navigator.of(context).pop();
  }

  String _problemText(SyncRuleProblem problem) {
    final l10n = context.l10n;
    return switch (problem) {
      SyncRuleProblem.noTarget => l10n.autoSyncProblemNoTarget,
      SyncRuleProblem.overlapsTarget => l10n.autoSyncProblemOverlapsTarget,
      SyncRuleProblem.overlapsOtherRule =>
        l10n.autoSyncProblemOverlapsOtherRule,
    };
  }

  // ── build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.autoSyncSheetTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }
    if (_configBroken) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.autoSyncSheetTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: InlineBanner(
            l10n.autoSyncConfigUnreadable,
            tone: AppBannerTone.error,
          ),
        ),
      );
    }

    final isDirty = _isDirty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.autoSyncSheetTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (widget.folderName.isNotEmpty)
              Text(
                widget.folderName,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: _canSave ? () => _save(syncAfter: true) : null,
                icon: const Icon(Icons.sync_rounded, size: 18),
                label: Text(l10n.autoSyncSyncNow),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, isDirty ? 96 : 24),
                  children: [
                    Text(
                      l10n.autoSyncSheetIntro,
                      style: textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (_readOnly) ...[
                      const SizedBox(height: 12),
                      InlineBanner(
                        l10n.autoSyncReadOnlyNotice,
                        tone: AppBannerTone.warning,
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Target Folder Selection
                    SectionHeader(l10n.autoSyncTargetSection),
                    SectionCard(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _targetIcon,
                              color: cs.primary,
                              size: 22,
                            ),
                          ),
                          title: Text(
                            _targetUri.isEmpty
                                ? l10n.autoSyncChooseFolder
                                : _targetLabel,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: (_targetUri.isEmpty || _targetSub.isEmpty)
                              ? null
                              : Text(
                                  _targetSub,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                          onTap: _saving ? null : _pickTarget,
                        ),
                        if (_targetNotSetHere)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Text(
                              l10n.autoSyncTargetNotSetHere,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Direction & Conflicts (Unified into OptionPickerTiles)
                    SectionHeader(l10n.autoSyncDirectionSection),
                    SectionCard(
                      children: [
                        OptionPickerTile<SyncDirection>(
                          label: l10n.autoSyncDirectionSection,
                          value: _direction,
                          subtitle: _direction.label(l10n),
                          options: SyncDirection.values.map((d) {
                            return SelectOption(
                              value: d,
                              label: d.label(l10n),
                              subtitle: d.hint(l10n),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() {
                            if (v != _direction) {
                              _deleteSourceAfterImport = false;
                              _localRootDeleteWarningAcknowledged = false;
                            }
                            _direction = v;
                          }),
                        ),
                        OptionPickerTile<ConflictStrategy>(
                          label: l10n.autoSyncConflictSection,
                          value: _conflict,
                          subtitle: _conflict.label(l10n),
                          options: _conflictOrder.map((c) {
                            return SelectOption(
                              value: c,
                              label: c.label(l10n),
                              subtitle: c.hint(l10n),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => _conflict = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Sync Options & Rules
                    SectionHeader(l10n.autoSyncOptionsSection),
                    SectionCard(
                      children: [
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          title: Text(
                            l10n.autoSyncOnUnlockTitle,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          value: _onUnlock,
                          onChanged: (v) => setState(() => _onUnlock = v),
                        ),
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          title: Text(
                            l10n.autoSyncLiveTitle,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            l10n.autoSyncLiveSubtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: _live,
                          onChanged: (v) => setState(() => _live = v),
                        ),
                        // Android runs it natively with the automation password; desktop runs it from the open
                        // app while the vault is unlocked (SyncCoordinatorService.runScheduledInApp).
                        if (PlatformFeatures.scheduledSync) ...[
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              PlatformFeatures.isDesktop
                                  ? l10n.autoSyncScheduledTitleDesktop
                                  : l10n.autoSyncScheduledTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              PlatformFeatures.isDesktop
                                  ? l10n.autoSyncScheduledSubtitleDesktop
                                  : _scheduleAvailable
                                  ? l10n.autoSyncScheduledSubtitle
                                  : l10n.autoSyncScheduledSetupRequired,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: _scheduledRun,
                            onChanged: _saving ? null : _setScheduledRun,
                          ),
                          if (_scheduledRun)
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              leading: const Icon(Icons.schedule_rounded),
                              title: Text(
                                l10n.autoSyncScheduledTimeTitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                PlatformFeatures.isDesktop
                                    ? l10n.autoSyncScheduledTimeSubtitleDesktop
                                    : l10n.autoSyncScheduledTimeSubtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              trailing: TextButton(
                                onPressed: _saving ? null : _pickScheduledTime,
                                child: Text(_scheduledTime.format(context)),
                              ),
                            ),
                          if (!_scheduleAvailable)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 16,
                                  bottom: 8,
                                ),
                                child: TextButton(
                                  onPressed: _saving
                                      ? null
                                      : _openAutomationSettings,
                                  child: Text(l10n.autoSyncScheduledConfigure),
                                ),
                              ),
                            ),
                        ],
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          title: Text(
                            l10n.autoSyncDeleteTitle,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            _deleteSourceAfterImport
                                ? l10n.autoSyncDeleteUnavailableWhileMoving
                                : l10n.autoSyncDeleteSubtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: _deletes && !_deleteSourceAfterImport,
                          onChanged: _deleteSourceAfterImport
                              ? null
                              : (v) => setState(() => _deletes = v),
                        ),
                        if (_direction != SyncDirection.twoWay)
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              _direction == SyncDirection.vaultToTarget
                                  ? l10n.autoSyncDeleteSourceAfterExportTitle
                                  : l10n.autoSyncDeleteSourceAfterImportTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              _direction == SyncDirection.vaultToTarget
                                  ? l10n.autoSyncDeleteSourceAfterExportSubtitle
                                  : l10n.autoSyncDeleteSourceAfterImportSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: _deleteSourceAfterImport,
                            onChanged: _setDeleteSourceAfterImport,
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: TextField(
                            enableIMEPersonalizedLearning: false,
                            controller: _include,
                            minLines: 1,
                            maxLines: 6,
                            keyboardType: TextInputType.multiline,
                            autocorrect: false,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: cs.surfaceContainerHighest,
                              labelText: l10n.autoSyncIncludeLabel,
                              helperText: l10n.autoSyncIncludeHelper,
                              helperMaxLines: 5,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: TextField(
                            enableIMEPersonalizedLearning: false,
                            controller: _ignore,
                            minLines: 2,
                            maxLines: 6,
                            keyboardType: TextInputType.multiline,
                            autocorrect: false,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: cs.surfaceContainerHighest,
                              labelText: l10n.autoSyncIgnoreLabel,
                              helperText: l10n.autoSyncIgnoreHelper,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_existing != null) ...[
                      const SizedBox(height: 16),
                      SectionCard(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: _lastRun(textTheme, cs),
                          ),
                        ],
                      ),
                    ],

                    if (_problem != null) ...[
                      const SizedBox(height: 12),
                      InlineBanner(
                        _problemText(_problem!),
                        tone: AppBannerTone.error,
                      ),
                    ],

                    if (_existing != null) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: cs.error,
                          ),
                          onPressed: (_readOnly || _saving) ? null : _remove,
                          icon: const Icon(Icons.sync_disabled_rounded),
                          label: Text(l10n.autoSyncRemove),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Floating Overlay Save Button (Appears when changes are made)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              left: 16,
              right: 16,
              bottom: isDirty ? 16 : -80,
              child: IgnorePointer(
                ignoring: !isDirty,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Material(
                      elevation: 4,
                      shadowColor: Colors.black26,
                      borderRadius: BorderRadius.circular(28),
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: _canSave
                            ? () {
                                final isInitialSync =
                                    _existing == null ||
                                    _existing?.lastSyncedAt == null ||
                                    _existing?.targetEndpointUri.isEmpty ==
                                        true ||
                                    _targetUri != _initialTargetUri ||
                                    _targetSub != _initialTargetSub;
                                _save(syncAfter: isInitialSync);
                              }
                            : null,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          l10n.save,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// When it last synced, and what the latest run this session found.
  Widget _lastRun(TextTheme text, ColorScheme cs) {
    final l10n = context.l10n;
    final at = _existing?.lastSyncedAt;
    final report = _report;
    final muted = text.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          at == null
              ? l10n.autoSyncNeverSynced
              : l10n.autoSyncLastSynced(
                  formatEntryDate(at.millisecondsSinceEpoch ~/ 1000),
                ),
          style: muted,
        ),
        if (report != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.autoSyncReportSummary(
              report.copied,
              report.deleted,
              report.conflictsKeptBoth,
            ),
            style: muted,
          ),
          if (report.failed > 0)
            Text(
              l10n.autoSyncReportFailed(report.failed),
              style: text.bodySmall?.copyWith(color: cs.error),
            ),
          if (report.deletionsBlocked)
            Text(
              l10n.autoSyncReportDeletionsPaused,
              style: text.bodySmall?.copyWith(color: cs.error),
            ),
          if (report.incompleteScan)
            Text(
              l10n.autoSyncReportIncomplete,
              style: text.bodySmall?.copyWith(color: cs.error),
            ),
        ],
      ],
    );
  }
}
