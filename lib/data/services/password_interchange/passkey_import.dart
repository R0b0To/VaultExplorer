/// What the importers of other apps' passkeys share. Each one turns its own
/// entry into the unnumbered `KPEX_PASSKEY_*` fields; this adds them to the
/// login and reports the ones that can't be used.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/data/models/login_extras.dart';

/// Why a passkey can't be used here. [reason] completes "was not imported: …".
class PasskeyImportException implements Exception {
  final String reason;
  const PasskeyImportException(this.reason);

  static const damaged = PasskeyImportException(
    'its data is not in the expected format.',
  );
  static const unsupportedKey = PasskeyImportException(
    'its key type is not supported.',
  );

  /// The count can't be carried over, and a site may refuse a key whose count
  /// went backwards.
  static const hasCounter = PasskeyImportException(
    'it uses a sign-in counter, which this app does not keep.',
  );

  @override
  String toString() => reason;
}

/// Adds every entry of [passkeys] to a login's [fields] through [convert]. One
/// that fails is reported in [warnings] and doesn't hold back the rest.
void importPasskeys(
  Object? passkeys, {
  required Map<String, String> Function(Map<String, dynamic> passkey) convert,
  required String loginTitle,
  required Map<String, String> fields,
  required List<String> warnings,
}) {
  if (passkeys is! List || passkeys.isEmpty) return;
  // A file that went through a KeePass migration can hold the same passkey as
  // custom fields too. Those are already in [fields].
  final present = {
    for (final p in passkeysOf(fields))
      passkeyIdentity(
        p.relyingParty,
        fields[passkeyFieldKey(kPasskeyCredentialIdKey, p.slot)],
      ),
  };
  for (final passkey in passkeys) {
    try {
      if (passkey is! Map) throw PasskeyImportException.damaged;
      final converted = convert(Map<String, dynamic>.from(passkey));
      final identity = passkeyIdentity(
        converted[kPasskeyRelyingPartyKey],
        converted[kPasskeyCredentialIdKey],
      );
      if (!present.contains(identity)) addPasskey(fields, converted);
    } catch (e) {
      // Anything a converter didn't foresee means the entry is damaged.
      final reason = e is PasskeyImportException
          ? e
          : PasskeyImportException.damaged;
      final site = passkey is Map ? '${passkey['rpId'] ?? ''}' : '';
      warnings.add(
        'A passkey${site.isEmpty ? '' : ' for $site'} on "$loginTitle" was not imported: $reason',
      );
    }
  }
}

/// A credential id can be spelled with or without padding, in either alphabet.
(String, String) passkeyIdentity(String? relyingParty, String? credentialId) => (
  relyingParty ?? '',
  (credentialId ?? '')
      .replaceAll('+', '-')
      .replaceAll('/', '_')
      .replaceAll('=', ''),
);

/// Base64 in either alphabet, padded or not.
Uint8List decodeAnyBase64(String value) => base64Decode(
  base64.normalize(value.replaceAll('-', '+').replaceAll('_', '/')),
);

String base64UrlNoPadding(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// A PKCS#8 key in the PEM form KeePassXC writes.
String privateKeyPem(Uint8List der) {
  final body = base64Encode(der);
  return [
    '-----BEGIN PRIVATE KEY-----',
    for (var i = 0; i < body.length; i += 64)
      body.substring(i, i + 64 > body.length ? body.length : i + 64),
    '-----END PRIVATE KEY-----',
  ].join('\n');
}

/// The private scalar of a PKCS#8 P-256 key, and its public point if the key
/// carries it; null for anything else.
({Uint8List d, Uint8List? x, Uint8List? y})? p256KeyParts(Uint8List der) {
  // One element: its content, and what follows it.
  (Uint8List, Uint8List)? element(Uint8List from, int tag) {
    if (from.length < 2 || from[0] != tag) return null;
    var length = from[1];
    var start = 2;
    if (length >= 0x80) {
      final size = length - 0x80;
      if (size < 1 || size > 2 || from.length < 2 + size) return null;
      length = 0;
      for (var i = 0; i < size; i++) {
        length = (length << 8) | from[2 + i];
      }
      start += size;
    }
    if (start + length > from.length) return null;
    return (
      Uint8List.sublistView(from, start, start + length),
      Uint8List.sublistView(from, start + length),
    );
  }

  // id-ecPublicKey on prime256v1.
  const algorithm = [
    0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, //
    0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07,
  ];
  final info = element(der, 0x30);
  if (info == null || info.$2.isNotEmpty) return null;
  final version = element(info.$1, 0x02);
  final alg = version == null ? null : element(version.$2, 0x30);
  final wrapped = alg == null ? null : element(alg.$2, 0x04);
  if (alg == null || wrapped == null || alg.$1.length != algorithm.length) return null;
  for (var i = 0; i < algorithm.length; i++) {
    if (alg.$1[i] != algorithm[i]) return null;
  }
  // ECPrivateKey ::= SEQUENCE { 1, scalar, [0] curve?, [1] public point? }
  final ec = element(wrapped.$1, 0x30);
  final one = ec == null ? null : element(ec.$1, 0x02);
  final scalar = one == null ? null : element(one.$2, 0x04);
  if (scalar == null || scalar.$1.isEmpty || scalar.$1.length > 32) return null;
  final d = Uint8List(32)..setAll(32 - scalar.$1.length, scalar.$1);

  var rest = scalar.$2;
  final curve = element(rest, 0xa0);
  if (curve != null) rest = curve.$2;
  final tagged = element(rest, 0xa1);
  final bits = tagged == null ? null : element(tagged.$1, 0x03)?.$1;
  // Unused bits (0), then the uncompressed point: 04, x, y.
  if (bits == null || bits.length != 66 || bits[0] != 0 || bits[1] != 4) {
    return (d: d, x: null, y: null);
  }
  return (d: d, x: bits.sublist(2, 34), y: bits.sublist(34, 66));
}

/// The fields of a passkey that every passkey format can hold.
const kCarriedPasskeyKeys = {
  kPasskeyUsernameKey,
  kPasskeyPrivateKeyKey,
  kPasskeyCredentialIdKey,
  kPasskeyUserHandleKey,
  kPasskeyRelyingPartyKey,
};

/// After passkey [slot] was written in another app's format, removes its custom
/// fields. They stay if the format lost something: a key outside [carried], or
/// a backup flag that isn't set (both apps sign with the two set).
void dropCarriedPasskey(Map<String, String> fields, int slot, Set<String> carried) {
  final keys = [
    for (final key in fields.keys)
      if (key.startsWith('KPEX_PASSKEY_') && passkeyFieldKey(passkeyBaseKey(key), slot) == key) key,
  ];
  final complete = keys.every((key) {
    final base = passkeyBaseKey(key);
    if (base == kPasskeyFlagBeKey || base == kPasskeyFlagBsKey) return fields[key] == '1';
    return carried.contains(base);
  });
  if (complete) keys.forEach(fields.remove);
}
