import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/tool_tab_scope.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';

import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/filesystem/illegal_char_input_formatter.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/filesystem/name_validation.dart';
import 'package:vaultexplorer/core/utils/sensitive_clipboard.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/data/services/password_interchange/google_auth_migration_codec.dart';
import 'package:vaultexplorer/features/authenticator/widgets/qr_scanner_screen.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_controller.dart';

import '../../core/filesystem/filesystem_type.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';

class VaultItemEditScreen extends ConsumerStatefulWidget {
  final MountedContainer container;
  final VaultItemType type;
  final VaultItem? existing; // null = new item

  final String? filePath; // Path if editing existing
  final String currentDirPath; // Destination dir if creating new

  const VaultItemEditScreen({
    super.key,
    required this.container,
    required this.type,
    this.existing,
    this.filePath,
    required this.currentDirPath,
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
  late final FilesystemType _fsType;
  bool _isInitialized = false; // Flag to track initialization

  // Track initial values to determine if actual text edits occurred
  late final String _initialTitle;
  late final Map<String, String> _initialFieldValues;
  bool _wasDirty = false;

   Future<void> _scanQrCode() async {
    final scannedUri = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (scannedUri == null || !mounted) return;

try {
      if (scannedUri.trim().startsWith('otpauth-migration://')) {
        final decoded = await const GoogleAuthMigrationCodec().decode(
          Uint8List.fromList(utf8.encode(scannedUri.trim())),
        );
        if (decoded.records.isEmpty) {
          showAppSnackBar(context, message: context.l10n.invalidQrCodeError, tone: AppBannerTone.error);
          return;
        }
        final record = decoded.records.first;
        setState(() {
          _ctrls['totp_secret']?.text = record.fields['totp_secret'] ?? '';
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
        _ctrls['totp_secret']?.text = secret;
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

  Future<void> _copySecret(VaultField field, String value) async {
    await ref.read(sensitiveClipboardProvider).copy(value);
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: context.l10n.copiedSuffix(field.label),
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
    }
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_onTextChanged);
    _titleCtrl.dispose();
    for (final c in _ctrls.values) {
      c.removeListener(_onTextChanged);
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
    return false;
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
    return true;
  }

  Future<void> _save() async {
    if (!_validate()) return;

    final fieldMap = {
      for (final f in _fields) f.key: _ctrls[f.key]?.text.trim() ?? '',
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
        );

    if (!mounted) return;

    if (finalPath != null) {
      Navigator.pop(context, finalPath);
    } else {
      _showSnack(context.l10n.failedToSaveCheckMounted);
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
            ...(_fields.where(_isFieldVisible).map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FieldInput(
                  field: f,
                  controller: _ctrls[f.key]!,
                  revealed: _revealed[f.key] ?? false,
                  onToggleReveal: () => setState(
                    () => _revealed[f.key] = !(_revealed[f.key] ?? false),
                  ),
                  onCopy: () => _copySecret(f, _ctrls[f.key]!.text),
                  onScanQr: f.key == 'totp_secret' ? _scanQrCode : null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            )),

            // ── Custom fields hint ────────────────────────────────────────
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
                  if (onScanQr != null && !PlatformFeatures.isDesktop)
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
