import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/bitwarden_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/csv_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/kdbx_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_json_codec.dart';

/// A throwaway passkey (example.com, jane@example.com) written by Proton's own
/// `proton-pass-common` library, as it appears in a Proton Pass JSON export.
const _protonPasskey =
    'gqFj3AHDzIjMo2tlecyGzKNrdHnMgsyhdMymYXNzaWduzKFjzKNFQzLMo2tpZMyQzKNhbGfMgsyhdMymYXNzaWduzKFjzKVFUzI1'
    'Nsyka29wc8yQzKNiaXbMkMyjcGFyzJTMksyCzKF0zKNpbnTMoWPM/8yCzKF0zKNpbnTMoWPMgcylaW5uZXLM3AAQAQAAAAAAAAAA'
    'AAAAAAAAAMySzILMoXTMo2ludMyhY8z+zILMoXTMpWJ5dGVzzKFjzNwAIAzMzMz0zMzMtMzMzL9zWMzMzOXMzMzGzMzMpgTMzMyY'
    'zMzMjCzMzMzMzMzM0MzMzN7MzMytzMzM68zMzOMlV8zMzMDMzMz7IicvDszMzLxXzMzMmmwPzJLMgsyhdMyjaW50zKFjzP3Mgsyh'
    'dMylYnl0ZXPMoWPM3AAgzMzM68zMzJjMzMy6KMzMzLLMzMysJm3MzMyJzMzM5W/MzMyDOh/MzMydzMzMiMzMzK41zMzMtczMzO/M'
    'zMzNzMzM9szMzL5nzMzMqMzMzK87MG7MzMyrzMzMnQ7MksyCzKF0zKNpbnTMoWPM/MyCzKF0zKVieXRlc8yhY8zcACA0aRZJeczM'
    'zKPMzMyLzMzMvMzMzKvMzMz7RXcbzMzMpWpdA8zMzP8zzMzMvMzMzLtbFMzMzJ/MzMzXzMzM3EklW8zMzPJHNcyjY2lkzNwAEC7M'
    'zMyizMzM/czMzPrMzMzJzMzM/szMzPPMzMzZzMzM20EuMczMzMbMzMzczMzMxszMzL7Mo3JpZMyrZXhhbXBsZS5jb23Mo3VoZMyW'
    'dXNlcklkzKNjbnTMwMyjZXh0zIHMq2htYWNfc2VjcmV0zMDMo3VkbsykSmFuZcyidW7MsGphbmVAZXhhbXBsZS5jb22hdgE=';
const _protonCredentialId = 'LqL9-sn-89nbQS4xxtzGvg';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

Uint8List _protonLogin({required List<String> urls, List<Object> passkeys = const []}) =>
    _bytes(jsonEncode({
      'vaults': {
        'v1': {
          'name': 'Personal',
          'items': [
            {
              'data': {
                'metadata': {'name': 'Site', 'note': ''},
                'type': 'login',
                'content': {
                  'itemUsername': 'jane',
                  'password': 'pw',
                  'urls': urls,
                  'passkeys': passkeys,
                },
              },
            },
          ],
        },
      },
    }));

ExchangeRecord _record({List<ItemAttachment> attachments = const []}) {
  final fields = {'username': 'jane', 'password': 'pw'};
  setWebsites(fields, ['https://a.example/', 'https://b.example/', 'https://c.example/']);
  for (final rp in ['a.example', 'b.example']) {
    addPasskey(fields, {
      kPasskeyRelyingPartyKey: rp,
      kPasskeyUsernameKey: 'jane',
      kPasskeyCredentialIdKey: 'id-$rp',
      kPasskeyPrivateKeyKey: 'key-$rp',
    });
  }
  return ExchangeRecord(
    type: VaultItemType.password,
    title: 'Site',
    fields: fields,
    attachments: attachments,
  );
}

void main() {
  group('websites', () {
    test('the first is url and the rest use KeePassXC names', () {
      final fields = {'url': 'old', 'KP2A_URL_7': 'gone'};
      setWebsites(fields, ['a.com', ' b.com ', '', 'a.com', 'c.com']);
      expect(fields, {'url': 'a.com', 'KP2A_URL': 'b.com', 'KP2A_URL_1': 'c.com'});
      expect(websitesOf(fields), ['a.com', 'b.com', 'c.com']);
    });

    test('old "URL 2" fields become websites when an item is loaded', () {
      final item = VaultItem.fromJson({
        'id': '1',
        'type': 'password',
        'title': 'x',
        'fields': {'url': 'a.com', 'URL 2': 'b.com', 'URL 3': 'secret.com', 'URL 4': 'not a site'},
        'hiddenFields': ['URL 3'],
        'createdAt': '2026-01-01T00:00:00',
        'updatedAt': '2026-01-01T00:00:00',
      });
      expect(websitesOf(item.fields), ['a.com', 'b.com']);
      expect(item.fields['URL 3'], 'secret.com');
      expect(item.fields['URL 4'], 'not a site');
    });

    test('Bitwarden keeps every website', () async {
      const codec = BitwardenJsonCodec();
      final file = await codec.encode([_record()]);
      final record = (await codec.decode(file)).records.single;
      expect(websitesOf(record.fields),
          ['https://a.example/', 'https://b.example/', 'https://c.example/']);
    });

    test('CSV splits a list of addresses but not an address with a comma', () async {
      Future<List<String>> read(String url) async {
        final file = _bytes('name,url,username,password\nSite,"$url",jane,pw\n');
        return websitesOf((await const CsvCodec().decode(file)).records.single.fields);
      }

      expect(await read('https://a.example/,https://b.example/'),
          ['https://a.example/', 'https://b.example/']);
      expect(await read('https://a.example/?ids=1,2'), ['https://a.example/?ids=1,2']);
    });
  });

  group('passkeys', () {
    test('removing the first moves the next into the KeePass names', () {
      final fields = _record().fields;
      expect(passkeysOf(fields).map((p) => p.relyingParty), ['a.example', 'b.example']);
      removePasskeys(fields, {1});
      expect(passkeysOf(fields).single.slot, 1);
      expect(fields[kPasskeyPrivateKeyKey], 'key-b.example');
      expect(fields.keys.where((k) => k.endsWith('_2')), isEmpty);
    });

    test('a Proton Pass export brings its passkeys', () async {
      const passkey = {'content': _protonPasskey, 'rpId': 'example.com'};
      final decoded = await const ProtonJsonCodec().decode(
        _protonLogin(urls: ['https://example.com/'], passkeys: [passkey, passkey]),
      );
      final fields = decoded.records.single.fields;
      expect(decoded.warnings, isEmpty);
      expect(passkeysOf(fields).map((p) => p.relyingParty), ['example.com', 'example.com']);
      expect(fields[kPasskeyCredentialIdKey], _protonCredentialId);
      expect(fields['${kPasskeyCredentialIdKey}_2'], _protonCredentialId);
      expect(fields[kPasskeyUsernameKey], 'jane@example.com');
      expect(fields[kPasskeyPrivateKeyKey], startsWith('-----BEGIN PRIVATE KEY-----'));
      expect(isSecretExchangeKey('${kPasskeyPrivateKeyKey}_2'), isTrue);
    });

    test('a damaged passkey is reported and the login still arrives', () async {
      final decoded = await const ProtonJsonCodec().decode(
        _protonLogin(urls: [], passkeys: [
          {'content': 'bm90IGEgcGFzc2tleQ==', 'rpId': 'example.com'},
        ]),
      );
      expect(decoded.records.single.fields['password'], 'pw');
      expect(passkeysOf(decoded.records.single.fields), isEmpty);
      expect(decoded.warnings.single, contains('example.com'));
    });
  });

  group('attachments', () {
    final data = List<int>.generate(70000, (i) => (i * 31) % 256);

    test('travel with the item JSON', () {
      final item = _record(attachments: [ItemAttachment.fromBytes('scan.pdf', data)]).toVaultItem();
      final back = VaultItem.fromJson(jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>);
      expect(back.attachments.single.name, 'scan.pdf');
      expect(back.attachments.single.size, data.length);
      expect(back.attachments.single.bytes, data);
    });

    test('KDBX keeps them, with the websites and both passkeys', () async {
      const codec = KdbxCodec();
      final original = _record(attachments: [
        ItemAttachment.fromBytes('scan.pdf', data),
        ItemAttachment.fromBytes('empty.txt', const []),
      ]);
      final file = await codec.encode([original], password: 'test');
      final record = (await codec.decode(file, password: 'test')).records.single;
      expect({for (final a in record.attachments) a.name: a.size},
          {'scan.pdf': data.length, 'empty.txt': 0});
      expect(record.attachments.firstWhere((a) => a.name == 'scan.pdf').bytes, data);
      expect(websitesOf(record.fields), websitesOf(original.fields));
      expect(passkeysOf(record.fields).map((p) => p.relyingParty), ['a.example', 'b.example']);
      expect(record.fields['${kPasskeyPrivateKeyKey}_2'], 'key-b.example');
    });

    test('KDBX import leaves out what would not fit in an item', () async {
      const codec = KdbxCodec();
      final file = await codec.encode([
        _record(attachments: [
          ItemAttachment.fromBytes('big.bin', Uint8List(kMaxAttachmentBytes + 1)),
          ItemAttachment.fromBytes('small.txt', const [1, 2, 3]),
        ]),
      ], password: 'test');
      final decoded = await codec.decode(file, password: 'test');
      expect(decoded.records.single.attachments.map((a) => a.name), ['small.txt']);
      expect(decoded.warnings.single, contains('big.bin'));
    });

    test('names from another app become plain file names', () {
      expect(safeFileName('../../etc/passwd'), '_.._etc_passwd');
      expect(safeFileName(' .. '), 'attachment');
      expect(uniqueAttachmentName(['a.txt', 'A (2).txt'], 'a.txt'), 'a (3).txt');
    });
  });
}
