/// Search, filtering and sorting for the Authenticator screen's Items tab.
library;

import 'package:vaultexplorer/core/utils/natural_sort.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

enum VaultItemSort { name, modified, newest }

/// The text of [item] that search may look at: its title, type, and the
/// non-secret fields of its template. Fields outside the template (passkey
/// material, imported custom fields) are never searched, since they may be
/// secret; a login's further websites and the sites of its passkeys are the
/// exceptions.
String searchableText(VaultItem item, AppLocalizations l10n) => [
      item.title,
      item.type.label(l10n),
      for (final field in item.vaultFields(l10n))
        if (field.type != FieldType.secret && field.type != FieldType.select)
          field.value,
      if (item.type == VaultItemType.password) ...websitesOf(item.fields),
      for (final passkey in passkeysOf(item.fields)) passkey.relyingParty,
    ].join('\n').toLowerCase();

/// Items matching every word of [query] and the [type]/[volId] filters,
/// in [sort] order.
List<VaultItemEntry> filterVaultItems(
  List<VaultItemEntry> items, {
  required AppLocalizations l10n,
  String query = '',
  VaultItemType? type,
  int? volId,
  VaultItemSort sort = VaultItemSort.name,
}) {
  final terms = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((t) => t.isEmpty);
  final result = items.where((e) {
    if (type != null && e.item.type != type) return false;
    if (volId != null && e.container.volId != volId) return false;
    if (terms.isEmpty) return true;
    final text = searchableText(e.item, l10n);
    return terms.every(text.contains);
  }).toList();

  int byName(VaultItemEntry a, VaultItemEntry b) => naturalCompare(
        a.item.title.toLowerCase(),
        b.item.title.toLowerCase(),
      );

  result.sort((a, b) {
    final order = switch (sort) {
      VaultItemSort.name => 0,
      VaultItemSort.modified => b.item.updatedAt.compareTo(a.item.updatedAt),
      VaultItemSort.newest => b.item.createdAt.compareTo(a.item.createdAt),
    };
    return order != 0 ? order : byName(a, b);
  });
  return result;
}

/// The line shown under an item's title: its first filled-in descriptive
/// field (username, cardholder, issuer...), or empty.
String itemSummary(VaultItem item, AppLocalizations l10n) {
  const shown = {
    FieldType.text,
    FieldType.email,
    FieldType.url,
    FieldType.phone,
  };
  for (final field in item.vaultFields(l10n)) {
    if (shown.contains(field.type) && field.value.trim().isNotEmpty) {
      return field.value.trim();
    }
  }
  return '';
}

/// The fields offered in an item's quick-copy menu. The TOTP secret is left
/// out (the menu offers the current code instead), as are free-form notes,
/// except a secure note's own text.
List<VaultField> copyableFields(VaultItem item, AppLocalizations l10n) => [
      for (final field in item.vaultFields(l10n))
        if (field.value.isNotEmpty &&
            field.key != 'totp_secret' &&
            field.key != 'hotp_counter' &&
            field.type != FieldType.select &&
            (field.type != FieldType.multiline || field.key == 'content'))
          field,
    ];
