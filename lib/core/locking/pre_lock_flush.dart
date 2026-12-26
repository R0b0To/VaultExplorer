import 'package:vaultexplorer/core/api/vault_engine_types.dart';

/// Writes that are buffered outside a vault and must reach it while it is still
/// mounted. The services that buffer live in `data/`; each registers here when
/// it starts holding something, and `VaultLifecycleApi` runs them all before it
/// locks.
abstract final class PreLockFlush {
  static final Map<String, Future<void> Function(String uri)> _tasks = {};

  /// Registering a [name] again replaces its task.
  static void register(String name, Future<void> Function(String uri) task) {
    _tasks[name] = task;
  }

  /// Runs every task for the container at [uri]. Never throws, and gives each
  /// one a bounded time so that none can hold a lock up.
  static Future<void> run(String uri) async {
    for (final MapEntry(:key, :value) in _tasks.entries.toList()) {
      try {
        await value(uri).timeout(const Duration(seconds: 3));
      } catch (e) {
        logSwallowed('lockContainer/$key', e, expected: true);
      }
    }
  }
}
