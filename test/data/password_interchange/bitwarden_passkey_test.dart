import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/bitwarden_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_registry.dart';

/// PKCS#8 framing of a P-256 key around a throwaway scalar (not a usable key
/// for any site).
final _key = [
  0x30,
  0x41,
  0x02,
  0x01,
  0x00,
  0x30,
  0x13,
  0x06,
  0x07,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x02, //
  0x01,
  0x06,
  0x08,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x03,
  0x01,
  0x07,
  0x04,
  0x27,
  0x30,
  0x25,
  0x02, 0x01, 0x01, 0x04, 0x20, ...List<int>.generate(32, (i) => i + 1),
];

String _url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Map<String, Object?> _passkey({
  String credentialId = '3f2b9c1a-7d4e-4a55-9b1f-0c8e2d6a9f10',
  String counter = '0',
  List<int>? key,
}) => {
  'credentialId': credentialId,
  'keyType': 'public-key',
  'keyAlgorithm': 'ECDSA',
  'keyCurve': 'P-256',
  'keyValue': _url(key ?? _key),
  'rpId': 'example.com',
  'userHandle': _url(utf8.encode('user-1')),
  'userName': 'jane@example.com',
  'counter': counter,
};

Uint8List _export(
  List<Object> passkeys, {
  List<Object> customFields = const [],
}) => Uint8List.fromList(
  utf8.encode(
    jsonEncode({
      'encrypted': false,
      'folders': <Object>[],
      'items': [
        {
          'type': 1,
          'name': 'Site',
          'login': {
            'username': 'jane',
            'password': 'pw',
            'fido2Credentials': passkeys,
          },
          'fields': customFields,
        },
      ],
    }),
  ),
);

void main() {
  const codec = BitwardenJsonCodec();

  test('a passkey arrives under the KeePass names', () async {
    final decoded = await codec.decode(_export([_passkey()]));
    final fields = decoded.records.single.fields;
    expect(decoded.warnings, isEmpty);
    expect(passkeysOf(fields).single.relyingParty, 'example.com');
    expect(fields[kPasskeyUsernameKey], 'jane@example.com');
    expect(fields[kPasskeyUserHandleKey], _url(utf8.encode('user-1')));
    expect(
      fields[kPasskeyCredentialIdKey],
      _url([
        0x3f,
        0x2b,
        0x9c,
        0x1a,
        0x7d,
        0x4e,
        0x4a,
        0x55,
        0x9b,
        0x1f,
        0x0c,
        0x8e,
        0x2d,
        0x6a,
        0x9f,
        0x10,
      ]),
    );
    final pem = fields[kPasskeyPrivateKeyKey]!;
    expect(pem, startsWith('-----BEGIN PRIVATE KEY-----\n'));
    expect(
      base64Decode(pem.split('\n').where((l) => !l.startsWith('-')).join()),
      _key,
    );
  });

  test('a b64. credential id keeps its own bytes', () async {
    final id = List<int>.generate(48, (i) => i);
    final decoded = await codec.decode(
      _export([_passkey(credentialId: 'b64.${_url(id)}')]),
    );
    expect(decoded.records.single.fields[kPasskeyCredentialIdKey], _url(id));
  });

  test('unusable passkeys are reported and the login still arrives', () async {
    final decoded = await codec.decode(
      _export([
        _passkey(counter: '7'),
        _passkey(key: _key.sublist(0, 40)),
        _passkey(credentialId: ''),
      ]),
    );
    final fields = decoded.records.single.fields;
    expect(fields['password'], 'pw');
    expect(passkeysOf(fields), isEmpty);
    expect(decoded.warnings, hasLength(3));
    expect(decoded.warnings.first, contains('sign-in counter'));
  });

  test('a passkey also kept as custom fields is not doubled', () async {
    final id = List<int>.generate(20, (i) => i);
    final decoded = await codec.decode(
      _export(
        [_passkey(credentialId: 'b64.${_url(id)}')],
        customFields: [
          {'name': kPasskeyRelyingPartyKey, 'value': 'example.com', 'type': 0},
          {
            'name': kPasskeyCredentialIdKey,
            'value': base64Encode(id),
            'type': 1,
          },
        ],
      ),
    );
    expect(passkeysOf(decoded.records.single.fields), hasLength(1));
  });

  /// A login holding one passkey per entry of [sites], each with its own id.
  Future<ExchangeRecord> login(List<String> sites) async {
    final record = (await codec.decode(_export([_passkey()]))).records.single;
    final first = {
      for (final e in record.fields.entries)
        if (e.key.startsWith('KPEX_')) e.key: e.value,
    };
    record.fields.removeWhere((key, _) => key.startsWith('KPEX_'));
    for (var i = 0; i < sites.length; i++) {
      addPasskey(record.fields, {
        ...first,
        kPasskeyRelyingPartyKey: sites[i],
        kPasskeyCredentialIdKey: _url(List<int>.filled(20, i + 1)),
      });
    }
    return record;
  }

  List<dynamic> items(Uint8List file) =>
      (jsonDecode(utf8.decode(file)) as Map<String, dynamic>)['items'] as List<dynamic>;

  test('export writes passkeys Bitwarden can sign with, one per login', () async {
    final record = await login(['one.example', 'two.example']);
    final out = await codec.encode([record]);

    final written = items(out);
    expect(written, hasLength(2));
    for (final item in written) {
      expect((item['login']['fido2Credentials'] as List), hasLength(1));
      // Only the link between the two.
      expect(item['fields'], hasLength(1));
    }
    final credential = written.first['login']['fido2Credentials'][0] as Map<String, dynamic>;
    expect(credential['keyValue'], _url(_key));
    expect(credential['credentialId'], 'b64.${_url(List<int>.filled(20, 1))}');
    expect(credential['counter'], '0');
    expect(written.last['name'], 'Site (passkey 2)');

    final again = await codec.decode(out);
    expect(again.warnings, isEmpty);
    // The extra login is folded back into the one it came from.
    expect(again.records.single.fields['password'], 'pw');
    expect(
      passkeysOf(again.records.single.fields).map((p) => p.relyingParty).toList(),
      ['one.example', 'two.example'],
    );
  });

  test('what fido2Credentials cannot hold stays in custom fields', () async {
    final prf = await login(['prf.example']);
    prf.fields[kPasskeyPrfKey] = 'c2VjcmV0';
    final again = await codec.decode(await codec.encode([prf]));
    expect(again.records.single.fields[kPasskeyPrfKey], 'c2VjcmV0');
    expect(passkeysOf(again.records.single.fields), hasLength(1));

    final other = await login(['other.example']);
    other.fields[kPasskeyPrivateKeyKey] = 'not an ECDSA key';
    expect(codec.unusablePasskeys(other), 1);
    final item = items(await codec.encode([other])).single;
    expect(item['login'], isNot(contains('fido2Credentials')));
    expect(item['fields'], isNotEmpty);
  });

  test('a split passkey with PRF is not duplicated when rejoined on decode', () async {
    final record = await login(['one.example', 'two.example']);
    record.fields['${kPasskeyPrfKey}_2'] = 'c2VjcmV0';
    final out = await codec.encode([record]);
    expect(items(out), hasLength(2));

    final again = await codec.decode(out);
    final passkeys = passkeysOf(again.records.single.fields);
    expect(passkeys.map((p) => p.relyingParty).toList(), ['one.example', 'two.example']);
    expect(again.records.single.fields['${kPasskeyPrfKey}_2'], 'c2VjcmV0');
  });

  test('registry does not mistake a Bitwarden JSON mentioning "entries" or "vaults" for Proton', () {
    final bw = Uint8List.fromList(utf8.encode(jsonEncode({
      'encrypted': false,
      'folders': <Object>[],
      'items': [
        {'type': 1, 'name': 'entries', 'notes': 'vaults'},
      ],
    })));
    expect(guessPasswordFormat(fileName: 'export.json', bytes: bw).id, 'bitwarden_json');
  });
}
