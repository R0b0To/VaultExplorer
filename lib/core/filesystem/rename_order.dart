/// Orders a batch of renames so that no entry is renamed onto a name that
/// another entry of the same batch has yet to give up (1 to 2 while 2 goes to 3).
library;

/// One engine rename. [index] is the position in the requested list, and
/// [finishes] is true when this step gives that entry its final name (false
/// when it only parks the entry under a temporary one).
typedef RenameStep = ({int index, String from, String to, bool finishes});

/// The steps that carry out [renames], whose destinations must all differ.
///
/// Names are compared ignoring case, because FAT and NTFS do. Where the names
/// form a circle (a to b while b goes to a), one entry is parked under
/// [temporaryName] first.
List<RenameStep> planRenames(
  List<({String oldFull, String newFull})> renames, {
  required String Function(int index, String path) temporaryName,
}) {
  String key(String path) => path.toLowerCase();

  final current = [for (final r in renames) r.oldFull];
  final pending = [for (var i = 0; i < renames.length; i++) i];
  final holders = <String, Set<int>>{};
  for (final i in pending) {
    holders.putIfAbsent(key(current[i]), () => {}).add(i);
  }
  int? blockerOf(int i) {
    for (final holder in holders[key(renames[i].newFull)] ?? const <int>{}) {
      if (holder != i) return holder;
    }
    return null;
  }

  final steps = <RenameStep>[];
  while (pending.isNotEmpty) {
    var progressed = false;
    for (final i in List.of(pending)) {
      if (blockerOf(i) != null) continue;
      steps.add((
        index: i,
        from: current[i],
        to: renames[i].newFull,
        finishes: true,
      ));
      holders[key(current[i])]?.remove(i);
      pending.remove(i);
      progressed = true;
    }
    if (progressed) continue;

    // Every remaining destination is taken: free one.
    final parked = blockerOf(pending.first)!;
    final temporary = temporaryName(parked, current[parked]);
    steps.add((
      index: parked,
      from: current[parked],
      to: temporary,
      finishes: false,
    ));
    holders[key(current[parked])]?.remove(parked);
    current[parked] = temporary;
  }
  return steps;
}
