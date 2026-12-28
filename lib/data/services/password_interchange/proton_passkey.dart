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
import 'package:vaultexplorer/data/services/password_interchange/passkey_import.dart';

/// The fields of [passkey], an entry of a login's `content.passkeys`, under the
/// unnumbered `KPEX_PASSKEY_*` names. Throws [PasskeyImportException], and can
/// throw anything else when the blob is damaged.
Map<String, String> protonPasskeyFields(Map<String, dynamic> passkey) {
  final blob = _base64(passkey['content']);
  if (blob == null) throw PasskeyImportException.damaged;
  final outer = _MessagePack.decode(blob) as Map;
  if (outer['v'] != 1) {
    throw const PasskeyImportException('it uses a newer Proton format than this app knows.');
  }
  final inner = _MessagePack.decode(_bytes(outer['c'])!) as Map;

  // Proton's own export to other apps leaves these out too.
  final counter = inner['cnt'];
  if (counter is int && counter > 0) throw PasskeyImportException.hasCounter;

  final key = inner['key'] as Map;
  final params = <int, Object?>{};
  for (final pair in key['par'] as List) {
    final label = (pair as List)[0] as Map;
    if (label['t'] == 'int') params[label['c'] as int] = (pair[1] as Map)['c'];
  }

  final rpId = _text(inner['rid']) ?? _text(passkey['rpId']);
  final credentialId = _bytes(inner['cid']) ?? _base64(passkey['credentialId']);
  if (rpId == null || credentialId == null || credentialId.isEmpty) {
    throw PasskeyImportException.damaged;
  }
  final userHandle = _bytes(inner['uhd']) ?? _base64(passkey['userHandle']) ?? _base64(passkey['userId']);
  final prf = _bytes(((inner['ext'] as Map?)?['hmac_secret'] as Map?)?['cred_with_uv']);

  return {
    kPasskeyUsernameKey: _text(passkey['userName']) ?? _text(inner['un']) ?? '',
    kPasskeyPrivateKeyKey: privateKeyPem(_pkcs8((key['kty'] as Map)['c'], params)),
    kPasskeyCredentialIdKey: base64UrlNoPadding(credentialId),
    kPasskeyUserHandleKey: userHandle == null ? '' : base64UrlNoPadding(userHandle),
    kPasskeyRelyingPartyKey: rpId,
    // Proton registers its passkeys as synced (backup eligible and backed up).
    kPasskeyFlagBeKey: '1',
    kPasskeyFlagBsKey: '1',
    if (prf != null && prf.isNotEmpty) kPasskeyPrfKey: base64UrlNoPadding(prf),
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
  return decodeAnyBase64(value);
}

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
  throw PasskeyImportException.unsupportedKey;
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

// ── Writing ─────────────────────────────────────────────────────────────────

/// Passkey [slot] of a login's [fields] as an entry of a Proton Pass login's
/// `content.passkeys`, or null if it isn't a P-256 key.
Map<String, Object?>? protonPasskey(
  Map<String, String> fields,
  int slot, {
  required int createdAt,
}) {
  String value(String key) => fields[passkeyFieldKey(key, slot)] ?? '';

  final rpId = value(kPasskeyRelyingPartyKey);
  final ({Uint8List d, Uint8List? x, Uint8List? y})? key;
  final Uint8List credentialId;
  final Uint8List userHandle;
  final Uint8List prf;
  try {
    key = p256KeyParts(
      decodeAnyBase64(value(kPasskeyPrivateKeyKey).replaceAll(_pemArmor, '')),
    );
    credentialId = decodeAnyBase64(value(kPasskeyCredentialIdKey));
    userHandle = decodeAnyBase64(value(kPasskeyUserHandleKey));
    prf = decodeAnyBase64(value(kPasskeyPrfKey));
  } on FormatException {
    return null;
  }
  if (key == null || rpId.isEmpty || credentialId.isEmpty) return null;
  final point = key.x != null && key.y != null
      ? (x: key.x!, y: key.y!)
      : _p256PublicPoint(key.d);
  if (point == null) return null;
  final username = value(kPasskeyUsernameKey);

  // Proton's ProtonPassKey, a COSE key with named fields, inside its versioned
  // wrapper. Byte strings are arrays of numbers, as its Rust writes them.
  Map<String, Object?> label(int c) => {'t': 'int', 'c': c};
  List<Object?> number(int name, int v) => [
        label(name),
        {
          't': 'int',
          'c': {'inner': <int>[v, ...List.filled(15, 0)]},
        },
      ];
  List<Object?> bytes(int name, Uint8List v) => [
        label(name),
        {'t': 'bytes', 'c': List<int>.of(v)},
      ];
  Map<String, Object?> assigned(String name) => {'t': 'assign', 'c': name};

  final inner = _msgpack({
    'key': {
      'kty': assigned('EC2'),
      'kid': const <int>[],
      'alg': assigned('ES256'),
      'kops': const <Object>[],
      'biv': const <int>[],
      'par': [
        number(-1, 1), // curve: P-256
        bytes(-2, point.x),
        bytes(-3, point.y),
        bytes(-4, key.d),
      ],
    },
    'cid': List<int>.of(credentialId),
    'rid': rpId,
    'uhd': userHandle.isEmpty ? null : List<int>.of(userHandle),
    'cnt': null,
    'ext': {
      'hmac_secret': prf.isEmpty
          ? null
          : {'cred_with_uv': List<int>.of(prf), 'cred_without_uv': null},
    },
    'udn': username.isEmpty ? null : username,
    'un': username.isEmpty ? null : username,
  });
  final content = _msgpack({'c': List<int>.of(inner), 'v': 1});

  return {
    'keyId': base64UrlNoPadding(credentialId),
    'content': base64Encode(content),
    'domain': rpId,
    'rpId': rpId,
    'rpName': rpId,
    'userName': username,
    'userDisplayName': username,
    'userId': base64Encode(userHandle),
    'createTime': createdAt,
    'note': '',
    'credentialId': base64Encode(credentialId),
    'userHandle': userHandle.isEmpty ? null : base64Encode(userHandle),
  };
}

final _pemArmor = RegExp(r'-----[A-Z ]+-----|\s');

// NIST P-256 (secp256r1 / prime256v1) domain parameters (FIPS 186-4).
final _p256P = BigInt.parse(
  'ffffffff00000001000000000000000000000000ffffffffffffffffffffffff',
  radix: 16,
);
final _p256N = BigInt.parse(
  'ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551',
  radix: 16,
);
final _p256Gx = BigInt.parse(
  '6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296',
  radix: 16,
);
final _p256Gy = BigInt.parse(
  '4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5',
  radix: 16,
);

/// Derives the affine public point Q = d * G for a P-256 private scalar [dBytes],
/// or null if the scalar is outside [1, n - 1]. Used when PKCS#8 omits the
/// optional publicKey field so exported Proton COSE keys still carry x and y.
({Uint8List x, Uint8List y})? _p256PublicPoint(Uint8List dBytes) {
  final d = dBytes.fold(BigInt.zero, (acc, b) => (acc << 8) | BigInt.from(b));
  if (d <= BigInt.zero || d >= _p256N) return null;

  BigInt mod(BigInt v) {
    final r = v % _p256P;
    return r.isNegative ? r + _p256P : r;
  }

  (BigInt, BigInt)? add((BigInt, BigInt)? p, (BigInt, BigInt)? q) {
    if (p == null) return q;
    if (q == null) return p;
    final (x1, y1) = p;
    final (x2, y2) = q;
    if (x1 == x2 && y1 != y2) return null;
    final num = x1 == x2
        ? mod(BigInt.from(3) * x1 * x1 - BigInt.from(3))
        : mod(y2 - y1);
    final den = x1 == x2 ? mod(BigInt.two * y1) : mod(x2 - x1);
    if (den == BigInt.zero) return null;
    final slope = mod(num * den.modInverse(_p256P));
    final x3 = mod(slope * slope - x1 - x2);
    final y3 = mod(slope * (x1 - x3) - y1);
    return (x3, y3);
  }

  (BigInt, BigInt)? result;
  (BigInt, BigInt)? addend = (_p256Gx, _p256Gy);
  var k = d;
  while (k > BigInt.zero) {
    if (k.isOdd) result = add(result, addend);
    addend = add(addend, addend);
    k >>= 1;
  }
  if (result == null) return null;

  Uint8List to32(BigInt value) {
    final out = Uint8List(32);
    var v = value;
    for (var i = 31; i >= 0; i--) {
      out[i] = (v & BigInt.from(0xff)).toInt();
      v >>= 8;
    }
    return out;
  }

  return (x: to32(result.$1), y: to32(result.$2));
}

/// MessagePack for the maps, lists, strings and unsigned numbers above.
Uint8List _msgpack(Object? value) {
  final out = BytesBuilder(copy: false);
  void big(int tag, int v, int width) {
    out.addByte(tag);
    for (var shift = (width - 1) * 8; shift >= 0; shift -= 8) {
      out.addByte((v >> shift) & 0xff);
    }
  }

  void write(Object? v) {
    switch (v) {
      case null:
        out.addByte(0xc0);
      case final int n when n >= -32 && n < 0:
        out.addByte(n & 0xff);
      case final int n when n < 0x80:
        out.addByte(n);
      case final int n when n <= 0xff:
        big(0xcc, n, 1);
      case final int n when n <= 0xffff:
        big(0xcd, n, 2);
      case final int n:
        big(0xce, n, 4);
      case final String s:
        final text = utf8.encode(s);
        if (text.length < 32) {
          out.addByte(0xa0 | text.length);
        } else if (text.length <= 0xff) {
          big(0xd9, text.length, 1);
        } else {
          big(0xda, text.length, 2);
        }
        out.add(text);
      case final List<Object?> list:
        list.length < 16 ? out.addByte(0x90 | list.length) : big(0xdc, list.length, 2);
        list.forEach(write);
      case final Map<String, Object?> map:
        map.length < 16 ? out.addByte(0x80 | map.length) : big(0xde, map.length, 2);
        map.forEach((key, item) {
          write(key);
          write(item);
        });
      default:
        throw ArgumentError.value(v, 'value', 'not writable as MessagePack');
    }
  }

  write(value);
  return out.takeBytes();
}
