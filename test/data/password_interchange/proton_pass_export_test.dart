import 'dart:convert';
import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/ente_auth_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_authenticator_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_json_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_passkey.dart';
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

  test('exported Proton passkey derives x and y on P-256 when DER lacks public point', () async {
    final back = await codec.decode(await codec.encode([_login]));
    final pem = back.records.single.fields[kPasskeyPrivateKeyKey]!;
    final der = base64Decode(pem.split('\n').where((l) => !l.startsWith('-')).join());
    // Re-imported PKCS#8 should now include the optional [1] public point (tag 0xa1).
    expect(der, contains(0xa1));
    expect(der.length, greaterThan(_der.length));
    // Verify the exported Proton COSE point (x, y) lies on P-256: y^2 = x^3 - 3x + b (mod p).
    final pointOffset = der.length - 64;
    BigInt readBig(List<int> b) => b.fold(BigInt.zero, (acc, v) => (acc << 8) | BigInt.from(v));
    final x = readBig(der.sublist(pointOffset, pointOffset + 32));
    final y = readBig(der.sublist(pointOffset + 32, pointOffset + 64));
    final p = BigInt.parse('ffffffff00000001000000000000000000000000ffffffffffffffffffffffff', radix: 16);
    final b = BigInt.parse('5ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b', radix: 16);
    expect((y * y) % p, (x * x * x - BigInt.from(3) * x + b) % p);
    // Sanity check direct helper output for a known scalar too.
    expect(protonPasskey(_login.fields, 1, createdAt: 0), isNotNull);
  });

  test('Proton Authenticator round-trips Steam Guard and handles HOTP, # and bad algos', () async {
    final steam = ExchangeRecord(
      type: VaultItemType.authenticator,
      title: 'Steam',
      fields: {
        'issuer': 'Steam',
        'account': 'alice',
        'totp_secret': 'JBSWY3DPEHPK3PXP',
        'totp_type': 'steam',
      },
    );
    final exported = await const ProtonAuthenticatorJsonCodec().encode([steam]);
    final back = await codec.decode(exported);
    final config = TotpConfig.fromFields(back.records.single.fields);
    expect(config.kind, OtpKind.steam);
    expect(config.secret, 'JBSWY3DPEHPK3PXP');
    expect(config.digits, 5);

    final mixed = Uint8List.fromList(utf8.encode(jsonEncode({
      'version': 1,
      'entries': [
        {
          'content': {
            'uri': 'otpauth://hotp/Bank:alice#1?secret=JBSWY3DPEHPK3PXP&issuer=Bank&counter=9',
            'entry_type': 'Hotp',
            'name': '',
          },
        },
        {
          'content': {
            'uri': 'otpauth://totp/Weak:bob?secret=JBSWY3DPEHPK3PXP&algorithm=MD5',
            'entry_type': 'Totp',
            'name': 'bob',
          },
        },
      ],
    })));
    final decoded = await codec.decode(mixed);
    expect(decoded.records, hasLength(1));
    expect(decoded.warnings, hasLength(1));
    final hotp = TotpConfig.fromFields(decoded.records.single.fields);
    expect(hotp.kind, OtpKind.hotp);
    expect(hotp.counter, 9);
    expect(decoded.records.single.fields['account'], 'alice#1');
  });

  test('Proton Pass sanitizes and deduplicates imported attachment names', () async {
    final zip = storedZip({
      'Proton Pass/data.json': jsonBytes({
        'vaults': {
          'v1': {
            'name': 'Personal',
            'items': [
              {
                'data': {
                  'metadata': {'name': 'Item', 'note': ''},
                  'type': 'note',
                  'content': {'note': 'hi'},
                },
                'files': ['../../evil.txt', '../../evil.txt'],
              },
            ],
          },
        },
      }),
      'Proton Pass/files/../../evil.txt': Uint8List.fromList(utf8.encode('data')),
    });
    final attachments = (await codec.decode(zip)).records.single.attachments;
    expect(attachments.map((a) => a.name).toList(), ['_.._evil.txt', '_.._evil (2).txt']);
  });

  test('Proton Pass export rejects damaged attachment base64 cleanly', () async {
    final badAttachment = ItemAttachment.fromJson({'name': 'bad.bin', 'data': '!!!not-base64!!!'})!;
    final badRecord = ExchangeRecord(
      type: VaultItemType.secureNote,
      title: 'Bad',
      fields: {'content': 'hi'},
      attachments: [badAttachment],
    );
    await expectLater(
      codec.encode([badRecord]),
      throwsA(isA<PasswordFileFormatException>()),
    );
  });

  test('Proton and Ente wrap malformed base64 and KDF fields as format errors', () async {
    final badProton = Uint8List.fromList(utf8.encode(jsonEncode({
      'version': 1,
      'salt': '%%%bad%%%',
      'content': '%%%bad%%%',
    })));
    await expectLater(
      codec.decode(badProton, password: 'pw'),
      throwsA(isA<PasswordFileFormatException>()),
    );

    final badEnte = Uint8List.fromList(utf8.encode(jsonEncode({
      'version': 1,
      'kdfParams': {'salt': 'AAAA', 'memLimit': 'not-a-number', 'opsLimit': 2},
      'encryptedData': 'AAAA',
      'encryptionNonce': 'AAAA',
    })));
    await expectLater(
      const EnteAuthJsonCodec().decode(badEnte, password: 'pw'),
      throwsA(isA<PasswordFileFormatException>()),
    );
  });

  test('readZipEntry rejects corrupt local header and bounds inflated output', () {
    // Build a minimal deflate ZIP entry with a forged small uncompressed size (10 bytes).
    final deflated = ZLibEncoder(raw: true).convert(Uint8List(1024));
    final nameBytes = utf8.encode('big.bin');
    final crc = crc32(Uint8List(1024));
    final out = BytesBuilder();
    void u16(int v) => out.add((ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List());
    void u32(int v) => out.add((ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List());

    // Local header (method 8, uncompressed size lied as 10).
    u32(0x04034b50);
    u16(20); u16(0); u16(8); u16(0); u16(0);
    u32(crc); u32(deflated.length); u32(10);
    u16(nameBytes.length); u16(0);
    out.add(nameBytes);
    out.add(deflated);
    final cdOffset = out.length;
    u32(0x02014b50);
    u16(20); u16(20); u16(0); u16(8); u16(0); u16(0);
    u32(crc); u32(deflated.length); u32(10);
    u16(nameBytes.length); u16(0); u16(0); u16(0); u16(0); u32(0); u32(0);
    out.add(nameBytes);
    final cdSize = out.length - cdOffset;
    u32(0x06054b50);
    u16(0); u16(0); u16(1); u16(1); u32(cdSize); u32(cdOffset); u16(0);
    final zip = out.takeBytes();

    expect(readZipEntry(zip, 'big.bin'), hasLength(1024));

    // Flipping the local header signature must cause readZipEntry to reject it.
    zip[0] = 0x00;
    expect(readZipEntry(zip, 'big.bin'), isNull);
  });
}
