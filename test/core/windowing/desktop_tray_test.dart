import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/windowing/desktop_tray.dart';
import 'package:vaultexplorer/core/windowing/tray/tray_models.dart'
    show TrayPlatform;

/// A tray platform that records what it was asked to do.
class _FakePlatform implements TrayPlatform {
  _FakePlatform({this.startsOk = true});

  final bool startsOk;
  final log = <String>[];
  void Function(TrayAction)? report;

  @override
  Future<bool> start(
    TrayLabels labels,
    void Function(TrayAction) onAction,
  ) async {
    log.add('start:${labels.show}');
    report = onAction;
    return startsOk;
  }

  @override
  Future<void> updateLabels(TrayLabels labels) async {
    log.add('update:${labels.show}');
  }

  @override
  Future<void> stop() async {
    log.add('stop');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePlatform platform;
  late int created;
  late DesktopTray tray;

  setUp(() {
    created = 0;
    platform = _FakePlatform();
    tray = DesktopTray.forTesting(() {
      created++;
      return platform;
    });
  });

  group('DesktopTray', () {
    test('is active once the platform put the icon in the tray', () async {
      expect(tray.isActive, isFalse);

      await tray.apply(enabled: true, locale: const Locale('en'));

      expect(tray.isActive, isTrue);
      expect(platform.log, equals(<String>['start:Show VaultExplorer']));
    });

    test('is not active where the platform has no tray', () async {
      platform = _FakePlatform(startsOk: false);
      var stopped = false;
      tray.onStopped = () => stopped = true;

      await tray.apply(enabled: true, locale: const Locale('en'));
      await tray.apply(enabled: false, locale: const Locale('en'));

      // Closing a window must keep working the old way there.
      expect(tray.isActive, isFalse);
      expect(stopped, isFalse);
    });

    test('is not active on a platform that cannot have one', () async {
      tray = DesktopTray.forTesting(() => null);

      await tray.apply(enabled: true, locale: const Locale('en'));

      expect(tray.isActive, isFalse);
    });

    test('turning it off removes the icon and says so', () async {
      var stopped = 0;
      tray.onStopped = () => stopped++;
      await tray.apply(enabled: true, locale: const Locale('en'));

      await tray.apply(enabled: false, locale: const Locale('en'));

      expect(tray.isActive, isFalse);
      expect(platform.log.last, 'stop');
      expect(stopped, 1);
    });

    test('turning it off when it was never on does nothing', () async {
      var stopped = false;
      tray.onStopped = () => stopped = true;

      await tray.apply(enabled: false, locale: const Locale('en'));

      expect(created, 0);
      expect(stopped, isFalse);
    });

    test('applying the same setting twice starts one tray', () async {
      await tray.apply(enabled: true, locale: const Locale('en'));
      await tray.apply(enabled: true, locale: const Locale('en'));

      expect(created, 1);
      expect(platform.log, equals(<String>['start:Show VaultExplorer']));
    });

    test('a new language changes the words of the tray that is there', () async {
      await tray.apply(enabled: true, locale: const Locale('en'));

      await tray.apply(enabled: true, locale: const Locale('de'));

      expect(created, 1);
      expect(platform.log.last, 'update:VaultExplorer anzeigen');
    });

    test('changes made one after another are applied in order', () async {
      final first = tray.apply(enabled: true, locale: const Locale('en'));
      final second = tray.apply(enabled: false, locale: const Locale('en'));
      final third = tray.apply(enabled: true, locale: const Locale('en'));
      await Future.wait(<Future<void>>[first, second, third]);

      expect(tray.isActive, isTrue);
      expect(
        platform.log,
        equals(<String>[
          'start:Show VaultExplorer',
          'stop',
          'start:Show VaultExplorer',
        ]),
      );
    });

    test('passes on what the person picks in the tray', () async {
      final picked = <TrayAction>[];
      tray.onAction = picked.add;
      await tray.apply(enabled: true, locale: const Locale('en'));

      platform.report!(TrayAction.show);
      platform.report!(TrayAction.newWindow);
      platform.report!(TrayAction.quit);

      expect(
        picked,
        equals(<TrayAction>[
          TrayAction.show,
          TrayAction.newWindow,
          TrayAction.quit,
        ]),
      );
    });
  });

  group('TrayLabels', () {
    test('use the words of the language', () {
      final labels = TrayLabels.forLocale(const Locale('de'));

      expect(labels.tooltip, 'VaultExplorer');
      expect(labels.show, 'VaultExplorer anzeigen');
      expect(labels.newWindow, 'Neues Fenster');
      expect(labels.quit, 'Beenden');
    });

    test('fall back to English for a language the app does not have', () {
      final labels = TrayLabels.forLocale(const Locale('xx'));

      expect(labels.show, 'Show VaultExplorer');
      expect(labels.newWindow, 'New window');
      expect(labels.quit, 'Quit');
    });
  });
}
