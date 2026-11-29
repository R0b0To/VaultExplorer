import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/data/models/home_section.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

/// Opens the sheet where the user chooses which sections appear on the Home
/// page and in what order. Reached by long-pressing / right-clicking the Home
/// button in the sidebar drawer, or from Appearance & Interface settings.
Future<void> showHomeArrangeSheet(BuildContext context) {
  return showAdaptiveSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const SafeArea(child: HomeSectionsEditor()),
  );
}

/// Switches and drag handles to show, hide, and reorder the Home page's
/// sections without affecting the sidebar drawer.
class HomeSectionsEditor extends ConsumerWidget {
  const HomeSectionsEditor({super.key});

  String _label(BuildContext context, HomeSection section) {
    final l10n = context.l10n;
    return switch (section) {
      HomeSection.vaults => l10n.vaultsSectionTitle,
      HomeSection.storage => l10n.storageLocationsTitle,
      HomeSection.bookmarks => l10n.drawerBookmarksSectionTitle,
      HomeSection.categories => l10n.categoriesSectionTitle,
    };
  }

  IconData _icon(HomeSection section) => switch (section) {
    HomeSection.vaults => Icons.shield_rounded,
    HomeSection.storage => Icons.sd_storage_rounded,
    HomeSection.bookmarks => Icons.bookmarks_outlined,
    HomeSection.categories => Icons.category_rounded,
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

    final order = HomeSection.orderedFrom(settings.homeSectionOrder);
    final hidden = settings.hiddenHomeSections.toSet();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(
            l10n.homeArrangeTitle,
            style: textTheme.titleMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.homeArrangeHint,
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        Flexible(
          child: ReorderableListView(
            shrinkWrap: true,
            buildDefaultDragHandles: false,
            onReorder: (oldIndex, newIndex) {
              final moved = [...order];
              if (newIndex > oldIndex) newIndex -= 1;
              moved.insert(newIndex, moved.removeAt(oldIndex));
              notifier.updateSettings(
                (s) => s.copyWith(
                  homeSectionOrder: [for (final x in moved) x.storageKey],
                ),
              );
            },
            children: [
              for (var i = 0; i < order.length; i++)
                SwitchListTile(
                  key: ValueKey(order[i].storageKey),
                  contentPadding: const EdgeInsets.only(left: 8, right: 16),
                  secondary: ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Icon(_icon(order[i]), size: 20, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_label(context, order[i]))),
                    ],
                  ),
                  value: !hidden.contains(order[i].storageKey),
                  onChanged: (visible) {
                    final next = {...hidden};
                    visible
                        ? next.remove(order[i].storageKey)
                        : next.add(order[i].storageKey);
                    notifier.updateSettings(
                      (s) => s.copyWith(hiddenHomeSections: next.toList()),
                    );
                  },
                ),
            ],
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: Icon(Icons.restart_alt_rounded, color: scheme.primary),
          title: Text(l10n.homeArrangeRestore),
          onTap: () => notifier.updateSettings(
            (s) => s.copyWith(
              homeSectionOrder: HomeSection.defaultOrderKeys,
              hiddenHomeSections: const [],
            ),
          ),
        ),
      ],
    );
  }
}