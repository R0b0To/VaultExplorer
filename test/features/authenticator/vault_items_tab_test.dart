import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_search.dart';
import 'package:vaultexplorer/features/authenticator/widgets/vault_items_tab.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final vault = MountedContainer(
    volId: 1,
    uri: 'file:///vault.hc',
    displayName: 'Vault',
    rootFiles: const [],
    mountedAt: DateTime(2026, 1, 1),
    totalSpace: 1000000,
    freeSpace: 500000,
  );

  final items = [
    for (final t in VaultItemType.values)
      VaultItemEntry(
        container: vault,
        relativePath: '${t.name}.${t.name}',
        item: VaultItem.create(t, t.name),
      ),
  ];

  testWidgets('filter pills hide checkmarks and wrap within container width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    VaultItemType? picked = VaultItemType.values.first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: VaultItemsTab(
            items: items,
            vaults: [vault],
            scanning: false,
            query: '',
            type: VaultItemType.values.first,
            volId: null,
            sort: VaultItemSort.name,
            selectedId: null,
            onTypeChanged: (t) => picked = t,
            onVaultChanged: (_) {},
            onSortChanged: (_) {},
            onOpen: (_) {},
            onCopyField: (_, _, _) {},
            onCopyCode: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
    expect(chips.length, VaultItemType.values.length + 1);
    for (final chip in chips) {
      expect(chip.showCheckmark, isFalse);
    }

    // No horizontal scroll container hides trailing pills, and every chip fits
    // within the viewport width.
    for (final type in VaultItemType.values) {
      final finder = find.widgetWithText(ChoiceChip, type.label(l10n));
      expect(finder, findsOneWidget);
      final rect = tester.getRect(finder);
      expect(rect.right, lessThanOrEqualTo(420));
      await tester.tap(finder);
      await tester.pump();
      expect(picked, type);
    }
  });
}
