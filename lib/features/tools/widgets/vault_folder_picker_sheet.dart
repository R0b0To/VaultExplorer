import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/browser_dialogs.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/features/vault_picker/vault_browser_sheet.dart';
import 'package:vaultexplorer/features/vault_picker/vault_browser_sheet_controller.dart';

/// Lets the user browse one or more mounted vaults and pick a single
/// folder as the Single File Crypto destination. Pops with a
/// [CryptoDestination], or nothing if the user backs out.
class VaultFolderPickerSheet extends ConsumerWidget {
  final List<MountedContainer> mountedContainers;
  final MountedContainer? initialContainer;
  final String initialPath;

  /// Optional label and subtitle builders for the built-in storage selector.
  final String Function(BuildContext context)? selectorLabel;
  final String? Function(BuildContext context, MountedContainer container)?
      containerSubtitle;

  /// See `VaultBrowserScaffold.wrapAppBarTitle` -- passed straight
  /// through.
  final Widget Function(Widget title)? wrapAppBarTitle;

  const VaultFolderPickerSheet({
    super.key,
    required this.mountedContainers,
    this.initialContainer,
    this.initialPath = '',
    this.selectorLabel,
    this.containerSubtitle,
    this.wrapAppBarTitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = VaultBrowserParams(
      mountedContainers: mountedContainers,
      initialContainer: initialContainer ?? mountedContainers.first,
      initialPath: initialPath,
    );
    final state = ref.watch(vaultBrowserControllerProvider(params));
    final notifier = ref.read(vaultBrowserControllerProvider(params).notifier);

    return VaultBrowserScaffold(
      params: params,
      selectorLabel: selectorLabel,
      containerSubtitle: containerSubtitle,
      wrapAppBarTitle: wrapAppBarTitle,
      actions: (ctx) => [
        IconButton(
          icon: const Icon(Icons.create_new_folder_outlined),
          tooltip: ctx.l10n.newFolderTitle,
          onPressed: () {
            BrowserDialogs.showCreateFolder(
              ctx,
              container: state.selectedContainer,
              currentDirPath: state.currentPath,
              existingEntries: state.rawEntries,
              onSuccess: () =>
                  notifier.loadDirectory(state.currentPath, refresh: true),
              readOnly: state.selectedContainer.readOnly,
            );
          },
        ),
      ],
      appBarTitle: (ctx, container) =>
          ctx.l10n.vaultFolderPickerTitle(container.displayName),
      emptyMessage: (ctx) => ctx.l10n.vaultFolderPickerEmptyMessage,
      buildBottomBar: (ctx) {
        return FilledButton.icon(
          onPressed: () {
            final folderName = state.currentPath.isEmpty
                ? ctx.l10n.rootFolderLabel
                : state.currentPath.split('/').last;
            final displayName = '${state.selectedContainer.displayName} / $folderName';
            Navigator.pop(
              ctx,
              CryptoDestination.vault(
                displayName: displayName,
                container: state.selectedContainer,
                relativePath: state.currentPath,
              ),
            );
          },
          icon: const Icon(Icons.check_rounded),
          label: Text(
            state.currentPath.isEmpty
                ? ctx.l10n.vaultFolderPickerConfirmRootButton
                : ctx.l10n.vaultFolderPickerConfirmNamedButton(
                    state.currentPath.split('/').last,
                  ),
          ),
        );
      },
    );
  }
}