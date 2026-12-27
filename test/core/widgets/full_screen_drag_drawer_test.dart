import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/full_screen_drag_drawer.dart';

class _Probe extends StatefulWidget {
  const _Probe({required this.onInit, required this.onDispose});

  final VoidCallback onInit;
  final VoidCallback onDispose;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  group('FullScreenDragDrawer', () {
    testWidgets('keeps its content alive while the drawer comes and goes', (
      tester,
    ) async {
      // A window resized across the docking breakpoint gains and loses its
      // drawer. The content (the browser's tab pager among it) must be moved,
      // not rebuilt from scratch.
      var inits = 0;
      var disposes = 0;

      Widget host(Widget? drawer) => MaterialApp(
        home: Scaffold(
          body: FullScreenDragDrawer(
            drawer: drawer,
            child: _Probe(onInit: () => inits++, onDispose: () => disposes++),
          ),
        ),
      );

      await tester.pumpWidget(host(null));
      await tester.pumpWidget(host(const SizedBox()));
      await tester.pumpWidget(host(null));
      await tester.pumpWidget(host(const SizedBox()));

      expect(inits, 1);
      expect(disposes, 0);
    });
  });
}
