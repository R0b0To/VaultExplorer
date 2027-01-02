import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:vaultexplorer/core/providers/app_data_erase_guard.dart';
import 'package:vaultexplorer/core/providers/open_containers_providers.dart';
import 'package:vaultexplorer/core/providers/plaintext_viewer.dart';
import 'package:vaultexplorer/core/providers/vault_folder_picker.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/features/browser/widgets/encrypted_file_prompt.dart' show InMemoryViewer;
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/dashboard/widgets/lock_all_vaults.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_folder_picker_sheet.dart';

/// Hands the lower layers what only the app as a whole can supply. Each of
/// these providers has an inert default, so a new one must be added here.
List<Override> appProviderOverrides() => [
  sessionLockHooksProvider.overrideWith(
    (ref) => ref.watch(sessionLockControllerProvider),
  ),
  openContainersProvider.overrideWith(
    (ref) =>
        ref.watch(vaultDashboardControllerProvider.select((s) => s.mounted)),
  ),
  plaintextViewerProvider.overrideWithValue(
    (bytes, fileName) => InMemoryViewer(bytes: bytes, fileName: fileName),
  ),
  vaultFolderPickerProvider.overrideWithValue(
    ({
      required mountedContainers,
      initialContainer,
      initialPath = '',
      selectorLabel,
    }) => VaultFolderPickerSheet(
      mountedContainers: mountedContainers,
      initialContainer: initialContainer,
      initialPath: initialPath,
      selectorLabel: selectorLabel,
    ),
  ),
  windowContainersProvider.overrideWithValue(() {
    final environment = FileManagerEnvironment.instance;
    final local = environment.primaryLocalContainer();
    return [...environment.mountedContainers(), ?local];
  }),
  appDataErasePreparationProvider.overrideWithValue((context, ref) async {
    await lockAllVaults(
      context,
      ref,
      ref.read(vaultDashboardControllerProvider).mounted,
    );
    return ref.read(vaultDashboardControllerProvider).mounted.isEmpty;
  }),
];
