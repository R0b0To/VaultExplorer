import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/mask_reveal_window.dart';

void main() {
  final left = DateTime(2026, 1, 1, 12);
  DateTime after(Duration away) => left.add(away);

  group('MaskRevealWindow', () {
    test('stays until the time is up, counted from leaving', () {
      final window = MaskRevealWindow()..leave(left);

      expect(
        window.allowsStay(
          after(const Duration(minutes: 4, seconds: 59)),
          hideAfterMins: 5,
        ),
        isTrue,
      );
      expect(
        window.allowsStay(after(const Duration(minutes: 5)), hideAfterMins: 5),
        isFalse,
      );
    });

    test('"Immediately" never stays', () {
      final window = MaskRevealWindow()..leave(left);

      expect(window.allowsStay(left, hideAfterMins: 0), isFalse);
    });

    test('only the first departure of an absence counts', () {
      // `hidden` and `paused` both report one departure.
      final window = MaskRevealWindow()
        ..leave(left)
        ..leave(after(const Duration(minutes: 4)));

      expect(
        window.allowsStay(after(const Duration(minutes: 6)), hideAfterMins: 5),
        isFalse,
      );
    });

    test('every return starts a new count', () {
      final window = MaskRevealWindow()..leave(left);
      expect(
        window.returnAt(after(const Duration(minutes: 4)), hideAfterMins: 5),
        isTrue,
      );
      expect(window.isAway, isFalse);

      window.leave(after(const Duration(minutes: 4)));
      expect(
        window.allowsStay(after(const Duration(minutes: 8)), hideAfterMins: 5),
        isTrue,
      );
    });

    test('ending it means the next return does not stay', () {
      final window = MaskRevealWindow()
        ..leave(left)
        ..end();

      expect(window.isAway, isFalse);
      expect(
        window.returnAt(after(const Duration(seconds: 1)), hideAfterMins: 5),
        isFalse,
      );
    });

    test('nobody away is not a reason to stay', () {
      expect(MaskRevealWindow().allowsStay(left, hideAfterMins: 60), isFalse);
    });

    test('a clock set back does not stretch the time', () {
      final window = MaskRevealWindow()..leave(left);

      expect(
        window.allowsStay(
          left.subtract(const Duration(hours: 1)),
          hideAfterMins: 5,
        ),
        isFalse,
      );
    });
  });

  group('normalizeMaskHideAfterMins', () {
    test('keeps the picker choices', () {
      for (final mins in kMaskHideAfterOptionsMins) {
        expect(normalizeMaskHideAfterMins(mins), mins);
      }
    });

    test('anything else is "Immediately"', () {
      for (final raw in <Object?>[null, -5, 7, 100000, '5', 5.0]) {
        expect(normalizeMaskHideAfterMins(raw), 0, reason: '$raw');
      }
    });
  });
}
