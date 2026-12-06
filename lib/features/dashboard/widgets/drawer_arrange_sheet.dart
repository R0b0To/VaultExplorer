import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/models/drawer_section.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

/// Opens the sheet where the side menu's blocks are put in the order the user
/// wants. Reached from the menu itself (long-press a block's title) and from
/// Settings.
///
/// [includeVaults] is false in the decoy file manager, whose menu has only the
/// storage and category blocks: the sheet then lists just those two, so
/// nothing in it mentions vaults.
Future<void> showDrawerArrangeSheet(
  BuildContext context, {
  bool includeVaults = true,
}) {
  return showAdaptiveSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        SafeArea(child: DrawerSectionsEditor(includeVaults: includeVaults)),
  );
}

/// Drag handles to reorder the side menu's blocks.
///
/// A block that is switched off elsewhere (storage locations, category
/// shortcuts, the Authenticator) is not listed, but keeps its place in the
/// stored order for when it is switched back on. Only the menu changes: no
/// vault, storage or file is touched.
class DrawerSectionsEditor extends ConsumerWidget {
  const DrawerSectionsEditor({super.key, this.includeVaults = true});

  /// False in the decoy file manager: only the storage and category blocks
  /// exist there, and storage is always shown.
  final bool includeVaults;

  String _label(BuildContext context, DrawerSection section) {
    final l10n = context.l10n;
    return switch (section) {
      DrawerSection.vaults => l10n.vaultsSectionTitle,
      DrawerSection.bookmarks => l10n.drawerBookmarksSectionTitle,
      DrawerSection.storage => l10n.storageLocationsTitle,
      DrawerSection.categories => l10n.categoriesSectionTitle,
      DrawerSection.authenticator => l10n.authenticatorScreenTitle,
    };
  }

  IconData _icon(DrawerSection section) => switch (section) {
    DrawerSection.vaults => Icons.shield_rounded,
    DrawerSection.bookmarks => Icons.bookmarks_outlined,
    DrawerSection.storage => Icons.sd_storage_rounded,
    DrawerSection.categories => Icons.category_rounded,
    DrawerSection.authenticator => Icons.verified_user_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings),
    );
    final notifier = ref.read(appSettingsControllerProvider.notifier);
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final order = DrawerSection.orderedFrom(settings.drawerSectionOrder);
    final visible = [
      for (final section in order)
        if (includeVaults
            ? switch (section) {
                DrawerSection.storage => settings.showStorageLocationsInDrawer,
                DrawerSection.categories => settings.categoryShortcutsEnabled,
                DrawerSection.authenticator => settings.enableAuthenticator,
                _ => true,
              }
            : switch (section) {
                DrawerSection.storage => true,
                DrawerSection.categories => settings.categoryShortcutsEnabled,
                _ => false,
              })
          section,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(
            l10n.drawerArrangeTitle,
            style: textTheme.titleMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.drawerArrangeHint,
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        Flexible(
          child: ReorderableListView(
            shrinkWrap: true,
            buildDefaultDragHandles: false,
            onReorderItem: (oldIndex, newIndex) {
              final next = DrawerSection.reordered(
                order: order,
                visible: visible,
                oldIndex: oldIndex,
                // onReorderItem passes an index already adjusted for the removed item;
                // DrawerSection.reordered() takes onReorder's raw one.
                newIndex: oldIndex < newIndex ? newIndex + 1 : newIndex,
              );
              notifier.updateSettings(
                (s) => s.copyWith(
                  drawerSectionOrder: [for (final x in next) x.storageKey],
                ),
              );
            },
            children: [
              for (var i = 0; i < visible.length; i++)
                ListTile(
                  key: ValueKey(visible[i].storageKey),
                  contentPadding: const EdgeInsets.only(left: 16, right: 8),
                  leading: Icon(_icon(visible[i]), color: scheme.primary),
                  title: Text(_label(context, visible[i])),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: Icon(Icons.restart_alt_rounded, color: scheme.primary),
          title: Text(l10n.drawerArrangeRestore),
          onTap: () => notifier.updateSettings(
            (s) => s.copyWith(drawerSectionOrder: DrawerSection.defaultOrderKeys),
          ),
        ),
      ],
    );
  }
}
