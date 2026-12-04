import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/windowing/secondary_windows.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/vault_relocation_providers.dart';
import 'package:vaultexplorer/features/unlock/app_storage_vault_probe.dart';
import 'package:vaultexplorer/features/unlock/unlock_controller.dart';

/// Adds a vault back from app storage by its password alone.
///
/// Level 2 of the panic wipe forgets every vault but leaves the files of the
/// ones kept in app storage on disk, where no file picker can reach them. This
/// is the way back in, and it is deliberately silent: nothing is listed, no
/// name or size is shown, and a password that opens nothing gets the same
/// answer whether app storage holds one vault, a hundred or none. Every vault
/// in app storage that is not already on the list is tried in turn; the first
/// one the password opens is added and mounted, exactly as after a normal unlock.
///
/// Password only: a vault that also needs a PIM or keyfiles has to be opened
/// from a place the picker can reach.
class AppStorageRecoverSheet extends ConsumerStatefulWidget {
  final void Function(MountedContainer container, {ContainerRecord? record}) onMounted;
  final Route<void> Function(MountedContainer container)? openBrowserRoute;
  final bool documentProvider;
  final List<String> autoMountFolders;
  final List<String> mountedUris;

  const AppStorageRecoverSheet({
    super.key,
    required this.onMounted,
    this.openBrowserRoute,
    this.documentProvider = false,
    this.autoMountFolders = const [],
    this.mountedUris = const [],
  });

  @override
  ConsumerState<AppStorageRecoverSheet> createState() => _AppStorageRecoverSheetState();
}

class _AppStorageRecoverSheetState extends ConsumerState<AppStorageRecoverSheet> {
  late final UnlockParams _params;
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _cancelled = false;
  bool _nothingOpened = false;

  @override
  void initState() {
    super.initState();
    _params = UnlockParams(
      documentProvider: widget.documentProvider,
      autoMountFolders: widget.autoMountFolders,
      mountedUris: widget.mountedUris,
    );
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _passwordCtrl.text;
    if (_busy || password.isEmpty) return;
    setState(() {
      _busy = true;
      _cancelled = false;
      _nothingOpened = false;
    });
    final l10n = context.l10n;
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    var opened = false;
    try {
      final info = await ref.read(vaultStorageApiProvider).getAppStorageInfo();
      final known = (await ref.read(containerRepositoryProvider).loadAll()).keys.toSet();
      for (final vault in info.vaults) {
        if (_cancelled || !mounted) break;
        if (known.contains(vault.uri) || widget.mountedUris.contains(vault.uri)) continue;
        String? folderFormat;
        if (vault.isDirectory) {
          final path = appStoragePathOf(vault.uri);
          if (path == null) continue;
          folderFormat = await sniffFolderVaultFormat(Directory(path));
          if (folderFormat == null) continue;
        }
        if (await notifier.tryAppStorageVault(
          uri: vault.uri,
          name: vault.name,
          folderFormat: folderFormat,
          password: password,
          l10n: l10n,
        )) {
          opened = true;
          break;
        }
      }
    } catch (e) {
      VeLog.w('AppStorageRecoverSheet', 'Searching app storage failed', e);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _nothingOpened = !opened && !_cancelled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final windowed = SecondaryWindowScope.maybeOf(context) != null;
    ref.listen(unlockControllerProvider(_params).select((s) => s.mountedSuccess), (prev, next) {
      if (next != null && mounted) {
        HapticFeedback.lightImpact();
        widget.onMounted(next.container, record: next.record);
        // Same hand-off as UnlockSheet: a window has a Navigator of its own, so
        // the opener shows the vault once the window is gone.
        if (widget.openBrowserRoute != null && !windowed) {
          Navigator.of(context).pushReplacement(widget.openBrowserRoute!(next.container));
        } else {
          Navigator.pop(context);
        }
      }
    });

    final l10n = context.l10n;
    final cs = context.colors;
    final textTheme = context.typography;

    return PopScope(
      canPop: !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _busy) {
          _cancelled = true;
          ref.read(unlockControllerProvider(_params).notifier).cancelUnlock();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.appStorageRecoverTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: _busy ? const LinearProgressIndicator(minHeight: 4) : const SizedBox(height: 4),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.appStorageRecoverBody,
                style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordCtrl,
                enabled: !_busy,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                autofocus: true,
                onChanged: (_) => setState(() => _nothingOpened = false),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: cs.surfaceContainerHighest,
                  labelText: l10n.passwordFieldLabel,
                  prefixIcon: Icon(Icons.lock_outline_rounded, size: 20, color: cs.primary),
                  suffixIcon: PasswordVisibilityToggle(
                    obscured: _obscure,
                    enabled: !_busy,
                    onToggle: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (_nothingOpened) ...[
                const SizedBox(height: 12),
                InlineBanner(
                  l10n.appStorageRecoverNothingOpened,
                  tone: AppBannerTone.warning,
                  icon: Icons.info_outline_rounded,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: (_busy || _passwordCtrl.text.isEmpty) ? null : _submit,
                icon: const Icon(Icons.lock_open_rounded),
                label: Text(l10n.appStorageRecoverAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
