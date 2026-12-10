import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/windowing/vaults_window_launcher.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';

void main() {
  final launcher = VaultsWindowLauncher.instance;

  tearDown(() {
    launcher.unregister();
    FileManagerEnvironment.instance.detach();
  });

  group('VaultsWindowLauncher', () {
    test('opens nothing when nothing is registered', () {
      expect(launcher.isRegistered, isFalse);
      expect(launcher.open(), isFalse);
      expect(launcher.open(title: 'Vaults'), isFalse);
    });

    test('passes the title on and returns the answer of what is registered', () {
      final titles = <String?>[];
      launcher.register((title) {
        titles.add(title);
        return title == 'ok';
      });

      expect(launcher.isRegistered, isTrue);
      expect(launcher.open(), isFalse);
      expect(launcher.open(title: 'ok'), isTrue);
      expect(titles, [null, 'ok']);
    });

    test('a later registration replaces the earlier one, and unregister clears it', () {
      launcher.register((_) => false);
      launcher.register((_) => true);
      expect(launcher.open(), isTrue);

      launcher.unregister();
      expect(launcher.isRegistered, isFalse);
      expect(launcher.open(), isFalse);
    });
  });

  group('FileManagerEnvironment and the launcher', () {
    test('attaching registers it and detaching unregisters it', () {
      expect(launcher.isRegistered, isFalse);

      FileManagerEnvironment.instance.attach(
        resolveContainer: (_) => null,
        mountedContainers: () => const [],
        primaryLocalContainer: () => null,
        openWindow: (_, _) => false,
        openVaultsWindow: (_) => false,
      );
      expect(launcher.isRegistered, isTrue);
      // The environment's own answer decides, here "no window".
      expect(launcher.open(), isFalse);

      FileManagerEnvironment.instance.detach();
      expect(launcher.isRegistered, isFalse);
    });
  });
}
