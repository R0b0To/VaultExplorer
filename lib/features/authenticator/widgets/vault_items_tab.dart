import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_search.dart';
import 'package:vaultexplorer/features/authenticator/widgets/authenticator_empty_state.dart';

/// Every item of every unlocked vault in one list, with type and vault
/// filters, sorting and a quick-copy menu per row.
class VaultItemsTab extends StatelessWidget {
  final List<VaultItemEntry> items;
  final List<MountedContainer> vaults;
  final bool scanning;
  final String query;
  final VaultItemType? type;
  final int? volId;
  final VaultItemSort sort;
  final String? selectedId;
  final ValueChanged<VaultItemType?> onTypeChanged;
  final ValueChanged<int?> onVaultChanged;
  final ValueChanged<VaultItemSort> onSortChanged;
  final ValueChanged<VaultItemEntry> onOpen;
  final void Function(VaultItemEntry entry, String label, String value)
      onCopyField;
  final ValueChanged<VaultItemEntry> onCopyCode;

  const VaultItemsTab({
    super.key,
    required this.items,
    required this.vaults,
    required this.scanning,
    required this.query,
    required this.type,
    required this.volId,
    required this.sort,
    required this.selectedId,
    required this.onTypeChanged,
    required this.onVaultChanged,
    required this.onSortChanged,
    required this.onOpen,
    required this.onCopyField,
    required this.onCopyCode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      if (scanning) return const Center(child: CircularProgressIndicator());
      return AuthenticatorEmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.itemsEmptyStateTitle,
        message: l10n.itemsEmptyStateMessage,
      );
    }

    final present = {for (final e in items) e.item.type};
    final types = VaultItemType.values.where(present.contains).toList();
    // A filter whose items are gone (vault locked, item deleted) lapses.
    final activeType = present.contains(type) ? type : null;
    final activeVolId = vaults.any((v) => v.volId == volId) ? volId : null;
    final visible = filterVaultItems(
      items,
      l10n: l10n,
      query: query,
      type: activeType,
      volId: activeVolId,
      sort: sort,
    );
    final vaultNames = {for (final v in vaults) v.volId: v.displayName};

    return Column(
      children: [
        _FilterBar(
          types: types,
          type: activeType,
          vaults: vaults,
          volId: activeVolId,
          sort: sort,
          onTypeChanged: onTypeChanged,
          onVaultChanged: onVaultChanged,
          onSortChanged: onSortChanged,
        ),
        if (scanning) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: visible.isEmpty
              ? AuthenticatorEmptyState(
                  icon: Icons.search_off_rounded,
                  message: l10n.noResultsTitle,
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppSpacing.pagePadding,
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final entry = visible[index];
                    return _ItemTile(
                      key: ValueKey(entry.id),
                      entry: entry,
                      vaultName: vaults.length > 1
                          ? vaultNames[entry.container.volId]
                          : null,
                      selected: entry.id == selectedId,
                      onOpen: () => onOpen(entry),
                      onCopyField: (label, value) =>
                          onCopyField(entry, label, value),
                      onCopyCode: () => onCopyCode(entry),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<VaultItemType> types;
  final VaultItemType? type;
  final List<MountedContainer> vaults;
  final int? volId;
  final VaultItemSort sort;
  final ValueChanged<VaultItemType?> onTypeChanged;
  final ValueChanged<int?> onVaultChanged;
  final ValueChanged<VaultItemSort> onSortChanged;

  /// Stands in for "all vaults" in the menu: a null value there would read
  /// as the menu being dismissed.
  static const _allVaults = -1;

  const _FilterBar({
    required this.types,
    required this.type,
    required this.vaults,
    required this.volId,
    required this.sort,
    required this.onTypeChanged,
    required this.onVaultChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    Widget chip(String label, VaultItemType? value) => ChoiceChip(
          label: Text(label),
          selected: type == value,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onSelected: (_) => onTypeChanged(value),
        );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  chip(l10n.itemsFilterAll, null),
                  for (final t in types) chip(t.label(l10n), t),
                ],
              ),
            ),
          ),
          if (vaults.length > 1)
            PopupMenuButton<int>(
              tooltip: l10n.itemsAllVaults,
              icon: Icon(
                Icons.folder_shared_outlined,
                color: volId == null ? null : cs.primary,
              ),
              initialValue: volId ?? _allVaults,
              onSelected: (v) => onVaultChanged(v == _allVaults ? null : v),
              itemBuilder: (_) => [
                PopupMenuItem(value: _allVaults, child: Text(l10n.itemsAllVaults)),
                for (final v in vaults)
                  PopupMenuItem(value: v.volId, child: Text(v.displayName)),
              ],
            ),
          PopupMenuButton<VaultItemSort>(
            tooltip: l10n.sortOptionsTooltip,
            icon: const Icon(Icons.sort_rounded),
            initialValue: sort,
            onSelected: onSortChanged,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: VaultItemSort.name,
                child: Text(l10n.sortContainersModeNameAZ),
              ),
              PopupMenuItem(
                value: VaultItemSort.modified,
                child: Text(l10n.itemsSortRecentlyModified),
              ),
              PopupMenuItem(
                value: VaultItemSort.newest,
                child: Text(l10n.sortContainersModeNewest),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final VaultItemEntry entry;
  final String? vaultName;
  final bool selected;
  final VoidCallback onOpen;
  final void Function(String label, String value) onCopyField;
  final VoidCallback onCopyCode;

  const _ItemTile({
    super.key,
    required this.entry,
    required this.vaultName,
    required this.selected,
    required this.onOpen,
    required this.onCopyField,
    required this.onCopyCode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    final item = entry.item;
    final color = vaultColorForExt(item.type.name) ?? cs.primary;
    final summary = itemSummary(item, l10n);
    final subtitle = [
      summary.isEmpty ? item.type.label(l10n) : summary,
      ?vaultName,
    ].join(' • ');
    final fields = copyableFields(item, l10n);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: cs.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: selected
            ? BorderSide(color: cs.primary, width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            vaultIconForExt(item.type.name) ?? Icons.lock_rounded,
            size: 20,
            color: color,
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (item.bookmark) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.star_rounded,
                size: AppIconSize.inline,
                color: context.semanticColors.bookmark,
              ),
            ],
          ],
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: fields.isEmpty && !entry.hasTotp
            ? null
            : PopupMenuButton<VoidCallback>(
                tooltip: l10n.copy,
                icon: const Icon(Icons.copy_rounded, size: 20),
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  if (entry.hasTotp)
                    PopupMenuItem(
                      value: onCopyCode,
                      child: Text(
                        l10n.copyFieldTooltip(l10n.authenticatorCodeLabel),
                      ),
                    ),
                  for (final field in fields)
                    PopupMenuItem(
                      value: () => onCopyField(field.label, field.value),
                      child: Text(l10n.copyFieldTooltip(field.label)),
                    ),
                ],
              ),
        onTap: onOpen,
      ),
    );
  }
}
