import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/features/browser/mixins/sort_mixin.dart';
import 'package:vaultexplorer/features/browser/widgets/file_details_table.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

const _columns = [FileDetailColumn.date, FileDetailColumn.size];

Widget _app(FileDetailColumnWidths widths, {VoidCallback? onEnd}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FileDetailColumnScope(
          widths: widths,
          columns: _columns,
          maxColumnsWidth: null,
          child: FileDetailsHeader(
            columns: _columns,
            sortBy: SortBy.name,
            sortAscending: true,
            onSortBy: (_) {},
            zoomLevel: 1,
            trailingSlotWidth: 0,
            widths: widths,
            onResizeEnd: onEnd,
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    'dragging a divider left widens its column and saves on release',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final widths = FileDetailColumnWidths();
      addTearDown(widths.dispose);
      var ended = 0;
      await tester.pumpWidget(_app(widths, onEnd: () => ended++));

      final before = widths.widthOf(FileDetailColumn.date);
      final dividers = find.byWidgetPredicate(
        (w) => w is MouseRegion && w.cursor == SystemMouseCursors.resizeColumn,
      );
      expect(dividers, findsNWidgets(2));

      final gesture = await tester.startGesture(
        tester.getCenter(dividers.first),
      );
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(widths.widthOf(FileDetailColumn.date), closeTo(before + 60, 1));
      expect(
        widths.widthOf(FileDetailColumn.size),
        FileDetailsTable.columnWidth(FileDetailColumn.size),
      );
      expect(ended, 1);
      expect(widths.overrides.keys, [FileDetailColumn.date]);
    },
  );

  testWidgets('a column cannot be dragged narrower than its minimum', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final widths = FileDetailColumnWidths();
    addTearDown(widths.dispose);
    await tester.pumpWidget(_app(widths));

    final dividers = find.byWidgetPredicate(
      (w) => w is MouseRegion && w.cursor == SystemMouseCursors.resizeColumn,
    );
    final gesture = await tester.startGesture(tester.getCenter(dividers.last));
    await gesture.moveBy(const Offset(300, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(
      widths.widthOf(FileDetailColumn.size),
      FileDetailsTable.minColumnWidth,
    );
  });

  testWidgets('the name keeps its minimum room when a column is widened', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final widths = FileDetailColumnWidths();
    addTearDown(widths.dispose);
    await tester.pumpWidget(_app(widths));

    final dividers = find.byWidgetPredicate(
      (w) => w is MouseRegion && w.cursor == SystemMouseCursors.resizeColumn,
    );
    final gesture = await tester.startGesture(tester.getCenter(dividers.first));
    await gesture.moveBy(const Offset(-500, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    // Whatever the drag asked for, the header row did not overflow.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a double click on a divider restores the default width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final widths = FileDetailColumnWidths({FileDetailColumn.date: 300});
    addTearDown(widths.dispose);
    var ended = 0;
    await tester.pumpWidget(_app(widths, onEnd: () => ended++));

    final dividers = find.byWidgetPredicate(
      (w) => w is MouseRegion && w.cursor == SystemMouseCursors.resizeColumn,
    );
    final at = tester.getCenter(dividers.first);
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(at);
    await tester.pumpAndSettle();

    expect(
      widths.widthOf(FileDetailColumn.date),
      FileDetailsTable.columnWidth(FileDetailColumn.date),
    );
    expect(widths.overrides, isEmpty);
    expect(ended, 1);
  });

  test('columns shrink together instead of overflowing a narrow list', () {
    final widths = FileDetailColumnWidths({
      FileDetailColumn.date: 300,
      FileDetailColumn.size: 100,
    });
    addTearDown(widths.dispose);
    final probe = FileDetailColumnScope(
      widths: widths,
      columns: _columns,
      maxColumnsWidth: 200,
      child: const SizedBox(),
    );
    expect(probe.fit, closeTo(0.5, 1e-9));
    expect(
      probe.widthOf(FileDetailColumn.date) +
          probe.widthOf(FileDetailColumn.size),
      closeTo(200, 1e-9),
    );
  });

  test('the saved widths round-trip through the toolbar config', () {
    final config = FileManagerToolbarConfig.defaults().copyWith(
      detailColumnWidths: {
        FileDetailColumn.date: 220,
        FileDetailColumn.size: 70.5,
      },
    );
    final restored = FileManagerToolbarConfig.fromJson(config.toJson());
    expect(restored.detailColumnWidths, {
      FileDetailColumn.date: 220,
      FileDetailColumn.size: 70.5,
    });
    expect(FileManagerToolbarConfig.fromJson({}).detailColumnWidths, isEmpty);
    // Junk is dropped, not thrown on.
    expect(
      FileManagerToolbarConfig.fromJson({
        'detailColumnWidths': {'date': 'wide', 'nope': 10, 'size': 90},
      }).detailColumnWidths,
      {FileDetailColumn.size: 90},
    );
  });
}
