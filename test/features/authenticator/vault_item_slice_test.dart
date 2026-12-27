import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_slice.dart';

/// A vault as a map of path -> (content, modified), with a walk and reads that
/// can be held part way.
class _FakeVault {
  final files = <String, ({String content, int modified})>{};
  final reads = <String>[];
  var changes = 0;
  var listingFails = false;

  /// Pauses the walk after its first file.
  Completer<void>? holdWalk;

  /// Holds the next read only, with the content it had when it started.
  Completer<void>? holdNextRead;

  /// Holds every read.
  Completer<void>? holdReads;
  var reading = 0;
  var mostReading = 0;

  late final slice = VaultItemSlice<String>(
    walk: _walk,
    load: _load,
    onChanged: () => changes++,
  );

  void put(String path, String content, {int modified = 1}) =>
      files[path] = (content: content, modified: modified);

  List<String> get items => slice.items.toList()..sort();

  Stream<ItemFile> _walk(void Function() incomplete) async* {
    var first = true;
    for (final MapEntry(:key, :value) in files.entries.toList()) {
      yield (path: key, size: value.content.length, modified: value.modified);
      if (first) await holdWalk?.future;
      first = false;
    }
    if (listingFails) incomplete();
  }

  Future<String?> _load(String path, int size) async {
    reads.add(path);
    final content = files[path]?.content;
    final hold = holdNextRead ?? holdReads;
    holdNextRead = null;
    reading++;
    if (reading > mostReading) mostReading = reading;
    await hold?.future;
    reading--;
    return content;
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('items appear while the walk is still going', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..put('b', 'B')
      ..holdWalk = Completer<void>();
    final scan = vault.slice.scan();
    await _settle();

    expect(vault.items, ['A']);
    expect(vault.changes > 0, isTrue);
    expect(vault.slice.isScanning, isTrue);

    vault.holdWalk!.complete();
    await scan;
    expect(vault.items, ['A', 'B']);
    expect(vault.slice.isScanning, isFalse);
  });

  test('a later walk reads only changed files, unless forced', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..put('b', 'B');
    await vault.slice.scan();

    vault.reads.clear();
    vault.put('b', 'B2', modified: 2);
    await vault.slice.scan();
    expect(vault.reads, ['b']);
    expect(vault.items, ['A', 'B2']);

    vault.reads.clear();
    await vault.slice.scan(force: true);
    expect(vault.reads, ['a', 'b']);
  });

  test('a file with no modified time is always read again', () async {
    final vault = _FakeVault()..put('a', 'A', modified: 0);
    await vault.slice.scan();
    vault.reads.clear();
    await vault.slice.scan();
    expect(vault.reads, ['a']);
  });

  test('only a complete walk drops files it did not see', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..put('b', 'B');
    await vault.slice.scan();

    vault.files.remove('b');
    vault.listingFails = true;
    await vault.slice.scan();
    expect(vault.items, ['A', 'B']);

    vault.listingFails = false;
    await vault.slice.scan();
    expect(vault.items, ['A']);
  });

  test('a scan asked for during a walk runs another', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..holdWalk = Completer<void>();
    final first = vault.slice.scan();
    await _settle();

    vault.put('c', 'C');
    final second = vault.slice.scan();
    vault.holdWalk!.complete();
    await Future.wait([first, second]);

    expect(vault.items, ['A', 'C']);
  });

  test('a reload beats a walk that read the older content', () async {
    final held = Completer<void>();
    final vault = _FakeVault()
      ..put('a', 'old')
      ..holdNextRead = held;
    final scan = vault.slice.scan();
    await _settle();

    vault.put('a', 'new', modified: 2);
    await vault.slice.reload('a');
    held.complete();
    await scan;

    expect(vault.items, ['new']);
  });

  test('a file reloaded mid-walk is not dropped for being unlisted', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..holdWalk = Completer<void>();
    final scan = vault.slice.scan();
    await _settle();

    vault.put('c', 'C');
    await vault.slice.reload('c');
    vault.holdWalk!.complete();
    await scan;

    expect(vault.items, ['A', 'C']);
  });

  test('reloading a deleted file removes it', () async {
    final vault = _FakeVault()..put('a', 'A');
    await vault.slice.scan();
    vault.files.remove('a');
    await vault.slice.reload('a');
    expect(vault.items, <String>[]);
  });

  test('reads a few files at a time', () async {
    final held = Completer<void>();
    final vault = _FakeVault()..holdReads = held;
    for (var i = 0; i < 10; i++) {
      vault.put('$i', '$i');
    }
    final scan = vault.slice.scan();
    await _settle();
    expect(vault.mostReading, 4);

    vault.holdReads = null;
    held.complete();
    await scan;
    expect(vault.items.length, 10);
    expect(vault.mostReading, 4);
  });

  test('a disposed slice keeps nothing and stays quiet', () async {
    final vault = _FakeVault()
      ..put('a', 'A')
      ..put('b', 'B')
      ..holdWalk = Completer<void>();
    final scan = vault.slice.scan();
    await _settle();

    vault.slice.dispose();
    final changes = vault.changes;
    vault.holdWalk!.complete();
    await scan;

    expect(vault.items, <String>[]);
    expect(vault.changes, changes);
  });
}
