import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

/// Builds a picker that lets the user browse [mountedContainers] and select a
/// folder, popping with a `CryptoDestination` or `null` if cancelled.
typedef VaultFolderPickerBuilder = Widget Function({
  required List<MountedContainer> mountedContainers,
  MountedContainer? initialContainer,
  String initialPath,
  String Function(BuildContext context)? selectorLabel,
});

/// The tools feature's folder picker, supplied by `appProviderOverrides()` so
/// other features can open it without importing `features/tools`. Null only
/// where nothing supplies it.
final vaultFolderPickerProvider = Provider<VaultFolderPickerBuilder?>(
  (ref) => null,
);
