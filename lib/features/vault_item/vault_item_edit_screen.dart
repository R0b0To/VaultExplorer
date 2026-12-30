import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';

import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/filesystem/illegal_char_input_formatter.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/filesystem/name_validation.dart';
import 'package:vaultexplorer/core/utils/sensitive_clipboard.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/data/services/password_interchange/google_auth_migration_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/otpauth_uri_list_codec.dart';
import 'package:vaultexplorer/features/qr_scan/widgets/qr_code_source.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_controller.dart';
import 'package:vaultexplorer/features/vault_item/widgets/login_extras_cards.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;
import 'package:vaultexplorer/core/models/tool_models.dart' show CryptoSourceItem;
import 'package:vaultexplorer/core/widgets/layout/desktop_panel_route.dart';
import 'package:vaultexplorer/features/vault_picker/vault_file_picker_sheet.dart';

import '../../core/filesystem/filesystem_type.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';

class VaultItemEditScreen extends ConsumerStatefulWidget {
  final MountedContainer container;
  final VaultItemType type;
  final VaultItem? existing; // null = new item

  final String? filePath; // Path if editing existing
  final String currentDirPath; // Destination dir if creating new
  /// Text of an authenticator QR code already scanned, filled in on opening.
  final String? initialQrText;

  const VaultItemEditScreen({
    super.key,
    required this.container,
    required this.type,
    this.existing,
    this.filePath,
    required this.currentDirPath,
    this.initialQrText,
  });

  @override
  ConsumerState<VaultItemEditScreen> createState() =>
      _VaultItemEditScreenState();
}

class _VaultItemEditScreenState extends ConsumerState<VaultItemEditScreen> {
  late final TextEditingController _titleCtrl;
  late final List<VaultField> _fields;
  final Map<String, TextEditingController> _ctrls = {};
  final Map<String, bool> _revealed = {};
  final List<_CustomFieldDraft> _custom = [];
  // Rows the user deleted; their controllers are disposed with the screen.
  final List<_CustomFieldDraft> _removedCustom = [];
  late final List<(String, String, bool)> _initialCustom;

  // A login's further websites, passkeys marked for removal and files.
  final List<TextEditingController> _websites = [];
  final List<TextEditingController> _removedWebsites = [];
  late final List<String> _initialWebsites;
  late final List<LoginPasskey> _passkeys;
  final Set<int> _removedPasskeys = {};
  late final List<ItemAttachment> _initialAttachments;
  List<ItemAttachment> _attachments = const [];
  bool _attaching = false;
  late final FilesystemType _fsType;
  bool _isInitialized = false; // Flag to track initialization

  // Track initial values to determine if actual text edits occurred
  late final String _initialTitle;
  late final Map<String, String> _initialFieldValues;
  bool _wasDirty = false;

   Future<void> _scanQrCode() async {
    final scannedUri = await scanQrCode(context);
    if (scannedUri == null || !mounted) return;
    await _applyQrText(scannedUri);
  }

  Future<void> _applyQrText(String scannedUri) async {

try {
      if (scannedUri.trim().startsWith('otpauth-migration://')) {
        final decoded = await const GoogleAuthMigrationCodec().decode(
          Uint8List.fromList(utf8.encode(scannedUri.trim())),
        );
        if (!mounted) return;
        if (decoded.records.isEmpty) {
          showAppSnackBar(context, message: context.l10n.invalidQrCodeError, tone: AppBannerTone.error);
          return;
        }
        final record = decoded.records.first;
        var secretValue = record.fields['totp_secret'] ?? '';
        if (widget.type == VaultItemType.password) {
          final line = await const OtpAuthUriListCodec().encode([record]);
          secretValue = loginTotpValue(utf8.decode(line));
          if (!mounted) return;
        }
        setState(() {
          _ctrls['totp_secret']?.text = secretValue;
          if (_titleCtrl.text.isEmpty) _titleCtrl.text = record.title;
          if (_ctrls['issuer'] != null) _ctrls['issuer']!.text = record.fields['issuer'] ?? '';
          if (_ctrls['account'] != null) _ctrls['account']!.text = record.fields['account'] ?? '';
          if (_ctrls['totp_type'] != null) _ctrls['totp_type']!.text = record.fields['totp_type'] ?? 'totp';
          if (_ctrls['totp_algorithm'] != null) _ctrls['totp_algorithm']!.text = record.fields['totp_algorithm'] ?? 'SHA1';
          if (_ctrls['totp_digits'] != null) _ctrls['totp_digits']!.text = record.fields['totp_digits'] ?? '6';
          if (_ctrls['totp_period'] != null) _ctrls['totp_period']!.text = record.fields['totp_period'] ?? '30';
          if (_ctrls['hotp_counter'] != null) _ctrls['hotp_counter']!.text = record.fields['hotp_counter'] ?? '0';
        });
        _onTextChanged();
       showAppSnackBar(
          context,
          message: decoded.records.length > 1
              ? context.l10n.authenticatorSingleAccountImportedHint(record.title)
              : context.l10n.qrCodeScannedSuccess,
          tone: AppBannerTone.success,
        );
        return;
      }

      final uri = Uri.parse(scannedUri);
      final qp = uri.queryParameters;
      final secret = qp['secret'] ?? scannedUri;
      String issuer = qp['issuer'] ?? '';

      final pathLabel = Uri.decodeComponent(uri.path.replaceFirst(RegExp(r'^/'), ''));
      String account = '';
      if (pathLabel.contains(':')) {
        final parts = pathLabel.split(':');
        if (issuer.isEmpty) issuer = parts.first.trim();
        account = parts.sublist(1).join(':').trim();
      } else {
        account = pathLabel.trim();
      }

      setState(() {
        _ctrls['totp_secret']?.text = widget.type == VaultItemType.password
            ? loginTotpValue(scannedUri)
            : secret;
        if (_titleCtrl.text.isEmpty) {
          _titleCtrl.text = issuer.isNotEmpty ? issuer : account;
        }
        if (_ctrls['issuer'] != null && _ctrls['issuer']!.text.isEmpty && issuer.isNotEmpty) {
          _ctrls['issuer']!.text = issuer;
        }
        if (_ctrls['account'] != null && _ctrls['account']!.text.isEmpty && account.isNotEmpty) {
          _ctrls['account']!.text = account;
        }
        if (_ctrls['totp_type'] != null) {
          final kind = OtpKind.fromFieldValue(uri.host);
          _ctrls['totp_type']!.text = kind.wireName;
        }
        if (_ctrls['totp_algorithm'] != null && qp.containsKey('algorithm')) {
          _ctrls['totp_algorithm']!.text = TotpAlgorithm.fromFieldValue(qp['algorithm']).wireName;
        }
        if (_ctrls['totp_digits'] != null && qp.containsKey('digits')) {
          _ctrls['totp_digits']!.text = qp['digits']!;
        }
        if (_ctrls['totp_period'] != null && qp.containsKey('period')) {
          _ctrls['totp_period']!.text = qp['period']!;
        }
        if (_ctrls['hotp_counter'] != null && qp.containsKey('counter')) {
          _ctrls['hotp_counter']!.text = qp['counter']!;
        }
      });
      _onTextChanged();
      showAppSnackBar(context, message: context.l10n.qrCodeScannedSuccess, tone: AppBannerTone.success);
    } catch (_) {
      showAppSnackBar(context, message: context.l10n.invalidQrCodeError, tone: AppBannerTone.error);
    }
  }

  Future<void> _copyValue(String label, String value) async {
    await ref.read(sensitiveClipboardProvider).copy(value);
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: context.l10n.copiedSuffix(label),
      tone: AppBannerTone.success,
    );
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;

    _fsType = resolveFilesystemType(widget.container);
    _initialTitle = existing?.title ?? '';
    _titleCtrl = TextEditingController(text: _initialTitle);
    _titleCtrl.addListener(_onTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      final existing = widget.existing;

      // Safely access context.l10n here
      _fields = VaultItemTemplate.fieldsFor(
        widget.type,
        context.l10n,
      ).map((t) => VaultField.fromTemplate(t, existing?.fields ?? {})).toList();

      _initialFieldValues = {};
      for (final f in _fields) {
        final val = f.value;
        _initialFieldValues[f.key] = val;

        final ctrl = TextEditingController(text: val);
        ctrl.addListener(_onTextChanged);
        _ctrls[f.key] = ctrl;
        _revealed[f.key] = false;
      }

      for (final f in existing?.customFields() ?? const <VaultField>[]) {
        _custom.add(
          _newDraft(
            label: f.label,
            value: f.value,
            hidden: f.type == FieldType.secret,
          ),
        );
      }
      _initialCustom = _customSnapshot();

      final existingFields = existing?.fields ?? const <String, String>{};
      if (widget.type == VaultItemType.password) {
        final main = (existingFields[kUrlFieldKey] ?? '').trim();
        for (final url in websitesOf(existingFields)) {
          if (url != main) _websites.add(_newWebsite(url));
        }
      }
      _initialWebsites = _websiteSnapshot();
      _passkeys = passkeysOf(existingFields);
      _initialAttachments = existing?.attachments ?? const [];
      _attachments = _initialAttachments;

      final qrText = widget.initialQrText;
      if (qrText != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_applyQrText(qrText));
        });
      }
    }
  }

  _CustomFieldDraft _newDraft({
    String label = '',
    String value = '',
    bool hidden = false,
  }) {
    final draft = _CustomFieldDraft(label: label, value: value, hidden: hidden);
    draft.label.addListener(_onTextChanged);
    draft.value.addListener(_onTextChanged);
    return draft;
  }

  List<(String, String, bool)> _customSnapshot() => [
    for (final d in _custom) (d.label.text, d.value.text, d.hidden),
  ];

  TextEditingController _newWebsite([String value = '']) =>
      TextEditingController(text: value)..addListener(_onTextChanged);

  List<String> _websiteSnapshot() => [
    for (final c in _websites)
      if (c.text.trim().isNotEmpty) c.text.trim(),
  ];

  /// Applies a change that isn't a text edit, which [_onTextChanged] can't see.
  void _applyChange(VoidCallback change) {
    setState(() {
      change();
      _wasDirty = _isDirty;
    });
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_onTextChanged);
    _titleCtrl.dispose();
    for (final c in _ctrls.values) {
      c.removeListener(_onTextChanged);
      c.dispose();
    }
    for (final d in [..._custom, ..._removedCustom]) {
      d.dispose();
    }
    for (final c in [..._websites, ..._removedWebsites]) {
      c.dispose();
    }
    super.dispose();
  }

  // Determines if the form's current values differ from the initial ones
  bool get _isDirty {
    if (_titleCtrl.text != _initialTitle) return true;
    for (final f in _fields) {
      final currentVal = _ctrls[f.key]?.text ?? '';
      final initialVal = _initialFieldValues[f.key] ?? '';
      if (currentVal != initialVal) return true;
    }
    return !listEquals(_customSnapshot(), _initialCustom) ||
        !listEquals(_websiteSnapshot(), _initialWebsites) ||
        _removedPasskeys.isNotEmpty ||
        !listEquals(_attachments, _initialAttachments);
  }

  // Only triggers setState when transitioning between dirty and clean states
  void _onTextChanged() {
    final currentlyDirty = _isDirty;
    if (currentlyDirty != _wasDirty) {
      setState(() {
        _wasDirty = currentlyDirty;
      });
    }
  }

  bool get _isNew => widget.existing == null;

  /// The title doubles as the on-disk file name (with `.{type}` appended —
  /// see [_save]), so it's validated as one here rather than mutated. See
  /// docs/architecture.md ADR-002: this used to run through
  /// `sanitizeFatFileName`, which silently rewrote illegal characters —
  /// the title displayed in the UI and the name actually saved to disk
  /// were both derived from the user's input, but no longer matched each
  /// other. Now an invalid title is rejected with the specific reason
  /// instead.
  bool _validate() {
    if (_titleCtrl.text.isEmpty) {
      _showSnack(context.l10n.titleRequired);
      return false;
    }
    final desiredName = '${_titleCtrl.text}.${widget.type.name}';
    final result = validateEntryName(
      desiredName,
      _fsType,
      entryType: EntryType.file,
      l10n: context.l10n,
    );
    if (result.issues.isNotEmpty) {
      _showSnack(result.issues.first.message);
      return false;
    }
    return _validateCustomFields();
  }

  /// A custom field's name is its storage key, so it has to be unique.
  bool _validateCustomFields() {
    final seen = <String>{};
    for (final d in _custom) {
      final name = d.label.text.trim();
      if (name.isEmpty) {
        if (d.value.text.isEmpty) continue; // an untouched row is dropped
        _showSnack(context.l10n.customFieldNameRequired);
        return false;
      }
      if (isReservedFieldKey(widget.type, name) || !seen.add(name)) {
        _showSnack(context.l10n.customFieldNameInUse(name));
        return false;
      }
    }
    return true;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final fileIoApi = ref.read(vaultFileIoApiProvider);

    final fieldMap = {
      for (final f in _fields) f.key: _ctrls[f.key]?.text.trim() ?? '',
    };

    final named = [
      for (final d in _custom)
        if (d.label.text.trim().isNotEmpty) d,
    ];
    // Values are kept exactly as typed or imported.
    final customFields = {
      for (final d in named) d.label.text.trim(): d.value.text,
    };
    final hiddenFields = {
      for (final d in named)
        if (d.hidden) d.label.text.trim(),
    };

    final finalPath = await ref
        .read(vaultItemEditProvider(widget.container.volId).notifier)
        .save(
          container: widget.container,
          type: widget.type,
          existing: widget.existing,
          filePath: widget.filePath,
          currentDirPath: widget.currentDirPath,
          newTitle: _titleCtrl.text,
          fieldMap: fieldMap,
          customFields: customFields,
          hiddenFields: hiddenFields,
          extraWebsites: widget.type == VaultItemType.password ? _websiteSnapshot() : null,
          removedPasskeys: _removedPasskeys,
          attachments: _attachments,
        );

    if (!mounted) return;

    if (finalPath != null) {
      Navigator.pop(context, finalPath);
    } else {
      final rootFull = await fileIoApi.isRootDirectoryFull(widget.container);
      if (!mounted) return;
      _showSnack(
        rootFull
            ? context.l10n.rootFolderFull
            : context.l10n.failedToSaveCheckMounted,
      );
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_wasDirty) return true;

    return showAppConfirmDialog(
      context,
      title: context.l10n.discardChangesTitle,
      message: context.l10n.discardChangesMessage,
      confirmLabel: context.l10n.discard,
      cancelLabel: context.l10n.keepEditing,
      isDestructive: true,
    );
  }

  bool _isFieldVisible(VaultField f) {
    if (widget.type != VaultItemType.authenticator) return true;
    final currentType = (_ctrls['totp_type']?.text.trim().toLowerCase() ?? 'totp');
    final isHotp = currentType == 'hotp';
    final isSteam = currentType == 'steam';

    if (f.key == 'hotp_counter') {
      return isHotp || (_ctrls['hotp_counter']?.text.isNotEmpty ?? false);
    }
    if (f.key == 'totp_period') {
      return !isHotp && !isSteam;
    }
    if (isSteam) {
      if (f.key == 'totp_algorithm' || f.key == 'totp_digits') {
        return false;
      }
    }
    return true;
  }

  void _showSnack(String msg) {
    showAppSnackBar(context, message: msg, tone: AppBannerTone.error);
  }

  Future<void> _attachFiles() async {
    final fromDevice = await showDeviceOrVaultChooserSheet(
      context: context,
      sheetTitle: context.l10n.attachFileButton,
      deviceTitle: context.l10n.singleFileCryptoFromDeviceTitle,
      deviceSubtitle: context.l10n.singleFileCryptoFromDeviceSubtitle,
      vaultTitle: context.l10n.singleFileCryptoFromVaultTitle,
      vaultSubtitle: context.l10n.singleFileCryptoFromVaultSubtitle,
    );
    if (fromDevice == null || !mounted) return;
    setState(() => _attaching = true);
    try {
      await (fromDevice ? _attachFromDevice() : _attachFromVault());
    } finally {
      if (mounted) setState(() => _attaching = false);
    }
  }

  Future<void> _attachFromDevice() async {
    final files = await ref
        .read(sessionLockControllerProvider)
        .withLockSuppression(() => ref.read(vaultLifecycleApiProvider).pickCryptoFiles());
    for (final file in files) {
      if (!mounted) return;
      await _attach(file.displayName, (room) async {
        try {
          return await ref
              .read(vaultHashApiProvider)
              .readExternalFileBytes(file.uri, maxBytes: room);
        } catch (e) {
          if ('$e'.contains('too large')) throw const _AttachmentTooLarge();
          rethrow;
        }
      });
    }
  }

  /// Files of the vault this item lives in. Their bytes go straight from the
  /// vault into the item, never through device storage.
  Future<void> _attachFromVault() async {
    final files = await Navigator.push<List<CryptoSourceItem>>(
      context,
      desktopPanelRoute<List<CryptoSourceItem>>(
        context,
        (_) => VaultFilePickerSheet(mountedContainers: [widget.container]),
      ),
    );
    for (final file in files ?? const <CryptoSourceItem>[]) {
      if (!mounted) return;
      final path = file.relativePath!;
      await _attach(file.displayName, (room) async {
        final io = ref.read(vaultFileIoApiProvider);
        // Asked first, so a big video is never pulled into memory.
        if (await io.getFileSize(widget.container, path) > room) {
          throw const _AttachmentTooLarge();
        }
        return io.readWholeFile(widget.container, path);
      });
    }
  }

  /// Adds one picked file. [read] is given the bytes still free in the item,
  /// and returns null or throws when the file can't be read.
  Future<void> _attach(String pickedName, Future<Uint8List?> Function(int room) read) async {
    const limitMb = kMaxAttachmentBytes ~/ (1024 * 1024);
    final room = kMaxAttachmentBytes - attachmentsSize(_attachments);
    Uint8List? bytes;
    var tooLarge = false;
    try {
      bytes = await read(room);
    } on _AttachmentTooLarge {
      tooLarge = true;
    } catch (e) {
      // Reported below as a file that couldn't be read.
      logSwallowed('VaultItemEditScreen.attach', e, expected: true);
    }
    if (!mounted) return;
    if (bytes != null) tooLarge = bytes.length > room;
    if (tooLarge) {
      _showSnack(context.l10n.attachmentsTooLarge(limitMb));
    } else if (bytes == null) {
      _showSnack(context.l10n.attachmentReadFailed(pickedName));
    } else {
      final name = uniqueAttachmentName(
        _attachments.map((a) => a.name),
        safeFileName(pickedName),
      );
      _applyChange(
        () => _attachments = [..._attachments, ItemAttachment.fromBytes(name, bytes!)],
      );
    }
  }

  List<Widget> _websiteInputs() => [
    for (final ctrl in _websites)
      Padding(
        key: ObjectKey(ctrl),
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: ctrl,
          enableSuggestions: false,
          autocorrect: false,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: context.l10n.additionalWebsiteLabel,
            suffixIcon: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _applyChange(() {
                _websites.remove(ctrl);
                _removedWebsites.add(ctrl);
              }),
              tooltip: context.l10n.remove,
            ),
          ),
        ),
      ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => _applyChange(() => _websites.add(_newWebsite())),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.l10n.addWebsiteButton),
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final editState = ref.watch(vaultItemEditProvider(widget.container.volId));
    if (editState.isContainerLocked) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(),
      );
    }
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_wasDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldDiscard = await _confirmDiscard();
        if (shouldDiscard && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: CaptionScaffold(
        appBar: AppBar(
          // A tool tab's compact header only shows an explicit leading button.
          leading: ToolTabScope.maybeOf(context) != null
              ? const BackButton()
              : null,
          title: Text(
            _isNew
                ? context.l10n.newTypeTitle(widget.type.label(context.l10n))
                : context.l10n.editItemTitle(widget.existing!.title),
          ),
          actions: [
            if (editState.saving)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            else
              TextButton(
                onPressed: _save,
                child: Text(
                  context.l10n.save,
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            // ── Title ───────────────────────────────────────────────────────
            SectionLabel(context.l10n.titleSectionLabel),
            TextField(
              controller: _titleCtrl,
              autofocus: _isNew,
              enableSuggestions: false,
              autocorrect: false,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [IllegalCharacterInputFormatter(_fsType)],
              decoration: InputDecoration(
                hintText: context.l10n.typeNameHint(
                  widget.type.label(context.l10n),
                ),
                prefixIcon: Icon(
                  Icons.label_outline_rounded,
                  size: AppIconSize.small,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),

            const SizedBox(height: 24),
            SectionLabel(context.l10n.fieldsSectionLabel),

            // ── Fields ──────────────────────────────────────────────────────
            for (final f in _fields.where(_isFieldVisible)) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FieldInput(
                  field: f,
                  controller: _ctrls[f.key]!,
                  revealed: _revealed[f.key] ?? false,
                  onToggleReveal: () => setState(
                    () => _revealed[f.key] = !(_revealed[f.key] ?? false),
                  ),
                  onCopy: () => _copyValue(f.label, _ctrls[f.key]!.text),
                  onScanQr: f.key == 'totp_secret' ? _scanQrCode : null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (f.key == kUrlFieldKey && widget.type == VaultItemType.password)
                ..._websiteInputs(),
            ],

            // ── Passkeys ────────────────────────────────────────────────────
            if (_passkeys.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionLabel(context.l10n.passkeysSectionLabel),
              if (_removedPasskeys.length < _passkeys.length)
                PasskeyCard(
                  passkeys: [
                    for (final p in _passkeys)
                      if (!_removedPasskeys.contains(p.slot)) p,
                  ],
                  onRemove: (p) => _applyChange(() => _removedPasskeys.add(p.slot)),
                ),
              if (_removedPasskeys.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    context.l10n.passkeyRemovalHint,
                    style: textTheme.bodySmall?.copyWith(color: cs.error),
                  ),
                ),
              const SizedBox(height: 12),
            ],

            // ── Attachments ─────────────────────────────────────────────────
            if (widget.type == VaultItemType.password || _attachments.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionLabel(context.l10n.attachmentsSectionLabel),
              if (_attachments.isNotEmpty)
                AttachmentCard(
                  attachments: _attachments,
                  actionIcon: Icons.delete_outline_rounded,
                  actionTooltip: context.l10n.remove,
                  onAction: (a) => _applyChange(
                    () => _attachments = [
                      for (final other in _attachments)
                        if (!identical(other, a)) other,
                    ],
                  ),
                ),
              if (widget.type == VaultItemType.password)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _attaching ? null : _attachFiles,
                    icon: const Icon(Icons.attach_file_rounded),
                    label: Text(context.l10n.attachFileButton),
                  ),
                ),
            ],

            // ── Custom fields ───────────────────────────────────────────────
            if (_custom.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionLabel(context.l10n.customFieldsSectionLabel),
              for (final d in _custom)
                _CustomFieldInput(
                  key: ObjectKey(d),
                  draft: d,
                  onToggleReveal: () =>
                      setState(() => d.revealed = !d.revealed),
                  // It stays readable until the eye is tapped: a masked field
                  // is one line, and pasting a key into it would flatten it.
                  onHiddenChanged: (hidden) => _applyChange(() {
                    d.hidden = hidden;
                    d.revealed = true;
                  }),
                  onCopy: () => _copyValue(
                    d.label.text.trim().isEmpty
                        ? context.l10n.customFieldValueLabel
                        : d.label.text.trim(),
                    d.value.text,
                  ),
                  onRemove: () => _applyChange(() {
                    _custom.remove(d);
                    _removedCustom.add(d);
                  }),
                ),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _applyChange(() => _custom.add(_newDraft())),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.addCustomField),
              ),
            ),

            // ── Storage hint ────────────────────────────────────────────────
            const SizedBox(height: 8),
            Center(
              child: Text(
                context.l10n.encryptedStorageHint,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttachmentTooLarge implements Exception {
  const _AttachmentTooLarge();
}

// ── Custom field ──────────────────────────────────────────────────────────────

class _CustomFieldDraft {
  final TextEditingController label;
  final TextEditingController value;
  bool hidden;
  bool revealed = false;

  _CustomFieldDraft({
    required String label,
    required String value,
    required this.hidden,
  }) : label = TextEditingController(text: label),
       value = TextEditingController(text: value);

  void dispose() {
    label.dispose();
    value.dispose();
  }
}

class _CustomFieldInput extends StatelessWidget {
  final _CustomFieldDraft draft;
  final VoidCallback onToggleReveal;
  final ValueChanged<bool> onHiddenChanged;
  final VoidCallback onCopy;
  final VoidCallback onRemove;

  const _CustomFieldInput({
    super.key,
    required this.draft,
    required this.onToggleReveal,
    required this.onHiddenChanged,
    required this.onCopy,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final obscure = draft.hidden && !draft.revealed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: draft.label,
                  enableSuggestions: false,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: context.l10n.customFieldNameLabel,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: onRemove,
                tooltip: context.l10n.remove,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // An obscured TextField can only be one line, and editing a longer
          // value there (a private key, say) would drop its line breaks. The
          // rebuild on each change of the value keeps that check current.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: draft.value,
            builder: (context, text, _) => TextField(
              controller: draft.value,
              obscureText: obscure,
              readOnly: obscure && text.text.contains('\n'),
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              maxLines: obscure ? 1 : null,
              keyboardType: obscure
                  ? TextInputType.visiblePassword
                  : TextInputType.multiline,
              decoration: InputDecoration(
                labelText: context.l10n.customFieldValueLabel,
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (draft.hidden)
                      PasswordVisibilityToggle(
                        obscured: !draft.revealed,
                        onToggle: onToggleReveal,
                      ),
                    IconButton(
                      icon: Icon(Icons.copy_rounded, size: AppIconSize.small),
                      onPressed: onCopy,
                      tooltip: context.l10n.copy,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SwitchListTile(
            value: draft.hidden,
            onChanged: onHiddenChanged,
            title: Text(context.l10n.customFieldHideValue),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ],
      ),
    );
  }
}

// ── Field input widget ────────────────────────────────────────────────────────

class _FieldInput extends StatelessWidget {
  final VaultField field;
  final TextEditingController controller;
  final bool revealed;
  final VoidCallback onToggleReveal;
  final VoidCallback onCopy;
  final VoidCallback? onScanQr;
  final ValueChanged<String>? onChanged;

  const _FieldInput({
    required this.field,
    required this.controller,
    required this.revealed,
    required this.onToggleReveal,
    required this.onCopy,
    this.onScanQr,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSecret = field.type == FieldType.secret;
    final isMultiline = field.type == FieldType.multiline;
    final isSelect = field.type == FieldType.select;
    final obscure = isSecret && !revealed;

    if (isSelect && field.options != null && field.options!.isNotEmpty) {
      final currentText = controller.text.trim();
      final matchingOption = field.options!.cast<VaultFieldOption?>().firstWhere(
        (opt) =>
            opt != null &&
            (opt.value.toLowerCase() == currentText.toLowerCase() ||
                opt.value.toLowerCase() ==
                    currentText.toLowerCase().replaceAll(RegExp(r'[\s\-_]'), '')),
        orElse: () => null,
      );

      final selectedValue = matchingOption?.value ??
          (currentText.isNotEmpty
              ? currentText
              : (field.defaultValue ?? field.options!.first.value));

      final items = [
        for (final opt in field.options!)
          DropdownMenuItem<String>(
            value: opt.value,
            child: Text(opt.label),
          ),
        if (matchingOption == null &&
            currentText.isNotEmpty &&
            !field.options!.any((o) => o.value == currentText))
          DropdownMenuItem<String>(
            value: currentText,
            child: Text(currentText),
          ),
      ];

      return DropdownButtonFormField<String>(
        key: ValueKey('${field.key}_$selectedValue'),
        initialValue: selectedValue,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: field.label,
        ),
        items: items,
        onChanged: (newVal) {
          if (newVal != null) {
            controller.text = newVal;
            onChanged?.call(newVal);
          }
        },
      );
    }

    return TextField(
      controller: controller,
      obscureText: obscure,
      enableSuggestions: false,
      autocorrect: false,
      maxLines: isMultiline ? null : 1,
      minLines: isMultiline ? 12 : 1,
      keyboardType: _keyboardType(field.type),
      textCapitalization: field.type == FieldType.multiline
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: field.label,
        suffixIcon: isSecret
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasswordVisibilityToggle(
                    obscured: !revealed,
                    onToggle: onToggleReveal,
                  ),
                  IconButton(
                    icon: Icon(Icons.copy_rounded, size: AppIconSize.small),
                    onPressed: onCopy,
                    tooltip: context.l10n.copy,
                  ),
                  if (onScanQr != null && PlatformFeatures.qrScan)
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                      onPressed: onScanQr,
                      tooltip: context.l10n.scanQrCodeTooltip,
                    ),
                ],
              )
            : null,
        alignLabelWithHint: isMultiline,
      ),
    );
  }

  TextInputType _keyboardType(FieldType type) => switch (type) {
    FieldType.email => TextInputType.emailAddress,
    FieldType.phone => TextInputType.phone,
    FieldType.url => TextInputType.url,
    FieldType.number => TextInputType.number,
    FieldType.multiline => TextInputType.multiline,
    _ => TextInputType.text,
  };
}
