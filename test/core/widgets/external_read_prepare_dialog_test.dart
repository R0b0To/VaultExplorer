import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/app_navigator_key.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/feedback/external_read_prepare_dialog.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart'
    show ExternalHandoff;
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

void main() {
  const channel = MethodChannel('test/external-read-prepare');

  MountedContainer vault() => MountedContainer(
    volId: 1,
    displayName: 'vault',
    uri: 'content://vault/root',
    rootFiles: const [],
    mountedAt: DateTime(2026),
    totalSpace: 1024,
    freeSpace: 512,
  );

  bool? previousDesktopOverride;
  late VaultEngineEvents events;
  late List<MethodCall> calls;

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: appNavigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Text('home')),
      ),
    );
  }

  Future<void> emitProgress(int opId, int done, int total) async {
    final codec = const StandardMethodCodec();
    final data = codec.encodeMethodCall(
      MethodCall('onExternalReadCopyProgress', {
        'opId': opId,
        'bytesDone': done,
        'bytesTotal': total,
      }),
    );
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(channel.name, data, (_) {});
  }

  setUp(() {
    previousDesktopOverride = PlatformFeatures.debugIsDesktopOverride;
    PlatformFeatures.debugIsDesktopOverride = false;
    calls = [];
    events = VaultEngineEvents();
    events.registerHandler(channel);
  });

  tearDown(() {
    PlatformFeatures.debugIsDesktopOverride = previousDesktopOverride;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('fast cached/skipped replies do not show the dialog', (
    tester,
  ) async {
    await pumpApp(tester);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return 'cached';
        });

    final ok = await prepareExternalReadCopyWithDialog(
      channel: channel,
      vaultUri: 'content://vault/root',
      fileName: 'clips/video.mp4',
      events: events,
    );
    await tester.pumpAndSettle();

    expect(ok, isTrue);
    expect(find.text('Preparing file…'), findsNothing);
    expect(calls.single.method, 'prepareExternalReadCopy');
  });

  testWidgets('shows progress updates and closes cleanly when ready', (
    tester,
  ) async {
    await pumpApp(tester);
    final completer = Completer<String>();
    int? activeOpId;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'prepareExternalReadCopy') {
            activeOpId = (call.arguments as Map)['opId'] as int;
            return completer.future;
          }
          return null;
        });

    final future = prepareExternalReadCopyWithDialog(
      channel: channel,
      vaultUri: 'content://vault/root',
      fileName: 'clips/video.mp4',
      events: events,
      showDelay: const Duration(milliseconds: 50),
    );

    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Preparing file…'), findsOneWidget);
    expect(find.text('video.mp4'), findsOneWidget);
    expect(find.text('Preparing…'), findsOneWidget);

    await emitProgress(activeOpId!, 5 * 1024 * 1024, 10 * 1024 * 1024);
    await tester.pump();
    expect(find.text('50%'), findsOneWidget);

    completer.complete('ready');
    expect(await future, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Preparing file…'), findsNothing);
  });

  testWidgets('tapping Cancel sends cancelExternalReadCopy and returns false', (
    tester,
  ) async {
    await pumpApp(tester);
    final completer = Completer<String>();
    int? preparedOpId;
    int? cancelledOpId;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          final args = call.arguments as Map;
          if (call.method == 'prepareExternalReadCopy') {
            preparedOpId = args['opId'] as int;
            return completer.future;
          }
          if (call.method == 'cancelExternalReadCopy') {
            cancelledOpId = args['opId'] as int;
            completer.complete('cancelled');
          }
          return null;
        });

    final future = prepareExternalReadCopyWithDialog(
      channel: channel,
      vaultUri: 'content://vault/root',
      fileName: 'movie.mkv',
      events: events,
      showDelay: Duration.zero,
    );

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(cancelledOpId, preparedOpId);
    expect(await future, isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Preparing file…'), findsNothing);
  });

  testWidgets('openWithApp does not open chooser or suppress lock on cancel', (
    tester,
  ) async {
    await pumpApp(tester);
    final handoffs = <ExternalHandoff>[];
    final api = VaultFileIoApi(
      channel,
      events: events,
      onExternalHandoff: handoffs.add,
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'prepareExternalReadCopy') return 'cancelled';
          return true;
        });

    expect(await api.openWithApp(vault(), 'movie.mp4'), isFalse);
    expect(calls.map((c) => c.method).toList(), ['prepareExternalReadCopy']);
    expect(handoffs, isEmpty);
  });

  testWidgets('falls back cleanly when prepareExternalReadCopy throws', (
    tester,
  ) async {
    await pumpApp(tester);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          throw PlatformException(code: 'ERR');
        });

    expect(
      await prepareExternalReadCopyWithDialog(
        channel: channel,
        vaultUri: 'content://vault/root',
        fileName: 'movie.mp4',
        events: events,
      ),
      isTrue,
    );
  });
}
