import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/services/vault_item_file_name.dart';

void main() {
  test('ordinary titles are kept as they are', () {
    expect(vaultItemFileStem('access.login.nhs.uk'), 'access.login.nhs.uk');
    expect(vaultItemFileStem('My Bank (joint) & savings'), 'My Bank (joint) & savings');
    expect(vaultItemFileStem('Café – España 日本'), 'Café – España 日本');
  });

  test('characters FAT, exFAT and NTFS refuse are replaced', () {
    expect(vaultItemFileStem('elgatito:8080'), 'elgatito_8080');
    expect(vaultItemFileStem(r'a\b/c:d*e?f"g<h>i|j'), 'a_b_c_d_e_f_g_h_i_j');
    expect(vaultItemFileStem('tab\there\nline'), 'tab_here_line');
  });

  test('a slash never survives, so a title cannot name a folder', () {
    expect(vaultItemFileStem('https://example.com/login'), isNot(contains('/')));
  });

  test('trailing dots and spaces are dropped, leading spaces too', () {
    expect(vaultItemFileStem('  Router admin. . '), 'Router admin');
    expect(vaultItemFileStem('v1.2.'), 'v1.2');
  });

  test('a title with nothing usable falls back to (untitled)', () {
    expect(vaultItemFileStem(''), '(untitled)');
    expect(vaultItemFileStem(' . '), '(untitled)');
    expect(vaultItemFileStem('???'), '___');
  });
}
