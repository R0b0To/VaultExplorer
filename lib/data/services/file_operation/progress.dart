part of '../file_operation_service.dart';

/// Telling the notification and open views what changed.
extension _ProgressReporting on FileOperationService {
  void _publishVolumeContentChanged(FileOperation op, int volId) {
    final change = VolumeContentChange(volId: volId, opId: op.id);
    _volumeContentChanged.notify(change);
    if (volId == op.destVolId && !op.isDelete) {
      final refreshes = change._refreshes;
      final settled = refreshes.isEmpty
          ? Future<void>.value()
          : Future.wait<void>(refreshes).then((_) {});
      if (_dismissWhenRefreshed.remove(op.id)) {
        unawaited(settled.whenComplete(() => dismiss(op.id)));
      } else {
        _destRefreshSettled[op.id] = settled;
      }
    }
  }

  /// A copy or move has stopped (finished, failed or cancelled). It changed the
  /// destination volume and, for a move, the volume the entries were taken
  /// from, so a view of either (typically another tab, whose folder is neither
  /// the destination nor on screen) learns its listing is out of date.
  ///
  /// Published whatever the outcome: a move that stopped part-way has still
  /// taken some entries out of the source folder.
  ///
  /// The destination goes first. A view that started the operation skips the
  /// first notification of its own operation (see `_ownedOpIds` in
  /// DirectoryContentView), and the view that starts a paste shows the
  /// destination volume.
  void _publishTransferContentChanged(
    FileOperation op, {
    required int sourceVolId,
    required int destVolId,
  }) {
    _publishVolumeContentChanged(op, destVolId);
    if (op.isCut && sourceVolId != destVolId) {
      _publishVolumeContentChanged(op, sourceVolId);
    }
  }

  /// [interruptible] batches (copy / move) do not make a lock request wait or
  /// fail: the lock stops the transfer at a safe boundary instead (see
  /// [_quiesceForLock]). Every other kind of batch still blocks locking.
  void _beginBatches(Iterable<int> volIds, {bool interruptible = false}) {
    for (final volId in volIds.toSet()) {
      _engineEvents.beginBatch(volId, interruptible: interruptible);
    }
  }

  void _endBatches(Iterable<int> volIds, {bool interruptible = false}) {
    for (final volId in volIds.toSet()) {
      _engineEvents.endBatch(volId, interruptible: interruptible);
    }
  }

  void _bindOperationListener(FileOperation op) {
    void onOpChanged() {
      _syncNotificationProgress();
    }

    op.addListener(onOpChanged);
    _opListeners[op] = onOpChanged;
  }

  void _unbindOperationListener(FileOperation op) {
    final listener = _opListeners.remove(op);
    if (listener != null) {
      op.removeListener(listener);
    }
  }

  double? _calculateAggregateProgress() {
    final active = activeOperations;
    if (active.isEmpty) return 1.0;

    int totalBytes = 0;
    int transferredBytes = 0;
    bool hasByteTracked = false;

    for (final op in active) {
      if (op.totalBytes > 0) {
        hasByteTracked = true;
        totalBytes += op.totalBytes;
        transferredBytes += op.transferredBytes;
      }
    }

    if (hasByteTracked && totalBytes > 0) {
      return (transferredBytes / totalBytes).clamp(0.0, 1.0);
    }

    final fractions = active.map((op) => op.progressFraction).toList();
    if (fractions.every((f) => f == null)) return null;

    double sum = 0;
    int count = 0;
    for (final f in fractions) {
      if (f != null) {
        sum += f;
        count++;
      }
    }
    return count > 0 ? (sum / active.length).clamp(0.0, 1.0) : null;
  }

  void _syncNotificationProgress() {
    final active = activeOperations;
    if (active.isEmpty) {
      _notificationThrottleTimer?.cancel();
      _notificationThrottleTimer = null;
      _lastNotificationPushTime = null;
      unawaited(
        _lifecycleApi.updateBackgroundServiceProgress(hasActive: false),
      );
      return;
    }

    final now = DateTime.now();
    final lastPush = _lastNotificationPushTime;
    final timeSinceLastPush = lastPush == null
        ? const Duration(seconds: 1)
        : now.difference(lastPush);

    if (timeSinceLastPush < FileOperationService._kNotificationThrottleDuration) {
      if (_notificationThrottleTimer == null) {
        final remaining = FileOperationService._kNotificationThrottleDuration - timeSinceLastPush;
        _notificationThrottleTimer = Timer(remaining, () {
          _notificationThrottleTimer = null;
          _pushNotificationProgress();
        });
      }
      return;
    }

    _notificationThrottleTimer?.cancel();
    _notificationThrottleTimer = null;
    _pushNotificationProgress();
  }

  void _pushNotificationProgress() {
    final active = activeOperations;
    if (active.isEmpty) {
      _lastNotificationPushTime = null;
      unawaited(
        _lifecycleApi.updateBackgroundServiceProgress(hasActive: false),
      );
      return;
    }

    _lastNotificationPushTime = DateTime.now();

    final fraction = _calculateAggregateProgress();
    final progress = fraction != null
        ? (fraction * 1000).round().clamp(0, 1000)
        : null;
    final indeterminate = fraction == null;

    String title;
    String text;

    if (active.length == 1) {
      final op = active.first;
      title = op.shortSummary;

      final parts = <String>[];
      if (op.currentActivity.isNotEmpty &&
          op.currentActivity != op.shortSummary) {
        parts.add(op.currentActivity);
      }
      if (op.totalBytes > 0) {
        parts.add(
          '${formatBytes(op.transferredBytes)} / ${formatBytes(op.totalBytes)}',
        );
        if (op.bytesPerSecond != null && op.bytesPerSecond! > 0) {
          parts.add(
            op.l10n.fileOpsSpeedLabel(formatBytes(op.bytesPerSecond!.round())),
          );
        }
        if (op.estimatedTimeRemaining != null) {
          parts.add(
            op.l10n.fileOpsEtaLabel(formatDuration(op.estimatedTimeRemaining!)),
          );
        }
      } else if (op.isDelete && op.removedCount > 0) {
        parts.add(op.l10n.fileOpDeletedSoFar(op.removedCount));
      } else if ((op.isImport || op.isArchiveExtract) && op.totalCount > 0) {
        parts.add('${op.doneCount} / ${op.totalCount}');
      }
      text = parts.isNotEmpty ? parts.join(' · ') : op.shortSummary;
    } else {
      final l10n = active.first.l10n;
      title = l10n.fileOpsTransfersInProgressTitle;

      final parts = <String>[];
      parts.add(l10n.multiOpLabel(active.length));
      int totalBytes = 0;
      int transferredBytes = 0;
      for (final op in active) {
        if (op.totalBytes > 0) {
          totalBytes += op.totalBytes;
          transferredBytes += op.transferredBytes;
        }
      }
      if (totalBytes > 0) {
        parts.add(
          '${formatBytes(transferredBytes)} / ${formatBytes(totalBytes)}',
        );
      }
      text = parts.join(' · ');
    }

    unawaited(
      _lifecycleApi.updateBackgroundServiceProgress(
        hasActive: true,
        title: title,
        text: text,
        progress: progress,
        max: 1000,
        indeterminate: indeterminate,
      ),
    );
  }
}
