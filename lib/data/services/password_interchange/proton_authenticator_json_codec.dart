// Writes the file Proton Authenticator imports. Reading it back is the job of
// ProtonJsonCodec, which takes every Proton file.
library;

import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';

class ProtonAuthenticatorJsonCodec
    implements PasswordFormatCodec, ExportsCodes, NamesItsFile {
  const ProtonAuthenticatorJsonCodec();

  @override
  String get id => 'proton_authenticator';

  @override
  String get displayName => 'Proton Authenticator (.json)';

  @override
  String get description => 'Proton Authenticator export: time-based and Steam Guard codes.';

  @override
  bool get supportsImport => false;

  @override
  bool get supportsExport => true;

  @override
  bool get isEncrypted => false;

  @override
  bool get isOptionallyEncrypted => false;

  @override
  bool looksLikeThisFormat({required String fileName, Uint8List? bytes}) => false;

  @override
  Future<DecodedExchange> decode(Uint8List bytes, {String? password}) async =>
      throw const PasswordFileFormatException('Import this file with the Proton format.');

  @override
  String fileExtension({required bool encrypted}) => 'json';

  /// Proton Authenticator has no counter-based codes.
  @override
  bool canHold(ExchangeRecord record) {
    final entry = otpEntryOf(record);
    return entry != null && entry.config.kind != OtpKind.hotp;
  }

  @override
  Future<Uint8List> encode(List<ExchangeRecord> records, {String? password}) async {
    return jsonBytes({
      'version': 1,
      'entries': [
        for (final record in records.where(canHold))
          if (otpEntryOf(record) case final OtpEntry entry)
            {
              'id': randomUuid(),
              'content': {
                'uri': otpAuthUri(entry),
                'entry_type': entry.config.kind == OtpKind.steam ? 'Steam' : 'Totp',
                'name': entry.account.isNotEmpty ? entry.account : entry.issuer,
              },
              'note': entry.notes.isEmpty ? null : entry.notes,
            },
      ],
    });
  }
}
