import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/zip_archive.dart';

/// PKCS#8 framing of a P-256 key around a throwaway scalar, without the
/// optional public point.
final _der = [
  0x30, 0x41, 0x02, 0x01, 0x00, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, //
  0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, 0x04, 0x27, 0x30, 0x25,
  0x02, 0x01, 0x01, 0x04, 0x20, ...List<int>.generate(32, (i) => i + 1),
];

final _login = ExchangeRecord(
  type: VaultItemType.password,
  title: 'Bank',
  folderPath: const ['Work', 'Money'],
  fields: {
    'username': 'jane',
    'password': 'S3cret!',
    'url': 'https://bank.example',
    'notes': 'a note',
    'totp_secret': 'JBSWY3DPEHPK3PXP',
    'PIN': '1234',
    kPasskeyUsernameKey: 'jane',
    kPasskeyPrivateKeyKey:
        '-----BEGIN PRIVATE KEY-----\n${base64Encode(_der)}\n-----END PRIVATE KEY-----',
    kPasskeyCredentialIdKey: 'AQIDBAUGBwgJCgsMDQ4PEA',
    kPasskeyUserHandleKey: 'dXNlci0x',
    kPasskeyRelyingPartyKey: 'bank.example',
  },
  attachments: [ItemAttachment.fromBytes('codes.txt', utf8.encode('one two'))],
);

void main() {
  const codec = ProtonJsonCodec();

  test('a login keeps its password, code, passkey, folder and file', () async {
    final file = await codec.encode([_login]);
    expect(isZip(file), isTrue);
    expect(codec.looksLikeThisFormat(fileName: 'vault-passwords.zip', bytes: file), isTrue);

    final back = await codec.decode(file);
    expect(back.warnings, isEmpty);
    final record = back.records.single;
    for (final key in ['username', 'password', 'url', 'notes', 'PIN', kPasskeyRelyingPartyKey,
        kPasskeyCredentialIdKey, kPasskeyUserHandleKey]) {
      expect(record.fields[key], _login.fields[key], reason: key);
    }
    expect(record.fields['totp_secret'], contains('JBSWY3DPEHPK3PXP'));
    expect(passkeysOf(record.fields), hasLength(1));
    expect(record.folderPath, ['Work', 'Money']);
    expect(record.attachments.single.name, 'codes.txt');
    expect(utf8.decode(record.attachments.single.bytes), 'one two');
  });

  test('a passkey Proton cannot hold stays as fields and is counted', () async {
    final other = ExchangeRecord(
      type: VaultItemType.password,
      title: 'Other',
      fields: {..._login.fields, kPasskeyPrivateKeyKey: 'not a P-256 key'},
    );
    expect(codec.unusablePasskeys(other), 1);
    final back = await codec.decode(await codec.encode([other]));
    expect(back.records.single.fields[kPasskeyPrivateKeyKey], 'not a P-256 key');
  });

  test('cards, identities and notes come back as what they were', () async {
    final records = [
      ExchangeRecord(type: VaultItemType.paymentCard, title: 'Visa', fields: {
        'cardholder': 'Jane', 'number': '4111111111111111', 'expiry': '02/29', 'cvv': '123',
      }),
      ExchangeRecord(type: VaultItemType.identity, title: 'Me', fields: {
        'full_name': 'Jane Doe', 'dob': '1990-01-01', 'address': '1 High St',
      }),
      ExchangeRecord(type: VaultItemType.secureNote, title: 'Note', fields: {'content': 'text'}),
    ];
    final back = await codec.decode(await codec.encode(records));
    expect(back.records.map((r) => r.type).toList(), records.map((r) => r.type).toList());
    for (var i = 0; i < records.length; i++) {
      for (final entry in records[i].fields.entries) {
        expect(back.records[i].fields[entry.key], entry.value, reason: entry.key);
      }
    }
  });
}
