// Per-file reporting and the Resume / Retry control for copies and moves.
//
// Everything shown here is read from the operation's transfer manifest, the
// same record that drives retrying and the encrypted journal, so what the
// person sees is exactly what a retry will and will not do.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/picked_folder_container.dart';
import 'package:vaultexplorer/core/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart'
    show AppBannerTone;
import 'package:vaultexplorer/data/models/file_operation.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/transfer/transfer_manifest.dart';
import 'package:vaultexplorer/features/browser/export_to_device.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

/// Most rows drawn for one transfer. A folder can hold tens of thousands of
/// files; the list shows the ones that need attention first and counts the
/// rest.
const int kTransferFileRowCap = 200;

/// The words for why a file failed. Only the stable code is ever shown: the
/// free-text detail a provider reported can contain a path.
String transferFailureText(AppLocalizations l10n, TransferFailureReason? why) {
  switch (why) {
    case TransferFailureReason.sourceMissing:
      return l10n.transferReasonSourceMissing;
    case TransferFailureReason.unreadableSource:
      return l10n.transferReasonUnreadableSource;
    case TransferFailureReason.copyFailed:
      return l10n.transferReasonCopyFailed;
    case TransferFailureReason.destinationWriteFailed:
      return l10n.transferReasonDestinationWrite;
    case TransferFailureReason.diskFull:
      return l10n.transferReasonDiskFull;
    case TransferFailureReason.parentFolderFailed:
      return l10n.transferReasonParentFolder;
    case TransferFailureReason.moveFailed:
      return l10n.transferReasonMoveFailed;
    case TransferFailureReason.sourceChanged:
      return l10n.transferReasonSourceChanged;
    case TransferFailureReason.accessDenied:
      return l10n.transferReasonAccessDenied;
    case TransferFailureReason.deleteFailed:
      return l10n.fileOpDeleteFailed;
    case TransferFailureReason.invalidName:
      return l10n.transferReasonInvalidName;
    case TransferFailureReason.unexpected:
    case null:
      return l10n.transferReasonUnexpected;
  }
}

/// The container mounted right now at [uri], or null while it is locked, not
/// connected or unknown. (Native volume ids are recycled on every unlock, so
/// an operation that outlived a lock is matched by uri.) A document-tree uri
/// that is not a registered storage location (a folder picked for an export)
/// is opened as itself when [displayName] is given: whether the grant for it
/// still exists is found out when the transfer resumes.
MountedContainer? findContainerByUri(
  WidgetRef ref,
  String uri, {
  String? displayName,
}) {
  for (final c in ref.read(vaultDashboardControllerProvider).mounted) {
    if (c.uri == uri) return c;
  }
  final env = FileManagerEnvironment.instance;
  for (final c in env.mountedContainers()) {
    if (c.uri == uri) return c;
  }
  final primary = env.primaryLocalContainer();
  if (primary != null && primary.uri == uri) return primary;
  for (final loc in ref.read(externalStorageLocationsProvider)) {
    if (loc.resolvedUri == uri) {
      return buildExternalStorageContainer(
        rootPath: loc.resolvedUri,
        displayName: loc.displayName,
        volId: loc.volId,
      );
    }
  }
  if (displayName != null && uri.startsWith('content://')) {
    return containerForPickedFolder(treeUri: uri, displayName: displayName);
  }
  return null;
}

/// Resumes [op]. A destination folder that can no longer be opened (its
/// access was lost) is picked again first; the transfer carries on there only
/// if the new folder holds the files already copied.
Future<void> resumeTransfer(
  BuildContext context,
  WidgetRef ref,
  FileOperation op,
  MountedContainer source,
  MountedContainer dest,
) async {
  final service = ref.read(fileOperationServiceProvider);
  final l10n = context.l10n;
  if (op.isDelete || !dest.isSafStorage) {
    service.resume(op, source: source, dest: dest);
    return;
  }
  final listing = await ref
      .read(vaultFileIoApiProvider)
      .listDirectory(dest, '');
  if (listing != null) {
    service.resume(op, source: source, dest: dest);
    return;
  }
  if (!context.mounted) return;
  final again = await showAppConfirmDialog(
    context,
    title: l10n.transferPickFolderAgain,
    message: l10n.transferFolderAccessLost(op.destDisplayName),
    confirmLabel: l10n.autoSyncChooseFolder,
  );
  if (!again || !context.mounted) return;
  final picked = await pickFolderContainer(ref);
  if (picked == null || !context.mounted) return;
  if (!await service.destinationHoldsCopiedFiles(op, source, picked)) {
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      message: l10n.transferFolderNotSame,
      tone: AppBannerTone.error,
    );
    return;
  }
  service.resume(op, source: source, dest: picked, retargetDestination: true);
}

/// Why a stopped or partly failed transfer stopped, what happened to the
/// originals, and the button that does the rest.
class TransferRecoveryBar extends ConsumerWidget {
  const TransferRecoveryBar({super.key, required this.op});

  final FileOperation op;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = op.manifest;
    if (m == null ||
        !(op.isTransfer ||
            op.isDelete ||
            op.isImport ||
            op.isArchiveCreate ||
            op.isArchiveExtract)) {
      return const SizedBox.shrink();
    }
    final stopped =
        op.status == FileOperationStatus.interrupted ||
        op.status == FileOperationStatus.diskFull;
    if (op.isImport) return _importRecordHint(context, op, m, stopped);
    if (op.isArchiveCreate || op.isArchiveExtract) {
      return _archiveRecordHint(context, ref, op, m, stopped);
    }
    if (!stopped && !op.canResume) return const SizedBox.shrink();

    // Rebuilds when a vault is unlocked or locked, which is what turns the
    // hint into the button and back.
    ref.watch(vaultDashboardControllerProvider.select((s) => s.mounted));

    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final reason = op.stopReasonText;
    // A disk-full stop already has its message in the row's error line.
    final errorShownByRow =
        op.status == FileOperationStatus.diskFull &&
        op.errorSummary != null &&
        op.errorSummary == reason;
    final source = op.sourceUri == null
        ? null
        : findContainerByUri(ref, op.sourceUri!);
    final dest = op.destUri == null
        ? null
        : findContainerByUri(
            ref,
            op.destUri!,
            displayName: op.destDisplayName,
          );
    final canRun = op.canResume && !op.isRunning;
    final ready = canRun && source != null && dest != null;
    final waitingFor = !canRun
        ? null
        : source == null
        ? op.sourceDisplayName
        : dest == null
        ? op.destDisplayName
        : null;
    // A vault is waited for until it is unlocked; plain storage (an SD card,
    // a USB drive) until it is connected again.
    final waitingForVault = !canRun
        ? false
        : source == null
        ? m.source.isVault
        : dest == null
        ? m.destination.isVault
        : false;
    final label = op.status == FileOperationStatus.completedWithErrors
        ? l10n.transferRetryFailedButton
        : l10n.transferResumeButton;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reason != null && stopped && !errorShownByRow)
            Text(
              reason,
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          // Nothing is removed from the source of a move until every file has
          // been copied; say so while that is still the case.
          if (m.isMove && m.hasUnfinishedWork)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                l10n.transferOriginalsKept,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          if (canRun)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: ready
                  ? FilledButton.tonalIcon(
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(label),
                      onPressed: () =>
                          resumeTransfer(context, ref, op, source, dest),
                    )
                  : Text(
                      waitingForVault
                          ? l10n.transferUnlockToResume(waitingFor ?? '')
                          : l10n.transferStorageUnavailable(waitingFor ?? ''),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

/// An archive that was being created or extracted when the app stopped cannot
/// be picked up again (a compression stream has no resume point, and the
/// opened archive with its passphrase is not kept). The note says so, and for a
/// created archive offers to remove what may be left half-written.
Widget _archiveRecordHint(
  BuildContext context,
  WidgetRef ref,
  FileOperation op,
  TransferManifest m,
  bool stopped,
) {
  if (op.isRunning || !m.hasUnfinishedWork) return const SizedBox.shrink();
  final l10n = context.l10n;
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;
  final reason = op.stopReasonText;
  final dest = op.isArchiveCreate
      ? findContainerByUri(
          ref,
          m.destination.uri,
          displayName: m.destination.displayName,
        )
      : null;
  return Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reason != null && stopped)
          Text(
            reason,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            op.isArchiveCreate
                ? l10n.transferArchiveRestart
                : l10n.transferExtractRestart,
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        if (dest != null)
          TextButton(
            onPressed: () async {
              final confirmed = await showAppConfirmDialog(
                context,
                title: l10n.transferArchiveRemovePartial,
                message: l10n.transferArchiveRemoveConfirm,
                confirmLabel: l10n.transferArchiveRemovePartial,
                isDestructive: true,
              );
              if (!confirmed) return;
              await ref
                  .read(fileOperationServiceProvider)
                  .removePartialArchive(op, dest);
            },
            child: Text(l10n.transferArchiveRemovePartial),
          ),
      ],
    ),
  );
}

/// An import cannot be resumed (the files it was reading are picked again), so
/// its record says what was and was not imported and what to do about it.
Widget _importRecordHint(
  BuildContext context,
  FileOperation op,
  TransferManifest m,
  bool stopped,
) {
  if (op.isRunning || !m.hasUnfinishedWork) return const SizedBox.shrink();
  final l10n = context.l10n;
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;
  final reason = op.stopReasonText;
  return Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reason != null && stopped)
          Text(
            reason,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            l10n.transferImportPickAgain,
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The files of a copy or move, each with its own state: failed ones first
/// (with the reason), then the one in flight, then the waiting ones, then
/// those already done.
class TransferFilesDetail extends StatelessWidget {
  const TransferFilesDetail({super.key, required this.op});

  final FileOperation op;

  @override
  Widget build(BuildContext context) {
    final m = op.manifest;
    if (m == null || (m.totalFiles == 0 && m.failedFiles == 0)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semantic = context.semanticColors;
    final hasFailures = m.failedFiles > 0;
    final accent = hasFailures ? cs.error : cs.onSurfaceVariant;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        // What a person opens a transfer row for is the files that did not
        // make it; expand straight to them.
        initiallyExpanded: hasFailures && !op.namesHidden,
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        iconColor: accent,
        collapsedIconColor: accent,
        title: Text(
          l10n.transferFilesSummary(
            m.completedFiles,
            m.failedFiles,
            m.pendingFiles + m.runningFiles,
          ),
          style: textTheme.bodySmall?.copyWith(
            color: accent,
            fontWeight: hasFailures ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: op.namesHidden
                ? Text(
                    l10n.transferNamesHidden(op.lockedEndpointName ?? ''),
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : _FileRows(op: op, manifest: m, semantic: semantic),
          ),
        ],
      ),
    );
  }
}

class _FileRows extends StatelessWidget {
  const _FileRows({
    required this.op,
    required this.manifest,
    required this.semantic,
  });

  final FileOperation op;
  final TransferManifest manifest;
  final AppSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // One pass over the manifest. Each state keeps at most the cap, so a
    // transfer of a hundred thousand files costs a scan, not a hundred
    // thousand widgets.
    final failed = <_Row>[];
    final running = <_Row>[];
    final pending = <_Row>[];
    final completed = <_Row>[];
    var shown = 0;
    var total = 0;
    for (final item in manifest.items) {
      if (item.skipped) continue;
      for (final e in item.entries) {
        // Folders are structure, not files, unless one failed (a folder that
        // could not be read or created is exactly what needs attention).
        if (!e.isFile && e.state != TransferEntryState.failed) continue;
        total++;
        final bucket = switch (e.state) {
          TransferEntryState.failed => failed,
          TransferEntryState.running => running,
          TransferEntryState.pending => pending,
          TransferEntryState.completed => completed,
        };
        if (bucket.length < kTransferFileRowCap) {
          bucket.add(_Row(item, e));
        }
      }
    }

    final rows = <_Row>[];
    for (final bucket in [failed, running, pending, completed]) {
      for (final r in bucket) {
        if (shown >= kTransferFileRowCap) break;
        rows.add(r);
        shown++;
      }
    }

    final children = <Widget>[];
    for (final r in rows) {
      children.add(_fileRow(context, r, cs, textTheme, l10n));
    }
    // Items whose source could not be removed after a successful copy: the
    // files are at the destination, the original is still where it was.
    for (final item in manifest.items) {
      if (!item.sourceRemovalFailed) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: AppIconSize.inline - 2,
                color: semantic.warning,
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  '${_baseName(item.sourcePath)} — '
                  '${l10n.transferOriginalNotRemoved}',
                  style: textTheme.bodySmall?.copyWith(color: semantic.warning),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (total > shown) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4, top: 2),
          child: Text(
            l10n.fileOpsMoreItemsLabel(total - shown),
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _fileRow(
    BuildContext context,
    _Row r,
    ColorScheme cs,
    TextTheme textTheme,
    AppLocalizations l10n,
  ) {
    final e = r.entry;
    final (IconData icon, Color color, String stateLabel) = switch (e.state) {
      TransferEntryState.completed => (
        Icons.check_rounded,
        cs.primary,
        l10n.transferFileDone,
      ),
      TransferEntryState.failed => (
        Icons.close_rounded,
        cs.error,
        l10n.transferFileFailed,
      ),
      TransferEntryState.running => (
        Icons.sync_rounded,
        cs.primary,
        l10n.transferFileRunning,
      ),
      TransferEntryState.pending => (
        Icons.schedule_rounded,
        cs.onSurfaceVariant,
        l10n.transferFilePending,
      ),
    };
    // A half-written file at the destination is said so: it is removed
    // before the file is copied again, but until then it is not a good copy.
    final incomplete =
        e.isFile &&
        e.destinationDirty &&
        e.state != TransferEntryState.completed;
    final detail = e.state == TransferEntryState.failed
        ? (incomplete
              ? '${transferFailureText(l10n, e.failure)}; '
                    '${l10n.transferFileIncomplete}'
              : transferFailureText(l10n, e.failure))
        : incomplete
        ? l10n.transferFileIncomplete
        : e.isFile && e.sizeBytes > 0
        ? formatBytes(e.sizeBytes)
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        label: '${_displayPath(r.item, e)}, $stateLabel',
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: AppIconSize.inline - 2, color: color),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: Text(
                detail == null
                    ? _displayPath(r.item, e)
                    : '${_displayPath(r.item, e)} — $detail',
                style: textTheme.bodySmall?.copyWith(
                  color: e.state == TransferEntryState.failed
                      ? cs.error
                      : cs.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _baseName(String path) {
    final i = path.lastIndexOf('/');
    return i < 0 ? path : path.substring(i + 1);
  }

  /// `Folder/sub/file.txt`: the selected item's own name, then where inside it.
  static String _displayPath(TransferItem item, TransferEntry e) {
    final base = _baseName(item.sourcePath);
    return e.relPath.isEmpty ? base : '$base/${e.relPath}';
  }
}

class _Row {
  const _Row(this.item, this.entry);
  final TransferItem item;
  final TransferEntry entry;
}

/// Asks before a transfer that can still be resumed is given up on.
///
/// Dismissing it deletes the saved record, so what was left undone can no
/// longer be picked up, and a half-written file at the destination is no longer
/// cleaned up by a retry. A finished, failed or cancelled transfer has nothing
/// to lose and is dismissed without asking.
///
/// Returns true when the record may be dismissed.
Future<bool> confirmDiscardTransfer(
  BuildContext context,
  FileOperation op,
) async {
  final m = op.manifest;
  // A stopped transfer, or any that left a half-written file at the destination
  // that only a retry would clean up.
  final resumable =
      m != null &&
      op.canResume &&
      (op.status == FileOperationStatus.interrupted ||
          op.status == FileOperationStatus.diskFull ||
          m.hasDirtyDestination);
  if (!resumable) return true;
  final l10n = context.l10n;
  final confirmed = await showAppConfirmDialog(
    context,
    title: m.isDelete
        ? l10n.transferDiscardDeleteTitle
        : l10n.transferDiscardTitle,
    message: m.isDelete
        ? l10n.transferDiscardDeleteBody
        : m.hasDirtyDestination
        ? l10n.transferDiscardIncompleteBody
        : l10n.transferDiscardBody,
    confirmLabel: l10n.transferDiscardConfirm,
    isDestructive: true,
  );
  return confirmed;
}
