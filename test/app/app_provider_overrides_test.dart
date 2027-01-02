import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/app/app_provider_overrides.dart';
import 'package:vaultexplorer/core/providers/vault_folder_picker.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the session lock is wired into the layers below it', () {
    final container = ProviderContainer(overrides: appProviderOverrides());
    addTearDown(container.dispose);

    expect(
      container.read(sessionLockHooksProvider),
      same(container.read(sessionLockControllerProvider)),
    );
    expect(container.read(vaultFolderPickerProvider), isNotNull);
  });
}
