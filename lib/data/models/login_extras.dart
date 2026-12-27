/// What a login holds beyond the single-value fields of its template: extra
/// websites, several passkeys and attached files.
///
/// Websites and passkeys are ordinary entries of `VaultItem.fields`, so they
/// travel wherever fields already do. Kept free of Flutter imports.
library;

import 'dart:convert';
import 'dart:typed_data';

// ── Websites ────────────────────────────────────────────────────────────────

const String kUrlFieldKey = 'url';

/// Further websites use the attribute names KeePassXC reads.
final RegExp _additionalUrlKey = RegExp(r'^KP2A_URL(?:_(\d+))?$');

/// "URL 2", "URL 3"…, which earlier imports stored as custom fields.
final RegExp _legacyUrlKey = RegExp(r'^URL (\d+)(?: \(\d+\))?$');

bool isAdditionalWebsiteKey(String key) => _additionalUrlKey.hasMatch(key);

int _additionalUrlOrder(String key) =>
    int.tryParse(_additionalUrlKey.firstMatch(key)?.group(1) ?? '') ?? 0;

List<String> _distinct(Iterable<String> urls) {
  final out = <String>[];
  for (final value in urls) {
    final url = value.trim();
    if (url.isNotEmpty && !out.contains(url)) out.add(url);
  }
  return out;
}

/// Every website of a login, the main one first.
List<String> websitesOf(Map<String, String> fields) {
  final extra = fields.keys.where(isAdditionalWebsiteKey).toList()
    ..sort((a, b) => _additionalUrlOrder(a).compareTo(_additionalUrlOrder(b)));
  return _distinct([fields[kUrlFieldKey] ?? '', for (final k in extra) fields[k]!]);
}

/// Replaces all websites: the first becomes `url`, the rest `KP2A_URL*`.
void setWebsites(Map<String, String> fields, Iterable<String> websites) {
  final list = _distinct(websites);
  fields.removeWhere((key, _) => isAdditionalWebsiteKey(key));
  if (list.isEmpty) {
    if (fields.containsKey(kUrlFieldKey)) fields[kUrlFieldKey] = '';
    return;
  }
  fields[kUrlFieldKey] = list.first;
  for (var i = 1; i < list.length; i++) {
    fields[i == 1 ? 'KP2A_URL' : 'KP2A_URL_${i - 1}'] = list[i];
  }
}

bool _looksLikeWebsite(String value) {
  final v = value.trim();
  if (v.isEmpty || v.contains(RegExp(r'\s'))) return false;
  return v.contains('://') ||
      RegExp(r'^[^/@:]+\.[A-Za-z]{2,}(?::\d+)?(?:/.*)?$').hasMatch(v);
}

/// Turns the "URL 2", "URL 3"… custom fields of older imports into websites.
/// Hidden fields and values that aren't addresses are left alone.
void migrateLegacyWebsiteFields(Map<String, String> fields, Set<String> hidden) {
  int number(String key) =>
      int.tryParse(_legacyUrlKey.firstMatch(key)?.group(1) ?? '') ?? 0;
  final legacy = [
    for (final e in fields.entries)
      if (number(e.key) >= 2 && !hidden.contains(e.key) && _looksLikeWebsite(e.value)) e.key,
  ]..sort((a, b) => number(a).compareTo(number(b)));
  if (legacy.isEmpty) return;
  final all = [...websitesOf(fields), for (final k in legacy) fields[k]!];
  legacy.forEach(fields.remove);
  setWebsites(fields, all);
}

// ── Passkeys ────────────────────────────────────────────────────────────────
//
// KeePassXC and KeePassDX name one passkey per entry. The first one here uses
// exactly those names, so both apps keep working with it; the others add "_2",
// "_3"… to the same names.

const String kPasskeyUsernameKey = 'KPEX_PASSKEY_USERNAME';
const String kPasskeyPrivateKeyKey = 'KPEX_PASSKEY_PRIVATE_KEY_PEM';
const String kPasskeyCredentialIdKey = 'KPEX_PASSKEY_CREDENTIAL_ID';
const String kPasskeyUserHandleKey = 'KPEX_PASSKEY_USER_HANDLE';
const String kPasskeyRelyingPartyKey = 'KPEX_PASSKEY_RELYING_PARTY';
const String kPasskeyFlagBeKey = 'KPEX_PASSKEY_FLAG_BE';
const String kPasskeyFlagBsKey = 'KPEX_PASSKEY_FLAG_BS';
const String kPasskeyPrfKey = 'KPEX_PASSKEY_PRF';

final RegExp _passkeyKey = RegExp(r'^(KPEX_PASSKEY_.*?)(?:_([2-9]|[1-9]\d{1,3}))?$');

/// [key] without its passkey number; any other key is returned unchanged.
String passkeyBaseKey(String key) => _passkeyKey.firstMatch(key)?.group(1) ?? key;

int? _slotOf(String key) {
  final match = _passkeyKey.firstMatch(key);
  return match == null ? null : int.parse(match.group(2) ?? '1');
}

/// The field name of [baseKey] for passkey number [slot] (from 1).
String passkeyFieldKey(String baseKey, int slot) => slot == 1 ? baseKey : '${baseKey}_$slot';

/// Whether the value under [key] is passkey secret material.
bool isSecretPasskeyKey(String key) => const {
      kPasskeyPrivateKeyKey,
      kPasskeyCredentialIdKey,
      kPasskeyUserHandleKey,
      kPasskeyPrfKey,
    }.contains(passkeyBaseKey(key));

class LoginPasskey {
  final int slot;
  final String relyingParty;
  final String username;

  const LoginPasskey({required this.slot, required this.relyingParty, required this.username});
}

/// The passkeys stored in [fields], in order.
List<LoginPasskey> passkeysOf(Map<String, String> fields) {
  const identifying = {kPasskeyPrivateKeyKey, kPasskeyRelyingPartyKey, kPasskeyCredentialIdKey};
  final slots = <int>{
    for (final e in fields.entries)
      if (e.value.isNotEmpty && identifying.contains(passkeyBaseKey(e.key))) _slotOf(e.key)!,
  }.toList()
    ..sort();
  return [
    for (final slot in slots)
      LoginPasskey(
        slot: slot,
        relyingParty: fields[passkeyFieldKey(kPasskeyRelyingPartyKey, slot)] ?? '',
        username: fields[passkeyFieldKey(kPasskeyUsernameKey, slot)] ?? '',
      ),
  ];
}

/// Adds a passkey given under the unnumbered names, in the first free place.
void addPasskey(Map<String, String> fields, Map<String, String> passkey) {
  final used = {for (final p in passkeysOf(fields)) p.slot};
  var slot = 1;
  while (used.contains(slot)) {
    slot++;
  }
  // Leftovers of an incomplete passkey must not mix with the new one.
  fields.removeWhere((key, _) => _slotOf(key) == slot);
  for (final e in passkey.entries) {
    if (e.value.isNotEmpty) fields[passkeyFieldKey(e.key, slot)] = e.value;
  }
}

/// Deletes the passkeys numbered [slots] and renumbers the rest from 1, so
/// that the first one stays where other apps look for it.
void removePasskeys(Map<String, String> fields, Set<int> slots) {
  if (slots.isEmpty) return;
  final keys = fields.keys.where((k) => _slotOf(k) != null).toList();
  final kept = <int>{for (final k in keys) _slotOf(k)!}.difference(slots).toList()..sort();
  final moved = <String, String>{};
  for (final key in keys) {
    final slot = _slotOf(key)!;
    final value = fields.remove(key)!;
    if (!slots.contains(slot)) {
      moved[passkeyFieldKey(passkeyBaseKey(key), kept.indexOf(slot) + 1)] = value;
    }
  }
  fields.addAll(moved);
}

// ── Attachments ─────────────────────────────────────────────────────────────

/// All of one item's attachments together. Android reads an item whole, and its
/// limit (`MAX_ITEM_BYTES` in the Kotlin code) leaves room for this.
const int kMaxAttachmentBytes = 10 * 1024 * 1024;

/// A file kept inside the item itself, so it is copied, moved, synced and
/// deleted with it.
class ItemAttachment {
  final String name;

  /// Base64. Decoded only when the file is actually wanted.
  final String data;
  final int size;

  const ItemAttachment._(this.name, this.data, this.size);

  factory ItemAttachment.fromBytes(String name, List<int> bytes) =>
      ItemAttachment._(name, base64Encode(bytes), bytes.length);

  /// Throws [FormatException] when the stored data is damaged.
  Uint8List get bytes => base64Decode(data);

  Map<String, Object> toJson() => {'name': name, 'size': size, 'data': data};

  static ItemAttachment? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    final data = json['data'];
    if (name is! String || data is! String) return null;
    var padding = 0;
    while (padding < data.length && data[data.length - 1 - padding] == '=') {
      padding++;
    }
    return ItemAttachment._(name, data, (data.length - padding) * 3 ~/ 4);
  }
}

int attachmentsSize(Iterable<ItemAttachment> attachments) =>
    attachments.fold(0, (sum, a) => sum + a.size);

/// [name] as a plain file name: names can come from another app's file.
String safeFileName(String name) {
  var out = name
      .replaceAll(RegExp(r'[\x00-\x1f\x7f/\\:*?"<>|]'), '_')
      .replaceAll(RegExp(r'^[\s.]+|[\s.]+$'), '');
  if (out.length > 120) {
    final dot = out.lastIndexOf('.');
    final ext = dot > 0 && out.length - dot <= 16 ? out.substring(dot) : '';
    out = out.substring(0, 120 - ext.length) + ext;
  }
  return out.isEmpty ? 'attachment' : out;
}

/// [name], or "name (2).ext" and so on when it is already taken.
String uniqueAttachmentName(Iterable<String> taken, String name) {
  final used = {for (final n in taken) n.toLowerCase()};
  if (!used.contains(name.toLowerCase())) return name;
  final dot = name.lastIndexOf('.');
  final stem = dot > 0 ? name.substring(0, dot) : name;
  final ext = dot > 0 ? name.substring(dot) : '';
  var n = 2;
  while (used.contains('$stem ($n)$ext'.toLowerCase())) {
    n++;
  }
  return '$stem ($n)$ext';
}
