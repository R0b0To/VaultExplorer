import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/locking/transfer_lock_barrier.dart';

/// One barrier per app. `FileOperationService` registers the handler that
/// stops running transfers; `VaultLifecycleApi.lockContainerDetailed` asks it
/// before a vault is unmounted.
///
/// Hand-written (not generated) like `syncLockBarrierProvider`.
final transferLockBarrierProvider = Provider<TransferLockBarrier>(
  (ref) => TransferLockBarrier(),
);
