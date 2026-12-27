import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/app_navigator_key.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart'
    show AppBannerTone;
import 'package:vaultexplorer/core/models/toast_mode.dart';

// Every pop-up message in the app goes through showAppSnackBar. These tests pin
// what the "Pop-up messages" setting hides, how long a message stays, and that
// a message behaves the same wherever it is raised.
void main() {
  tearDown(() {
    appToastModeNotifier.value = ToastMode.all;
    PlatformFeatures.debugIsDesktopOverride = null;
  });

  group('AppToastPolicy.allows', () {
    test('all shows every tone', () {
      for (final tone in AppBannerTone.values) {
        expect(AppToastPolicy.allows(ToastMode.all, tone), isTrue);
      }
    });

    test('problemsOnly hides confirmations and keeps warnings and errors', () {
      expect(
        AppToastPolicy.allows(ToastMode.problemsOnly, AppBannerTone.info),
        isFalse,
      );
      expect(
        AppToastPolicy.allows(ToastMode.problemsOnly, AppBannerTone.success),
        isFalse,
      );
      expect(
        AppToastPolicy.allows(ToastMode.problemsOnly, AppBannerTone.warning),
        isTrue,
      );
      expect(
        AppToastPolicy.allows(ToastMode.problemsOnly, AppBannerTone.error),
        isTrue,
      );
    });

    test('off hides every tone, errors included', () {
      for (final tone in AppBannerTone.values) {
        expect(AppToastPolicy.allows(ToastMode.off, tone), isFalse);
      }
    });
  });

  group('AppToastPolicy.durationFor', () {
    test('stays between two and nine seconds', () {
      for (final tone in AppBannerTone.values) {
        for (final text in ['', 'Copied', 'x' * 400]) {
          for (final hasAction in [false, true]) {
            final d = AppToastPolicy.durationFor(
              text,
              tone,
              hasAction: hasAction,
            );
            expect(d, greaterThanOrEqualTo(const Duration(seconds: 2)));
            expect(d, lessThanOrEqualTo(const Duration(seconds: 9)));
          }
        }
      }
    });

    test('problems stay longer than confirmations', () {
      final info = AppToastPolicy.durationFor('Copied', AppBannerTone.info);
      final error = AppToastPolicy.durationFor('Copied', AppBannerTone.error);

      expect(error, greaterThan(info));
    });

    test('a longer message stays longer', () {
      final short = AppToastPolicy.durationFor('Copied', AppBannerTone.info);
      final long = AppToastPolicy.durationFor(
        'Could not copy the file because the folder is read-only',
        AppBannerTone.info,
      );

      expect(long, greaterThan(short));
    });

    test('a message with a button stays long enough to reach it', () {
      final withAction = AppToastPolicy.durationFor(
        'Saved',
        AppBannerTone.success,
        hasAction: true,
      );

      expect(withAction, greaterThanOrEqualTo(const Duration(seconds: 6)));
    });
  });

  group('showAppSnackBar', () {
    Future<void> pumpPage(
      WidgetTester tester,
      void Function(BuildContext context) onPressed,
    ) {
      return tester.pumpWidget(
        MaterialApp(
          navigatorKey: appNavigatorKey,
          theme: ThemeData(extensions: const [AppSemanticColors.light]),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => onPressed(context),
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> press(WidgetTester tester) async {
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the message', (tester) async {
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: 'Copied'),
      );
      await press(tester);

      expect(find.text('Copied'), findsOneWidget);
    });

    testWidgets('goes away by itself', (tester) async {
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: 'Copied'),
      );
      await press(tester);
      expect(find.text('Copied'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('a new message replaces the one showing', (tester) async {
      var n = 0;
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: n++ == 0 ? 'One' : 'Two'),
      );
      await press(tester);
      await press(tester);

      expect(find.text('One'), findsNothing);
      expect(find.text('Two'), findsOneWidget);
    });

    testWidgets('a tap on the message dismisses it', (tester) async {
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: 'Copied'),
      );
      await press(tester);

      await tester.tap(find.text('Copied'));
      await tester.pumpAndSettle();

      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('its button runs the action and dismisses the message', (
      tester,
    ) async {
      var undone = false;
      await pumpPage(
        tester,
        (c) => showAppSnackBar(
          c,
          message: 'Saved',
          tone: AppBannerTone.success,
          action: SnackBarAction(label: 'Undo', onPressed: () => undone = true),
        ),
      );
      await press(tester);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(undone, isTrue);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('only a desktop message has a close button', (tester) async {
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: 'Copied'),
      );

      PlatformFeatures.debugIsDesktopOverride = false;
      await press(tester);
      expect(find.byIcon(Icons.close_rounded), findsNothing);

      PlatformFeatures.debugIsDesktopOverride = true;
      await press(tester);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('all: shows confirmations and errors', (tester) async {
      appToastModeNotifier.value = ToastMode.all;
      await pumpPage(
        tester,
        (c) => showAppSnackBar(
          c,
          message: 'Failed',
          tone: AppBannerTone.error,
        ),
      );
      await press(tester);

      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('problems only: hides a confirmation, shows an error', (
      tester,
    ) async {
      appToastModeNotifier.value = ToastMode.problemsOnly;
      var error = false;
      await pumpPage(
        tester,
        (c) => showAppSnackBar(
          c,
          message: error ? 'Failed' : 'Copied',
          tone: error ? AppBannerTone.error : AppBannerTone.success,
        ),
      );

      await press(tester);
      expect(find.text('Copied'), findsNothing);

      error = true;
      await press(tester);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('off: shows nothing, errors included', (tester) async {
      appToastModeNotifier.value = ToastMode.off;
      await pumpPage(
        tester,
        (c) => showAppSnackBar(
          c,
          message: 'Failed',
          tone: AppBannerTone.error,
        ),
      );
      await press(tester);

      expect(find.text('Failed'), findsNothing);
    });

    testWidgets('a change of setting applies to the very next message', (
      tester,
    ) async {
      await pumpPage(
        tester,
        (c) => showAppSnackBar(c, message: 'Copied'),
      );

      appToastModeNotifier.value = ToastMode.off;
      await press(tester);
      expect(find.text('Copied'), findsNothing);

      appToastModeNotifier.value = ToastMode.all;
      await press(tester);
      expect(find.text('Copied'), findsOneWidget);
    });

    testWidgets('showAppSnackBarOnScreen needs no context of its own', (
      tester,
    ) async {
      await pumpPage(tester, (_) => showAppSnackBarOnScreen(message: 'Hi'));
      await press(tester);

      expect(find.text('Hi'), findsOneWidget);
    });
  });

  group('ToastPill', () {
    Future<void> pumpPill(WidgetTester tester, AppBannerTone tone) {
      return tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [AppSemanticColors.light]),
          home: Scaffold(body: Center(child: ToastPill('Hello', tone: tone))),
        ),
      );
    }

    testWidgets('a plain message has no icon', (tester) async {
      await pumpPill(tester, AppBannerTone.info);

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('each problem or success tone carries its icon', (tester) async {
      final icons = {
        AppBannerTone.success: Icons.check_circle_rounded,
        AppBannerTone.warning: Icons.warning_amber_rounded,
        AppBannerTone.error: Icons.error_outline_rounded,
      };
      for (final entry in icons.entries) {
        await pumpPill(tester, entry.key);
        expect(find.byIcon(entry.value), findsOneWidget, reason: '${entry.key}');
      }
    });
  });
}
