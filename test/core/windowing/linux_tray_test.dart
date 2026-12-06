import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/windowing/tray/linux_tray.dart';

void main() {
  group('argbFromRgba', () {
    test('puts alpha first, as a StatusNotifierItem pixmap wants', () {
      final rgba = Uint8List.fromList(<int>[1, 2, 3, 4, 255, 0, 0, 128]);

      expect(
        argbFromRgba(rgba),
        equals(Uint8List.fromList(<int>[4, 1, 2, 3, 128, 255, 0, 0])),
      );
    });

    test('keeps the length and leaves the input alone', () {
      final rgba = Uint8List.fromList(<int>[9, 8, 7, 6]);

      final argb = argbFromRgba(rgba);

      expect(argb, hasLength(4));
      expect(rgba, equals(Uint8List.fromList(<int>[9, 8, 7, 6])));
    });

    test('an empty image stays empty', () {
      expect(argbFromRgba(Uint8List(0)), isEmpty);
    });
  });
}
