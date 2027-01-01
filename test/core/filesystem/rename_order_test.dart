import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/filesystem/rename_order.dart';

void main() {
  /// Applies the plan to a folder that, like the engines, refuses to rename
  /// onto an existing name. Returns name -> content.
  Map<String, String> apply(List<String> files, Map<String, String> renames) {
    final folder = {for (final f in files) f: 'was $f'};
    final steps = planRenames([
      for (final e in renames.entries) (oldFull: e.key, newFull: e.value),
    ], temporaryName: (i, path) => 'tmp$i');
    for (final step in steps) {
      expect(folder.containsKey(step.from), true);
      expect(folder.containsKey(step.to), false);
      folder[step.to] = folder.remove(step.from)!;
    }
    return folder;
  }

  test('a chain renames the end first', () {
    expect(apply(['1', '2'], {'1': '2', '2': '3'}), {
      '3': 'was 2',
      '2': 'was 1',
    });
  });

  test('a swap and a rotation go through a temporary name', () {
    expect(apply(['a', 'b'], {'a': 'b', 'b': 'a'}), {
      'a': 'was b',
      'b': 'was a',
    });
    expect(apply(['a', 'b', 'c'], {'a': 'b', 'b': 'c', 'c': 'a'}), {
      'b': 'was a',
      'c': 'was b',
      'a': 'was c',
    });
  });

  test('unrelated renames and a change of case need one step each', () {
    final steps = planRenames([
      (oldFull: 'd/a', newFull: 'd/A'),
      (oldFull: 'd/b', newFull: 'd/c'),
    ], temporaryName: (i, path) => 'tmp$i');
    expect(steps.length, 2);
    expect(steps.every((s) => s.finishes), true);
  });
}
