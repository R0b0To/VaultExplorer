library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/authenticator_backup_crypto.dart';
import 'package:vaultexplorer/data/services/password_interchange/authenticator_import_shared.dart';
import 'package:vaultexplorer/data/services/password_interchange/passkey_import.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_pass_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/proton_passkey.dart';
import 'package:vaultexplorer/data/services/password_interchange/zip_archive.dart';

class ProtonJsonCodec
    implements PasswordFormatCodec, NamesItsFile, CarriesAttachments, LimitsPasskeys {
  final VaultCryptoApi _crypto;
  const ProtonJsonCodec({this._crypto = kDefaultBackupCrypto});

  @override
  String get id => 'proton_json';

  @override
  String get displayName => 'Proton (.zip, .json)';

  @override
  String get description =>
      'Exports a Proton Pass .zip with passkeys and attached files; imports '
      'Proton Pass and Proton Authenticator files.';

  @override
  String fileExtension({required bool encrypted}) => 'zip';

  @override
  bool get supportsImport => true;

  @override
  bool get supportsExport => true;

  @override
  bool get isEncrypted => false;

  @override
  bool get isOptionallyEncrypted => true;

  static final _protonJsonKey = RegExp(r'"(?:entries|vaults)"\s*:');
  static final _saltKey = RegExp(r'"salt"\s*:');
  static final _contentKey = RegExp(r'"content"\s*:');

  @override
  bool looksLikeThisFormat({required String fileName, Uint8List? bytes}) {
    final lower = fileName.toLowerCase();
    if (bytes != null && isZip(bytes)) {
      // The first entry's name follows its 30-byte header.
      final first = String.fromCharCodes(bytes.skip(30).take(12));
      return first == 'Proton Pass/' || (lower.contains('proton') && lower.endsWith('.zip'));
    }
    if (lower.contains('proton') && lower.endsWith('.json')) return true;
    if (!lower.endsWith('.json')) return false;
    if (bytes == null) return true;
    try {
      final text = utf8.decode(bytes.take(4096).toList(), allowMalformed: true);
      return _protonJsonKey.hasMatch(text) ||
          (_saltKey.hasMatch(text) && _contentKey.hasMatch(text));
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DecodedExchange> decode(Uint8List bytes, {String? password}) async {
    // Pass exports a .zip: its data.json, with attached files beside it.
    final archive = isZip(bytes) ? bytes : null;
    final Uint8List json;
    try {
      final data = archive == null ? bytes : readZipEntry(archive, kProtonPassData);
      if (data == null) {
        throw const PasswordFileFormatException(
          'This .zip holds no unencrypted Proton Pass data. Export it without PGP encryption.',
        );
      }
      json = data;
    } on FormatException {
      throw const PasswordFileFormatException('This .zip is damaged.');
    }

    final Map<String, dynamic> root;
    try {
      final decoded = jsonDecode(utf8.decode(json, allowMalformed: true));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Root is not a JSON object.');
      }
      root = decoded;
    } catch (e) {
      throw PasswordFileFormatException('Could not parse this file as JSON: $e');
    }

    Map<String, dynamic> targetRoot = root;

    if (root['salt'] != null && root['content'] != null && root['entries'] == null) {
      if (password == null || password.isEmpty) {
        throw const PasswordFileIncorrectPasswordException();
      }
      final decryptedJsonStr = await _decryptPasswordProtected(root, password);
      try {
        final decodedContent = jsonDecode(decryptedJsonStr);
        if (decodedContent is! Map<String, dynamic>) {
          throw const PasswordFileFormatException('Decrypted Proton data is not a JSON object.');
        }
        targetRoot = decodedContent;
      } on FormatException {
        throw const PasswordFileFormatException('Decrypted Proton data is not valid JSON.');
      }
    }

    final records = <ExchangeRecord>[];
    final warnings = <String>[];

    // Format 1: Proton Authenticator {"version": 1, "entries": [...]}
    if (targetRoot.containsKey('entries') && targetRoot['entries'] is List) {
      final entries = targetRoot['entries'] as List;
      for (final raw in entries) {
        if (raw is! Map) continue;
        try {
          final record = _authenticatorEntryToRecord(Map<String, dynamic>.from(raw), warnings);
          if (record != null) records.add(record);
        } catch (e) {
          warnings.add('Skipped entry: $e');
        }
      }
    }
    // Format 2: Proton Pass {"vaults": {...} or [...]}
    else if (targetRoot.containsKey('vaults')) {
      _decodeProtonPassVaults(targetRoot['vaults'], records, warnings, archive);
    } else {
      throw const PasswordFileFormatException(
        'This doesn\'t look like a Proton export (no "entries" or "vaults" found).',
      );
    }

    if (records.isEmpty) {
      throw const PasswordFileFormatException('No usable items were found in this Proton export.');
    }

    return DecodedExchange(records, warnings: warnings);
  }

  Future<String> _decryptPasswordProtected(
    Map<String, dynamic> root,
    String password,
  ) async {
    if (root['version'] != 1) {
      throw const PasswordFileFormatException('Unsupported Proton export version');
    }

    final saltBase64 = root['salt'];
    final contentBase64 = root['content'];
    if (saltBase64 is! String || contentBase64 is! String) {
      throw const PasswordFileFormatException('Invalid Proton export data');
    }

    final Uint8List salt;
    final Uint8List encryptedBytes;
    try {
      salt = base64Decode(saltBase64.trim());
      encryptedBytes = base64Decode(contentBase64.trim());
    } on FormatException {
      throw const PasswordFileFormatException('Invalid Proton export data');
    }
    if (salt.length != 16) {
      throw const PasswordFileFormatException('Invalid Proton export salt');
    }
    if (encryptedBytes.length <= 12) {
      throw const PasswordFileFormatException('Invalid Proton export content');
    }

    final key = await deriveArgon2id(
      _crypto,
      password: password,
      salt: salt,
      memoryKiB: 19 * 1024,
      iterations: 2,
      parallelism: 1,
      outputLen: 32,
    );

    try {
      final nonce = encryptedBytes.sublist(0, 12);
      final cipherText = encryptedBytes.sublist(12);
      final aad = Uint8List.fromList(utf8.encode('proton.authenticator.export.v1'));

      final plain = await openAesGcm(
        _crypto,
        key: key,
        iv: nonce,
        ciphertextAndTag: cipherText,
        aad: aad,
      );

      try {
        return utf8.decode(plain);
      } on FormatException {
        throw const PasswordFileFormatException('Decrypted Proton data is not valid text.');
      }
    } finally {
      zeroizeBytes(key);
    }
  }

  ExchangeRecord? _authenticatorEntryToRecord(
    Map<String, dynamic> raw,
    List<String> warnings,
  ) {
    final content = raw['content'] is Map
        ? Map<String, dynamic>.from(raw['content'] as Map)
        : const <String, dynamic>{};
    final uriStr = (content['uri'] as String? ?? '').trim();
    final entryType = (content['entry_type'] as String? ?? '').trim().toLowerCase();
    final name = (content['name'] as String? ?? '').trim();
    final note = (raw['note'] as String? ?? '').trim();

    Map<String, String> fields = <String, String>{};
    String title = name;

    if (uriStr.isNotEmpty) {
      final parsed = _parseOtpUri(uriStr, entryType: entryType);
      if (parsed == null) {
        if (uriStr.toLowerCase().startsWith('steam://') ||
            uriStr.toLowerCase().startsWith('otpauth://')) {
          warnings.add(
            skippedEntryWarning(
              title.isNotEmpty ? title : 'Authenticator',
              'its code URI couldn\'t be read',
            ),
          );
          return null;
        }
        fields['totp_secret'] = uriStr;
        if (entryType == 'steam') fields['totp_type'] = OtpKind.steam.wireName;
        if (note.isNotEmpty) fields['notes'] = note;
      } else {
        final issuer = parsed.issuer;
        final account = name.isNotEmpty ? name : parsed.pathAccount;
        final label = title.isNotEmpty
            ? title
            : (issuer.isNotEmpty ? issuer : account);
        if (parsed.kind != OtpKind.steam && normalizeOtpAlgorithm(parsed.algorithm) == null) {
          warnings.add(
            skippedEntryWarning(
              label.isNotEmpty ? label : 'Authenticator',
              unsupportedAlgorithmReason((parsed.algorithm ?? '').toUpperCase()),
            ),
          );
          return null;
        }
        title = label;
        fields = authenticatorFields(
          issuer: issuer,
          account: account,
          secret: parsed.secret,
          kind: parsed.kind,
          algorithm: parsed.algorithm,
          digits: parsed.digits,
          period: parsed.period,
          counter: parsed.counter,
          notes: note,
        );
      }
    } else if (note.isNotEmpty) {
      fields['notes'] = note;
    }

    return ExchangeRecord(
      type: VaultItemType.authenticator,
      title: title.isNotEmpty ? title : 'Authenticator',
      fields: fields,
    );
  }

  void _decodeProtonPassVaults(
    dynamic vaultsData,
    List<ExchangeRecord> records,
    List<String> warnings,
    Uint8List? archive,
  ) {
    final vaultsList = <Map<String, dynamic>>[];
    if (vaultsData is Map) {
      for (final v in vaultsData.values) {
        if (v is Map) vaultsList.add(Map<String, dynamic>.from(v));
      }
    } else if (vaultsData is List) {
      for (final v in vaultsData) {
        if (v is Map) vaultsList.add(Map<String, dynamic>.from(v));
      }
    }

    for (final vault in vaultsList) {
      final vaultName = (vault['name'] as String? ?? '').trim();
      final items = vault['items'];
      if (items is! List) continue;

      final folders = {
        for (final f in vault['folders'] is List ? vault['folders'] as List : const [])
          if (f is Map) f['folderId']: f,
      };
      List<String> folderPath(Object? id) {
        final path = <String>[];
        final seen = <Object?>{};
        while (folders[id] != null && seen.add(id)) {
          final name = '${folders[id]!['name'] ?? ''}'.trim();
          if (name.isNotEmpty) path.insert(0, name);
          id = folders[id]!['parentFolderId'];
        }
        return [if (vaultName.isNotEmpty) vaultName, ...path];
      }

      for (final rawItem in items) {
        if (rawItem is! Map) continue;
        try {
          final record = _passItemToRecord(
            Map<String, dynamic>.from(rawItem),
            folderPath(rawItem['folderId']),
            warnings,
          );
          if (record != null) {
            if (archive != null) _readFiles(archive, rawItem['files'], record, warnings);
            records.add(record);
          }
        } catch (e) {
          warnings.add('Skipped item: $e');
        }
      }
    }
  }

  /// The files a Pass item lists, up to what one item of this app holds.
  void _readFiles(Uint8List archive, Object? names, ExchangeRecord record, List<String> warnings) {
    if (names is! List) return;
    for (final name in names.whereType<String>()) {
      final bytes = readZipEntry(archive, protonPassFile(name));
      if (bytes == null || attachmentsSize(record.attachments) + bytes.length > kMaxAttachmentBytes) {
        warnings.add('The file "$name" on "${record.title}" was not imported.');
        continue;
      }
      record.attachments.add(
        ItemAttachment.fromBytes(
          uniqueAttachmentName(
            record.attachments.map((a) => a.name),
            safeFileName(name),
          ),
          bytes,
        ),
      );
    }
  }

  /// Proton Pass has nine item types with their own sets of fields. Anything
  /// without a matching field here becomes a custom field, so nothing that
  /// was typed into Proton is dropped. A passkey that can't be converted is
  /// reported.
  ExchangeRecord? _passItemToRecord(
    Map<String, dynamic> raw,
    List<String> folderPath,
    List<String> warnings,
  ) {
    final data = raw['data'] as Map<String, dynamic>? ?? {};
    final metadata = data['metadata'] as Map<String, dynamic>? ?? {};
    final content = data['content'] as Map<String, dynamic>? ?? {};
    final itemType = (data['type'] as String? ?? 'login').toLowerCase();

    final title = (metadata['name'] as String? ?? '').trim();
    final note = (metadata['note'] as String? ?? '').trim();

    final fields = <String, String>{};
    final hidden = <String>{};
    var type = VaultItemType.secureNote;
    var fallbackTitle = 'Item';

    String read(String key) => '${content[key] ?? ''}'.trim();
    void put(String key, String value) {
      if (value.isNotEmpty) fields[key] = value;
    }

    switch (itemType) {
      case 'login':
        type = VaultItemType.password;
        put('notes', note);
        // Proton writes both keys and leaves the unused one as "", so take
        // the first non-empty value rather than the first present key.
        final email = read('itemEmail');
        var username = read('itemUsername');
        if (username.isEmpty) username = read('username');
        if (username.isEmpty) username = email;
        put('username', username);
        put('password', read('password'));
        fallbackTitle = username.isNotEmpty ? username : 'Login';

        setWebsites(fields, _links(content));
        // A login has one username field; keep the address too.
        if (email.isNotEmpty && email != username) {
          addImportedField(fields, 'Email', email);
        }

        final totpUri = read('totpUri');
        if (totpUri.isNotEmpty) {
          final parsed = _parseOtpUri(totpUri);
          if (parsed != null && parsed.issuer.isNotEmpty && !fields.containsKey('issuer')) {
            fields['issuer'] = parsed.issuer;
          }
          fields['totp_secret'] = loginTotpValue(totpUri);
        }

        importPasskeys(
          content['passkeys'],
          convert: protonPasskeyFields,
          loginTitle: title.isNotEmpty ? title : fallbackTitle,
          fields: fields,
          warnings: warnings,
        );

      case 'alias':
        type = VaultItemType.password;
        put('notes', note);
        final address = '${raw['aliasEmail'] ?? ''}'.trim();
        put('username', address);
        fallbackTitle = address.isNotEmpty ? address : 'Alias';

      case 'creditcard' || 'card':
        type = VaultItemType.paymentCard;
        fallbackTitle = 'Card';
        put('notes', note);
        put('cardholder', read('cardholderName'));
        put('number', read('number'));
        put('expiry', _cardExpiry(read('expirationDate')));
        put('cvv', read('verificationNumber'));
        put('pin', read('pin'));

      case 'identity':
        type = VaultItemType.identity;
        put('notes', note);
        _readIdentity(content, fields, hidden);
        fallbackTitle = fields['full_name'] ?? 'Identity';

      case 'note':
        fallbackTitle = 'Note';
        final body = read('note');
        put('content', body.isNotEmpty ? body : note);

      default:
        final totpUri = read('totpUri');
        if (totpUri.isNotEmpty) {
          type = VaultItemType.authenticator;
          fallbackTitle = 'Authenticator';
          put('notes', note);
          final parsed = _parseOtpUri(totpUri);
          if (parsed == null) {
            fields['totp_secret'] = totpUri;
          } else if (parsed.kind != OtpKind.steam &&
              normalizeOtpAlgorithm(parsed.algorithm) == null) {
            warnings.add(
              skippedEntryWarning(
                title.isNotEmpty ? title : fallbackTitle,
                unsupportedAlgorithmReason((parsed.algorithm ?? '').toUpperCase()),
              ),
            );
            return null;
          } else {
            fields.addAll(
              authenticatorFields(
                issuer: parsed.issuer,
                account: parsed.pathAccount,
                secret: parsed.secret,
                kind: parsed.kind,
                algorithm: parsed.algorithm,
                digits: parsed.digits,
                period: parsed.period,
                counter: parsed.counter,
                notes: note,
              ),
            );
          }
          break;
        }
        // SSH keys, Wi-Fi networks, custom items and whatever comes next.
        put('content', note);
        _readOtherContent(content, type, fields, hidden);
    }

    _addExtraFields(data['extraFields'], type, fields, hidden);

    return ExchangeRecord(
      type: type,
      title: title.isNotEmpty ? title : fallbackTitle,
      fields: fields,
      hiddenFields: hidden,
      folderPath: folderPath,
    );
  }

  List<String> _links(Map<String, dynamic> content) {
    List<String> clean(Iterable<Object?> values) => [
      for (final v in values)
        if (v is String && v.trim().isNotEmpty) v.trim(),
    ];
    final urls = content['urls'];
    final found = urls is List ? clean(urls) : <String>[];
    if (found.isNotEmpty) return found;
    final autofill = content['autofillUrls'];
    return autofill is List
        ? clean(autofill.map((e) => e is Map ? e['url'] : e))
        : found;
  }

  /// Proton writes "YYYY-MM"; the card's field is "MM/YY".
  String _cardExpiry(String value) {
    final match = RegExp(r'^(\d{4})-(\d{1,2})$').firstMatch(value);
    if (match == null) return value;
    return '${match[2]!.padLeft(2, '0')}/${match[1]!.substring(2)}';
  }

  void _readIdentity(
    Map<String, dynamic> content,
    Map<String, String> fields,
    Set<String> hidden,
  ) {
    final rest = Map<String, dynamic>.from(content);
    String take(String key) => '${rest.remove(key) ?? ''}'.trim();
    void put(String key, String value) {
      if (value.isNotEmpty) fields[key] = value;
    }

    final nameParts = {
      'First name': take('firstName'),
      'Middle name': take('middleName'),
      'Last name': take('lastName'),
    };
    final joined = nameParts.values.where((v) => v.isNotEmpty).join(' ');
    final fullName = take('fullName');
    put('full_name', fullName.isNotEmpty ? fullName : joined);
    put('dob', take('birthdate'));
    put('passport_no', take('passportNumber'));
    put('national_id', take('socialSecurityNumber'));
    put('drivers_license', take('licenseNumber'));
    put('phone', take('phoneNumber'));
    put('email', take('email'));
    put(
      'address',
      [
        take('streetAddress'),
        take('city'),
        take('stateOrProvince'),
        take('zipOrPostalCode'),
        take('countryOrRegion'),
      ].where((v) => v.isNotEmpty).join(', '),
    );

    // Only worth repeating when they say something the full name doesn't.
    if (joined.isNotEmpty && joined != fields['full_name']) {
      nameParts.forEach((name, value) => addImportedField(fields, name, value));
    }
    for (final entry in kProtonIdentityLabels.entries) {
      addImportedField(fields, entry.value, take(entry.key));
    }

    for (final key in const [
      'extraPersonalDetails',
      'extraAddressDetails',
      'extraContactDetails',
      'extraWorkDetails',
    ]) {
      _addExtraFields(rest.remove(key), VaultItemType.identity, fields, hidden);
    }
    _addSections(rest.remove('extraSections'), VaultItemType.identity, fields, hidden);

    // Anything Proton adds later.
    for (final e in rest.entries) {
      if (e.value is String || e.value is num) {
        addImportedField(fields, e.key, '${e.value}'.trim());
      }
    }
  }

  void _readOtherContent(
    Map<String, dynamic> content,
    VaultItemType type,
    Map<String, String> fields,
    Set<String> hidden,
  ) {
    for (final e in content.entries) {
      final value = e.value;
      if (e.key == 'sections') {
        _addSections(value, type, fields, hidden);
      } else if (e.key == 'security') {
        // Wi-Fi security is an enum: 0 is "unspecified".
        const names = ['', 'WPA', 'WPA2', 'WPA3', 'WEP'];
        final name = value is int
            ? (value > 0 && value < names.length ? names[value] : '')
            : '${value ?? ''}';
        addImportedField(fields, 'Security', name);
      } else if (value is String && value.trim().isNotEmpty) {
        final key = addImportedField(fields, _contentLabels[e.key] ?? e.key, value);
        if (key != null && (e.key == 'privateKey' || e.key == 'password')) {
          hidden.add(key);
        }
      }
    }
  }

  void _addSections(
    Object? sections,
    VaultItemType type,
    Map<String, String> fields,
    Set<String> hidden,
  ) {
    if (sections is! List) return;
    for (final section in sections) {
      if (section is! Map) continue;
      final name = '${section['sectionName'] ?? ''}'.trim();
      _addExtraFields(
        section['sectionFields'],
        type,
        fields,
        hidden,
        prefix: name.isEmpty ? '' : '$name: ',
      );
    }
  }

  /// The user's own fields, each `{fieldName, type, data}`.
  void _addExtraFields(
    Object? extras,
    VaultItemType type,
    Map<String, String> fields,
    Set<String> hidden, {
    String prefix = '',
  }) {
    if (extras is! List) return;
    for (final extra in extras) {
      if (extra is! Map) continue;
      final kind = '${extra['type'] ?? ''}'.toLowerCase();
      final data = extra['data'];
      Object? value = data is Map
          ? data['content'] ?? data['totpUri'] ?? data['timestamp']
          : data;
      if (value is Map) value = value['seconds'];
      var text = '${value ?? ''}';
      if (text.trim().isEmpty) continue;
      if (kind == 'timestamp' && value is num) {
        final date = DateTime.fromMillisecondsSinceEpoch(value.toInt() * 1000, isUtc: true);
        text = date.toIso8601String().split('T').first;
      }
      // A code added as an extra field still drives the login's code.
      if (kind == 'totp' &&
          type == VaultItemType.password &&
          (fields['totp_secret'] ?? '').isEmpty) {
        fields['totp_secret'] = loginTotpValue(text.trim());
        continue;
      }
      final name = '${extra['fieldName'] ?? ''}'.trim();
      final key = addImportedField(fields, '$prefix${name.isEmpty ? 'Field' : name}', text);
      if (key != null && (kind == 'hidden' || kind == 'totp')) hidden.add(key);
    }
  }

  static const Map<String, String> _contentLabels = {
    'privateKey': 'Private key',
    'publicKey': 'Public key',
    'ssid': 'SSID',
    'password': 'Password',
  };

  /// Parses `steam://...` or `otpauth://...` URIs (including escaping literal
  /// `#` characters so query parameters aren't truncated). Returns null if the
  /// input isn't a valid URI with a non-empty secret.
  ({
    String secret,
    OtpKind kind,
    String issuer,
    String pathAccount,
    String? algorithm,
    int? digits,
    int? period,
    int? counter,
  })? _parseOtpUri(String rawUri, {String entryType = ''}) {
    final trimmed = rawUri.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.toLowerCase().startsWith('steam://')) {
      var body = trimmed.substring('steam://'.length);
      final q = body.indexOf('?');
      if (q >= 0) body = body.substring(0, q);
      body = body.replaceAll(RegExp(r'/+$'), '');
      try {
        body = Uri.decodeComponent(body);
      } on ArgumentError {
        // Keep the raw body if percent-decoding fails; never log it because it is the OTP secret.
      }
      final secret = body.trim();
      if (secret.isEmpty) return null;
      return (
        secret: secret,
        kind: OtpKind.steam,
        issuer: '',
        pathAccount: '',
        algorithm: 'SHA1',
        digits: kSteamCodeLength,
        period: 30,
        counter: null,
      );
    }
    try {
      final uri = Uri.parse(trimmed.replaceAll('#', '%23'));
      if (uri.scheme.toLowerCase() != 'otpauth') return null;
      final qp = uri.queryParameters;
      final secret = (qp['secret'] ?? '').trim();
      if (secret.isEmpty) return null;
      final host = uri.host.toLowerCase();
      final kind = entryType == 'steam' || host == 'steam'
          ? OtpKind.steam
          : host == 'hotp'
              ? OtpKind.hotp
              : OtpKind.totp;
      final pathLabel = Uri.decodeComponent(uri.path.replaceFirst(RegExp(r'^/'), ''));
      var issuer = (qp['issuer'] ?? '').trim();
      var pathAccount = pathLabel.trim();
      final colon = pathLabel.indexOf(':');
      if (colon >= 0) {
        if (issuer.isEmpty) issuer = pathLabel.substring(0, colon).trim();
        pathAccount = pathLabel.substring(colon + 1).trim();
      }
      return (
        secret: secret,
        kind: kind,
        issuer: issuer,
        pathAccount: pathAccount,
        algorithm: qp['algorithm'],
        digits: int.tryParse(qp['digits'] ?? ''),
        period: int.tryParse(qp['period'] ?? ''),
        counter: int.tryParse(qp['counter'] ?? ''),
      );
    } on FormatException {
      // Malformed URI; never log it because the exception text can quote the OTP secret.
      return null;
    } on ArgumentError {
      // Invalid percent-encoding in the URI path; never log it because it can quote the OTP secret.
      return null;
    }
  }

  @override
  Future<Uint8List> encode(List<ExchangeRecord> records, {String? password}) async =>
      protonPassArchive(records);

  @override
  int unusablePasskeys(ExchangeRecord record) {
    if (record.type != VaultItemType.password) return 0;
    return passkeysOf(record.fields)
        .where((p) => protonPasskey(record.fields, p.slot, createdAt: 0) == null)
        .length;
  }
}
