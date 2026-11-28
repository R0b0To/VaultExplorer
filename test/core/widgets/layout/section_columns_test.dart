import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/layout/section_card.dart';
import 'package:vaultexplorer/core/widgets/layout/section_columns.dart';
import 'package:vaultexplorer/features/settings/widgets/settings_page_body.dart';

SectionCard _card(String prefix, int rows) => SectionCard(
  children: [for (var i = 0; i < rows; i++) Text('$prefix-row-$i')],
);

Widget _harness({required int columns, required List<Widget> children}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 900,
          child: SingleChildScrollView(
            child: SectionColumns(columns: columns, children: children),
          ),
        ),
      ),
    ),
  );
}

double _left(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dx;

void main() {
  group('SectionColumns.splitSections', () {
    test('widgets before the first header are the lead, not a section', () {
      const banner = SizedBox(key: ValueKey('banner'));
      final split = SectionColumns.splitSections([
        banner,
        const SectionHeader('A'),
        _card('a', 2),
        const SizedBox(height: 16),
        const SectionHeader('B'),
        _card('b', 1),
      ]);

      expect(split.lead, [banner]);
      expect(split.sections, hasLength(2));
      // A header keeps its card and the spacer that followed it.
      expect(split.sections[0], hasLength(3));
      expect(split.sections[1], hasLength(2));
      expect(split.sections[0].first, isA<SectionHeader>());
      expect(split.sections[1].first, isA<SectionHeader>());
    });

    test('a list with no header has no sections', () {
      final split = SectionColumns.splitSections([_card('a', 1)]);
      expect(split.sections, isEmpty);
      expect(split.lead, hasLength(1));
    });
  });

  group('SectionColumns.weightOf', () {
    test('counts the rows of a card, at least one', () {
      expect(
        SectionColumns.weightOf([const SectionHeader('A'), _card('a', 4)]),
        greaterThan(
          SectionColumns.weightOf([const SectionHeader('A'), _card('a', 1)]),
        ),
      );
      expect(
        SectionColumns.weightOf([const SectionCard(children: [])]),
        greaterThanOrEqualTo(1),
      );
    });
  });

  group('SectionColumns layout', () {
    testWidgets('one column keeps every section stacked in one column', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          columns: 1,
          children: [
            const SectionHeader('Header A'),
            _card('a', 1),
            const SectionHeader('Header B'),
            _card('b', 1),
          ],
        ),
      );

      expect(_left(tester, 'Header A'), _left(tester, 'Header B'));
      expect(
        tester.getTopLeft(find.text('Header B')).dy,
        greaterThan(tester.getTopLeft(find.text('Header A')).dy),
      );
    });

    testWidgets('two columns put a section in each and keep its card beneath '
        'its header', (tester) async {
      await tester.pumpWidget(
        _harness(
          columns: 2,
          children: [
            const SectionHeader('Header A'),
            _card('a', 1),
            const SectionHeader('Header B'),
            _card('b', 1),
          ],
        ),
      );

      // A and B land in different columns, side by side.
      expect(_left(tester, 'Header B'), greaterThan(_left(tester, 'Header A')));
      // Each header's card sits in the same column as its header: the card's
      // offset from the header is the same in both columns.
      expect(
        _left(tester, 'a-row-0') - _left(tester, 'Header A'),
        closeTo(_left(tester, 'b-row-0') - _left(tester, 'Header B'), 0.1),
      );
      expect(_left(tester, 'b-row-0'), greaterThan(_left(tester, 'a-row-0')));
    });

    testWidgets('the next section goes to the shorter column', (tester) async {
      await tester.pumpWidget(
        _harness(
          columns: 2,
          children: [
            const SectionHeader('Header A'), // short -> left
            _card('a', 1),
            const SectionHeader('Header B'), // tall -> right
            _card('b', 6),
            const SectionHeader('Header C'), // left is shorter -> left
            _card('c', 1),
          ],
        ),
      );

      expect(_left(tester, 'Header C'), closeTo(_left(tester, 'Header A'), 0.1));
      expect(
        tester.getTopLeft(find.text('Header C')).dy,
        greaterThan(tester.getTopLeft(find.text('a-row-0')).dy),
      );
    });

    testWidgets('a lead widget spans above the columns', (tester) async {
      await tester.pumpWidget(
        _harness(
          columns: 2,
          children: [
            const Text('Lead notice'),
            const SectionHeader('Header A'),
            _card('a', 1),
            const SectionHeader('Header B'),
            _card('b', 1),
          ],
        ),
      );

      final leadBottom = tester.getBottomLeft(find.text('Lead notice')).dy;
      expect(tester.getTopLeft(find.text('Header A')).dy, greaterThan(leadBottom));
      expect(tester.getTopLeft(find.text('Header B')).dy, greaterThan(leadBottom));
    });
  });

  group('SettingsPageBody.columnsFor', () {
    test('a narrow detail pane stays one column', () {
      expect(SettingsPageBody.columnsFor(600), 1);
      expect(SettingsPageBody.columnsFor(760), 1);
    });

    test('two columns need room for two minimum-width columns and the gap', () {
      // 2 * 400 + 24 gap + 48 padding = 872.
      expect(SettingsPageBody.columnsFor(871), 1);
      expect(SettingsPageBody.columnsFor(872), 2);
      expect(SettingsPageBody.columnsFor(1400), 2);
    });
  });
}
