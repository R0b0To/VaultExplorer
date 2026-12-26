import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

/// The latest container record that was changed somewhere other than the
/// dashboard, announced so the dashboard can take it into its own snapshot
/// (`VaultDashboardController` listens and applies it).
///
/// The file browser can switch a container's auto-lock choice while the person
/// is exposing a folder to other apps (see `resolveExposureLockConflict`). The
/// auto-lock logic reads the dashboard's snapshot, so a change that only went
/// to storage would not take effect until the next full reload. A seam in
/// `core` keeps the browser from importing the dashboard, which the feature
/// boundaries do not allow.
class ContainerRecordUpdates extends Notifier<ContainerRecord?> {
  @override
  ContainerRecord? build() => null;

  /// Announces [record] as the container's current record.
  void publish(ContainerRecord record) => state = record;
}

final containerRecordUpdatesProvider =
    NotifierProvider<ContainerRecordUpdates, ContainerRecord?>(
      ContainerRecordUpdates.new,
    );
