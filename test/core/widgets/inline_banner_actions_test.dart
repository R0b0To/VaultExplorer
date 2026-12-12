import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';

Widget _harness({
  required Widget child,
  Locale locale = const Locale('en'),
  double width = 360,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('InlineBanner actions and dismiss', () {
    testWidgets('each action calls back', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _harness(
          child: InlineBanner(
            'Message',
            actions: [
              InlineBannerAction('One', () => pressed.add('one')),
              InlineBannerAction('Two', () => pressed.add('two')),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Two'));
      await tester.tap(find.text('One'));
      expect(pressed, ['two', 'one']);
    });

    testWidgets('the close button shows only when it can be dismissed, and calls back', (tester) async {
      await tester.pumpWidget(_harness(child: const InlineBanner('Message')));
      expect(find.byIcon(Icons.close_rounded), findsNothing);

      var dismissed = 0;
      await tester.pumpWidget(
        _harness(
          child: InlineBanner('Message', onDismiss: () => dismissed++),
        ),
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, 1);
    });

    testWidgets('a plain banner is unchanged: no actions, no close button', (tester) async {
      await tester.pumpWidget(_harness(child: const InlineBanner('Message')));

      expect(find.text('Message'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(IconButton), findsNothing);
    });
  });

  group('sync warning banner stays overflow-safe across locales', () {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('locale=${locale.languageCode} textScale=$scale', (tester) async {
          await tester.pumpWidget(
            _harness(
              locale: locale,
              width: 300,
              textScale: scale,
              child: Builder(
                builder: (context) {
                  final l10n = context.l10n;
                  return InlineBanner(
                    '${l10n.autoSyncAttentionOne('Camera uploads · Personal vault')}\n'
                    '${l10n.autoSyncReportDeletionsPaused}',
                    tone: AppBannerTone.warning,
                    dismissTooltip: l10n.fileOpsDismissTooltip,
                    onDismiss: () {},
                    actions: [
                      InlineBannerAction(l10n.vaultSyncOpenFolderAction, () {}),
                      InlineBannerAction(l10n.autoSyncReviewAction, () {}),
                      InlineBannerAction(l10n.retryButton, () {}),
                    ],
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
