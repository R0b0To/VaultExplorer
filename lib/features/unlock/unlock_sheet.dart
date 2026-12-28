import 'dart:async';
import 'package:file_selector/file_selector.dart' show getDirectoryPath;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/widgets/inputs/desktop_mount_controls.dart';
import 'package:vaultexplorer/core/widgets/layout/adaptive_route_frame.dart';
import 'package:vaultexplorer/core/widgets/container_format_icon.dart';
import 'package:vaultexplorer/core/windowing/secondary_windows.dart';
import 'package:vaultexplorer/core/models/container_format.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/browser/widgets/external_file_drop_zone.dart';
import 'package:vaultexplorer/features/lock/widgets/pattern_lock_view.dart';
import 'package:vaultexplorer/features/lock/widgets/pin_lock_view.dart';
import 'package:vaultexplorer/features/unlock/unlock_controller.dart';
import 'package:vaultexplorer/features/unlock/unlock_window_parts.dart';

enum _UnlockCredentialState { loading, missing, biometric, pattern, pin, password, none }

class UnlockSheet extends ConsumerStatefulWidget {
  final void Function(MountedContainer container, {ContainerRecord? record}) onMounted;
  final Route<void> Function(MountedContainer container)? openBrowserRoute;
  final String? initialUri;
  final String? initialName;
  final String? prefillPassword;
  final bool documentProvider;
  final DesktopMountTarget mountTarget;
  final List<String> autoMountFolders;
  final List<String> mountedUris;
  final List<KeyfileRef>? initialCompositeCarriers;

  /// Desktop: paths dragged onto the dashboard. Selected as soon as the sheet is up, as if they had been
  /// chosen with the file picker (see [UnlockController.selectDropped]).
  final List<String>? droppedPaths;

  const UnlockSheet({
    super.key,
    required this.onMounted,
    this.openBrowserRoute,
    this.initialUri,
    this.initialName,
    this.prefillPassword,
    this.documentProvider = false,
    this.mountTarget = DesktopMountTarget.inherit,
    this.autoMountFolders = const [],
    this.mountedUris = const [],
    this.initialCompositeCarriers,
    this.droppedPaths,
  });

  @override
  ConsumerState<UnlockSheet> createState() => _UnlockSheetState();
}

class _UnlockSheetState extends ConsumerState<UnlockSheet> with WidgetsBindingObserver {
  /// Autofill hint for the vault password field. A single shared `const`
  /// list on purpose: a fresh `[AutofillHints.password]` literal in `build`
  /// would be a different object on every rebuild (and this sheet rebuilds on
  /// every keystroke), which makes the field look like its autofill
  /// configuration changed each time.
  static const List<String> _kPasswordAutofillHints = <String>[AutofillHints.password];

  late final TextEditingController _passwordCtrl;
  final _pimCtrl = TextEditingController();
  final _hiddenPasswordCtrl = TextEditingController();
  final _hiddenPimCtrl = TextEditingController();
  final _carrierScrollCtrl = ScrollController();
  final _windowScrollCtrl = ScrollController();
  final _passwordFocus = FocusNode();

  bool _obscure = true;
  bool _hiddenObscure = true;
  bool _showAdvanced = false;
  bool _pimObscure = true;

  /// True until the password field has been fully cleared at least once
  /// since it was prefilled with a saved credential. Tracking "ever
  /// cleared" rather than "currently differs from the prefill" closes the
  /// trivial bypass where someone types one extra character (the field
  /// still contains — and would reveal — almost the entire real saved
  /// password) and hits show. Once genuinely cleared and retyped from
  /// scratch, normal show/hide and copy/select behavior resumes.
  bool _prefillCleared = false;

  UnlockParams get _params => UnlockParams(
    initialUri: widget.initialUri,
    initialName: widget.initialName,
    prefillPassword: widget.prefillPassword,
    documentProvider: widget.documentProvider,
    mountTarget: widget.mountTarget,
    autoMountFolders: widget.autoMountFolders,
    mountedUris: widget.mountedUris,
    initialCompositeCarriers: widget.initialCompositeCarriers,
  );

  Future<T> _suppressLock<T>(Future<T> Function() action) =>
      ref.read(sessionLockControllerProvider).withLockSuppression(action);

  bool get _passwordPrefilled => widget.prefillPassword != null && _passwordCtrl.text == widget.prefillPassword;

  /// While true, the password field's real characters can't be revealed
  /// via the show/hide toggle or copied via text selection — see
  /// [_prefillCleared].
  bool get _revealLocked => (widget.prefillPassword?.isNotEmpty ?? false) && !_prefillCleared;

  /// Opened from the composite-create wizard's "already have one?" shortcut:
  /// this screen is a dedicated composite unlock (carriers can be added or
  /// removed, but it can't turn into a different kind of vault).
  bool get _isCompositeShortcut => widget.initialCompositeCarriers != null;

  bool _isKnownFormat(UnlockState state) =>
      widget.initialUri != null ||
      widget.initialCompositeCarriers != null ||
      (state.selectedUri != null && state.containerFormat != 'container');

  bool _isKnownVeraCrypt(UnlockState state) => _isKnownFormat(state) && (state.isVeraCrypt || state.isComposite);

  bool _isKnownLuks(UnlockState state) => _isKnownFormat(state) && state.isLuks;

  bool _hasDirectOptions(UnlockState state) => _isKnownVeraCrypt(state) || _isKnownLuks(state);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _passwordCtrl = TextEditingController(text: widget.prefillPassword ?? '');
    final dropped = widget.droppedPaths;
    if (dropped != null && dropped.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(unlockControllerProvider(_params).notifier)
            .selectDropped(dropped, context.l10n);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _passwordCtrl.dispose();
    _pimCtrl.dispose();
    _hiddenPasswordCtrl.dispose();
    _hiddenPimCtrl.dispose();
    _carrierScrollCtrl.dispose();
    _windowScrollCtrl.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(unlockControllerProvider(_params).notifier).checkStoragePermission();
    }
  }

  void _resetInputFields() {
    _passwordCtrl.clear();
    _pimCtrl.clear();
    _hiddenPasswordCtrl.clear();
    _hiddenPimCtrl.clear();
    _prefillCleared = false;
    setState(() {});
  }

  void _onUnlock() {
    ref
        .read(unlockControllerProvider(_params).notifier)
        .unlock(
          passwordText: _passwordCtrl.text,
          pimText: _pimCtrl.text,
          hiddenPasswordText: _hiddenPasswordCtrl.text,
          hiddenPimText: _hiddenPimCtrl.text,
          l10n: context.l10n,
          passwordPrefilled: _passwordPrefilled,
        );
  }

  Future<void> _lockCliAndOpen({required bool force}) async {
    final unlocked = await ref.read(unlockControllerProvider(_params).notifier).lockCliConflict(force: force);
    if (unlocked && mounted) _onUnlock();
  }

  void _openReadOnlyFromConflict() {
    ref.read(unlockControllerProvider(_params).notifier).setReadOnly(true);
    _onUnlock();
  }

  Widget _buildUnlockErrorBanner(UnlockState state) {
    final conflict = state.cliConflict;
    final banner = InlineErrorBanner(state.error!);
    if (conflict == null) return banner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        banner,
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (conflict.readOnly && !state.readOnly)
              OutlinedButton.icon(
                onPressed: state.loading ? null : _openReadOnlyFromConflict,
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Open read-only'),
              ),
            FilledButton.tonalIcon(
              onPressed: state.loading ? null : () => _lockCliAndOpen(force: conflict.needsForce),
              icon: Icon(conflict.needsForce ? Icons.warning_amber_rounded : Icons.lock_outline, size: 16),
              label: Text(conflict.needsForce ? 'Force unmount & lock' : 'Lock in CLI & open'),
            ),
          ],
        ),
      ],
    );
  }

  _UnlockCredentialState _getCredentialState(UnlockState state) {
    if (state.loadingAuth) return _UnlockCredentialState.loading;
    if (state.containerMissing) return _UnlockCredentialState.missing;
    if (state.unlockMethod == ContainerUnlockMethod.biometrics && !state.showPasswordFallback) {
      return _UnlockCredentialState.biometric;
    }
    if (state.unlockMethod == ContainerUnlockMethod.pattern && !state.showPasswordFallback) {
      return _UnlockCredentialState.pattern;
    }
    if (state.unlockMethod == ContainerUnlockMethod.pin && !state.showPasswordFallback) {
      return _UnlockCredentialState.pin;
    }
    if (state.showPasswordFallback ||
        widget.initialUri == null ||
        state.unlockMethod == ContainerUnlockMethod.password ||
        state.unlockMethod == ContainerUnlockMethod.rememberPassword) {
      return _UnlockCredentialState.password;
    }
    return _UnlockCredentialState.none;
  }

  String _formatBadgeLabel(BuildContext context, UnlockState state) {
    if (state.isComposite) {
      return state.compositeCarrierCount > 1
          ? context.l10n.compositeBadgeMultipleCarriers(state.compositeCarrierCount)
          : (state.compositeCarrierCount == 1
                ? context.l10n.compositeBadgeSingleCarrier
                : context.l10n.compositeBadgeDefault);
    }
    if (state.isLuks) return context.l10n.formatContainerLabel('LUKS');
    if (state.isCryptomator) return context.l10n.formatVaultLabel('Cryptomator');
    if (state.isGocryptfs) return context.l10n.formatVaultLabel('Gocryptfs');
    if (state.isCryfs) return context.l10n.formatVaultLabel('CryFS');
    if (state.isBitlocker) return context.l10n.formatContainerLabel('BitLocker');
    if (state.containerFormat == 'veracrypt') return context.l10n.formatContainerLabel('VeraCrypt');
    return context.l10n.encryptedContainerLabel;
  }

  String _unlockProgressLabel(BuildContext context, UnlockState state) {
    final p = state.progress;
    if (p == null || p.total <= 0) return context.l10n.decryptingLabel;

    if (state.isLuks) {
      return p.total > 1
          ? context.l10n.luksKeyslotProgress(p.attempted, p.total)
          : context.l10n.luksKeyslotProgressUnknown;
    }

    if (state.isBitlocker) {
      return p.total > 1
          ? context.l10n.bitlockerCredentialProgress(p.attempted, p.total)
          : context.l10n.bitlockerCredentialProgressUnknown;
    }

    final hashName = hashAlgorithmName(p.hashId);
    final cipherName = p.cipherId != 255 ? cipherAlgorithmName(p.cipherId) : '';
    final slotName = p.slot == 1 ? context.l10n.hiddenVolumeHeader : context.l10n.standardVolumeSlotName;
    final algo = cipherName.isNotEmpty ? '$hashName + $cipherName' : hashName;
    return context.l10n.veracryptAlgoProgress(algo, slotName);
  }

  /// Read-write was requested but native mounted the container read-only:
  /// the storage provider only granted read access.
  bool _openedReadOnlyByProvider(MountedContainer container) =>
      container.readOnly && !ref.read(unlockControllerProvider(_params)).readOnly;

  /// Without this the user just sees writes fail, so say why, and offer All
  /// files access (which bypasses the provider) when it isn't already on.
  Future<void> _notifyOpenedReadOnlyByProvider() async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final l10n = context.l10n;
    final hasAllFilesAccess = await lifecycle.hasAllFilesAccess();
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: l10n.containerOpenedReadOnlyNoWriteAccess,
      tone: AppBannerTone.warning,
      action: hasAllFilesAccess
          ? null
          : SnackBarAction(
              label: l10n.localStorageGrantAccess,
              onPressed: () => lifecycle.requestAllFilesAccess(openSettings: true),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Shown in a native desktop window (see pushWindowedPage) instead of as a
    // phone page or an in-window dialog.
    final windowed = SecondaryWindowScope.maybeOf(context) != null;
    ref.listen(unlockControllerProvider(_params).select((s) => s.mountedSuccess), (prev, next) async {
      if (next != null && mounted) {
        unawaited(HapticFeedback.lightImpact());
        if (_openedReadOnlyByProvider(next.container)) {
          await _notifyOpenedReadOnlyByProvider();
          if (!mounted) return;
        }
        widget.onMounted(next.container, record: next.record);
        // A window has a Navigator of its own: a browser route pushed here
        // would open inside the small unlock window. The opener takes care of
        // showing the vault once the window has closed (see pushWindowedPage).
        if (widget.openBrowserRoute != null && !windowed) {
          Navigator.of(context).pushReplacement(widget.openBrowserRoute!(next.container));
        } else {
          Navigator.pop(context);
        }
      }
    });
    // Window: a container that was just picked or dropped is probed first; once
    // that is done the cursor belongs in the password field.
    ref.listen(unlockControllerProvider(_params).select((s) => s.checkingContainer), (prev, next) {
      if (windowed && _isNewMount && prev == true && next == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _passwordFocus.requestFocus();
        });
      }
    });
    ref.listen(unlockControllerProvider(_params).select((s) => s.biometricAutoTriggerTick), (prev, next) {
      if (mounted) {
        _suppressLock(() async => ref.read(unlockControllerProvider(_params).notifier).tryBiometric(context.l10n));
      }
    });

    final state = ref.watch(unlockControllerProvider(_params));
    final cs = context.colors;
    final textTheme = context.typography;
    final wideLayout = context.screen.useWideLayout;
    final credState = _getCredentialState(state);
    final isBusy = state.loading || state.checkingContainer || (state.selectedUri != null && state.loadingAuth);

    return PopScope(
      canPop: !state.loading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && state.loading) {
          ref.read(unlockControllerProvider(_params).notifier).cancelUnlock();
        }
      },
      child: windowed
          ? _buildWindowScaffold(context, state, credState, isBusy)
          : Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: state.loading ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
            (widget.initialUri != null || widget.initialCompositeCarriers != null)
                ? context.l10n.unlockContainerTitle
                : context.l10n.mountContainerTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          actions: widget.initialUri == null && widget.initialCompositeCarriers == null && wideLayout
              ? [_buildVaultKindSegmentedButton(context, state), const SizedBox(width: 12)]
              : null,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: isBusy
                ? LinearProgressIndicator(color: cs.primary, backgroundColor: cs.primaryContainer)
                : const SizedBox(height: 4),
          ),
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // One group for the whole sheet, hoisted above the layout switch and
          // the credential-state switch so it is never rebuilt into a
          // different shape while the person is typing. `cancel` (not the
          // default `commit`) so closing the sheet never makes the password
          // manager offer to save the vault password.
          child: AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
            child: SafeArea(
              child: wideLayout
                  ? _buildWideLayout(context, state, credState, cs, textTheme)
                  : _buildPortraitLayout(context, state, credState, cs, textTheme),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Desktop window presentation (see pushWindowedPage)
  //
  // A flat form on the window surface with a pinned footer, instead of grouped
  // cards and a full-width pill button. Everything the controller does is the
  // same; only the layout differs.
  // ---------------------------------------------------------------------------

  bool get _isNewMount => widget.initialUri == null && widget.initialCompositeCarriers == null;

  /// Closes the window the way its Cancel button and Escape do: as the back
  /// button would, so an unlock in progress is cancelled first.
  void _closeWindow() => Navigator.of(context).maybePop();

  Widget _buildWindowScaffold(BuildContext context, UnlockState state, _UnlockCredentialState credState, bool isBusy) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final isPassword = credState == _UnlockCredentialState.password;
    final canSubmit = isPassword && state.selectedUri != null && !state.checkingContainer && !state.loading;

    final body = switch (credState) {
      _UnlockCredentialState.password => _buildWindowPasswordForm(context, state, cs, textTheme),
      _ => [
        ..._buildCredentialSection(context, state, credState, cs, textTheme),
        ..._buildQuickUnlockOptionsSection(context, state, credState, cs, textTheme, windowed: true),
      ],
    };

    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    // Nothing chosen yet: the picker is a drop target, and there is no password
    // form to show (it would only sit there disabled).
    final showDropZone = _isNewMount && state.selectedUri == null;

    Widget page = Scaffold(
        backgroundColor: cs.surface,
        body: AutofillGroup(
          // `cancel`, so closing the window never makes the password manager
          // offer to save the vault password.
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 2,
                child: isBusy ? LinearProgressIndicator(color: cs.primary, backgroundColor: Colors.transparent) : null,
              ),
              Expanded(
                child: Scrollbar(
                  controller: _windowScrollCtrl,
                  child: SingleChildScrollView(
                    controller: _windowScrollCtrl,
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_isNewMount) ...[
                          _buildWindowHeader(context, state, cs, textTheme),
                          const SizedBox(height: kUnlockWindowGap),
                        ],
                        if (showDropZone)
                          _buildWindowDropZone(context, state, cs, textTheme)
                        else ...[
                          _buildPickerCard(context, state, cs, textTheme, windowed: true),
                          if (body.isNotEmpty) const SizedBox(height: kUnlockWindowGap),
                          ...body,
                        ],
                        if (isPassword && state.error != null) ...[
                          const SizedBox(height: kUnlockWindowGap),
                          _buildUnlockErrorBanner(state),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              UnlockWindowFooter(
                status: state.loading
                    ? Row(
                        children: [
                          Icon(Icons.lock_clock_rounded, size: 16, color: cs.primary),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _unlockProgressLabel(context, state),
                              style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : null,
                // While unlocking the same button cancels the attempt; the
                // window itself stays open, as with the back button.
                secondary: TextButton(
                  style: unlockWindowButtonStyle(),
                  onPressed: state.loading
                      ? (state.activeVolId != null ? () => notifier.cancelUnlock() : null)
                      : _closeWindow,
                  child: Text(state.loading ? l10n.cancelUnlockButtonLabel : l10n.cancel),
                ),
                primary: isPassword
                    ? FilledButton(
                        style: unlockWindowButtonStyle(),
                        onPressed: canSubmit ? _onUnlock : null,
                        child: state.loading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: cs.onPrimary),
                              )
                            : Text(
                                state.isPlainDiskImage || state.containerFormat == 'plain'
                                    ? l10n.mountContainerTitle
                                    : (state.isFolderVault ? l10n.unlockVaultButtonLabel : l10n.unlockContainerTitle),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                      )
                    : null,
              ),
            ],
          ),
        ),
    );

    // Where the window draws its own caption row, the title goes there; the
    // body then starts with the content instead of repeating the title.
    if (pageTitleBelongsInCaption(context)) {
      page = Column(
        children: [
          DesktopPageTitleBar(title: _isNewMount ? l10n.mountContainerTitle : l10n.unlockContainerTitle),
          Expanded(child: page),
        ],
      );
    }

    // Containers and vault folders can be dropped anywhere in the window.
    if (_isNewMount) {
      page = ExternalFileDropZone(
        label: l10n.dropVaultOverlayLabel,
        enabled: !state.loading && !state.checkingContainer,
        onDropped: (paths) => notifier.selectDropped(paths, l10n),
        child: page,
      );
    }

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _closeWindow},
      child: page,
    );
  }

  /// For a vault that is being added: the container / folder-vault switch. The
  /// title is in the window's title bar.
  Widget _buildWindowHeader(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    return _buildVaultKindSegmentedButton(
      context,
      state,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kUnlockWindowRadius)),
    );
  }

  /// The empty picker of a vault that is being added: a place to drop the
  /// container or vault folder, or to click to browse for it.
  Widget _buildWindowDropZone(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    final l10n = context.l10n;
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    final busy = state.loading || state.checkingContainer;
    final folder = state.isFolderVault;
    final radius = BorderRadius.circular(kUnlockWindowRadius);
    return Material(
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: unlockWindowOutline(cs)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : () => _suppressLock(() async => notifier.pickFile(l10n)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(folder ? Icons.drive_folder_upload_rounded : Icons.upload_file_rounded, size: 36, color: cs.primary),
              const SizedBox(height: 12),
              Text(
                l10n.dropVaultOverlayLabel,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              FilledButton.tonal(
                style: unlockWindowButtonStyle(),
                onPressed: busy ? null : () => _suppressLock(() async => notifier.pickFile(l10n)),
                child: Text(folder ? l10n.chooseFolderButton : l10n.chooseFileButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The vault badge: format icon, name and what kind of vault it is. For a
  /// vault that is being added it is also the file picker.
  Widget _buildWindowPicker(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    final hasSelection = state.selectedUri != null;
    final busy = state.loading || state.checkingContainer;
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    final name =
        state.selectedName ??
        (state.isFolderVault ? context.l10n.tapToSelectVaultFolder : context.l10n.tapToSelectContainerFile);
    final iconColor = hasSelection ? cs.onPrimaryContainer : cs.onSurfaceVariant;

    final Widget icon = state.isComposite
        ? Icon(Icons.layers_rounded, color: iconColor, size: 18)
        : (state.isPlainDiskImage || state.containerFormat == 'plain'
              ? Icon(Icons.album_outlined, color: iconColor, size: 18)
              : ContainerFormatIcon(
                  format: hasSelection
                      ? ContainerFormat.fromWire(state.containerFormat)
                      : ContainerFormat.directoryVault,
                  color: iconColor,
                  size: 18,
                ));

    return UnlockWindowRow(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      onTap: !_isNewMount || busy ? null : () => _suppressLock(() async => notifier.pickFile(context.l10n)),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: hasSelection ? cs.primaryContainer.withValues(alpha: 0.7) : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(kUnlockWindowRadius),
            ),
            alignment: Alignment.center,
            child: icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: hasSelection ? FontWeight.w700 : FontWeight.normal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasSelection && !state.containerMissing)
                  Text(
                    _formatBadgeLabel(context, state),
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (_isNewMount)
            hasSelection
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    tooltip: context.l10n.clearAllButton,
                    visualDensity: VisualDensity.compact,
                    onPressed: busy
                        ? null
                        : () {
                            _resetInputFields();
                            notifier.clearSelection();
                          },
                  )
                : Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(Icons.folder_open_rounded, size: 20, color: cs.onSurfaceVariant),
                  ),
        ],
      ),
    );
  }

  /// The password form, flat: each row sits directly on the window surface with
  /// the same gap between them.
  List<Widget> _buildWindowPasswordForm(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    final l10n = context.l10n;
    final hasSelection = state.selectedUri != null;
    final canConfigure = hasSelection && !state.loading && !state.checkingContainer;
    final isPlain = state.isPlainDiskImage || state.containerFormat == 'plain';
    final isKnownVeraCrypt = _isKnownVeraCrypt(state);
    final isKnownLuks = _isKnownLuks(state);
    final hasDirectOptions = _hasDirectOptions(state);
    final showAdvanced = hasSelection && !state.containerMissing;

    return [
      AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: canConfigure ? 1.0 : 0.45,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isPlain)
              InlineBanner(l10n.plainDiskImageNotice, tone: AppBannerTone.info, icon: Icons.album_outlined)
            else
              TextField(
                controller: _passwordCtrl,
                focusNode: _passwordFocus,
                autofillHints: _kPasswordAutofillHints,
                enabled: canConfigure,
                // Stay obscured, and block text selection so the real
                // characters can't be copied out either, while _revealLocked:
                // a saved credential shouldn't be revealable in plain text
                // just by editing around it.
                obscureText: _revealLocked ? true : _obscure,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                enableInteractiveSelection: !_revealLocked && canConfigure,
                autofocus: widget.initialUri != null && widget.prefillPassword?.isEmpty != false,
                onChanged: (val) {
                  if (val.isEmpty) _prefillCleared = true;
                  setState(() {});
                },
                onSubmitted: (_) => _onUnlock(),
                decoration: unlockWindowFieldDecoration(
                  context,
                  label: l10n.passwordFieldLabel,
                  icon: Icons.lock_outline_rounded,
                  suffix: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_passwordPrefilled)
                        Tooltip(
                          message: l10n.usingSavedPasswordTooltip,
                          child: Icon(Icons.bookmark_rounded, size: AppIconSize.small, color: cs.primary),
                        ),
                      PasswordVisibilityToggle(
                        obscured: _revealLocked ? true : _obscure,
                        enabled: !_revealLocked && canConfigure,
                        onToggle: () => setState(() => _obscure = !_obscure),
                      ),
                    ],
                  ),
                ),
              ),
            if (isKnownVeraCrypt) ...[
              const SizedBox(height: kUnlockWindowGap),
              _buildWindowPimField(context, _pimCtrl, canConfigure),
            ],
            if (hasDirectOptions) ...[
              const SizedBox(height: kUnlockWindowGap),
              UnlockWindowKeyfilesRow(
                keyfiles: state.keyfiles,
                picking: state.pickingKeyfiles,
                enabled: canConfigure,
                onPick: () => _suppressLock(() async => notifier.pickKeyfiles()),
                onRemove: notifier.removeKeyfile,
              ),
              if (isKnownLuks && state.keyfiles.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.luksKeyfileReplacesPasswordNote,
                  style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ],
            if (_isNewMount)
              CheckboxListTile(
                value: state.remember,
                onChanged: canConfigure ? (val) => notifier.setRemember(val ?? false) : null,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: Text(l10n.rememberContainerLabel),
                subtitle: Text(
                  l10n.rememberContainerSubtitle,
                  style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            if (PlatformFeatures.isDesktop && hasSelection && !state.containerMissing) ...[
              const SizedBox(height: 6),
              _buildDesktopMountControls(
                state,
                layout: DesktopMountControlsLayout.window,
                enabled: canConfigure,
              ),
            ],
            if (showAdvanced) ...[
              const SizedBox(height: 8),
              UnlockWindowAdvancedToggle(
                expanded: _showAdvanced,
                enabled: canConfigure,
                onToggle: () => setState(() => _showAdvanced = !_showAdvanced),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: _showAdvanced
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(kUnlockWindowRadius),
                            border: Border.all(color: unlockWindowOutline(cs)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _buildAdvancedOptionsSection(context, state),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  Widget _buildWindowPimField(BuildContext context, TextEditingController controller, bool enabled) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _onUnlock(),
      obscureText: _pimObscure,
      obscuringCharacter: '*',
      decoration: unlockWindowFieldDecoration(
        context,
        label: context.l10n.pimOptionalLabel,
        icon: Icons.pin_outlined,
        suffix: PasswordVisibilityToggle(
          obscured: _pimObscure,
          enabled: enabled,
          onToggle: () => setState(() => _pimObscure = !_pimObscure),
        ),
      ),
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPickerCard(context, state, cs, textTheme),
                  const SizedBox(height: 10),
                  ..._buildCredentialSection(context, state, credState, cs, textTheme),
                  ..._buildQuickUnlockOptionsSection(context, state, credState, cs, textTheme),
                  ..._buildPrimaryActionSection(context, state, credState, cs, textTheme),
                ],
              ),
            ),
          ),
          const SizedBox(width: 28),
          Expanded(flex: 6, child: _buildRightPane(context, state, credState, cs, textTheme)),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    // In a dialog panel (tablet, large window) the panel has a fixed height,
    // so the Unlock button is pinned under the scrolling form instead of
    // waiting at its end, below the fold once a file is chosen and the PIM,
    // keyfile and advanced rows appear.
    final primaryAction = _buildPrimaryActionSection(context, state, credState, cs, textTheme);
    final pinAction = AdaptivePanelScope.of(context) && primaryAction.isNotEmpty;

    final form = SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPickerCard(context, state, cs, textTheme),
          const SizedBox(height: 10),
          ..._buildCredentialSection(context, state, credState, cs, textTheme),
          if (PlatformFeatures.isDesktop &&
              credState == _UnlockCredentialState.password &&
              state.selectedUri != null &&
              !state.containerMissing &&
              !state.checkingContainer) ...[
            const SizedBox(height: 10),
            SectionCard(
              children: [
                _buildDesktopMountControls(state, enabled: !state.loading),
              ],
            ),
          ],
          ..._buildQuickUnlockOptionsSection(context, state, credState, cs, textTheme),
          if (!pinAction) ...primaryAction,
          const SizedBox(height: 16),
        ],
      ),
    );
    if (!pinAction) return form;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: form),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: primaryAction,
          ),
        ),
      ],
    );
  }

  Widget _buildVaultKindSegmentedButton(BuildContext context, UnlockState state, {OutlinedBorder? shape}) {
    return SizedBox(
      width: shape != null ? double.infinity : null,
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          side: BorderSide.none,
          shape: shape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        segments: [
          ButtonSegment(
            value: 'container',
            label: Text(
              context.l10n.vaultKindContainerFile,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
            icon: const Icon(Icons.folder_zip_rounded, size: 16),
          ),
          ButtonSegment(
            value: 'directory_vault',
            label: Text(
              context.l10n.vaultKindFolderVault,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
            icon: const Icon(Icons.folder_shared_rounded, size: 16),
          ),
        ],
        selected: {state.isFolderVault ? 'directory_vault' : 'container'},
        onSelectionChanged: state.loading || state.checkingContainer
            ? null
            : (sel) {
                _resetInputFields();
                ref.read(unlockControllerProvider(_params).notifier).setSelectedVaultKind(sel.first);
              },
      ),
    );
  }

  Widget _buildPickerCard(
    BuildContext context,
    UnlockState state,
    ColorScheme cs,
    TextTheme textTheme, {
    bool windowed = false,
  }) {
    final hasSelection = state.selectedUri != null;
    final isWide = context.screen.useWideLayout;
    final showLoadingFeedback = hasSelection && (state.checkingContainer || state.loadingAuth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The window layout draws the kind switch and the picker itself (see
        // _buildWindowHeader / _buildWindowPicker).
        if (windowed) _buildWindowPicker(context, state, cs, textTheme),
        if (!windowed && widget.initialUri == null && widget.initialCompositeCarriers == null && !isWide) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildVaultKindSegmentedButton(
              context,
              state,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
            ),
          ),
        ],
        if (!windowed) SectionCard(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: hasSelection ? cs.primaryContainer.withValues(alpha: 0.7) : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: state.isComposite
                    ? Icon(
                        Icons.layers_rounded,
                        color: hasSelection ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                        size: 22,
                      )
                    : (state.isPlainDiskImage || state.containerFormat == 'plain'
                          ? Icon(
                              Icons.album_outlined,
                              color: hasSelection ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                              size: 22,
                            )
                          : ContainerFormatIcon(
                              format: hasSelection
                                  ? ContainerFormat.fromWire(state.containerFormat)
                                  : ContainerFormat.directoryVault,
                              color: hasSelection ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                              size: 22,
                            )),
              ),
              title: Text(
                state.selectedName ??
                    (state.isFolderVault ? context.l10n.tapToSelectVaultFolder : context.l10n.tapToSelectContainerFile),
                style: textTheme.bodyMedium?.copyWith(fontWeight: hasSelection ? FontWeight.bold : FontWeight.normal),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: (hasSelection && widget.initialUri == null && widget.initialCompositeCarriers == null)
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      tooltip: context.l10n.clearAllButton,
                      onPressed: state.loading || state.checkingContainer
                          ? null
                          : () {
                              _resetInputFields();
                              ref.read(unlockControllerProvider(_params).notifier).clearSelection();
                            },
                    )
                  : (widget.initialUri == null && widget.initialCompositeCarriers == null
                        ? Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant)
                        : null),
              onTap:
                  state.loading ||
                      state.checkingContainer ||
                      widget.initialUri != null ||
                      widget.initialCompositeCarriers != null
                  ? null
                  : () => _suppressLock(
                      () async => ref.read(unlockControllerProvider(_params).notifier).pickFile(context.l10n),
                    ),
            ),
          ],
        ),
        if (showLoadingFeedback) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: cs.primary)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.loadingContainerFromStorage,
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.isComposite && state.compositeCarrierCount > 0 && widget.initialUri == null) ...[
          if (state.compositeCarrierCount == 1) ...[
            const SizedBox(height: 8),
            InlineBanner(
              context.l10n.compositeSingleCarrierWarningBanner,
              tone: AppBannerTone.info,
              icon: Icons.layers_rounded,
            ),
          ],
          const SizedBox(height: 8),
          _buildCompositeCarriersEditor(context, state, cs, textTheme),
        ],
        if (state.isFolderVault && !state.hasAllStorageAccess) ...[
          const SizedBox(height: 8),
          InlineBanner(
            state.isCryfs ? context.l10n.cryfsStorageAccessWarning : context.l10n.folderVaultStorageAccessWarning,
            tone: AppBannerTone.warning,
            icon: Icons.speed_rounded,
            trailing: TextButton(
              onPressed: () => _suppressLock(
                () async => ref.read(unlockControllerProvider(_params).notifier).requestStoragePermission(),
              ),
              child: Text(context.l10n.enable),
            ),
          ),
        ],
      ],
    );
  }

  /// Carrier list shown once a composite carrier has been detected. Mirrors
  /// the carriers step of the composite-create wizard: "Add" can be tapped
  /// repeatedly (each pick may come from a different folder or storage
  /// volume, and is merged into the selection), and each row can be removed.
  Widget _buildCompositeCarriersEditor(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    final carriers = state.compositeCarriers;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.compositeCarrierFilesCountHeader(carriers.length)),
        SectionCard(
          children: [
            InkWell(
              onTap: state.loading ? null : () => _suppressLock(() async => notifier.addCompositeCarriers()),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.add_photo_alternate_rounded, color: cs.primary, size: 24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.compositeAddCarrierFilesTitle,
                            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.compositeAddCarrierFilesSubtitle,
                            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.tonalIcon(
                      onPressed: state.loading
                          ? null
                          : () => _suppressLock(() async => notifier.addCompositeCarriers()),
                      style: FilledButton.styleFrom(
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      ),
                      icon: const Icon(Icons.folder_open_rounded, size: 18),
                      label: Text(l10n.compositeBrowseButtonLabel),
                    ),
                  ],
                ),
              ),
            ),

            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: Scrollbar(
                controller: _carrierScrollCtrl,
                thumbVisibility: carriers.length > 4,
                interactive: true,
                thickness: 4.5,
                radius: const Radius.circular(8),
                child: ListView.builder(
                  controller: _carrierScrollCtrl,
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: carriers.length,
                  itemExtent: 54,
                  padding: const EdgeInsets.only(right: 6),
                  itemBuilder: (context, index) {
                    final carrier = carriers[index];
                    final budget = state.compositeCarrierProfiles[carrier.uri];
                    final unrecognized = budget != null && budget.detectedFormat != 'composite_carrier';

                    Widget leadingWidget;
                    if (budget == null) {
                      leadingWidget = SizedBox(
                        width: 26,
                        height: 26,
                        child: Center(
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary),
                          ),
                        ),
                      );
                    } else if (unrecognized) {
                      leadingWidget = Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: cs.errorContainer, shape: BoxShape.circle),
                        child: Icon(Icons.warning_amber_rounded, size: 16, color: cs.onErrorContainer),
                      );
                    } else {
                      leadingWidget = Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: cs.surfaceContainerHighest, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text(
                          '${index + 1}',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      );
                    }

                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                      leading: leadingWidget,
                      title: Text(
                        carrier.displayName,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: unrecognized ? cs.error : cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        budget == null
                            ? l10n.compositeCarrierAnalyzingStatus
                            : (unrecognized
                                  ? '${budget.detectedFormat.toUpperCase()} • ${formatBytes(budget.fileSize)}'
                                  : formatBytes(budget.fileSize)),
                        style: textTheme.bodySmall?.copyWith(color: unrecognized ? cs.error : cs.onSurfaceVariant),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: l10n.clear,
                        visualDensity: VisualDensity.compact,
                        onPressed: state.loading
                            ? null
                            : () {
                                if (carriers.length == 1) {
                                  // Nothing left to unlock: go back to where the
                                  // user came from rather than an empty form.
                                  if (_isCompositeShortcut) {
                                    Navigator.of(context).pop();
                                    return;
                                  }
                                  _resetInputFields();
                                }
                                notifier.removeCompositeCarrier(carrier.uri);
                              },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildCredentialSection(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    final isWide = context.screen.useWideLayout;

    switch (credState) {
      case _UnlockCredentialState.loading:
        return [
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ];

      case _UnlockCredentialState.missing:
        return [
          SectionCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.find_in_page_outlined, color: cs.error, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.isComposite
                                ? context.l10n.compositeCarriersMissingTitle
                                : context.l10n.containerMissingTitle,
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.error),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isComposite
                          ? context.l10n.compositeCarriersMissingExplanation
                          : context.l10n.containerMissingExplanation,
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _suppressLock(
                              () async =>
                                  ref.read(unlockControllerProvider(_params).notifier).relocateContainer(context.l10n),
                            ),
                            child: Text(
                              state.isComposite
                                  ? context.l10n.compositeRelocateCarriersButton
                                  : context.l10n.locateFileButtonLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

      case _UnlockCredentialState.biometric:
        return [
          SectionCard(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    if (!isWide) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.fingerprint_rounded, size: 44, color: cs.primary),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      context.l10n.biometricUnlockTitle,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                ref.read(unlockControllerProvider(_params).notifier).setShowPasswordFallback(true),
                            child: Text(context.l10n.usePasswordButtonLabel),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _suppressLock(
                              () async =>
                                  ref.read(unlockControllerProvider(_params).notifier).tryBiometric(context.l10n),
                            ),
                            child: Text(context.l10n.authenticateButtonLabel),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

      case _UnlockCredentialState.pattern:
        return [
          SectionCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      context.l10n.drawUnlockPatternTitle,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (!isWide) ...[
                      const SizedBox(height: 14),
                      PatternLockView(
                        hideTrace: LockInputPrivacy.hidePatternTrace,
                        key: ValueKey(state.patternResetKey),
                        onPatternComplete: (p) =>
                            ref.read(unlockControllerProvider(_params).notifier).onPatternComplete(p, context.l10n),
                        showError: state.patternError,
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () =>
                          ref.read(unlockControllerProvider(_params).notifier).setShowPasswordFallback(true),
                      child: Text(context.l10n.usePasswordInsteadButtonLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

      case _UnlockCredentialState.pin:
        return [
          SectionCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      context.l10n.enterUnlockPinTitle,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (!isWide) ...[
                      const SizedBox(height: 14),
                      PinLockView(
                        scramble: LockInputPrivacy.scramblePinPad,
                        key: ValueKey(state.pinResetKey),
                        onPinComplete: (p) =>
                            ref.read(unlockControllerProvider(_params).notifier).onPinComplete(p, context.l10n),
                        showError: state.pinError,
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () =>
                          ref.read(unlockControllerProvider(_params).notifier).setShowPasswordFallback(true),
                      child: Text(context.l10n.usePasswordInsteadButtonLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

      case _UnlockCredentialState.password:
        final isKnownVeraCrypt = _isKnownVeraCrypt(state);
        final isKnownLuks = _isKnownLuks(state);
        final hasDirectOptions = _hasDirectOptions(state);
        final hasSelection = state.selectedUri != null;
        final canConfigure = hasSelection && !state.loading && !state.checkingContainer;

        final isPlain = state.isPlainDiskImage || state.containerFormat == 'plain';

        return [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: canConfigure ? 1.0 : 0.45,
            child: SectionCard(
              children: [
                if (isPlain) ...[
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: InlineBanner(
                      context.l10n.plainDiskImageNotice,
                      tone: AppBannerTone.info,
                      icon: Icons.album_outlined,
                    ),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      controller: _passwordCtrl,
                      autofillHints: _kPasswordAutofillHints,
                      enabled: canConfigure,
                      // Stay obscured — and block text selection, so the real
                      // characters can't be copied out either — while
                      // _revealLocked: a saved credential shouldn't be
                      // revealable in plain text just by editing around it.
                      obscureText: _revealLocked ? true : _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      enableInteractiveSelection: !_revealLocked && canConfigure,
                      autofocus: widget.initialUri != null && widget.prefillPassword?.isEmpty != false,
                      onChanged: (val) {
                        if (val.isEmpty) _prefillCleared = true;
                        setState(() {});
                      },
                      onSubmitted: (_) => _onUnlock(),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: cs.surfaceContainerHighest,
                        labelText: context.l10n.passwordFieldLabel,
                        prefixIcon: Icon(Icons.lock_outline_rounded, size: 20, color: cs.primary),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_passwordPrefilled)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Tooltip(
                                  message: context.l10n.usingSavedPasswordTooltip,
                                  child: Icon(Icons.bookmark_rounded, size: AppIconSize.standard, color: cs.primary),
                                ),
                              ),
                            PasswordVisibilityToggle(
                              obscured: _revealLocked ? true : _obscure,
                              enabled: !_revealLocked && canConfigure,
                              onToggle: () => setState(() => _obscure = !_obscure),
                            ),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (isKnownVeraCrypt) ...[
                  PimInputField(controller: _pimCtrl, enabled: canConfigure, onSubmitted: (_) => _onUnlock()),
                ],
                if (hasDirectOptions) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: KeyfilesPicker(
                      keyfiles: state.keyfiles,
                      picking: state.pickingKeyfiles,
                      enabled: canConfigure,
                      onPick: () => _suppressLock(
                        () async => ref.read(unlockControllerProvider(_params).notifier).pickKeyfiles(),
                      ),
                      onRemove: (k) => ref.read(unlockControllerProvider(_params).notifier).removeKeyfile(k),
                    ),
                  ),
                  if (isKnownLuks && state.keyfiles.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                      child: Text(
                        context.l10n.luksKeyfileReplacesPasswordNote,
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                  ],
                ],
                if (state.selectedUri != null && !state.containerMissing && !context.screen.useWideLayout) ...[
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      enabled: canConfigure,
                      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                      leading: Icon(Icons.tune_rounded, size: 20, color: cs.primary),
                      title: Text(
                        context.l10n.advancedOptionsTitle,
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      children: _buildAdvancedOptionsSection(context, state),
                    ),
                  ),
                ],
                if (widget.initialUri == null) ...[
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    value: state.remember,
                    onChanged: canConfigure
                        ? (val) {
                            ref.read(unlockControllerProvider(_params).notifier).setRemember(val);
                          }
                        : null,
                    title: Text(context.l10n.rememberContainerLabel),
                    subtitle: Text(
                      context.l10n.rememberContainerSubtitle,
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    secondary: Icon(Icons.push_pin_outlined, color: cs.primary, size: 22),
                  ),
                ],
              ],
            ),
          ),
        ];

      default:
        return const [];
    }
  }

  Widget _buildDesktopMountControls(
    UnlockState state, {
    DesktopMountControlsLayout layout = DesktopMountControlsLayout.card,
    required bool enabled,
  }) {
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    return DesktopMountControls(
      layout: layout,
      exposed: state.documentProvider,
      onExposedChanged: notifier.setDocumentProvider,
      target: state.effectiveMountTarget,
      onTargetChanged: notifier.setMountTarget,
      enabled: enabled,
      onPickFolder: (initial) =>
          _suppressLock(() => getDirectoryPath(initialDirectory: initial)),
    );
  }

  List<Widget> _buildQuickUnlockOptionsSection(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme, {
    bool windowed = false,
  }) {
    if (credState == _UnlockCredentialState.password ||
        credState == _UnlockCredentialState.loading ||
        credState == _UnlockCredentialState.missing ||
        credState == _UnlockCredentialState.none ||
        state.selectedUri == null ||
        state.checkingContainer) {
      return const [];
    }

    final canConfigure =
        !state.loading &&
        !state.loadingAuth &&
        !state.isAuthenticating &&
        !state.checkingContainer;

    return [
      if (PlatformFeatures.isDesktop) ...[
        const SizedBox(height: 10),
        if (windowed)
          _buildDesktopMountControls(
            state,
            layout: DesktopMountControlsLayout.window,
            enabled: canConfigure,
          )
        else
          SectionCard(
            children: [
              _buildDesktopMountControls(state, enabled: canConfigure),
            ],
          ),
      ],
      const SizedBox(height: 10),
      SectionCard(children: _buildUnlockModeOptions(context, state, cs, textTheme)),
    ];
  }

  List<Widget> _buildUnlockModeOptions(BuildContext context, UnlockState state, ColorScheme cs, TextTheme textTheme) {
    final canConfigure = !state.loading && !state.loadingAuth && !state.isAuthenticating && !state.checkingContainer;
    final notifier = ref.read(unlockControllerProvider(_params).notifier);
    final supportsHiddenVolumeProtection = state.isVeraCrypt && !state.isComposite;

    return [
      SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        value: state.readOnly,
        onChanged: canConfigure ? notifier.setReadOnly : null,
        title: Text(context.l10n.readOnlyModeLabel),
        secondary: Icon(Icons.visibility_outlined, color: cs.primary, size: 22),
      ),
      if (supportsHiddenVolumeProtection) ...[
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          value: state.useBackupHeader,
          onChanged: canConfigure ? notifier.setUseBackupHeader : null,
          title: Text(context.l10n.useBackupHeaderToggleTitle),
          subtitle: Text(
            context.l10n.useBackupHeaderToggleSubtitle,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          secondary: Icon(Icons.history_rounded, color: cs.primary, size: 22),
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          value: state.protectHiddenVolume && !state.readOnly,
          onChanged: canConfigure && !state.readOnly ? notifier.setProtectHiddenVolume : null,
          title: Text(context.l10n.protectHiddenVolumeToggleTitle),
          subtitle: Text(
            state.readOnly
                ? context.l10n.readOnlyModeContainerSubtitle
                : context.l10n.protectHiddenVolumeToggleSubtitle,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          secondary: Icon(Icons.shield_outlined, color: cs.primary, size: 22),
        ),
        if (state.protectHiddenVolume && !state.readOnly) ...[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _hiddenPasswordCtrl,
              // Deliberately not autofilled: it is a different secret from the
              // field above, and a password manager would offer the same
              // saved login for both.
              autofillHints: null,
              obscureText: _hiddenObscure,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              enabled: canConfigure,
              decoration: InputDecoration(
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                labelText: context.l10n.hiddenPasswordLabel,
                prefixIcon: Icon(Icons.key_rounded, size: AppIconSize.standard, color: cs.primary),
                suffixIcon: PasswordVisibilityToggle(
                  obscured: _hiddenObscure,
                  enabled: canConfigure,
                  onToggle: () => setState(() => _hiddenObscure = !_hiddenObscure),
                ),
              ),
            ),
          ),
          PimInputField(controller: _hiddenPimCtrl, enabled: canConfigure, onSubmitted: (_) => _onUnlock()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: KeyfilesPicker(
              keyfiles: state.hiddenKeyfiles,
              picking: state.pickingHiddenKeyfiles,
              enabled: canConfigure,
              onPick: () => _suppressLock(() async => notifier.pickHiddenKeyfiles()),
              onRemove: notifier.removeHiddenKeyfile,
            ),
          ),
          AdvancedParamsPanel(
            collapsible: false,
            cipherId: state.hiddenCipherId,
            hashId: state.hiddenHashId,
            enabled: canConfigure,
            onCipherChanged: notifier.setHiddenCipherId,
            onHashChanged: notifier.setHiddenHashId,
          ),
        ],
      ],
    ];
  }

  List<Widget> _buildAdvancedOptionsSection(BuildContext context, UnlockState state) {
    final hasDirectOptions = _hasDirectOptions(state);
    final hasSelection = state.selectedUri != null;
    final canConfigure = hasSelection && !state.loading;

    return [
      if (!hasDirectOptions) ...[
        if (state.isVeraCrypt || state.isComposite) ...[
          PimInputField(controller: _pimCtrl, enabled: canConfigure, onSubmitted: (_) => _onUnlock()),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: KeyfilesPicker(
            keyfiles: state.keyfiles,
            picking: state.pickingKeyfiles,
            enabled: canConfigure,
            onPick: () =>
                _suppressLock(() async => ref.read(unlockControllerProvider(_params).notifier).pickKeyfiles()),
            onRemove: (k) => ref.read(unlockControllerProvider(_params).notifier).removeKeyfile(k),
          ),
        ),
      ],
      if (state.isVeraCrypt || state.isComposite) ...[
        AdvancedParamsPanel(
          collapsible: false,
          cipherId: state.cipherId,
          hashId: state.hashId,
          enabled: canConfigure,
          onCipherChanged: (val) => ref.read(unlockControllerProvider(_params).notifier).setCipherId(val),
          onHashChanged: (val) => ref.read(unlockControllerProvider(_params).notifier).setHashId(val),
        ),
      ],
      ..._buildUnlockModeOptions(context, state, context.colors, context.typography),
    ];
  }

  Widget _buildRightPane(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    switch (credState) {
      case _UnlockCredentialState.loading:
        return const SizedBox.shrink();

      case _UnlockCredentialState.pattern:
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: PatternLockView(
              hideTrace: LockInputPrivacy.hidePatternTrace,
              key: ValueKey(state.patternResetKey),
              onPatternComplete: (p) =>
                  ref.read(unlockControllerProvider(_params).notifier).onPatternComplete(p, context.l10n),
              showError: state.patternError,
            ),
          ),
        );

      case _UnlockCredentialState.pin:
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: PinLockView(
              scramble: LockInputPrivacy.scramblePinPad,
              key: ValueKey(state.pinResetKey),
              onPinComplete: (p) => ref.read(unlockControllerProvider(_params).notifier).onPinComplete(p, context.l10n),
              showError: state.pinError,
            ),
          ),
        );

      case _UnlockCredentialState.biometric:
        return Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: 0.4), shape: BoxShape.circle),
            child: Icon(Icons.fingerprint_rounded, size: 56, color: cs.primary),
          ),
        );

      case _UnlockCredentialState.password:
      default:
        if (state.selectedUri == null || state.containerMissing) {
          return const SizedBox.shrink();
        }
        final hasSelection = state.selectedUri != null;
        final canConfigure = hasSelection && !state.loading;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (PlatformFeatures.isDesktop) ...[
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: canConfigure ? 1.0 : 0.45,
                  child: SectionCard(
                    children: [
                      _buildDesktopMountControls(state, enabled: canConfigure),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: canConfigure ? 1.0 : 0.45,
                child: SectionCard(children: _buildAdvancedOptionsSection(context, state)),
              ),
            ],
          ),
        );
    }
  }

  List<Widget> _buildPrimaryActionSection(
    BuildContext context,
    UnlockState state,
    _UnlockCredentialState credState,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    if (credState != _UnlockCredentialState.password) return const [];
    final isButtonEnabled = state.selectedUri != null && !state.checkingContainer;

    return [
      if (state.error != null) ...[const SizedBox(height: 10), _buildUnlockErrorBanner(state)],
      const SizedBox(height: 10),
      if (state.loading) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_clock_rounded, size: 16, color: cs.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _unlockProgressLabel(context, state),
                  style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
      FilledButton(
        onPressed: state.loading || state.checkingContainer ? null : (isButtonEnabled ? _onUnlock : null),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
        child: state.loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
            : Text(
                state.isPlainDiskImage || state.containerFormat == 'plain'
                    ? context.l10n.mountContainerTitle
                    : (state.isFolderVault ? context.l10n.unlockVaultButtonLabel : context.l10n.unlockContainerTitle),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
      ),
      if (state.loading && state.activeVolId != null) ...[
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => ref.read(unlockControllerProvider(_params).notifier).cancelUnlock(),
            child: Text(context.l10n.cancelUnlockButtonLabel),
          ),
        ),
      ],
    ];
  }
}
