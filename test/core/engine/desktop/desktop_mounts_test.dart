import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mounts.dart';
import 'package:vaultexplorer/core/engine/desktop/engine_worker_pool.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart' show veOk;

// Where DesktopMounts puts a mount. The FUSE/WinFsp side is native and not involved: a fake engine answers
// "mounting works" and "mounted", and records the mount point it was asked for. Windows hands out drive
// letters through Directory('X:\') checks that only a Windows machine can answer, so what is covered here is
// the folder side (the Linux behaviour, and Windows' folder mode); the letter order itself is covered in
// desktop_mount_preferences_test.dart.

class _FakePool implements EngineWorkerPool {
  final List<(String, List<Object?>)> calls = [];
  int _nextId = 1;

  @override
  Future<Object?> call(String op, [List<Object?> args = const []]) async {
    calls.add((op, args));
    switch (op) {
      case 'mountSupported':
        return <Object?>[true, ''];
      case 'mount':
        return <Object?>[veOk, _nextId++, ''];
      case 'listMounts':
        // The watcher polls this while anything is mounted. Nothing is ejected: every mount made so far
        // is reported live (row: id, ..., ended).
        return <Object?>[
          for (var id = 1; id < _nextId; id++) <Object?>[id, '', false],
        ];
      default:
        throw StateError('unexpected engine call: $op');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  /// The mount points the engine was asked to mount at, in order.
  List<String> get mountPoints => [
    for (final c in calls)
      if (c.$1 == 'mount') c.$2[1] as String,
  ];
}

void main() {
  late Directory tmp;
  final made = <DesktopMounts>[];

  /// Every DesktopMounts is disposed after its test: a successful mount starts a polling timer.
  DesktopMounts mounts(_FakePool pool, {Directory? baseDir}) {
    final m = DesktopMounts(pool: pool, baseDir: baseDir);
    made.add(m);
    return m;
  }

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('desktop_mounts_test');
    DesktopMountPreferences.apply();
  });

  tearDown(() async {
    for (final m in made) {
      await m.dispose();
    }
    made.clear();
    DesktopMountPreferences.apply();
    tmp.deleteSync(recursive: true);
  });

  // The default location depends on $HOME and the platform, so nothing here asserts it; the tests give the
  // mounts somewhere of their own, by preference or by constructor.
  final onFolders = Platform.isWindows ? 'Windows only mounts in folders when a folder is chosen' : null;

  group('a folder chosen in Settings', () {
    test('is where the vault is mounted, as a sub-folder named after it', () async {
      if (Platform.isWindows) return;
      final chosen = p.join(tmp.path, 'my vaults');
      DesktopMountPreferences.apply(folder: chosen);
      final pool = _FakePool();

      final ok = await mounts(pool).mount(vol: 1, path: '', displayName: 'Photos');

      expect(ok, isTrue);
      expect(pool.mountPoints, [p.join(chosen, 'Photos')]);
      expect(Directory(chosen).existsSync(), isTrue, reason: 'the folder is created on first use');
    });

    test('is not used when the constructor gives a base folder (tests, tools)', () async {
      if (Platform.isWindows) return;
      DesktopMountPreferences.apply(folder: p.join(tmp.path, 'ignored'));
      final base = Directory(p.join(tmp.path, 'given'));
      final pool = _FakePool();

      await mounts(pool, baseDir: base).mount(vol: 1, path: '', displayName: 'Photos');

      expect(pool.mountPoints, [p.join(base.path, 'Photos')]);
      expect(Directory(p.join(tmp.path, 'ignored')).existsSync(), isFalse);
    });

    test('gives each vault with the same name its own sub-folder', () async {
      if (Platform.isWindows) return;
      final chosen = p.join(tmp.path, 'm');
      DesktopMountPreferences.apply(folder: chosen);
      final pool = _FakePool();
      final m = mounts(pool);

      await m.mount(vol: 1, path: '', displayName: 'Docs');
      await m.mount(vol: 2, path: '', displayName: 'Docs');

      expect(pool.mountPoints, [p.join(chosen, 'Docs'), p.join(chosen, 'Docs (2)')]);
      expect(m.mountPointOf(2, ''), p.join(chosen, 'Docs (2)'));
    });

    test('that cannot be created fails the mount and says why, instead of mounting elsewhere', () async {
      if (Platform.isWindows) return;
      // A folder "inside" a regular file can never be created.
      final file = File(p.join(tmp.path, 'a file'))..writeAsStringSync('x');
      DesktopMountPreferences.apply(folder: p.join(file.path, 'mnt'));
      final pool = _FakePool();
      final m = mounts(pool);

      final ok = await m.mount(vol: 1, path: '', displayName: 'Photos');

      expect(ok, isFalse);
      expect(m.lastError, startsWith('cannot use the mount folder '));
      expect(m.lastError, contains(p.join(file.path, 'mnt')));
      expect(pool.mountPoints, isEmpty, reason: 'the engine was never asked to mount');
    });

    test('is picked up for the next mount without a new DesktopMounts', () async {
      if (Platform.isWindows) return;
      final first = p.join(tmp.path, 'one');
      final second = p.join(tmp.path, 'two');
      final pool = _FakePool();
      final m = mounts(pool);

      DesktopMountPreferences.apply(folder: first);
      await m.mount(vol: 1, path: '', displayName: 'A');
      DesktopMountPreferences.apply(folder: second);
      await m.mount(vol: 2, path: '', displayName: 'B');

      expect(pool.mountPoints, [p.join(first, 'A'), p.join(second, 'B')]);
    });
  }, skip: onFolders);

  test('a drive letter chosen in Settings is ignored where there are no drive letters', () async {
    if (Platform.isWindows) return;
    final base = Directory(p.join(tmp.path, 'base'));
    DesktopMountPreferences.apply(driveLetter: 'M');
    final pool = _FakePool();

    await mounts(pool, baseDir: base).mount(vol: 1, path: '', displayName: 'Photos');

    expect(pool.mountPoints, [p.join(base.path, 'Photos')]);
  });

  group('per-vault mountTarget overrides', () {
    test('mounts in the per-vault folder even on Windows while leaving global prefs intact', () async {
      DesktopMountPreferences.apply(driveLetter: 'V');
      final customDir = p.join(tmp.path, 'per vault mounts');
      final pool = _FakePool();
      final m = mounts(pool);

      final ok = await m.mount(
        vol: 1,
        path: '',
        displayName: 'Work',
        mountTarget: DesktopMountTarget(
          mode: DesktopMountMode.folder,
          folder: customDir,
        ),
      );

      expect(ok, isTrue);
      expect(pool.mountPoints, [p.join(customDir, 'Work')]);
      expect(m.mountPointOf(1, ''), p.join(customDir, 'Work'));
      expect(Directory(customDir).existsSync(), isTrue);
      expect(DesktopMountPreferences.driveLetter, 'V');
    });

    test('automatic per-vault target ignores global folder preference', () async {
      final globalDir = p.join(tmp.path, 'global');
      final base = Directory(p.join(tmp.path, 'default-root'));
      DesktopMountPreferences.apply(folder: globalDir);
      final pool = _FakePool();
      final m = mounts(pool, baseDir: base);

      final ok = await m.mount(
        vol: 1,
        path: '',
        displayName: 'Personal',
        mountTarget: const DesktopMountTarget(mode: DesktopMountMode.automatic),
      );

      if (!Platform.isWindows) {
        expect(ok, isTrue);
        expect(pool.mountPoints, [p.join(base.path, 'Personal')]);
        expect(Directory(globalDir).existsSync(), isFalse);
      } else {
        // On Windows, automatic switches to drive-letter probing rather than globalDir.
        expect(Directory(globalDir).existsSync(), isFalse);
      }
    });

    test('records per-volume lastErrorFor and clears on forgetVolume', () async {
      final blocker = File(p.join(tmp.path, 'blocker'))..writeAsStringSync('x');
      final badFolder = p.join(blocker.path, 'nested');
      final pool = _FakePool();
      final m = mounts(pool);

      final ok = await m.mount(
        vol: 7,
        path: '',
        displayName: 'Broken',
        mountTarget: DesktopMountTarget(
          mode: DesktopMountMode.folder,
          folder: badFolder,
        ),
      );

      expect(ok, isFalse);
      expect(m.lastErrorFor(7, ''), startsWith('cannot use the mount folder '));
      expect(m.lastErrorFor(99, ''), isNull);

      m.forgetVolume(7);
      expect(m.lastErrorFor(7, ''), isNull);
    });
  });
}
