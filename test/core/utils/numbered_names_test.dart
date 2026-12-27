import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/numbered_names.dart';

void main() {
  List<String> first(String name, [String appended = '']) =>
      numberedNames(name, appended: appended).take(3).toList();

  test('numbers go before the last extension', () {
    expect(first('backup.kdbx'), ['backup.kdbx', 'backup (1).kdbx', 'backup (2).kdbx']);
    expect(first('backup'), ['backup', 'backup (1)', 'backup (2)']);
    expect(first('.profile'), ['.profile', '.profile (1)', '.profile (2)']);
  });

  test('the extension added by encrypting stays last', () {
    expect(first('a.txt.age', '.age')[1], 'a (1).txt.age');
    expect(first('backup.vxenc', '.vxenc')[1], 'backup (1).vxenc');
  });
}
