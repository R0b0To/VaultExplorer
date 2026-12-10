import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/models/clipboard_item.dart';
import 'package:vaultexplorer/data/services/cross_container_clipboard.dart';
import 'package:vaultexplorer/features/browser/widgets/cut_item_dim.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

double _opacityOf(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

void main() {
  group('cutItemKeysProvider', () {
    test('lists only what a cut staged, by volume and path', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final clipboard = container.read(
        crossContainerClipboardProvider.notifier,
      );

      clipboard.set(
        volId: 1,
        displayName: 'Vault',
        cut: true,
        clipItems: const [
          ClipboardItem(path: 'docs/a.txt', isDir: false),
          ClipboardItem(path: 'docs/sub', isDir: true, volId: 2),
        ],
      );
      expect(container.read(cutItemKeysProvider), {
        cutItemKey(1, 'docs/a.txt'),
        cutItemKey(2, 'docs/sub'),
      });

      // A copy leaves its items as they are.
      clipboard.set(
        volId: 1,
        displayName: 'Vault',
        cut: false,
        clipItems: const [ClipboardItem(path: 'docs/a.txt', isDir: false)],
      );
      expect(container.read(cutItemKeysProvider), isEmpty);

      clipboard.clear();
      expect(container.read(cutItemKeysProvider), isEmpty);
    });
  });

  group('CutItemDim', () {
    testWidgets('fades the cut item and nothing else, and restores it', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _host(
            const Column(
              children: [
                CutItemDim(volId: 1, path: 'docs/a.txt', child: Text('cut me')),
                CutItemDim(
                  volId: 1,
                  path: 'docs/b.txt',
                  child: Text('leave me'),
                ),
              ],
            ),
          ),
        ),
      );
      double opacityOf(String label) => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;

      expect(opacityOf('cut me'), 1.0);
      expect(opacityOf('leave me'), 1.0);

      final clipboard = container.read(
        crossContainerClipboardProvider.notifier,
      );
      clipboard.set(
        volId: 1,
        displayName: 'Vault',
        cut: true,
        clipItems: const [ClipboardItem(path: 'docs/a.txt', isDir: false)],
      );
      await tester.pumpAndSettle();
      expect(opacityOf('cut me'), CutItemDim.cutOpacity);
      expect(opacityOf('leave me'), 1.0);

      clipboard.clear();
      await tester.pumpAndSettle();
      expect(opacityOf('cut me'), 1.0);
    });

    testWidgets('an item on another volume with the same path is not dimmed', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(crossContainerClipboardProvider.notifier)
          .set(
            volId: 1,
            displayName: 'Vault',
            cut: true,
            clipItems: const [ClipboardItem(path: 'a.txt', isDir: false)],
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _host(
            const CutItemDim(volId: 2, path: 'a.txt', child: Text('x')),
          ),
        ),
      );
      expect(_opacityOf(tester), 1.0);
    });
  });
}
