/// Turns one passkey of a Proton Pass export into the fields this app, KeePassXC
/// and KeePassDX use.
///
/// Proton keeps a passkey as a MessagePack blob (base64 in the JSON export),
/// with the private key stored as COSE key parameters. Nothing in it is
/// encrypted beyond the export itself; it only has to be re-written as PKCS#8.
/// The layout is the one in Proton's `proton-pass-common` library.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vaultexplorer/data/models/login_extras.dart';

/// Why a passkey can't be used here. [reason] completes "was not imported: …".
class ProtonPasskeyException implements Exception {
  final String reason;
  const ProtonPasskeyException(this.reason);

  @override
  String toString() => reason;
}

const _damaged = ProtonPasskeyException('its data is not in the expected format.');

/// The fields of [passkey], an entry of a login's `content.passkeys`, under the
/// unnumbered `KPEX_PASSKEY_*` names. Throws [ProtonPasskeyException].
Map<String, String> protonPasskeyFields(Map<String, dynamic> passkey) {
  try {
    return _convert(passkey);
  } on ProtonPasskeyException {
    rethrow;
  } catch (_) {
    throw _damaged;
  }
}

Map<String, String> _convert(Map<String, dynamic> passkey) {
  final blob = _base64(passkey['content']);
  if (blob == null) throw _damaged;
  final outer = _MessagePack.decode(blob) as Map;
  if (outer['v'] != 1) {
    throw const ProtonPasskeyException('it uses a newer Proton format than this app knows.');
  }
  final inner = _MessagePack.decode(_bytes(outer['c'])!) as Map;

  // Proton's own export to other apps leaves these out too: the count can't be
  // carried over, and a site may refuse a key whose count went backwards.
  final counter = inner['cnt'];
  if (counter is int && counter > 0) {
    throw const ProtonPasskeyException('it uses a sign-in counter, which this app does not keep.');
  }

  final key = inner['key'] as Map;
  final params = <int, Object?>{};
  for (final pair in key['par'] as List) {
    final label = (pair as List)[0] as Map;
    if (label['t'] == 'int') params[label['c'] as int] = (pair[1] as Map)['c'];
  }

  final rpId = _text(inner['rid']) ?? _text(passkey['rpId']);
  final credentialId = _bytes(inner['cid']) ?? _base64(passkey['credentialId']);
  if (rpId == null || credentialId == null || credentialId.isEmpty) throw _damaged;
  final userHandle = _bytes(inner['uhd']) ?? _base64(passkey['userHandle']) ?? _base64(passkey['userId']);
  final prf = _bytes(((inner['ext'] as Map?)?['hmac_secret'] as Map?)?['cred_with_uv']);

  return {
    kPasskeyUsernameKey: _text(passkey['userName']) ?? _text(inner['un']) ?? '',
    kPasskeyPrivateKeyKey: _pem(_pkcs8((key['kty'] as Map)['c'], params)),
    kPasskeyCredentialIdKey: _base64Url(credentialId),
    kPasskeyUserHandleKey: userHandle == null ? '' : _base64Url(userHandle),
    kPasskeyRelyingPartyKey: rpId,
    // Proton registers its passkeys as synced (backup eligible and backed up).
    kPasskeyFlagBeKey: '1',
    kPasskeyFlagBsKey: '1',
    if (prf != null && prf.isNotEmpty) kPasskeyPrfKey: _base64Url(prf),
  };
}

String? _text(Object? value) => value is String && value.isNotEmpty ? value : null;

/// MessagePack writers put a byte string either as `bin` or as a list of numbers.
Uint8List? _bytes(Object? value) {
  if (value is Uint8List) return value;
  if (value is List && value.every((b) => b is int && b >= 0 && b <= 255)) {
    return Uint8List.fromList(value.cast<int>());
  }
  return null;
}

Uint8List? _base64(Object? value) {
  if (value is! String || value.isEmpty) return _bytes(value);
  return base64Decode(base64.normalize(value.replaceAll('-', '+').replaceAll('_', '/')));
}

String _base64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// A COSE key parameter holding an integer: 16 little-endian bytes.
int? _integer(Object? value) {
  final bytes = value is Map ? _bytes(value['inner']) : null;
  if (bytes == null || bytes.isEmpty || bytes.skip(1).any((b) => b != 0)) return null;
  return bytes.first;
}

/// PKCS#8 DER of the private key, from COSE parameters (RFC 9053).
Uint8List _pkcs8(Object? keyType, Map<int, Object?> params) {
  final curve = _integer(params[-1]);
  final d = _bytes(params[-4]);
  if (d != null && d.length == 32) {
    if (keyType == 'EC2' && curve == 1) return _p256(d, _bytes(params[-2]), _bytes(params[-3]));
    if (keyType == 'OKP' && curve == 6) return _ed25519(d);
  }
  throw const ProtonPasskeyException('its key type is not supported.');
}

/// One DER element. Every length here is below 256.
List<int> _der(int tag, List<int> content) => [
      tag,
      if (content.length >= 128) 0x81,
      content.length,
      ...content,
    ];

Uint8List _p256(Uint8List d, Uint8List? x, Uint8List? y) {
  const version0 = [0x02, 0x01, 0x00];
  const version1 = [0x02, 0x01, 0x01];
  // id-ecPublicKey with the curve prime256v1.
  const algorithm = [
    0x30, 0x13, //
    0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01,
    0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07,
  ];
  final hasPoint = x != null && y != null && x.length == 32 && y.length == 32;
  final ecKey = _der(0x30, [
    ...version1,
    ..._der(0x04, d),
    if (hasPoint) ..._der(0xa1, _der(0x03, [0x00, 0x04, ...x, ...y])),
  ]);
  return Uint8List.fromList(_der(0x30, [...version0, ...algorithm, ..._der(0x04, ecKey)]));
}

Uint8List _ed25519(Uint8List seed) => Uint8List.fromList(_der(0x30, [
      0x02, 0x01, 0x00, //
      0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70,
      ..._der(0x04, _der(0x04, seed)),
    ]));

String _pem(Uint8List der) {
  final body = base64Encode(der);
  return [
    '-----BEGIN PRIVATE KEY-----',
    for (var i = 0; i < body.length; i += 64)
      body.substring(i, i + 64 > body.length ? body.length : i + 64),
    '-----END PRIVATE KEY-----',
  ].join('\n');
}

/// The part of MessagePack that Rust's `rmp-serde` writes. The input comes from
/// an imported file, so lengths are checked before anything is allocated.
class _MessagePack {
  final Uint8List _bytes;
  int _offset = 0;

  _MessagePack(this._bytes);

  static Object? decode(Uint8List bytes) => _MessagePack(bytes)._value(0);

  Uint8List _take(int length) {
    if (length < 0 || length > _bytes.length - _offset) {
      throw const FormatException('Truncated MessagePack');
    }
    final out = Uint8List.sublistView(_bytes, _offset, _offset + length);
    _offset += length;
    return out;
  }

  int _uint(int size) => _take(size).fold(0, (value, byte) => (value << 8) | byte);

  int _int(int size) {
    final value = _uint(size);
    // A 64-bit value already wraps to its signed form.
    if (size == 8) return value;
    final sign = 1 << (size * 8 - 1);
    return value >= sign ? value - (sign << 1) : value;
  }

  String _string(int length) => utf8.decode(_take(length));

  List<Object?> _list(int length, int depth) {
    if (length > _bytes.length - _offset) throw const FormatException('Truncated MessagePack');
    return [for (var i = 0; i < length; i++) _value(depth + 1)];
  }

  Map<Object?, Object?> _map(int length, int depth) {
    if (length > _bytes.length - _offset) throw const FormatException('Truncated MessagePack');
    final out = <Object?, Object?>{};
    for (var i = 0; i < length; i++) {
      final key = _value(depth + 1);
      out[key] = _value(depth + 1);
    }
    return out;
  }

  Object? _value(int depth) {
    if (depth > 16) throw const FormatException('MessagePack nested too deeply');
    final tag = _uint(1);
    if (tag <= 0x7f) return tag;
    if (tag >= 0xe0) return tag - 256;
    if (tag & 0xf0 == 0x80) return _map(tag & 0x0f, depth);
    if (tag & 0xf0 == 0x90) return _list(tag & 0x0f, depth);
    if (tag & 0xe0 == 0xa0) return _string(tag & 0x1f);
    return switch (tag) {
      0xc0 => null,
      0xc2 => false,
      0xc3 => true,
      0xc4 => _take(_uint(1)),
      0xc5 => _take(_uint(2)),
      0xc6 => _take(_uint(4)),
      0xca => ByteData.sublistView(_take(4)).getFloat32(0),
      0xcb => ByteData.sublistView(_take(8)).getFloat64(0),
      0xcc => _uint(1),
      0xcd => _uint(2),
      0xce => _uint(4),
      0xcf => _uint(8),
      0xd0 => _int(1),
      0xd1 => _int(2),
      0xd2 => _int(4),
      0xd3 => _int(8),
      0xd9 => _string(_uint(1)),
      0xda => _string(_uint(2)),
      0xdb => _string(_uint(4)),
      0xdc => _list(_uint(2), depth),
      0xdd => _list(_uint(4), depth),
      0xde => _map(_uint(2), depth),
      0xdf => _map(_uint(4), depth),
      _ => throw const FormatException('Unsupported MessagePack type'),
    };
  }
}
