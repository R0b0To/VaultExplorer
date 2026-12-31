import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_encoding.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/editor_encoding_picker.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

const _channel = MethodChannel('com.aeidolon.vaultexplorer/text_encoding');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    PlatformFeatures.debugIsDesktopOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  Widget host(void Function(BuildContext context) onOpen) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => onOpen(context),
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  testWidgets('desktop picker hides search and returns selected encoding', (
    tester,
  ) async {
    PlatformFeatures.debugIsDesktopOverride = true;
    EditorTextEncoding? picked;

    await tester.pumpWidget(
      host((context) async {
        picked = await showEditorEncodingPicker(
          context,
          currentEncodingName: 'UTF-8',
        );
      }),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('ISO-8859-1'), findsOneWidget);

    await tester.tap(find.text('ISO-8859-1'));
    await tester.pumpAndSettle();

    expect(picked?.name, 'ISO-8859-1');
  });

  testWidgets('long Android charset list shows search and filters cleanly', (
    tester,
  ) async {
    PlatformFeatures.debugIsDesktopOverride = false;
    final charsets = [
      for (var i = 0; i < 15; i++) {'name': 'CP-$i', 'displayName': 'CP-$i'},
      {'name': 'EUC-KR', 'displayName': 'EUC-KR'},
      {'name': 'UTF-8', 'displayName': 'UTF-8'},
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          if (call.method == 'availableCharsets') return charsets;
          return null;
        });

    EditorTextEncoding? picked;
    await tester.pumpWidget(
      host((context) async {
        picked = await showEditorEncodingPicker(
          context,
          currentEncodingName: 'UTF-8',
          title: 'Default encoding',
        );
      }),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Default encoding'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'no-such-charset');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear_rounded));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'euc');
    await tester.pumpAndSettle();
    expect(find.text('EUC-KR'), findsOneWidget);

    await tester.tap(find.text('EUC-KR'));
    await tester.pumpAndSettle();

    expect(picked?.name, 'EUC-KR');
  });
}
