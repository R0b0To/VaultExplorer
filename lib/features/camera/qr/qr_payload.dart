/// What a scanned QR code holds, worked out from its text alone.
///
/// Pure Dart (no Flutter), and nothing here is ever logged: a code can carry an
/// OTP secret or a Wi-Fi password.
library;

enum QrKind { otp, otpExport, ageFile, link, email, phone, sms, location, wifi, contact, text }

class QrPayload {
  const QrPayload({
    required this.kind,
    required this.raw,
    this.preview = '',
    this.uri,
    this.password,
  });

  final QrKind kind;

  /// The decoded text, untouched.
  final String raw;

  /// One line that is safe to show over the viewfinder: never a secret.
  final String preview;

  /// What "Open" launches. Only set for schemes on the allow list.
  final Uri? uri;

  /// Wi-Fi password, when the code carries one.
  final String? password;

  /// Whether [raw] may be shown and copied as it is.
  bool get isSecret =>
      kind == QrKind.otp || kind == QrKind.otpExport || kind == QrKind.ageFile || kind == QrKind.wifi;
}

/// Control characters and the invisible / text-direction characters that can
/// make one address read like another.
final _unsafeChars = RegExp(
  '[\\x00-\\x1F\\x7F\\u061C\\u200B-\\u200F\\u2028-\\u202E\\u2060-\\u2069\\uFEFF]',
);

final _whitespace = RegExp(r'\s');

const _maxPreview = 120;

String _oneLine(String text) {
  final clean = text.replaceAll(_unsafeChars, ' ').replaceAll(RegExp(' +'), ' ').trim();
  return clean.length <= _maxPreview ? clean : '${clean.substring(0, _maxPreview)}…';
}

String _decode(String text) {
  try {
    return Uri.decodeComponent(text);
  } catch (_) {
    // A stray "%" in a code: show it as written. Not logged, codes hold secrets.
    return text;
  }
}

/// The text of [raw] with the characters that could disguise it replaced, for
/// showing in full. Line breaks and tabs stay.
String displayableQrText(String raw) => raw.replaceAllMapped(
  _unsafeChars,
  (m) => const ['\n', '\r', '\t'].contains(m[0]) ? m[0]! : '\uFFFD',
);

QrPayload parseQrPayload(String raw) {
  final text = raw.trim();
  final lower = text.toLowerCase();

  if (lower.startsWith('otpauth-migration://')) {
    return QrPayload(kind: QrKind.otpExport, raw: text);
  }
  if (lower.startsWith('otpauth://')) {
    final uri = Uri.tryParse(text);
    var label = '';
    if (uri != null) {
      label = _decode(uri.path.replaceFirst(RegExp('^/'), ''));
      if (label.isEmpty) label = uri.queryParameters['issuer'] ?? '';
    }
    return QrPayload(kind: QrKind.otp, raw: text, preview: _oneLine(label));
  }
  if (text.startsWith('-----BEGIN AGE ENCRYPTED FILE-----')) {
    return QrPayload(kind: QrKind.ageFile, raw: text);
  }
  if (lower.startsWith('wifi:')) return _parseWifi(text);
  if (lower.startsWith('begin:vcard')) {
    final name = RegExp(r'^FN[^:\r\n]*:(.*)$', multiLine: true, caseSensitive: false).firstMatch(text)?.group(1);
    return QrPayload(kind: QrKind.contact, raw: text, preview: _oneLine(name ?? ''));
  }

  final link = _parseUri(text, lower);
  if (link != null) return link;

  return QrPayload(kind: QrKind.text, raw: raw, preview: _oneLine(text));
}

/// Links and the few other schemes worth opening. Anything else (javascript:,
/// file:, content:, intent:, app schemes) stays plain text.
QrPayload? _parseUri(String text, String lower) {
  // SMSTO:number:message is what most generators write.
  if (lower.startsWith('smsto:') || lower.startsWith('sms:')) {
    final rest = text.substring(text.indexOf(':') + 1);
    final split = rest.indexOf(RegExp('[:?]'));
    final number = (split < 0 ? rest : rest.substring(0, split)).trim();
    if (number.isEmpty || number.contains(_unsafeChars)) return null;
    var body = split < 0 ? '' : rest.substring(split + 1);
    if (split >= 0 && rest[split] == '?') {
      body = body.startsWith('body=') ? _decode(body.substring(5)) : '';
    }
    final query = body.isEmpty ? '' : '?body=${Uri.encodeComponent(body)}';
    final uri = Uri.tryParse('sms:${Uri.encodeComponent(number).replaceAll('%2B', '+')}$query');
    if (uri == null) return null;
    return QrPayload(kind: QrKind.sms, raw: text, preview: _oneLine(number), uri: uri);
  }

  if (text.contains(_whitespace) || text.contains(_unsafeChars)) return null;

  final candidate = lower.startsWith('www.') ? 'https://$text' : text;
  final uri = Uri.tryParse(candidate);
  if (uri == null) return null;

  switch (uri.scheme) {
    case 'http':
    case 'https':
      if (uri.host.isEmpty) return null;
      // Built from the parsed host, so "https://bank.com@evil.example" shows
      // where it really goes.
      final port = uri.hasPort ? ':${uri.port}' : '';
      final path = uri.path == '/' ? '' : uri.path;
      return QrPayload(kind: QrKind.link, raw: text, preview: _oneLine('${uri.host}$port$path'), uri: uri);
    case 'mailto':
      return QrPayload(kind: QrKind.email, raw: text, preview: _oneLine(_decode(uri.path)), uri: uri);
    case 'tel':
      return QrPayload(kind: QrKind.phone, raw: text, preview: _oneLine(_decode(uri.path)), uri: uri);
    case 'geo':
      return QrPayload(kind: QrKind.location, raw: text, preview: _oneLine(uri.path), uri: uri);
    default:
      return null;
  }
}

/// `WIFI:T:WPA;S:name;P:password;;`, where `\` escapes `; , : "` and itself.
QrPayload _parseWifi(String text) {
  final fields = <String, String>{};
  final part = StringBuffer();
  String? key;
  for (var i = 5; i < text.length; i++) {
    final c = text[i];
    if (c == r'\' && i + 1 < text.length) {
      part.write(text[++i]);
    } else if (c == ':' && key == null) {
      key = part.toString().toUpperCase();
      part.clear();
    } else if (c == ';') {
      if (key != null) fields[key] = part.toString();
      key = null;
      part.clear();
    } else {
      part.write(c);
    }
  }
  if (key != null) fields[key] = part.toString();

  final ssid = fields['S'] ?? '';
  if (ssid.isEmpty) return QrPayload(kind: QrKind.text, raw: text, preview: _oneLine(text));
  final password = fields['P'] ?? '';
  return QrPayload(
    kind: QrKind.wifi,
    raw: text,
    preview: _oneLine(ssid),
    password: password.isEmpty ? null : password,
  );
}
