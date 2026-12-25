import 'package:flutter/foundation.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

/// Announces that the app wrote or removed vault items, for lists that keep
/// their own scan of them. A signal here spares the writer a dependency on the
/// feature that shows them.
class VaultItemsChangedSignal {
  VaultItemsChangedSignal._();

  static int _generation = 0;

  static final ValueNotifier<({MountedContainer container, List<String>? paths, int generation})?> changed =
      ValueNotifier(null);

  /// [paths] are the item files written, renamed (old and new) or deleted.
  /// Without them, anything in the container may have changed.
  static void notify(MountedContainer container, {List<String>? paths}) {
    changed.value = (container: container, paths: paths, generation: ++_generation);
  }
}
