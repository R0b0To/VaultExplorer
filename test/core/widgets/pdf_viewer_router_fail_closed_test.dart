import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_base.dart';
import 'package:vaultexplorer/core/widgets/pdf_viewer_router.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

/// The sandboxed AndroidX viewer failing on a document must end in the secure error screen, and must never
/// bring up the legacy viewer (PdfViewerBase) for that document.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  final l10n = AppLocalizationsEn();
  late int legacyOpenCalls;

  setUp(() {
    legacyOpenCalls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'isJetpackPdfViewerSupported':
          return true; // the device HAS the sandboxed viewer
        case 'registerJetpackPdfSession':
          throw PlatformException(code: 'register_failed');
        case 'openPdf':
          legacyOpenCalls++;
          return null;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('shows the secure error and never builds the legacy viewer', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PdfViewerRouter(localUri: '/crafted.pdf', title: 'crafted.pdf'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.pdfViewerSecureSandboxFailed), findsOneWidget);
    expect(find.byType(PdfViewerBase), findsNothing);
    expect(legacyOpenCalls, 0);
  });
}
