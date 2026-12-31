import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/plaintext_viewer.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/age_armor.dart';
import 'package:vaultexplorer/core/utils/crypto_text_name.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/qr_scan/widgets/qr_code_source.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/widgets/default_folder_widgets.dart';
import 'package:vaultexplorer/features/tools/widgets/qr_backup_dialog.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_controller.dart';
import 'package:vaultexplorer/features/vault_picker/vault_file_picker_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/vault_folder_picker_sheet.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

class SingleFileCryptoSheet extends ConsumerStatefulWidget {
  final ValueListenable<List<MountedContainer>>? mountedContainers;
  final List<CryptoSourceItem>? initialSources;
  final CryptoDestination? initialDestination;
  final CryptoDirection? initialDirection;
  final bool allowEditingSelection;

  /// An armored age file already read from a QR code, added as the source.
  final String? initialScannedBackup;

  const SingleFileCryptoSheet({
    super.key,
    this.mountedContainers,
    this.initialSources,
    this.initialDestination,
    this.initialDirection,
    this.allowEditingSelection = true,
    this.initialScannedBackup,
  });

  @override
  ConsumerState<SingleFileCryptoSheet> createState() => _SingleFileCryptoSheetState();
}

class _SingleFileCryptoSheetState extends ConsumerState<SingleFileCryptoSheet> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _confirmFocus = FocusNode();
  bool _obscure = true;

  // Typed plaintext and pasted ciphertext are kept apart, so that switching
  // direction never shows one as the other. Neither leaves this widget except
  // to be encrypted or decrypted.
  final _textCtrl = TextEditingController();
  final _textNameCtrl = TextEditingController();
  final _pasteCtrl = TextEditingController();
  bool _textOpen = false;
  bool _pasteOpen = false;

  SingleFileCryptoProvider get _provider =>
      singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection);

  bool _boxOpen(SingleFileCryptoState state) =>
      state.direction == CryptoDirection.encrypt ? _textOpen : _pasteOpen;

  /// Files, plus the text box when it is open.
  int _itemCount(SingleFileCryptoState state) => state.sources.length + (_boxOpen(state) ? 1 : 0);

  bool _showsOnScreen(SingleFileCryptoState state) =>
      state.direction == CryptoDirection.decrypt && state.viewOnScreen && _itemCount(state) <= 1;

  /// What the open text box holds, as an item to process. Null when it is closed.
  CryptoSourceItem? _textSource(SingleFileCryptoState state) {
    if (!_boxOpen(state)) return null;
    final encrypting = state.direction == CryptoDirection.encrypt;
    return CryptoSourceItem.text(
      displayName: encrypting ? textFileName(_textNameCtrl.text) : 'pasted-text.txt.age',
      textBytes: utf8.encode((encrypting ? _textCtrl : _pasteCtrl).text),
    );
  }

  /// The repeated passphrase, when there is one to check against.
  String? _confirmation(SingleFileCryptoState state) =>
      state.direction == CryptoDirection.encrypt && _obscure ? _confirmCtrl.text : null;

  void _openTextBox(SingleFileCryptoState state) {
    final encrypting = state.direction == CryptoDirection.encrypt;
    setState(() => encrypting ? _textOpen = true : _pasteOpen = true);
    // What is pasted back is usually a short secret, to read rather than save.
    if (!encrypting && state.sources.isEmpty) _notifier.setViewOnScreen(true);
  }

  void _closeTextBox(SingleFileCryptoState state) {
    setState(() {
      if (state.direction == CryptoDirection.encrypt) {
        _textOpen = false;
        _textCtrl.clear();
        _textNameCtrl.clear();
      } else {
        _pasteOpen = false;
        _pasteCtrl.clear();
      }
    });
    if (state.direction == CryptoDirection.decrypt && state.sources.isEmpty) {
      _notifier.setViewOnScreen(false);
    }
  }

  Future<T> _suppressLock<T>(Future<T> Function() action) =>
      ref.read(sessionLockControllerProvider).withLockSuppression(action);

  @override
  void initState() {
    super.initState();
    final backup = widget.initialScannedBackup;
    if (backup != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_notifier.addScannedBackup(backup, context.l10n));
      });
    }
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _confirmFocus.dispose();
    _textCtrl.dispose();
    _textNameCtrl.dispose();
    _pasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _addSources() async {
    final mountedVaults = widget.mountedContainers?.value ?? [];
    if (mountedVaults.isEmpty) {
      unawaited(_addExternalSources());
      return;
    }
    final useDevice = await showDeviceOrVaultChooserSheet(
      context: context,
      sheetTitle: context.l10n.singleFileCryptoSelectInputTitle,
      deviceTitle: context.l10n.singleFileCryptoFromDeviceTitle,
      deviceSubtitle: context.l10n.singleFileCryptoFromDeviceSubtitle,
      vaultTitle: context.l10n.singleFileCryptoFromVaultTitle,
      vaultSubtitle: context.l10n.singleFileCryptoFromVaultSubtitle,
    );
    if (useDevice == true) {
      unawaited(_addExternalSources());
    } else if (useDevice == false) {
      unawaited(_addVaultSources(mountedVaults));
    }
  }

  Future<void> _addExternalSources() => _suppressLock(
        () => ref
            .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
            .addExternalSources(),
      );

  Future<void> _addVaultSources(List<MountedContainer> mountedVaults) async {
    final result = await Navigator.push<List<CryptoSourceItem>>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFilePickerSheet(mountedContainers: mountedVaults)),
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      ref
          .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
          .addSources(result);
    }
  }

  void _removeSource(CryptoSourceItem file) {
    ref
        .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
        .removeSource(file);
  }

  void _clearSources() {
    ref
        .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
        .clearSources();
  }

  Future<void> _pickDestination() async {
    final mountedVaults = widget.mountedContainers?.value ?? [];
    if (mountedVaults.isEmpty) {
      unawaited(_pickExternalDestination());
      return;
    }
    final useDevice = await showDeviceOrVaultChooserSheet(
      context: context,
      sheetTitle: context.l10n.singleFileCryptoSelectDestinationTitle,
      deviceIcon: Icons.folder_open_rounded,
      deviceTitle: context.l10n.singleFileCryptoDeviceFolderTitle,
      deviceSubtitle: context.l10n.singleFileCryptoDeviceFolderSubtitle,
      vaultTitle: context.l10n.singleFileCryptoVaultFolderTitle,
      vaultSubtitle: context.l10n.singleFileCryptoVaultFolderSubtitle,
    );
    if (useDevice == true) {
      unawaited(_pickExternalDestination());
    } else if (useDevice == false) {
      unawaited(_pickVaultDestination(mountedVaults));
    }
  }

 Future<void> _pickExternalDestination() => _suppressLock(
        () => ref
            .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
            .pickExternalDestination(),
      );

  Future<void> _pickVaultDestination(List<MountedContainer> mountedVaults) async {
    final result = await Navigator.push<CryptoDestination>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(area: SkinArea.tools, child: VaultFolderPickerSheet(mountedContainers: mountedVaults)),
      ),
    );
    if (result != null && mounted) {
      ref
          .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
          .setDestination(result);
    }
  }

  SingleFileCrypto get _notifier => ref.read(
        singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier,
      );

  /// "Set as default destination folder" for the selected device folder, with
  /// the way back to / away from a saved default. Not shown when the caller
  /// fixed the selection (a destination handed in from another screen).
  Widget _buildDefaultFolderOption(SingleFileCryptoState state, {required bool isCompact}) {
    if (!widget.allowEditingSelection) return const SizedBox.shrink();
    final dest = state.destination;
    return DefaultFolderOption(
      isDefault: state.destinationIsDefault,
      canSetDefault: dest != null && !dest.isVault,
      defaultFolderName: state.defaultFolder?.displayName,
      defaultUnavailable: state.defaultFolderUnavailable,
      enabled: !state.busy,
      dense: isCompact,
      onChanged: (v) => unawaited(_notifier.setDefaultFolderEnabled(v)),
      onUseDefault: () => _notifier.useDefaultFolder(),
      onClearDefault: () => unawaited(_notifier.setDefaultFolderEnabled(false)),
    );
  }

  Future<void> _showQrCode() async {
    final l10n = context.l10n;
    final state = ref.read(_provider);
    final text = _textSource(state);
    final typed = text != null && text.textBytes!.isNotEmpty;
    final sourceName = typed ? text.displayName : state.sources.firstOrNull?.displayName;
    final defaultTitle = !typed
        ? sourceName
        : _textNameCtrl.text.trim().isEmpty
            ? l10n.paperBackupDefaultTitle
            : _textNameCtrl.text.trim();
    final String? armored;
    try {
      armored = await _notifier.makeQrCodeText(
        passphrase: _passwordCtrl.text,
        l10n: l10n,
        confirmation: _confirmation(state),
        text: text,
      );
    } finally {
      text?.textBytes!.fillRange(0, text.textBytes!.length, 0);
    }
    if (!mounted || armored == null) return;
    // Armored age is ASCII, and the engine's size limit keeps it within a code.
    final code = QrCode.encode(armored.codeUnits);
    if (code == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => QrBackupDialog(
        code: code,
        armored: armored!,
        sourceName: sourceName!,
        defaultTitle: defaultTitle!,
        destination: ref.read(_provider).destination,
      ),
    );
  }

  Future<void> _scanBackup() async {
    final l10n = context.l10n;
    final text = await scanQrCode(context);
    if (text == null || !mounted) return;
    await _notifier.addScannedBackup(text, l10n);
  }

  Future<void> _run() async {
    final l10n = context.l10n;
    final state = ref.read(_provider);
    final text = _textSource(state);
    final SingleFileCryptoResult? result;
    try {
      result = await _notifier.runCrypto(
        passphrase: _passwordCtrl.text,
        l10n: l10n,
        confirmation: _confirmation(state),
        text: text,
      );
    } finally {
      text?.textBytes!.fillRange(0, text.textBytes!.length, 0);
    }

    final plaintext = result?.plaintext;
    if (!mounted) {
      plaintext?.fillRange(0, plaintext.length, 0);
      return;
    }
    if (result == null) return;
    if (plaintext != null) {
      final viewer = ref.read(plaintextViewerProvider);
      if (viewer == null) {
        plaintext.fillRange(0, plaintext.length, 0);
        return;
      }
      // The viewer owns the bytes now and clears them when it closes.
      final name = result.plaintextName!;
      await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => viewer(plaintext, name)));
      return;
    }

    final toolTab = ToolTabScope.maybeOf(context);
    // The files were encrypted, but an original that was meant to go is still there.
    final keptOriginals = result.originalsNotDeletedCount > 0
        ? '\n${l10n.couldNotDeleteOriginals}'
        : '';
    if (result.isFullSuccess) {
      if (toolTab != null) {
        toolTab.onCloseTab();
      } else {
        Navigator.of(context).pop();
      }
      showAppSnackBar(
        context,
        message:
            '${l10n.singleFileCryptoSuccessMessage(result.succeeded)}$keptOriginals',
        tone: keptOriginals.isEmpty
            ? AppBannerTone.success
            : AppBannerTone.warning,
      );
    } else {
      if (toolTab != null) {
        toolTab.onCloseTab();
      } else {
        Navigator.of(context).pop();
      }
      showAppSnackBar(
        context,
        message:
            '${l10n.singleFileCryptoPartialFailureMessage(
              result.succeeded,
              result.totalFiles,
              result.failedCount,
            )}$keptOriginals',
        tone: AppBannerTone.warning,
      );
    }
  }

  String _actionLabel(SingleFileCryptoState state) {
    final l10n = context.l10n;
    final encrypting = state.direction == CryptoDirection.encrypt;
    if (_showsOnScreen(state)) return l10n.cryptoDecryptAndShowButton;
    final count = _itemCount(state);
    if (!_boxOpen(state)) {
      return encrypting
          ? l10n.singleFileCryptoEncryptButton(count)
          : l10n.singleFileCryptoDecryptButton(count);
    }
    if (state.sources.isEmpty) {
      return encrypting ? l10n.cryptoEncryptTextButton : l10n.cryptoDecryptTextButton;
    }
    return encrypting ? l10n.cryptoEncryptItemsButton(count) : l10n.cryptoDecryptItemsButton(count);
  }

  // ── INPUT: ACTIONS AND TEXT BOX ────────────────────────────────────────────

  Widget _buildInputActions(SingleFileCryptoState state) {
    final l10n = context.l10n;
    final encrypting = state.direction == CryptoDirection.encrypt;
    Widget action(IconData icon, String label, VoidCallback onPressed) => TextButton.icon(
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
          icon: Icon(icon, size: 18),
          label: Text(label),
          onPressed: state.busy ? null : onPressed,
        );
    return Wrap(
      spacing: 4,
      children: [
        action(Icons.add_rounded, l10n.singleFileCryptoAddFilesButton, _addSources),
        if (!_boxOpen(state))
          action(
            encrypting ? Icons.edit_note_rounded : Icons.content_paste_rounded,
            encrypting ? l10n.cryptoAddTextButton : l10n.cryptoPasteTextButton,
            () => _openTextBox(state),
          ),
        if (!encrypting) action(Icons.qr_code_scanner_rounded, l10n.scanQrCodeTooltip, _scanBackup),
      ],
    );
  }

  Widget _buildTextBox(SingleFileCryptoState state) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final encrypting = state.direction == CryptoDirection.encrypt;
    final hint = textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                encrypting ? l10n.cryptoTextFieldLabel : l10n.cryptoPasteFieldLabel,
                style: textTheme.labelLarge,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              tooltip: l10n.cryptoRemoveTextTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: state.busy ? null : () => _closeTextBox(state),
            ),
          ],
        ),
        if (encrypting) ...[
          TextField(
            key: const Key('cryptoTextName'),
            controller: _textNameCtrl,
            enabled: !state.busy,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(
              isDense: true,
              labelText: l10n.cryptoTextNameLabel,
              hintText: 'note',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              suffixText: '.txt',
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          key: Key(encrypting ? 'cryptoPlainText' : 'cryptoPastedText'),
          controller: encrypting ? _textCtrl : _pasteCtrl,
          enabled: !state.busy,
          autofocus: true,
          minLines: 4,
          maxLines: 10,
          keyboardType: TextInputType.multiline,
          // A secret must not end up in the keyboard's learned words.
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          style: encrypting ? null : const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: InputDecoration(
            hintText: encrypting ? null : kAgeArmorBegin,
            border: const OutlineInputBorder(),
          ),
        ),
        if (encrypting) ...[
          const SizedBox(height: 4),
          Text(l10n.cryptoTextMemoryNote, style: hint),
          // Only age makes a paper backup, and only of this much.
          if (state.cipher.isAge)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _textCtrl,
              builder: (context, value, _) {
                final size = utf8.encode(value.text).length;
                final fits = size <= ageQrMaxBytes;
                return Text(
                  fits
                      ? l10n.cryptoPaperSizeFits(size, ageQrMaxBytes)
                      : l10n.cryptoPaperSizeOver(size, ageQrMaxBytes),
                  style: fits ? hint : textTheme.bodySmall?.copyWith(color: cs.error),
                );
              },
            ),
        ],
      ],
    );
  }

  Widget _buildShowOnScreenSwitch(SingleFileCryptoState state) {
    if (state.direction != CryptoDirection.decrypt || _itemCount(state) > 1) {
      return const SizedBox.shrink();
    }
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      value: state.viewOnScreen,
      onChanged: state.busy ? null : (v) => _notifier.setViewOnScreen(v),
      title: Text(context.l10n.cryptoShowOnScreenLabel),
      subtitle: Text(context.l10n.decryptPromptViewOnlyHint),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection));
    final isEncrypt = state.direction == CryptoDirection.encrypt;
    final directionLocked = widget.initialDirection != null;
    final isLandscape = context.screen.useWideLayout;

    final title = directionLocked
        ? (isEncrypt
            ? context.l10n.singleFileCryptoEncryptButton(_itemCount(state))
            : context.l10n.singleFileCryptoDecryptButton(_itemCount(state)))
        : context.l10n.toolSingleFileCryptoTitle;

    return CaptionScaffold(
      elevation: 0,
      title: Text(
        maxLines: 2,
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      body: SafeArea(
        child: isLandscape
            ? _buildDesktopLayout(context, state, isEncrypt, directionLocked, title)
            : _buildPortraitLayout(context, state, isEncrypt, directionLocked),
      ),
    );
  }

  Widget _buildDirectionSelector(SingleFileCryptoState state, {required bool isCompact}) {
    return SizedBox(
      width: isCompact ? null : double.infinity,
      child: SegmentedButton<CryptoDirection>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        segments: [
          ButtonSegment(
            value: CryptoDirection.encrypt,
            icon: const Icon(Icons.lock_outline_rounded, size: 16),
            label: Text(
              context.l10n.cryptoDirectionEncrypt,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
          ButtonSegment(
            value: CryptoDirection.decrypt,
            icon: const Icon(Icons.lock_open_rounded, size: 16),
            label: Text(
              context.l10n.cryptoDirectionDecrypt,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        ],
        selected: {state.direction},
        onSelectionChanged: state.busy
            ? null
            : (sel) => ref
                .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                .setDirection(sel.first),
      ),
    );
  }

  // -- Desktop / wide layout ---------------------------------------------------

  Widget _buildDesktopLayout(
    BuildContext context,
    SingleFileCryptoState state,
    bool isEncrypt,
    bool directionLocked,
    String title,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final notifier = ref.read(
      singleFileCryptoProvider(
        widget.initialSources,
        widget.initialDestination,
        widget.initialDirection,
      ).notifier,
    );

    String? batchNote;
    if (state.busy && _itemCount(state) > 1) {
      batchNote = l10n.singleFileCryptoBatchProgressLabel(
        state.currentIndex,
        _itemCount(state),
      );
    }

    return ToolPage(
      icon: Icons.enhanced_encryption_rounded,
      title: title,
      trailing: directionLocked
          ? null
          : ToolModeSwitcher<CryptoDirection>(
              selected: state.direction,
              onChanged: state.busy ? null : notifier.setDirection,
              items: [
                ToolModeItem(
                  value: CryptoDirection.encrypt,
                  icon: Icons.lock_outline_rounded,
                  label: l10n.cryptoDirectionEncrypt,
                ),
                ToolModeItem(
                  value: CryptoDirection.decrypt,
                  icon: Icons.lock_open_rounded,
                  label: l10n.cryptoDirectionDecrypt,
                ),
              ],
            ),
      children: [
        ToolTwoPane(
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDesktopFilesPanel(state, cs, textTheme),
              const SizedBox(height: 12),
              _buildShowOnScreenSwitch(state),
              if (!_showsOnScreen(state)) ToolPickerTile(
                icon: state.destination?.isVault == true
                    ? Icons.lock_rounded
                    : Icons.folder_outlined,
                label: l10n.destinationFolderLabel,
                value: state.destination?.displayName,
                emptyLabel: l10n.noFolderSelectedLabel,
                trailing: state.destinationIsDefault
                    ? const DefaultFolderBadge()
                    : null,
                actionLabel: widget.allowEditingSelection
                    ? (state.destinationIsDefault
                        ? l10n.chooseDifferentFolderButton
                        : l10n.chooseFolderButton)
                    : null,
                onTap: (state.busy || !widget.allowEditingSelection)
                    ? null
                    : _pickDestination,
              ),
              if (widget.allowEditingSelection && !_showsOnScreen(state)) ...[
                const SizedBox(height: 8),
                _buildDefaultFolderOption(state, isCompact: false),
              ],
            ],
          ),
          end: ToolPanel(
            icon: isEncrypt
                ? Icons.lock_outline_rounded
                : Icons.lock_open_rounded,
            title: isEncrypt
                ? l10n.cryptoDirectionEncrypt
                : l10n.cryptoDirectionDecrypt,
            children: [
              _buildCryptoParams(state, cs, textTheme, isEncrypt, isCompact: false),
            ],
          ),
        ),
        const SizedBox(height: 28),
        ToolActionBar(
          label: _actionLabel(state),
          icon: isEncrypt
              ? Icons.lock_outline_rounded
              : Icons.lock_open_rounded,
          busy: state.busy,
          onPressed: _run,
          status: ToolStatusBlock(
            note: batchNote,
            showProgress: state.progressTotal != null,
            progress: (state.progressTotal ?? 0) > 0
                ? (state.progressDone ?? 0) / state.progressTotal!
                : null,
            progressLabel: state.progressTotal == null
                ? null
                : l10n.splitJoinOperationProgress(
                    formatBytes(state.progressDone ?? 0),
                    formatBytes(state.progressTotal!),
                  ),
            error: state.error,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopFilesPanel(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
  ) {
    final l10n = context.l10n;
    final editable = widget.allowEditingSelection;
    return ToolPanel(
      icon: Icons.description_outlined,
      title: l10n.singleFileCryptoInputFileLabel,
      children: [
        Text(
          _countLabel(state),
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (editable) ...[
          const SizedBox(height: 4),
          _buildInputActions(state),
        ],
        if (state.sources.isNotEmpty) ...[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Scrollbar(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: state.sources.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.25),
                ),
                itemBuilder: (context, i) {
                  final file = state.sources[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          file.isFromVault
                              ? Icons.lock_rounded
                              : iconForFile(file.displayName),
                          size: 18,
                          color: file.isFromVault
                              ? cs.primary
                              : colorForFile(file.displayName),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                file.displayName,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (file.isFromVault)
                                Text(
                                  '${file.container!.displayName} \u2022 ${file.relativePath}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        if (editable)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                            onPressed: state.busy ? null : () => _removeSource(file),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          if (editable)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: state.busy ? null : _clearSources,
                child: Text(l10n.singleFileCryptoClearFilesButton),
              ),
            ),
        ],
        if (editable && _boxOpen(state)) ...[
          const SizedBox(height: 8),
          _buildTextBox(state),
        ],
      ],
    );
  }

  String _countLabel(SingleFileCryptoState state) => _boxOpen(state)
      ? context.l10n.cryptoItemsSelectedCount(_itemCount(state))
      : context.l10n.singleFileCryptoFilesQueuedCount(state.sources.length);

  // ── PORTRAIT SINGLE-COLUMN LAYOUT ──────────────────────────────────────────

  Widget _buildPortraitLayout(
    BuildContext context,
    SingleFileCryptoState state,
    bool isEncrypt,
    bool directionLocked,
  ) {
    final cs = context.colors;
    final textTheme = context.typography;

    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!directionLocked) ...[
            _buildDirectionSelector(state, isCompact: false),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildInputFilesCard(state, cs, textTheme, isCompact: false),
          const SizedBox(height: AppSpacing.sm),
          _buildShowOnScreenSwitch(state),
          if (!_showsOnScreen(state)) ...[
            _buildDestinationFolderCard(state, cs, textTheme, isCompact: false),
            if (widget.allowEditingSelection) ...[
              const SizedBox(height: AppSpacing.xs),
              _buildDefaultFolderOption(state, isCompact: true),
            ],
          ],
          const SizedBox(height: AppSpacing.md),
          _buildCryptoParams(state, cs, textTheme, isEncrypt, isCompact: false),
          _buildProgressAndSubmit(state, cs, textTheme, isEncrypt),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ── INPUT FILES CARD ───────────────────────────────────────────────────────

  Widget _buildInputFilesCard(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, size: AppIconSize.small, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.singleFileCryptoInputFileLabel,
                      style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    Text(
                      _countLabel(state),
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.allowEditingSelection) _buildInputActions(state),
          if (state.sources.isNotEmpty) ...[
            const SizedBox(height: 6),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: isCompact ? 140 : 200),
              child: Scrollbar(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final file in state.sources)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                file.isFromVault ? Icons.lock_rounded : iconForFile(file.displayName),
                                size: 16,
                                color: file.isFromVault ? cs.primary : colorForFile(file.displayName),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      file.displayName,
                                      style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (file.isFromVault)
                                      Text(
                                        '${file.container!.displayName} • ${file.relativePath}',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          fontSize: 10,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              if (widget.allowEditingSelection)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 16),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: state.busy ? null : () => _removeSource(file),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.allowEditingSelection)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: state.busy ? null : _clearSources,
                  child: Text(
                    context.l10n.singleFileCryptoClearFilesButton,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
          ],
          if (widget.allowEditingSelection && _boxOpen(state)) ...[
            const SizedBox(height: 8),
            _buildTextBox(state),
          ],
        ],
      ),
    );
  }

  // ── DESTINATION FOLDER CARD ────────────────────────────────────────────────

  Widget _buildDestinationFolderCard(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isCompact,
  }) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            state.destination?.isVault == true ? Icons.lock_rounded : Icons.folder_outlined,
            size: AppIconSize.small,
            color: cs.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        context.l10n.destinationFolderLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                    if (state.destinationIsDefault) ...[
                      const SizedBox(width: 6),
                      const DefaultFolderBadge(),
                    ],
                  ],
                ),
                Text(
                  state.destination?.displayName ?? context.l10n.noFolderSelectedLabel,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (widget.allowEditingSelection) ...[
            const SizedBox(width: 6),
            Flexible(
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: state.busy ? null : _pickDestination,
                child: Text(
                  state.destinationIsDefault
                      ? context.l10n.chooseDifferentFolderButton
                      : context.l10n.chooseFolderButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── CRYPTO PARAMETERS & OPTIONS ───────────────────────────────────────────

  Widget _buildCryptoParams(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
    bool isEncrypt, {
    required bool isCompact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AutofillGroup(
          onDisposeAction: AutofillContextAction.cancel,
          child: TextField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            enabled: !state.busy,
            // Encrypting means choosing a new passphrase, not entering a saved one.
            autofillHints: isEncrypt ? null : const <String>[AutofillHints.password],
            textInputAction: isEncrypt && _obscure ? TextInputAction.next : TextInputAction.done,
            onSubmitted: (_) => isEncrypt && _obscure ? _confirmFocus.requestFocus() : _run(),
            decoration: InputDecoration(
              isDense: isCompact,
              labelText: context.l10n.passwordFieldLabel,
              prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
              suffixIcon: PasswordVisibilityToggle(
                obscured: _obscure,
                onToggle: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ),
        // A mistyped passphrase cannot be recovered from, so a hidden one is typed twice.
        if (isEncrypt && _obscure) ...[
          const SizedBox(height: 8),
          TextField(
            key: const Key('cryptoConfirmPassword'),
            controller: _confirmCtrl,
            focusNode: _confirmFocus,
            obscureText: true,
            obscuringCharacter: '*',
            enabled: !state.busy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _run(),
            decoration: InputDecoration(
              isDense: isCompact,
              labelText: context.l10n.confirmPasswordFieldLabelTitleCase,
              prefixIcon: Icon(Icons.key_rounded, size: 20, color: cs.primary),
            ),
          ),
        ],
        const SizedBox(height: 8),
        // age has no keyfiles, so a note takes the picker's place.
        if (isEncrypt && state.cipher.isAge)
          Text(
            context.l10n.agePassphraseOnly,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          )
        else
          KeyfilesPicker(
            keyfiles: state.keyfiles,
            picking: state.pickingKeyfiles,
            onPick: () => _suppressLock(
              () => ref
                  .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                  .pickKeyfiles(),
            ),
            onRemove: (k) => ref
                .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                .removeKeyfile(k),
            enabled: !state.busy,
          ),
        if (isEncrypt) ...[
          const SizedBox(height: 8),
          OptionPickerTile<StandaloneCipher>(
            label: context.l10n.singleFileCryptoCipherLabel,
            value: state.cipher,
            prefixIcon: Icons.security_rounded,
            options: StandaloneCipher.values
                .where((c) => c.isPickable)
                .map((c) => SelectOption(value: c, label: c.label))
                .toList(),
            onChanged: state.busy
                ? (_) {}
                : (val) => ref
                    .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                    .setCipher(val),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              state.cipher == StandaloneCipher.aesCrypt
                  ? context.l10n.cryptoCipherNoteAesCrypt
                  : state.cipher.isAge
                      ? context.l10n.cryptoCipherNoteAge
                      : context.l10n.cryptoCipherNoteVxenc,
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          // Typed text has no original to delete.
          if (state.sources.isNotEmpty || !_boxOpen(state))
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: isCompact,
              value: state.deleteOriginal,
              onChanged: state.busy
                  ? null
                  : (v) => ref
                      .read(singleFileCryptoProvider(widget.initialSources, widget.initialDestination, widget.initialDirection).notifier)
                      .setDeleteOriginal(v),
              title: Text(
                context.l10n.singleFileCryptoDeleteOriginalLabel,
                style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          if (state.cipher.isAge && _itemCount(state) == 1)
            OutlinedButton.icon(
              onPressed: state.busy ? null : _showQrCode,
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: Text(context.l10n.qrBackupButton),
            ),
        ],
      ],
    );
  }

  // ── PROGRESS & SUBMIT BUTTON ──────────────────────────────────────────────

  Widget _buildProgressAndSubmit(
    SingleFileCryptoState state,
    ColorScheme cs,
    TextTheme textTheme,
    bool isEncrypt,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.busy && _itemCount(state) > 1) ...[
          const SizedBox(height: 4),
          Text(
            context.l10n.singleFileCryptoBatchProgressLabel(state.currentIndex, _itemCount(state)),
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (state.progressTotal != null) ...[
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: state.progressTotal! > 0 ? (state.progressDone ?? 0) / state.progressTotal! : null,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.splitJoinOperationProgress(
              formatBytes(state.progressDone ?? 0),
              formatBytes(state.progressTotal!),
            ),
            style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 8),
          InlineErrorBanner(state.error!),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: state.busy ? null : _run,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
          child: state.busy
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(cs.onPrimary),
                  ),
                )
              : Text(
                  _actionLabel(state),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
