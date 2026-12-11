import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/composite/presentation/composite_create_sheet.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tools/widgets/container_repair_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/container_splitter_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/duplicate_finder_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/hash_verifier_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/header_backup_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/keyfile_passphrase_generator_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/password_interchange/password_interchange_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/storage_analyzer_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_sync_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/veracrypt_volume_tools_screen.dart';

/// Builds the Authenticator's tool view. The authenticator feature depends on
/// tools, so tools cannot import it back: `main()` sets this at start-up.
WidgetBuilder? authenticatorToolViewBuilder;

/// Builds the widget for [toolType] using unified shared dependencies.
Widget buildToolView({
  required ToolType toolType,
  required ValueListenable<List<MountedContainer>> mountedContainers,
  ValueListenable<MountedContainer?>? localStorageContainer,
  ValueChanged<MountedContainer>? onOpenInBrowser,
  VoidCallback? onCompositeCreated,
  Map<String, dynamic>? initialArgs,
  int argsVersion = 0,
}) {
  return switch (toolType) {
    ToolType.keyfileGenerator => KeyfilePassphraseGeneratorScreen(
      mountedContainers: mountedContainers,
    ),
    ToolType.fileEncrypt => SingleFileCryptoSheet(
      mountedContainers: mountedContainers,
    ),
    ToolType.hashVerifier => HashVerifierSheet(
      mountedContainers: mountedContainers,
      localStorageContainer: localStorageContainer,
      initialArgs: initialArgs,
      argsVersion: argsVersion,
    ),
    ToolType.vaultSync => VaultSyncScreen(
      mountedContainers: mountedContainers,
    ),
    ToolType.passwordInterchange => PasswordInterchangeScreen(
      mountedContainers: mountedContainers,
    ),
    ToolType.storageAnalyzer => StorageAnalyzerScreen(
      mountedContainers: mountedContainers,
      localStorageContainer: localStorageContainer,
      onOpenInBrowser: onOpenInBrowser,
      initialArgs: initialArgs,
      argsVersion: argsVersion,
    ),
    ToolType.duplicateFinder => DuplicateFinderScreen(
      mountedContainers: mountedContainers,
    ),
    ToolType.containerSplitter => const ContainerSplitterSheet(),
    ToolType.compositeContainer => CompositeCreateSheet(
      onCreated: onCompositeCreated,
    ),
    ToolType.containerRepair => ContainerRepairSheet(
      mountedContainers: mountedContainers,
    ),
    ToolType.expandVolume => const VeraCryptVolumeToolsScreen(
      tool: VeraCryptVolumeTool.expand,
    ),
    ToolType.addHiddenVolume => const VeraCryptVolumeToolsScreen(
      tool: VeraCryptVolumeTool.addHidden,
    ),
    ToolType.headerBackup => const HeaderBackupSheet(),
    ToolType.authenticator => Builder(
      builder: authenticatorToolViewBuilder!,
    ),
  };
}

/// Pushes [toolType] onto the navigator as a full-screen tool route (used on
/// mobile or when desktop workspace tabs are disabled).
Future<void> pushToolRoute(
  BuildContext context, {
  required ToolType toolType,
  required ValueListenable<List<MountedContainer>> mountedContainers,
  ValueListenable<MountedContainer?>? localStorageContainer,
  ValueChanged<MountedContainer>? onOpenInBrowser,
  VoidCallback? onCompositeCreated,
  Map<String, dynamic>? initialArgs,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => SkinAreaScope(
        area: SkinArea.tools,
        child: buildToolView(
          toolType: toolType,
          mountedContainers: mountedContainers,
          localStorageContainer: localStorageContainer,
          onOpenInBrowser: onOpenInBrowser,
          onCompositeCreated: onCompositeCreated,
          initialArgs: initialArgs,
        ),
      ),
    ),
  );
}
