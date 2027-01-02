import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/entry_conflict.dart';
import 'package:vaultexplorer/core/filesystem/filesystem_type.dart';
import 'package:vaultexplorer/core/filesystem/illegal_char_input_formatter.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/filesystem/name_validation.dart';
import 'package:vaultexplorer/core/filesystem/path_components.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/providers/vault_folder_picker.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/widgets/inputs/password_visibility_toggle.dart';
import 'package:vaultexplorer/core/models/archive_models.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';

extension ArchiveCompressionLevelL10n on ArchiveCompressionLevel {
  String localizedTitle(AppLocalizations l10n) => switch (this) {
        ArchiveCompressionLevel.store => l10n.archiveCompressionStoreTitle,
        ArchiveCompressionLevel.fast => l10n.archiveCompressionFastTitle,
        ArchiveCompressionLevel.normal => l10n.archiveCompressionNormalTitle,
        ArchiveCompressionLevel.ultra => l10n.archiveCompressionUltraTitle,
      };
}

extension ArchiveCompressionMethodL10n on ArchiveCompressionMethod {
}

/// Parameters confirmed by [CreateArchiveBottomSheet] to create an archive
/// immediately without routing through the clipboard.
class CreateArchiveRequest {
  final MountedContainer destContainer;
  final String destDirPath;
  final String archiveName;
  final String destPathInContainer;
  final ArchiveFormatType format;
  final String? passphrase;
  final bool encryptFilenames;
  final ArchiveCompressionLevel compressionLevel;
  final ArchiveCompressionMethod compressionMethod;
  final int splitSizeBytes;
  final bool deleteSourceAfter;

  const CreateArchiveRequest({
    required this.destContainer,
    required this.destDirPath,
    required this.archiveName,
    required this.destPathInContainer,
    required this.format,
    this.passphrase,
    this.encryptFilenames = false,
    required this.compressionLevel,
    this.compressionMethod = ArchiveCompressionMethod.auto,
    this.splitSizeBytes = 0,
    this.deleteSourceAfter = false,
  });
}

/// A modal bottom sheet for creating archives with modern layout, decoupled
/// name/extension, destination picker, security options, compression picker,
/// split volumes, and delete-original option.
class CreateArchiveBottomSheet extends ConsumerStatefulWidget {
  final MountedContainer container;
  final String currentDirPath;
  final List<RawEntry> existingEntries;
  final String suggestedName;
  final List<RawEntry> selectedEntries;
  final List<MountedContainer> availableContainers;
  final int? freeSpace;
  final Future<void> Function(CreateArchiveRequest request) onCreate;

  const CreateArchiveBottomSheet({
    super.key,
    required this.container,
    required this.currentDirPath,
    required this.existingEntries,
    required this.suggestedName,
    this.selectedEntries = const [],
    this.availableContainers = const [],
    this.freeSpace,
    required this.onCreate,
  });

  static Future<void> show(
    BuildContext context, {
    required MountedContainer container,
    required String currentDirPath,
    required List<RawEntry> existingEntries,
    required String suggestedName,
    List<RawEntry> selectedEntries = const [],
    List<MountedContainer> availableContainers = const [],
    int? freeSpace,
    required Future<void> Function(CreateArchiveRequest request) onCreate,
  }) {
    return showAdaptiveSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetContext) => CreateArchiveBottomSheet(
        container: container,
        currentDirPath: currentDirPath,
        existingEntries: existingEntries,
        suggestedName: suggestedName,
        selectedEntries: selectedEntries,
        availableContainers: availableContainers,
        freeSpace: freeSpace,
        onCreate: onCreate,
      ),
    );
  }

  @override
  ConsumerState<CreateArchiveBottomSheet> createState() =>
      _CreateArchiveBottomSheetState();
}

class _CreateArchiveBottomSheetState
    extends ConsumerState<CreateArchiveBottomSheet> {
  static const _selectableFormats = [
    ArchiveFormatType.zip,
    ArchiveFormatType.sevenZip,
    ArchiveFormatType.tar,
    ArchiveFormatType.tarGz,
    ArchiveFormatType.tarXz,
    ArchiveFormatType.tarZstd,
  ];

  static const _mb = 1024 * 1024;
  static const _fat32PartMb = 4095;
  static const _splitPresetsMb = [100, 500];

  late final TextEditingController _nameCtrl;
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();
  final TextEditingController _splitCustomCtrl = TextEditingController();

  late MountedContainer _destContainer;
  late String _destDirPath;
  late List<RawEntry> _destExistingEntries;
  int? _destFreeSpace;
  bool _loadingDestination = false;
  int _destLoadGeneration = 0;

  late FilesystemType _fsType;
  ArchiveFormatType _format = ArchiveFormatType.zip;
  ArchiveCompressionLevel _compressionLevel = ArchiveCompressionLevel.normal;
  ArchiveCompressionMethod _method =
      ArchiveFormatType.sevenZip.selectableCompressionMethods.first;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _encryptFilenames = false;
  bool _deleteSourceAfter = false;
  int _splitSizeBytes = 0;
  bool _splitCustom = false;

  List<NameValidationIssue> _issues = [];
  EntryConflictResult _conflict =
      const EntryConflictResult(EntryConflictKind.none, null);

  int get _totalSelectedBytes =>
      widget.selectedEntries.fold<int>(0, (sum, e) => sum + e.sizeBytes);

  bool get _hasPassword =>
      _format.supportsPassword && _passwordCtrl.text.isNotEmpty;

  bool get _passwordMatchesConfirm =>
      !_hasPassword || _passwordCtrl.text == _confirmPasswordCtrl.text;

  bool get _isValidName => _issues.isEmpty && !_conflict.isConflict;

  bool get _isStoring =>
      _compressionLevel == ArchiveCompressionLevel.store &&
      (_format == ArchiveFormatType.zip ||
          _format == ArchiveFormatType.sevenZip);

  bool get _canPickMethod =>
      _format.selectableCompressionMethods.isNotEmpty && !_isStoring;

  ArchiveCompressionMethod get _effectiveMethod =>
      _canPickMethod ? _method : ArchiveCompressionMethod.auto;

  bool get _supportsSplit => _format.supportsSplit;

  int? get _customSplitMb {
    final mb = int.tryParse(_splitCustomCtrl.text.trim());
    if (mb == null || mb < 1 || mb > _fat32PartMb) return null;
    return mb;
  }

  int get _effectiveSplitBytes {
    if (!_supportsSplit) return 0;
    if (_splitCustom) return (_customSplitMb ?? 0) * _mb;
    return _splitSizeBytes;
  }

  bool get _splitValid =>
      !_splitCustom || !_supportsSplit || _customSplitMb != null;

  bool get _hasEnoughSpace {
    if (_destFreeSpace == null || _destFreeSpace! < 0) return true;
    return _destFreeSpace! >= _totalSelectedBytes;
  }

  List<MountedContainer> get _pickableContainers {
    final seen = <int>{};
    final result = <MountedContainer>[];
    for (final c in widget.availableContainers) {
      if (!c.readOnly && seen.add(c.volId)) result.add(c);
    }
    if (!widget.container.readOnly && seen.add(widget.container.volId)) {
      result.insert(0, widget.container);
    }
    return result;
  }

  bool get _canCreate {
    final stem = _nameCtrl.text.trim();
    if (stem.isEmpty) return false;
    if (_loadingDestination) return false;
    if (_destContainer.readOnly) return false;
    if (!_isValidName) return false;
    if (!_hasEnoughSpace) return false;
    if (!_passwordMatchesConfirm) return false;
    if (!_splitValid) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    _destContainer = widget.container;
    _destDirPath = widget.currentDirPath;
    _destExistingEntries = widget.existingEntries;
    _destFreeSpace = widget.freeSpace;
    _fsType = resolveFilesystemType(_destContainer);

    final initialSuggested = widget.suggestedName;
    final dotIdx = initialSuggested.lastIndexOf('.');
    final stem = dotIdx > 0
        ? initialSuggested.substring(0, dotIdx)
        : initialSuggested;
    _nameCtrl = TextEditingController(text: stem);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _revalidate();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _splitCustomCtrl.dispose();
    super.dispose();
  }

  void _revalidate() {
    final stem = _nameCtrl.text.trim();
    final fullName = stem.isEmpty ? '' : '$stem.${_format.fileExtension}';
    final l10n = context.l10n;

    final nameResult = validateEntryName(
      fullName,
      _fsType,
      entryType: EntryType.file,
      l10n: l10n,
    );

    final conflictResult = fullName.isEmpty
        ? const EntryConflictResult(EntryConflictKind.none, null)
        : checkEntryConflict(
            candidateName: fullName,
            candidateIsDir: false,
            existingEntries: _destExistingEntries,
            caseSensitive: FilesystemRules.of(_fsType).caseSensitive,
          );

    setState(() {
      _issues = nameResult.issues;
      _conflict = conflictResult;
    });
  }

  Future<void> _pickDestination() async {
    final pickable = _pickableContainers;
    if (pickable.isEmpty) return;

    final buildPicker = ref.read(vaultFolderPickerProvider);
    if (buildPicker == null) return;

    final picker = buildPicker(
      mountedContainers: pickable,
      initialContainer: _destContainer,
      initialPath: _destDirPath,
      selectorLabel: (ctx) => ctx.l10n.storageLocationLabel,
    );

    final CryptoDestination? picked;
    if (prefersSheetDialog(context)) {
      final windowSize = MediaQuery.sizeOf(context);
      final dialogWidth = math.min(680.0, math.max(320.0, windowSize.width - 48));
      final dialogHeight =
          math.min(640.0, math.max(360.0, windowSize.height - 48));
      picked = await showDialog<CryptoDestination>(
        context: context,
        builder: (dialogContext) => Dialog(
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          child: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: MediaQuery(
              data: MediaQuery.of(dialogContext).copyWith(
                size: Size(dialogWidth, dialogHeight),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: picker,
            ),
          ),
        ),
      );
    } else {
      picked = await Navigator.of(context).push<CryptoDestination>(
        MaterialPageRoute(builder: (_) => picker),
      );
    }
    if (picked == null || !mounted) return;
    final destContainer = picked.container;
    if (destContainer == null) return;
    final relativePath = picked.relativePath ?? '';

    final generation = ++_destLoadGeneration;
    final isOriginal =
        destContainer.volId == widget.container.volId &&
        relativePath == widget.currentDirPath;

    setState(() {
      _destContainer = destContainer;
      _destDirPath = relativePath;
      _fsType = resolveFilesystemType(destContainer);
      if (isOriginal) {
        _destExistingEntries = widget.existingEntries;
        _destFreeSpace = widget.freeSpace;
        _loadingDestination = false;
      } else {
        _destExistingEntries = const [];
        _destFreeSpace =
            !destContainer.isLocalStorage && destContainer.freeSpace >= 0
                ? destContainer.freeSpace
                : null;
        _loadingDestination = true;
      }
    });
    _revalidate();
    if (isOriginal) return;

    try {
      final raw = await ref
          .read(vaultFileIoApiProvider)
          .listDirectory(destContainer, relativePath);
      if (!mounted || generation != _destLoadGeneration) return;
      setState(() {
        _destExistingEntries = RawEntry.parseAll(raw ?? const []);
        _loadingDestination = false;
      });
      _revalidate();
    } catch (_) {
      if (!mounted || generation != _destLoadGeneration) return;
      setState(() {
        _destExistingEntries = const [];
        _loadingDestination = false;
      });
      _revalidate();
    }
  }

  void _onFormatChanged(ArchiveFormatType format) {
    if (format == _format) return;
    setState(() {
      _format = format;
      if (!format.supportsPassword) {
        _passwordCtrl.clear();
        _confirmPasswordCtrl.clear();
      }
      if (!format.supportsFilenameEncryption) {
        _encryptFilenames = false;
      }
      if (!format.supportsSplit) {
        _splitSizeBytes = 0;
        _splitCustom = false;
      }
    });
    _revalidate();
  }

  void _onCreate() {
    if (!_canCreate) return;
    final stem = _nameCtrl.text.trim();
    final fullName = '$stem.${_format.fileExtension}';
    final l10n = context.l10n;
    final parentSegments =
        _destDirPath.isEmpty ? <String>[] : _destDirPath.split('/');

    final built = PathComponents(
      parentSegments: parentSegments,
      name: fullName,
      type: EntryType.file,
      fsType: _fsType,
    ).validateAndBuild(l10n);
    if (built is! PathBuildSuccess) return;

    final passphrase = _hasPassword ? _passwordCtrl.text : null;
    final encryptFilenames = passphrase != null &&
        _format.supportsFilenameEncryption &&
        _encryptFilenames;

    final request = CreateArchiveRequest(
      destContainer: _destContainer,
      destDirPath: _destDirPath,
      archiveName: fullName,
      destPathInContainer: built.path,
      format: _format,
      passphrase: passphrase,
      encryptFilenames: encryptFilenames,
      compressionLevel: _compressionLevel,
      compressionMethod: _effectiveMethod,
      splitSizeBytes: _effectiveSplitBytes,
      deleteSourceAfter: _deleteSourceAfter,
    );

    Navigator.pop(context);
    widget.onCreate(request);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: viewInsetsBottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildHeader(cs, textTheme),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),

              // ── Scrollable Form Body ────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_hasEnoughSpace) ...[
                        _buildInsufficientSpaceBanner(cs, textTheme),
                        const SizedBox(height: 12),
                      ],
                      _buildNameAndFormatRow(cs, textTheme),
                      _buildValidationIssues(cs),
                      const SizedBox(height: 12),
                      _buildDestinationRow(cs, textTheme),
                      if (_format.supportsPassword) ...[
                        const SizedBox(height: 12),
                        _buildSecuritySection(cs, textTheme),
                      ],
                      if (_format.supportsCompressionLevel) ...[
                        const SizedBox(height: 12),
                        _buildCompressionSection(cs, textTheme),
                        if (_canPickMethod) ...[
                          const SizedBox(height: 12),
                          _buildCompressionMethodSection(cs, textTheme),
                        ],
                      ],
                      if (_supportsSplit) ...[
                        const SizedBox(height: 12),
                        _buildSplitSection(cs, textTheme),
                      ],
                      const SizedBox(height: 12),
                      _buildDeleteSourceTile(cs, textTheme),
                    ],
                  ),
                ),
              ),

              // ── Bottom Action Buttons ───────────────────────────────────
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(context.l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _canCreate ? _onCreate : null,
                      child: Text(context.l10n.create),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme cs, TextTheme textTheme) {
    final count = widget.selectedEntries.length;
    final totalSizeStr = formatBytes(_totalSelectedBytes);

    final summaryText = count > 0
        ? context.l10n.createArchiveCompressingSubtitle(
            context.l10n.itemsCount(count),
            totalSizeStr,
          )
        : context.l10n.createArchiveTitle;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.archive_rounded, color: cs.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.createArchiveTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                summaryText,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsufficientSpaceBanner(ColorScheme cs, TextTheme textTheme) {
    final requiredStr = formatBytes(_totalSelectedBytes);
    final freeStr = formatBytes(_destFreeSpace ?? 0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 18, color: cs.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.createArchiveInsufficientSpace(requiredStr, freeStr),
              style: textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameAndFormatRow(ColorScheme cs, TextTheme textTheme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            enableIMEPersonalizedLearning: false,
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.createArchiveNameLabel,
              hintText: context.l10n.createArchiveNameHint,
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: cs.primary, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            inputFormatters: [IllegalCharacterInputFormatter(_fsType)],
            onChanged: (_) => _revalidate(),
            onSubmitted: (_) => _onCreate(),
          ),
        ),
        const SizedBox(width: 8),
        _buildFormatSelectorPill(cs, textTheme),
      ],
    );
  }

  Widget _buildFormatSelectorPill(ColorScheme cs, TextTheme textTheme) {
    return PopupMenuButton<ArchiveFormatType>(
      initialValue: _format,
      tooltip: context.l10n.createArchiveSelectFormatTooltip,
      onSelected: _onFormatChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        for (final f in _selectableFormats)
          PopupMenuItem(
            value: f,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '.${f.fileExtension}',
                    style: TextStyle(
                      fontWeight: f == _format ? FontWeight.bold : FontWeight.normal,
                      color: f == _format ? cs.primary : cs.onSurface,
                    ),
                  ),
                ),
                if (f == _format)
                  Icon(Icons.check, size: 18, color: cs.primary),
              ],
            ),
          ),
      ],
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '.${_format.fileExtension}',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.primary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildValidationIssues(ColorScheme cs) {
    final candidateName = '${_nameCtrl.text.trim()}.${_format.fileExtension}';
    final hasIssues = _issues.isNotEmpty || _conflict.isConflict;
    final messages = hasIssues
        ? [
            ..._issues.map((i) => i.message),
            if (_conflict.isConflict)
              _conflict.message(context.l10n, candidateName)!,
          ]
        : const <String>[];

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: hasIssues
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: messages
                    .map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            m,
                            style: TextStyle(
                              color: cs.error,
                              fontSize: 12,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildSecuritySection(ColorScheme cs, TextTheme textTheme) {
    final hasPassword = _passwordCtrl.text.isNotEmpty;
    final hasConfirmMismatch =
        hasPassword && _passwordCtrl.text != _confirmPasswordCtrl.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: context.l10n.createArchivePasswordLabel,
            filled: true,
            fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: cs.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            suffixIcon: PasswordVisibilityToggle(
              obscured: _obscurePassword,
              onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (hasPassword) ...[
          const SizedBox(height: 8),
          _buildPasswordStrengthBar(cs, textTheme),
          const SizedBox(height: 10),
          TextField(
            controller: _confirmPasswordCtrl,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: context.l10n.confirmPasswordFieldLabelTitleCase,
              errorText: hasConfirmMismatch ? context.l10n.passwordsDoNotMatch : null,
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: cs.primary, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              suffixIcon: PasswordVisibilityToggle(
                obscured: _obscureConfirmPassword,
                onToggle: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
        if (_format.supportsFilenameEncryption) ...[
          const SizedBox(height: 10),
          _buildEncryptFilenamesTile(cs, textTheme),
        ],
      ],
    );
  }

  Widget _buildPasswordStrengthBar(ColorScheme cs, TextTheme textTheme) {
    final pwd = _passwordCtrl.text;
    int strength = 0;
    if (pwd.length >= 6) strength++;
    if (pwd.length >= 10) strength++;
    if (RegExp(r'[0-9]').hasMatch(pwd) && RegExp(r'[a-zA-Z]').hasMatch(pwd)) {
      strength++;
    }
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(pwd)) strength++;

    final (color, label) = switch (strength) {
      0 || 1 => (cs.error, context.l10n.passphraseStrengthWeak),
      2 => (Colors.orange, context.l10n.passphraseStrengthFair),
      3 => (cs.primary, context.l10n.passphraseStrengthGood),
      _ => (Colors.green, context.l10n.passphraseStrengthStrong),
    };

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (strength + 1) / 5.0,
              color: color,
              backgroundColor: cs.outlineVariant.withValues(alpha: 0.3),
              minHeight: 4,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEncryptFilenamesTile(ColorScheme cs, TextTheme textTheme) {
    final hasPassword = _passwordCtrl.text.isNotEmpty;
    final canToggle = hasPassword;

    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.enhanced_encryption_rounded,
              color: canToggle
                  ? (_encryptFilenames ? cs.primary : cs.onSurfaceVariant)
                  : cs.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.createArchiveEncryptFilenames,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: canToggle
                          ? cs.onSurface
                          : cs.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: hasPassword && _encryptFilenames,
              onChanged:
                  canToggle ? (v) => setState(() => _encryptFilenames = v) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompressionSection(ColorScheme cs, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<ArchiveCompressionLevel>(
          initialValue: _compressionLevel,
          isDense: true,
          decoration: InputDecoration(
            labelText: context.l10n.createArchiveCompressionLevel,
            filled: true,
            fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: cs.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: [
            for (final lvl in ArchiveCompressionLevel.values)
              DropdownMenuItem(
                value: lvl,
                child: Text(lvl.localizedTitle(context.l10n)),
              ),
          ],
         onChanged: (lvl) {
            if (lvl != null) {
              setState(() {
                _compressionLevel = lvl;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildDestinationRow(ColorScheme cs, TextTheme textTheme) {
    final l10n = context.l10n;
    final folderLabel =
        _destDirPath.isEmpty ? l10n.rootFolderLabel : _destDirPath;
    final canPick = _pickableContainers.isNotEmpty;

    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canPick ? _pickDestination : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.folder_outlined, color: cs.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.destinationFolderLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${_destContainer.displayName} / $folderLabel',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_loadingDestination)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (canPick)
                Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _splitPresetLabel(int mb) {
    if (mb == _fat32PartMb) return '4 GB (FAT32)';
    return mb % 1024 == 0 ? '${mb ~/ 1024} GB' : '$mb MB';
  }

  Widget _buildSplitSection(ColorScheme cs, TextTheme textTheme) {
    final l10n = context.l10n;
    final active = _splitCustom || _splitSizeBytes > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.createArchiveSplitVolumes,
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              showCheckmark: false,
              label: Text(l10n.noneLabel),
              selected: !active,
              onSelected: (_) => setState(() {
                _splitSizeBytes = 0;
                _splitCustom = false;
              }),
            ),
            for (final mb in _splitPresetsMb)
              ChoiceChip(
                showCheckmark: false,
                label: Text(_splitPresetLabel(mb)),
                selected: !_splitCustom && _splitSizeBytes == mb * _mb,
                onSelected: (_) => setState(() {
                  _splitSizeBytes = mb * _mb;
                  _splitCustom = false;
                }),
              ),
            ChoiceChip(
              showCheckmark: false,
              label: Text(l10n.splitChunkSizeCustom),
              selected: _splitCustom,
              onSelected: (_) => setState(() {
                _splitCustom = true;
                _splitSizeBytes = 0;
              }),
            ),
          ],
        ),
        if (_splitCustom) ...[
          const SizedBox(height: 8),
          TextField(
            enableIMEPersonalizedLearning: false,
            controller: _splitCustomCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              labelText: l10n.createArchiveCustomVolumeSizeLabel,
              hintText: l10n.createArchiveCustomVolumeSizeHint,
              errorText:
                  _splitCustomCtrl.text.isNotEmpty && _customSplitMb == null
                      ? '1 – $_fat32PartMb'
                      : null,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeleteSourceTile(ColorScheme cs, TextTheme textTheme) {
    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: _deleteSourceAfter ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.deleteOriginalButton,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Switch(
              value: _deleteSourceAfter,
              onChanged: (v) => setState(() => _deleteSourceAfter = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompressionMethodSection(ColorScheme cs, TextTheme textTheme) {
    if (!_canPickMethod) return const SizedBox.shrink();

    final l10n = context.l10n;
    final methods = _format.selectableCompressionMethods;

    return DropdownButtonFormField<ArchiveCompressionMethod>(
      initialValue: _method,
      isDense: true,
      decoration: InputDecoration(
        labelText: l10n.archiveCompressionMethodLabel,
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: [
        for (final m in methods)
          DropdownMenuItem(value: m, child: Text(m.displayLabel)),
      ],
      onChanged: (m) {
        if (m != null) setState(() => _method = m);
      },
    );
  }
}
