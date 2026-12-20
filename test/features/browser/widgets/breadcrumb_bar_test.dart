import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_bar.dart';

List<PathSegment> _stack() => [
  PathSegment('Root', ''),
  PathSegment('Docs', 'Docs'),
  PathSegment('Taxes', 'Docs/Taxes'),
];

Widget _host(BreadcrumbBar bar) => MaterialApp(
  home: Scaffold(body: Column(children: [bar, const Text('below')])),
);

void main() {
  testWidgets('root crumb shows the storage name, not the home icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        BreadcrumbBar(
          stack: _stack(),
          onTap: (_) {},
          rootLabel: 'My Vault',
          rootIcon: Icons.lock_outline_rounded,
        ),
      ),
    );
    expect(find.text('My Vault'), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsNothing);
    expect(find.byIcon(Icons.home_rounded), findsNothing);
  });

  testWidgets('without rootLabel the home icon stays', (tester) async {
    await tester.pumpWidget(_host(BreadcrumbBar(stack: _stack(), onTap: (_) {})));
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
  });

  testWidgets('tapping a crumb still navigates', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _host(
        BreadcrumbBar(
          stack: _stack(),
          onTap: (i) => tapped = i,
          rootLabel: 'V',
          edit: BreadcrumbEditConfig(
            pathText: '/Docs/Taxes',
            onSubmit: (_) async => true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Docs'));
    await tester.pump();
    expect(tapped, 1);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('tap on current folder opens editor; submit, reject, escape', (
    tester,
  ) async {
    final submitted = <String>[];
    var accept = false;
    final controller = BreadcrumbBarController();
    await tester.pumpWidget(
      _host(
        BreadcrumbBar(
          stack: _stack(),
          onTap: (_) {},
          rootLabel: 'V',
          controller: controller,
          edit: BreadcrumbEditConfig(
            pathText: '/Docs/Taxes',
            onSubmit: (t) async {
              submitted.add(t);
              return accept;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Taxes'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(controller.isEditing, isTrue);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, '/Docs/Taxes');
    expect(field.controller!.selection.extentOffset, '/Docs/Taxes'.length);

    // Rejected: stays open.
    await tester.enterText(find.byType(TextField), '/nope');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(submitted, ['/nope']);
    expect(find.byType(TextField), findsOneWidget);

    // Accepted: closes.
    accept = true;
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(submitted, ['/nope', '/nope']);
    expect(find.byType(TextField), findsNothing);

    // Escape cancels without submitting.
    controller.startEditing();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(submitted.length, 2);
  });

  testWidgets('tapping anywhere in the empty space opens the editor', (
    tester,
  ) async {
    final bar = BreadcrumbBar(
      stack: _stack(),
      onTap: (_) {},
      rootLabel: 'V',
      edit: BreadcrumbEditConfig(
        pathText: '/Docs/Taxes',
        onSubmit: (_) async => true,
      ),
    );
    final spots = <Offset Function(Rect)>[
      (r) => Offset(r.right - 20, r.center.dy), // far right, middle
      (r) => Offset(r.right - 200, r.top + 1), // top margin
      (r) => Offset(r.right - 200, r.bottom - 1), // bottom margin
    ];
    for (final spot in spots) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(bar));
      await tester.tapAt(spot(tester.getRect(find.byType(BreadcrumbBar))));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
    }
  });

  testWidgets('long names are shown in full, not ellipsized', (tester) async {
    const long = 'A very long vault name that goes on and on and on.hc';
    await tester.pumpWidget(
      _host(BreadcrumbBar(stack: _stack(), onTap: (_) {}, rootLabel: long)),
    );
    final text = tester.widget<Text>(find.text(long));
    expect(text.overflow, isNull);
    expect(text.softWrap, isFalse);
    expect(tester.getSize(find.text(long)).width, greaterThan(200));
  });

  testWidgets('dragging the bar never opens the side drawer', (tester) async {
    final stack = [
      PathSegment('Root', ''),
      for (var i = 1; i <= 30; i++) PathSegment('Folder number $i', 'f$i'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: const Drawer(child: Text('drawer content')),
          // As in the app: the drawer opens on a drag from anywhere.
          drawerEdgeDragWidth: double.maxFinite,
          body: Column(
            children: [
              BreadcrumbBar(
                stack: stack,
                onTap: (_) {},
                rootLabel: 'V',
                edit: BreadcrumbEditConfig(
                  pathText: '/x',
                  onSubmit: (_) async => true,
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(BreadcrumbBar));
    final starts = <Offset>[
      Offset(rect.left + 100, rect.center.dy), // on the crumbs
      Offset(rect.left + 100, rect.top + 1), // top margin
      Offset(rect.left + 100, rect.bottom - 1), // bottom margin
    ];
    final moves = <Offset>[
      const Offset(150, 0),
      const Offset(-150, 0),
      const Offset(120, 40), // slightly diagonal
    ];
    for (final start in starts) {
      for (final move in moves) {
        await tester.dragFrom(start, move);
        await tester.pumpAndSettle();
        expect(find.text('drawer content'), findsNothing);
      }
    }
  });

  testWidgets('unchanged text closes without submitting', (tester) async {
    var calls = 0;
    final controller = BreadcrumbBarController();
    await tester.pumpWidget(
      _host(
        BreadcrumbBar(
          stack: _stack(),
          onTap: (_) {},
          controller: controller,
          edit: BreadcrumbEditConfig(
            pathText: '/Docs/Taxes',
            onSubmit: (_) async {
              calls++;
              return true;
            },
          ),
        ),
      ),
    );
    controller.startEditing();
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('without edit config the bar is not editable', (tester) async {
    final controller = BreadcrumbBarController();
    await tester.pumpWidget(
      _host(BreadcrumbBar(stack: _stack(), onTap: (_) {}, controller: controller)),
    );
    controller.startEditing();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  group('arrow menus', () {
    testWidgets('without loadChildren the arrows are plain separators', (
      tester,
    ) async {
      await tester.pumpWidget(_host(BreadcrumbBar(stack: _stack(), onTap: (_) {})));
      // Between the three crumbs only: nothing after the last one.
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(2));
    });

    testWidgets('an arrow lists the folders inside the crumb before it', (
      tester,
    ) async {
      final listed = <String>[];
      PathSegment? pickedIn;
      String? pickedName;
      await tester.pumpWidget(
        _host(
          BreadcrumbBar(
            stack: _stack(),
            onTap: (_) {},
            loadChildren: (segment) async {
              listed.add(segment.fatPath);
              return const ['Docs', 'Pictures'];
            },
            onChildPicked: (segment, name) {
              pickedIn = segment;
              pickedName = name;
            },
          ),
        ),
      );
      // One arrow after each crumb, the last one included, as in Explorer.
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(3));

      await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
      await tester.pumpAndSettle();
      expect(listed, ['']);
      expect(find.text('Pictures'), findsOneWidget);

      await tester.tap(find.text('Pictures'));
      await tester.pumpAndSettle();
      expect(pickedIn?.fatPath, '');
      expect(pickedName, 'Pictures');
      expect(find.text('Pictures'), findsNothing);
    });

    testWidgets('the last arrow lists the current folder', (tester) async {
      final listed = <String>[];
      await tester.pumpWidget(
        _host(
          BreadcrumbBar(
            stack: _stack(),
            onTap: (_) {},
            loadChildren: (segment) async {
              listed.add(segment.fatPath);
              return const ['2024'];
            },
            onChildPicked: (_, _) {},
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.chevron_right_rounded).last);
      await tester.pumpAndSettle();
      expect(listed, ['Docs/Taxes']);
      expect(find.text('2024'), findsOneWidget);
    });

    testWidgets('a folder with no folders in it opens no menu', (tester) async {
      var picked = false;
      await tester.pumpWidget(
        _host(
          BreadcrumbBar(
            stack: _stack(),
            onTap: (_) {},
            loadChildren: (_) async => const <String>[],
            onChildPicked: (_, _) => picked = true,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<String>), findsNothing);
      expect(picked, isFalse);
    });
  });

  group('search in the bar', () {
    Widget searchHost({
      required FocusNode focus,
      required bool Function() isActive,
      required String Function() query,
      required VoidCallback onOpen,
      required ValueChanged<String> onChanged,
      required VoidCallback onClose,
    }) => MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            BreadcrumbBar(
              stack: _stack(),
              onTap: (_) {},
              rootLabel: 'V',
              search: BreadcrumbSearchConfig(
                active: isActive(),
                query: query(),
                focusNode: focus,
                hintText: 'Find',
                onOpen: onOpen,
                onChanged: onChanged,
                onClose: onClose,
              ),
            ),
          ],
        ),
      ),
    );

    testWidgets('the button swaps the crumbs for a search box, and back', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      var active = false;
      var query = '';
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return searchHost(
              focus: focus,
              isActive: () => active,
              query: () => query,
              onOpen: () => setState(() => active = true),
              onChanged: (value) => setState(() => query = value),
              onClose: () => setState(() {
                active = false;
                query = '';
              }),
            );
          },
        ),
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Docs'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pump();
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Docs'), findsNothing);
      expect(focus.hasFocus, isTrue);

      await tester.enterText(find.byType(TextField), 'tax');
      await tester.pump();
      expect(query, 'tax');

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Docs'), findsOneWidget);
    });

    testWidgets('escape closes the search', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      var closed = 0;
      await tester.pumpWidget(
        searchHost(
          focus: focus,
          isActive: () => true,
          query: () => '',
          onOpen: () {},
          onChanged: (_) {},
          onClose: () => closed++,
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(closed, 1);
    });

    testWidgets('leaving an empty search closes it, a query keeps it', (
      tester,
    ) async {
      Future<int> leave(WidgetTester tester, String query) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        var closed = 0;
        await tester.pumpWidget(
          searchHost(
            focus: focus,
            isActive: () => true,
            query: () => query,
            onOpen: () {},
            onChanged: (_) {},
            onClose: () => closed++,
          ),
        );
        focus.requestFocus();
        await tester.pump();
        focus.unfocus();
        await tester.pump();
        return closed;
      }

      expect(await leave(tester, ''), 1);
      expect(await leave(tester, 'tax'), 0);
    });
  });
}
