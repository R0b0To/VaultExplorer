import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/natural_sort.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/layout/desktop_panel_route.dart';
import 'package:vaultexplorer/features/authenticator/widgets/authenticator_item_pane.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/sensitive_clipboard.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/password_interchange/google_auth_migration_codec.dart';
import 'package:vaultexplorer/data/services/password_interchange/password_interchange_providers.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_settings_screen.dart';
import 'package:vaultexplorer/features/authenticator/vault_item_search.dart';
import 'package:vaultexplorer/features/authenticator/widgets/authenticator_empty_state.dart';
import 'package:vaultexplorer/features/authenticator/widgets/vault_items_tab.dart';
import 'package:vaultexplorer/features/authenticator/widgets/totp_code_tile.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/qr_scan/widgets/qr_code_source.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tabs/widgets/workspace_tool_opener_scope.dart';
import 'package:vaultexplorer/features/tools/widgets/password_interchange/password_interchange_screen.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_detail_screen.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_controller.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_screen.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';

class AuthenticatorScreen extends ConsumerStatefulWidget {
  const AuthenticatorScreen({super.key});

  @override
  ConsumerState<AuthenticatorScreen> createState() => _AuthenticatorScreenState();
}

class _AuthenticatorScreenState extends ConsumerState<AuthenticatorScreen>
    with SingleTickerProviderStateMixin {
  static const _kLogTag = 'AuthenticatorScreen';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final FocusNode _searchFocus = FocusNode();

  static const _itemsTabIndex = 0;
  late final TabController _tabs = TabController(length: 2, vsync: this);
  int _tab = 0;

  /// Items tab filters and order; null means "all".
  VaultItemType? _typeFilter;
  int? _vaultFilter;
  VaultItemSort _sort = VaultItemSort.name;

  /// The item shown beside the list in the desktop tab.
  VaultItemEntry? _selected;
  GlobalKey<NavigatorState> _paneKey = GlobalKey<NavigatorState>();

  /// Ends [AuthenticatorRegistry.watchVaults]; `ref` is gone by dispose().
  late final void Function() _stopWatchingVaults;

  @override
  void initState() {
    super.initState();
    _stopWatchingVaults = ref.read(authenticatorRegistryProvider.notifier).watchVaults();
    _tabs.addListener(() {
      if (_tabs.index != _tab) setState(() => _tab = _tabs.index);
    });
    _searchController.addListener(() {
      final query = _searchController.text.trim();
      if (query != _searchQuery) {
        setState(() {
          _searchQuery = query;
        });
      }
    });
  }

  @override
  void dispose() {
    _stopWatchingVaults();
    _searchController.dispose();
    _searchFocus.dispose();
    _tabs.dispose();
    super.dispose();
  }

  bool _matchesQuery(VaultItemEntry entry, String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    final title = entry.item.title.toLowerCase();
    final issuer = (entry.item.fields['issuer'] ?? '').toLowerCase();
    final username = (entry.item.fields['username'] ?? '').toLowerCase();
    final account = (entry.item.fields['account'] ?? '').toLowerCase();
    return title.contains(q) ||
        issuer.contains(q) ||
        username.contains(q) ||
        account.contains(q);
  }

  Future<void> _copy(BuildContext context, VaultItemEntry entry) async {
    final label = context.l10n.authenticatorCodeLabel;
    final code = await _generateOrNull(entry.item.fields);
    if (code == null) return;
    if (!context.mounted) return;
    await ref.read(sensitiveClipboardProvider).copy(code);
    if (!context.mounted) return;
    showAppSnackBar(context, message: context.l10n.labelCopiedToClipboard(label), tone: AppBannerTone.success);
  }

  Future<void> _copyNext(BuildContext context, VaultItemEntry entry) async {
    final label = context.l10n.authenticatorNextCodeLabel;
    final code = await _generateNextOrNull(entry.item.fields);
    if (code == null) return;
    if (!context.mounted) return;
    await ref.read(sensitiveClipboardProvider).copy(code);
    if (!context.mounted) return;
    showAppSnackBar(context, message: context.l10n.labelCopiedToClipboard(label), tone: AppBannerTone.success);
  }

  Future<void> _copyField(BuildContext context, String label, String value) async {
    await ref.read(sensitiveClipboardProvider).copy(value);
    if (!context.mounted) return;
    showAppSnackBar(context, message: context.l10n.labelCopiedToClipboard(label), tone: AppBannerTone.success);
  }

  Future<void> _advanceHotp(BuildContext context, VaultItemEntry entry) async {
    final ok = await ref
        .read(vaultItemsServiceProvider)
        .advanceHotpCounter(entry.container, entry.relativePath, entry.item);
    if (!context.mounted || ok) return;
    showAppSnackBar(
      context,
      message: entry.container.readOnly
          ? context.l10n.authenticatorHotpReadOnlyError
          : context.l10n.authenticatorHotpSaveError,
      tone: AppBannerTone.error,
    );
  }

  Future<String?> _generateOrNull(Map<String, String> fields) async {
    try {
      return await TotpEngine.generateCode(
        TotpConfig.fromFields(fields),
        crypto: ref.read(vaultCryptoApiProvider),
      );
    } on TotpCodeException {
      return null;
    } on PlatformException catch (e) {
      VeLog.e(_kLogTag, 'HMAC failed while copying a code', e);
      return null;
    }
  }

  Future<String?> _generateNextOrNull(Map<String, String> fields) async {
    try {
      return await TotpEngine.generateNextCode(
        TotpConfig.fromFields(fields),
        crypto: ref.read(vaultCryptoApiProvider),
      );
    } on TotpCodeException {
      return null;
    } on PlatformException catch (e) {
      VeLog.e(_kLogTag, 'HMAC failed while copying the next code', e);
      return null;
    }
  }

  void _open(BuildContext context, VaultItemEntry entry) {
    Navigator.push(
      context,
      desktopPanelRoute<void>(
        context,
        (_) => VaultItemDetailScreen(
          container: entry.container,
          item: entry.item,
          filePath: entry.relativePath,
        ),
      ),
    );
  }

  void _select(VaultItemEntry entry) {
    if (_selected?.id == entry.id) return;
    Route<dynamic>? top;
    _paneKey.currentState?.popUntil((route) {
      top = route;
      return true;
    });
    // An editor is open over the item: let it ask before work is thrown away.
    if (top is PageRoute &&
        top?.settings.name != AuthenticatorItemPane.itemRouteName) {
      _paneKey.currentState?.maybePop();
      return;
    }
    setState(() {
      _selected = entry;
      _paneKey = GlobalKey<NavigatorState>();
    });
  }

  void _onPanePopped(bool closed) {
    if (closed && mounted && _selected != null) setState(() => _selected = null);
  }

  Future<void> _refresh() =>
      ref.read(authenticatorRegistryProvider.notifier).refreshAll();

  Future<MountedContainer?> _pickWritableVault(
    BuildContext context,
    List<MountedContainer> mounted,
  ) async {
    final writable = mounted.where((c) => !c.readOnly).toList();
    if (writable.length <= 1) return writable.firstOrNull;
    return showAdaptiveSheet<MountedContainer>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              child: Text(
                context.l10n.authenticatorChooseVaultTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final container in writable)
              ListTile(
                leading: const Icon(Icons.lock_open_rounded),
                title: Text(container.displayName),
                onTap: () => Navigator.pop(sheetContext, container),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _openImport(
    BuildContext context,
    List<MountedContainer> mounted,
  ) async {
    final opener = PlatformFeatures.isDesktop
        ? WorkspaceToolOpenerScope.maybeOf(context)
        : null;
    if (opener != null) {
      opener.onOpenToolTab(ToolType.passwordInterchange);
      return;
    }
    await Navigator.push(
      context,
      desktopPanelRoute<void>(
        context,
        (_) => SkinAreaScope(area: SkinArea.tools, child: PasswordInterchangeScreen(
          mountedContainers: ValueNotifier(mounted),
        )),
      ),
    );
  }

  Future<void> _createItem(
    BuildContext context,
    MountedContainer target,
    VaultItemType type,
  ) async {
    await Navigator.push<String>(
      context,
      desktopPanelRoute<String>(
        context,
        (_) => VaultItemEditScreen(
          container: target,
          type: type,
          currentDirPath: '',
        ),
      ),
    );
  }

  /// The Items tab's add button: pick a vault, then what to create in it.
  Future<void> _addItem(BuildContext context, List<MountedContainer> mounted) async {
    final target = await _pickWritableVault(context, mounted);
    if (target == null || !context.mounted) return;

    // A VaultItemType, or 'import'.
    final choice = await showAdaptiveSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final type in VaultItemType.values)
                ListTile(
                  leading: Icon(vaultIconForExt(type.name), color: vaultColorForExt(type.name)),
                  title: Text(type.label(context.l10n)),
                  onTap: () => Navigator.pop(sheetContext, type),
                ),
              ListTile(
                leading: const Icon(Icons.file_download_outlined),
                title: Text(context.l10n.toolPasswordInterchangeTitle),
                onTap: () => Navigator.pop(sheetContext, 'import'),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice is VaultItemType) {
      await _createItem(context, target, choice);
    } else {
      await _openImport(context, mounted);
    }
  }

  Future<void> _addNew(BuildContext context, List<MountedContainer> mounted) async {
    final target = await _pickWritableVault(context, mounted);
    if (target == null || !context.mounted) return;

  final choice = await showAdaptiveSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (PlatformFeatures.qrScan) ListTile(
              leading: const Icon(Icons.qr_code_scanner_rounded),
              title: Text(
                PlatformFeatures.isDesktop ? context.l10n.qrImportDialogTitle : context.l10n.scanQrCodeTooltip,
              ),
              subtitle: Text(
                PlatformFeatures.isDesktop
                    ? context.l10n.authenticatorImportQrSubtitleDesktop
                    : context.l10n.authenticatorScanQrSubtitle,
              ),
              onTap: () => Navigator.pop(sheetContext, 'scan'),
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: Text(context.l10n.toolPasswordInterchangeTitle),
              subtitle: Text(context.l10n.authenticatorImportBackupsSubtitle),
              onTap: () => Navigator.pop(sheetContext, 'import_file'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: Text(context.l10n.newItemTooltip),
              onTap: () => Navigator.pop(sheetContext, 'manual'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    if (choice == 'import_file') {
      await _openImport(context, mounted);
      return;
    }

    if (choice == 'scan') {
      var currentQr = await scanQrCode(context);
      if (currentQr == null || !context.mounted) return;

      while (currentQr != null && currentQr.trim().startsWith('otpauth-migration://')) {
        try {
          final decoded = await const GoogleAuthMigrationCodec().decode(
            Uint8List.fromList(utf8.encode(currentQr.trim())),
          );
          if (!context.mounted) return;

          if (decoded.records.isEmpty) {
            showAppSnackBar(
              context,
              message: context.l10n.invalidQrCodeError,
              tone: AppBannerTone.error,
            );
            return;
          }

          final outcome = await ref.read(passwordInterchangeServiceProvider).importIntoVault(
            container: target,
            destFolderPath: '',
            records: decoded.records,
            mirrorFolders: false,
          );

          if (!context.mounted) return;
          showAppSnackBar(
            context,
            message: context.l10n.authenticatorGoogleAuthImportSuccess(outcome.imported),
            tone: AppBannerTone.success,
          );

          final hasMultipleBatches = decoded.warnings.any((w) => w.contains('split this export'));
          if (hasMultipleBatches && context.mounted) {
            final scanNext = await showAppConfirmDialog(
              context,
              title: context.l10n.authenticatorMultiQrTitle,
              message: context.l10n.authenticatorMultiQrMessage,
              confirmLabel: context.l10n.authenticatorScanNextQr,
              cancelLabel: context.l10n.close,
            );
            if (scanNext && context.mounted) {
              currentQr = await scanQrCode(context);
              continue;
            }
          }
          return;
        } catch (e) {
          if (context.mounted) {
            showAppSnackBar(
              context,
              message: context.l10n.authenticatorGoogleAuthImportError(e.toString()),
              tone: AppBannerTone.error,
            );
          }
          return;
        }
      }

      if (currentQr == null || !context.mounted) return;
      final qrText = currentQr;

      final config = TotpConfig.fromFields({'totp_secret': qrText});
      final uri = Uri.tryParse(qrText);
      final qp = uri?.queryParameters ?? {};
      final issuer = qp['issuer'] ?? '';
      final pathLabel = uri != null ? Uri.decodeComponent(uri.path.replaceFirst(RegExp(r'^/'), '')) : '';

      final title = issuer.isNotEmpty ? issuer : (pathLabel.isNotEmpty ? pathLabel : 'Authenticator');

      final finalPath = await ref.read(vaultItemEditProvider(target.volId).notifier).save(
        container: target,
        type: VaultItemType.authenticator,
        existing: null,
        filePath: null,
        currentDirPath: '',
        newTitle: title,
        fieldMap: {
          'totp_secret': config.secret,
          'issuer': issuer,
          'account': pathLabel,
          'totp_algorithm': config.algorithm.wireName,
          'totp_digits': '${config.digits}',
          'totp_period': '${config.period}',
          if (config.kind != OtpKind.totp) 'totp_type': config.kind.wireName,
          if (config.kind == OtpKind.hotp) 'hotp_counter': '${config.counter}',
        },
      );
      if (finalPath != null && context.mounted) {
        showAppSnackBar(context, message: context.l10n.qrCodeScannedSuccess, tone: AppBannerTone.success);
      }
      return;
    }

    await _createItem(context, target, VaultItemType.authenticator);
  }

  Widget _buildSearchBar(ColorScheme cs, {Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.surface,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              enableIMEPersonalizedLearning: false,
              controller: _searchController,
              focusNode: _searchFocus,
              autofocus: PlatformFeatures.isDesktop,
              decoration: InputDecoration(
                hintText: context.l10n.search,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        tooltip: context.l10n.closeSearchTooltip,
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mounted = ref.watch(vaultDashboardControllerProvider.select((s) => s.mounted));
    final registry = ref.watch(authenticatorRegistryProvider);
    final settings = ref.watch(appSettingsControllerProvider.select((s) => s.settings));
    final cs = context.colors;

    final filteredEntries = _searchQuery.isEmpty
        ? registry.entries
        : registry.entries.where((e) => _matchesQuery(e, _searchQuery)).toList();

    final byVault = <int, List<VaultItemEntry>>{};
    for (final entry in filteredEntries) {
      (byVault[entry.container.volId] ??= []).add(entry);
    }
    for (final list in byVault.values) {
      list.sort((a, b) => naturalCompare(a.item.title.toLowerCase(), b.item.title.toLowerCase()));
    }
    final orderedVaults = mounted.where((c) => byVault.containsKey(c.volId)).toList();
    final writableMounted = mounted.where((c) => !c.readOnly).toList();
    // In a desktop tab: header buttons instead of the FAB, search on top.
    final inTab = PlatformFeatures.isDesktop && ToolTabScope.maybeOf(context) != null;
    final selected = _selected;
    // Never keep an item on screen once its vault is locked.
    if (selected != null &&
        (!settings.enableAuthenticator ||
            !mounted.any((c) =>
                c.volId == selected.container.volId &&
                c.uri == selected.container.uri))) {
      _selected = null;
    }
    final onItems = _tab == _itemsTabIndex;
    final hasContent = (onItems ? registry.items : registry.entries).isNotEmpty;
    final isBottomSearch = !inTab &&
        settings.authenticatorSearchPlacement == AuthenticatorSearchPlacement.bottom &&
        hasContent &&
        settings.enableAuthenticator;
    final addTooltip = onItems
        ? context.l10n.newItemTooltip
        : context.l10n.authenticatorAddButtonTooltip;
    void add() => onItems ? _addItem(context, mounted) : _addNew(context, mounted);

    // Shown on either tab when there is nothing to scan.
    final Widget? unavailable = !settings.enableAuthenticator
        ? AuthenticatorEmptyState(
            icon: Icons.shield_outlined,
            message: context.l10n.authenticatorEnableSubtitle,
          )
        : mounted.isEmpty
        ? AuthenticatorEmptyState(
            icon: Icons.lock_outline_rounded,
            message: context.l10n.authenticatorNoVaultsUnlockedMessage,
          )
        : null;

    final scaffold = CaptionScaffold(
      appBar: AppBar(
        title: Text(context.l10n.secureItemsTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: context.l10n.authenticatorTabItems),
            Tab(text: context.l10n.authenticatorTabCodes),
          ],
        ),
        actions: [
          if (inTab && writableMounted.isNotEmpty && settings.enableAuthenticator)
            IconButton(
              icon: const Icon(Icons.add_rounded),
              tooltip: addTooltip,
              onPressed: add,
            ),
          if (inTab)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
              onPressed: _refresh,
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.settingsTooltip,
            onPressed: () {
              final opener = PlatformFeatures.isDesktop
                  ? WorkspaceToolOpenerScope.maybeOf(context)
                  : null;
              Navigator.push(
                context,
                desktopPanelRoute<void>(
                  context,
                  (panelContext) {
                    const page = AuthenticatorSettingsScreen();
                    if (opener == null) return page;
                    return WorkspaceToolOpenerScope(
                      onOpenToolTab: (toolType, {args}) {
                        Navigator.of(panelContext).pop();
                        opener.onOpenToolTab(toolType, args: args);
                      },
                      onOpenToolsCatalog: opener.onOpenToolsCatalog == null
                          ? null
                          : () {
                              Navigator.of(panelContext).pop();
                              opener.onOpenToolsCatalog!();
                            },
                      child: page,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: (inTab || isBottomSearch || writableMounted.isEmpty || !settings.enableAuthenticator)
          ? null
          : FloatingActionButton(
              tooltip: addTooltip,
              onPressed: add,
              child: const Icon(Icons.add_rounded),
            ),
      body: SafeArea(
        child: LayoutBuilder(builder: (_, constraints) {
        final split = inTab && constraints.maxWidth >= 760;
        final list = Column(
          children: [
            if ((inTab || settings.authenticatorSearchPlacement == AuthenticatorSearchPlacement.top) &&
                hasContent &&
                settings.enableAuthenticator)
              _buildSearchBar(cs),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  RefreshIndicator(
                    onRefresh: _refresh,
                    child: unavailable ??
                        VaultItemsTab(
                          items: registry.items,
                          vaults: mounted,
                          scanning: registry.scanningVolIds.isNotEmpty,
                          query: _searchQuery,
                          type: _typeFilter,
                          volId: _vaultFilter,
                          sort: _sort,
                          selectedId: split ? _selected?.id : null,
                          onTypeChanged: (v) => setState(() => _typeFilter = v),
                          onVaultChanged: (v) => setState(() => _vaultFilter = v),
                          onSortChanged: (v) => setState(() => _sort = v),
                          onOpen: (e) => split ? _select(e) : _open(context, e),
                          onCopyField: (_, label, value) =>
                              _copyField(context, label, value),
                          onCopyCode: (e) => _copy(context, e),
                        ),
                  ),
                  RefreshIndicator(
                    onRefresh: _refresh,
                    child: unavailable ??
                        (registry.entries.isEmpty && registry.scanningVolIds.isNotEmpty
                            ? const Center(child: CircularProgressIndicator())
                            : registry.entries.isEmpty
                            ? AuthenticatorEmptyState(
                                icon: Icons.verified_user_outlined,
                                title: context.l10n.authenticatorEmptyStateTitle,
                                message: context.l10n.authenticatorEmptyStateMessage,
                              )
                            : orderedVaults.isEmpty && _searchQuery.isNotEmpty
                            ? AuthenticatorEmptyState(
                                icon: Icons.search_off_rounded,
                                message: context.l10n.noResultsTitle,
                              )
                            : ListView.builder(
                        padding: AppSpacing.pagePadding,
                        itemCount: orderedVaults.length,
                        itemBuilder: (context, index) {
                          final container = orderedVaults[index];
                          final entries = byVault[container.volId] ?? const [];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (index > 0) const SizedBox(height: AppSpacing.md),
                              Padding(
                                padding: const EdgeInsets.only(left: 4, bottom: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.folder_shared_outlined, size: AppIconSize.small, color: cs.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      container.displayName,
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.primary),
                                    ),
                                    if (registry.scanningVolIds.contains(container.volId)) ...[
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              for (var i = 0; i < entries.length; i++) ...[
                                if (i > 0) const SizedBox(height: 10),
                                DecoratedBox(
                                  position: DecorationPosition.foreground,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(AppRadius.lg),
                                    border: split && _selected?.id == entries[i].id
                                        ? Border.all(color: cs.primary, width: 2)
                                        : null,
                                  ),
                                  child: TotpCodeTile(
                                  key: ValueKey(entries[i].id),
                                  entry: entries[i],
                                  showNumbers: settings.authenticatorShowNumbers,
                                  onCopy: () => _copy(context, entries[i]),
                                  onCopyNext: () => _copyNext(context, entries[i]),
                                  onOpen: () => split
                                      ? _select(entries[i])
                                      : _open(context, entries[i]),
                                  onAdvance: () => _advanceHotp(context, entries[i]),
                                )),
                              ],
                            ],
                          );
                        },
                      )),
                  ),
                ],
              ),
            ),
           if (isBottomSearch)
              _buildSearchBar(
                cs,
                trailing: writableMounted.isNotEmpty
                    ? SizedBox(
                        height: 48,
                        width: 48,
                        child: IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                            ),
                          ),
                          tooltip: addTooltip,
                          onPressed: add,
                          icon: const Icon(Icons.add_rounded, size: 24),
                        ),
                      )
                    : null,
              ),
          ],
        );
        if (!split) return list;
        final open = _selected;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 360, child: list),
            const VerticalDivider(width: 1),
            Expanded(
              child: open == null
                  ? Center(
                      child: Icon(
                        onItems
                            ? Icons.inventory_2_outlined
                            : Icons.verified_user_outlined,
                        size: AppIconSize.hero,
                        color: cs.outlineVariant,
                      ),
                    )
                  : Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: AuthenticatorItemPane(
                          key: ObjectKey(_paneKey),
                          navigatorKey: _paneKey,
                          itemPageBuilder: (_) => VaultItemDetailScreen(
                            container: open.container,
                            item: open.item,
                            filePath: open.relativePath,
                          ),
                          onPagePopped: _onPanePopped,
                        ),
                      ),
                    ),
            ),
          ],
        );
        }),
      ),
    );
    if (!inTab) return scaffold;
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;
    return ValueListenableBuilder<KeyboardShortcutBindings>(
      valueListenable: appShortcutsNotifier,
      builder: (context, bindings, child) {
        final shortcuts = <ShortcutActivator, VoidCallback>{};
        bindings.addActivators(
          shortcuts,
          ShortcutAction.authSearch,
          _searchFocus.requestFocus,
          isMac: isMac,
        );
        bindings.addActivators(
          shortcuts,
          ShortcutAction.authRefresh,
          _refresh,
          isMac: isMac,
        );
        return CallbackShortcuts(bindings: shortcuts, child: child!);
      },
      child: scaffold,
    );
  }
}
