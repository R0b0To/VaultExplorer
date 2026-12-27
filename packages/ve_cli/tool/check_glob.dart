/// Known-answer checks for lib/src/glob.dart, mirroring GlobMatcherTest.kt so that the Android automation and
/// the command-line tool keep selecting the same files. `dart run tool/check_glob.dart`; exit 1 on a mismatch.
library;

import 'dart:io';

import 'package:ve_cli/src/glob.dart';

void main() {
  var checks = 0;
  var failures = 0;
  void expect(String? pattern, String path, bool wanted, {bool caseSensitive = false, bool ancestor = false}) {
    checks++;
    final glob = GlobPattern.compile(pattern, caseSensitive: caseSensitive);
    final got = ancestor ? glob.matchesPathOrAncestor(path) : glob.matches(path);
    if (got != wanted) {
      failures++;
      stderr.writeln('FAIL "$pattern" ${ancestor ? 'excludes' : 'matches'} "$path": got $got');
    }
  }

  void all(String? pattern, List<String> yes, List<String> no) {
    for (final path in yes) {
      expect(pattern, path, true);
    }
    for (final path in no) {
      expect(pattern, path, false);
    }
  }

  all('document.pdf', ['document.pdf'], ['other.pdf', 'document.pdf.bak']);
  all('*.PDF', ['document.pdf', 'REPORT.PDF', 'doc.Pdf'], []);
  expect('*.PDF', 'REPORT.PDF', true, caseSensitive: true);
  expect('*.PDF', 'document.pdf', false, caseSensitive: true);
  all('*.txt', ['notes.txt', 'a.txt'], ['dir/notes.txt', 'a/b/c.txt']);
  all('**/*.pdf', ['report.pdf', 'docs/report.pdf', 'a/b/c/report.pdf'], ['a/b/c/report.docx']);
  all('image_???.jpg', ['image_001.jpg', 'image_abc.jpg'], ['image_01.jpg', 'image_0001.jpg', 'image_a/b.jpg']);
  all('file_[0-9].dat', ['file_1.dat', 'file_9.dat'], ['file_a.dat']);
  all('file_[!0-9].dat', ['file_a.dat'], ['file_1.dat']);
  all('file_[^0-9].dat', ['file_a.dat'], ['file_1.dat']);
  all('*.{jpg,jpeg,png,webp}', ['photo.jpg', 'photo.jpeg', 'photo.png', 'photo.webp'], ['photo.gif', 'photo.txt']);
  all(r'data (copy)+$1.txt', [r'data (copy)+$1.txt'], ['data copy1.txt']);
  all('/photos/*.jpg', ['/photos/sunset.jpg', 'photos/sunset.jpg', 'photos/sunset.jpg/'], []);
  all(null, ['any/path/file.txt'], []);
  all('  ', ['any/path/file.txt'], []);
  all('receipts/**/2026_*.{pdf,csv}', ['receipts/jan/2026_01.pdf', 'receipts/q1/tax/2026_expenses.csv'],
      ['receipts/jan/2025_01.pdf', 'invoices/jan/2026_01.pdf']);

  // Comma-separated patterns and exclusion by ancestor (the documented exclude_pattern behaviour).
  all('Android,Download', ['Android', 'download'], ['Android2', 'x/Android']);
  expect('Android,Download', 'x/Android/data/a.bin', true, ancestor: true);
  expect('Android,Download', 'x/Downloads/a.bin', false, ancestor: true);
  expect('Trips/Private', 'Trips/Private/1.jpg', true, ancestor: true);
  expect('Trips/Private', 'Old/Trips/Private/1.jpg', false, ancestor: true);
  expect('*.tmp', 'a/b/c.tmp', true, ancestor: true);

  stdout.writeln('$checks glob checks, $failures failed');
  exit(failures == 0 ? 0 : 1);
}
