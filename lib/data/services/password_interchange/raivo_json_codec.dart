// Codec for Raivo OTP's JSON export -- an array of
// `{"kind", "issuer", "account", "secret", "algorithm", "digits", "timer",
// "counter"}` objects, every number written as a string. Raivo exports a
// .zip; unzip it first and pick the .json inside.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/authenticator_import_shared.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/zip_archive.dart';

class RaivoJsonCodec
    implements PasswordFormatCodec, ExportsCodes, RequiresExportPassword, NamesItsFile {
  const RaivoJsonCodec();

  @override
  String get id => 'raivo';

  @override
  String get displayName => 'Raivo OTP (.json)';

  @override
  String get description =>
      'Raivo OTP. Exports the password-protected .zip it imports; reads the '
      '.json from inside a .zip that Raivo made (unzip it first).';

  @override
  bool get supportsImport => true;

  @override
  bool get supportsExport => true;

  @override
  bool get isEncrypted => false;

  @override
  bool get isOptionallyEncrypted => false;

  @override
  bool looksLikeThisFormat({required String fileName, Uint8List? bytes}) {
    final lower = fileName.toLowerCase();
    if (lower.contains('raivo') && lower.endsWith('.zip')) return true;
    final text = tryDecodeUtf8(bytes)?.trimLeft();
    if (text == null || !text.startsWith('[')) return false;
    return text.contains('"kind"') && text.contains('"timer"') && text.contains('"secret"');
  }

  @override
  Future<DecodedExchange> decode(Uint8List bytes, {String? password}) async {
    // "PK\x03\x04": a zip archive.
    if (bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4b && bytes[2] == 0x03 && bytes[3] == 0x04) {
      throw const PasswordFileFormatException(
        'This is a .zip archive. Unzip it first, then pick the .json file inside.',
      );
    }
    final text = tryDecodeUtf8(bytes);
    Object? root;
    try {
      root = text == null ? null : jsonDecode(text);
    } on FormatException {
      // Not JSON at all: fall through to the format error below. (Never log this exception -- a FormatException quotes the input, which is secret here.)
    }
    if (root is! List) {
      throw const PasswordFileFormatException('This doesn\'t look like a Raivo OTP export.');
    }

    final records = <ExchangeRecord>[];
    final warnings = <String>[];
    for (final raw in root) {
      if (raw is! Map) continue;
      final issuer = jsonStr(raw['issuer']);
      final account = jsonStr(raw['account']);
      final label = authenticatorTitle(issuer: issuer, account: account);
      final kind = switch (jsonStr(raw['kind']).toLowerCase()) {
        'totp' || '' => OtpKind.totp,
        'hotp' => OtpKind.hotp,
        'steam' => OtpKind.steam,
        _ => null,
      };
      if (kind == null) {
        warnings.add(skippedEntryWarning(label, 'the "${jsonStr(raw['kind'])}" code type isn\'t supported'));
        continue;
      }
      final secret = jsonStr(raw['secret']);
      if (secret.isEmpty) {
        warnings.add(skippedEntryWarning(label, 'it has no secret key'));
        continue;
      }
      final algo = jsonStr(raw['algorithm']);
      if (kind != OtpKind.steam && normalizeOtpAlgorithm(algo) == null) {
        warnings.add(skippedEntryWarning(label, unsupportedAlgorithmReason(algo.toUpperCase())));
        continue;
      }
      records.add(
        ExchangeRecord(
          type: VaultItemType.authenticator,
          title: label,
          fields: authenticatorFields(
            issuer: issuer,
            account: account,
            secret: secret,
            kind: kind,
            algorithm: algo,
            digits: jsonInt(raw['digits']),
            period: jsonInt(raw['timer']),
            counter: jsonInt(raw['counter']),
          ),
        ),
      );
    }
    if (records.isEmpty) throw noImportableEntries(warnings);
    return DecodedExchange(records, warnings: warnings);
  }

  /// Raivo has no Steam Guard codes, and 6 to 8 digits.
  static bool _fits(OtpEntry e) =>
      e.config.kind != OtpKind.steam && e.config.digits >= 6 && e.config.digits <= 8;

  @override
  bool canHold(ExchangeRecord record) {
    final entry = otpEntryOf(record);
    return entry != null && _fits(entry);
  }

  @override
  String fileExtension({required bool encrypted}) => 'zip';

  /// The archive Raivo's own export is, which its import opens. Raivo writes
  /// AES; its unzipper reads the traditional scheme used here too.
  @override
  Future<Uint8List> encode(List<ExchangeRecord> records, {String? password}) async {
    if (password == null || password.isEmpty) {
      throw const PasswordFileFormatException('Raivo only imports a password-protected .zip.');
    }
    return storedZip({
      // Raivo reads every value as a string.
      'raivo-otp-export.json': jsonBytes([
        for (final e in records.map(otpEntryOf).whereType<OtpEntry>().where(_fits))
          {
            'issuer': e.issuer,
            'account': e.account,
            'secret': e.secret,
            'algorithm': e.config.algorithm.wireName,
            'digits': '${e.config.digits}',
            'kind': e.config.kind == OtpKind.hotp ? 'HOTP' : 'TOTP',
            'timer': '${e.config.period}',
            'counter': '${e.config.counter}',
            'pinned': 'false',
            'iconType': '',
            'iconValue': '',
          },
      ]),
    }, password: password);
  }
}
