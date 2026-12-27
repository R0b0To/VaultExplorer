import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/models/file_item_action.dart';
import 'package:vaultexplorer/data/models/file_manager_action.dart';
import 'package:vaultexplorer/core/theme/skin/file_manager_skin.dart';
import 'package:vaultexplorer/data/models/grid_aspect_ratio.dart';
import 'package:vaultexplorer/data/models/grid_corner_style.dart';
import 'package:vaultexplorer/data/models/long_file_name_display_mode.dart';
import 'package:vaultexplorer/data/models/masonry_style.dart';
import 'package:vaultexplorer/data/models/playlist_transition_effect.dart';
import 'package:vaultexplorer/data/models/animated_thumbnail_mode.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/models/thumbnail_settings.dart';
import 'package:vaultexplorer/data/models/media_viewer_toolbar_config.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

enum FileDetailColumn {
  date,
  size,
  type;

  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    FileDetailColumn.date => l10n.sortFieldDate,
    FileDetailColumn.size => l10n.sortFieldSize,
    FileDetailColumn.type => l10n.sortFieldType,
  };

  IconData get icon => switch (this) {
    FileDetailColumn.date => Icons.schedule_rounded,
    FileDetailColumn.size => Icons.data_usage_rounded,
    FileDetailColumn.type => Icons.category_outlined,
  };

  String toJson() => name;

  static FileDetailColumn? fromJson(String? value) {
    for (final c in FileDetailColumn.values) {
      if (c.name == value) return c;
    }
    return null;
  }
}

class FileManagerToolbarConfig {
  /// Grouped by what the buttons do: find / create, shape the current list
  /// (view mode, sort, filter), switch what the screen is showing (gallery,
  /// music, play media -- the mode switches sit side by side), and the
  /// overflow menu last, as on every Android toolbar.
  static const List<FileManagerAction> defaultActionOrder = [
    FileManagerAction.search,
    FileManagerAction.add,
    FileManagerAction.viewToggle,
    FileManagerAction.sort,
    FileManagerAction.filter,
    FileManagerAction.gallery,
    FileManagerAction.musicMode,
    FileManagerAction.playMedia,
    FileManagerAction.options,
  ];

  /// Default orders shipped before [defaultActionOrder] was regrouped. A saved
  /// order that is exactly one of these was never rearranged by the user, so
  /// it moves to the current default; any other saved order is kept as is.
  static const List<List<FileManagerAction>> _previousDefaultOrders = [
    [
      FileManagerAction.search,
      FileManagerAction.add,
      FileManagerAction.gallery,
      FileManagerAction.viewToggle,
      FileManagerAction.sort,
      FileManagerAction.filter,
      FileManagerAction.options,
    ],
    [
      FileManagerAction.search,
      FileManagerAction.add,
      FileManagerAction.gallery,
      FileManagerAction.viewToggle,
      FileManagerAction.sort,
      FileManagerAction.filter,
      FileManagerAction.options,
      FileManagerAction.playMedia,
      FileManagerAction.musicMode,
    ],
  ];

  static bool _sameOrder(List<FileManagerAction> a, List<FileManagerAction> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  final List<FileManagerAction> order;
  final Set<FileManagerAction> hidden;
  final bool showBreadcrumbBar;
  final bool showStatsBar;
  final bool showBookmarkBar;
  final bool showHiddenFiles;

  /// Whether gallery and category views include folders that hold a
  /// `.nomedia` file (the marker that asks gallery apps to ignore a folder).
  final bool showNoMediaFolders;
  final bool showMediaCarousel;
  final bool autoStartPlaylistMode;
  final bool rememberPerFolderLayout;

  /// When true, switching the file-list layout mode puts every
  /// pinch-adjustable size (list zoom, grid and masonry column counts) back
  /// at its default -- see [withDefaultSizes].
  final bool resetSizeOnLayoutChange;
  final bool autoHideAppBar;
  final bool autoHideTabBar;
  final bool autoHideToolbar;
  final bool autoHideBreadcrumbBar;
  final bool useFabForToolbar;
  final bool bottomSelectionBar;
  final Map<String, String> folderLayoutModes;

  /// The layout last chosen in a vault file or folder picker, as
  /// `BrowserLayoutMode.toJson`. Null until one is chosen there.
  final String? pickerLayoutMode;
  final Map<String, String> folderGridAspectRatios;
  final Map<String, String> folderSortModes;

  /// URIs of storages (vaults, local storage, external drives) that currently
  /// have gallery mode active.
  final Set<String> galleryModeStorageUris;

  /// The folders each storage's gallery scans, by storage URI: paths from the
  /// storage root, subfolders included. A storage with no entry (or an empty
  /// list) is scanned whole. Kept on this device like the other per-storage
  /// state, and not exported.
  final Map<String, List<String>> galleryFoldersByStorage;
  final Set<String> skipGalleryPromptStorageUris;
  final Set<String> skipMusicPromptStorageUris;

  /// URIs of storages whose music mode was on the last time it was read from
  /// the storage itself. Only a hint kept on this device so a vault can open
  /// straight into the right view before its own saved setting (the source of
  /// truth, stored inside the vault) has been read; it holds no folders or
  /// other content, and is corrected as soon as the real setting is known.
  final Set<String> musicModeStorageUris;

  /// URIs of vaults or storage locations whose bookmark groups are collapsed
  /// on the Home page. This is device-local UI state; bookmark data stays with
  /// its existing store. The sidebar keeps its own set
  /// ([collapsedDrawerBookmarkGroupUris]), so folding a group in one place
  /// does not fold it in the other.
  final Set<String> collapsedBookmarkGroupUris;

  /// Same as [collapsedBookmarkGroupUris], for the navigation drawer / docked
  /// sidebar.
  final Set<String> collapsedDrawerBookmarkGroupUris;

  final List<FileDetailColumn> detailColumnsOrder;
  final Set<FileDetailColumn> hiddenDetailColumns;

  /// Widths the user dragged the details-table columns to, at normal text
  /// size. A column that is not here has its default width.
  final Map<FileDetailColumn, double> detailColumnWidths;

  /// Order and visibility of the actions in the item actions sheet and the
  /// selection bar. Always holds every [FileItemAction] exactly once (see
  /// [fromJson]).
  final List<FileItemAction> itemActionsOrder;
  final Set<FileItemAction> hiddenItemActions;

  /// The actions the item sheet shows in its horizontal quick row; every other
  /// action is a list row. At most [FileItemAction.maxQuickActions]. Their
  /// order within the row (and the list) is [itemActionsOrder].
  final Set<FileItemAction> quickItemActions;
  final bool showGridFileNames;
  final GridAspectRatio gridAspectRatio;

  /// Corner shape of grid/masonry cards (applies to both views).
  final GridCornerStyle gridCornerStyle;

  /// Justified rows or equal-width columns in the masonry layout.
  final MasonryStyle masonryStyle;

  /// Gap between grid/masonry cards in logical px (0 = touching). Applies to
  /// both views.
  final int gridSpacing;
  static const int defaultGridSpacing = 8;
  static const int minGridSpacing = 0;
  static const int maxGridSpacing = 24;

  final bool showListThumbnails;
  final bool showItemActionsMenu;

  /// Whether tapping a list row's leading icon/thumbnail toggles that item's
  /// selection. Off: the icon is part of the row and a tap opens the item;
  /// selecting then starts with a long press.
  final bool selectByIcon;

  /// Whether items open on a double-click (or double-tap) instead of a single
  /// one. On: a click selects an item and a second click on it opens it, as in
  /// a desktop file manager. Off: one tap or click opens it.
  final bool doubleClickToOpen;

  /// Whether file names are listed with their extension ("report.pdf") or
  /// without ("report"). Folders have no extension and are unaffected.
  final bool showFileExtensions;
  final LongFileNameDisplayMode longFileNameDisplayMode;
  final double listZoomLevel;
  final int gridColumnsPortrait;
  final int gridColumnsLandscape;
  final int masonryColumnsPortrait;
  final int masonryColumnsLandscape;
  final PlaylistTransitionEffect playlistTransitionEffect;

  /// The app-wide thumbnail default: what every vault that has no thumbnail
  /// settings of its own ("Use global default") uses.
  final ThumbnailCacheMode defaultThumbnailCacheMode;
  final ThumbnailQuality defaultThumbnailQuality;

  /// Whether gallery thumbnails of GIFs (and optionally videos) animate.
  /// One app-wide choice: it is a way of drawing the thumbnail, not a
  /// storage setting, so vaults, Local Storage and the decoy file manager
  /// all follow it.
  final AnimatedThumbnailMode animatedThumbnails;

  /// Independent storage choice for the gallery metadata index in vaults.
  final ThumbnailCacheMode defaultGalleryMetadataCacheMode;

  /// Local Storage and decoy file manager gallery metadata index storage.
  final ThumbnailCacheMode localStorageGalleryMetadataCacheMode;

  /// The app-wide music-index storage choice for vaults without an override.
  final ThumbnailCacheMode defaultMusicIndexCacheMode;

  /// Music-index storage for Local Storage and the decoy file manager.
  final ThumbnailCacheMode localStorageMusicIndexCacheMode;

  /// The thumbnail settings shared by Local Storage and the decoy file
  /// manager. Deliberately a slot of its own rather than a fallback to the
  /// vault default -- see `resolveThumbnailSettings`.
  final ThumbnailCacheMode localStorageThumbnailCacheMode;
  final ThumbnailQuality localStorageThumbnailQuality;
  final MediaViewerToolbarConfig mediaViewerToolbarConfig;

  /// How file and folder icons, their backgrounds and names look in the
  /// file manager. See [FileManagerSkin].
  final FileManagerSkin skin;

  const FileManagerToolbarConfig({
    required this.order,
    required this.hidden,
    this.showBreadcrumbBar = true,
    this.showStatsBar = true,
    this.showBookmarkBar = false,
    this.showHiddenFiles = false,
    this.showNoMediaFolders = false,
    this.showMediaCarousel = true,
    this.autoStartPlaylistMode = true,
    this.rememberPerFolderLayout = true,
    this.resetSizeOnLayoutChange = true,
    this.autoHideAppBar = false,
    this.autoHideTabBar = false,
    this.autoHideToolbar = false,
    this.autoHideBreadcrumbBar = false,
    this.useFabForToolbar = false,
    this.bottomSelectionBar = false,
    this.folderLayoutModes = const {},
    this.pickerLayoutMode,
    this.folderGridAspectRatios = const {},
    this.folderSortModes = const {},
    this.galleryModeStorageUris = const {},
    this.galleryFoldersByStorage = const {},
    this.skipGalleryPromptStorageUris = const {},
    this.skipMusicPromptStorageUris = const {},
    this.musicModeStorageUris = const {},
    this.collapsedBookmarkGroupUris = const {},
    this.collapsedDrawerBookmarkGroupUris = const {},
    this.detailColumnsOrder = const [
      FileDetailColumn.date,
      FileDetailColumn.size,
      FileDetailColumn.type,
    ],
    this.hiddenDetailColumns = const {FileDetailColumn.type},
    this.detailColumnWidths = const {},
    this.itemActionsOrder = FileItemAction.values,
    this.hiddenItemActions = const {},
    this.quickItemActions = FileItemAction.defaultQuickActions,
    this.showGridFileNames = true,
    this.gridAspectRatio = GridAspectRatio.square,
    this.gridCornerStyle = GridCornerStyle.rounded,
    this.masonryStyle = MasonryStyle.rows,
    this.gridSpacing = defaultGridSpacing,
    this.showListThumbnails = true,
    this.showItemActionsMenu = false,
    this.selectByIcon = true,
    this.doubleClickToOpen = false,
    this.showFileExtensions = true,
    this.longFileNameDisplayMode = LongFileNameDisplayMode.ellipsizeEnd,
    this.listZoomLevel = 1.0,
    this.gridColumnsPortrait = 3,
    this.gridColumnsLandscape = 5,
    this.masonryColumnsPortrait = 2,
    this.masonryColumnsLandscape = 4,
    this.playlistTransitionEffect = PlaylistTransitionEffect.slide,
    this.defaultThumbnailCacheMode = ThumbnailCacheMode.disabled,
    this.defaultThumbnailQuality = ThumbnailQuality.defaultAutoQuality,
    this.animatedThumbnails = AnimatedThumbnailMode.off,
    this.defaultGalleryMetadataCacheMode = ThumbnailCacheMode.inContainer,
    this.localStorageGalleryMetadataCacheMode = ThumbnailCacheMode.disabled,
    this.defaultMusicIndexCacheMode = ThumbnailCacheMode.inContainer,
    this.localStorageMusicIndexCacheMode = ThumbnailCacheMode.appCache,
    this.localStorageThumbnailCacheMode = ThumbnailCacheMode.disabled,
    this.localStorageThumbnailQuality = ThumbnailQuality.defaultAutoQuality,
    this.mediaViewerToolbarConfig = const MediaViewerToolbarConfig(),
    this.skin = FileManagerSkin.classic,
  });

  factory FileManagerToolbarConfig.defaults() => FileManagerToolbarConfig(
    order: defaultActionOrder,
    hidden: {FileManagerAction.playMedia},
    showBreadcrumbBar: true,
    showStatsBar: true,
    showBookmarkBar: false,
    showHiddenFiles: false,
    showNoMediaFolders: false,
    showMediaCarousel: true,
    autoStartPlaylistMode: true,
    rememberPerFolderLayout: true,
    resetSizeOnLayoutChange: true,
    autoHideAppBar: false,
    autoHideTabBar: false,
    autoHideToolbar: false,
    autoHideBreadcrumbBar: false,
    useFabForToolbar: false,
    bottomSelectionBar: false,
    folderLayoutModes: {},
    folderGridAspectRatios: {},
    folderSortModes: {},
    galleryModeStorageUris: {},
    galleryFoldersByStorage: {},
    skipGalleryPromptStorageUris: {},
    skipMusicPromptStorageUris: {},
    musicModeStorageUris: {},
    detailColumnsOrder: [
      FileDetailColumn.date,
      FileDetailColumn.size,
      FileDetailColumn.type,
    ],
    hiddenDetailColumns: {FileDetailColumn.type},
    detailColumnWidths: {},
    itemActionsOrder: FileItemAction.values,
    hiddenItemActions: {},
    quickItemActions: FileItemAction.defaultQuickActions,
    showGridFileNames: true,
    gridAspectRatio: GridAspectRatio.square,
    gridCornerStyle: GridCornerStyle.rounded,
    masonryStyle: MasonryStyle.rows,
    gridSpacing: defaultGridSpacing,
    // Desktop lists default to plain file icons; thumbnails stay on for
    // phones, and can be turned on from the options menu.
    showListThumbnails: !PlatformFeatures.isDesktop,
    showItemActionsMenu: false,
    selectByIcon: true,
    doubleClickToOpen: PlatformFeatures.isDesktop,
    showFileExtensions: true,
    longFileNameDisplayMode: LongFileNameDisplayMode.ellipsizeEnd,
    listZoomLevel: 1.0,
    gridColumnsPortrait: 3,
    gridColumnsLandscape: 5,
    masonryColumnsPortrait: 2,
    masonryColumnsLandscape: 4,
    playlistTransitionEffect: PlaylistTransitionEffect.slide,
    defaultThumbnailCacheMode: ThumbnailCacheMode.disabled,
    defaultThumbnailQuality: ThumbnailQuality.defaultAutoQuality,
    animatedThumbnails: AnimatedThumbnailMode.off,
    defaultGalleryMetadataCacheMode: ThumbnailCacheMode.inContainer,
    localStorageGalleryMetadataCacheMode: ThumbnailCacheMode.disabled,
    defaultMusicIndexCacheMode: ThumbnailCacheMode.inContainer,
    localStorageMusicIndexCacheMode: ThumbnailCacheMode.appCache,
    localStorageThumbnailCacheMode: ThumbnailCacheMode.disabled,
    localStorageThumbnailQuality: ThumbnailQuality.defaultAutoQuality,
    mediaViewerToolbarConfig: MediaViewerToolbarConfig(),
    skin: FileManagerSkin.classic,
  );

  /// [defaultThumbnailCacheMode] + [defaultThumbnailQuality] as one value.
  ThumbnailSettings get defaultThumbnails => ThumbnailSettings(
    cacheMode: defaultThumbnailCacheMode,
    quality: defaultThumbnailQuality,
  );

  /// The Local Storage / decoy slot as one value.
  ThumbnailSettings get localStorageThumbnails => ThumbnailSettings(
    cacheMode: localStorageThumbnailCacheMode,
    quality: localStorageThumbnailQuality,
  );

  List<FileManagerAction> get visible =>
      order.where((a) => !hidden.contains(a)).toList(growable: false);

  /// [itemActionsOrder] without the hidden actions.
  List<FileItemAction> get visibleItemActions => itemActionsOrder
      .where((a) => !hiddenItemActions.contains(a))
      .toList(growable: false);

  List<FileDetailColumn> get visibleDetailColumns => detailColumnsOrder
      .where((c) => !hiddenDetailColumns.contains(c))
      .toList(growable: false);

  /// Copy with every pinch-adjustable size -- list zoom and the grid /
  /// masonry column counts, portrait and landscape -- back at its default.
  /// Used when [resetSizeOnLayoutChange] is on and the layout mode changes.
  /// Reads the values from [FileManagerToolbarConfig.defaults] so the
  /// defaults stay defined in one place.
  FileManagerToolbarConfig withDefaultSizes() {
    final d = FileManagerToolbarConfig.defaults();
    return copyWith(
      listZoomLevel: d.listZoomLevel,
      gridColumnsPortrait: d.gridColumnsPortrait,
      gridColumnsLandscape: d.gridColumnsLandscape,
      masonryColumnsPortrait: d.masonryColumnsPortrait,
      masonryColumnsLandscape: d.masonryColumnsLandscape,
    );
  }

  /// Shared key format for every per-folder override map
  /// ([folderLayoutModes], [folderGridAspectRatios], [folderSortModes]) so
  /// all call sites disambiguate folders the same way -- a container's URI
  /// followed by the directory's path within it. Centralized here instead
  /// of being rebuilt inline at each call site so a future map can't drift
  /// onto a subtly different key format.
  static String folderKey(String containerUri, String dirPath) =>
      '$containerUri:$dirPath';

  GridAspectRatio getGridAspectRatioForFolder(
    String containerUri,
    String dirPath,
  ) {
    if (rememberPerFolderLayout) {
      final saved = folderGridAspectRatios[folderKey(containerUri, dirPath)];
      if (saved != null) {
        return GridAspectRatio.fromJson(saved);
      }
    }
    return gridAspectRatio;
  }

  /// Raw (undecoded) per-folder sort value for [containerUri]/[dirPath], or
  /// null when there's no saved override yet or per-folder memory is off.
  /// Returned raw (rather than decoded to a `SortBy`) so this model doesn't
  /// need to depend on the browser feature's `SortBy` type -- callers decode
  /// it with `decodeFolderSortState` (see mixins/sort_mixin.dart).
  String? getRawFolderSortMode(String containerUri, String dirPath) {
    if (!rememberPerFolderLayout) return null;
    return folderSortModes[folderKey(containerUri, dirPath)];
  }

  bool isGalleryModeForStorage(String containerUri) =>
      galleryModeStorageUris.contains(containerUri);

  FileManagerToolbarConfig withGalleryModeForStorage(
    String containerUri,
    bool enabled,
  ) {
    final next = Set<String>.from(galleryModeStorageUris);
    if (enabled) {
      next.add(containerUri);
    } else {
      next.remove(containerUri);
    }
    return copyWith(galleryModeStorageUris: next);
  }

  /// The folders [containerUri]'s gallery is limited to; empty when it scans
  /// the whole storage.
  List<String> galleryFoldersForStorage(String containerUri) =>
      galleryFoldersByStorage[containerUri] ?? const <String>[];

  /// [folders] replaces the choice for [containerUri]; an empty list goes back
  /// to scanning the whole storage and leaves no entry behind.
  FileManagerToolbarConfig withGalleryFoldersForStorage(
    String containerUri,
    List<String> folders,
  ) {
    final next = Map<String, List<String>>.from(galleryFoldersByStorage);
    if (folders.isEmpty) {
      next.remove(containerUri);
    } else {
      next[containerUri] = List<String>.unmodifiable(folders);
    }
    return copyWith(galleryFoldersByStorage: next);
  }

  /// Whether the gallery mode prompt was dismissed with "Don't ask again" for
  /// [containerUri].
  bool isGalleryPromptSkippedForStorage(String containerUri) =>
      skipGalleryPromptStorageUris.contains(containerUri);

  FileManagerToolbarConfig withGalleryPromptSkippedForStorage(
    String containerUri,
    bool skipped,
  ) {
    if (skipped == skipGalleryPromptStorageUris.contains(containerUri)) {
      return this;
    }
    final next = Set<String>.from(skipGalleryPromptStorageUris);
    if (skipped) {
      next.add(containerUri);
    } else {
      next.remove(containerUri);
    }
    return copyWith(skipGalleryPromptStorageUris: next);
  }

  /// Whether the music mode prompt was dismissed with "Don't ask again" for
  /// [containerUri].
  bool isMusicPromptSkippedForStorage(String containerUri) =>
      skipMusicPromptStorageUris.contains(containerUri);

  FileManagerToolbarConfig withMusicPromptSkippedForStorage(
    String containerUri,
    bool skipped,
  ) {
    if (skipped == skipMusicPromptStorageUris.contains(containerUri)) {
      return this;
    }
    final next = Set<String>.from(skipMusicPromptStorageUris);
    if (skipped) {
      next.add(containerUri);
    } else {
      next.remove(containerUri);
    }
    return copyWith(skipMusicPromptStorageUris: next);
  }

  /// Whether the music mode hint says it is on for [containerUri].
  bool isMusicModeHintedForStorage(String containerUri) =>
      musicModeStorageUris.contains(containerUri);

  FileManagerToolbarConfig withMusicModeHintForStorage(
    String containerUri,
    bool enabled,
  ) {
    if (enabled == musicModeStorageUris.contains(containerUri)) return this;
    final next = Set<String>.from(musicModeStorageUris);
    if (enabled) {
      next.add(containerUri);
    } else {
      next.remove(containerUri);
    }
    return copyWith(musicModeStorageUris: next);
  }

  FileManagerToolbarConfig copyWith({
    List<FileManagerAction>? order,
    Set<FileManagerAction>? hidden,
    bool? showBreadcrumbBar,
    bool? showStatsBar,
    bool? showBookmarkBar,
    bool? showHiddenFiles,
    bool? showNoMediaFolders,
    bool? showMediaCarousel,
    bool? autoStartPlaylistMode,
    bool? rememberPerFolderLayout,
    bool? resetSizeOnLayoutChange,
    bool? autoHideAppBar,
    bool? autoHideTabBar,
    bool? autoHideToolbar,
    bool? autoHideBreadcrumbBar,
    bool? useFabForToolbar,
    bool? bottomSelectionBar,
    Map<String, String>? folderLayoutModes,
    String? pickerLayoutMode,
    Map<String, String>? folderGridAspectRatios,
    Map<String, String>? folderSortModes,
    Set<String>? galleryModeStorageUris,
    Map<String, List<String>>? galleryFoldersByStorage,
    Set<String>? skipGalleryPromptStorageUris,
    Set<String>? skipMusicPromptStorageUris,
    Set<String>? musicModeStorageUris,
    Set<String>? collapsedBookmarkGroupUris,
    Set<String>? collapsedDrawerBookmarkGroupUris,
    List<FileDetailColumn>? detailColumnsOrder,
    Set<FileDetailColumn>? hiddenDetailColumns,
    Map<FileDetailColumn, double>? detailColumnWidths,
    List<FileItemAction>? itemActionsOrder,
    Set<FileItemAction>? hiddenItemActions,
    Set<FileItemAction>? quickItemActions,
    bool? showGridFileNames,
    GridAspectRatio? gridAspectRatio,
    GridCornerStyle? gridCornerStyle,
    MasonryStyle? masonryStyle,
    int? gridSpacing,
    bool? showListThumbnails,
    bool? showItemActionsMenu,
    bool? selectByIcon,
    bool? doubleClickToOpen,
    bool? showFileExtensions,
    LongFileNameDisplayMode? longFileNameDisplayMode,
    double? listZoomLevel,
    int? gridColumnsPortrait,
    int? gridColumnsLandscape,
    int? masonryColumnsPortrait,
    int? masonryColumnsLandscape,
    PlaylistTransitionEffect? playlistTransitionEffect,
    ThumbnailCacheMode? defaultThumbnailCacheMode,
    ThumbnailQuality? defaultThumbnailQuality,
    AnimatedThumbnailMode? animatedThumbnails,
    ThumbnailCacheMode? defaultGalleryMetadataCacheMode,
    ThumbnailCacheMode? localStorageGalleryMetadataCacheMode,
    ThumbnailCacheMode? defaultMusicIndexCacheMode,
    ThumbnailCacheMode? localStorageMusicIndexCacheMode,
    ThumbnailCacheMode? localStorageThumbnailCacheMode,
    ThumbnailQuality? localStorageThumbnailQuality,
    MediaViewerToolbarConfig? mediaViewerToolbarConfig,
    FileManagerSkin? skin,
  }) => FileManagerToolbarConfig(
    order: order ?? this.order,
    hidden: hidden ?? this.hidden,
    showBreadcrumbBar: showBreadcrumbBar ?? this.showBreadcrumbBar,
    showStatsBar: showStatsBar ?? this.showStatsBar,
    showBookmarkBar: showBookmarkBar ?? this.showBookmarkBar,
    showHiddenFiles: showHiddenFiles ?? this.showHiddenFiles,
    showNoMediaFolders: showNoMediaFolders ?? this.showNoMediaFolders,
    showMediaCarousel: showMediaCarousel ?? this.showMediaCarousel,
    autoStartPlaylistMode: autoStartPlaylistMode ?? this.autoStartPlaylistMode,
    rememberPerFolderLayout:
        rememberPerFolderLayout ?? this.rememberPerFolderLayout,
    resetSizeOnLayoutChange:
        resetSizeOnLayoutChange ?? this.resetSizeOnLayoutChange,
    autoHideAppBar: autoHideAppBar ?? this.autoHideAppBar,
    autoHideTabBar: autoHideTabBar ?? this.autoHideTabBar,
    autoHideToolbar: autoHideToolbar ?? this.autoHideToolbar,
    autoHideBreadcrumbBar: autoHideBreadcrumbBar ?? this.autoHideBreadcrumbBar,
    useFabForToolbar: useFabForToolbar ?? this.useFabForToolbar,
    bottomSelectionBar: bottomSelectionBar ?? this.bottomSelectionBar,
    folderLayoutModes: folderLayoutModes ?? this.folderLayoutModes,
    pickerLayoutMode: pickerLayoutMode ?? this.pickerLayoutMode,
    folderGridAspectRatios:
        folderGridAspectRatios ?? this.folderGridAspectRatios,
    folderSortModes: folderSortModes ?? this.folderSortModes,
    galleryModeStorageUris:
        galleryModeStorageUris ?? this.galleryModeStorageUris,
    galleryFoldersByStorage:
        galleryFoldersByStorage ?? this.galleryFoldersByStorage,
    skipGalleryPromptStorageUris:
        skipGalleryPromptStorageUris ?? this.skipGalleryPromptStorageUris,
    skipMusicPromptStorageUris:
        skipMusicPromptStorageUris ?? this.skipMusicPromptStorageUris,
    musicModeStorageUris: musicModeStorageUris ?? this.musicModeStorageUris,
    collapsedBookmarkGroupUris:
        collapsedBookmarkGroupUris ?? this.collapsedBookmarkGroupUris,
    collapsedDrawerBookmarkGroupUris:
        collapsedDrawerBookmarkGroupUris ??
        this.collapsedDrawerBookmarkGroupUris,
    detailColumnsOrder: detailColumnsOrder ?? this.detailColumnsOrder,
    hiddenDetailColumns: hiddenDetailColumns ?? this.hiddenDetailColumns,
    detailColumnWidths: detailColumnWidths ?? this.detailColumnWidths,
    itemActionsOrder: itemActionsOrder ?? this.itemActionsOrder,
    hiddenItemActions: hiddenItemActions ?? this.hiddenItemActions,
    quickItemActions: quickItemActions ?? this.quickItemActions,
    showGridFileNames: showGridFileNames ?? this.showGridFileNames,
    gridAspectRatio: gridAspectRatio ?? this.gridAspectRatio,
    gridCornerStyle: gridCornerStyle ?? this.gridCornerStyle,
    masonryStyle: masonryStyle ?? this.masonryStyle,
    gridSpacing: (gridSpacing ?? this.gridSpacing).clamp(
      minGridSpacing,
      maxGridSpacing,
    ),
    showListThumbnails: showListThumbnails ?? this.showListThumbnails,
    showItemActionsMenu: showItemActionsMenu ?? this.showItemActionsMenu,
    selectByIcon: selectByIcon ?? this.selectByIcon,
    doubleClickToOpen: doubleClickToOpen ?? this.doubleClickToOpen,
    showFileExtensions: showFileExtensions ?? this.showFileExtensions,
    longFileNameDisplayMode:
        longFileNameDisplayMode ?? this.longFileNameDisplayMode,
    listZoomLevel: listZoomLevel ?? this.listZoomLevel,
    gridColumnsPortrait: gridColumnsPortrait ?? this.gridColumnsPortrait,
    gridColumnsLandscape: gridColumnsLandscape ?? this.gridColumnsLandscape,
    masonryColumnsPortrait:
        masonryColumnsPortrait ?? this.masonryColumnsPortrait,
    masonryColumnsLandscape:
        masonryColumnsLandscape ?? this.masonryColumnsLandscape,
    playlistTransitionEffect:
        playlistTransitionEffect ?? this.playlistTransitionEffect,
    defaultThumbnailCacheMode:
        defaultThumbnailCacheMode ?? this.defaultThumbnailCacheMode,
    defaultThumbnailQuality:
        defaultThumbnailQuality ?? this.defaultThumbnailQuality,
    animatedThumbnails: animatedThumbnails ?? this.animatedThumbnails,
    defaultGalleryMetadataCacheMode:
        defaultGalleryMetadataCacheMode ?? this.defaultGalleryMetadataCacheMode,
    localStorageGalleryMetadataCacheMode:
        localStorageGalleryMetadataCacheMode ??
        this.localStorageGalleryMetadataCacheMode,
    defaultMusicIndexCacheMode:
        defaultMusicIndexCacheMode ?? this.defaultMusicIndexCacheMode,
    localStorageMusicIndexCacheMode:
        localStorageMusicIndexCacheMode ?? this.localStorageMusicIndexCacheMode,
    localStorageThumbnailCacheMode:
        localStorageThumbnailCacheMode ?? this.localStorageThumbnailCacheMode,
    localStorageThumbnailQuality:
        localStorageThumbnailQuality ?? this.localStorageThumbnailQuality,
    mediaViewerToolbarConfig:
        mediaViewerToolbarConfig ?? this.mediaViewerToolbarConfig,
    skin: skin ?? this.skin,
  );

  // -- Which export each field belongs to -------------------------------------
  //
  // Every key of [toJson] is in exactly one of these three sets (a test
  // enforces it), so a new option has to be classified when it is added.

  /// Look and layout of the file manager: toolbar buttons and their order,
  /// which bars are shown, list/grid/masonry sizing and style, and the
  /// media viewer's button layout. Travels with App skin -> Export.
  static const Set<String> interfaceKeys = {
    'order',
    'hidden',
    'showBreadcrumbBar',
    'showStatsBar',
    'showBookmarkBar',
    'showMediaCarousel',
    'autoHideAppBar',
    'autoHideTabBar',
    'autoHideToolbar',
    'autoHideBreadcrumbBar',
    'useFabForToolbar',
    'bottomSelectionBar',
    'detailColumnsOrder',
    'hiddenDetailColumns',
    'detailColumnWidths',
    'itemActionsOrder',
    'hiddenItemActions',
    'quickItemActions',
    'showGridFileNames',
    'gridAspectRatio',
    'gridCornerStyle',
    'masonryStyle',
    'gridSpacing',
    'showListThumbnails',
    'showItemActionsMenu',
    'showFileExtensions',
    'longFileNameDisplayMode',
    'listZoomLevel',
    'gridColumnsPortrait',
    'gridColumnsLandscape',
    'masonryColumnsPortrait',
    'masonryColumnsLandscape',
    'playlistTransitionEffect',
    'skin',
  };

  /// How the file manager behaves rather than how it looks. Travels with
  /// Settings -> Export, in the `fileManagerBehavior` section; the look and
  /// layout half travels in its `interface` section.
  static const Set<String> behaviorKeys = {
    'showHiddenFiles',
    'showNoMediaFolders',
    'selectByIcon',
    'doubleClickToOpen',
    'autoStartPlaylistMode',
    'rememberPerFolderLayout',
    'resetSizeOnLayoutChange',
    'defaultThumbnailCacheMode',
    'defaultThumbnailQuality',
    'animatedThumbnails',
    'defaultGalleryMetadataCacheMode',
    'localStorageGalleryMetadataCacheMode',
    'defaultMusicIndexCacheMode',
    'localStorageMusicIndexCacheMode',
    'localStorageThumbnailCacheMode',
    'localStorageThumbnailQuality',
  };

  /// Per-container UI state kept on this device and never exported (see
  /// [SettingsBackupService]); the import side keeps whatever this device
  /// already has. The folder maps use `containerUri:dirPath` keys, while
  /// collapsed bookmark groups use the container URI.
  static const Set<String> perFolderKeys = {
    'folderLayoutModes',
    'pickerLayoutMode',
    'folderGridAspectRatios',
    'folderSortModes',
    'galleryModeStorageUris',
    'galleryFoldersByStorage',
    'skipGalleryPromptStorageUris',
    'skipMusicPromptStorageUris',
    'musicModeStorageUris',
    'collapsedBookmarkGroupUris',
    'collapsedDrawerBookmarkGroupUris',
  };

  /// The nested media viewer config is split between the two exports, so it is
  /// handled by its own `interfaceToJson`/`behaviorToJson`.
  static const String _mediaViewerKey = 'mediaViewerToolbarConfig';

  Map<String, dynamic> interfaceToJson() {
    final all = toJson();
    return {
      for (final key in interfaceKeys) key: all[key],
      _mediaViewerKey: mediaViewerToolbarConfig.interfaceToJson(),
    };
  }

  Map<String, dynamic> behaviorToJson() {
    final all = toJson();
    return {
      for (final key in behaviorKeys) key: all[key],
      _mediaViewerKey: mediaViewerToolbarConfig.behaviorToJson(),
    };
  }

  /// A copy of this with the layout taken from [other]. Behavior and the
  /// per-folder maps of this device are kept.
  FileManagerToolbarConfig withInterfaceFrom(FileManagerToolbarConfig other) =>
      FileManagerToolbarConfig.fromJson({
        ...toJson(),
        ...other.interfaceToJson(),
        _mediaViewerKey: mediaViewerToolbarConfig
            .withInterfaceFrom(other.mediaViewerToolbarConfig)
            .toJson(),
      });

  /// A copy of this with the behavior taken from [other]. Layout and the
  /// per-folder maps of this device are kept.
  FileManagerToolbarConfig withBehaviorFrom(FileManagerToolbarConfig other) =>
      FileManagerToolbarConfig.fromJson({
        ...toJson(),
        ...other.behaviorToJson(),
        _mediaViewerKey: mediaViewerToolbarConfig
            .withBehaviorFrom(other.mediaViewerToolbarConfig)
            .toJson(),
      });

  Map<String, dynamic> toJson() => {
    'order': order.map((a) => a.toJson()).toList(),
    'hidden': hidden.map((a) => a.toJson()).toList(),
    'showBreadcrumbBar': showBreadcrumbBar,
    'showStatsBar': showStatsBar,
    'showBookmarkBar': showBookmarkBar,
    'showHiddenFiles': showHiddenFiles,
    'showNoMediaFolders': showNoMediaFolders,
    'showMediaCarousel': showMediaCarousel,
    'autoStartPlaylistMode': autoStartPlaylistMode,
    'rememberPerFolderLayout': rememberPerFolderLayout,
    'resetSizeOnLayoutChange': resetSizeOnLayoutChange,
    'autoHideAppBar': autoHideAppBar,
    'autoHideTabBar': autoHideTabBar,
    'autoHideToolbar': autoHideToolbar,
    'autoHideBreadcrumbBar': autoHideBreadcrumbBar,
    'useFabForToolbar': useFabForToolbar,
    'bottomSelectionBar': bottomSelectionBar,
    'folderLayoutModes': folderLayoutModes,
    'pickerLayoutMode': pickerLayoutMode,
    'folderGridAspectRatios': folderGridAspectRatios,
    'folderSortModes': folderSortModes,
    'galleryModeStorageUris': galleryModeStorageUris.toList()..sort(),
    'galleryFoldersByStorage': galleryFoldersByStorage,
    'skipGalleryPromptStorageUris': skipGalleryPromptStorageUris.toList()
      ..sort(),
    'skipMusicPromptStorageUris': skipMusicPromptStorageUris.toList()..sort(),
    'musicModeStorageUris': musicModeStorageUris.toList()..sort(),
    'collapsedBookmarkGroupUris': collapsedBookmarkGroupUris.toList()..sort(),
    'collapsedDrawerBookmarkGroupUris': collapsedDrawerBookmarkGroupUris
        .toList()
      ..sort(),
    'detailColumnsOrder': detailColumnsOrder.map((c) => c.toJson()).toList(),
    'hiddenDetailColumns': hiddenDetailColumns.map((c) => c.toJson()).toList(),
    'detailColumnWidths': {
      for (final e in detailColumnWidths.entries) e.key.toJson(): e.value,
    },
    'itemActionsOrder': itemActionsOrder.map((a) => a.toJson()).toList(),
    'hiddenItemActions': hiddenItemActions.map((a) => a.toJson()).toList(),
    'quickItemActions': quickItemActions.map((a) => a.toJson()).toList(),
    'showGridFileNames': showGridFileNames,
    'gridAspectRatio': gridAspectRatio.toJson(),
    'gridCornerStyle': gridCornerStyle.toJson(),
    'masonryStyle': masonryStyle.toJson(),
    'gridSpacing': gridSpacing,
    'showListThumbnails': showListThumbnails,
    'showItemActionsMenu': showItemActionsMenu,
    'selectByIcon': selectByIcon,
    'doubleClickToOpen': doubleClickToOpen,
    'showFileExtensions': showFileExtensions,
    'longFileNameDisplayMode': longFileNameDisplayMode.toJson(),
    'listZoomLevel': listZoomLevel,
    'gridColumnsPortrait': gridColumnsPortrait,
    'gridColumnsLandscape': gridColumnsLandscape,
    'masonryColumnsPortrait': masonryColumnsPortrait,
    'masonryColumnsLandscape': masonryColumnsLandscape,
    'playlistTransitionEffect': playlistTransitionEffect.toJson(),
    'defaultThumbnailCacheMode': defaultThumbnailCacheMode.toJson(),
    'defaultThumbnailQuality': defaultThumbnailQuality.toJson(),
    'animatedThumbnails': animatedThumbnails.toJson(),
    'defaultGalleryMetadataCacheMode': defaultGalleryMetadataCacheMode.toJson(),
    'localStorageGalleryMetadataCacheMode': localStorageGalleryMetadataCacheMode
        .toJson(),
    'defaultMusicIndexCacheMode': defaultMusicIndexCacheMode.toJson(),
    'localStorageMusicIndexCacheMode': localStorageMusicIndexCacheMode.toJson(),
    'localStorageThumbnailCacheMode': localStorageThumbnailCacheMode.toJson(),
    'localStorageThumbnailQuality': localStorageThumbnailQuality.toJson(),
    'mediaViewerToolbarConfig': mediaViewerToolbarConfig.toJson(),
    'skin': skin.toJson(),
  };

  factory FileManagerToolbarConfig.fromJson(Map<String, dynamic>? j) {
    if (j == null) return FileManagerToolbarConfig.defaults();
    final rawOrder = (j['order'] as List<dynamic>? ?? [])
        .map((v) => FileManagerAction.fromJson(v as String?))
        .whereType<FileManagerAction>()
        .toList();
    final actionsInSavedOrder = rawOrder.toSet();
    final neverRearranged = _previousDefaultOrders.any(
      (old) => _sameOrder(old, rawOrder),
    );
    if (neverRearranged) {
      rawOrder
        ..clear()
        ..addAll(defaultActionOrder);
    }
    for (final a in defaultActionOrder) {
      if (!rawOrder.contains(a)) rawOrder.add(a);
    }
    final hidden = (j['hidden'] as List<dynamic>? ?? [])
        .map((v) => FileManagerAction.fromJson(v as String?))
        .whereType<FileManagerAction>()
        .toSet();
    // Older configs predate the media-play action. Keep it available in the
    // toolbar settings, but don't crowd the default bar with a newly appended
    // button unless it was already part of the saved order.
    if (!actionsInSavedOrder.contains(FileManagerAction.playMedia)) {
      hidden.add(FileManagerAction.playMedia);
    }
    final rawDetailColumns = (j['detailColumnsOrder'] as List<dynamic>? ?? [])
        .map((v) => FileDetailColumn.fromJson(v as String?))
        .whereType<FileDetailColumn>()
        .toList();
    for (final c in FileDetailColumn.values) {
      if (!rawDetailColumns.contains(c)) rawDetailColumns.add(c);
    }
    final hiddenDetailColumns = j.containsKey('hiddenDetailColumns')
        ? (j['hiddenDetailColumns'] as List<dynamic>? ?? [])
              .map((v) => FileDetailColumn.fromJson(v as String?))
              .whereType<FileDetailColumn>()
              .toSet()
        : const {FileDetailColumn.type};
    final detailColumnWidths = <FileDetailColumn, double>{};
    final rawWidths = j['detailColumnWidths'];
    if (rawWidths is Map) {
      rawWidths.forEach((key, value) {
        final column = FileDetailColumn.fromJson(key as String?);
        if (column != null && value is num && value.isFinite) {
          detailColumnWidths[column] = value.toDouble();
        }
      });
    }
    // Unknown names are dropped, duplicates collapsed, and any action the
    // stored list lacks (a config from before the action existed) is
    // appended in its default position order, so the list is always complete.
    final seenItemActions = <FileItemAction>{};
    final rawItemActions = (j['itemActionsOrder'] as List<dynamic>? ?? [])
        .map((v) => FileItemAction.fromJson(v as String?))
        .whereType<FileItemAction>()
        .where(seenItemActions.add)
        .toList();
    for (final a in FileItemAction.values) {
      if (!rawItemActions.contains(a)) rawItemActions.add(a);
    }
    final hiddenItemActions = (j['hiddenItemActions'] as List<dynamic>? ?? [])
        .map((v) => FileItemAction.fromJson(v as String?))
        .whereType<FileItemAction>()
        .toSet();
    // Absent in configs from before the quick row was configurable: keep the
    // original four. A stored list longer than the row can hold is cut.
    final rawQuickItemActions = j['quickItemActions'] as List<dynamic>?;
    final quickItemActions = rawQuickItemActions == null
        ? FileItemAction.defaultQuickActions
        : rawQuickItemActions
              .map((v) => FileItemAction.fromJson(v as String?))
              .whereType<FileItemAction>()
              .toSet()
              .take(FileItemAction.maxQuickActions)
              .toSet();
    final rawFolderLayoutModes =
        (j['folderLayoutModes'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v as String),
        ) ??
        const <String, String>{};
    final rawFolderGridAspectRatios =
        (j['folderGridAspectRatios'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v as String),
        ) ??
        const <String, String>{};
    final rawFolderSortModes =
        (j['folderSortModes'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v as String),
        ) ??
        const <String, String>{};
    final collapsedBookmarkGroupUris =
        (j['collapsedBookmarkGroupUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final collapsedDrawerBookmarkGroupUris =
        (j['collapsedDrawerBookmarkGroupUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final galleryModeStorageUris =
        (j['galleryModeStorageUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final galleryFoldersByStorage = <String, List<String>>{};
    final rawGalleryFolders = j['galleryFoldersByStorage'];
    if (rawGalleryFolders is Map) {
      rawGalleryFolders.forEach((uri, folders) {
        if (uri is! String || uri.isEmpty || folders is! List) return;
        final cleaned = [
          for (final f in folders)
            if (f is String && f.isNotEmpty) f,
        ];
        if (cleaned.isNotEmpty) galleryFoldersByStorage[uri] = cleaned;
      });
    }
    final musicModeStorageUris =
        (j['musicModeStorageUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final skipGalleryPromptStorageUris =
        (j['skipGalleryPromptStorageUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final skipMusicPromptStorageUris =
        (j['skipMusicPromptStorageUris'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((uri) => uri.isNotEmpty)
            .toSet();
    final defaultThumbnailCacheMode =
        ThumbnailCacheMode.fromJson(
          j['defaultThumbnailCacheMode'] as String?,
        ) ??
        ThumbnailCacheMode.disabled;
    final animatedThumbnails = AnimatedThumbnailMode.fromJson(
      j['animatedThumbnails'],
    );
    final defaultThumbnailQuality = j.containsKey('defaultThumbnailQuality')
        ? ThumbnailQuality.fromJson(j['defaultThumbnailQuality'])
        : ThumbnailQuality.defaultAutoQuality;
    // Configs saved before Local Storage had a thumbnail slot of its own
    // used the app-wide default for it, so an absent slot is seeded from the
    // default's value: upgrading changes nothing about how Local Storage
    // looks, and from then on the two are independent.
    final localStorageThumbnailCacheMode =
        j.containsKey('localStorageThumbnailCacheMode')
        ? (ThumbnailCacheMode.fromJson(
                j['localStorageThumbnailCacheMode'] as String?,
              ) ??
              defaultThumbnailCacheMode)
        : defaultThumbnailCacheMode;
    final localStorageThumbnailQuality =
        j.containsKey('localStorageThumbnailQuality')
        ? ThumbnailQuality.fromJson(j['localStorageThumbnailQuality'])
        : defaultThumbnailQuality;
    // Vault gallery metadata has always been stored inside the vault. Older
    // Local Storage configs followed the thumbnail destination, so preserve
    // that choice until the two settings are changed independently.
    final defaultGalleryMetadataCacheMode =
        ThumbnailCacheMode.fromJson(
          j['defaultGalleryMetadataCacheMode'] as String?,
        ) ??
        ThumbnailCacheMode.inContainer;
    final localStorageGalleryMetadataCacheMode =
        ThumbnailCacheMode.fromJson(
          j['localStorageGalleryMetadataCacheMode'] as String?,
        ) ??
        localStorageThumbnailCacheMode;
    final defaultMusicIndexCacheMode =
        ThumbnailCacheMode.fromJson(
          j['defaultMusicIndexCacheMode'] as String?,
        ) ??
        ThumbnailCacheMode.inContainer;
    final localStorageMusicIndexCacheMode =
        ThumbnailCacheMode.fromJson(
          j['localStorageMusicIndexCacheMode'] as String?,
        ) ??
        ThumbnailCacheMode.appCache;
    final longFileNameDisplayMode =
        LongFileNameDisplayMode.fromJson(
          j['longFileNameDisplayMode'] as String?,
        ) ??
        LongFileNameDisplayMode.ellipsizeEnd;
    final mediaViewerConfig = j.containsKey('mediaViewerToolbarConfig')
        ? MediaViewerToolbarConfig.fromJson(
            j['mediaViewerToolbarConfig'] as Map<String, dynamic>?,
          )
        : MediaViewerToolbarConfig.defaults();

    return FileManagerToolbarConfig(
      order: rawOrder,
      hidden: hidden,
      showBreadcrumbBar: j['showBreadcrumbBar'] as bool? ?? true,
      showStatsBar: j['showStatsBar'] as bool? ?? true,
      showBookmarkBar: j['showBookmarkBar'] as bool? ?? false,
      showHiddenFiles: j['showHiddenFiles'] as bool? ?? false,
      showNoMediaFolders: j['showNoMediaFolders'] as bool? ?? false,
      showMediaCarousel: j['showMediaCarousel'] as bool? ?? true,
      autoStartPlaylistMode: j['autoStartPlaylistMode'] as bool? ?? true,
      rememberPerFolderLayout: j['rememberPerFolderLayout'] as bool? ?? true,
      resetSizeOnLayoutChange: j['resetSizeOnLayoutChange'] as bool? ?? true,
      autoHideAppBar: j['autoHideAppBar'] as bool? ?? false,
      autoHideTabBar: j['autoHideTabBar'] as bool? ?? false,
      autoHideToolbar: j['autoHideToolbar'] as bool? ?? false,
      autoHideBreadcrumbBar: j['autoHideBreadcrumbBar'] as bool? ?? false,
      useFabForToolbar: j['useFabForToolbar'] as bool? ?? false,
      bottomSelectionBar: j['bottomSelectionBar'] as bool? ?? false,
      folderLayoutModes: rawFolderLayoutModes,
      pickerLayoutMode: j['pickerLayoutMode'] as String?,
      folderGridAspectRatios: rawFolderGridAspectRatios,
      folderSortModes: rawFolderSortModes,
      galleryModeStorageUris: galleryModeStorageUris,
      galleryFoldersByStorage: galleryFoldersByStorage,
      skipGalleryPromptStorageUris: skipGalleryPromptStorageUris,
      skipMusicPromptStorageUris: skipMusicPromptStorageUris,
      musicModeStorageUris: musicModeStorageUris,
      collapsedBookmarkGroupUris: collapsedBookmarkGroupUris,
      collapsedDrawerBookmarkGroupUris: collapsedDrawerBookmarkGroupUris,
      detailColumnsOrder: rawDetailColumns.isEmpty
          ? const [
              FileDetailColumn.date,
              FileDetailColumn.size,
              FileDetailColumn.type,
            ]
          : rawDetailColumns,
      hiddenDetailColumns: hiddenDetailColumns,
      detailColumnWidths: detailColumnWidths,
      itemActionsOrder: rawItemActions,
      hiddenItemActions: hiddenItemActions,
      quickItemActions: quickItemActions,
      showGridFileNames: j['showGridFileNames'] as bool? ?? true,
      gridAspectRatio: GridAspectRatio.fromJson(
        j['gridAspectRatio'] as String?,
      ),
      // Absent in configs saved before these options existed -> the
      // original look (rounded, 8px gaps).
      masonryStyle: MasonryStyle.fromJson(j['masonryStyle'] as String?),
      gridCornerStyle: GridCornerStyle.fromJson(
        j['gridCornerStyle'] as String?,
      ),
      gridSpacing: ((j['gridSpacing'] as num?)?.toInt() ?? defaultGridSpacing)
          .clamp(minGridSpacing, maxGridSpacing),
      showListThumbnails:
          j['showListThumbnails'] as bool? ?? !PlatformFeatures.isDesktop,
      showItemActionsMenu: j['showItemActionsMenu'] as bool? ?? false,
      // Absent in configs saved before these options existed -> the original
      // behavior (icon taps select; names shown in full).
      selectByIcon: j['selectByIcon'] as bool? ?? true,
      doubleClickToOpen:
          j['doubleClickToOpen'] as bool? ?? PlatformFeatures.isDesktop,
      showFileExtensions: j['showFileExtensions'] as bool? ?? true,
      longFileNameDisplayMode: longFileNameDisplayMode,
      listZoomLevel: (j['listZoomLevel'] as num?)?.toDouble() ?? 1.0,
      gridColumnsPortrait: (j['gridColumnsPortrait'] as num?)?.toInt() ?? 3,
      gridColumnsLandscape: (j['gridColumnsLandscape'] as num?)?.toInt() ?? 5,
      masonryColumnsPortrait:
          (j['masonryColumnsPortrait'] as num?)?.toInt() ?? 2,
      masonryColumnsLandscape:
          (j['masonryColumnsLandscape'] as num?)?.toInt() ?? 4,
      playlistTransitionEffect: PlaylistTransitionEffect.fromJson(
        j['playlistTransitionEffect'] as String?,
      ),
      defaultThumbnailCacheMode: defaultThumbnailCacheMode,
      defaultThumbnailQuality: defaultThumbnailQuality,
      animatedThumbnails: animatedThumbnails,
      defaultGalleryMetadataCacheMode: defaultGalleryMetadataCacheMode,
      localStorageGalleryMetadataCacheMode:
          localStorageGalleryMetadataCacheMode,
      defaultMusicIndexCacheMode: defaultMusicIndexCacheMode,
      localStorageMusicIndexCacheMode: localStorageMusicIndexCacheMode,
      localStorageThumbnailCacheMode: localStorageThumbnailCacheMode,
      localStorageThumbnailQuality: localStorageThumbnailQuality,
      mediaViewerToolbarConfig: mediaViewerConfig,
      // Absent in configs saved before skins existed -> classic.
      skin: FileManagerSkin.fromJson(j['skin']),
    );
  }
}
