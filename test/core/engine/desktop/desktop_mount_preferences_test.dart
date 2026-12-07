import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';

void main() {
  tearDown(() => DesktopMountPreferences.apply());

  group('normalizeDriveLetter', () {
    test('accepts a letter in any of the usual spellings', () {
      for (final input in ['M', 'm', ' m ', 'M:', 'm:', r'M:\', 'M:/']) {
        expect(DesktopMountPreferences.normalizeDriveLetter(input), 'M', reason: input);
      }
    });

    test('keeps the ends of the range', () {
      expect(DesktopMountPreferences.normalizeDriveLetter('D'), 'D');
      expect(DesktopMountPreferences.normalizeDriveLetter('Z'), 'Z');
    });

    test('A, B and C are never offered: floppy drives and the system drive', () {
      for (final input in ['A', 'B', 'C', 'c:']) {
        expect(DesktopMountPreferences.normalizeDriveLetter(input), isNull, reason: input);
      }
    });

    test('anything else means automatic', () {
      for (final input in [null, '', ' ', '1', '#', 'MM', 'M:x', r'M:\folder', '/mnt/x', 'é']) {
        expect(DesktopMountPreferences.normalizeDriveLetter(input), isNull, reason: '$input');
      }
    });
  });

  group('normalizeFolder', () {
    test('trims, and treats blank as none', () {
      expect(DesktopMountPreferences.normalizeFolder('  /mnt/vaults  '), '/mnt/vaults');
      expect(DesktopMountPreferences.normalizeFolder(''), isNull);
      expect(DesktopMountPreferences.normalizeFolder('   '), isNull);
      expect(DesktopMountPreferences.normalizeFolder(null), isNull);
    });
  });

  group('driveLetterOrder', () {
    test('with no choice it is Z: downwards, as before', () {
      final order = DesktopMountPreferences.driveLetterOrder(null);
      expect(order.first, 'Z');
      expect(order.last, 'D');
      expect(order.length, 23);
    });

    test('with a choice it starts there, runs up to Z, then wraps to D', () {
      final order = DesktopMountPreferences.driveLetterOrder('M');
      expect(order.take(4).toList(), ['M', 'N', 'O', 'P']);
      expect(order.contains('Z'), isTrue);
      expect(order.sublist(order.indexOf('Z') + 1).first, 'D');
      expect(order.last, 'L');
    });

    test('every selectable letter appears exactly once, whatever the start', () {
      for (final start in DesktopMountPreferences.selectableLetters) {
        final order = DesktopMountPreferences.driveLetterOrder(start);
        expect(order.first, start);
        expect(order.toSet().length, 23, reason: start);
        expect(order.length, 23, reason: start);
      }
    });

    test('choosing D or Z needs no wrap', () {
      expect(DesktopMountPreferences.driveLetterOrder('D').first, 'D');
      expect(DesktopMountPreferences.driveLetterOrder('D').last, 'Z');
      expect(DesktopMountPreferences.driveLetterOrder('Z').first, 'Z');
      expect(DesktopMountPreferences.driveLetterOrder('Z').last, 'Y');
    });

    test('an unusable choice is the same as none', () {
      expect(DesktopMountPreferences.driveLetterOrder('C'), DesktopMountPreferences.driveLetterOrder(null));
      expect(DesktopMountPreferences.driveLetterOrder('nonsense'), DesktopMountPreferences.driveLetterOrder(null));
    });
  });

  test('apply replaces both values and drops what is not usable', () {
    DesktopMountPreferences.apply(driveLetter: 'x:', folder: ' /srv/mnt ');
    expect(DesktopMountPreferences.driveLetter, 'X');
    expect(DesktopMountPreferences.folder, '/srv/mnt');

    DesktopMountPreferences.apply(driveLetter: 'C', folder: '');
    expect(DesktopMountPreferences.driveLetter, isNull);
    expect(DesktopMountPreferences.folder, isNull);

    DesktopMountPreferences.apply();
    expect(DesktopMountPreferences.driveLetter, isNull);
    expect(DesktopMountPreferences.folder, isNull);
  });
}
