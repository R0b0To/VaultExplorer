import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/sheets/app_bottom_sheet.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';

enum FolderDocumentProviderAction { unmount }

class FolderDocumentProviderSheet extends StatefulWidget {
  final String folderName;
  final bool initialAutoMount;
  /// Applies the new auto-mount choice and says whether it was accepted. A
  /// refusal (the person backed out of a question asked on the way) puts the
  /// switch back where it was.
  final Future<bool> Function(bool value) onAutoMountChanged;

  const FolderDocumentProviderSheet({
    super.key,
    required this.folderName,
    required this.initialAutoMount,
    required this.onAutoMountChanged,
  });

  static Future<FolderDocumentProviderAction?> show(
    BuildContext context, {
    required String folderName,
    required bool initialAutoMount,
    required Future<bool> Function(bool value) onAutoMountChanged,
  }) {
    return showAdaptiveSheet<FolderDocumentProviderAction>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FolderDocumentProviderSheet(
        folderName: folderName,
        initialAutoMount: initialAutoMount,
        onAutoMountChanged: onAutoMountChanged,
      ),
    );
  }

  @override
  State<FolderDocumentProviderSheet> createState() =>
      _FolderDocumentProviderSheetState();
}

class _FolderDocumentProviderSheetState
    extends State<FolderDocumentProviderSheet> {
  late bool _autoMount = widget.initialAutoMount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return AppBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.folder_shared_rounded, color: cs.tertiary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.folderName,
                  style: textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            PlatformFeatures.isDesktop
                ? context.l10n.desktopExposeVaultSubtitle
                : context.l10n.folderExposedAsStorageExplanation,
            style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.autoMountWhenUnlocksTitle),
            subtitle: Text(context.l10n.autoMountWhenUnlocksSubtitle),
            value: _autoMount,
            onChanged: (value) async {
              setState(() => _autoMount = value);
              final accepted = await widget.onAutoMountChanged(value);
              if (!accepted && mounted) setState(() => _autoMount = !value);
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.onErrorContainer,
              ),
              icon: const Icon(Icons.link_off_rounded),
              label: Text(context.l10n.unmountButton),
              onPressed: () => Navigator.of(context)
                  .pop(FolderDocumentProviderAction.unmount),
            ),
          ),
        ],
      ),
    );
  }
}