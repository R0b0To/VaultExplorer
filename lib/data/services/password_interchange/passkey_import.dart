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
      _identity(
        p.relyingParty,
        fields[passkeyFieldKey(kPasskeyCredentialIdKey, p.slot)],
      ),
  };
  for (final passkey in passkeys) {
    try {
      if (passkey is! Map) throw PasskeyImportException.damaged;
      final converted = convert(Map<String, dynamic>.from(passkey));
      final identity = _identity(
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
(String, String) _identity(String? relyingParty, String? credentialId) => (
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
