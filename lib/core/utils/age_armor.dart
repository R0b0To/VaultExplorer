/// Reads the armored age block out of pasted, typed or scanned text.
library;

const String kAgeArmorBegin = '-----BEGIN AGE ENCRYPTED FILE-----';
const String kAgeArmorEnd = '-----END AGE ENCRYPTED FILE-----';

final RegExp _base64 = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');

/// The block inside [text] in the exact shape age accepts, or null when there is
/// no whole block in it.
///
/// Forgiving about what copying from paper, chat or email does to it: text
/// around the block, indentation, Windows line ends, lines broken in the wrong
/// places, and marker dashes turned into long dashes. None of that can change
/// what is decrypted, because age authenticates the content.
String? normalizeAgeArmor(String text) {
  final lines = text.split('\n');
  final begin = lines.indexWhere((l) => l.contains('BEGIN AGE ENCRYPTED FILE'));
  if (begin < 0) return null;
  final end = lines.indexWhere((l) => l.contains('END AGE ENCRYPTED FILE'), begin + 1);
  if (end < 0) return null;

  // Quoted mail puts "> " before every line; ">" is not a base64 letter.
  final body = lines.sublist(begin + 1, end).join().replaceAll(RegExp(r'[\s>]'), '');
  if (!_base64.hasMatch(body)) return null;

  final out = StringBuffer('$kAgeArmorBegin\n');
  for (var i = 0; i < body.length; i += 64) {
    out.writeln(body.substring(i, i + 64 < body.length ? i + 64 : body.length));
  }
  out.writeln(kAgeArmorEnd);
  return out.toString();
}
