import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/core/widgets/sheets/app_bottom_sheet.dart';
import 'package:vaultexplorer/core/widgets/sheets/sheet_option_tile.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';

/// "Default" pill shown next to a destination that is the saved default.
class DefaultFolderBadge extends StatelessWidget {
  const DefaultFolderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          context.l10n.defaultFolderBadge,
          maxLines: 1,
          softWrap: false,
          style: context.typography.labelSmall?.copyWith(
            color: cs.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The "Set as default destination folder" switch of a tool that keeps its
/// destination on screen (Encrypt / Decrypt, Split, Join).
///
/// Turning it on saves the folder currently selected; turning it off forgets
/// the saved one. While a different folder than the default is selected, the
/// default can still be switched back to or cleared without picking anything.
class DefaultFolderOption extends StatelessWidget {
  const DefaultFolderOption({
    super.key,
    required this.isDefault,
    required this.canSetDefault,
    required this.onChanged,
    this.defaultFolderName,
    this.defaultUnavailable = false,
    this.onUseDefault,
    this.onClearDefault,
    this.enabled = true,
    this.dense = false,
  });

  /// The selected destination is the saved default.
  final bool isDefault;

  /// The selected destination is a device folder, so it can become the default.
  final bool canSetDefault;
  final ValueChanged<bool> onChanged;

  /// Name of the saved default, null when none is saved.
  final String? defaultFolderName;

  /// A default is saved but can no longer be used (permission revoked, folder
  /// deleted, drive not attached).
  final bool defaultUnavailable;
  final VoidCallback? onUseDefault;
  final VoidCallback? onClearDefault;
  final bool enabled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    final text = context.typography;
    final hasOtherDefault = !isDefault && defaultFolderName != null;
    final canUseDefault = hasOtherDefault && !defaultUnavailable && onUseDefault != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: dense,
          value: isDefault,
          onChanged: enabled && (canSetDefault || isDefault) ? onChanged : null,
          title: Text(
            l10n.defaultFolderSetTitle,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            l10n.defaultFolderSetSubtitle,
            style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        if (defaultUnavailable)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              l10n.defaultFolderUnavailableMessage,
              style: text.bodySmall?.copyWith(color: cs.error),
            ),
          ),
        if (hasOtherDefault && (canUseDefault || onClearDefault != null))
          Wrap(
            spacing: 4,
            children: [
              if (canUseDefault)
                TextButton.icon(
                  onPressed: enabled ? onUseDefault : null,
                  icon: const Icon(Icons.folder_outlined, size: 18),
                  label: Text(
                    l10n.useDefaultFolderButton(defaultFolderName!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (onClearDefault != null)
                TextButton(
                  onPressed: enabled ? onClearDefault : null,
                  child: Text(l10n.clearDefaultFolderButton),
                ),
            ],
          ),
      ],
    );
  }
}

enum _FolderSheetChoice { useDefault, choose }

class _FolderSheetResult {
  final _FolderSheetChoice choice;
  final bool setAsDefault;
  const _FolderSheetResult(this.choice, {this.setAsDefault = false});
}

/// Asks where a one-shot export (a checksum manifest, a generated keyfile, a
/// header backup, a password export) should be saved.
///
/// The sheet offers the saved default of [scope] when there is a usable one
/// and a button to choose a different folder for this export only. Either way
/// the person can tick "Set as default destination folder" to save the folder
/// they choose, or clear the saved one. Nothing is written without this
/// sheet: a saved folder is offered, never used silently.
///
/// [pickFolder] runs the system folder picker (the caller wraps it the way it
/// always did, e.g. with the session-lock suppression). Returns null when the
/// person backs out of the sheet or the picker.
Future<ToolFolderPick?> pickToolOutputFolder({
  required BuildContext context,
  required WidgetRef ref,
  required ToolFolderScope scope,
  required Future<ToolFolderPick?> Function() pickFolder,
}) async {
  final service = ref.read(toolDefaultFolderServiceProvider);
  final saved = await service.read(scope);
  final usable = saved != null && await service.isUsable(saved);
  if (!context.mounted) return null;

  final result = await showAdaptiveSheet<_FolderSheetResult>(
    context: context,
    builder: (ctx) => _ToolFolderSheet(
      saved: saved,
      usable: usable,
      onClear: () => service.clear(scope),
    ),
  );
  if (result == null) return null;

  if (result.choice == _FolderSheetChoice.useDefault && saved != null) {
    return (
      path: saved.path,
      displayName: saved.displayName,
      treeUri: saved.treeUri,
    );
  }

  final picked = await pickFolder();
  if (picked == null) return null;
  if (result.setAsDefault) {
    await service.save(
      scope,
      ToolDefaultFolder(
        path: picked.path,
        treeUri: picked.treeUri,
        displayName: picked.displayName,
      ),
    );
  }
  return picked;
}

class _ToolFolderSheet extends StatefulWidget {
  const _ToolFolderSheet({
    required this.saved,
    required this.usable,
    required this.onClear,
  });

  final ToolDefaultFolder? saved;
  final bool usable;
  final Future<void> Function() onClear;

  @override
  State<_ToolFolderSheet> createState() => _ToolFolderSheetState();
}

class _ToolFolderSheetState extends State<_ToolFolderSheet> {
  late ToolDefaultFolder? _saved = widget.saved;
  bool _setAsDefault = false;

  Future<void> _clear() async {
    await widget.onClear();
    if (mounted) setState(() => _saved = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    final text = context.typography;
    final saved = _saved;

    return AppBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n.defaultFolderSheetTitle,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (saved != null && widget.usable)
            SheetOptionTile(
              icon: Icons.folder_outlined,
              title: l10n.defaultFolderSheetUseButton(saved.displayName),
              subtitle: l10n.defaultFolderBadge,
              onTap: () => Navigator.pop(
                context,
                const _FolderSheetResult(_FolderSheetChoice.useDefault),
              ),
            ),
          if (saved != null && !widget.usable)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                l10n.defaultFolderUnavailableMessage,
                style: text.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          if (saved != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _clear,
                child: Text(l10n.clearDefaultFolderButton),
              ),
            ),
          CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            controlAffinity: ListTileControlAffinity.leading,
            value: _setAsDefault,
            onChanged: (v) => setState(() => _setAsDefault = v ?? false),
            title: Text(
              l10n.defaultFolderSetTitle,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              l10n.defaultFolderSetSubtitle,
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.pop(
              context,
              _FolderSheetResult(
                _FolderSheetChoice.choose,
                setAsDefault: _setAsDefault,
              ),
            ),
            icon: const Icon(Icons.folder_open_rounded),
            label: Text(
              saved != null
                  ? l10n.chooseDifferentFolderButton
                  : l10n.chooseFolderButton,
            ),
          ),
        ],
      ),
    );
  }
}
