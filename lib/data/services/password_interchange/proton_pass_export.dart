/// Writes a Proton Pass export: the .zip that Pass imports, holding
/// `Proton Pass/data.json` and the attached files.
library;

import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/passkey_import.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_passkey.dart';
import 'package:vaultexplorer/data/services/password_interchange/zip_archive.dart';

const kProtonPassData = 'Proton Pass/data.json';
String protonPassFile(String name) => 'Proton Pass/files/$name';

/// Identity fields this app has no built-in name for.
const kProtonIdentityLabels = {
  'gender': 'Gender',
  'organization': 'Organization',
  'floor': 'Floor',
  'county': 'County',
  'secondPhoneNumber': 'Second phone number',
  'website': 'Website',
  'xHandle': 'X handle',
  'linkedin': 'LinkedIn',
  'reddit': 'Reddit',
  'facebook': 'Facebook',
  'yahoo': 'Yahoo',
  'instagram': 'Instagram',
  'company': 'Company',
  'jobTitle': 'Job title',
  'personalWebsite': 'Personal website',
  'workPhoneNumber': 'Work phone number',
  'workEmail': 'Work email',
};

/// The top folder of each record becomes a vault, deeper ones Pass folders.
Uint8List protonPassArchive(List<ExchangeRecord> records) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final files = <String, Uint8List>{};
  final vaults = <String, ({String id, Map<String, Map<String, Object?>> folders, List<Object> items})>{};

  for (final record in records) {
    final path = record.folderPath;
    final vault = vaults.putIfAbsent(
      path.isEmpty ? 'VaultExplorer' : path.first,
      () => (id: randomUuid(), folders: {}, items: []),
    );
    String? folderId;
    final walked = <String>[];
    for (final name in path.skip(1)) {
      walked.add(name);
      final parent = folderId;
      folderId = vault.folders.putIfAbsent(
        walked.join('\x00'),
        () => {'folderId': randomUuid(), 'parentFolderId': parent, 'name': name},
      )['folderId'] as String;
    }

    final attached = <String>[];
    for (final attachment in record.attachments) {
      final base = attachment.name.replaceAll(RegExp(r'[/\\]'), '_');
      // Two items can hold files of the same name: the later one is numbered.
      var name = base;
      for (var n = 2; files.containsKey(protonPassFile(name)); n++) {
        name = '$n-$base';
      }
      final Uint8List data;
      try {
        data = attachment.bytes;
      } on FormatException {
        throw PasswordFileFormatException(
          'The file "${attachment.name}" on "${record.title}" is damaged and can\'t be exported.',
        );
      }
      files[protonPassFile(name)] = data;
      attached.add(name);
    }

    final (type, content, note, extras) = _content(record, now);
    vault.items.add({
      'itemId': randomUuid(),
      'shareId': vault.id,
      'folderId': folderId,
      'data': {
        'metadata': {'name': record.title, 'note': note, 'itemUuid': randomUuid()},
        'extraFields': extras,
        'type': type,
        'content': content,
      },
      'state': 1,
      'aliasEmail': null,
      'contentFormatVersion': 6,
      'createTime': now,
      'modifyTime': now,
      'pinned': false,
      if (attached.isNotEmpty) 'files': attached,
    });
  }

  return storedZip({
    kProtonPassData: jsonBytes({
      'encrypted': false,
      'userId': '',
      // Below 1.18.0 Pass would treat the file as an older layout.
      'version': '1.32.0',
      'vaults': {
        for (final MapEntry(key: name, value: vault) in vaults.entries)
          vault.id: {
            'name': name,
            'description': '',
            'display': {'color': 0, 'icon': 0},
            'folders': vault.folders.values.toList(),
            'items': vault.items,
          },
      },
    }),
    ...files,
  });
}

/// The Pass type, content and note of [record], and whatever Pass has no place
/// for as extra fields, so nothing is left behind.
(String, Map<String, Object?>, String, List<Object>) _content(ExchangeRecord record, int now) {
  final fields = Map<String, String>.of(record.fields);
  String take(String key) => fields.remove(key) ?? '';
  var type = 'note';
  var content = <String, Object?>{};
  var note = take('notes');

  switch (record.type) {
    case VaultItemType.password || VaultItemType.authenticator:
      type = 'login';
      final account = record.type == VaultItemType.authenticator ? take('account') : '';
      var username = take('username');
      if (username.isEmpty) username = account;
      var email = take('Email');
      if (email.isEmpty && username.contains('@')) (email, username) = (username, '');
      final urls = websitesOf(fields);
      fields.removeWhere((key, _) => key == kUrlFieldKey || isAdditionalWebsiteKey(key));

      var totpUri = '';
      final otp = otpEntryOf(record);
      if (otp != null) {
        take('totp_secret');
        kTotpSettingKeys.forEach(fields.remove);
        if (otp.config.kind == OtpKind.hotp) {
          // Pass makes no counter-based codes: keep the whole URI aside.
          fields['totp_secret'] = otpAuthUri(otp);
        } else {
          totpUri = otpAuthUri(otp);
        }
      }

      final passkeys = <Object>[];
      for (final passkey in passkeysOf(fields)) {
        final written = protonPasskey(fields, passkey.slot, createdAt: now);
        if (written == null) continue;
        passkeys.add(written);
        dropCarriedPasskey(fields, passkey.slot, {...kCarriedPasskeyKeys, kPasskeyPrfKey});
      }
      content = {
        'itemEmail': email,
        'itemUsername': username,
        'password': take('password'),
        'urls': urls,
        'totpUri': totpUri,
        'passkeys': passkeys,
      };

    case VaultItemType.paymentCard:
      type = 'creditCard';
      content = {
        'cardholderName': take('cardholder'),
        'cardType': 0,
        'number': take('number'),
        'verificationNumber': take('cvv'),
        'expirationDate': _expiry(take('expiry')),
        'pin': take('pin'),
      };

    case VaultItemType.identity:
      type = 'identity';
      content = {
        'fullName': take('full_name'),
        'email': take('email'),
        'phoneNumber': take('phone'),
        'firstName': take('First name'),
        'middleName': take('Middle name'),
        'lastName': take('Last name'),
        'birthdate': take('dob'),
        'streetAddress': take('address'),
        'zipOrPostalCode': '',
        'city': '',
        'stateOrProvince': '',
        'countryOrRegion': '',
        'socialSecurityNumber': take('national_id'),
        'passportNumber': take('passport_no'),
        'licenseNumber': take('drivers_license'),
        for (final MapEntry(key: key, value: label) in kProtonIdentityLabels.entries)
          key: take(label),
        'extraPersonalDetails': const <Object>[],
        'extraAddressDetails': const <Object>[],
        'extraContactDetails': const <Object>[],
        'extraWorkDetails': const <Object>[],
        'extraSections': const <Object>[],
      };

    case VaultItemType.secureNote:
      note = [take('content'), note].where((s) => s.isNotEmpty).join('\n\n');

    case VaultItemType.bankAccount || VaultItemType.softwareLicense:
      // Pass has no such types: a note, with every value as a field.
      break;
  }

  final extras = [
    for (final MapEntry(key: key, value: value) in fields.entries)
      if (value.isNotEmpty)
        {
          'fieldName': key,
          'type': isSecretExchangeKey(key) || record.hiddenFields.contains(key) || key == 'totp_secret'
              ? 'hidden'
              : 'text',
          'data': {'content': value},
        },
  ];
  return (type, content, note, extras);
}

/// Pass writes card expiry as YYYY-MM; this app as MM/YY.
String _expiry(String value) {
  final match = RegExp(r'^(\d{1,2})\s*/\s*(\d{2}|\d{4})$').firstMatch(value.trim());
  if (match == null) return value;
  final year = match[2]!.length == 2 ? '20${match[2]}' : match[2]!;
  return '$year-${match[1]!.padLeft(2, '0')}';
}
