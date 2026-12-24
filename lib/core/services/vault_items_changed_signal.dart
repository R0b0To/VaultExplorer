import 'package:flutter/foundation.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

/// Announces that vault items were added to a container, for lists that keep
/// their own scan of it. A signal here spares the writer a dependency on the
/// feature that shows them.
class VaultItemsChangedSignal {
  VaultItemsChangedSignal._();

  static int _generation = 0;

  static final ValueNotifier<({MountedContainer container, int generation})?> changed = ValueNotifier(null);

  static void notify(MountedContainer container) {
    changed.value = (container: container, generation: ++_generation);
  }
}
