/// Turns one entry of a Bitwarden export's `login.fido2Credentials` into the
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
  if (!_isSignablePkcs8(privateKey))
    throw PasskeyImportException.unsupportedKey;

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

/// The start of the AlgorithmIdentifier of each key WebAuthn.kt can sign with.
const _signableAlgorithms = [
  // id-ecPublicKey on prime256v1 (ES256).
  [
    0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, //
    0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07,
  ],
  // Ed25519.
  [0x06, 0x03, 0x2b, 0x65, 0x70],
  // rsaEncryption (RS256).
  [0x06, 0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01],
];

/// Whether [der] is a complete PKCS#8 key of a kind this app can sign with. A
/// key that isn't would import fine and then fail at the site.
bool _isSignablePkcs8(Uint8List der) {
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
  final known = _signableAlgorithms.any((id) {
    if (length < id.length) return false;
    for (var i = 0; i < id.length; i++) {
      if (der[start + i] != id[i]) return false;
    }
    return true;
  });
  offset = start + length;
  return known && enter(0x04) > 0;
}
