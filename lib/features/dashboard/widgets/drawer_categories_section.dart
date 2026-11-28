import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_arrange_sheet.dart';
import 'package:vaultexplorer/features/dashboard/widgets/drawer_group.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/browser/models/file_category_presentation.dart';
import 'package:vaultexplorer/features/dashboard/widgets/category_shortcuts_editor.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/core/widgets/menus/context_menu_region.dart';

/// The drawer's CATEGORIES section: compact shortcuts that open a
/// category tab gathering one kind of file from every storage.
///
/// What it shows is the user's choice (see [CategoryShortcutsEditor]); hiding
/// a shortcut here never touches the category or any file. Long-pressing any
/// shortcut opens that editor in a bottom sheet.
class DrawerCategoriesSection extends ConsumerWidget {
  const DrawerCategoriesSection({
    super.key,
    required this.primaryLocalContainer,
    required this.currentVolId,
    required this.onOpenLocalStorage,
    required this.onSelectContainer,
    this.onOpenCategory,
    this.includeVaults = true,
    this.docked = false,
  });

  final MountedContainer? primaryLocalContainer;
  final int? currentVolId;
  final VoidCallback? onOpenLocalStorage;
  final ValueChanged<MountedContainer>? onSelectContainer;
  final ValueChanged<FileCategory>? onOpenCategory;

  /// False in the decoy file manager, where vaults do not exist as far as the
  /// screen can tell: the shortcuts then gather only from phone storage and
  /// storage locations, and nothing mentions vaults.
  final bool includeVaults;

  /// True when the menu is a docked sidebar: there is no modal drawer to close
  /// before navigating, and popping the route would leave the app shell.
  final bool docked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      appSettingsControllerProvider.select((s) => s.settings),
    );
    if (!settings.categoryShortcutsEnabled) return const SizedBox.shrink();
    final hidden = settings.hiddenCategoryShortcuts.toSet();
    final categories = [
      for (final c in FileCategory.orderedFrom(settings.categoryShortcutOrder))
        if (!hidden.contains(c.storageKey)) c,
    ];
    if (categories.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return DrawerGroup(
      children: [
        // Long-press / right-click the title to rearrange the menu's blocks
        // (in the decoy menu the sheet lists only what that menu has).
        ContextMenuRegion(
          onOpen: (_) =>
              showDrawerArrangeSheet(context, includeVaults: includeVaults),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: touchOnlyLongPress(
              () => showDrawerArrangeSheet(context, includeVaults: includeVaults),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Text(
                l10n.categoriesSectionTitle.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ),
        for (final category in categories)
          ContextMenuRegion(
            onOpen: (_) => _manage(context),
            child: ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            leading: Icon(category.icon, color: cs.onSurfaceVariant),
            title: Text(
              category.label(l10n),
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            onTap: () => _open(context, category),
            onLongPress: touchOnlyLongPress(() => _manage(context)),
            ),
          ),
      ],
    );
  }

  void _manage(BuildContext context) {
    showAdaptiveSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context.l10n.categoryShortcutsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            CategoryShortcutsEditor(showVaultOptions: includeVaults),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, FileCategory category) {
    final onOpen = onOpenCategory;
    if (onOpen == null) return;
    if (!docked) Navigator.pop(context); // close the drawer
    onOpen(category);
  }
}
