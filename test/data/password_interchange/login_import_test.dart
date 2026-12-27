import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/bitwarden_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_authenticator_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_json_codec.dart';

Uint8List _json(Object value) =>
    Uint8List.fromList(utf8.encode(jsonEncode(value)));

Future<ExchangeRecord> _protonLogin({
  String email = '',
  String username = '',
  String note = '',
  String totpUri = '',
}) async {
  final file = _json({
    'vaults': {
      'v1': {
        'name': 'Personal',
        'items': [
          {
            'data': {
              'metadata': {'name': 'asd.to', 'note': note},
              'extraFields': <Object>[],
              'type': 'login',
              'content': {
                'itemEmail': email,
                'password': 'asdasd',
                'totpUri': totpUri,
                'passkeys': <Object>[],
                'itemUsername': username,
                'urls': ['https://asd.to/'],
              },
            },
          },
        ],
      },
    },
  });
  return (await const ProtonJsonCodec().decode(file)).records.single;
}

void main() {
  const secret = 'JBSWY3DPEHPK3PXP';
  const uri =
      'otpauth://totp/A?secret=$secret&algorithm=SHA256&digits=8&period=60';

  group('Proton Pass login', () {
    test('an empty itemEmail does not hide the username', () async {
      final record = await _protonLogin(username: 'asdasd1');
      expect(record.type, VaultItemType.password);
      expect(record.fields['username'], 'asdasd1');
      expect(record.fields['password'], 'asdasd');
      expect(record.fields['url'], 'https://asd.to/');
      expect(record.fields.containsKey('notes'), isFalse);
    });

    test('an email alone becomes the username', () async {
      final record = await _protonLogin(email: 'a@b.com');
      expect(record.fields['username'], 'a@b.com');
      expect(record.fields.containsKey('notes'), isFalse);
    });

    test('with both, the email is kept as a custom field', () async {
      final record = await _protonLogin(
        email: 'a@b.com',
        username: 'asdasd1',
        note: 'hello',
      );
      expect(record.fields['username'], 'asdasd1');
      expect(record.fields['notes'], 'hello');
      expect(record.fields['Email'], 'a@b.com');
    });

    test('non-default code settings stay with the secret', () async {
      final record = await _protonLogin(totpUri: uri);
      expect(record.fields['totp_secret'], uri);
      expect(record.fields.containsKey('totp_digits'), isFalse);
    });
  });

  test('Bitwarden login keeps non-default code settings', () async {
    final file = _json({
      'encrypted': false,
      'folders': <Object>[],
      'items': [
        {
          'type': 1,
          'name': 'Example',
          'login': {'username': 'alice', 'password': 'x', 'totp': uri},
        },
      ],
    });
    final record = (await const BitwardenJsonCodec().decode(file)).records.single;
    final config = TotpConfig.fromFields(record.fields);
    expect(config.secret, secret);
    expect(config.digits, 8);
    expect(config.period, 60);
  });

  test('Proton Authenticator export unpacks a URI stored as the secret', () async {
    final bytes = await const ProtonAuthenticatorJsonCodec().encode([
      ExchangeRecord(
        type: VaultItemType.password,
        title: 'A',
        fields: {'totp_secret': uri},
      ),
    ]);
    final root = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    final content = (root['entries'] as List).single['content'] as Map;
    final query = Uri.parse(content['uri'] as String).queryParameters;
    expect(query['secret'], secret);
    expect(query['algorithm'], 'SHA256');
    expect(query['digits'], '8');
    expect(query['period'], '60');
  });
}
