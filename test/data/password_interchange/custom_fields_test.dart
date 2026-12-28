import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/bitwarden_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/csv_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/kdbx_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_json_codec.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

Future<ExchangeRecord> _proton(
  String type,
  Map<String, Object?> content, {
  String note = '',
  List<Object> extraFields = const [],
  String? aliasEmail,
}) async {
  final file = _bytes(jsonEncode({
    'vaults': {
      'v1': {
        'name': 'Personal',
        'items': [
          {
            'data': {
              'metadata': {'name': 'Item', 'note': note},
              'extraFields': extraFields,
              'type': type,
              'content': content,
            },
            'aliasEmail': aliasEmail,
          },
        ],
      },
    },
  }));
  return (await const ProtonJsonCodec().decode(file)).records.single;
}

Map<String, Object> _extra(String name, String type, String value) => {
      'fieldName': name,
      'type': type,
      'data': {type == 'totp' ? 'totpUri' : 'content': value},
    };

ExchangeRecord _login() => ExchangeRecord(
      type: VaultItemType.password,
      title: 'Site',
      fields: {
        'username': 'alice',
        'password': 'pw',
        'Title': 'custom title',
        'Recovery code': 'abc',
      },
      hiddenFields: {'Recovery code'},
    );

void main() {
  group('item model', () {
    test('keysFor lists the same keys as the templates', () {
      final l10n = AppLocalizationsEn();
      for (final type in VaultItemType.values) {
        expect(
          VaultItemTemplate.keysFor(type),
          {for (final t in VaultItemTemplate.fieldsFor(type, l10n)) t['key']},
          reason: '$type',
        );
      }
    });

    test('custom fields leave out template and internal keys', () {
      final item = _login().toVaultItem().copyWithFields(
        {
          'username': 'alice',
          'issuer': 'Site',
          'totp_digits': '8',
          'android_apps': 'a.b',
          'KPEX_PASSKEY_RELYING_PARTY': 'site.example',
          'PIN': '1234',
        },
        'Site',
      );
      expect(item.customFields().map((f) => f.key), ['PIN']);
    });

    test('hidden names survive saving and loading', () {
      final item = VaultItem.fromJson(_login().toVaultItem().toJson());
      expect(item.hiddenFields, {'Recovery code'});
      final byName = {for (final f in item.customFields()) f.key: f.type};
      expect(byName, {'Title': FieldType.text, 'Recovery code': FieldType.secret});
    });

    test('a removed field is no longer listed as hidden', () {
      final item = _login().toVaultItem().copyWithFields({'username': 'a'}, 'Site');
      expect(item.hiddenFields, isEmpty);
    });

    test('the copy of a note older imports left behind is dropped', () {
      final item = VaultItem.fromJson({
        'id': '1',
        'type': 'secureNote',
        'fields': {'content': 'text', 'notes': 'text'},
      });
      expect(item.fields, {'content': 'text'});
    });

    test('a secret on a type without a field for it is masked', () {
      final item = ExchangeRecord(
        type: VaultItemType.secureNote,
        title: 'Bank',
        fields: {'iban': 'DE00'},
      ).toVaultItem();
      expect(item.hiddenFields, {'iban'});
    });

    test('an imported field never overwrites a different value', () {
      final fields = {'url': '', 'pin': '1'};
      expect(addImportedField(fields, 'url', 'a'), 'url');
      expect(addImportedField(fields, 'pin', '2'), 'pin (2)');
      expect(addImportedField(fields, 'pin', '1'), 'pin');
      expect(addImportedField(fields, 'empty', ''), isNull);
      expect(fields, {'url': 'a', 'pin': '1', 'pin (2)': '2'});
    });
  });

  group('Proton Pass item types', () {
    test('card expiry is converted from YYYY-MM', () async {
      final record = await _proton('creditCard', {
        'cardholderName': 'Alice',
        'number': '4111111111111111',
        'verificationNumber': '123',
        'expirationDate': '2029-03',
        'pin': '0000',
      });
      expect(record.type, VaultItemType.paymentCard);
      expect(record.fields['expiry'], '03/29');
      expect(record.fields['cvv'], '123');
      expect(record.fields['pin'], '0000');
    });

    test('identity fills the form and keeps everything else', () async {
      final record = await _proton(
        'identity',
        {
          'fullName': 'Alice Example',
          'firstName': 'Alice',
          'lastName': 'Example',
          'birthdate': '1990-01-02',
          'socialSecurityNumber': '123-45',
          'streetAddress': '1 Main St',
          'city': 'Town',
          'company': 'Acme',
          'extraContactDetails': [_extra('Signal', 'text', '+39 1')],
          'extraSections': [
            {
              'sectionName': 'Club',
              'sectionFields': [_extra('Member', 'hidden', 'M1')],
            },
          ],
        },
        note: 'hi',
      );
      expect(record.type, VaultItemType.identity);
      expect(record.fields['full_name'], 'Alice Example');
      expect(record.fields['dob'], '1990-01-02');
      expect(record.fields['national_id'], '123-45');
      expect(record.fields['address'], '1 Main St, Town');
      expect(record.fields['notes'], 'hi');
      expect(record.fields['Company'], 'Acme');
      expect(record.fields['Signal'], '+39 1');
      expect(record.fields['Club: Member'], 'M1');
      expect(record.hiddenFields, {'Club: Member'});
      expect(record.fields.containsKey('First name'), isFalse);
    });

    test('a note keeps its text once', () async {
      final record = await _proton('note', {}, note: 'ssh-ed25519 AAAA');
      expect(record.fields, {'content': 'ssh-ed25519 AAAA'});
    });

    test('an alias becomes a login for that address', () async {
      final record = await _proton('alias', {}, aliasEmail: 'x@alias.example');
      expect(record.type, VaultItemType.password);
      expect(record.fields['username'], 'x@alias.example');
    });

    test('an SSH key keeps both halves, the private one hidden', () async {
      final record = await _proton('sshKey', {
        'privateKey': 'PRIVATE\nKEY\n',
        'publicKey': 'PUBLIC',
        'sections': <Object>[],
      });
      expect(record.type, VaultItemType.secureNote);
      expect(record.fields['Private key'], 'PRIVATE\nKEY\n');
      expect(record.fields['Public key'], 'PUBLIC');
      expect(record.hiddenFields, {'Private key'});
    });

    test('a login keeps extra fields, URLs and an extra-field code', () async {
      final record = await _proton(
        'login',
        {
          'itemUsername': 'alice',
          'password': 'pw',
          'urls': ['https://a.example/', 'https://b.example/'],
        },
        extraFields: [
          _extra('Security answer', 'hidden', 'blue'),
          _extra('2FA', 'totp', 'JBSWY3DPEHPK3PXP'),
        ],
      );
      expect(record.fields['url'], 'https://a.example/');
      expect(record.fields['KP2A_URL'], 'https://b.example/');
      expect(record.fields['Security answer'], 'blue');
      expect(record.fields['totp_secret'], 'JBSWY3DPEHPK3PXP');
      expect(record.fields.containsKey('2FA'), isFalse);
      expect(record.hiddenFields, {'Security answer'});
    });
  });

  group('round trips', () {
    test('Bitwarden keeps hidden fields', () async {
      const codec = BitwardenJsonCodec();
      final record = (await codec.decode(await codec.encode([_login()]))).records.single;
      expect(record.fields['Recovery code'], 'abc');
      expect(record.fields['Title'], 'custom title');
      expect(record.hiddenFields, {'Recovery code'});
    });

    test('CSV keeps hidden fields', () async {
      const codec = CsvCodec();
      final record = (await codec.decode(await codec.encode([_login()]))).records.single;
      expect(record.fields['Recovery code'], 'abc');
      expect(record.hiddenFields, {'Recovery code'});
      expect(record.fields.containsKey('_hiddenFields'), isFalse);
    });

    test('CSV keeps a custom "notes" field on a secure note', () async {
      const codec = CsvCodec();
      final file = await codec.encode([
        ExchangeRecord(
          type: VaultItemType.secureNote,
          title: 'N',
          fields: {'content': 'body', 'notes': 'extra'},
        ),
      ]);
      final record = (await codec.decode(file)).records.single;
      expect(record.fields['content'], 'body');
      expect(record.fields['notes'], 'extra');
    });

    test('a CSV login with only an email uses it as the username', () async {
      final file = _bytes(
        'type,name,url,email,username,password\n'
        'login,A,https://a.example,me@a.example,,pw\n'
        'login,B,https://b.example,me@b.example,bob,pw\n',
      );
      final records = (await const CsvCodec().decode(file)).records;
      expect(records[0].fields['username'], 'me@a.example');
      expect(records[0].fields.containsKey('Email'), isFalse);
      expect(records[1].fields['username'], 'bob');
      expect(records[1].fields['Email'], 'me@b.example');
    });

    test('LastPass notes in the extra column are kept', () async {
      final file = _bytes(
        'url,username,password,totp,extra,name,grouping,fav\n'
        'https://a.example,alice,pw,,my notes,A,,0\n',
      );
      final record = (await const CsvCodec().decode(file)).records.single;
      expect(record.fields['notes'], 'my notes');
    });

    test('KDBX keeps protected fields and does not overwrite the title', () async {
      const codec = KdbxCodec();
      final file = await codec.encode([_login()], password: 'test');
      final record = (await codec.decode(file, password: 'test')).records.single;
      expect(record.title, 'Site');
      expect(record.fields['Title (2)'], 'custom title');
      expect(record.fields['Recovery code'], 'abc');
      expect(record.hiddenFields, {'Recovery code'});
    });

    test('KDBX keeps an authenticator account when a custom field is named username', () async {
      const codec = KdbxCodec();
      final file = await codec.encode([
        ExchangeRecord(
          type: VaultItemType.authenticator,
          title: 'Code',
          fields: {
            'account': 'real-account',
            'totp_secret': 'JBSWY3DPEHPK3PXP',
            'username': 'custom-user',
          },
        ),
      ], password: 'test');
      final record = (await codec.decode(file, password: 'test')).records.single;
      expect(record.fields['account'], 'real-account');
      expect(record.fields['username'], 'custom-user');
    });

    test('CSV keeps softwareLicense download_url and strips a leading UTF-8 BOM', () async {
      const codec = CsvCodec();
      final file = await codec.encode([
        ExchangeRecord(
          type: VaultItemType.softwareLicense,
          title: 'Tool',
          fields: {
            'product': 'Tool',
            'license_key': 'KEY-123',
            'download_url': 'https://example.com/download',
          },
        ),
      ]);
      final withBom = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...file]);
      final record = (await codec.decode(withBom)).records.single;
      expect(record.title, 'Tool');
      expect(record.fields['download_url'], 'https://example.com/download');
    });
  });
}
