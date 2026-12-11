import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/models/browser_tab_origin.dart';
import 'package:vaultexplorer/features/browser/models/file_category.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// One of the two tab groups of a workspace. In the landscape dual-pane layout
/// each group owns a pane; everywhere else all groups share one strip, with
/// [primary] first. The panes follow the layout direction, so [primary] is the
/// start side (left in left-to-right locales).
enum TabPane {
  primary,
  secondary;

  TabPane get other => this == TabPane.primary ? secondary : primary;
}

/// Identifies a built-in utility tool that can open inside a desktop workspace
/// tab (or as a standalone mobile route).
enum ToolType {
  storageAnalyzer,
  hashVerifier,
  vaultSync,
  keyfileGenerator,
  fileEncrypt,
  passwordInterchange,
  duplicateFinder,
  containerSplitter,
  compositeContainer,
  containerRepair,
  expandVolume,
  addHiddenVolume,
  headerBackup,
  authenticator;

  IconData get icon => switch (this) {
    ToolType.storageAnalyzer => Icons.pie_chart_rounded,
    ToolType.hashVerifier => Icons.verified_rounded,
    ToolType.vaultSync => Icons.sync_alt_rounded,
    ToolType.keyfileGenerator => Icons.key_rounded,
    ToolType.fileEncrypt => Icons.enhanced_encryption_rounded,
    ToolType.passwordInterchange => Icons.import_export_rounded,
    ToolType.duplicateFinder => Icons.difference_rounded,
    ToolType.containerSplitter => Icons.content_cut_rounded,
    ToolType.compositeContainer => Icons.layers_rounded,
    ToolType.containerRepair => Icons.build_rounded,
    ToolType.expandVolume => Icons.unfold_more_rounded,
    ToolType.addHiddenVolume => Icons.visibility_off_rounded,
    ToolType.headerBackup => Icons.settings_backup_restore_rounded,
    ToolType.authenticator => Icons.verified_user_rounded,
  };

  /// Non-localized fallback title for headless tests and serialization defaults.
  String get defaultTitle => switch (this) {
    ToolType.storageAnalyzer => 'Storage Analyzer',
    ToolType.hashVerifier => 'File Checksum & Hash Verifier',
    ToolType.vaultSync => 'Vault Sync',
    ToolType.keyfileGenerator => 'Keyfile & Passphrase Generator',
    ToolType.fileEncrypt => 'Encrypt / Decrypt Files',
    ToolType.passwordInterchange => 'Import / Export Passwords',
    ToolType.duplicateFinder => 'Duplicate File Finder',
    ToolType.containerSplitter => 'Split & Join',
    ToolType.compositeContainer => 'Composite Container',
    ToolType.containerRepair => 'Check & Repair',
    ToolType.expandVolume => 'Expand Volume',
    ToolType.addHiddenVolume => 'Add Hidden Volume',
    ToolType.headerBackup => 'Header Backup',
    ToolType.authenticator => 'Authenticator',
  };

  String localizedTitle(AppLocalizations l10n) => switch (this) {
    ToolType.storageAnalyzer => l10n.toolStorageAnalyzerTitle,
    ToolType.hashVerifier => l10n.toolHashVerifierTitle,
    ToolType.vaultSync => l10n.toolVaultSyncTitle,
    ToolType.keyfileGenerator => l10n.keyfilePassphraseGeneratorTitle,
    ToolType.fileEncrypt => l10n.toolSingleFileCryptoTitle,
    ToolType.passwordInterchange => l10n.toolPasswordInterchangeTitle,
    ToolType.duplicateFinder => l10n.toolDuplicateFinderTitle,
    ToolType.containerSplitter => l10n.toolContainerSplitterTitle,
    ToolType.compositeContainer => l10n.toolCompositeContainerTitle,
    ToolType.containerRepair => l10n.toolContainerRepairTitle,
    ToolType.expandVolume => l10n.vcToolsExpandAction,
    ToolType.addHiddenVolume => l10n.toolHiddenInExistingTitle,
    ToolType.headerBackup => l10n.toolHeaderBackupTitle,
    ToolType.authenticator => l10n.authenticatorScreenTitle,
  };
}

/// Polymorphic domain model representing any tab hosted in a workspace strip:
/// a Vaults home tab, a folder explorer tab, a cross-storage category tab, or
/// a desktop utility tool tab.
@immutable
sealed class WorkspaceTab {
  final TabId tabId;
  final String id;
  final String title;
  final IconData icon;

  /// The pane group this tab belongs to.
  final TabPane pane;

  const WorkspaceTab({
    required this.tabId,
    required this.id,
    required this.title,
    required this.icon,
    this.pane = TabPane.primary,
  });

  factory WorkspaceTab.home({
    required TabId tabId,
    String? id,
    String? title,
    TabPane pane = TabPane.primary,
  }) => HomeWorkspaceTab(tabId: tabId, id: id, title: title, pane: pane);

  factory WorkspaceTab.folder({
    TabId? tabId,
    String? id,
    String? title,
    required MountedContainer container,
    String? initialPath,
    BrowserTabOrigin origin = BrowserTabOrigin.other,
    TabPane pane = TabPane.primary,
  }) => FolderWorkspaceTab(
    tabId: tabId,
    id: id,
    title: title,
    container: container,
    initialPath: initialPath,
    origin: origin,
    pane: pane,
  );

  factory WorkspaceTab.category({
    required TabId tabId,
    String? id,
    String? title,
    required FileCategory category,
    MountedContainer? primaryLocalContainer,
    bool includeVaults = true,
    BrowserTabOrigin origin = BrowserTabOrigin.other,
    TabPane pane = TabPane.primary,
  }) => CategoryWorkspaceTab(
    tabId: tabId,
    id: id,
    title: title,
    category: category,
    primaryLocalContainer: primaryLocalContainer,
    includeVaults: includeVaults,
    origin: origin,
    pane: pane,
  );

  factory WorkspaceTab.tool({
    TabId? tabId,
    String? id,
    String? title,
    IconData? icon,
    required ToolType toolType,
    Map<String, dynamic>? initialArgs,
    int argsVersion = 0,
    TabPane pane = TabPane.primary,
  }) => ToolWorkspaceTab(
    tabId: tabId,
    id: id,
    title: title,
    icon: icon,
    toolType: toolType,
    initialArgs: initialArgs,
    argsVersion: argsVersion,
    pane: pane,
  );

  bool get isCloseable => true;
  bool get acceptsFileDrop => false;

  /// Compatibility self-getter for callers/tests inspecting `tab.kind`.
  WorkspaceTab get kind => this;

  WorkspaceTab inPane(TabPane pane);

  bool get isDashboard => this is HomeWorkspaceTab;
  bool get isCategory => this is CategoryWorkspaceTab;
  bool get isFolder => this is FolderWorkspaceTab;
  bool get isTool => this is ToolWorkspaceTab;

  FileCategory? get category => switch (this) {
    CategoryWorkspaceTab(:final category) => category,
    _ => null,
  };

  bool get includeVaults => switch (this) {
    CategoryWorkspaceTab(:final includeVaults) => includeVaults,
    _ => true,
  };

  MountedContainer? get primaryLocalContainer => switch (this) {
    CategoryWorkspaceTab(:final primaryLocalContainer) => primaryLocalContainer,
    _ => null,
  };

  MountedContainer? get container => switch (this) {
    FolderWorkspaceTab(:final container) => container,
    CategoryWorkspaceTab(:final primaryLocalContainer) => primaryLocalContainer,
    HomeWorkspaceTab() || ToolWorkspaceTab() => null,
  };

  String? get initialPath => switch (this) {
    FolderWorkspaceTab(:final initialPath) => initialPath,
    _ => null,
  };

  int? get volId => switch (this) {
    FolderWorkspaceTab(:final container) => container?.volId,
    _ => null,
  };

  BrowserTabOrigin get origin => switch (this) {
    FolderWorkspaceTab(:final origin) => origin,
    CategoryWorkspaceTab(:final origin) => origin,
    HomeWorkspaceTab() || ToolWorkspaceTab() => BrowserTabOrigin.other,
  };

  ToolType? get toolType => switch (this) {
    ToolWorkspaceTab(:final toolType) => toolType,
    _ => null,
  };

  Map<String, dynamic>? get initialArgs => switch (this) {
    ToolWorkspaceTab(:final initialArgs) => initialArgs,
    _ => null,
  };

  Map<String, dynamic> toJson();

  /// Deserializes a [WorkspaceTab] from a persisted/detached payload,
  /// allocating a fresh session-local [TabId] so tabs remain isolated across
  /// secondary windows.
  static WorkspaceTab fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    final pane = _parseEnum(
      TabPane.values,
      json['pane'] as String?,
      fallback: TabPane.primary,
    );
    final tabId = TabId.allocate();
    final id = json['id'] as String?;
    final title = json['title'] as String?;

    switch (type) {
      case 'home':
        return HomeWorkspaceTab(tabId: tabId, id: id, title: title, pane: pane);
      case 'folder':
        final containerJson = json['container'];
        final container = containerJson is Map
            ? _containerFromJson(Map<String, dynamic>.from(containerJson))
            : null;
        return FolderWorkspaceTab(
          tabId: tabId,
          id: id,
          title: title,
          container: container,
          initialPath: json['initialPath'] as String?,
          path: json['path'] as String?,
          vaultId: json['vaultId'] as String?,
          origin: _parseEnum(
            BrowserTabOrigin.values,
            json['origin'] as String?,
            fallback: BrowserTabOrigin.other,
          ),
          pane: pane,
        );
      case 'category':
        final rawCategory = json['category'] as String?;
        final category = FileCategory.values
            .where((c) => c.name == rawCategory)
            .firstOrNull;
        if (category == null) {
          throw FormatException('Unknown FileCategory: $rawCategory');
        }
        final localJson = json['primaryLocalContainer'];
        return CategoryWorkspaceTab(
          tabId: tabId,
          id: id,
          title: title,
          category: category,
          primaryLocalContainer: localJson is Map
              ? _containerFromJson(Map<String, dynamic>.from(localJson))
              : null,
          includeVaults: json['includeVaults'] as bool? ?? true,
          origin: _parseEnum(
            BrowserTabOrigin.values,
            json['origin'] as String?,
            fallback: BrowserTabOrigin.other,
          ),
          pane: pane,
        );
      case 'tool':
        final rawTool = json['toolType'] as String?;
        final toolType = ToolType.values
            .where((t) => t.name == rawTool)
            .firstOrNull;
        if (toolType == null) {
          throw FormatException('Unknown ToolType: $rawTool');
        }
        final rawArgs = json['initialArgs'];
        return ToolWorkspaceTab(
          tabId: tabId,
          id: id,
          title: title,
          toolType: toolType,
          initialArgs: rawArgs is Map
              ? Map<String, dynamic>.from(rawArgs)
              : null,
          argsVersion: json['argsVersion'] as int? ?? 0,
          pane: pane,
        );
      default:
        throw FormatException('Unknown WorkspaceTab type: $type');
    }
  }
}

/// A Vaults page (the Dashboard).
@immutable
final class HomeWorkspaceTab extends WorkspaceTab {
  factory HomeWorkspaceTab({
    TabId? tabId,
    String? id,
    String? title,
    TabPane pane = TabPane.primary,
  }) {
    final resolvedTabId = tabId ?? TabId.allocate();
    return HomeWorkspaceTab._(
      tabId: resolvedTabId,
      id: id ?? 'home-${resolvedTabId.value}',
      title: title ?? 'Vaults',
      icon: PlatformFeatures.homeIcon,
      pane: pane,
    );
  }

  const HomeWorkspaceTab._({
    required super.tabId,
    required super.id,
    required super.title,
    required super.icon,
    required super.pane,
  });

  @override
  HomeWorkspaceTab inPane(TabPane pane) => this.pane == pane
      ? this
      : HomeWorkspaceTab._(
          tabId: tabId,
          id: id,
          title: title,
          icon: icon,
          pane: pane,
        );

  @override
  Map<String, dynamic> toJson() => {
    'type': 'home',
    'id': id,
    'title': title,
    'pane': pane.name,
  };
}

/// A folder location in a mounted vault or storage container.
@immutable
final class FolderWorkspaceTab extends WorkspaceTab {
  @override
  final MountedContainer? container;
  @override
  final String? initialPath;
  final String path;
  final String? vaultId;
  @override
  final BrowserTabOrigin origin;

  factory FolderWorkspaceTab({
    TabId? tabId,
    String? id,
    String? title,
    MountedContainer? container,
    String? initialPath,
    String? path,
    String? vaultId,
    BrowserTabOrigin origin = BrowserTabOrigin.other,
    TabPane pane = TabPane.primary,
  }) {
    final resolvedTabId = tabId ?? TabId.allocate();
    final resolvedPath = path ?? initialPath ?? container?.uri ?? '/';
    return FolderWorkspaceTab._(
      tabId: resolvedTabId,
      id: id ?? 'folder-${resolvedTabId.value}',
      title: title ?? container?.displayName ?? resolvedPath,
      container: container,
      initialPath: initialPath ?? path,
      path: resolvedPath,
      vaultId: vaultId ?? container?.volId.toString(),
      origin: origin,
      pane: pane,
    );
  }

  const FolderWorkspaceTab._({
    required super.tabId,
    required super.id,
    required super.title,
    required this.container,
    required this.initialPath,
    required this.path,
    required this.vaultId,
    required this.origin,
    required super.pane,
  }) : super(icon: Icons.folder_outlined);

  @override
  bool get acceptsFileDrop => true;

  @override
  FolderWorkspaceTab inPane(TabPane pane) => this.pane == pane
      ? this
      : FolderWorkspaceTab._(
          tabId: tabId,
          id: id,
          title: title,
          container: container,
          initialPath: initialPath,
          path: path,
          vaultId: vaultId,
          origin: origin,
          pane: pane,
        );

  @override
  Map<String, dynamic> toJson() => {
    'type': 'folder',
    'id': id,
    'title': title,
    'path': path,
    if (vaultId != null) 'vaultId': vaultId,
    if (initialPath != null) 'initialPath': initialPath,
    'origin': origin.name,
    'pane': pane.name,
    if (container != null) 'container': _containerToJson(container!),
  };
}

/// A category shortcut view (Images, Videos, Audio, Documents) gathering files
/// from every storage.
@immutable
final class CategoryWorkspaceTab extends WorkspaceTab {
  @override
  final FileCategory category;
  @override
  final MountedContainer? primaryLocalContainer;
  @override
  final bool includeVaults;
  @override
  final BrowserTabOrigin origin;

  factory CategoryWorkspaceTab({
    TabId? tabId,
    String? id,
    String? title,
    required FileCategory category,
    MountedContainer? primaryLocalContainer,
    bool includeVaults = true,
    BrowserTabOrigin origin = BrowserTabOrigin.other,
    TabPane pane = TabPane.primary,
  }) {
    final resolvedTabId = tabId ?? TabId.allocate();
    return CategoryWorkspaceTab._(
      tabId: resolvedTabId,
      id: id ?? 'category-${category.name}-${resolvedTabId.value}',
      title: title ?? category.name,
      category: category,
      primaryLocalContainer: primaryLocalContainer,
      includeVaults: includeVaults,
      origin: origin,
      pane: pane,
    );
  }

  const CategoryWorkspaceTab._({
    required super.tabId,
    required super.id,
    required super.title,
    required this.category,
    required this.primaryLocalContainer,
    required this.includeVaults,
    required this.origin,
    required super.pane,
  }) : super(icon: Icons.folder_special_outlined);

  @override
  CategoryWorkspaceTab inPane(TabPane pane) => this.pane == pane
      ? this
      : CategoryWorkspaceTab._(
          tabId: tabId,
          id: id,
          title: title,
          category: category,
          primaryLocalContainer: primaryLocalContainer,
          includeVaults: includeVaults,
          origin: origin,
          pane: pane,
        );

  @override
  Map<String, dynamic> toJson() => {
    'type': 'category',
    'id': id,
    'title': title,
    'category': category.name,
    'includeVaults': includeVaults,
    'origin': origin.name,
    'pane': pane.name,
    if (primaryLocalContainer != null)
      'primaryLocalContainer': _containerToJson(primaryLocalContainer!),
  };
}

/// A desktop utility tool tab hosted inside the workspace tab strip.
@immutable
final class ToolWorkspaceTab extends WorkspaceTab {
  @override
  final ToolType toolType;
  @override
  final Map<String, dynamic>? initialArgs;

  /// Monotonic counter incremented when a single-instance tool tab is
  /// re-activated with updated context menu arguments so the mounted tool view
  /// reacts cleanly to the new target.
  final int argsVersion;

  factory ToolWorkspaceTab({
    TabId? tabId,
    String? id,
    String? title,
    IconData? icon,
    required ToolType toolType,
    Map<String, dynamic>? initialArgs,
    int argsVersion = 0,
    TabPane pane = TabPane.primary,
  }) {
    final resolvedTabId = tabId ?? TabId.allocate();
    return ToolWorkspaceTab._(
      tabId: resolvedTabId,
      id:
          id ??
          'tool-${toolType.name}-${DateTime.now().millisecondsSinceEpoch}-${resolvedTabId.value}',
      title: title ?? toolType.defaultTitle,
      icon: icon ?? toolType.icon,
      toolType: toolType,
      initialArgs: initialArgs == null
          ? null
          : Map<String, dynamic>.unmodifiable(initialArgs),
      argsVersion: argsVersion,
      pane: pane,
    );
  }

  const ToolWorkspaceTab._({
    required super.tabId,
    required super.id,
    required super.title,
    required super.icon,
    required this.toolType,
    required this.initialArgs,
    required this.argsVersion,
    required super.pane,
  });

  /// Returns a copy carrying updated [args] and an incremented [argsVersion].
  ToolWorkspaceTab withArgs(Map<String, dynamic>? args) => ToolWorkspaceTab._(
    tabId: tabId,
    id: id,
    title: title,
    icon: icon,
    toolType: toolType,
    initialArgs: args == null ? null : Map<String, dynamic>.unmodifiable(args),
    argsVersion: argsVersion + 1,
    pane: pane,
  );

  @override
  ToolWorkspaceTab inPane(TabPane pane) => this.pane == pane
      ? this
      : ToolWorkspaceTab._(
          tabId: tabId,
          id: id,
          title: title,
          icon: icon,
          toolType: toolType,
          initialArgs: initialArgs,
          argsVersion: argsVersion,
          pane: pane,
        );

  @override
  Map<String, dynamic> toJson() => {
    'type': 'tool',
    'id': id,
    'title': title,
    'toolType': toolType.name,
    if (initialArgs != null) 'initialArgs': initialArgs,
    'argsVersion': argsVersion,
    'pane': pane.name,
  };
}

T _parseEnum<T extends Enum>(
  List<T> values,
  String? name, {
  required T fallback,
}) {
  if (name == null) return fallback;
  return values.where((v) => v.name == name).firstOrNull ?? fallback;
}

Map<String, dynamic> _containerToJson(MountedContainer c) => {
  'uri': c.uri,
  'displayName': c.displayName,
  'volId': c.volId,
  'rootFiles': c.rootFiles,
  'mountedAt': c.mountedAt.toIso8601String(),
  'totalSpace': c.totalSpace,
  'freeSpace': c.freeSpace,
  'containerFormat': c.containerFormat,
  'readOnly': c.readOnly,
};

MountedContainer _containerFromJson(Map<String, dynamic> json) =>
    MountedContainer(
      uri: json['uri'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      volId: (json['volId'] as num?)?.toInt() ?? 0,
      rootFiles: (json['rootFiles'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      mountedAt:
          DateTime.tryParse(json['mountedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      totalSpace: (json['totalSpace'] as num?)?.toInt() ?? 0,
      freeSpace: (json['freeSpace'] as num?)?.toInt() ?? 0,
      containerFormat: json['containerFormat'] as String? ?? 'veracrypt',
      readOnly: json['readOnly'] as bool? ?? false,
    );
