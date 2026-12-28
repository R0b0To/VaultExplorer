// Bitwarden's JSON vault export (Settings -> Export vault -> .json,
// plain or password-protected).
// This format has a real type system (login/note/card/identity) that maps
// onto VaultItemType almost one-to-one, and a generic `fields` array on
// every item for anything that doesn't -- so, unlike CSV, this is a
// high-fidelity round trip for every VaultExplorer item type, not just
// logins. See docs/password-interchange.md for the exact field mapping.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/api/vault_hash_api.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/authenticator_backup_crypto.dart';
import 'package:vaultexplorer/data/services/password_interchange/bitwarden_passkey.dart';
import 'package:vaultexplorer/data/services/password_interchange/otp_export.dart';
import 'package:vaultexplorer/data/services/password_interchange/passkey_import.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_format_codec.dart';

const int _bwTypeLogin = 1;
const int _bwTypeSecureNote = 2;
const int _bwTypeCard = 3;
const int _bwTypeIdentity = 4;

/// Ties the extra logins of a split export to the one they came from.
const String _passkeyLinkField = 'VaultExplorer passkey link';

const int _kdfPbkdf2 = 0;
const int _kdfArgon2id = 1;

class BitwardenJsonCodec
    implements PasswordFormatCodec, LimitsPasskeys, NamesItsFile {
  final VaultCryptoApi _crypto;
  final VaultHashApi _hash;
  const BitwardenJsonCodec({
    this._crypto = kDefaultBackupCrypto,
    this._hash = kDefaultBackupHash,
  });

  @override
  int unusablePasskeys(ExchangeRecord record) {
    if (record.type != VaultItemType.password) return 0;
    return passkeysOf(record.fields)
        .where((p) => bitwardenCredential(record.fields, p.slot, created: DateTime(0)) == null)
        .length;
  }

  @override
  String get id => 'bitwarden_json';

  @override
  String get displayName => 'Bitwarden (.json)';

  @override
  String get description =>
      'Bitwarden vault export (.json) -- plain or password-protected. High fidelity for every item type.';

  @override
  String fileExtension({required bool encrypted}) => 'json';

  @override
  bool get supportsImport => true;

  @override
  bool get supportsExport => true;

  @override
  bool get isEncrypted => false;

  @override
  bool get isOptionallyEncrypted => true;

  @override
  bool looksLikeThisFormat({required String fileName, Uint8List? bytes}) {
    final lower = fileName.toLowerCase();
    if (lower.contains('bitwarden') && lower.endsWith('.json')) return true;
    if (!lower.endsWith('.json')) return false;
    if (bytes == null) return true;
    try {
      final text = utf8.decode(bytes.take(4096).toList(), allowMalformed: true);
      return text.contains('"items"') ||
          (text.contains('"encrypted"') && text.contains('"passwordProtected"')) ||
          text.contains('"encKeyValidation_DO_NOT_EDIT"');
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DecodedExchange> decode(Uint8List bytes, {String? password}) async {
    final Map<String, dynamic> root;
    try {
      final decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
      if (decoded is! Map<String, dynamic>) throw const FormatException('Root is not a JSON object.');
      root = decoded;
    } catch (e) {
      throw PasswordFileFormatException('Could not parse this file as JSON: $e');
    }

    final Map<String, dynamic> vault;
    if (root['encrypted'] == true) {
      if (root['passwordProtected'] == true || root.containsKey('encKeyValidation_DO_NOT_EDIT')) {
        vault = await _decryptPasswordProtected(root, password);
      } else {
        throw const PasswordFileFormatException(
          'This is an account-restricted Bitwarden export. In Bitwarden, export using the "Password protected" option instead.',
        );
      }
    } else {
      vault = root;
    }

    final rawItems = vault['items'];
    if (rawItems is! List) {
      throw const PasswordFileFormatException('This doesn\'t look like a Bitwarden vault export (no "items" array).');
    }

    final folderNames = <String, String>{};
    final rawFolders = vault['folders'];
    if (rawFolders is List) {
      for (final f in rawFolders) {
        if (f is Map && f['id'] is String && f['name'] is String) {
          folderNames[f['id'] as String] = f['name'] as String;
        }
      }
    }

    final records = <ExchangeRecord>[];
    final warnings = <String>[];
    for (final raw in rawItems) {
      if (raw is! Map) continue;
      try {
        final record = _itemToRecord(Map<String, dynamic>.from(raw), folderNames, warnings);
        if (record != null) records.add(record);
      } catch (e) {
        warnings.add('Skipped an item that could not be read: $e');
      }
    }
    if (records.isEmpty) {
      throw const PasswordFileFormatException('No usable items were found in this export.');
    }
    _rejoinPasskeys(records);
    return DecodedExchange(records, warnings: warnings);
  }

  Future<Map<String, dynamic>> _decryptPasswordProtected(
    Map<String, dynamic> root,
    String? password,
  ) async {
    if (password == null || password.isEmpty) {
      throw const PasswordFileIncorrectPasswordException();
    }
    final rawSalt = root['salt'];
    final kdfType = root['kdfType'] as int? ?? 0;
    final kdfIterations = (root['kdfIterations'] as num?)?.toInt() ?? 100000;
    final encKeyValidation = root['encKeyValidation_DO_NOT_EDIT'] as String?;
    final data = root['data'] as String?;

    if (rawSalt is! String || data == null) {
      throw const PasswordFileFormatException('This Bitwarden export is malformed.');
    }
    if (kdfType != _kdfPbkdf2 && kdfType != _kdfArgon2id) {
      throw const PasswordFileFormatException(
        'This Bitwarden export uses a key derivation this app does not know.',
      );
    }

    // The Argon2id costs come from the file and its memory is allocated up
    // front, so only what Bitwarden itself allows is accepted.
    int cost(String name, int min, int max) {
      final value = root[name];
      if (value is! int || value < min || value > max) {
        throw PasswordFileFormatException(
          'This Bitwarden export asks for an unsupported "$name", so it was not opened.',
        );
      }
      return value;
    }

    final argon2 = kdfType == _kdfArgon2id
        ? (
            iterations: cost('kdfIterations', 2, 10),
            memoryKiB: cost('kdfMemory', 16, 1024) * 1024,
            parallelism: cost('kdfParallelism', 1, 16),
          )
        : null;

    // Helper: parses Bitwarden's "2.<iv_b64>|<ct_b64>|<mac_b64>" string format.
    ({Uint8List iv, Uint8List ct, Uint8List? mac}) parseCipherString(String cs) {
      final dot = cs.indexOf('.');
      final raw = dot >= 0 ? cs.substring(dot + 1) : cs;
      final parts = raw.split('|');
      if (parts.length < 2) {
        throw const PasswordFileFormatException('Invalid cipher format in Bitwarden export.');
      }
      try {
        return (
          iv: Uint8List.fromList(base64.decode(base64.normalize(parts[0].trim()))),
          ct: Uint8List.fromList(base64.decode(base64.normalize(parts[1].trim()))),
          mac: parts.length >= 3
              ? Uint8List.fromList(base64.decode(base64.normalize(parts[2].trim())))
              : null,
        );
      } on FormatException {
        throw const PasswordFileFormatException('Invalid cipher format in Bitwarden export.');
      }
    }

    // HKDF-Expand with SHA-256 for subkey stretching (info = "enc" or "mac").
    // One block is all a 32-byte subkey needs: T(1) = HMAC(PRK, info | 0x01).
    Future<Uint8List> hkdfExpand(Uint8List prk, String info) async {
      final bytes = await computeHmac(
        _crypto,
        key: prk,
        data: Uint8List.fromList([...utf8.encode(info), 1]),
        hash: HmacHash.sha256,
      );
      return Uint8List.fromList(bytes.sublist(0, 32));
    }

    Future<bool> verifyMac(Uint8List macKey, Uint8List iv, Uint8List ct, Uint8List expectedMac) async {
      final computed = await computeHmac(
        _crypto,
        key: macKey,
        data: Uint8List.fromList([...iv, ...ct]),
        hash: HmacHash.sha256,
      );
      if (computed.length != expectedMac.length) return false;
      var diff = 0;
      for (var i = 0; i < computed.length; i++) {
        diff |= computed[i] ^ expectedMac[i];
      }
      return diff == 0;
    }

    // Candidate salt byte representations (Bitwarden uses UTF-8 string bytes,
    // but some third-party export tools store base64-decoded bytes). Argon2id
    // is salted with the SHA-256 of the string, and only that: a second guess
    // would double the cost of every wrong password.
    final saltText = Uint8List.fromList(utf8.encode(rawSalt));
    final candidateSalts = argon2 != null
        ? [await computeSha256(_hash, saltText)]
        : <Uint8List>[saltText, tryBase64Decode(rawSalt)].where((s) => s.isNotEmpty).toList();

    Future<Uint8List> deriveKey(Uint8List salt) => argon2 == null
        ? derivePbkdf2(
            _crypto,
            password: password,
            salt: salt,
            iterations: kdfIterations,
            keyLength: 32,
            hash: Pbkdf2Hash.sha256,
          )
        : deriveArgon2id(
            _crypto,
            password: password,
            salt: salt,
            memoryKiB: argon2.memoryKiB,
            iterations: argon2.iterations,
            parallelism: argon2.parallelism,
            outputLen: 32,
          );

    Uint8List? masterKey;
    Uint8List? stretchedEncKey;
    Uint8List? stretchedMacKey;
    Uint8List? dataEncKey;
    Uint8List? dataMacKey;

    try {
      final validationParts = encKeyValidation != null ? parseCipherString(encKeyValidation) : null;
      final dataParts = parseCipherString(data);

      bool foundValidKey = false;
      for (final saltBytes in candidateSalts) {
        zeroizeBytes(masterKey);
        zeroizeBytes(stretchedEncKey);
        zeroizeBytes(stretchedMacKey);
        masterKey = null;
        stretchedEncKey = null;
        stretchedMacKey = null;
        try {
          masterKey = await deriveKey(saltBytes);
        } on PasswordFileFormatException {
          // The derivation itself failed (too little memory, say), which is
          // not a wrong password.
          rethrow;
        } catch (_) {
          continue;
        }

        stretchedEncKey = await hkdfExpand(masterKey, 'enc');
        stretchedMacKey = await hkdfExpand(masterKey, 'mac');

        if (validationParts != null && validationParts.mac != null) {
          if (await verifyMac(stretchedMacKey, validationParts.iv, validationParts.ct, validationParts.mac!)) {
            foundValidKey = true;
            break;
          }
        } else if (dataParts.mac != null) {
          if (await verifyMac(stretchedMacKey, dataParts.iv, dataParts.ct, dataParts.mac!)) {
            foundValidKey = true;
            break;
          }
        }
      }

      if (!foundValidKey || stretchedEncKey == null || stretchedMacKey == null) {
        throw const PasswordFileIncorrectPasswordException();
      }

      // Step 2: Check encKeyValidation_DO_NOT_EDIT. Bitwarden stores an
      // encrypted UUID here (under 64 bytes), so real exports use the
      // stretched master key directly for the payload; a 64+ byte payload is
      // treated as a wrapped (enc, mac) symmetric key pair.
      if (validationParts != null) {
        final symKey = await openAesCbc(
          _crypto,
          key: stretchedEncKey,
          iv: validationParts.iv,
          ciphertext: validationParts.ct,
        );
        if (symKey.length >= 64) {
          dataEncKey = Uint8List.fromList(symKey.sublist(0, 32));
          dataMacKey = Uint8List.fromList(symKey.sublist(32, 64));
        } else {
          dataEncKey = stretchedEncKey;
          dataMacKey = stretchedMacKey;
        }
      } else {
        dataEncKey = stretchedEncKey;
        dataMacKey = stretchedMacKey;
      }

      // Step 3: Verify and decrypt the vault payload data
      if (dataParts.mac != null) {
        if (!await verifyMac(dataMacKey, dataParts.iv, dataParts.ct, dataParts.mac!)) {
          throw const PasswordFileIncorrectPasswordException();
        }
      }

      final plain = await openAesCbc(
        _crypto,
        key: dataEncKey,
        iv: dataParts.iv,
        ciphertext: dataParts.ct,
      );

      final Object? decoded;
      try {
        final jsonStr = utf8.decode(plain);
        decoded = jsonDecode(jsonStr);
      } on FormatException {
        throw const PasswordFileFormatException('Decrypted Bitwarden data is not valid JSON.');
      }
      if (decoded is! Map) {
        throw const PasswordFileFormatException('Decrypted Bitwarden data is not valid JSON.');
      }
      return Map<String, dynamic>.from(decoded);
    } finally {
      zeroizeBytes(masterKey);
      zeroizeBytes(stretchedEncKey);
      zeroizeBytes(stretchedMacKey);
      zeroizeBytes(dataEncKey);
      zeroizeBytes(dataMacKey);
    }
  }

  static Uint8List tryBase64Decode(String str) {
    try {
      return Uint8List.fromList(base64.decode(base64.normalize(str.trim())));
    } catch (_) {
      return Uint8List(0);
    }
  }

  ExchangeRecord? _itemToRecord(
    Map<String, dynamic> item,
    Map<String, String> folderNames,
    List<String> warnings,
  ) {
    final bwType = (item['type'] as num?)?.toInt();
    final name = item['name'] as String? ?? '';
    final notes = item['notes'] as String? ?? '';
    final favorite = item['favorite'] == true;
    final folderId = item['folderId'] as String?;
    final folderPath = (folderId != null && folderNames.containsKey(folderId))
        ? folderNames[folderId]!.split('/').where((s) => s.isNotEmpty).toList()
        : <String>[];

    final fields = <String, String>{};
    final hidden = <String>{};

    switch (bwType) {
      case _bwTypeLogin:
        final login = (item['login'] as Map?)?.cast<String, dynamic>() ?? const {};
        final uris = login['uris'];
        final links = <String>[
          if (uris is List)
            for (final u in uris)
              if (u is Map && u['uri'] is String && (u['uri'] as String).isNotEmpty)
                u['uri'] as String,
        ];
        fields['username'] = login['username'] as String? ?? '';
        fields['password'] = login['password'] as String? ?? '';
        fields['url'] = '';
        setWebsites(fields, links);
        final totp = login['totp'] as String?;
        if (totp != null && totp.isNotEmpty) fields['totp_secret'] = loginTotpValue(totp);
        fields['notes'] = notes;
        _mergeCustomFields(item, fields, hidden);
        // After the custom fields, so a passkey kept there too isn't doubled.
        importPasskeys(
          login['fido2Credentials'],
          convert: (passkey) =>
              bitwardenPasskeyFields(passkey, loginUsername: fields['username'] ?? ''),
          loginTitle: name.isEmpty ? 'Login' : name,
          fields: fields,
          warnings: warnings,
        );
        return ExchangeRecord(
          type: VaultItemType.password,
          title: name,
          fields: fields,
          folderPath: folderPath,
          favorite: favorite,
          hiddenFields: hidden,
        );

      case _bwTypeSecureNote:
        fields['content'] = notes;
        _mergeCustomFields(item, fields, hidden);
        return ExchangeRecord(
          type: VaultItemType.secureNote,
          title: name,
          fields: fields,
          folderPath: folderPath,
          favorite: favorite,
          hiddenFields: hidden,
        );

      case _bwTypeCard:
        final card = (item['card'] as Map?)?.cast<String, dynamic>() ?? const {};
        final month = card['expMonth'] as String? ?? '';
        final year = card['expYear'] as String? ?? '';
        fields['cardholder'] = card['cardholderName'] as String? ?? '';
        fields['number'] = card['number'] as String? ?? '';
        fields['expiry'] = (month.isEmpty && year.isEmpty)
            ? ''
            : '${month.padLeft(2, '0')}/${year.length >= 2 ? year.substring(year.length - 2) : year}';
        fields['cvv'] = card['code'] as String? ?? '';
        fields['notes'] = notes;
        _mergeCustomFields(item, fields, hidden);
        return ExchangeRecord(
          type: VaultItemType.paymentCard,
          title: name,
          fields: fields,
          folderPath: folderPath,
          favorite: favorite,
          hiddenFields: hidden,
        );

      case _bwTypeIdentity:
        final identity = (item['identity'] as Map?)?.cast<String, dynamic>() ?? const {};
        final first = identity['firstName'] as String? ?? '';
        final middle = identity['middleName'] as String? ?? '';
        final last = identity['lastName'] as String? ?? '';
        final fullName = [first, middle, last].where((s) => s.isNotEmpty).join(' ');
        final addressParts = [
          identity['address1'],
          identity['address2'],
          identity['address3'],
          identity['city'],
          identity['state'],
          identity['postalCode'],
          identity['country'],
        ].whereType<String>().where((s) => s.isNotEmpty);
        fields['full_name'] = fullName;
        fields['national_id'] = identity['ssn'] as String? ?? '';
        fields['drivers_license'] = identity['licenseNumber'] as String? ?? '';
        fields['passport_no'] = identity['passportNumber'] as String? ?? '';
        fields['address'] = addressParts.join(', ');
        fields['phone'] = identity['phone'] as String? ?? '';
        fields['email'] = identity['email'] as String? ?? '';
        fields['notes'] = notes;
        _mergeCustomFields(item, fields, hidden);
        for (final e in const {'title': 'Title', 'company': 'Company', 'username': 'Username'}.entries) {
          addImportedField(fields, e.value, identity[e.key] as String? ?? '');
        }
        return ExchangeRecord(
          type: VaultItemType.identity,
          title: name,
          fields: fields,
          folderPath: folderPath,
          favorite: favorite,
          hiddenFields: hidden,
        );

      default:
        fields['content'] = notes;
        _mergeCustomFields(item, fields, hidden);
        // SSH key items.
        final sshKey = (item['sshKey'] as Map?) ?? const {};
        for (final e in const {
          'privateKey': 'Private key',
          'publicKey': 'Public key',
          'keyFingerprint': 'Fingerprint',
        }.entries) {
          final key = addImportedField(fields, e.value, sshKey[e.key] as String? ?? '');
          if (key != null && e.key == 'privateKey') hidden.add(key);
        }
        return ExchangeRecord(
          type: VaultItemType.secureNote,
          title: name.isEmpty ? '(imported item)' : name,
          fields: fields,
          folderPath: folderPath,
          favorite: favorite,
          hiddenFields: hidden,
        );
    }
  }

  /// Bitwarden's custom fields. Type 1 is its "hidden" kind.
  void _mergeCustomFields(
    Map<String, dynamic> item,
    Map<String, String> fields,
    Set<String> hidden,
  ) {
    final raw = item['fields'];
    if (raw is! List) return;
    for (final f in raw) {
      if (f is! Map) continue;
      final value = f['value'];
      if (value == null) continue;
      final key = addImportedField(fields, f['name'] as String? ?? '', '$value');
      if (key != null && f['type'] == 1) hidden.add(key);
    }
  }

  @override
  Future<Uint8List> encode(List<ExchangeRecord> records, {String? password}) async {
    final folderIds = <String, String>{};
    final folders = <Map<String, String>>[];
    String folderIdFor(List<String> path) {
      if (path.isEmpty) return '';
      final key = path.join('/');
      return folderIds.putIfAbsent(key, () {
        final id = 'f-${folderIds.length + 1}';
        folders.add({'id': id, 'name': key});
        return id;
      });
    }

    final items = [for (final r in records) ..._recordToItems(r, folderIdFor)];

    final root = {
      'encrypted': false,
      'folders': folders,
      'items': items,
    };
    final text = const JsonEncoder.withIndent('  ').convert(root);
    return Uint8List.fromList(utf8.encode(text));
  }

  /// Gives a login back the passkeys [encode] moved into extra logins.
  void _rejoinPasskeys(List<ExchangeRecord> records) {
    final groups = <String, List<ExchangeRecord>>{};
    for (final record in records) {
      final link = record.fields.remove(_passkeyLinkField);
      if (link != null) groups.putIfAbsent(link, () => []).add(record);
    }
    bool hasPassword(ExchangeRecord r) => (r.fields['password'] ?? '').isNotEmpty;
    for (final group in groups.values) {
      final owner = group.firstWhere(hasPassword, orElse: () => group.first);
      final present = {
        for (final p in passkeysOf(owner.fields))
          passkeyIdentity(
            p.relyingParty,
            owner.fields[passkeyFieldKey(kPasskeyCredentialIdKey, p.slot)],
          ),
      };
      for (final extra in group) {
        // One that has since been given a password is an item in its own right.
        if (identical(extra, owner) || hasPassword(extra)) continue;
        for (final passkey in passkeysOf(extra.fields)) {
          final identity = passkeyIdentity(
            passkey.relyingParty,
            extra.fields[passkeyFieldKey(kPasskeyCredentialIdKey, passkey.slot)],
          );
          if (!present.add(identity)) continue;
          addPasskey(owner.fields, {
            for (final entry in extra.fields.entries)
              if (passkeyFieldKey(passkeyBaseKey(entry.key), passkey.slot) == entry.key &&
                  entry.key.startsWith('KPEX_PASSKEY_'))
                passkeyBaseKey(entry.key): entry.value,
          });
        }
        records.remove(extra);
      }
    }
  }

  /// The record's own item, followed by one per further passkey.
  List<Map<String, dynamic>> _recordToItems(
    ExchangeRecord r,
    String Function(List<String>) folderIdFor,
  ) {
    final f = Map<String, String>.from(r.fields);
    String take(String key) => f.remove(key) ?? '';
    final folderId = folderIdFor(r.folderPath);

    final base = <String, dynamic>{
      'id': null,
      'organizationId': null,
      'folderId': folderId.isEmpty ? null : folderId,
      'favorite': r.favorite,
      'name': r.title,
      'notes': null,
      'fields': const <dynamic>[],
      'reprompt': 0,
    };
    var passkeys = const <Map<String, Object?>>[];

    switch (r.type) {
      case VaultItemType.password:
        final username = take('username');
        final pwd = take('password');
        final urls = websitesOf(f);
        f.removeWhere((key, _) => key == kUrlFieldKey || isAdditionalWebsiteKey(key));
        final totp = take('totp_secret');
        base['notes'] = _emptyToNull(take('notes'));
        base['type'] = _bwTypeLogin;
        passkeys = takeBitwardenPasskeys(f, created: r.createdAt ?? DateTime.now());
        base['login'] = {
          'username': _emptyToNull(username),
          'password': _emptyToNull(pwd),
          'totp': _emptyToNull(totp),
          'uris': [for (final uri in urls) {'match': null, 'uri': uri}],
          if (passkeys.isNotEmpty) 'fido2Credentials': [passkeys.first],
        };
        break;
      case VaultItemType.secureNote:
        base['notes'] = _emptyToNull(take('content'));
        base['type'] = _bwTypeSecureNote;
        base['secureNote'] = {'type': 0};
        break;
      case VaultItemType.paymentCard:
        final expiry = take('expiry');
        final parts = expiry.split('/');
        base['notes'] = _emptyToNull(take('notes'));
        base['type'] = _bwTypeCard;
        base['card'] = {
          'cardholderName': _emptyToNull(take('cardholder')),
          'brand': null,
          'number': _emptyToNull(take('number')),
          'expMonth': _emptyToNull(parts.isNotEmpty ? parts[0].trim() : ''),
          'expYear': _emptyToNull(parts.length > 1 ? parts[1].trim() : ''),
          'code': _emptyToNull(take('cvv')),
        };
        break;
      case VaultItemType.identity:
        final fullName = take('full_name');
        final spaceIdx = fullName.indexOf(' ');
        final first = spaceIdx == -1 ? fullName : fullName.substring(0, spaceIdx);
        final last = spaceIdx == -1 ? '' : fullName.substring(spaceIdx + 1);
        base['notes'] = _emptyToNull(take('notes'));
        base['type'] = _bwTypeIdentity;
        base['identity'] = {
          'title': null,
          'firstName': _emptyToNull(first),
          'middleName': null,
          'lastName': _emptyToNull(last),
          'address1': _emptyToNull(take('address')),
          'address2': null,
          'address3': null,
          'city': null,
          'state': null,
          'postalCode': null,
          'country': null,
          'company': null,
          'email': _emptyToNull(take('email')),
          'phone': _emptyToNull(take('phone')),
          'ssn': _emptyToNull(take('national_id')),
          'username': null,
          'passportNumber': _emptyToNull(take('passport_no')),
          'licenseNumber': _emptyToNull(take('drivers_license')),
        };
        break;
      case VaultItemType.bankAccount:
      case VaultItemType.softwareLicense:
        base['notes'] = _emptyToNull(take('notes'));
        base['type'] = _bwTypeSecureNote;
        base['secureNote'] = {'type': 0};
        break;
      case VaultItemType.authenticator:
        final account = take('account');
        final totp = take('totp_secret');
        base['notes'] = _emptyToNull(take('notes'));
        base['type'] = _bwTypeLogin;
        base['login'] = {
          'username': _emptyToNull(account),
          'password': null,
          'totp': _emptyToNull(totp),
          'uris': const <dynamic>[],
        };
        break;
    }

    if (f.isNotEmpty) {
      final existingFields = (base['fields'] as List).cast<dynamic>();
      base['fields'] = [
        ...existingFields,
        ...f.entries.map(
          (e) => {
            'name': e.key,
            'value': e.value,
            'type': isSecretExchangeKey(e.key) || r.hiddenFields.contains(e.key) ? 1 : 0,
            'linkedId': null,
          },
        ),
      ];
    }
    // Bitwarden signs with a login's first passkey only, so each further one
    // gets a login of its own.
    var link = const <Map<String, dynamic>>[];
    if (passkeys.length > 1) {
      link = [
        {'name': _passkeyLinkField, 'value': randomUuid(), 'type': 0, 'linkedId': null},
      ];
      base['fields'] = [...?base['fields'] as List?, ...link];
    }
    return [
      base,
      for (var i = 1; i < passkeys.length; i++)
        {
          ...base,
          'favorite': false,
          'name': '${r.title} (passkey ${i + 1})',
          'notes': null,
          'fields': link,
          'login': {
            'username': passkeys[i]['userName'],
            'password': null,
            'totp': null,
            'uris': [
              {'match': null, 'uri': 'https://${passkeys[i]['rpId']}'},
            ],
            'fido2Credentials': [passkeys[i]],
          },
        },
    ];
  }

  dynamic _emptyToNull(String s) => s.isEmpty ? null : s;
}
