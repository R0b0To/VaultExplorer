import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

/// The containers unlocked from the dashboard. The dashboard owns that list and
/// shared screens cannot import it, so `appProviderOverrides()` supplies it.
final openContainersProvider = Provider<List<MountedContainer>>(
  (ref) => const [],
);

/// Containers that only file manager windows know about, their local storage
/// included. A function because it is read when needed and never watched.
final windowContainersProvider = Provider<List<MountedContainer> Function()>(
  (ref) =>
      () => const [],
);
