import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vaultexplorer/core/api/quick_capture_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart'
    show logSwallowed;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/features/camera/capture_inbox_screen.dart';

/// Settings for the Quick Capture entry point (Quick Settings tile +
/// pinned home screen shortcut -- see VaultQuickCaptureActivity,
/// CaptureTileService.kt, QuickCaptureShortcuts.kt). Mirrors
/// EmergencySettingsScreen's self-contained load/reload pattern rather
/// than folding into AppSettingsScreen's own larger state, since this
/// only ever needs its own small, independently-loadable snapshot.
class QuickCaptureSettingsScreen extends ConsumerStatefulWidget {
  const QuickCaptureSettingsScreen({super.key});

  @override
  ConsumerState<QuickCaptureSettingsScreen> createState() =>
      _QuickCaptureSettingsScreenState();
}

class _QuickCaptureSettingsScreenState
    extends ConsumerState<QuickCaptureSettingsScreen> {
  bool _loading = true;
  QuickCaptureSettingsSnapshot? _settings;
  QuickCaptureSaveTargets? _targets;
  int _inboxCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  QuickCaptureApi get _api => ref.read(quickCaptureApiProvider);

  Future<void> _load() async {
    final settings = await _api.getQuickCaptureSettings();
    final targets = await _api.getQuickCaptureSaveTargets();
    final inboxCount = await _api.inboxCount();
    if (mounted) {
      setState(() {
        _settings = settings;
        _targets = targets;
        _inboxCount = inboxCount;
        _loading = false;
      });
    }
  }

  Future<void> _applyTargets({
    required bool inboxEnabled,
    required bool deviceSaveEnabled,
    String? folderUri,
    String? folderName,
    String? defaultMode,
    bool? stashOnShutter,
  }) async {
    final t = _targets;
    final ok = await _api.setQuickCaptureSaveTargets(
      inboxEnabled: inboxEnabled,
      deviceSaveEnabled: deviceSaveEnabled,
      deviceFolderUri: folderUri,
      deviceFolderName: folderName,
      defaultMode: defaultMode ?? t?.defaultMode ?? 'ask',
      stashOnShutter: stashOnShutter ?? t?.stashOnShutter ?? false,
    );
    if (ok && mounted) await _load();
  }

  Future<void> _setStashOnShutter(bool enabled) {
    final t = _targets;
    return _applyTargets(
      inboxEnabled: t?.inboxEnabled ?? true,
      deviceSaveEnabled: t?.deviceSaveEnabled ?? false,
      folderUri: t?.deviceFolderUri,
      folderName: t?.deviceFolderName,
      stashOnShutter: enabled,
    );
  }

  String _defaultModeLabel(String mode) {
    final l10n = context.l10n;
    return switch (mode) {
      'last' => l10n.quickCaptureDefaultTargetLastTitle,
      'vault' => l10n.quickCaptureSaveTargetVaultTitle,
      'app' => l10n.quickCaptureSaveTargetAppStorageTitle,
      'device' => l10n.quickCaptureSaveTargetDeviceTitle,
      _ => l10n.quickCaptureDefaultTargetAskTitle,
    };
  }

  /// Picks what Save does without asking. Only targets that are switched on are
  /// offered; a stored default that was switched off since simply falls back to
  /// the sheet at save time.
  Future<void> _pickDefaultMode() async {
    final t = _targets;
    final modes = <String>[
      'ask',
      'last',
      'vault',
      if (t?.inboxEnabled ?? false) 'app',
      if (t?.deviceSaveEnabled ?? false) 'device',
    ];
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(context.l10n.quickCaptureDefaultTargetTitle),
        children: [
          for (final mode in modes)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, mode),
              child: Row(
                children: [
                  Expanded(child: Text(_defaultModeLabel(mode))),
                  if (mode == (t?.defaultMode ?? 'ask'))
                    const Icon(Icons.check_rounded),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    await _applyTargets(
      inboxEnabled: t?.inboxEnabled ?? true,
      deviceSaveEnabled: t?.deviceSaveEnabled ?? false,
      folderUri: t?.deviceFolderUri,
      folderName: t?.deviceFolderName,
      defaultMode: picked,
    );
  }

  Future<void> _setInboxEnabled(bool enabled) {
    final t = _targets;
    return _applyTargets(
      inboxEnabled: enabled,
      deviceSaveEnabled: t?.deviceSaveEnabled ?? false,
      folderUri: t?.deviceFolderUri,
      folderName: t?.deviceFolderName,
    );
  }

  /// Lets the person pick (or change) the folder plain captures are written to.
  /// The system picker keeps the grant, so no storage permission is involved.
  Future<void> _pickDeviceFolder() async {
    final t = _targets;
    try {
      final picked = await ref
          .read(vaultLifecycleApiProvider)
          .pickExtractFolder();
      final uri = picked?.treeUri;
      if (picked == null || uri == null || !mounted) return;
      await _applyTargets(
        inboxEnabled: t?.inboxEnabled ?? true,
        deviceSaveEnabled: true,
        folderUri: uri,
        folderName: picked.displayName,
      );
    } catch (e) {
      // Also lands here when the picker refuses a folder of this app's own.
      logSwallowed('QuickCaptureSettings._pickDeviceFolder', e);
    }
  }

  Future<void> _setDeviceSaveEnabled(bool enabled) async {
    final t = _targets;
    // Without a usable folder there is nothing to switch on: ask for one.
    if (enabled && (t?.deviceFolderUri == null || t?.deviceFolderUsable != true)) {
      await _pickDeviceFolder();
      return;
    }
    await _applyTargets(
      inboxEnabled: t?.inboxEnabled ?? true,
      deviceSaveEnabled: enabled,
      folderUri: t?.deviceFolderUri,
      folderName: t?.deviceFolderName,
    );
  }

  Future<void> _openInbox() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const CaptureInboxScreen()),
    );
    if (mounted) await _load();
  }

  Future<void> _setTileEnabled(bool enabled) async {
    final ok = await _api.setQuickCaptureTileEnabled(enabled);
    if (ok && mounted) await _load();
  }

  Future<void> _requestPinShortcut() async {
    final ok = await _api.requestPinQuickCaptureShortcut();
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: ok
          ? context.l10n.quickCaptureShortcutRequestedMessage
          : context.l10n.quickCaptureShortcutUnsupportedMessage,
      tone: ok ? AppBannerTone.success : AppBannerTone.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tileEnabled = _settings?.tileEnabled ?? false;

    return CaptionScaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.quickCaptureSettingsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    children: [
                      SectionHeader(context.l10n.sectionQuickCapture),
                      SectionCard(
                        children: [
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              context.l10n.quickCaptureTileToggleTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.quickCaptureTileToggleSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: tileEnabled,
                            onChanged: _setTileEnabled,
                          ),
                          ListTile(
                            enabled: tileEnabled,
                            leading: Icon(
                              Icons.push_pin_rounded,
                              color: tileEnabled ? cs.primary : cs.onSurfaceVariant,
                            ),
                            title: Text(
                              context.l10n.quickCaptureAddShortcutTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.quickCaptureAddShortcutSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            onTap: _requestPinShortcut,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SectionHeader(
                        context.l10n.quickCaptureSaveWithoutUnlockSection,
                      ),
                      SectionCard(
                        children: [
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              context.l10n.quickCaptureInboxToggleTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.quickCaptureInboxToggleSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: _targets?.inboxEnabled ?? false,
                            onChanged: _setInboxEnabled,
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.inventory_2_outlined,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.quickCaptureInboxEntryTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              _inboxCount == 0
                                  ? context.l10n.quickCaptureInboxEntryEmpty
                                  : context.l10n.quickCaptureInboxEntryCount(
                                      _inboxCount,
                                    ),
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _openInbox,
                          ),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              context.l10n.quickCaptureStashToggleTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.quickCaptureStashToggleSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: _targets?.stashOnShutter ?? false,
                            // Needs app storage: there is nowhere to stash to otherwise.
                            onChanged: (_targets?.inboxEnabled ?? false)
                                ? _setStashOnShutter
                                : null,
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.touch_app_outlined,
                              color: cs.primary,
                            ),
                            title: Text(
                              context.l10n.quickCaptureDefaultTargetTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _defaultModeLabel(
                                    _targets?.defaultMode ?? 'ask',
                                  ),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                if ((_targets?.defaultMode ?? 'ask') != 'ask')
                                  Text(
                                    context.l10n.quickCaptureDefaultTargetHint,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _pickDefaultMode,
                          ),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              context.l10n.quickCaptureDeviceToggleTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              context.l10n.quickCaptureDeviceToggleSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            value: _targets?.deviceSaveEnabled ?? false,
                            onChanged: _setDeviceSaveEnabled,
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.folder_open_rounded,
                              color: cs.error,
                            ),
                            title: Text(
                              context.l10n.quickCaptureSaveTargetDeviceTitle,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              _targets?.deviceFolderUri == null
                                  ? context.l10n.quickCaptureDeviceFolderNotChosen
                                  : _targets?.deviceFolderUsable == true
                                  ? (_targets?.deviceFolderName ?? '')
                                  : context.l10n.quickCaptureDeviceFolderUnusable,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _pickDeviceFolder,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
