import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_engine_binding.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_secure_store.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/app_data_erase_guard.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_feedback.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/data/services/desktop_data_reset.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';

/// Desktop only: erases the app's data for this user account, then quits.
class EraseAppDataTile extends ConsumerWidget {
  const EraseAppDataTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prepareForErase = ref.watch(appDataErasePreparationProvider);
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        context.l10n.eraseAppDataTitle,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: cs.error,
        ),
      ),
      subtitle: Text(
        context.l10n.eraseAppDataSubtitle,
        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      ),
      onTap: prepareForErase == null
          ? null
          : () => _erase(context, ref, prepareForErase),
    );
  }

  Future<void> _erase(
    BuildContext context,
    WidgetRef ref,
    PrepareForAppDataErase prepareForErase,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.eraseAppDataTitle,
      message: context.l10n.eraseAppDataConfirmBody,
      confirmLabel: context.l10n.eraseAppDataConfirmAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    // The app-level guard uses the usual lock path, including any final
    // write-back prompt, without making settings depend on the dashboard.
    final canErase = await prepareForErase(context, ref);
    if (!context.mounted) return;
    if (!canErase) {
      showAppSnackBar(
        context,
        message: context.l10n.eraseAppDataLockFirst,
        tone: AppBannerTone.warning,
      );
      return;
    }

    // Keeps anything else from being tapped, and so saved again, while files are going away.
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    List<String> failed;
    try {
      failed = await _eraseForThisUser();
    } on Object catch (e) {
      debugPrint('[erase-app-data] failed: $e');
      failed = ['$e'];
    }
    // exit() rather than a normal close, so that nothing saves its state back on the way out.
    if (failed.isEmpty || !context.mounted) exit(0);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(dialogContext.l10n.eraseAppDataTitle),
          content: SelectableText(
            dialogContext.l10n.eraseAppDataFailed(failed.join('\n')),
          ),
          actions: [
            TextButton(
              onPressed: () => exit(0),
              child: Text(dialogContext.l10n.close),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<String>> _eraseForThisUser() async {
    // Unmounts and deletes decrypted "open with" copies, which exit() would otherwise skip.
    try {
      await DesktopEngineRuntime.instance.shutdown();
    } on Object catch (e) {
      debugPrint('[erase-app-data] engine shutdown failed: $e');
    }

    Directory? documents;
    try {
      documents = await getApplicationDocumentsDirectory();
    } on Object catch (e) {
      debugPrint('[erase-app-data] no documents folder: $e');
    }
    // Only Windows stages inside our own folder. Elsewhere it is the runtime or temp folder.
    final localAppData = Platform.isWindows
        ? Platform.environment['LOCALAPPDATA']
        : null;

    return eraseDesktopData(
      records: await PrivateRecordFile.defaultDirectory(),
      support: await getApplicationSupportDirectory(),
      documents: documents,
      staging: localAppData == null || localAppData.isEmpty
          ? null
          : Directory(p.join(localAppData, 'VaultExplorer', 'staging')),
      clearSecrets: DesktopSecureStore().deleteAll,
    );
  }
}
