import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';

void main() {
  test('picks the smallest version, with the most correction that fits it', () {
    expect(QrCode.encode([65])!.version, 1);
    expect(QrCode.encode([65])!.level, QrLevel.high);
    expect(QrCode.encode(List.filled(2953, 65))!.version, 40);
    expect(QrCode.encode(List.filled(2953, 65))!.level, QrLevel.low);
    expect(QrCode.encode(List.filled(2954, 65)), isNull);
  });

  test('draws the three finder patterns', () {
    final code = QrCode.encode('age'.codeUnits)!;
    for (final (x, y) in [(0, 0), (code.size - 7, 0), (0, code.size - 7)]) {
      expect(code.isDark(x, y), isTrue);
      expect(code.isDark(x + 1, y + 1), isFalse);
      expect(code.isDark(x + 3, y + 3), isTrue);
    }
  });
}
