import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/keyboard_shortcuts.dart';

void main() {
  group('tabNumberOfKey', () {
    test('maps the digit keys 1 to 9 to their number', () {
      expect(tabNumberOfKey(LogicalKeyboardKey.digit1), 1);
      expect(tabNumberOfKey(LogicalKeyboardKey.digit5), 5);
      expect(tabNumberOfKey(LogicalKeyboardKey.digit9), 9);
    });

    test('ignores 0 and every other key', () {
      expect(tabNumberOfKey(LogicalKeyboardKey.digit0), isNull);
      expect(tabNumberOfKey(LogicalKeyboardKey.keyN), isNull);
      expect(tabNumberOfKey(LogicalKeyboardKey.tab), isNull);
    });
  });

  group('tabIndexForNumber', () {
    test('picks the tab at that position', () {
      expect(tabIndexForNumber(1, 4), 0);
      expect(tabIndexForNumber(3, 4), 2);
      expect(tabIndexForNumber(4, 4), 3);
    });

    test('has no tab for a number past the last one', () {
      expect(tabIndexForNumber(5, 4), isNull);
      expect(tabIndexForNumber(2, 1), isNull);
    });

    test('9 is the last tab, however many there are', () {
      expect(tabIndexForNumber(9, 3), 2);
      expect(tabIndexForNumber(9, 12), 11);
      expect(tabIndexForNumber(9, 1), 0);
    });

    test('has nothing to pick without tabs or for a number out of range', () {
      expect(tabIndexForNumber(1, 0), isNull);
      expect(tabIndexForNumber(9, 0), isNull);
      expect(tabIndexForNumber(0, 3), isNull);
      expect(tabIndexForNumber(10, 3), isNull);
    });
  });

  group('withShortcut', () {
    test('keeps the label in front whatever the platform', () {
      expect(withShortcut('Copy', 'Ctrl+C'), startsWith('Copy'));
    });
  });
}
