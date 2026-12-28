import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/lock/lock_gate_controller.dart';
import 'package:vaultexplorer/features/lock/lock_gate_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'readSecure':
          return null;
        case 'writeSecure':
          return true;
        case 'deleteSecure':
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('LockGateScreen with popOnSuccess: true pops with true on unlock', (tester) async {
    bool? popResult;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lockGateProvider.overrideWith(
            () => _FakeLockGate(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  popResult = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => const LockGateScreen(popOnSuccess: true),
                    ),
                  );
                },
                child: const Text('Open Gate'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap to push LockGateScreen
    await tester.tap(find.text('Open Gate'));
    await tester.pumpAndSettle();

    // Verify LockGateScreen is mounted
    expect(find.byType(LockGateScreen), findsOneWidget);

    // Tap unlock button to trigger unlock on fake notifier
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    // Gate should have popped with true
    expect(find.byType(LockGateScreen), findsNothing);
    expect(popResult, isTrue);
  });

  group('the biometric prompt that opens on its own', () {
    // The gate can be created while the app is going to the background (app
    // lock "Immediately" + screen lock: it is pushed when the screen turns
    // off). The system prompt cannot be shown then, so the gate must wait for
    // the app to be resumed instead of firing once and never trying again.
    setUp(() {
      TestWidgetsFlutterBinding.instance
          .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });

    Future<_RecordingLockGate> pumpGate(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      addTearDown(
        () => tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );

      final gate = _RecordingLockGate();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [lockGateProvider.overrideWith(() => gate)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LockGateScreen(),
          ),
        ),
      );
      return gate;
    }

    void background(WidgetTester tester) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    }

    void foreground(WidgetTester tester) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    testWidgets('starts shortly after the gate loads while the app is in the '
        'foreground', (tester) async {
      final gate = await pumpGate(tester);

      gate.finishLoading();
      await tester.pump();
      expect(gate.biometricCalls, 0);

      await tester.pump(const Duration(milliseconds: 350));
      expect(gate.biometricCalls, 1);
    });

    testWidgets('is held back while the app is in the background and starts '
        'when it is resumed', (tester) async {
      final gate = await pumpGate(tester);

      background(tester);
      gate.finishLoading();
      await tester.pump(const Duration(seconds: 2));
      expect(gate.biometricCalls, 0);

      foreground(tester);
      await tester.pump(const Duration(milliseconds: 350));
      expect(gate.biometricCalls, 1);
    });

    testWidgets('does not start if the app leaves again during the delay, '
        'and starts on the next resume', (tester) async {
      final gate = await pumpGate(tester);

      gate.finishLoading();
      await tester.pump(const Duration(milliseconds: 100));
      background(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(gate.biometricCalls, 0);

      foreground(tester);
      await tester.pump(const Duration(milliseconds: 350));
      expect(gate.biometricCalls, 1);
    });

    testWidgets('starts only once per gate: later resumes leave the person '
        'to the Authenticate button', (tester) async {
      final gate = await pumpGate(tester);

      gate.finishLoading();
      await tester.pump(const Duration(milliseconds: 350));
      expect(gate.biometricCalls, 1);

      background(tester);
      foreground(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(gate.biometricCalls, 1);
    });
  });
}

class _FakeLockGate extends LockGate {
  @override
  LockGateState build() {
    return LockGateState(
      loading: false,
      settings: AppSettings(masterUnlockMethod: MasterUnlockMethod.password),
    );
  }

  @override
  Future<bool> checkPassword(String candidate, AppLocalizations l10n) async {
    // Unlock succeeds by incrementing navigateTick
    state = LockGateState(
      loading: false,
      settings: state.settings,
      navigateTick: state.navigateTick + 1,
    );
    return false;
  }
}

/// A gate that is still loading until [finishLoading], and counts the
/// biometric prompts the screen asks it to start.
class _RecordingLockGate extends LockGate {
  @visibleForTesting
  int biometricCalls = 0;

  @override
  LockGateState build() => const LockGateState();

  void finishLoading() {
    state = LockGateState(
      loading: false,
      settings: AppSettings(masterUnlockMethod: MasterUnlockMethod.biometrics),
    );
  }

  @override
  Future<void> tryBiometric(AppLocalizations l10n) async {
    biometricCalls++;
  }
}
