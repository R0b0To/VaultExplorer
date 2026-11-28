import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/features/browser/widgets/hold_range_select_container.dart';
import 'package:vaultexplorer/features/browser/widgets/item_grab_area.dart';

void main() {
  final items = List.generate(
    6,
    (i) => RawEntry.parse('F|1024|1690000000|file_$i.txt'),
  );

  Widget app({
    required ValueChanged<Set<RawEntry>> onSelectionChanged,
    bool gapStartsMarquee = true,
    Set<RawEntry> selected = const {},
  }) {
    return MaterialApp(
      home: Scaffold(
        body: HoldRangeSelectContainer(
          items: items,
          selectedItems: selected,
          isSelectionMode: selected.isNotEmpty,
          onSelectionChanged: onSelectionChanged,
          enableMouseMarquee: true,
          child: ListView.builder(
            itemCount: items.length,
            itemExtent: 60,
            itemBuilder: (context, index) => HoldSelectableItem(
              index: index,
              entry: items[index],
              gapStartsMarquee: gapStartsMarquee,
              // A full-width row whose grab area is only the short name.
              child: Align(
                alignment: Alignment.centerLeft,
                child: ItemGrabArea(
                  child: SizedBox(
                    width: 100,
                    height: 30,
                    child: Text(items[index].name),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> mouseDrag(WidgetTester tester, Offset from, Offset by) async {
    final gesture = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(by);
    await tester.pump();
    await gesture.up();
    await tester.pump();
  }

  testWidgets('dragging from the empty part of a row selects the rows it '
      'crosses', (tester) async {
    Set<RawEntry>? last;
    await tester.pumpWidget(app(onSelectionChanged: (s) => last = s));

    // x=500 is far right of the 100 px name; y=10 is inside the first row.
    await mouseDrag(tester, const Offset(500, 10), const Offset(0, 100));

    expect(last, isNotNull);
    expect(last!.map((e) => e.name).toSet(), {'file_0.txt', 'file_1.txt'});
  });

  testWidgets('pressing the name does not start a marquee', (tester) async {
    Set<RawEntry>? last;
    await tester.pumpWidget(app(onSelectionChanged: (s) => last = s));

    // On the name's text.
    await mouseDrag(tester, const Offset(20, 25), const Offset(0, 100));

    expect(last, isNull);
  });

  testWidgets('rows that do not opt in keep the old behaviour', (
    tester,
  ) async {
    Set<RawEntry>? last;
    await tester.pumpWidget(
      app(onSelectionChanged: (s) => last = s, gapStartsMarquee: false),
    );

    await mouseDrag(tester, const Offset(500, 10), const Offset(0, 100));

    expect(last, isNull);
  });

  testWidgets('a plain click on a row gap leaves the selection to the row', (
    tester,
  ) async {
    var changes = 0;
    await tester.pumpWidget(
      app(
        onSelectionChanged: (_) => changes++,
        selected: {items[3]},
      ),
    );

    final gesture = await tester.startGesture(
      const Offset(500, 10),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.up();
    await tester.pump();

    // Blank list space would clear the selection; a row's own gap must not.
    expect(changes, 0);
  });
}
