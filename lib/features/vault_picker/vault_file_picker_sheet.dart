import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/features/vault_picker/vault_browser_sheet.dart';
import 'package:vaultexplorer/features/vault_picker/vault_browser_sheet_controller.dart';
import 'package:vaultexplorer/features/vault_picker/vault_picker_entries.dart';

/// Lets the user browse one or more mounted vaults and multi-select files,
/// for the tools and for item attachments. Pops with the selected
/// [CryptoSourceItem]s, or nothing if the user backs out.
class VaultFilePickerSheet extends ConsumerStatefulWidget {
  final List<MountedContainer> mountedContainers;
  final MountedContainer? initialContainer;
  final String initialPath;

  const VaultFilePickerSheet({
    super.key,
    required this.mountedContainers,
    this.initialContainer,
    this.initialPath = '',
  });

  @override
  ConsumerState<VaultFilePickerSheet> createState() => _VaultFilePickerSheetState();
}

typedef _Picked = ({CryptoSourceItem item, int sizeBytes});

class _VaultFilePickerSheetState extends ConsumerState<VaultFilePickerSheet> {
  /// In the order chosen, across folders and vaults.
  final Map<String, _Picked> _selected = {};

  void _confirmSelection() {
    Navigator.pop(context, [for (final p in _selected.values) p.item]);
  }

  @override
  Widget build(BuildContext context) {
    final params = VaultBrowserParams(
      mountedContainers: widget.mountedContainers,
      initialContainer: widget.initialContainer ?? widget.mountedContainers.first,
      initialPath: widget.initialPath,
    );
    final state = ref.watch(vaultBrowserControllerProvider(params));
    final container = state.selectedContainer;
    String pathOf(RawEntry e) => pickerPath(state.currentPath, e.name);
    String keyOf(RawEntry e) => '${container.volId}:${pathOf(e)}';

    return VaultBrowserScaffold(
      params: params,
      appBarTitle: (ctx, container) =>
          ctx.l10n.vaultFilePickerTitle(container.displayName),
      emptyMessage: (ctx) => ctx.l10n.vaultFilePickerEmptyMessage,
      selection: VaultPickerSelection(
        isSelected: (e) => _selected.containsKey(keyOf(e)),
        onChanged: (files, selected) => setState(() {
          for (final file in files) {
            if (!selected.contains(file)) {
              _selected.remove(keyOf(file));
              continue;
            }
            _selected.putIfAbsent(
              keyOf(file),
              () => (
                item: CryptoSourceItem.vault(
                  displayName: file.name,
                  container: container,
                  relativePath: pathOf(file),
                ),
                sizeBytes: file.sizeBytes,
              ),
            );
          }
        }),
      ),
      buildBottomBar: _buildBottomBar,
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final l10n = context.l10n;
    final total = _selected.values.fold<int>(0, (sum, p) => sum + p.sizeBytes);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The selection can span folders, so it needs its own way to be seen.
        if (_selected.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _reviewSelection,
                    icon: const Icon(Icons.expand_less_rounded),
                    label: Text(
                      l10n.storageAnalyzerSelectedSummary(
                        _selected.length,
                        formatBytes(total),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(_selected.clear),
                child: Text(l10n.clearAllButton),
              ),
            ],
          ),
        FilledButton(
          onPressed: _selected.isNotEmpty ? _confirmSelection : null,
          child: Text(l10n.vaultFilePickerConfirmButton(_selected.length)),
        ),
      ],
    );
  }

  Future<void> _reviewSelection() => showAdaptiveSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final picked = _selected.entries.toList();
        return ListView.builder(
          shrinkWrap: true,
          itemCount: picked.length,
          itemBuilder: (_, i) {
            final item = picked[i].value.item;
            return ListTile(
              leading: Icon(
                iconForFile(item.displayName),
                color: colorForFile(item.displayName),
              ),
              title: Text(item.displayName),
              subtitle: Text(
                '${item.container!.displayName}/${item.relativePath}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: sheetContext.l10n.remove,
                onPressed: () {
                  setState(() => _selected.remove(picked[i].key));
                  if (_selected.isEmpty) {
                    Navigator.pop(sheetContext);
                  } else {
                    setSheetState(() {});
                  }
                },
              ),
            );
          },
        );
      },
    ),
  );
}
