import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/features/decoy/vault_title_hold.dart';
import 'package:vaultexplorer/features/decoy/widgets/mask_unlock_practice_dialog.dart';

void main() {
  const title = ValueKey('maskPracticeTitle');
  final enable = find.widgetWithText(TextButton, 'Enable');

  bool canEnable(WidgetTester tester) =>
      tester.widget<TextButton>(enable).onPressed != null;

  Future<List<bool>> openDialog(WidgetTester tester) async {
    final results = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                results.add(await showMaskUnlockPracticeDialog(context)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<void> hold(WidgetTester tester, Duration duration) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(title)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(duration);
    await gesture.up();
    await tester.pump();
  }

  testWidgets('Enable unlocks only after the full hold', (tester) async {
    final results = await openDialog(tester);
    expect(canEnable(tester), isFalse);

    await hold(tester, kVaultTitleHoldDuration);
    expect(canEnable(tester), isTrue);

    await tester.tap(enable);
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('letting go early does not count, and holds do not add up', (
    tester,
  ) async {
    await openDialog(tester);
    final short = kVaultTitleHoldDuration ~/ 2;

    await hold(tester, short);
    await hold(tester, short);
    await tester.pump(kVaultTitleHoldDuration);

    expect(canEnable(tester), isFalse);
  });

  testWidgets('Cancel resolves to false', (tester) async {
    final results = await openDialog(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(results, [false]);
  });
}
