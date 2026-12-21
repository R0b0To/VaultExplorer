import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/archive_file_viewer.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_body_view.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_find_bar.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

Uint8List rtf(String source) => Uint8List.fromList(latin1.encode(source));

Widget app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

/// Every piece of text drawn with a background colour, as (text, colour).
List<(String, Color)> highlighted(WidgetTester tester) {
  final found = <(String, Color)>[];
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.text != null && span.style?.backgroundColor != null) {
        found.add((span.text!, span.style!.backgroundColor!));
      }
      return true;
    });
  }
  return found;
}

final yellow = Colors.yellow.withValues(alpha: 0.7);

const sample =
    '{\\rtf1 The cat sat.\\par A {\\b bold} Cat here.\\par'
    '\\trowd\\cellx1000\\cellx2000\\intbl cat in a cell\\cell other\\cell\\row'
    '\\pard no match\\par}';

Future<RtfFindController> pumpWithFind(WidgetTester tester, String source) async {
  final controller = RtfFindController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    app(RtfBytesView(fileName: 'note.rtf', bytes: rtf(source), findController: controller)),
  );
  return controller;
}

void main() {
  testWidgets('the bar is hidden until find is opened, and nothing is highlighted', (tester) async {
    await pumpWithFind(tester, sample);
    expect(find.byType(RtfFindBar), findsNothing);
    expect(highlighted(tester), isEmpty);
  });

  testWidgets('typing highlights every match, the current one differently, and shows the count', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    expect(find.byType(RtfFindBar), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pumpAndSettle();

    expect(highlighted(tester), [('cat', Colors.orange), ('Cat', yellow), ('cat', yellow)]);
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('next and previous move the current match and wrap around', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Next match'));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    expect(highlighted(tester), [('cat', yellow), ('Cat', Colors.orange), ('cat', yellow)]);

    await tester.tap(find.byTooltip('Previous match'));
    await tester.tap(find.byTooltip('Previous match'));
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    expect(highlighted(tester).last, ('cat', Colors.orange));

    await tester.tap(find.byTooltip('Next match'));
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('Enter goes to the next match, Shift+Enter to the previous', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pumpAndSettle();

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('match case narrows the matches', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Cat');
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);

    await tester.tap(find.byTooltip('Match case'));
    await tester.pumpAndSettle();
    expect(find.text('1/1'), findsOneWidget);
    expect(highlighted(tester), [('Cat', Colors.orange)]);
  });

  testWidgets('a match across bold and plain text is highlighted in both pieces', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bold cat');
    await tester.pumpAndSettle();

    expect(find.text('1/1'), findsOneWidget);
    expect(highlighted(tester), [('bold', Colors.orange), (' Cat', Colors.orange)]);
  });

  testWidgets('no result says so and disables the arrows', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'zebra');
    await tester.pumpAndSettle();

    expect(find.text('No results'), findsOneWidget);
    expect(highlighted(tester), isEmpty);
    final next = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.keyboard_arrow_down_rounded));
    expect(next.onPressed, isNull);
  });

  testWidgets('closing removes the highlights and keeps the query for next time', (tester) async {
    final controller = await pumpWithFind(tester, sample);
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close find'));
    await tester.pumpAndSettle();
    expect(find.byType(RtfFindBar), findsNothing);
    expect(highlighted(tester), isEmpty);

    controller.open();
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
    expect(highlighted(tester), hasLength(3));
  });

  testWidgets('Ctrl+F opens the bar and Escape closes it, with no controller given', (tester) async {
    await tester.pumpWidget(app(RtfBytesView(fileName: 'note.rtf', bytes: rtf(sample))));
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(RtfFindBar), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(RtfFindBar), findsNothing);

    // The page has the focus again, so the shortcut still works.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(RtfFindBar), findsOneWidget);
  });

  testWidgets('going to a match far down a long document scrolls it into view', (tester) async {
    final source = StringBuffer('{\\rtf1 ');
    for (var i = 0; i < 400; i++) {
      source.write(i == 350 ? 'the needle is here\\par ' : 'filler line number $i\\par ');
    }
    source.write('}');
    final controller = await pumpWithFind(tester, source.toString());

    // Far below the first screen: the lazy list has not built it.
    expect(find.textContaining('needle is here', findRichText: true), findsNothing);

    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'needle');
    await tester.pumpAndSettle();

    expect(find.text('1/1'), findsOneWidget);
    expect(highlighted(tester), [('needle', Colors.orange)]);
    final viewport = tester.getRect(find.byType(ListView));
    final line = tester.getRect(find.textContaining('needle is here', findRichText: true));
    expect(line.top, greaterThanOrEqualTo(viewport.top));
    expect(line.bottom, lessThanOrEqualTo(viewport.bottom));
  });

  testWidgets('stepping back to a match above scrolls up to it', (tester) async {
    final source = StringBuffer('{\\rtf1 needle at the top\\par ');
    for (var i = 0; i < 300; i++) {
      source.write('filler line number $i\\par ');
    }
    source.write('needle at the bottom\\par }');
    final controller = await pumpWithFind(tester, source.toString());
    controller.open();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'needle');
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.byTooltip('Next match'));
    await tester.pumpAndSettle();
    expect(find.textContaining('at the bottom', findRichText: true), findsOneWidget);
    expect(find.textContaining('at the top', findRichText: true), findsNothing);

    await tester.tap(find.byTooltip('Next match'));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(find.textContaining('at the top', findRichText: true), findsOneWidget);
  });

  testWidgets('an RTF entry in an archive has a find button that opens the bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ArchiveFileViewer(bytes: rtf(sample), fileName: 'inside.rtf'),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Find in file'));
    await tester.pumpAndSettle();
    expect(find.byType(RtfFindBar), findsOneWidget);
  });
}
