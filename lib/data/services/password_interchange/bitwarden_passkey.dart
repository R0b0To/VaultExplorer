/// Converts between a Bitwarden export's `login.fido2Credentials` and the
/// fields this app, KeePassXC and KeePassDX use.
///
/// Bitwarden already keeps the private key as PKCS#8 (unpadded base64url). Its
/// credential id is a UUID for the passkeys it made itself, and "b64." plus
/// base64url for the ones it got from somewhere else.
library;

import 'dart:typed_data';

import 'package:vaultexplorer/data/models/login_extras.dart';
import 'package:vaultexplorer/data/services/password_interchange/passkey_import.dart';

/// The fields of [passkey] under the unnumbered `KPEX_PASSKEY_*` names.
/// [loginUsername] stands in when the passkey names no user. Throws
/// [PasskeyImportException], or [FormatException] for broken base64.
Map<String, String> bitwardenPasskeyFields(
  Map<String, dynamic> passkey, {
  String loginUsername = '',
}) {
  String text(String key) {
    final value = passkey[key];
    return value is String ? value : '';
  }

  if ((int.tryParse('${passkey['counter'] ?? ''}') ?? 0) > 0) {
    throw PasskeyImportException.hasCounter;
  }

  final relyingParty = text('rpId');
  final credentialId = _credentialId(text('credentialId'));
  final privateKey = decodeAnyBase64(text('keyValue'));
  if (relyingParty.isEmpty || credentialId.isEmpty || privateKey.isEmpty) {
    throw PasskeyImportException.damaged;
  }
  if (!_isPkcs8(privateKey, _signableAlgorithms)) {
    throw PasskeyImportException.unsupportedKey;
  }

  var username = text('userName');
  if (username.isEmpty) username = text('userDisplayName');
  if (username.isEmpty) username = loginUsername;

  return {
    kPasskeyUsernameKey: username,
    kPasskeyPrivateKeyKey: privateKeyPem(privateKey),
    kPasskeyCredentialIdKey: base64UrlNoPadding(credentialId),
    kPasskeyUserHandleKey: base64UrlNoPadding(
      decodeAnyBase64(text('userHandle')),
    ),
    kPasskeyRelyingPartyKey: relyingParty,
    // Bitwarden registers its passkeys as synced (backup eligible and backed up).
    kPasskeyFlagBeKey: '1',
    kPasskeyFlagBsKey: '1',
  };
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// The raw credential id, which is what the site knows the passkey by.
Uint8List _credentialId(String value) {
  if (value.startsWith('b64.')) return decodeAnyBase64(value.substring(4));
  // Some migration tools leave the "b64." marker off.
  if (!_uuid.hasMatch(value)) return decodeAnyBase64(value);
  final hex = value.replaceAll('-', '');
  return Uint8List.fromList([
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
}

// The start of a key's AlgorithmIdentifier: id-ecPublicKey on prime256v1 (ES256).
const _p256 = [
  0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, //
  0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07,
];

/// Each key WebAuthn.kt can sign with.
const _signableAlgorithms = [
  _p256,
  // Ed25519.
  [0x06, 0x03, 0x2b, 0x65, 0x70],
  // rsaEncryption (RS256).
  [0x06, 0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01],
];

/// Whether [der] is a complete PKCS#8 key of one of [algorithms]. A key that
/// isn't would be carried over fine and then fail at the site.
bool _isPkcs8(Uint8List der, List<List<int>> algorithms) {
  var offset = 0;

  // Reads a tag and length, leaving [offset] at the content. -1 if it doesn't fit.
  int enter(int tag) {
    if (offset + 2 > der.length || der[offset] != tag) return -1;
    var length = der[offset + 1];
    offset += 2;
    if (length >= 0x80) {
      final size = length - 0x80;
      if (size < 1 || size > 2 || offset + size > der.length) return -1;
      length = 0;
      for (var i = 0; i < size; i++) {
        length = (length << 8) | der[offset++];
      }
    }
    return offset + length <= der.length ? length : -1;
  }

  // PrivateKeyInfo ::= SEQUENCE { version, AlgorithmIdentifier, OCTET STRING }
  final total = enter(0x30);
  if (total < 0 || total != der.length - offset) return false;
  final version = enter(0x02);
  if (version < 0) return false;
  offset += version;
  final length = enter(0x30);
  if (length < 0) return false;
  final start = offset;
  final known = algorithms.any((id) {
    if (length < id.length) return false;
    for (var i = 0; i < id.length; i++) {
      if (der[start + i] != id[i]) return false;
    }
    return true;
  });
  offset = start + length;
  return known && enter(0x04) > 0;
}

// ── Export ──────────────────────────────────────────────────────────────────

/// Passkey [slot] of a login's [fields] as a `fido2Credentials` entry, or null
/// when Bitwarden couldn't sign with it: it takes ECDSA keys, and of those this
/// app holds only P-256.
Map<String, Object?>? bitwardenCredential(
  Map<String, String> fields,
  int slot, {
  required DateTime created,
}) {
  String value(String key) => fields[passkeyFieldKey(key, slot)] ?? '';

  final relyingParty = value(kPasskeyRelyingPartyKey);
  final Uint8List privateKey;
  final Uint8List credentialId;
  final Uint8List userHandle;
  try {
    privateKey = decodeAnyBase64(
      value(kPasskeyPrivateKeyKey).replaceAll(_pemArmor, ''),
    );
    credentialId = decodeAnyBase64(value(kPasskeyCredentialIdKey));
    userHandle = decodeAnyBase64(value(kPasskeyUserHandleKey));
  } on FormatException {
    return null;
  }
  if (relyingParty.isEmpty ||
      credentialId.isEmpty ||
      !_isPkcs8(privateKey, const [_p256])) {
    return null;
  }

  final username = value(kPasskeyUsernameKey);
  return {
    'credentialId': _bitwardenCredentialId(credentialId),
    'keyType': 'public-key',
    'keyAlgorithm': 'ECDSA',
    'keyCurve': 'P-256',
    'keyValue': base64UrlNoPadding(privateKey),
    'rpId': relyingParty,
    'userHandle': userHandle.isEmpty ? null : base64UrlNoPadding(userHandle),
    'userName': username.isEmpty ? null : username,
    // Bitwarden only counts up from a counter above zero; these have none.
    'counter': '0',
    'rpName': relyingParty,
    'userDisplayName': username.isEmpty ? null : username,
    'discoverable': 'true',
    // A JavaScript date holds milliseconds, no finer.
    'creationDate': DateTime.fromMillisecondsSinceEpoch(
      created.millisecondsSinceEpoch,
      isUtc: true,
    ).toIso8601String(),
  };
}

/// Takes out of a login's [fields] the passkeys Bitwarden can sign with, as
/// `fido2Credentials` entries. A passkey that format can't hold all of (a PRF
/// secret, other flags) keeps its fields as well, and other key types stay only
/// as fields.
List<Map<String, Object?>> takeBitwardenPasskeys(
  Map<String, String> fields, {
  required DateTime created,
}) {
  final credentials = <Map<String, Object?>>[];
  for (final passkey in passkeysOf(fields)) {
    final credential = bitwardenCredential(
      fields,
      passkey.slot,
      created: created,
    );
    if (credential == null) continue;
    credentials.add(credential);
    final keys = [
      for (final key in fields.keys)
        if (key.startsWith('KPEX_PASSKEY_') &&
            passkeyFieldKey(passkeyBaseKey(key), passkey.slot) == key)
          key,
    ];
    final allCarried = keys.every(
      (key) => switch (passkeyBaseKey(key)) {
        kPasskeyUsernameKey ||
        kPasskeyPrivateKeyKey ||
        kPasskeyCredentialIdKey ||
        kPasskeyUserHandleKey ||
        kPasskeyRelyingPartyKey => true,
        // Bitwarden always signs with these two set.
        kPasskeyFlagBeKey || kPasskeyFlagBsKey => fields[key] == '1',
        _ => false,
      },
    );
    if (allCarried) keys.forEach(fields.remove);
  }
  return credentials;
}

final _pemArmor = RegExp(r'-----[A-Z ]+-----|\s');

/// Bitwarden's spelling of a credential id: a UUID for 16 bytes, "b64." and
/// base64url for any other length.
String _bitwardenCredentialId(Uint8List id) {
  if (id.length != 16) return 'b64.${base64UrlNoPadding(id)}';
  final hex = [
    for (final byte in id) byte.toRadixString(16).padLeft(2, '0'),
  ].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
