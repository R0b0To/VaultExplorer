import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_search.dart';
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

  VaultItemEntry entry(
    String title,
    VaultItemType type, [
    Map<String, String> fields = const {},
  ]) =>
      VaultItemEntry(
        container: vault,
        relativePath: '$title.${type.name}',
        item: VaultItem.create(type, title).copyWithFields(fields, title),
      );

  List<String> titles(List<VaultItemEntry> list) =>
      [for (final e in list) e.item.title];

  final items = [
    entry('Site 10', VaultItemType.password, {
      'username': 'alice@example.com',
      'password': 'hunter2',
      'totp_secret': 'JBSWY3DPEHPK3PXP',
      'imported_custom': 'hidden-value',
    }),
    entry('Site 2', VaultItemType.password, {'url': 'https://example.org'}),
    entry('Wifi', VaultItemType.secureNote, {'content': 'router in the hall'}),
  ];

  test('sorts names naturally', () {
    expect(
      titles(filterVaultItems(items, l10n: l10n)),
      ['Site 2', 'Site 10', 'Wifi'],
    );
  });

  test('matches every word across non-secret fields', () {
    expect(
      titles(filterVaultItems(items, l10n: l10n, query: 'SITE alice')),
      ['Site 10'],
    );
    expect(
      titles(filterVaultItems(items, l10n: l10n, query: 'router')),
      ['Wifi'],
    );
  });

  test('never matches secrets or non-template fields', () {
    for (final q in ['hunter2', 'JBSWY', 'hidden-value']) {
      expect(filterVaultItems(items, l10n: l10n, query: q), isEmpty);
    }
  });

  test('filters by type', () {
    expect(
      titles(filterVaultItems(items, l10n: l10n, type: VaultItemType.secureNote)),
      ['Wifi'],
    );
  });

  test('quick copy leaves out the TOTP secret', () {
    expect(
      [for (final f in copyableFields(items.first.item, l10n)) f.key],
      ['username', 'password'],
    );
  });
}
