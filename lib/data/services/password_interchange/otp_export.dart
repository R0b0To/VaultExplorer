/// What the authenticator exporters share: reading an item's one-time code and
/// the few things every target format needs.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';

/// Whether [record] has a one-time code at all, readable or not.
bool hasOtp(ExchangeRecord record) => (record.fields['totp_secret'] ?? '').trim().isNotEmpty;

class OtpEntry {
  final String issuer;
  final String account;
  final String notes;
  final Uint8List key;
  final TotpConfig config;

  const OtpEntry({
    required this.issuer,
    required this.account,
    required this.notes,
    required this.key,
    required this.config,
  });

  /// Unpadded upper-case base32, however the item spelled it.
  String get secret => base32Encode(key);
}

/// [record]'s code, or null if it has none or its secret isn't base32.
OtpEntry? otpEntryOf(ExchangeRecord record) {
  if (!hasOtp(record)) return null;
  final fields = record.fields;
  final config = TotpConfig.fromFields(fields);
  final Uint8List key;
  try {
    key = base32Decode(config.secret);
  } on Base32Exception {
    return null;
  }
  if (key.isEmpty) return null;
  final issuer = (fields['issuer'] ?? '').trim();
  final rawAccount = (fields['account'] ?? '').trim();
  return OtpEntry(
    issuer: issuer.isNotEmpty ? issuer : record.title,
    account: rawAccount.isNotEmpty ? rawAccount : (fields['username'] ?? '').trim(),
    // A login's notes are about the login, not the code: they stay here.
    notes: record.type == VaultItemType.authenticator ? (fields['notes'] ?? '').trim() : '',
    key: key,
    config: config,
  );
}

/// The `otpauth://` URI of [entry]; Steam Guard has its own short form.
String otpAuthUri(OtpEntry entry) {
  final config = entry.config;
  if (config.kind == OtpKind.steam) return 'steam://${entry.secret}';
  final hotp = config.kind == OtpKind.hotp;
  return Uri(
    scheme: 'otpauth',
    host: hotp ? 'hotp' : 'totp',
    path: [entry.issuer, entry.account].where((s) => s.isNotEmpty).join(':'),
    queryParameters: {
      'secret': entry.secret,
      'issuer': entry.issuer,
      'algorithm': config.algorithm.wireName,
      'digits': '${config.digits}',
      if (hotp) 'counter': '${config.counter}' else 'period': '${config.period}',
    },
  ).toString();
}

final _random = Random.secure();

/// For salts, nonces and keys of an encrypted export.
Uint8List randomBytes(int length) =>
    Uint8List.fromList(List.generate(length, (_) => _random.nextInt(256)));

/// A random (version 4) UUID.
String randomUuid() {
  final bytes = randomBytes(16);
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = hexEncode(bytes);
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}

String hexEncode(List<int> bytes) =>
    [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

Uint8List jsonBytes(Object? value) => Uint8List.fromList(utf8.encode(jsonEncode(value)));
