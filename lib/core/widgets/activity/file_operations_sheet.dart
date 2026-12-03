import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_empty_state.dart';
import 'package:vaultexplorer/core/widgets/activity/transfer_files_view.dart';
import 'package:vaultexplorer/data/models/file_operation.dart';

class FileOperationsSheet extends ConsumerWidget {
  const FileOperationsSheet({super.key});

  /// True while the sheet is on screen. [AppBarTransferButton] watches this
  /// to pause its auto-hide linger timer — otherwise a finished transfer
  /// could clear itself out from under the person while they're actively
  /// looking at "Recent transfers".
  static final isOpenNotifier = ValueNotifier<bool>(false);

  static void show(BuildContext context) {
    isOpenNotifier.value = true;
    showAdaptiveSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FileOperationsSheet(),
    ).whenComplete(() => isOpenNotifier.value = false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final svc = ref.read(fileOperationServiceProvider);

    return AdaptiveDraggableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.25,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListenableBuilder(
          listenable: svc,
          builder: (context, _) {
            final ops = svc.operations.reversed
                .toList();
            final mirrorPushCount = svc.mirrorPushActiveCount;
            final hasMirrorPush = mirrorPushCount > 0 && svc.activeCount == 0;
            final hasActive = svc.activeCount > 0 || hasMirrorPush;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: AppIconSize.standard,
                        color: cs.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                        child: Text(
                          hasActive
                              ? context.l10n.fileOpsTransfersInProgressTitle
                              : context.l10n.fileOpsRecentTransfersTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!hasActive)
                        Flexible(
                          child: TextButton(
                            onPressed: () {
                              svc.clearFinished();
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              context.l10n.clearAllButton,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                            ),
                          ),
                        ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // ── Operation list ───────────────────────────────────────────
                Expanded(
                  child: ops.isEmpty && !hasMirrorPush
                      ? const _EmptyState()
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: ops.length + (hasMirrorPush ? 1 : 0),
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 20),
                          itemBuilder: (_, i) {
                            if (hasMirrorPush && i == 0) {
                              return const _MirrorActivityRow();
                            }
                            final opIndex = i - (hasMirrorPush ? 1 : 0);
                            return _OperationRow(op: ops[opIndex]);
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MirrorActivityRow extends StatelessWidget {
  const _MirrorActivityRow();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 4,
        vertical: AppSpacing.md - 2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: cs.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Text(
              context.l10n.mirrorSyncActivityLabel,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.cloud_upload_outlined, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: Icons.check_circle_outline_rounded,
    title: context.l10n.fileOpsNoRecentTransfersMessage,
    message: context.l10n.fileOpsNoRecentTransfersSubtitle,
  );
}

// ── Single operation row ──────────────────────────────────────────────────────

class _OperationRow extends ConsumerWidget {
  final FileOperation op;
  const _OperationRow({required this.op});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListenableBuilder(
      listenable: op,
      builder: (context, _) {
        final svc = ref.read(fileOperationServiceProvider);
        final cs = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final semantic = context.semanticColors;

        final isActive =
            op.status == FileOperationStatus.pending ||
            op.status == FileOperationStatus.running;
        // A hard failure (nothing salvageable) is visually distinct from a
        // batch that finished with some items skipped/failed but the rest
        // succeeded -- the latter uses the app's amber "warning" token
        // instead of red, so partial success doesn't read as total failure.
        final isError =
            op.status == FileOperationStatus.failed ||
            op.status == FileOperationStatus.diskFull;
        final isWarning = op.status == FileOperationStatus.completedWithErrors;
        final isDone = op.status == FileOperationStatus.completed;
        final isCancelled = op.status == FileOperationStatus.cancelled;
        final isInterrupted = op.status == FileOperationStatus.interrupted;

        final statusColor = isError
            ? cs.error
            : (isWarning || isInterrupted)
            ? semantic.warning
            : isDone
            ? cs.primary
            : isCancelled
            ? cs.onSurfaceVariant
            : cs.onSurface;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 4,
            vertical: AppSpacing.md - 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top row: icon + title + cancel ────────────────────────────
              Row(
                children: [
                  _StatusIcon(op: op, cs: cs, semantic: semantic),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          op.shortSummary,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _routeLabel(context, op),
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: AppIconSize.small,
                        color: cs.onSurfaceVariant,
                      ),
                      tooltip: context.l10n.fileOpsCancelTooltip,
                      onPressed: op.requestCancel,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    )
                  else
                    // Finished rows can be dismissed individually rather
                    // than only in bulk via "Clear all" -- mirrors the
                    // active row's close button so the tap target doesn't
                    // shift between states.
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: AppIconSize.small,
                        color: cs.onSurfaceVariant,
                      ),
                      tooltip: context.l10n.fileOpsDismissTooltip,
                      onPressed: () async {
                        // A transfer that can still be resumed is only given
                        // up on purpose: dismissing it deletes its record.
                        if (!await confirmDiscardTransfer(context, op)) return;
                        if (!context.mounted) return;
                        svc.dismiss(op.id);
                      },
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm + 2),

              // ── Progress bar ───────────────────────────────────────────────
              if (isActive) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm / 4),
                  child: TweenAnimationBuilder<double>(
                    duration: AppMotion.medium1,
                    curve: AppMotion.standard,
                    tween: Tween(end: op.progressFraction ?? 0),
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: op.progressFraction == null ? null : value,
                      minHeight: 3,
                      backgroundColor: cs.surfaceContainerHighest,
                      color: cs.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        op.currentActivity.isNotEmpty
                            ? op.currentActivity
                            : op.shortSummary,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (op.totalBytes > 0) ...[
                      if (op.bytesPerSecond != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          context.l10n.fileOpsSpeedLabel(
                            formatBytes(op.bytesPerSecond!.round()),
                          ),
                          style: textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (op.estimatedTimeRemaining != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.fileOpsEtaLabel(
                            formatDuration(op.estimatedTimeRemaining!),
                          ),
                          style: textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ],

              // ── Completion summary ─────────────────────────────────────────
              if (!isActive && !isCancelled) ...[
                if (isError && op.errorSummary != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: AppIconSize.inline,
                        color: cs.error,
                      ),
                      const SizedBox(width: AppSpacing.xs + 2),
                      Expanded(
                        child: Text(
                          op.errorSummary!,
                          style: textTheme.bodySmall?.copyWith(color: cs.error),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ] else if (isInterrupted ||
                    op.skipCount > 0 ||
                    op.failCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    op.completionSummary,
                    style: textTheme.bodySmall?.copyWith(
                      color: isWarning ? semantic.warning : cs.onSurfaceVariant,
                      fontWeight: isWarning ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ],

              if (isCancelled) ...[
                const SizedBox(height: 4),
                Text(
                  context.l10n.fileOpsCancelledStatusLabel,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],

              // ── Why it stopped, and the Resume / Retry button ─────────────
              if (!isActive) TransferRecoveryBar(op: op),

              // ── Per-file detail (expandable) ────────
              // A copy or move has a manifest with every file in it; the
              // other operations only have their selected items.
              if (op.manifest != null)
                TransferFilesDetail(op: op)
              else if (!isActive && (op.items.length > 1 || op.failCount > 0))
                _BatchItemsDetail(op: op, cs: cs, textTheme: textTheme),
            ],
          ),
        );
      },
    );
  }

  /// Always names the destination *vault*, not just the folder within it —
  /// with several vaults mountable at once, "Root" or a bare subfolder path
  /// on its own doesn't say which one the files actually landed in.
  String _routeLabel(BuildContext context, FileOperation op) {
    // The folder inside a locked vault is a name from inside it: only the
    // vaults are named until it is unlocked again.
    if (op.namesHidden) {
      return op.sourceDisplayName != op.destDisplayName
          ? '${op.sourceDisplayName} → ${op.destDisplayName}'
          : '→ ${op.destDisplayName}';
    }
    if (op.isDelete) {
      return op.destDirPath.isEmpty
          ? op.destDisplayName
          : '${op.destDisplayName} › ${op.destDirPath}';
    }
    if (op.isCrossContainer) {
      final destPath = op.destDirPath.isEmpty
          ? op.destDisplayName
          : '${op.destDisplayName} › ${op.destDirPath}';
      return '${op.sourceDisplayName} → $destPath';
    }
    final dest = op.destDirPath.isEmpty
        ? op.destDisplayName
        : '${op.destDisplayName} › ${op.destDirPath}';
    return '→ $dest';
  }
}

// ── Status icon ───────────────────────────────────────────────────────────────

class _StatusIcon extends StatelessWidget {
  final FileOperation op;
  final ColorScheme cs;
  final AppSemanticColors semantic;
  const _StatusIcon({required this.op, required this.cs, required this.semantic});

  @override
  Widget build(BuildContext context) {
    // AnimatedSwitcher softens the pending/running -> resolved-status jump
    // (spinner to check/warning/error icon) that previously snapped
    // instantly, matching the motion language (AppMotion) used elsewhere
    // in the app for state transitions.
    return AnimatedSwitcher(
      duration: AppMotion.short2,
      switchInCurve: AppMotion.standard,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: SizedBox(
        key: ValueKey(op.status),
        width: AppIconSize.small,
        height: AppIconSize.small,
        child: _iconFor(context),
      ),
    );
  }

  Widget _iconFor(BuildContext context) {
    switch (op.status) {
      case FileOperationStatus.pending:
      case FileOperationStatus.running:
        return CircularProgressIndicator(
          strokeWidth: 2,
          value: op.progressFraction,
          color: cs.primary,
          backgroundColor: cs.surfaceContainerHighest,
        );
      case FileOperationStatus.completed:
        return Icon(Icons.check_circle_rounded, size: AppIconSize.small, color: cs.primary);
      case FileOperationStatus.completedWithErrors:
        return Icon(Icons.warning_amber_rounded, size: AppIconSize.small, color: semantic.warning);
      case FileOperationStatus.interrupted:
        return Icon(Icons.pause_circle_outline_rounded, size: AppIconSize.small, color: semantic.warning);
      case FileOperationStatus.failed:
      case FileOperationStatus.diskFull:
        return Icon(Icons.error_outline_rounded, size: AppIconSize.small, color: cs.error);
      case FileOperationStatus.cancelled:
        return Icon(
          Icons.cancel_outlined,
          size: AppIconSize.small,
          color: cs.onSurfaceVariant,
        );
    }
  }
}

// ── Batch items detail ────────────────────────────────────────────────────────

class _BatchItemsDetail extends StatelessWidget {
  final FileOperation op;
  final ColorScheme cs;
  final TextTheme textTheme;
  const _BatchItemsDetail({
    required this.op,
    required this.cs,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    final hasErrors = op.failCount > 0;

    // Collapsed by default when everything succeeded (the summary line
    // above already covers that case) -- expanded automatically when
    // there are failures, since that's exactly what the person opened
    // this row to look at.
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: hasErrors,
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        iconColor: hasErrors ? cs.error : cs.onSurfaceVariant,
        collapsedIconColor: hasErrors ? cs.error : cs.onSurfaceVariant,
        // The success case stays generic ("Show details") rather than
        // repeating the item count -- the row's title above it already
        // says e.g. "Imported 4 items", so echoing "4 items" again here
        // was pure repetition. The failure case still states its own
        // count since that number (failures) is new information, not a
        // repeat of the title.
        title: Text(
          hasErrors
              ? context.l10n.fileOpsItemsFailedLabel(op.failCount)
              : context.l10n.fileOpsShowDetailsLabel(op.itemStatuses.length),
          style: textTheme.bodySmall?.copyWith(
            color: hasErrors ? cs.error : cs.onSurfaceVariant,
            fontWeight: hasErrors ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildItemList(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildItemList(BuildContext context) {
    // Sort so failures are at the top
    final sorted = List<FileItemStatus>.from(op.itemStatuses)
      ..sort((a, b) {
        if (a.result == FileItemResult.failed && b.result != FileItemResult.failed) return -1;
        if (a.result != FileItemResult.failed && b.result == FileItemResult.failed) return 1;
        return 0;
      });

    final displayCount = sorted.length > 50 ? 50 : sorted.length;
    final toDisplay = sorted.take(displayCount);

    final widgets = toDisplay.map((s) {
      final isFailed = s.result == FileItemResult.failed;
      final itemColor = isFailed ? cs.error : cs.onSurfaceVariant;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                isFailed ? Icons.close_rounded : Icons.subdirectory_arrow_right_rounded,
                size: AppIconSize.inline - 2,
                color: itemColor,
              ),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: Text(
                s.item.name + (s.errorMessage != null ? ' — ${s.errorMessage}' : ''),
                style: textTheme.bodySmall?.copyWith(
                  color: itemColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }).toList();

    if (sorted.length > displayCount) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4, top: 2),
          child: Text(
            context.l10n.fileOpsMoreItemsLabel(sorted.length - displayCount),
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
