// Lets a lock request ask running transfers to reach a safe boundary first.
//
// A vault must never be unmounted in the middle of a protected write. The lock
// path (`VaultLifecycleApi.lockContainerDetailed`) therefore asks this barrier
// to quiesce transfers touching the container before it unmounts, the same way
// it already stops a recording or cancels a sync. The transfer service
// registers the handler; the lock path knows nothing else about transfers.
//
// Pure Dart on purpose: no Flutter, no provider code here.

class TransferLockBarrier {
  Future<bool> Function(String containerUri)? _handler;

  /// Containers with a lock in progress, counted so that two overlapping lock
  /// requests for one container do not release each other's gate.
  final Map<String, int> _locking = {};

  /// Registered by the transfer service. Only one handler is active; a later
  /// registration replaces an earlier one.
  void setHandler(Future<bool> Function(String containerUri)? handler) {
    _handler = handler;
  }

  bool get hasHandler => _handler != null;

  /// True from the moment a lock of [containerUri] asked transfers to stop
  /// until [release]. A transfer that starts or resumes in that window would
  /// begin writing after the check and be caught by the unmount, so it stops
  /// itself before the first file instead.
  bool isLocking(String containerUri) => (_locking[containerUri] ?? 0) > 0;

  /// The lock of [containerUri] is over (done, refused or failed): transfers
  /// may start again. Pairs with every [quiesce] that registered a handler.
  void release(String containerUri) {
    final n = _locking[containerUri];
    if (n == null) return;
    if (n <= 1) {
      _locking.remove(containerUri);
    } else {
      _locking[containerUri] = n - 1;
    }
  }

  /// Asks transfers using [containerUri] to finish the file they are on, start
  /// no further file and stop, and waits (bounded) until they have.
  ///
  /// True when nothing of theirs is writing any more, or there was nothing to
  /// stop. False when a write is still in flight after the bounded wait: the
  /// caller must then NOT unmount.
  ///
  /// A handler that throws is a bug in the stopping logic, not evidence that a
  /// write is running, and the lock must not become impossible because of it
  /// (for a vault app, a lock that cannot happen is the worse failure): the
  /// failure is swallowed and reported as quiesced. What a write cut off that
  /// way leaves behind is covered by recovery: the entry is not completed, the
  /// partial file is flagged and removed before it is copied again, and the
  /// original of a move is untouched.
  ///
  /// With a handler registered this opens the gate ([isLocking]); the caller
  /// MUST call [release] when the lock attempt is over, whatever its outcome.
  Future<bool> quiesce(String containerUri) async {
    final handler = _handler;
    if (handler == null) return true;
    _locking[containerUri] = (_locking[containerUri] ?? 0) + 1;
    try {
      return await handler(containerUri);
    } catch (_) {
      return true;
    }
  }
}
