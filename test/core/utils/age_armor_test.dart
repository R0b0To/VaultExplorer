import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/age_armor.dart';
import 'package:vaultexplorer/core/utils/crypto_text_name.dart';

void main() {
  final body = 'QUJD' * 40; // 160 base64 letters: two full lines and a part
  final clean = [
    kAgeArmorBegin,
    body.substring(0, 64),
    body.substring(64, 128),
    body.substring(128),
    kAgeArmorEnd,
    '',
  ].join('\n');

  group('normalizeAgeArmor', () {
    test('leaves a clean block alone', () {
      expect(normalizeAgeArmor(clean), clean);
    });

    test('undoes what paper, mail and chat do to a block', () {
      expect(normalizeAgeArmor(clean.replaceAll('\n', '\r\n')), clean);
      expect(normalizeAgeArmor('Here:\n> ${clean.replaceAll('\n', '\n> ')}\nbye'), clean);
      expect(normalizeAgeArmor('  ${clean.replaceAll('\n', '\n  ')}'), clean);
      expect(normalizeAgeArmor(clean.replaceAll('-----', '—–—')), clean);
      expect(normalizeAgeArmor('$kAgeArmorBegin\n$body\n$kAgeArmorEnd'), clean);
    });

    test('rejects what holds no whole block', () {
      for (final text in [
        '',
        'just a secret',
        '$kAgeArmorBegin\nQUJD',
        '$kAgeArmorBegin\n\n$kAgeArmorEnd',
        '$kAgeArmorBegin\nnot base64!\n$kAgeArmorEnd',
      ]) {
        expect(normalizeAgeArmor(text), isNull);
      }
    });
  });

  group('textFileName', () {
    test('always ends in .txt, once', () {
      expect(textFileName('note'), 'note.txt');
      expect(textFileName('note.TXT'), 'note.txt');
      expect(textFileName('  '), 'note.txt');
    });

    test('cannot leave the destination folder or make a hidden file', () {
      expect(textFileName('../../etc/passwd'), '_.._etc_passwd.txt');
      expect(textFileName('...'), 'note.txt');
      expect(textFileName(r'a\b:c*d?'), 'a_b_c_d_.txt');
    });

    test('keeps other scripts and limits the length by whole characters', () {
      expect(textFileName('Коды'), 'Коды.txt');
      expect(textFileName('😀' * 100).runes.length, 84);
    });
  });
}
