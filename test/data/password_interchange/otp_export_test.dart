import 'dart:convert';

import 'package:crypto/crypto.dart' as reference;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/aegis_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/andotp_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/google_auth_migration_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/lastpass_authenticator_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/otpauth_uri_list_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_registry.dart';
import 'package:vaultexplorer/data/services/password_interchange/twofas_json_codec.dart';

import '../../helpers/reference_hmac_crypto.dart';

/// Reversible stand-ins for the native primitives, so that an export can be
/// read back by the matching import. They pin each format's layout, not its
/// cryptography.
class _LoopbackCrypto extends ReferenceHmacCrypto {
  Uint8List _hash(List<int> data) => Uint8List.fromList(reference.sha256.convert(data).bytes);

  @override
  Future<Uint8List?> pbkdf2({
    required Uint8List password,
    required Uint8List salt,
    required int iterations,
    required int outputLen,
    required Pbkdf2Hash hash,
  }) async =>
      _hash([...password, ...salt, ...utf8.encode('$iterations ${hash.name}')]);

  @override
  Future<Uint8List?> scrypt({
    required Uint8List password,
    required Uint8List salt,
    required int n,
    required int r,
    required int p,
    required int dkLen,
  }) async =>
      _hash([...password, ...salt, ...utf8.encode('$n $r $p')]);

  Uint8List _xor(Uint8List key, Uint8List iv, List<int> data) {
    final pad = _hash([...key, ...iv]);
    return Uint8List.fromList([for (var i = 0; i < data.length; i++) data[i] ^ pad[i % pad.length]]);
  }

  List<int> _tag(Uint8List key, Uint8List iv, List<int> sealed) =>
      _hash([...key, ...iv, ...sealed]).sublist(0, 16);

  @override
  Future<Uint8List?> aesGcmEncrypt({
    required Uint8List key,
    required Uint8List iv,
    required Uint8List plaintext,
  }) async {
    final sealed = _xor(key, iv, plaintext);
    return Uint8List.fromList([...sealed, ..._tag(key, iv, sealed)]);
  }

  @override
  Future<Uint8List?> aesGcmDecrypt({
    required Uint8List key,
    required Uint8List iv,
    required Uint8List ciphertextAndTag,
    Uint8List? aad,
  }) async {
    final end = ciphertextAndTag.length - 16;
    final sealed = ciphertextAndTag.sublist(0, end);
    if ('${_tag(key, iv, sealed)}' != '${ciphertextAndTag.sublist(end)}') {
      throw PlatformException(code: 'CRYPTO_FAILED');
    }
    return _xor(key, iv, sealed);
  }
}

const _secret = 'JBSWY3DPEHPK3PXP';

ExchangeRecord _code(
  String issuer, {
  OtpKind kind = OtpKind.totp,
  String algorithm = 'SHA1',
  int digits = 6,
  int period = 30,
}) =>
    ExchangeRecord(
      type: VaultItemType.authenticator,
      title: issuer,
      fields: {
        'issuer': issuer,
        'account': 'jane@example.com',
        'totp_secret': _secret,
        'totp_algorithm': algorithm,
        'totp_digits': '$digits',
        'totp_period': '$period',
        if (kind != OtpKind.totp) 'totp_type': kind.wireName,
        if (kind == OtpKind.hotp) 'hotp_counter': '7',
      },
    );

final _records = [
  _code('Plain'),
  _code('Long', algorithm: 'SHA256', digits: 8, period: 60),
  _code('Counter', kind: OtpKind.hotp),
  _code('Steam', kind: OtpKind.steam, digits: 5),
];

String _shape(ExchangeRecord r) {
  final c = TotpConfig.fromFields(r.fields);
  return '${r.fields['issuer']} ${r.fields['account']} ${c.secret} ${c.kind.wireName} '
      '${c.algorithm.wireName} ${c.digits} ${c.kind == OtpKind.hotp ? c.counter : c.period}';
}

void main() {
  final crypto = _LoopbackCrypto();
  final withPassword = <PasswordFormatCodec>[
    AegisJsonCodec(crypto: crypto),
    TwoFasJsonCodec(crypto: crypto),
    AndOtpJsonCodec(crypto: crypto),
  ];

  for (final codec in withPassword) {
    test('${codec.displayName} reads back what it writes, plain and encrypted', () async {
      for (final password in [null, 'correct horse']) {
        final file = await codec.encode(_records, password: password);
        final back = await codec.decode(file, password: password);
        expect(back.warnings, isEmpty);
        expect(back.records.map(_shape).toList(), _records.map(_shape).toList());
      }
      final sealed = await codec.encode(_records, password: 'correct horse');
      expect(utf8.decode(sealed, allowMalformed: true), isNot(contains(_secret)));
    });
  }

  test('LastPass Authenticator takes time-based codes only', () async {
    const codec = LastPassAuthenticatorJsonCodec();
    expect(_records.where(codec.canHold).map((r) => r.title).toList(), ['Plain', 'Long']);
    final back = await codec.decode(await codec.encode(_records));
    expect(back.records.map(_shape).toList(), _records.take(2).map(_shape).toList());
  });

  test('Google Authenticator splits codes over several QR payloads', () async {
    const codec = GoogleAuthMigrationCodec();
    expect(_records.where(codec.canHold).map((r) => r.title).toList(), ['Plain', 'Counter']);

    final many = [for (var i = 0; i < 25; i++) _code('Site $i')];
    final text = await codec.encode(many);
    final payloads = const LineSplitter().convert(utf8.decode(text));
    expect(payloads.length, greaterThan(2));
    expect(payloads.every((p) => p.startsWith('otpauth-migration://offline?data=')), isTrue);
    final back = await codec.decode(text);
    expect(back.warnings, isEmpty);
    expect(back.records.map(_shape).toList(), many.map(_shape).toList());
  });

  test('empty account falls back to username on OTP export', () async {
    final record = ExchangeRecord(
      type: VaultItemType.password,
      title: 'Site',
      fields: {'account': '', 'username': 'alice@example.com', 'totp_secret': _secret},
    );
    expect(otpEntryOf(record)?.account, 'alice@example.com');
    final uri = utf8.decode(await const OtpAuthUriListCodec().encode([record]));
    expect(uri, contains('alice%40example.com'));
  });

  test('Raivo .zip filename is guessed as Raivo so the unzip hint shows', () {
    final zip = Uint8List.fromList([0x50, 0x4b, 0x03, 0x04, 0, 0, 0, 0]);
    expect(guessPasswordFormat(fileName: 'raivo-otp-export.zip', bytes: zip).id, 'raivo');
  });
}
