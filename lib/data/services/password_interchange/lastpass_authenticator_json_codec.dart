// Codec for LastPass Authenticator's JSON export:
// `{"accounts": [{"issuerName", "userName", "secret", "timeStep",
// "digits", "algorithm", ...}]}`. Not encrypted. (LastPass Authenticator
// only holds time-based codes.)
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/authenticator_import_shared.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';

class LastPassAuthenticatorJsonCodec
    implements PasswordFormatCodec, ExportsCodes, NamesItsFile {
  const LastPassAuthenticatorJsonCodec();

  @override
  String get id => 'lastpass_authenticator';

  @override
  String get displayName => 'LastPass Authenticator (.json)';

  @override
  String get description =>
      'LastPass Authenticator\'s own file (not the LastPass password vault). '
      'Time-based codes only. Not encrypted.';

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
    final text = tryDecodeUtf8(bytes);
    if (text == null) return false;
    return text.contains('"accounts"') &&
        (text.contains('"issuerName"') || text.contains('"userName"') || text.contains('"deviceId"'));
  }

  @override
  Future<DecodedExchange> decode(Uint8List bytes, {String? password}) async {
    final text = tryDecodeUtf8(bytes);
    Object? root;
    try {
      root = text == null ? null : jsonDecode(text);
    } on FormatException {
      // Not JSON at all: fall through to the format error below. (Never log this exception -- a FormatException quotes the input, which is secret here.)
    }
    if (root is! Map || root['accounts'] is! List) {
      throw const PasswordFileFormatException(
        'This doesn\'t look like a LastPass Authenticator export.',
      );
    }

    final records = <ExchangeRecord>[];
    final warnings = <String>[];
    for (final raw in root['accounts'] as List) {
      if (raw is! Map) continue;
      final issuer = jsonStr(raw['issuerName']);
      final account = jsonStr(raw['userName']);
      final label = authenticatorTitle(issuer: issuer, account: account);
      final secret = jsonStr(raw['secret']);
      if (secret.isEmpty) {
        warnings.add(skippedEntryWarning(label, 'it has no secret key'));
        continue;
      }
      final algo = jsonStr(raw['algorithm']);
      if (normalizeOtpAlgorithm(algo) == null) {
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
            algorithm: algo,
            digits: jsonInt(raw['digits']),
            period: jsonInt(raw['timeStep']),
          ),
        ),
      );
    }
    if (records.isEmpty) throw noImportableEntries(warnings);
    return DecodedExchange(records, warnings: warnings);
  }

  /// LastPass Authenticator only makes time-based codes.
  @override
  bool canHold(ExchangeRecord record) => otpEntryOf(record)?.config.kind == OtpKind.totp;

  @override
  String fileExtension({required bool encrypted}) => 'json';

  /// The file its own "Export accounts to file" writes, which it only imports
  /// while it holds no accounts.
  @override
  Future<Uint8List> encode(List<ExchangeRecord> records, {String? password}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final entries = records
        .map(otpEntryOf)
        .whereType<OtpEntry>()
        .where((e) => e.config.kind == OtpKind.totp)
        .toList();
    return jsonBytes({
      'deviceId': randomUuid(),
      'deviceSecret': '',
      'localDeviceId': randomUuid(),
      'deviceName': 'VaultExplorer',
      'version': 3,
      'accounts': [
        for (var i = 0; i < entries.length; i++)
          {
            'accountID': randomUuid(),
            'lmiUserId': '',
            'issuerName': entries[i].issuer,
            'originalIssuerName': entries[i].issuer,
            'userName': entries[i].account,
            'originalUserName': entries[i].account,
            'pushNotification': false,
            'secret': entries[i].secret,
            'timeStep': entries[i].config.period,
            'digits': entries[i].config.digits,
            'creationTimestamp': now,
            'isFavorite': false,
            'algorithm': entries[i].config.algorithm.wireName,
            'folderData': {'folderId': 0, 'position': i},
          },
      ],
      'folders': [
        {'id': 0, 'name': '', 'isOpened': true},
      ],
    });
  }
}
