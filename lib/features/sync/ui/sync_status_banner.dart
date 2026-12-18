import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/sync/services/sync_providers.dart';
import 'package:vaultexplorer/features/sync/services/sync_status.dart';
import 'package:vaultexplorer/features/sync/ui/sync_rule_editor_sheet.dart';

/// Dashboard and browser banner for auto-sync: progress while syncing,
/// completion confirmation when done, and a warning when the latest run of
/// some folder needs a look. Takes no space when there is nothing to say.
///
/// The warning says which folder, offers Review (that folder's Auto-sync
/// settings, which list what went wrong), Retry, and a way to go to the
/// folder or vault ([onOpen]), and can be dismissed. A dismissed warning stays
/// away until that folder next syncs cleanly and fails again.
class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key, this.vault, this.onOpen});

  /// Only warn about this vault's folders (the file manager). Null: every
  /// vault's (the dashboard).
  final MountedContainer? vault;

  /// Takes the user to where the problem is: the vault on the dashboard, the
  /// folder in the file manager. No button when null.
  final void Function(SyncAttentionItem item)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    final l10n = context.l10n;
    final scope = vault;
    final items = scope == null
        ? status.attentionItems
        : [
            for (final item in status.attentionItems)
              if (item.vault.uri == scope.uri) item,
          ];

    Widget? banner;
    if (status.running) {
      final hasActions = status.totalActions > 0 && status.fraction != null;
      banner = InlineBanner(
        hasActions
            ? l10n.autoSyncBannerRunning(
                status.targetLabel,
                status.doneActions,
                status.totalActions,
              )
            : (status.targetLabel.isNotEmpty
                ? l10n.autoSyncBannerRunning(status.targetLabel, 0, 0)
                : l10n.autoSyncNotificationTitle),
        icon: Icons.sync_rounded,
        trailing: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: hasActions ? status.fraction : null,
          ),
        ),
      );
    } else {
      final rep = status.lastCompletedReport;
      if (rep != null && rep.completedCleanly) {
        final text = rep.didWork
            ? l10n.autoSyncReportSummary(
                rep.copied,
                rep.deleted,
                rep.conflictsKeptBoth,
              )
            : l10n.autoSyncLastSynced(
                formatEntryDate(DateTime.now().millisecondsSinceEpoch ~/ 1000),
              );
        banner = InlineBanner(
          text,
          tone: AppBannerTone.success,
          icon: Icons.check_circle_outline_rounded,
        );
      } else if (items.isNotEmpty) {
        banner = _attentionBanner(context, ref, items);
      }
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: banner == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: banner,
                ),
              ),
            ),
    );
  }

  Widget _attentionBanner(
    BuildContext context,
    WidgetRef ref,
    List<SyncAttentionItem> items,
  ) {
    final l10n = context.l10n;
    final single = items.length == 1 ? items.first : null;
    final message = single == null
        ? l10n.autoSyncAttentionMany(items.length)
        : '${l10n.autoSyncAttentionOne(_label(context, single))}\n'
              '${_detail(context, single)}';

    return InlineBanner(
      message,
      tone: AppBannerTone.warning,
      icon: Icons.sync_problem_rounded,
      dismissTooltip: l10n.fileOpsDismissTooltip,
      onDismiss: () =>
          ref.read(syncCoordinatorServiceProvider).dismissAttention(items),
      actions: [
        if (single != null && onOpen != null)
          InlineBannerAction(
            vault == null ? l10n.openAction : l10n.vaultSyncOpenFolderAction,
            () => onOpen!(single),
          ),
        InlineBannerAction(l10n.autoSyncReviewAction, () {
          if (single != null) {
            _review(context, single);
          } else {
            unawaited(_showList(context, ref, items));
          }
        }),
        if (single != null)
          InlineBannerAction(
            l10n.retryButton,
            () => _retry(context, ref, single),
          ),
      ],
    );
  }

  /// Several folders need a look: let the user pick which one to review or retry.
  Future<void> _showList(
    BuildContext context,
    WidgetRef ref,
    List<SyncAttentionItem> items,
  ) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.autoSyncAttentionMany(items.length)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _label(context, item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_detail(context, item)),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: l10n.retryButton,
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      if (context.mounted) _retry(context, ref, item);
                    },
                  ),
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    if (context.mounted) _review(context, item);
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  /// The folder's Auto-sync settings, which show the latest run's problems.
  void _review(BuildContext context, SyncAttentionItem item) {
    unawaited(
      SyncRuleEditorSheet.show(
        context,
        vault: item.vault,
        folderPath: item.folderPath,
        folderName: item.folderName,
      ),
    );
  }

  void _retry(BuildContext context, WidgetRef ref, SyncAttentionItem item) {
    final started = ref
        .read(syncCoordinatorServiceProvider)
        .syncNow(item.vault, item.ruleId);
    if (!started) {
      showAppSnackBar(
        context,
        message: context.l10n.autoSyncUnavailable,
        tone: AppBannerTone.warning,
      );
    }
  }

  /// The folder, with its vault's name where the banner spans several vaults.
  String _label(BuildContext context, SyncAttentionItem item) {
    final withVault = vault == null;
    if (item.folderPath.isEmpty) {
      return withVault ? item.vault.displayName : context.l10n.rootFolderLabel;
    }
    return withVault
        ? '${item.folderName} · ${item.vault.displayName}'
        : item.folderName;
  }

  String _detail(BuildContext context, SyncAttentionItem item) {
    final l10n = context.l10n;
    return switch (item.issue) {
      SyncIssue.failedFiles => l10n.autoSyncReportFailed(item.failedFiles),
      SyncIssue.deletionsPaused => l10n.autoSyncReportDeletionsPaused,
      SyncIssue.incompleteScan => l10n.autoSyncReportIncomplete,
    };
  }
}
