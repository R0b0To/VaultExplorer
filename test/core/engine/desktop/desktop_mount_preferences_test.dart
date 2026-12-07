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

  group('DesktopMountMode & DesktopMountTarget', () {
    test('fromStorageName parses known names and falls back to inherit', () {
      expect(DesktopMountMode.fromStorageName('inherit'), DesktopMountMode.inherit);
      expect(DesktopMountMode.fromStorageName('automatic'), DesktopMountMode.automatic);
      expect(DesktopMountMode.fromStorageName('drive_letter'), DesktopMountMode.driveLetter);
      expect(DesktopMountMode.fromStorageName('folder'), DesktopMountMode.folder);
      expect(DesktopMountMode.fromStorageName('unknown'), DesktopMountMode.inherit);
      expect(DesktopMountMode.fromStorageName(null), DesktopMountMode.inherit);
    });

    test('toMap / fromMap round-trip normalizes drive letters and folders', () {
      const target = DesktopMountTarget(
        mode: DesktopMountMode.driveLetter,
        driveLetter: ' m: ',
        folder: '  /mnt/vaults  ',
      );
      final normalized = target.normalized();
      expect(normalized.driveLetter, 'M');
      expect(normalized.folder, '/mnt/vaults');

      final restored = DesktopMountTarget.fromMap(normalized.toMap());
      expect(restored, normalized);
      expect(DesktopMountTarget.fromMap(null), isNull);
    });
  });

  group('resolveGlobal & resolve', () {
    test('inherit delegates to global settings per platform', () {
      DesktopMountPreferences.apply(driveLetter: 'M', folder: '/srv/mnt');

      final win = DesktopMountPreferences.resolve(
        DesktopMountTarget.inherit,
        isWindows: true,
      );
      expect(win.strategy, ResolvedDesktopMountStrategy.driveLetter);
      expect(win.driveLetter, 'M');
      expect(win.mountsAsDriveLetter(isWindows: true), isTrue);

      final linux = DesktopMountPreferences.resolve(
        DesktopMountTarget.inherit,
        isWindows: false,
      );
      expect(linux.strategy, ResolvedDesktopMountStrategy.folder);
      expect(linux.folder, '/srv/mnt');
      expect(linux.mountsAsDriveLetter(isWindows: false), isFalse);
    });

    test('automatic overrides global drive letter and global folder', () {
      DesktopMountPreferences.apply(driveLetter: 'M', folder: '/srv/mnt');

      final win = DesktopMountPreferences.resolve(
        const DesktopMountTarget(mode: DesktopMountMode.automatic),
        isWindows: true,
      );
      expect(win.strategy, ResolvedDesktopMountStrategy.automatic);
      expect(win.driveLetter, isNull);
      expect(win.folder, isNull);
      expect(win.mountsAsDriveLetter(isWindows: true), isTrue);

      final linux = DesktopMountPreferences.resolve(
        const DesktopMountTarget(mode: DesktopMountMode.automatic),
        isWindows: false,
      );
      expect(linux.strategy, ResolvedDesktopMountStrategy.automatic);
      expect(linux.folder, isNull);
    });

    test('per-vault drive letter overrides global folder on Windows and falls back on Linux', () {
      DesktopMountPreferences.apply(folder: '/global/mnt');
      const target = DesktopMountTarget(
        mode: DesktopMountMode.driveLetter,
        driveLetter: 'r:',
      );

      final win = DesktopMountPreferences.resolve(target, isWindows: true);
      expect(win.strategy, ResolvedDesktopMountStrategy.driveLetter);
      expect(win.driveLetter, 'R');
      expect(win.mountsAsDriveLetter(isWindows: true), isTrue);

      final linux = DesktopMountPreferences.resolve(target, isWindows: false);
      expect(linux.strategy, ResolvedDesktopMountStrategy.automatic);
      expect(linux.mountsAsDriveLetter(isWindows: false), isFalse);
    });

    test('per-vault folder overrides global drive letter on both Windows and Linux', () {
      DesktopMountPreferences.apply(driveLetter: 'M');
      const target = DesktopMountTarget(
        mode: DesktopMountMode.folder,
        folder: '  C:\\CustomMounts  ',
      );

      final win = DesktopMountPreferences.resolve(target, isWindows: true);
      expect(win.strategy, ResolvedDesktopMountStrategy.folder);
      expect(win.folder, r'C:\CustomMounts');
      expect(win.mountsAsDriveLetter(isWindows: true), isFalse);

      final linux = DesktopMountPreferences.resolve(target, isWindows: false);
      expect(linux.strategy, ResolvedDesktopMountStrategy.folder);
      expect(linux.folder, r'C:\CustomMounts');
      expect(linux.mountsAsDriveLetter(isWindows: false), isFalse);
    });
  });
}
