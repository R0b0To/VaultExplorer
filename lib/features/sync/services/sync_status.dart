import 'package:flutter/foundation.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_plan.dart';

/// Why a rule's latest run needs a look. When a run has several reasons, the
/// first of these that applies is the one reported.
enum SyncIssue { failedFiles, deletionsPaused, incompleteScan }

/// One rule whose latest run needs a look: where it is and what went wrong.
/// Gives the banner what it needs to take the user there.
@immutable
class SyncAttentionItem {
  /// The vault that holds the rule.
  final MountedContainer vault;
  final String ruleId;

  /// The synced folder inside [vault], relative to its root ('' = the root).
  final String folderPath;
  final SyncIssue issue;

  /// Files that failed in the latest run (only meaningful for
  /// [SyncIssue.failedFiles]).
  final int failedFiles;

  const SyncAttentionItem({
    required this.vault,
    required this.ruleId,
    required this.folderPath,
    required this.issue,
    this.failedFiles = 0,
  });

  /// The folder's own name; the vault's name for the root.
  String get folderName =>
      folderPath.isEmpty ? vault.displayName : folderPath.split('/').last;

  /// Identifies the rule across runs (what a dismissal is remembered by).
  String get key => '${vault.uri}#$ruleId';

  /// The item for [report], or null when the run needs no attention.
  static SyncAttentionItem? fromReport({
    required MountedContainer vault,
    required String ruleId,
    required String folderPath,
    required SyncRunReport report,
  }) {
    if (!report.needsAttention) return null;
    final issue = report.failed > 0
        ? SyncIssue.failedFiles
        : report.deletionsBlocked
        ? SyncIssue.deletionsPaused
        : SyncIssue.incompleteScan;
    return SyncAttentionItem(
      vault: vault,
      ruleId: ruleId,
      folderPath: folderPath,
      issue: issue,
      failedFiles: report.failed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SyncAttentionItem &&
      other.key == key &&
      other.folderPath == folderPath &&
      other.issue == issue &&
      other.failedFiles == failedFiles;

  @override
  int get hashCode => Object.hash(key, folderPath, issue, failedFiles);
}

/// What the UI (dashboard banner, notification) shows about syncing.
@immutable
class SyncStatus {
  /// A run is transferring or deleting files right now. Runs that find
  /// nothing to do (most live-watch polls) are never reported as running,
  /// so the banner doesn't flash every minute.
  final bool running;

  /// Display name of the folder being synced with (never a file name).
  final String targetLabel;
  final int doneActions;
  final int totalActions;
  final int failedActions;

  /// The rules whose latest run needs a look: files that failed, folders
  /// that couldn't be read, or deletions that were held back as suspicious.
  /// Rules the user has dismissed are left out until they next sync cleanly.
  final List<SyncAttentionItem> attentionItems;

  /// Most recent completed run, if any (used for in-app completion feedback).
  final SyncRunReport? lastCompletedReport;
  final String? lastCompletedTargetLabel;

  const SyncStatus({
    this.running = false,
    this.targetLabel = '',
    this.doneActions = 0,
    this.totalActions = 0,
    this.failedActions = 0,
    this.attentionItems = const [],
    this.lastCompletedReport,
    this.lastCompletedTargetLabel,
  });

  /// How many rules need a look.
  int get attention => attentionItems.length;

  /// 0..1 while [totalActions] is known, else null.
  double? get fraction =>
      totalActions > 0 ? (doneActions / totalActions).clamp(0.0, 1.0) : null;

  SyncStatus copyWith({
    bool? running,
    String? targetLabel,
    int? doneActions,
    int? totalActions,
    int? failedActions,
    List<SyncAttentionItem>? attentionItems,
    SyncRunReport? lastCompletedReport,
    String? lastCompletedTargetLabel,
    bool clearLastCompleted = false,
  }) {
    return SyncStatus(
      running: running ?? this.running,
      targetLabel: targetLabel ?? this.targetLabel,
      doneActions: doneActions ?? this.doneActions,
      totalActions: totalActions ?? this.totalActions,
      failedActions: failedActions ?? this.failedActions,
      attentionItems: attentionItems ?? this.attentionItems,
      lastCompletedReport: clearLastCompleted
          ? null
          : (lastCompletedReport ?? this.lastCompletedReport),
      lastCompletedTargetLabel: clearLastCompleted
          ? null
          : (lastCompletedTargetLabel ?? this.lastCompletedTargetLabel),
    );
  }

  // Value equality, so a ValueNotifier<SyncStatus> only notifies on a real change.
  @override
  bool operator ==(Object other) =>
      other is SyncStatus &&
      other.running == running &&
      other.targetLabel == targetLabel &&
      other.doneActions == doneActions &&
      other.totalActions == totalActions &&
      other.failedActions == failedActions &&
      listEquals(other.attentionItems, attentionItems) &&
      other.lastCompletedReport == lastCompletedReport &&
      other.lastCompletedTargetLabel == lastCompletedTargetLabel;

  @override
  int get hashCode => Object.hash(
    running,
    targetLabel,
    doneActions,
    totalActions,
    failedActions,
    Object.hashAll(attentionItems),
    lastCompletedReport,
    lastCompletedTargetLabel,
  );
}
