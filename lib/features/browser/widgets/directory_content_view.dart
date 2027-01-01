import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/layout/desktop_panel_route.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/features/browser/export_to_device.dart';
import 'package:vaultexplorer/features/browser/metadata/metadata_edit_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/filesystem/mounted_container_filesystem.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/features/browser/remembered_app_capture.dart';
import 'package:vaultexplorer/core/widgets/close_on_container_lock.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/theme/file_manager_skin_scope.dart';
import 'package:vaultexplorer/core/theme/predictive_back_preference.dart';
import 'package:vaultexplorer/core/theme/app_skin_tokens.dart';
import 'package:vaultexplorer/core/utils/cancellation_token.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/utils/path_clipboard.dart';
import 'package:vaultexplorer/core/utils/mouse_nav_buttons.dart';
import 'package:vaultexplorer/core/windowing/view_focus.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_transfer_service.dart';
import 'package:vaultexplorer/core/engine/desktop/dropped_paths.dart';
import 'package:vaultexplorer/core/utils/listing_job.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/keyboard_shortcuts.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/natural_sort.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/features/activity/clipboard_fab.dart';
import 'package:vaultexplorer/features/activity/app_bar_transfer_button.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/features/auto_lock/exposure_lock_conflict_dialog.dart';
import 'package:vaultexplorer/core/widgets/full_screen_drag_drawer.dart';
import 'package:vaultexplorer/core/widgets/layout/resizable_split_pane.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/data/models/masonry_style.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/core/models/archive_models.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/core/models/clipboard_item.dart';
import 'package:vaultexplorer/data/models/file_manager_action.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/data/models/grid_aspect_ratio.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/models/vault_delete_after_import_mode.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/providers/external_storage_locations_provider.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/thumbnail_settings_resolver.dart';
import 'package:vaultexplorer/data/services/cross_container_clipboard.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/data/services/file_manager_toolbar_service.dart';
import 'package:vaultexplorer/data/services/media_aspect_ratio_cache.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';
import 'package:vaultexplorer/features/browser/archive_file_viewer.dart';
import 'package:vaultexplorer/features/browser/archive_preview_file.dart';
import 'package:vaultexplorer/features/browser/browser_dialogs.dart';
import 'package:vaultexplorer/features/browser/widgets/inline_rename.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_chrome_hub.dart';
import 'package:vaultexplorer/features/browser/controllers/preview_pane_window_state.dart';
import 'package:vaultexplorer/features/browser/controllers/chrome_bar_slot.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/models/browser_back_policy.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_operations_controller.dart';
import 'package:vaultexplorer/data/models/vault_marks.dart';
import 'package:vaultexplorer/features/browser/controllers/bookmark_navigation_request.dart';
import 'package:vaultexplorer/features/browser/controllers/storage_root_request.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_pins_bookmarks_controller.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_search_controller.dart';
import 'package:vaultexplorer/features/browser/widgets/archive_paste_options_sheet.dart';
import 'package:vaultexplorer/features/browser/widgets/file_browser_doc_provider_controller.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_selection_controller.dart';
import 'package:vaultexplorer/features/browser/controllers/file_browser_sort_controller.dart';
import 'package:vaultexplorer/features/browser/file_browser_listing.dart';
import 'package:vaultexplorer/features/browser/file_browser_predicates.dart';
import 'package:vaultexplorer/features/browser/file_open_dispatch.dart';
import 'package:vaultexplorer/core/utils/sort_mixin.dart';
import 'package:vaultexplorer/features/browser/services/folder_document_provider_service.dart';
import 'package:vaultexplorer/features/browser/services/media_scan_service.dart';
import 'package:vaultexplorer/core/api/vault_book_api.dart';
import 'package:vaultexplorer/core/utils/comic_pages.dart'
    hide naturalCompare;
import 'package:vaultexplorer/features/browser/viewer/books/comic_reader_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/books/epub_reader_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/html_viewer_screen.dart';
import 'package:vaultexplorer/core/utils/media_viewer_constants.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/pdf_viewer_screen.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_screen.dart';
import 'package:vaultexplorer/features/browser/widgets/add_item_menu_button.dart';
import 'package:vaultexplorer/core/widgets/menus/folder_background_context_menu.dart';
import 'package:vaultexplorer/features/browser/widgets/vault_listing_notices.dart';
import 'package:vaultexplorer/features/tools/widgets/tool_view_builder.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_drag_session.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_item_drag.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_item_drop_target.dart';
import 'package:vaultexplorer/features/browser/widgets/external_file_drop_zone.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_pane_scope.dart';
import 'package:vaultexplorer/features/browser/widgets/file_manager_more_menu_button.dart';
import 'package:vaultexplorer/features/browser/gallery/gallery_layout.dart';
import 'package:vaultexplorer/features/browser/gallery/gallery_scope_sheet.dart';
import 'package:vaultexplorer/features/browser/services/category_walk_policy.dart';
import 'package:vaultexplorer/core/utils/sync_ignore_matcher.dart'
    show kVaultMetaDir;
import 'package:vaultexplorer/features/browser/widgets/cover_thumbnail_support.dart';
import 'package:vaultexplorer/features/browser/widgets/file_grid_view.dart';
import 'package:vaultexplorer/features/browser/widgets/compact_row_metrics.dart';
import 'package:vaultexplorer/features/browser/widgets/file_list_view.dart';
import 'package:vaultexplorer/features/browser/widgets/file_masonry_view.dart';
import 'package:vaultexplorer/features/browser/widgets/auto_hide_scroll_host.dart';
import 'package:vaultexplorer/features/browser/widgets/bookmark_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_preview_pane.dart';
import 'package:vaultexplorer/features/browser/widgets/bottom_search_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/desktop_nav_row.dart';
import 'package:vaultexplorer/features/browser/widgets/breadcrumb_path_codec.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_app_bar_builder.dart';
import 'package:vaultexplorer/features/browser/widgets/category_content_view.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_app_bar_factory.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_body_builder.dart';
import 'package:vaultexplorer/features/browser/widgets/conflict_resolution_sheet.dart';
import 'package:vaultexplorer/features/browser/widgets/delete_originals_dialog.dart';
import 'package:vaultexplorer/features/browser/widgets/file_item_actions_sheet.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/file_info_sheet.dart';
import 'package:vaultexplorer/features/browser/widgets/file_manager_action_bar.dart';
import 'package:vaultexplorer/features/browser/widgets/file_manager_options_menu_button.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_screen.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/browser/widgets/filter_menu_button.dart';
import 'package:vaultexplorer/features/browser/widgets/folder_document_provider_sheet.dart';
import 'package:vaultexplorer/features/sync/services/sync_providers.dart';
import 'package:vaultexplorer/features/sync/services/sync_status.dart';
import 'package:vaultexplorer/features/sync/ui/sync_status_banner.dart';
import 'package:vaultexplorer/features/browser/widgets/folder_thumbnail_preview.dart';
import 'package:vaultexplorer/features/browser/widgets/layout_mode_menu_button.dart';
import 'package:vaultexplorer/features/browser/widgets/open_with_dialog.dart';
import 'package:vaultexplorer/features/browser/widgets/sort_menu_button.dart';
import 'package:vaultexplorer/features/library/controllers/music_mode.dart';
import 'package:vaultexplorer/features/library/controllers/library_providers.dart';
import 'package:vaultexplorer/features/library/widgets/music_mode_actions.dart';
import 'package:vaultexplorer/features/library/widgets/music_mode_bar.dart';
import 'package:vaultexplorer/features/camera/audio_capture_screen.dart';
import 'package:vaultexplorer/features/camera/background/background_capture_host.dart';
import 'package:vaultexplorer/features/camera/camera_capture_screen.dart';
import 'package:vaultexplorer/features/image_editor/image_editor_screen.dart';
import 'package:vaultexplorer/features/video_editor/video_editor_screen.dart';
import 'package:vaultexplorer/features/audio_editor/audio_editor_screen.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';
import 'package:vaultexplorer/features/sync/ui/sync_rule_editor_sheet.dart';
import 'package:vaultexplorer/core/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_sheet.dart';
import 'package:vaultexplorer/features/browser/widgets/encrypted_file_prompt.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_detail_screen.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_edit_screen.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/models/file_category.dart';
import 'package:vaultexplorer/core/widgets/menus/back_dismissible_menu_anchor.dart';

// PathSegment used to be declared in this file; it now lives in the
// navigation controller (see FileBrowserNavigation). Re-exported from here
// rather than updating every other file that imports PathSegment via this
// file (breadcrumb_bar.dart, browser_app_bar_builder.dart,
// vault_browser_sheet.dart, and the decoy/local file explorer's own
// screens/controllers, which reuse the same type) -- keeps this a pure
// relocation with zero blast radius on unrelated files.
export 'package:vaultexplorer/features/browser/controllers/file_browser_navigation_controller.dart'
    show PathSegment;

part 'directory_content_view_archive.dart';
part 'directory_content_view_import.dart';
part 'directory_content_view_menus.dart';
part 'directory_content_view_open.dart';
part 'directory_content_view_operations.dart';

// The recursive "play media here" scan (previously
// _scanMediaRecursively/_ScanSemaphore/the _maxScan* constants, all
// private to this file) now lives in MediaScanService
// (services/media_scan_service.dart) -- extracted so it's exercisable
// without a widget tree and so it can share BoundedSemaphore
// (core/utils/bounded_semaphore.dart) instead of duplicating it. This
// screen only keeps the thin "kick off a scan, show progress/cancel"
// glue -- see _startMediaViewerFromCurrentLocation and _cancelMediaScan
// below. FileBrowserSearch's own deep-search scan
// (file_browser_search_controller.dart) still keeps its own separate
// depth-guard constant; that one wasn't part of this pass.

double _fadeScrimOpacity(double progress) {
  const start = 0.08;
  const midpoint = 0.18;
  const end = 0.30;

  if (progress < start) {
    return 0.0;
  } else if (progress <= midpoint) {
    return ((progress - start) / (midpoint - start)).clamp(0.0, 1.0);
  } else if (progress < end) {
    return ((end - progress) / (end - midpoint)).clamp(0.0, 1.0);
  }
  return 0.0;
}

typedef _SelectedBrowserEntry = ({
  TabId stateKey,
  MountedContainer container,
  String currentDirPath,
  RawEntry entry,
  bool insideArchive,
});

typedef _BrowserAppBarBuilder =
    PreferredSizeWidget Function(
      BuildContext context, {
      required bool selectionMode,
    });

/// Stateful directory viewport. It owns only location-specific content and
/// delegates app bar, tab strip, FAB, and bottom chrome to its host.
class DirectoryContentView extends ConsumerStatefulWidget {
  final MountedContainer container;
  final MountedContainer? Function(int volId)? resolveContainer;
  final ThumbnailCacheMode? thumbnailCacheMode;
  final ThumbnailQuality? thumbnailQuality;
  final VoidCallback? onUserActivity;

  /// Passed straight through to [buildBrowserAppBar] -- see its doc
  /// comments. Both default to the screen's normal, always-pushed-from-
  /// the-dashboard behavior; decoy mode is the only caller that overrides
  /// them, since it embeds this screen with no dashboard route beneath it.
  final bool showBackButton;
  final Widget Function(Widget title)? wrapAppBarTitle;
  final VoidCallback? onOpenStorageSwitcher;

  /// Session identity supplied by the workspace that hosts this viewport.
  /// Every viewport belongs to a workspace; decoy mode hosts its own, flagged
  /// [BrowserTabsConfig.appRoot].
  final TabId tabId;
  final BrowserTabsConfig workspaceConfig;

  /// Directory to open at instead of the container root (new tabs opened on
  /// a folder). Only read when the screen is first created.
  final String? initialPath;
  final ScrollController? scrollController;
  final bool isDualPane;
  final bool showSidebarButton;

  const DirectoryContentView({
    super.key,
    required this.container,
    this.thumbnailCacheMode,
    this.thumbnailQuality,
    this.onUserActivity,
    this.resolveContainer,
    this.showBackButton = true,
    this.wrapAppBarTitle,
    this.onOpenStorageSwitcher,
    required this.tabId,
    required this.workspaceConfig,
    this.initialPath,
    this.scrollController,
    this.isDualPane = false,
    this.showSidebarButton = true,
  });

  @override
  ConsumerState<DirectoryContentView> createState() =>
      _DirectoryContentViewState();
}

/// State of one directory viewport. The hosting `BrowserTabsShell` owns the
/// window chrome (app bar, tab strip, drawer, FAB, bottom bar); this state
/// only publishes the pieces it builds.
class _DirectoryContentViewState extends ConsumerState<DirectoryContentView>
    with WidgetsBindingObserver {
  _BrowserAppBarBuilder? _latestAppBarBuilder;
  int? _regularAppBarSignature;
  BrowserAppBarFactory? _regularAppBarFactory;
  int? _selectionAppBarSignature;
  BrowserAppBarFactory? _selectionAppBarFactory;

  Object? _dbgLastNav;
  Object? _dbgLastSel;
  Object? _dbgLastAggSel;
  Object? _dbgLastSort;
  Object? _dbgLastSearch;
  Object? _dbgLastToolbar;
  Object? _dbgLastItems;
  bool? _dbgLastDragLocked;
  (Size, EdgeInsets, EdgeInsets, Orientation)? _dbgLastMq;
  ColorScheme? _dbgLastTheme;

  BrowserAppBarFactory _appBarFactoryFor({
    required int signature,
    required bool selectionMode,
  }) {
    if (selectionMode) {
      if (_selectionAppBarSignature == signature &&
          _selectionAppBarFactory != null) {
        return _selectionAppBarFactory!;
      }
      _selectionAppBarSignature = signature;
      return _selectionAppBarFactory = (context) =>
          _latestAppBarBuilder!(context, selectionMode: true);
    }

    if (_regularAppBarSignature == signature && _regularAppBarFactory != null) {
      return _regularAppBarFactory!;
    }
    _regularAppBarSignature = signature;
    return _regularAppBarFactory = (context) =>
        _latestAppBarBuilder!(context, selectionMode: false);
  }

  // ── Navigation (FileBrowserNavigation controller) ────────────────────────
  // pathStack/currentItems/isLoading/isListingTruncated/statusMessage/
  // statusIsError/freeSpace/layoutMode/currentFilter/archiveContext/
  // isContainerLocked/back-gesture-preview state all moved to
  // fileBrowserNavigationProvider(tabId) -- see
  // controllers/file_browser_navigation_controller.dart. Kept as
  // same-named getters (matching the existing _search/_pinsBookmarks/
  // _mountedDocProviderFolders pattern already used in this file) so the
  // hundreds of read call-sites throughout this file don't need to change.
  TabId get _tabId => widget.tabId;
  TabId get _stateKey => widget.tabId;

  // ── Workspace state ──────────────────────────────────────────────────────
  bool _wasActiveTab = true;
  bool _wasMultiTab = false;
  bool _wasVisibleTab = true;
  ProviderSubscription<BrowserTabsState>? _workspaceSubscription;

  BrowserTabsState get _workspaceState =>
      ref.read(browserTabsProvider(widget.workspaceConfig));

  /// Where this viewport contributes its app bar, FAB and bottom bar, and
  /// where it learns which tabs are on screen.
  late final BrowserChromeHub _chrome = ref.read(
    browserChromeProvider(widget.workspaceConfig),
  );

  BrowserTabs get _workspaceNotifier =>
      ref.read(browserTabsProvider(widget.workspaceConfig).notifier);

  List<BrowserTabState> get _workspaceTabs => _workspaceState.tabs;

  /// True when this viewport is the active (focused) tab.
  /// Hidden tabs stay mounted in PageView's keep-alive cache, so anything that is
  /// app-global (predictive back, system back, auto-lock activity) must be
  /// gated on this or every hidden tab would react too.
  bool get _isActiveTab =>
      ref.read(activeBrowserTabProvider(widget.workspaceConfig))?.tabId ==
      _tabId;

  /// True when this viewport is on screen: the active tab, or the second pane
  /// in dual-pane browsing. An on-screen pane must keep its listing fresh even
  /// while the other pane has focus; focus alone only decides who gets back,
  /// chrome and activity.
  bool get _isVisibleTab => _isVisibleWhen(active: _isActiveTab);

  bool _isVisibleWhen({required bool active}) =>
      active || _chrome.visibleTabs.value.contains(widget.tabId);

  bool get _hasMultipleTabs => _workspaceState.hasMultiple;

  void _onWorkspaceChanged(BrowserTabsState? previous, BrowserTabsState next) {
    if (!mounted) return;
    final active = next.activeTabId == _tabId;
    final multi = next.hasMultiple;
    final flipped = active != _wasActiveTab || multi != _wasMultiTab;
    _wasActiveTab = active;
    _wasMultiTab = multi;

    // PopScope.canPop depends on both flags, so rebuild when they flip.
    if (flipped) setState(() {});

    _syncVisibility(active: active);
  }

  void _onVisibleTabsChanged() => _syncVisibility(active: _isActiveTab);

  /// Refreshes a stale listing the moment this viewport comes on screen.
  /// Operations targeting this location may have completed while it was off
  /// screen; its cached list is kept until then, and refreshed once before it
  /// is presented again.
  void _syncVisibility({required bool active}) {
    if (!mounted) return;
    final visible = _isVisibleWhen(active: active);
    final becameVisible = visible && !_wasVisibleTab;
    _wasVisibleTab = visible;
    if (!becameVisible) return;
    final nav = ref.read(fileBrowserNavigationProvider(_stateKey));
    if (nav.needsRefresh && nav.pathStack.isNotEmpty) {
      _loadDirectoryContents(_currentDirPath, refresh: true);
    }
  }

  bool get _currentListingMayChangeExternally {
    // SAF-backed added storage (including cloud providers such as Google
    // Drive) has its own listing cache. Force a fresh provider query after
    // returning from another app that may have changed its contents.
    if (widget.container.isSafStorage) return true;
    if (_containerRecord?.documentProvider == true) return true;
    final currentPath = _currentDirPath;
    final exposedPaths = ref.read(
      fileBrowserDocProviderProvider(widget.container.volId),
    );
    return exposedPaths.any(
      (exposedPath) =>
          _isPathWithin(currentPath, exposedPath) ||
          _isPathWithin(exposedPath, currentPath),
    );
  }

  bool _isPathWithin(String path, String ancestor) =>
      ancestor.isEmpty || path == ancestor || path.startsWith('$ancestor/');

  bool _hasOsClipboardContent = false;
  DateTime? _lastOsClipboardCheck;
  bool _osClipboardCheckInFlight = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && PlatformFeatures.isDesktop) {
      unawaited(_refreshOsClipboardAvailability(force: true));
    }
    if (state != AppLifecycleState.resumed ||
        !_initialLoadDone ||
        !_currentListingMayChangeExternally) {
      return;
    }

    final nav = ref.read(fileBrowserNavigationProvider(_stateKey));
    if (nav.pathStack.isEmpty || nav.archiveContext != null) return;
    if (!_isVisibleTab) {
      _navNotifier.markNeedsRefresh();
      return;
    }

    FolderThumbnailPreview.clearSessionCache();
    unawaited(_loadDirectoryContents(nav.currentDirPath, refresh: true));
  }

  FileBrowserNavigationState get _nav =>
      ref.watch(fileBrowserNavigationProvider(_stateKey));
  FileBrowserNavigation get _navNotifier =>
      ref.read(fileBrowserNavigationProvider(_stateKey).notifier);

  List<PathSegment> get _pathStack => _nav.pathStack;
  List<PathSegment> get _forwardStack => _nav.forwardStack;
  List<RawEntry> get _currentItems => _nav.currentItems;
  List<RawEntry> get _activePlaceholders =>
      _opSvc.getActivePlaceholders(widget.container.volId, _currentDirPath);
  Set<String> get _pendingDeletedNames =>
      _opSvc.getPendingDeletedNames(widget.container.volId, _currentDirPath);
  bool get _isLoading => _nav.isLoading;
  bool get _isListingTruncated => _nav.isListingTruncated;
  String? get _statusMessage => _nav.statusMessage;

  /// Key for the status banner's [AnimatedSwitcher]. Normally each distinct
  /// message should get its own cross-fade, so keying on the text itself is
  /// right. But the media-scan banner rewrites its text every
  /// [mediaScanProgressInterval] folders (MediaScanService), and on a
  /// large tree that can happen
  /// many times a second -- far faster than the fade can finish -- so
  /// keying on the literal text there restarts the transition mid-fade on
  /// every tick, which reads as the banner flickering/flashing instead of
  /// smoothly showing a live count. While a scan is in progress, use one
  /// stable key so the count updates in place without re-triggering the
  /// fade; a real change in what's shown (e.g. scanning -> cancelled/error)
  /// still swaps `_mediaScanInProgress` and gets its own transition.
  Object get _statusBannerKey =>
      _mediaScanInProgress ? 'media_scan_progress' : (_statusMessage ?? '');
  bool get _statusIsError => _nav.statusIsError;
  int? get _freeSpace => _nav.freeSpace;
  BrowserLayoutMode get _layoutMode => _nav.layoutMode;
  String? get _currentFilter => _nav.currentFilter;
  ArchiveContext? get _archiveContext => _nav.archiveContext;
  bool get _isContainerLocked => _nav.isContainerLocked;
  final ValueNotifier<double?> _backGestureProgress = ValueNotifier<double?>(
    null,
  );
  final ValueNotifier<bool> _backGestureShowPreview = ValueNotifier<bool>(
    false,
  );
  List<RawEntry>? _cachedPreviewSource;
  String? _cachedPreviewDirPath;
  SortBy? _cachedPreviewSortBy;
  bool? _cachedPreviewSortAsc;
  bool? _cachedPreviewShowHidden;
  List<RawEntry>? _cachedSortedPreviewItems;
  List<RawEntry>? get _backGesturePreviewItems => _nav.backGesturePreviewItems;
  BrowserLayoutMode? get _backGesturePreviewLayoutMode =>
      _nav.backGesturePreviewLayoutMode;
  String? get _backGesturePreviewDirPath => _nav.backGesturePreviewDirPath;
  bool get _backGesturePreviewAtRoot => _nav.backGesturePreviewAtRoot;

  bool _initialized = false;

  /// True when this view is picking up a tab whose location already exists --
  /// the tab was kept when the vault was hidden behind Mask Mode and is being
  /// shown again (see `BrowserSessionStore`). A brand-new tab always starts
  /// with an empty path stack, because only this view initializes it. A
  /// resumed tab must stay where it was left, not jump back to
  /// [DirectoryContentView.initialPath].
  bool _resumedNavigation = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _resumedNavigation = ref
          .read(fileBrowserNavigationProvider(_stateKey))
          .pathStack
          .isNotEmpty;
      final rootLabel = context.l10n.rootFolderLabel;

      // Defer provider mutations and initial loading until after the first frame builds
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _navNotifier.initRoot(rootLabel: rootLabel);
        _navNotifier.setFreeSpace(
          widget.container.totalSpace > 0 && widget.container.freeSpace >= 0
              ? widget.container.freeSpace
              : null,
        );
        _initSettingsAndContents();
        _loadToolbarConfig();
        _refreshMountedDocProviderFolders();
      });
    }
  }

  ScrollController _browserScrollController = ScrollController();
  // Not final: replaced on every folder change, see
  // [_resetBrowserScrollController].
  GlobalKey<FileMasonryViewState> _masonryKey =
      GlobalKey<FileMasonryViewState>();
  GlobalKey<FileGridViewState> _gridKey = GlobalKey<FileGridViewState>();
  GlobalKey<FileListViewState> _listKey = GlobalKey<FileListViewState>();
  ScrollController _backGesturePreviewScrollController = ScrollController();

  void _resetBrowserScrollController({double initialOffset = 0.0}) {
    if (widget.scrollController != null) {
      if (_browserScrollController.hasClients) {
        _browserScrollController.jumpTo(initialOffset);
      }
      return;
    }
    final old = _browserScrollController;
    _browserScrollController = ScrollController(
      initialScrollOffset: initialOffset,
    );
    // The list, grid and gallery (masonry) views are keyed by GlobalKeys (so
    // reveals can ask them where a tile sits), and a GlobalKey lets the view's
    // state, and the scroll position inside it, move into the next folder's
    // subtree. A kept position absorbs the one it replaces and ignores the new
    // controller's `initialScrollOffset`, so going back would land where the
    // folder just left was scrolled to, not where this one was left. New keys
    // give the next folder a fresh view that starts at the saved offset on its
    // first frame, which is what the predictive back preview already shows.
    _listKey = GlobalKey<FileListViewState>();
    _gridKey = GlobalKey<FileGridViewState>();
    _masonryKey = GlobalKey<FileMasonryViewState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.dispose();
    });
  }

  void _resetBackGesturePreviewScrollController({double initialOffset = 0.0}) {
    final old = _backGesturePreviewScrollController;
    _backGesturePreviewScrollController = ScrollController(
      initialScrollOffset: initialOffset,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.dispose();
    });
  }

  Future<void> _saveExtensionPreference(String ext, String preference) async {
    final cleanExt = ext.toLowerCase().replaceFirst(RegExp(r'^\.+'), '').trim();
    if (cleanExt.isEmpty) return;

    _appSettings = _appSettings.copyWith(
      extensionPreferences: {
        ..._appSettings.extensionPreferences,
        cleanExt: preference,
      },
    );

    try {
      final currentSettings = ref.read(appSettingsControllerProvider).settings;
      final newPrefs = Map<String, String>.from(
        currentSettings.extensionPreferences,
      );
      newPrefs[cleanExt] = preference;

      await ref
          .read(appSettingsControllerProvider.notifier)
          .updateSettings((s) => s.copyWith(extensionPreferences: newPrefs));
    } catch (_) {
      // Fallback directly to AppSettingsService if controller is not yet active
      await ref.read(appSettingsServiceProvider).saveSettings(_appSettings);
    }
  }

  CrossContainerClipboard get _clip =>
      ref.read(crossContainerClipboardProvider.notifier);
  late final FileOperationService _opSvc;
  late final dynamic _vaultEvents;
  FolderDocumentProviderService get _docProviderService =>
      ref.read(folderDocumentProviderServiceProvider);
  FileManagerToolbarService get _toolbarSvc =>
      ref.read(fileManagerToolbarServiceProvider);

  FileBrowserSearchState get _search =>
      ref.watch(fileBrowserSearchProvider(_stateKey));
  FileBrowserSearch get _searchNotifier =>
      ref.read(fileBrowserSearchProvider(_stateKey).notifier);

  bool get _searchActive => _search.active;

  /// Desktop search box in the breadcrumb row. Set from build() (it depends
  /// on the layout), read by the shortcut and the toolbar's search action so
  /// they open that box instead of the bottom search bar.
  final FocusNode _desktopSearchFocus = FocusNode();
  bool _desktopInlineSearch = false;

  /// What the search shortcut / toolbar action does: focus the inline box on
  /// desktop, otherwise toggle the bottom search bar.
  void _toggleOrFocusSearch(FileBrowserSearch notifier) {
    if (_desktopInlineSearch) {
      // Opens the search box in the breadcrumb row if it is closed, and puts
      // the cursor in it.
      if (!_searchActive) notifier.toggleActive();
      _desktopSearchFocus.requestFocus();
      return;
    }
    notifier.toggleActive();
  }

  /// Typing into the inline box opens the search on the first character.
  void _onInlineSearchChanged(String query) {
    if (!_searchActive) _searchNotifier.toggleActive();
    _onSearchQueryChanged(query);
  }
  String get _searchQuery => _search.query;
  bool get _isDeepSearch => _search.isDeepSearch;
  bool get _isSearchingSubfolders => _search.isSearchingSubfolders;
  List<RawEntry> get _deepSearchResults => _search.deepSearchResults;

  /// Resolves the archive-root path the search controller needs (see
  /// file_browser_search_controller.dart's header) -- kept here since it's
  /// a _pathStack lookup, and _pathStack stays screen-owned.
  String? get _archiveRootPathForSearch => _archiveContext == null
      ? null
      : _pathStack[_archiveContext!.pathStackEntryIndex].fatPath;

  AppSettings _appSettings = AppSettings();
  ThumbnailCacheMode _resolvedThumbnailCacheMode = ThumbnailCacheMode.appCache;
  ThumbnailQuality _resolvedThumbnailQuality = ThumbnailQuality.defaultQuality;

  /// The saved record of the vault being browsed (null for Local Storage and
  /// anything else without one). Kept so a change to the app-wide thumbnail
  /// default can be re-resolved immediately, for vaults that follow it,
  /// without re-reading the repository.
  ContainerRecord? _containerRecord;

  /// Re-derives [_resolvedThumbnailCacheMode] / [_resolvedThumbnailQuality]
  /// from [config] and [_containerRecord]. Call inside `setState`.
  void _applyResolvedThumbnails(FileManagerToolbarConfig config) {
    final resolved = resolveThumbnailSettings(
      config: config,
      isLocalStorage: widget.container.isLocalStorage,
      record: _containerRecord,
      overrideCacheMode: widget.thumbnailCacheMode,
      overrideQuality: widget.thumbnailQuality,
    );
    _resolvedThumbnailCacheMode = resolved.cacheMode;
    _resolvedThumbnailQuality = resolved.quality;
  }

  FileManagerToolbarConfig _toolbarConfig = FileManagerToolbarConfig.defaults();

  // The last item clicked, for "double-click to open".
  RawEntry? _lastClickEntry;
  DateTime? _lastClickAt;

  /// Music mode for this tab. It is the tab's own: another tab on the same
  /// location keeps whatever mode it is in. While one of its library views is
  /// showing the file toolbar has nothing to act on, so it is hidden (see
  /// [_shownToolbarConfig]).
  late final MusicModeEntry _music = musicModeEntryFor(
    ref,
    widget.container,
    widget.tabId,
  );

  /// Whether music mode was on in this tab at the last [_onMusicChanged], to
  /// tell a mode change from a change of the shared folders.
  bool _lastTabMusicEnabled = false;

  /// The toolbar is also held back until the saved music mode setting has been
  /// read: a vault that opens in music mode must not show the file toolbar for
  /// a moment first (see `MusicModeHost`).
  bool get _musicOwnsToolbar => _music.libraryVisible || _music.pendingView;

  FileManagerToolbarConfig get _shownToolbarConfig => _musicOwnsToolbar
      ? _toolbarConfig.copyWith(hidden: FileManagerAction.values.toSet())
      : _toolbarConfig;

  void _onMusicChanged() {
    if (!mounted) return;
    PerfTrace.count('ui.dir_view.notify.music');
    final enabled = _music.config.enabled;
    final modeChanged = enabled != _lastTabMusicEnabled;
    _lastTabMusicEnabled = enabled;
    setState(() {});
    _syncMusicModeHint();
    // This tab switched between music mode and the listing: what new tabs
    // open in follows the latest choice.
    if (modeChanged) {
      _publishGalleryDefault(!enabled && _isGalleryMode);
    }
  }

  /// Keeps the on-device music mode hint equal to the saved default for new
  /// tabs, so the next cold open of this storage can show the right view at
  /// once. Runs only after the real setting has been read. (Not this tab's own
  /// state: the hint predicts what a newly opened tab starts in.)
  void _syncMusicModeHint() {
    if (!_music.loaded || !_toolbarConfigReady) return;
    final uri = widget.container.uri;
    final enabled = _music.savedDefaultEnabled;
    if (_toolbarConfig.isMusicModeHintedForStorage(uri) == enabled) return;
    unawaited(
      _updateToolbarConfigField(
        (c) => c.withMusicModeHintForStorage(uri, enabled),
      ),
    );
  }

  /// Hands the on-device hint to the music entry (a no-op once the saved
  /// setting has loaded), and re-checks the hint against a loaded setting.
  void _applyMusicModeHint() {
    if (!_music.loaded) {
      _music.applyHint(
        _toolbarConfig.isMusicModeHintedForStorage(widget.container.uri),
      );
    }
    _syncMusicModeHint();
  }

  bool _toolbarConfigReady = false;
  int? _lastBuiltFloatingActionSignature;
  int? _lastPublishedFloatingActionSignature;
  Widget? _lastBuiltFloatingAction;
  List<RawEntry>? _canPlayMediaItemsSource;
  bool _cachedCanPlayMedia = false;
  int _folderStatsGeneration = 0;
  String? _folderStatsPath;
  int? _folderTotalBytes;
  bool _folderStatsLoading = false;

  /// The folder-total scan in progress, so it can be stopped when it is no
  /// longer wanted. See [_loadFolderTotalSize].
  ListingJob<int>? _folderStatsJob;

  bool _canPlayMediaIn(List<RawEntry> items) {
    if (identical(items, _canPlayMediaItemsSource)) return _cachedCanPlayMedia;
    _canPlayMediaItemsSource = items;
    for (final e in items) {
      if (e.isDir || _isSupportedMedia(e.name)) {
        return _cachedCanPlayMedia = true;
      }
    }
    return _cachedCanPlayMedia = false;
  }

  int _floatingActionItemsSignature() => _canPlayMediaIn(_currentItems) ? 1 : 0;
  FileBrowserPinsBookmarksState get _pinsBookmarks =>
      ref.watch(fileBrowserPinsBookmarksProvider(widget.container.volId));
  FileBrowserPinsBookmarks get _pinsBookmarksNotifier => ref.read(
    fileBrowserPinsBookmarksProvider(widget.container.volId).notifier,
  );
  Set<String> get _pinnedPaths => _pinsBookmarks.pinnedPaths;
  List<String> get _bookmarkPaths => _pinsBookmarks.bookmarkPaths;
  List<VaultBookmark> get _bookmarks => _pinsBookmarks.bookmarks;
  // Set as the very first line of dispose(). `mounted` alone isn't a
  // sufficient guard for the two native-event listeners below: Flutter
  // marks the element's lifecycle state defunct *before* running this
  // State's dispose(), so a listener invoked synchronously as a side
  // effect of something torn down inside dispose() (or a listener left
  // registered because an earlier dispose() step threw) can still see
  // `mounted == true` on an already-defunct element and trip
  // markNeedsBuild's assertion. `_disposed` closes that gap regardless of
  // how the listener ends up firing late.
  bool _disposed = false;

  /// The item whose name is being edited in place (desktop rename).
  final InlineRenameController _inlineRename = InlineRenameController();

  /// Renames [entry] in place on desktop, in a text field where its name is;
  /// elsewhere (phones, archives) with the rename dialog.
  void _startRename(RawEntry entry) {
    if (_isReadOnly ||
        _archiveContext != null ||
        !PlatformFeatures.isDesktop) {
      unawaited(
        BrowserDialogs.showRename(
          context,
          container: widget.container,
          oldEntries: [entry],
          existingEntries: _currentItems,
          currentDirPath: _currentDirPath,
          onSuccess: exitSelectionMode,
          readOnly: _isReadOnly,
        ),
      );
      return;
    }
    _inlineRename.start(
      entry,
      existing: _currentItems,
      fsType: resolveFilesystemType(widget.container),
      onCommit: (oldEntry, newName) async {
        final ok = await renameEntryInline(
          ref: ref,
          context: context,
          container: widget.container,
          oldEntry: oldEntry,
          newName: newName,
          currentDirPath: _currentDirPath,
        );
        if (ok && mounted) {
          exitSelectionMode();
          unawaited(_loadDirectoryContents(_currentDirPath, refresh: true));
        }
      },
    );
  }

  // Set once the first listing (or the initial path) has loaded; a bookmark
  // requested from the drawer waits for it. See _consumeBookmarkRequest.
  bool _initialLoadDone = false;

  // The bookmark this tab opened on, whose target was already confirmed to
  // exist before the first listing, so _openBookmark need not ask again.
  VaultBookmark? _verifiedBookmark;
  ProviderSubscription<BookmarkNavigationRequest?>? _bookmarkRequestSub;
  ProviderSubscription<StorageRootRequest?>? _storageRootRequestSub;

  bool get _atRoot => _nav.atRoot;
  String get _currentDirPath => _nav.currentDirPath;
  Set<String> get _mountedDocProviderFolders =>
      ref.watch(fileBrowserDocProviderProvider(widget.container.volId));
  FileBrowserDocProvider get _docProviderNotifier =>
      ref.read(fileBrowserDocProviderProvider(widget.container.volId).notifier);

  String _fullPathOf(RawEntry entry) => fullPathOf(entry, _currentDirPath);
  String _joinPath(String name) => joinPath(name, _currentDirPath);
  bool _isFolderMounted(RawEntry entry) =>
      isFolderMounted(entry, _currentDirPath, _mountedDocProviderFolders);
  bool _isPinned(RawEntry entry) =>
      isPinned(entry, _currentDirPath, _pinnedPaths);
  bool _isBookmark(RawEntry entry) =>
      isBookmark(entry, _currentDirPath, _bookmarkPaths);
  bool _isFolderSynced(RawEntry entry) {
    if (!entry.isDir || widget.container.isLocalStorage) return false;
    final path = _fullPathOf(entry);
    final synced = ref.watch(vaultSyncedFolderPathsProvider(widget.container));
    return synced.contains(path);
  }

  /// Pinned items first, then folders before files, then [compareItems]'s
  /// sort order within each group. Was independently redefined as a local

  void _onContainerLockedEvent(int volId) {
    if (_disposed || volId != widget.container.volId || !mounted) return;
    _navNotifier.setContainerLocked(true);
    // The hosting shell closes this vault's tabs and leaves the route once
    // none remain; this viewport only needs to stop touching the vault.
  }

  DateTime? _lastOpReloadTime;
  Timer? _opReloadTimer;

  /// Decoy mode (an app-root workspace) has nothing beneath it, so back at its
  /// root would leave the app outright. The first back arms the exit and says
  /// so; a second one within the window lets the system leave.
  bool _exitArmed = false;
  Timer? _exitArmTimer;

  void _onOperationsChanged() {
    if (!mounted) return;
    PerfTrace.count('ui.dir_view.notify.operations');
    final hasActiveTargetingCurrent = _opSvc.activeOperations.any(
      (op) =>
          !op.isDelete &&
          op.destVolId == widget.container.volId &&
          (op.destDirPath == _currentDirPath ||
              op.destDirPath.startsWith(
                _currentDirPath.isEmpty ? '' : '$_currentDirPath/',
              )),
    );
    // Viewports that are off screen do not rebuild for transfer progress.
    // Record that their listing may be stale and refresh lazily when they
    // come back on screen.
    if (!_isVisibleTab) {
      if (hasActiveTargetingCurrent) _navNotifier.markNeedsRefresh();
      return;
    }
    setState(() {});
    if (!hasActiveTargetingCurrent) return;

    final now = DateTime.now();
    final last = _lastOpReloadTime;
    if (last == null ||
        now.difference(last) > const Duration(milliseconds: 350)) {
      _lastOpReloadTime = now;
      FolderThumbnailPreview.clearSessionCache();
      _loadDirectoryContents(_currentDirPath, refresh: true);
    } else {
      _opReloadTimer ??= Timer(const Duration(milliseconds: 350), () {
        _opReloadTimer = null;
        if (mounted) {
          _lastOpReloadTime = DateTime.now();
          FolderThumbnailPreview.clearSessionCache();
          _loadDirectoryContents(_currentDirPath, refresh: true);
        }
      });
    }
  }

  /// Delete operations this viewport started. It reconciles its own listing
  /// when they finish, so [_onVolumeContentChanged] must not do it twice.
  final Set<int> _ownedOpIds = <int>{};

  /// A finished operation changed this volume. The viewport that started it
  /// already updates itself; every other viewport of the same volume (the
  /// other pane in dual-pane browsing, or a background tab) is stale and
  /// refreshes here, or is flagged to refresh when it comes back on screen.
  void _onVolumeContentChanged(VolumeContentChange change) {
    if (_ownedOpIds.remove(change.opId)) return;
    if (_disposed || !mounted || change.volId != widget.container.volId) {
      return;
    }
    if (!_isVisibleTab) {
      _navNotifier.markNeedsRefresh();
      return;
    }
    final nav = ref.read(fileBrowserNavigationProvider(_stateKey));
    // Still on the first load: that load already reads the new state.
    if (nav.pathStack.isEmpty) return;
    FolderThumbnailPreview.clearSessionCache();
    // The service keeps the operation's placeholders until this re-list is
    // done, so they hand over to the real entries without a gap.
    change.trackRefresh(
      _loadDirectoryContents(nav.currentDirPath, refresh: true),
    );
  }

  // ── Drop reveal ──────────────────────────────────────────────────────────
  // After a drop, the viewport showing the destination folder flashes the
  // items that arrived and scrolls one of them into view. The announcement can
  // come before the refreshed listing does, so it waits as "pending" until an
  // item of that name is actually listed.
  ProviderSubscription<BrowserDropReveal?>? _dropRevealSub;
  // Holds this tab's bottom bar for the chrome hub. See [ChromeBarSlot].
  final ChromeBarSlot _bottomBarSlot = ChromeBarSlot();

  Set<String> _pendingRevealNames = const {};

  /// In dual-pane mode each pane folds its own preview: the first toggle
  /// here takes this pane off the shared setting, so the other pane is left
  /// alone. Null until then (the pane follows the setting).
  bool? _dualPanePreviewCollapsed;
  int _pendingRevealToken = 0;
  Timer? _pendingRevealExpiry;

  /// Names flashing right now, and the announcement they belong to.
  Set<String> _revealNames = const {};
  int _revealToken = 0;
  Timer? _revealClearTimer;

  void _onDropReveal(BrowserDropReveal reveal) {
    if (_disposed || !mounted || !_isVisibleTab) return;
    if (reveal.volId != widget.container.volId) return;
    final nav = ref.read(fileBrowserNavigationProvider(_stateKey));
    if (nav.pathStack.isEmpty || nav.archiveContext != null) return;
    final names = reveal.namesByDir[nav.currentDirPath];
    if (names == null || names.isEmpty) return;

    _pendingRevealNames = names;
    _pendingRevealToken = reveal.token;
    _pendingRevealExpiry?.cancel();
    // A listing that never shows the items (hidden files, a failed refresh)
    // must not flash something unrelated much later.
    _pendingRevealExpiry = Timer(const Duration(seconds: 8), () {
      _pendingRevealNames = const {};
    });
    _applyPendingReveal();
  }

  void _applyPendingReveal() {
    if (_pendingRevealNames.isEmpty || _disposed || !mounted) return;
    final nav = ref.read(fileBrowserNavigationProvider(_stateKey));
    if (nav.isLoading) return;
    final listed = <String>{
      for (final entry in nav.currentItems)
        if (_pendingRevealNames.contains(entry.name)) entry.name,
    };
    if (listed.isEmpty) return;

    final token = _pendingRevealToken;
    _pendingRevealNames = const {};
    _pendingRevealExpiry?.cancel();
    setState(() {
      _revealNames = listed;
      _revealToken = token;
    });
    _revealClearTimer?.cancel();
    // Each tile plays its own short pulse (see kDropRevealPulseDuration) and
    // always finishes it, so the names do not have to stay announced for the
    // pulse's sake. They only have to outlast the scroll that brings an item
    // into view (320 ms), so a tile built part-way through it still pulses.
    _revealClearTimer = Timer(
      kDropRevealPulseDuration + const Duration(milliseconds: 320),
      () {
        if (!mounted) return;
        setState(() => _revealNames = const {});
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToRevealed(listed);
    });
  }

  void _queueItemReveal(String name) {
    if (name.isEmpty) return;
    _pendingRevealNames = {name};
    _pendingRevealToken = _revealToken + 1;
    _pendingRevealExpiry?.cancel();
    _pendingRevealExpiry = Timer(const Duration(seconds: 8), () {
      _pendingRevealNames = const {};
    });
    _applyPendingReveal();
  }

  /// Brings at least one of the freshly dropped items clearly into view.
  void _scrollToRevealed(Set<String> names) {
    if (!_browserScrollController.hasClients) return;
    final sorted = _displayedItemsForScroll();
    final indices = <int>{
      for (var i = 0; i < sorted.length; i++)
        if (names.contains(sorted[i].name)) i,
    };
    if (indices.isEmpty) return;
    _ensureTilesVisible(
      sorted,
      indices,
      animate: true,
      center: true,
      clearOfToolbar: false,
    );
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleBrowserKey);
    MouseNavDispatcher.instance.register(_handleMouseNav, viewId: _ownViewId);
    if (PlatformFeatures.isDesktop) {
      unawaited(_refreshOsClipboardAvailability(force: true));
    }
    if (widget.scrollController != null) {
      _browserScrollController = widget.scrollController!;
    }
    _opSvc = ref.read(fileOperationServiceProvider);
    _vaultEvents = ref.read(vaultEngineEventsProvider);

    _opSvc.addListener(_onOperationsChanged);
    _opSvc.addVolumeContentChangedListener(_onVolumeContentChanged);
    _workspaceSubscription = ref.listenManual<BrowserTabsState>(
      browserTabsProvider(widget.workspaceConfig),
      _onWorkspaceChanged,
    );
    _bookmarkRequestSub = ref.listenManual<BookmarkNavigationRequest?>(
      bookmarkNavigationRequestsProvider,
      (_, next) {
        if (next != null) _consumeBookmarkRequest();
      },
    );
    _storageRootRequestSub = ref.listenManual<StorageRootRequest?>(
      storageRootRequestsProvider,
      (_, next) {
        if (next != null) _consumeStorageRootRequest();
      },
    );
    _dropRevealSub = ref.listenManual<BrowserDropReveal?>(
      browserDropRevealProvider,
      (_, next) {
        if (next != null) _onDropReveal(next);
      },
    );
    _lastTabMusicEnabled = _music.config.enabled;
    _music.addListener(_onMusicChanged);
    _wasActiveTab = _isActiveTab;
    _wasMultiTab = _hasMultipleTabs;
    _wasVisibleTab = _isVisibleTab;
    _chrome.visibleTabs.addListener(_onVisibleTabsChanged);
    WidgetsBinding.instance.addObserver(this);
    _vaultEvents.addContainerLockedListener(_onContainerLockedEvent);
  }

  @override
  void dispose() {
    _disposed = true;
    // Stops a folder-total scan still reading the tree for nobody.
    _folderStatsGeneration++;
    _folderStatsJob?.cancel();
    _folderStatsJob = null;
    _desktopSearchFocus.dispose();
    _inlineRename.dispose();
    HardwareKeyboard.instance.removeHandler(_handleBrowserKey);
    MouseNavDispatcher.instance.unregister(_handleMouseNav);
    _music.removeListener(_onMusicChanged);
    _workspaceSubscription?.close();
    _bookmarkRequestSub?.close();
    _storageRootRequestSub?.close();
    _dropRevealSub?.close();
    _pendingRevealExpiry?.cancel();
    _revealClearTimer?.cancel();
    _chrome.visibleTabs.removeListener(_onVisibleTabsChanged);
    _mediaScanToken?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _opReloadTimer?.cancel();
    _exitArmTimer?.cancel();
    _opSvc.removeListener(_onOperationsChanged);
    _opSvc.removeVolumeContentChangedListener(_onVolumeContentChanged);
    _backGestureProgress.dispose();
    _backGestureShowPreview.dispose();
    if (widget.scrollController == null) _browserScrollController.dispose();
    _backGesturePreviewScrollController.dispose();
    _vaultEvents.removeContainerLockedListener(_onContainerLockedEvent);
    super.dispose();
  }

  /// The entries in the order the layout views show them, for working out
  /// where a tile sits.
  List<RawEntry> _displayedItemsForScroll() {
    final query = _searchQuery.trim().toLowerCase();
    return _getFilteredAndSortedItems(
      query,
      _activePlaceholders,
      _pendingDeletedNames,
    ).items;
  }

  void _scrollToItem(String fullPath) {
    if (!_browserScrollController.hasClients) return;

    final sortedItems = _displayedItemsForScroll();

    final targetName = fullPath.contains('/')
        ? fullPath.substring(fullPath.lastIndexOf('/') + 1)
        : fullPath;
    final isDeepSearch = _searchActive && _isDeepSearch;

    final targetIndex = sortedItems.indexWhere((e) {
      if (isDeepSearch && e.name.contains('/')) {
        return e.name == fullPath;
      }
      return e.name == targetName;
    });

    if (targetIndex == -1) return;

    _ensureTilesVisible(
      sortedItems,
      {targetIndex},
      animate: false,
      center: false,
    );
  }

  /// Where the tiles at [targets] sit, in scroll-content coordinates, when
  /// [sortedItems] are laid out in a viewport [viewportWidth] wide. Mirrors
  /// the geometry of the list, grid and masonry views.
  Map<int, ({double top, double height})> _tileGeometries(
    List<RawEntry> sortedItems,
    Set<int> targets,
    double viewportWidth,
  ) {
    final result = <int, ({double top, double height})>{};
    if (targets.isEmpty) return result;
    final isLandscape = context.screen.useLandscapeLayout;

    switch (_layoutMode) {
      case BrowserLayoutMode.list:
      case BrowserLayoutMode.compact:
      case BrowserLayoutMode.detailed:
        final liveList = _listKey.currentState?.geometriesForGlobalIndices(
          targets,
        );
        if (liveList != null && liveList.isNotEmpty) {
          result.addAll(liveList);
          break;
        }

        final isCompact = _layoutMode == BrowserLayoutMode.compact;
        final isDetailed = _layoutMode == BrowserLayoutMode.detailed;
        final zoom = _toolbarConfig.listZoomLevel;
        final textScaler = MediaQuery.textScalerOf(context);
        final effectiveTextScaler = TextScaler.linear(
          textScaler.scale(1.0) * zoom,
        );
        final baseContentHeight =
            (isCompact ? CompactRowMetrics.content : 44.0) * zoom;
        final scaledTextHeight = effectiveTextScaler.scale(
          isDetailed ? 46.0 : 24.0,
        );
        final contentHeight = math.max(baseContentHeight, scaledTextHeight);
        final itemExtent =
            contentHeight +
            (isCompact ? CompactRowMetrics.verticalPadding * 2 : 20.0) * zoom +
            2.0;

        for (final index in targets) {
          result[index] = (top: index * itemExtent, height: itemExtent);
        }
        break;

      case BrowserLayoutMode.grid:
        final liveGrid = _gridKey.currentState?.geometriesForGlobalIndices(
          targets,
        );
        if (liveGrid != null && liveGrid.isNotEmpty) {
          result.addAll(liveGrid);
          break;
        }

        const minCols = 1;
        final maxCols = context.screen.maxGridColumns;
        final columns =
            (isLandscape
                    ? _toolbarConfig.gridColumnsLandscape
                    : _toolbarConfig.gridColumnsPortrait)
                .clamp(minCols, maxCols);
        final availableWidth = viewportWidth - 20.0;
        final itemWidth = (availableWidth - (columns - 1) * 8.0) / columns;
        final previewRatio = _toolbarConfig
            .getGridAspectRatioForFolder(widget.container.uri, _currentDirPath)
            .ratio;
        final previewHeight = itemWidth / previewRatio;
        final labelHeight = _toolbarConfig.showGridFileNames ? 36.0 : 0.0;
        final itemHeight = previewHeight + labelHeight;
        final rowHeight = itemHeight + 8.0;

        for (final index in targets) {
          final row = index ~/ columns;
          result[index] = (top: 12.0 + (row * rowHeight), height: itemHeight);
        }
        break;

      case BrowserLayoutMode.masonry:
        final liveGeometries = _masonryKey.currentState
            ?.geometriesForGlobalIndices(targets);
        if (liveGeometries != null && liveGeometries.isNotEmpty) {
          result.addAll(liveGeometries);
          break;
        }

        final minCols = isLandscape ? 2 : 1;
        final maxCols = context.screen.maxMasonryColumns;
        final columns =
            (isLandscape
                    ? _toolbarConfig.masonryColumnsLandscape
                    : _toolbarConfig.masonryColumnsPortrait)
                .clamp(minCols, maxCols);
        final availableWidth = math.max(1.0, viewportWidth - 20.0);
        final columnFlow = _toolbarConfig.masonryStyle == MasonryStyle.columns;
        final minRatio = columnFlow ? 0.5 : 0.4;
        final maxRatio = columnFlow ? 2.2 : 3.2;
        final spec = GalleryLayoutSpec(
          crossExtent: availableWidth,
          spacing: _toolbarConfig.gridSpacing.toDouble(),
          flow: columnFlow ? GalleryFlow.columns : GalleryFlow.rows,
          columnCount: columns,
          minTileWidth: 72.0,
          sectionGap: 0.0,
        );

        double ratioOf(int i) {
          if (i < 0 || i >= sortedItems.length) return 1.0;
          final entry = sortedItems[i];
          if (entry.isDir) return 1.0;
          final fullPath = _currentDirPath.isEmpty
              ? entry.name
              : '$_currentDirPath/${entry.name}';
          final cached = MediaAspectRatioCache.get(widget.container, fullPath);
          if (cached != null && cached > 0) return cached.clamp(minRatio, maxRatio);
          if (MediaViewerConstants.isVideo(entry.name)) {
            return (16.0 / 9.0).clamp(minRatio, maxRatio);
          }
          if (hasCoverThumbnail(entry.name)) {
            return coverAspectRatio(entry.name).clamp(minRatio, maxRatio);
          }
          return 1.0;
        }

        double footerOf(int i, double tileWidth) {
          if (!_toolbarConfig.showGridFileNames) return 0.0;
          final textScaler = MediaQuery.textScalerOf(context);
          final lineHeight = textScaler.scale(16.0);
          final hasMoreSlot = _toolbarConfig.showItemActionsMenu;
          if (hasMoreSlot) {
            final compact = tileWidth < 100;
            final slot = compact ? 24.0 + 8.0 : 28.0 + 6.0;
            return math.max(slot, lineHeight + 6.0);
          }
          return 18.0 + lineHeight;
        }

        final model = GalleryLayoutModel.compute(
          sections: [GallerySection(itemCount: sortedItems.length)],
          spec: spec,
          ratioOf: ratioOf,
          footerOf: footerOf,
        );

        const topInset = 12.0;
        for (final index in targets) {
          if (index < 0 || index >= model.childCount) continue;
          result[index] = (
            top: topInset + model.tops[index],
            height: model.heights[index],
          );
        }
        break;
    }
    return result;
  }

  /// Scrolls so that at least one of the tiles at [indices] (positions in
  /// [sortedItems]) is clearly in view -- clear of the floating toolbar --
  /// moving as little as possible. Does nothing when one already is.
  ///
  /// With [clearOfToolbar] false, "in view" means simply inside the viewport
  /// (a small margin aside). The toolbar-clearance band is far taller than a
  /// landscape pane, so applying it there would call a tile at the top of the
  /// list "hidden" and scroll for nothing.
  void _ensureTilesVisible(
    List<RawEntry> sortedItems,
    Set<int> indices, {
    required bool animate,
    required bool center,
    bool clearOfToolbar = true,
  }) {
    final controller = _browserScrollController;
    if (!controller.hasClients) return;
    final position = controller.position;

    // The pane's own width: in dual-pane browsing it is about half the screen.
    final viewportWidth =
        position.context.notificationContext?.size?.width ??
        MediaQuery.sizeOf(context).width;
    final geometry = _tileGeometries(sortedItems, indices, viewportWidth);
    if (geometry.isEmpty) return;

    final maxScroll = position.maxScrollExtent;
    final viewportHeight = position.viewportDimension;
    final currentOffset = position.pixels;
    final topMargin = clearOfToolbar ? 16.0 : 8.0;

    // Dynamically calculate bottom clearance to avoid toolbar & bottom padding overlap
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomMargin = clearOfToolbar
        ? AppSpacing.floatingStackClearance + bottomInset + 16.0
        : 8.0;
    final visibleTop = currentOffset + topMargin;
    final visibleBottom = currentOffset + viewportHeight - bottomMargin;
    final bandHeight = viewportHeight - bottomMargin - topMargin;

    double? bestOffset;
    var bestDistance = double.infinity;
    for (final tile in geometry.values) {
      if (tile.top >= visibleTop && (tile.top + tile.height) <= visibleBottom) {
        return;
      }
      final double target;
      if (center) {
        target =
            tile.top -
            topMargin -
            math.max(0.0, (bandHeight - tile.height) / 2);
      } else if (tile.top < visibleTop) {
        target = tile.top - topMargin;
      } else {
        target = (tile.top + tile.height) - viewportHeight + bottomMargin;
      }
      final clamped = target.clamp(0.0, maxScroll).toDouble();
      final distance = (clamped - currentOffset).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        bestOffset = clamped;
      }
    }

    if (bestOffset == null || bestDistance < 1.0) return;
    if (animate) {
      unawaited(
        controller.animateTo(
          bestOffset,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      controller.jumpTo(bestOffset);
    }
  }

  BrowserLayoutMode _getLayoutModeForFolder(
    String dirPath, {
    AppSettings? appSettings,
  }) {
    final effectiveAppSettings = appSettings ?? _appSettings;
    if (_toolbarConfig.rememberPerFolderLayout) {
      final key = FileManagerToolbarConfig.folderKey(
        widget.container.uri,
        dirPath,
      );
      final savedModeStr = _toolbarConfig.folderLayoutModes[key];
      if (savedModeStr != null) {
        final savedMode = BrowserLayoutMode.fromJson(savedModeStr);
        if (savedMode != null) return savedMode;
      }
    }
    return effectiveAppSettings.defaultLayoutMode;
  }

  /// Sort-order counterpart to [_getLayoutModeForFolder]: this folder's own
  /// saved sort if per-folder memory is on and one was saved, otherwise the
  /// app-wide default sort. Called at every navigation point that changes
  /// [_currentDirPath] so each folder shows the sort it was last given
  /// rather than whatever folder the sort provider happened to be left on.
  ({SortBy sortBy, bool sortAscending}) _getSortStateForFolder(
    String dirPath, {
    AppSettings? appSettings,
  }) {
    final effectiveAppSettings = appSettings ?? _appSettings;
    final saved = decodeFolderSortState(
      _toolbarConfig.getRawFolderSortMode(widget.container.uri, dirPath),
    );
    if (saved != null) return saved;
    return (
      sortBy: effectiveAppSettings.defaultFileSortBy,
      sortAscending: effectiveAppSettings.defaultFileSortAscending,
    );
  }

  /// Narrows the selection to just [entry]. Selection-based handlers
  /// (`_exportSelectedToStorage`, `_runQuickCrypto`, ...) aggregate the
  /// selection across ALL tabs, so any selection held in other tabs is cleared
  /// first; otherwise the item sheet could act on items the user never picked.
  void _selectOnly(RawEntry entry) {
    exitSelectionMode();
    setSelectedItems({entry});
  }

  /// Tags, date and time, and metadata removal for the selected files.
  void _editMetadata(List<RawEntry> entries) {
    if (_archiveContext != null) return;
    final container = widget.container;
    unawaited(
      showMetadataEditMenu(
        context,
        ref,
        [
          for (final e in entries)
            MetadataEditTarget(
              container: container,
              path: _fullPathOf(e),
              sizeBytes: e.sizeBytes,
              modifiedSecs: e.modifiedSecs,
            ),
        ],
        onChanged: (_) {
          exitSelectionMode();
          unawaited(_loadDirectoryContents(_currentDirPath, refresh: true));
        },
      ),
    );
  }

  void _showSyncSettings(RawEntry entry) {
    unawaited(
      SyncRuleEditorSheet.show(
        context,
        vault: widget.container,
        folderPath: _fullPathOf(entry),
        folderName: entry.name,
      ),
    );
  }

  void _showRootSyncSettings() {
    unawaited(
      SyncRuleEditorSheet.show(
        context,
        vault: widget.container,
        folderPath: '',
        folderName: widget.container.displayName,
      ),
    );
  }

  Future<void> _refreshMountedDocProviderFolders() =>
      _docProviderNotifier.refresh(widget.container);

  Future<void> _toggleFolderDocumentProvider(RawEntry entry) async {
    // A vault set to "Immediately" locks the moment the app is left, which is
    // when other apps would use the folder: ask how to reconcile the two.
    if (!await resolveExposureLockConflict(
      context,
      ref,
      containerUri: widget.container.uri,
    )) {
      return;
    }
    final path = _fullPathOf(entry);
    final ok = await _docProviderNotifier.toggle(
      widget.container,
      path,
      entry.name,
    );
    if (!mounted) return;
    if (!ok) {
      showAppSnackBar(
        context,
        message: context.l10n.couldNotExpose(entry.name),
      );
      return;
    }
    showAppSnackBar(
      context,
      message: context.l10n.nowAvailableToOtherApps(entry.name),
    );
  }

  Future<void> _unmountFolderDocumentProvider(RawEntry entry) async {
    final path = _fullPathOf(entry);
    final ok = await _docProviderNotifier.unmount(widget.container, path);
    if (!mounted) return;
    if (!ok) {
      showAppSnackBar(
        context,
        message: context.l10n.couldNotUnmount(entry.name),
      );
    }
  }

  /// Remembers (or forgets) the folder for exposure at every unlock. Returns
  /// whether the choice was applied: turning it on for a vault set to
  /// "Immediately" first asks how to reconcile the two, and a cancelled
  /// question leaves things as they were.
  Future<bool> _setFolderAutoMount(RawEntry entry, bool autoMount) async {
    if (autoMount &&
        !await resolveExposureLockConflict(
          context,
          ref,
          containerUri: widget.container.uri,
        )) {
      return false;
    }
    final path = _fullPathOf(entry);
    await _docProviderService.setAutoMount(widget.container, path, autoMount);
    return true;
  }

  Future<void> _showFolderDocumentProviderSheet(RawEntry entry) async {
    final path = _fullPathOf(entry);
    final records = await ref.read(containerRepositoryProvider).loadAll();
    final record = records[widget.container.uri];
    final matches =
        record?.documentProviderFolders.where((f) => f.path == path) ??
        const [];
    final existing = matches.isEmpty ? null : matches.first;
    if (!mounted) return;
    final action = await FolderDocumentProviderSheet.show(
      context,
      folderName: entry.name,
      initialAutoMount: existing?.autoMount ?? false,
      onAutoMountChanged: (value) => _setFolderAutoMount(entry, value),
    );
    if (action == FolderDocumentProviderAction.unmount) {
      await _unmountFolderDocumentProvider(entry);
    }
  }

  Future<void> _toggleBookmarkSelected({required bool bookmark}) async {
    _signalActivity();
    final selected = _uniqueSelectedBrowserEntries
        .where((item) => !item.insideArchive)
        .toList();
    final groups = <int, List<_SelectedBrowserEntry>>{};
    for (final item in selected) {
      groups.putIfAbsent(item.container.volId, () => []).add(item);
    }
    for (final group in groups.values) {
      final container = group.first.container;
      // One bookmark per path, with the kind the listing reports for it.
      final byPath = <String, VaultBookmark>{
        for (final item in group)
          fullPathOf(item.entry, item.currentDirPath): VaultBookmark(
            fullPathOf(item.entry, item.currentDirPath),
            isDir: item.entry.isDir,
          ),
      };
      await ref
          .read(fileBrowserPinsBookmarksProvider(container.volId).notifier)
          .toggleBookmarks(
            container,
            byPath.values.toList(),
            bookmark: bookmark,
          );
    }
    if (!mounted) return;
    final count = selected.length;
    _setStatus(
      bookmark
          ? context.l10n.bookmarkedCount(count)
          : context.l10n.unbookmarkedCount(count),
    );
    exitSelectionMode();
  }

  Future<void> _togglePinSelected({required bool pin}) async {
    _signalActivity();
    final selected = _uniqueSelectedBrowserEntries
        .where((item) => !item.insideArchive)
        .toList();
    final groups = <int, List<_SelectedBrowserEntry>>{};
    for (final item in selected) {
      groups.putIfAbsent(item.container.volId, () => []).add(item);
    }
    for (final group in groups.values) {
      final container = group.first.container;
      final paths = group
          .map((item) => fullPathOf(item.entry, item.currentDirPath))
          .toSet()
          .toList();
      await ref
          .read(fileBrowserPinsBookmarksProvider(container.volId).notifier)
          .togglePins(container, paths, pin: pin);
    }
    if (!mounted) return;
    final count = selected.length;
    _setStatus(
      pin ? context.l10n.pinnedCount(count) : context.l10n.unpinnedCount(count),
    );
    exitSelectionMode();
  }

  bool get _isReadOnly => widget.container.readOnly;
  void _signalActivity() => widget.onUserActivity?.call();
  Future<void> _initSettingsAndContents() async {
    _navNotifier.setLoading(true);
    // Loads once however many places ask (the drawer may have already). Kept
    // as a future because the first listing must not appear before it is
    // done: the marks start out empty, and a listing drawn from that empty
    // state would put pinned items in their sorted place and then lift them to
    // the top when the marks arrive -- the visible jump the first time a vault
    // is opened.
    final marksLoaded = _pinsBookmarksNotifier.ensureLoaded(widget.container);
    try {
      // Independent of one another, so they run together instead of each
      // waiting for the previous one's secure-storage round trip.
      final (appSettings, records, toolbarConfig) = await (
        ref.read(appSettingsServiceProvider).loadSettings(),
        ref.read(containerRepositoryProvider).loadAll(),
        _toolbarSvc.load(),
      ).wait;
      final record = records[widget.container.uri];
      if (mounted) {
        setState(() {
          _appSettings = appSettings;
          _toolbarConfig = toolbarConfig;
          _toolbarConfigReady = true;
          _containerRecord = record;
          _applyResolvedThumbnails(toolbarConfig);
        });
        _applyMusicModeHint();
        _navNotifier.setLayoutMode(
          _getLayoutModeForFolder(_currentDirPath, appSettings: appSettings),
        );
        final initialSort = _getSortStateForFolder(
          _currentDirPath,
          appSettings: appSettings,
        );
        _sortNotifier.restore(initialSort.sortBy, initialSort.sortAscending);
      }
      if (mounted &&
          widget.container.readOnly &&
          _resolvedThumbnailCacheMode == ThumbnailCacheMode.inContainer) {
        showAppSnackBar(
          context,
          message: context.l10n.readOnlyThumbnailWarning,
          tone: AppBannerTone.warning,
        );
      }
    } catch (e) {
      VeLog.e('FileBrowserScreen', 'Failed to load settings/records', e);
      if (mounted) {
        setState(() => _toolbarConfigReady = true);
      }
    }
    // The marks are one small file and have been loading alongside the
    // settings above, so this normally costs nothing. The cap keeps a slow or
    // unreachable store from holding the listing back: past it the marks
    // simply arrive late, as they used to.
    await marksLoaded
        .timeout(const Duration(seconds: 2), onTimeout: () {})
        .catchError((Object _) {});
    var initialPath = widget.initialPath;
    if (!_resumedNavigation && (initialPath == null || initialPath.isEmpty)) {
      // A bookmark tapped in the drawer may be what opened this tab. Start in
      // its folder rather than the root, so the root is not listed only to be
      // left again.
      initialPath = await _bookmarkLandingFolder();
    }
    if (!_resumedNavigation &&
        initialPath != null &&
        initialPath.isNotEmpty &&
        mounted) {
      // New tab opened on a folder: go straight there (builds the path
      // stack from the root) instead of listing the root first.
      await _navigateToPath(initialPath, isDir: true);
    } else {
      // A resumed tab stays in the folder it was left in; list it again in
      // case it changed while the vault was hidden.
      await _loadDirectoryContents(
        _currentDirPath,
        refresh: _resumedNavigation,
      );
    }
    // A bookmark tapped in the drawer opened this vault: now that it has
    // loaded, go where the bookmark points.
    _initialLoadDone = true;
    final hasGoToLocationRequest = _consumeBookmarkRequest();
    // If that started _openBookmark, it has read this already (it does so
    // before its first await). It vouches only for the request this tab opened
    // on: a bookmark tapped later, even the same one, is checked afresh.
    _verifiedBookmark = null;

    // Auto-activate gallery mode if it was previously enabled for this storage.
    if (mounted &&
        !hasGoToLocationRequest &&
        _currentFilter == null &&
        _toolbarConfig.isGalleryModeForStorage(widget.container.uri) &&
        !_music.config.enabled) {
      _onFilterChosen('gallery');
    }
  }

  /// Re-resolves this folder's layout and/or sort from the current settings.
  /// Used when a setting that feeds them changes while this view is open (for
  /// example from the Settings window), so the view follows it right away
  /// instead of only after a new tab is opened.
  void _reapplyFolderViewDefaults({bool layout = false, bool sort = false}) {
    if (!mounted) return;
    if (layout) {
      _navNotifier.setLayoutMode(_getLayoutModeForFolder(_currentDirPath));
    }
    if (sort) {
      final resolved = _getSortStateForFolder(_currentDirPath);
      _sortNotifier.restore(resolved.sortBy, resolved.sortAscending);
    }
  }

  Future<void> _loadToolbarConfig() async {
    final config = await _toolbarSvc.load();
    final records = await ref.read(containerRepositoryProvider).loadAll();
    final record = records[widget.container.uri];
    if (!mounted) return;
    setState(() {
      _toolbarConfig = config;
      _toolbarConfigReady = true;
      _containerRecord = record;
      _applyResolvedThumbnails(config);
    });
    _navNotifier.setLayoutMode(_getLayoutModeForFolder(_currentDirPath));
    final currentSort = _getSortStateForFolder(_currentDirPath);
    _sortNotifier.restore(currentSort.sortBy, currentSort.sortAscending);
  }

  /// True for a [FileOperation] that ended in an error state the person
  /// actually needs to see (e.g. ran out of space partway through, or some
  /// items failed while others succeeded) -- as opposed to a clean
  /// [FileOperationStatus.completed] or a user-initiated
  /// [FileOperationStatus.cancelled], neither of which needs a lingering
  /// explanation. Mirrors the "hasErrors" set [AppBarTransferButton]
  /// already uses to decide whether to keep itself visible instead of
  /// auto-hiding, so a failed op only stays around because *that* widget
  /// (and [FileOperationsSheet]'s per-item detail view) is designed to
  /// keep showing it -- not because this screen invented its own notion
  /// of "still important".
  bool _opNeedsAttention(FileOperation op) =>
      op.status == FileOperationStatus.failed ||
      op.status == FileOperationStatus.diskFull ||
      op.status == FileOperationStatus.interrupted ||
      op.status == FileOperationStatus.completedWithErrors;

  void _setStatus(String msg, {bool error = false, Duration? autoClear}) {
    if (!mounted) return;
    _navNotifier.setStatus(msg, error: error);
    final delay =
        autoClear ??
        (error ? const Duration(seconds: 5) : const Duration(seconds: 3));
    Future.delayed(delay, () {
      if (mounted && _statusMessage == msg) {
        _navNotifier.clearStatus();
      }
    });
  }

  void _clearStatus() {
    if (mounted) _navNotifier.clearStatus();
  }

  /// Lists the current folder again (the toolbar's refresh button and F5).
  void _refreshListing() {
    _signalActivity();
    unawaited(_loadDirectoryContents(_currentDirPath, refresh: true));
  }

  /// The toolbar's paste button: enabled while the internal or OS clipboard
  /// holds items.
  Widget _buildPasteToolbarButton() {
    return Consumer(
      builder: (context, ref, _) {
        final hasItems = ref.watch(
          crossContainerClipboardProvider.select((clip) => clip.hasItems),
        );
        final canPaste = (hasItems || _hasOsClipboardContent) && !_isReadOnly;
        final isMac = Theme.of(context).platform == TargetPlatform.macOS;
        final button = IconButton(
          icon: const Icon(Icons.content_paste_rounded),
          tooltip: withActionShortcut(
            context.l10n.paste,
            ShortcutAction.browserPaste,
            isMac: isMac,
          ),
          onPressed: canPaste ? () => unawaited(_paste()) : null,
        );
        if (!PlatformFeatures.isDesktop) return button;
        return MouseRegion(
          onEnter: (_) => unawaited(_refreshOsClipboardAvailability()),
          child: button,
        );
      },
    );
  }

  Future<void> _loadDirectoryContents(
    String path, {
    bool refresh = false,
  }) async {
    try {
      await _navNotifier.loadDirectoryContents(
        widget.container,
        path,
        refresh: refresh,
        layoutMode: _getLayoutModeForFolder(path),
        onActivity: _signalActivity,
      );
      // Same test the navigation notifier applies to a listing: one for a
      // folder that is no longer the current one is stale, and its total is
      // not wanted either.
      if (mounted && path == _currentDirPath) {
        unawaited(_loadFolderTotalSize(path));
      }
    } catch (e) {
      if (mounted) {
        _setStatus(
          context.l10n.failedLoadingFolder('${e.runtimeType}'),
          error: true,
        );
      }
    }
  }

  /// How long a folder has to stay on screen before its total size is worked
  /// out. Adding up a big tree is real disk work, and most folders are only
  /// passed through (a bookmark opened from the dashboard, a click down
  /// through several levels), so the work is not started for those.
  static const Duration _folderStatsDelay = Duration(milliseconds: 600);

  Future<void> _loadFolderTotalSize(String path) async {
    if (!PlatformFeatures.isDesktop || _archiveContext != null) return;
    final generation = ++_folderStatsGeneration;
    // A scan still going for the folder that was just left would only compete
    // with this one.
    _folderStatsJob?.cancel();
    _folderStatsJob = null;
    // The root of plain storage is a whole drive or home folder. Reading every
    // file in it for the sake of one label costs far more than the label is
    // worth, so the sizes of the files listed stand in for it, as they already
    // do when a total cannot be read.
    final skip = path.isEmpty && widget.container.isRawLocal;
    setState(() {
      _folderStatsPath = path;
      _folderTotalBytes = null;
      _folderStatsLoading = !skip;
    });
    if (skip) return;
    await Future<void>.delayed(_folderStatsDelay);
    if (!mounted || generation != _folderStatsGeneration) return;
    final job = ref
        .read(vaultFileIoApiProvider)
        .startFolderSize(widget.container, path);
    _folderStatsJob = job;
    try {
      final totalBytes = await job.result;
      if (!mounted || generation != _folderStatsGeneration) return;
      setState(() {
        _folderTotalBytes = totalBytes;
        _folderStatsLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _folderStatsGeneration) return;
      setState(() {
        _folderTotalBytes = null;
        _folderStatsLoading = false;
      });
    } finally {
      if (identical(_folderStatsJob, job)) _folderStatsJob = null;
    }
  }

  void _clearSearch() => _searchNotifier.clear();

  void _onSearchQueryChanged(String query) {
    _searchNotifier.onQueryChanged(
      query,
      container: widget.container,
      currentDirPath: _currentDirPath,
      showHiddenFiles: _toolbarConfig.showHiddenFiles,
      archiveContext: _archiveContext,
      archiveRootPath: _archiveRootPathForSearch,
    );
  }

  void _onDeepSearchToggled(bool enabled) {
    _searchNotifier.onDeepSearchToggled(
      enabled,
      container: widget.container,
      currentDirPath: _currentDirPath,
      showHiddenFiles: _toolbarConfig.showHiddenFiles,
      archiveContext: _archiveContext,
      archiveRootPath: _archiveRootPathForSearch,
    );
  }

  void _enterDirectory(RawEntry entry) {
    final currentOffset = _browserScrollController.hasClients
        ? _browserScrollController.offset
        : 0.0;
    final newPath = _fullPathOf(entry);
    _navNotifier.enterDirectory(
      entry,
      newPath: newPath,
      layoutMode: _getLayoutModeForFolder(newPath),
      currentScrollOffset: currentOffset,
    );
    final newSort = _getSortStateForFolder(newPath);
    _sortNotifier.restore(newSort.sortBy, newSort.sortAscending);
    _resetBrowserScrollController(initialOffset: 0.0);
    _clearSearch();
    _loadDirectoryContents(newPath);
  }

  Future<void> _navigateToPath(String fullPath, {required bool isDir}) async {
    _signalActivity();
    if (isSelectionMode) exitSelectionMode(ownPane: true);
    final segments = fullPath.isEmpty ? [] : fullPath.split('/');
    if (segments.isEmpty && !isDir) return;
    if (isDir) {
      final newPath = _navNotifier.navigateToPath(
        widget.container,
        fullPath,
        isDir: true,
        rootLabel: context.l10n.rootFolderLabel,
        layoutMode: _getLayoutModeForFolder(fullPath),
        resolveLayoutMode: _getLayoutModeForFolder,
      );
      final dirSort = _getSortStateForFolder(fullPath);
      _sortNotifier.restore(dirSort.sortBy, dirSort.sortAscending);
      _clearSearch();
      await _loadDirectoryContents(newPath);
    } else {
      final parentPath = segments.length > 1
          ? segments.sublist(0, segments.length - 1).join('/')
          : '';
      final fileName = segments.last;
      _navNotifier.navigateToPath(
        widget.container,
        fullPath,
        isDir: false,
        rootLabel: context.l10n.rootFolderLabel,
        layoutMode: _getLayoutModeForFolder(parentPath),
        resolveLayoutMode: _getLayoutModeForFolder,
      );
      final parentSort = _getSortStateForFolder(parentPath);
      _sortNotifier.restore(parentSort.sortBy, parentSort.sortAscending);
      _clearSearch();
      await _loadDirectoryContents(parentPath);
      final fileEntry = _currentItems.firstWhere(
        (e) => !e.isDir && e.name == fileName,
        orElse: () => RawEntry(
          name: fileName,
          isDir: false,
          sizeBytes: 0,
          modifiedSecs: 0,
        ),
      );
      await _handleFileTap(fileEntry);
    }
  }

  /// Copies [entry]'s path: the real filesystem path in a device or external
  /// storage, the in-vault path in a vault (see [clipboardPathFor]).
  Future<void> _copyItemPath(RawEntry entry) {
    _signalActivity();
    return copyPathToClipboard(
      context,
      clipboardPathFor(
        relativePath: _fullPathOf(entry),
        rootPath: widget.container.uri,
        isLocalStorage: widget.container.isLocalStorage,
      ),
    );
  }

  Future<void> _refreshOsClipboardAvailability({bool force = false}) async {
    if (!PlatformFeatures.isDesktop || _osClipboardCheckInFlight) return;
    final now = DateTime.now();
    if (!force &&
        _lastOsClipboardCheck != null &&
        now.difference(_lastOsClipboardCheck!) <
            const Duration(milliseconds: 600)) {
      return;
    }
    _osClipboardCheckInFlight = true;
    _lastOsClipboardCheck = now;
    try {
      final available =
          await DesktopTransferService.instance.hasOsPasteableContent();
      if (mounted && available != _hasOsClipboardContent) {
        setState(() => _hasOsClipboardContent = available);
      }
    } finally {
      _osClipboardCheckInFlight = false;
    }
  }

  void _syncSelectionToOsClipboard(
    List<DesktopTransferEntry> items, {
    required bool cut,
  }) {
    if (!PlatformFeatures.isDesktop) return;
    if (cut) {
      unawaited(DesktopTransferService.instance.markInternalNonOsClipboard());
      return;
    }
    if (items.isEmpty) return;
    unawaited(
      DesktopTransferService.instance.copyFilesToOsClipboard(items: items),
    );
    // When exactly one image file is copied, additionally place decoded PNG +
    // bitmap data on the clipboard so the image can be pasted into apps that
    // accept raw image formats (MS Paint, GIMP, browsers, messengers) without
    // needing a dedicated "Copy image" menu item.
    if (items.length == 1 &&
        !items.first.isDir &&
        MediaViewerConstants.isImage(items.first.name)) {
      final item = items.first;
      unawaited(
        DesktopTransferService.instance.copyImageToOsClipboard(
          container: item.container,
          vaultPath: item.vaultPath,
          fileIoApi: ref.read(vaultFileIoApiProvider),
        ),
      );
    }
  }

  Future<void> _pasteClipboardImagePng(Uint8List pngBytes) async {
    if (_isReadOnly || _archiveContext != null) return;
    final fileIoApi = ref.read(vaultFileIoApiProvider);
    final fileName =
        await DesktopTransferService.instance.pasteImagePngToContainer(
          container: widget.container,
          targetDirPath: _currentDirPath,
          fileIoApi: fileIoApi,
          pngBytes: pngBytes,
        );
    if (!mounted) return;
    if (fileName == null) {
      _setStatus(context.l10n.bookmarkTargetMissing, error: true);
      return;
    }
    await _loadDirectoryContents(_currentDirPath, refresh: true);
    if (mounted) {
      _setStatus(context.l10n.copiedSuffix(fileName));
    }
  }

  /// Leaves the search and shows [entry] in the folder it lives in. Deep-search
  /// results can be several levels below the folder the search ran from, so
  /// that folder is opened first (the breadcrumb then reads as the item's real
  /// path); the item is scrolled into view and left selected so it stands out.
  Future<void> _goToItemLocation(RawEntry entry) async {
    if (_disposed || !mounted || _archiveContext != null) return;
    _signalActivity();
    final (:parent, :name) = splitParentAndName(_fullPathOf(entry));
    final isDir = entry.isDir;
    // The selection holds the search listing's entry (whose name can be a
    // relative path), which is not the entry of the folder about to open.
    exitSelectionMode(ownPane: true);

    if (parent == _currentDirPath) {
      _clearSearch();
    } else {
      _navNotifier.navigateToPath(
        widget.container,
        parent.isEmpty ? name : '$parent/$name',
        isDir: false,
        rootLabel: context.l10n.rootFolderLabel,
        layoutMode: _getLayoutModeForFolder(parent),
        resolveLayoutMode: _getLayoutModeForFolder,
      );
      final parentSort = _getSortStateForFolder(parent);
      _sortNotifier.restore(parentSort.sortBy, parentSort.sortAscending);
      _resetBrowserScrollController(initialOffset: 0.0);
      _clearSearch();
      await _loadDirectoryContents(parent);
      if (_disposed || !mounted) return;
    }

    final target = _currentItems
        .where((e) => e.isDir == isDir && e.name == name)
        .firstOrNull;
    // Gone since the search ran (renamed or deleted elsewhere): the folder is
    // open, which is as close as it gets.
    if (target == null) return;
    _selectOnly(target);
    if (selectedFolderCount > 0) {
      unawaited(fetchFolderSizes(widget.container, _currentDirPath));
    }
    _scrollToItemWhenReady(_fullPathOf(target));
  }

  /// [_scrollToItem] needs the list of a folder that was just opened to be
  /// built and attached to the scroll controller, which takes a frame or two
  /// after the directory finishes loading.
  void _scrollToItemWhenReady(String fullPath, {int attemptsLeft = 20}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !mounted) return;
      if (_isLoading || !_browserScrollController.hasClients) {
        if (attemptsLeft > 1) {
          _scrollToItemWhenReady(fullPath, attemptsLeft: attemptsLeft - 1);
        }
        return;
      }
      _scrollToItem(fullPath);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Opens a bookmark: a folder is entered, a file is opened in its folder.
  /// If it was renamed or deleted since (outside what this app can follow, for
  /// instance by another device), say so rather than opening an empty folder
  /// or a file that isn't there, and offer to drop the dead bookmark.
  /// The toolbar's type filter.
  ///
  /// Images, Videos, Audio and Documents work like the drawer's categories,
  /// but inside the storage this view shows: every matching file of the whole
  /// storage, as one list, with the option to browse them by their original
  /// folders. "All files" and the vault-item filter stay what they were, a
  /// filter on the folder being shown, and so does the filter inside an
  /// archive, which is not a storage a category can scan.
  void _onFilterChosen(String? value, [String? destinationDir]) {
    _lastPublishedFloatingActionSignature = null;
    ref
        .read(fileBrowserSelectionProvider(_stateKey).notifier)
        .exitSelectionMode();
    _signalActivity();
    _navNotifier.setFilter(value);

    // Gallery mode is this tab's own (it is the tab's filter). The saved flag
    // is only what tabs opened from now on start in, so it follows the latest
    // choice and never changes a tab that is already open.
    final isGalleryFilter = value == 'gallery';
    _publishGalleryDefault(isGalleryFilter && !_music.config.enabled);
    if (isGalleryFilter && !_music.config.enabled) {
      // Gallery is now the latest choice: new tabs must not open in music mode.
      unawaited(_music.setDefaultForNewTabs(false));
    }

    if (value == null &&
        destinationDir != null &&
        destinationDir != _currentDirPath) {
      unawaited(_loadDirectoryContents(destinationDir));
    }
  }

  Future<void> _showCategoryItemInFolder(String fullPath) async {
    final (:parent, :name) = splitParentAndName(fullPath);
    // Go To Location leaves gallery mode for the regular folder view. Keep
    // the persisted toggle in sync so one tap can enable gallery again.
    _onFilterChosen(null);
    await _navigateToPath(parent, isDir: true);
    if (mounted) _queueItemReveal(name);
  }

  /// Whether THIS tab is in gallery mode. Read from the tab's own filter, not
  /// from the saved per-storage flag, which other tabs on the same storage
  /// also write.
  bool get _isGalleryMode => _currentFilter == 'gallery';

  /// Records whether tabs opened from now on start in gallery mode.
  void _publishGalleryDefault(bool enabled) {
    final uri = widget.container.uri;
    if (_toolbarConfig.isGalleryModeForStorage(uri) == enabled) return;
    final effectiveUri = widget.container.isLocalStorage ? null : uri;
    ref
        .read(fileManagerToolbarSettingsProvider(effectiveUri).notifier)
        .setGalleryModeForStorage(uri, enabled);
  }

  /// The visible toolbar actions, excluding the filter button in gallery mode.
  List<FileManagerAction> get _visibleActions {
    final actions = _shownToolbarConfig.visible;
    if (!_isGalleryMode) return actions;
    return actions
        .where((a) => a != FileManagerAction.filter)
        .toList(growable: false);
  }

  static bool _skipVaultMetaFolder(String dirPath) => dirPath == kVaultMetaDir;

  Future<void> _toggleGalleryMode() async {
    final enable = !_isGalleryMode;

    if (enable) {
      final isSkipped = _toolbarConfig.isGalleryPromptSkippedForStorage(
        widget.container.uri,
      );
      if (!isSkipped) {
        final initial = _toolbarConfig.galleryFoldersForStorage(
          widget.container.uri,
        );
        final fileIo = ref.read(vaultFileIoApiProvider);
        final showHidden = _toolbarConfig.showHiddenFiles;
        final chosen = await showGalleryScopeSheet(
          context,
          access: libraryFileAccess(fileIo, widget.container),
          initialFolders: initial,
          initialDontAskAgain: isSkipped,
          turningOn: true,
          preferChoosing: widget.container.isLocalStorage && initial.isEmpty,
          showHidden: showHidden,
          skipDirectory: widget.container.isRawLocal
              ? skipDeviceCategoryFolder
              : _skipVaultMetaFolder,
        );
        if (chosen == null || !mounted) return;
        final effectiveToolbarUri = widget.container.isLocalStorage
            ? null
            : widget.container.uri;
        final notifier = ref.read(
          fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
        );
        await notifier.setGalleryFoldersForStorage(
          widget.container.uri,
          chosen.folders,
        );
        if (chosen.dontAskAgain != isSkipped) {
          await notifier.setGalleryPromptSkippedForStorage(
            widget.container.uri,
            chosen.dontAskAgain,
          );
        }
        if (!mounted) return;
      }
      _onFilterChosen('gallery');
    } else {
      _onFilterChosen(null);
    }
  }

  Future<void> _editGalleryFolders() async {
    final isSkipped = _toolbarConfig.isGalleryPromptSkippedForStorage(
      widget.container.uri,
    );
    final initial = _toolbarConfig.galleryFoldersForStorage(
      widget.container.uri,
    );
    final fileIo = ref.read(vaultFileIoApiProvider);
    final showHidden = _toolbarConfig.showHiddenFiles;
    final chosen = await showGalleryScopeSheet(
      context,
      access: libraryFileAccess(fileIo, widget.container),
      initialFolders: initial,
      initialDontAskAgain: isSkipped,
      turningOn: false,
      preferChoosing: false,
      showHidden: showHidden,
      skipDirectory: widget.container.isRawLocal
          ? skipDeviceCategoryFolder
          : _skipVaultMetaFolder,
    );
    if (chosen == null || !mounted) return;
    final effectiveToolbarUri = widget.container.isLocalStorage
        ? null
        : widget.container.uri;
    final notifier = ref.read(
      fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
    );
    await notifier.setGalleryFoldersForStorage(
      widget.container.uri,
      chosen.folders,
    );
    if (chosen.dontAskAgain != isSkipped) {
      await notifier.setGalleryPromptSkippedForStorage(
        widget.container.uri,
        chosen.dontAskAgain,
      );
    }
  }

  Future<void> _updateToolbarConfigField(
    FileManagerToolbarConfig Function(FileManagerToolbarConfig) update,
  ) async {
    final updated = update(_toolbarConfig);
    setState(() {
      _toolbarConfig = updated;
    });
    try {
      await _toolbarSvc.save(updated);
      final effectiveToolbarUri = widget.container.isLocalStorage
          ? null
          : widget.container.uri;
      ref
          .read(
            fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
          )
          .applyImportedConfig(updated);
    } catch (e) {
      if (mounted) {
        _setStatus(context.l10n.failedToSaveSettings, error: true);
      }
    }
  }

  Future<void> _openFileManagerSettings() async {
    await FileManagerToolbarSettingsScreen.show(
      context,
      containerUri: widget.container.isLocalStorage
          ? null
          : widget.container.uri,
      container: widget.container,
    );
    if (mounted) {
      unawaited(_loadToolbarConfig());
    }
  }

  Future<void> _openBookmark(
    VaultBookmark bookmark, {
    String? revealName,
  }) async {
    if (_disposed || !mounted) return;
    // A tab that opened on this bookmark has already confirmed its target.
    final alreadyVerified = identical(bookmark, _verifiedBookmark);
    if (!alreadyVerified && !await _bookmarkTargetExists(bookmark)) {
      if (_disposed || !mounted) return;
      showAppSnackBar(
        context,
        message: context.l10n.bookmarkTargetMissing,
        tone: AppBannerTone.warning,
        action: SnackBarAction(
          label: context.l10n.remove,
          onPressed: () => unawaited(
            _pinsBookmarksNotifier.removeBookmark(
              widget.container,
              bookmark.path,
            ),
          ),
        ),
      );
      return;
    }
    if (_disposed || !mounted) return;
    if (bookmark.isDir && bookmark.path == _currentDirPath) {
      if (revealName != null) _queueItemReveal(revealName);
      return;
    }
    await _navigateToPath(bookmark.path, isDir: bookmark.isDir);
    if (revealName != null && mounted) _queueItemReveal(revealName);
  }

  /// The folder a tab that was just opened for a bookmark from the drawer
  /// should start in, or null to start at the root as usual. See
  /// [bookmarkNavigationRequestsProvider].
  ///
  /// The request is only looked at here: [_consumeBookmarkRequest] still takes
  /// it once the first listing is up, and finishes the job (opening a
  /// bookmarked file, say). A request that also asks for an item to be
  /// revealed is left to that usual path.
  Future<String?> _bookmarkLandingFolder() async {
    if (_disposed || !mounted || !_isActiveTab) return null;
    final requests = ref.read(bookmarkNavigationRequestsProvider.notifier);
    final request = requests.peek(widget.container.volId);
    if (request == null || request.revealName != null) return null;
    final folder = request.bookmark.containingFolder;
    if (folder.isEmpty) return null;
    // The check _openBookmark would make before navigating. A bookmark whose
    // target has gone is not opened from here: the root loads as before and
    // _openBookmark reports it.
    if (!await _bookmarkTargetExists(request.bookmark)) return null;
    // The request may have been taken, replaced or have expired meanwhile.
    if (_disposed ||
        !mounted ||
        !identical(requests.peek(widget.container.volId), request)) {
      return null;
    }
    _verifiedBookmark = request.bookmark;
    return folder;
  }

  Future<bool> _bookmarkTargetExists(VaultBookmark bookmark) async {
    if (bookmark.isDir && bookmark.path.isEmpty) return true;
    try {
      final io = ref.read(vaultFileIoApiProvider);
      // Plain device storage: ask about the target itself, with one stat.
      // Listing its parent (as vaults are checked below) reads and stats every
      // sibling and, with refresh: true, skips the listing cache -- on a drive
      // root or a home folder that was the most expensive step of opening a
      // bookmark, for a question one stat answers.
      if (widget.container.isRawLocal) {
        return await io.rawLocalEntryExists(
          widget.container,
          bookmark.path,
          isDir: bookmark.isDir,
        );
      }
      final raw = await io.listDirectoryForBrowser(
        widget.container,
        bookmark.parentPath,
        refresh: true,
      );
      if (raw == null) return false;
      return RawEntry.parseAll(
        raw,
      ).any((e) => e.isDir == bookmark.isDir && e.name == bookmark.name);
    } catch (_) {
      // Can't tell: let navigation run and report its own failure.
      return true;
    }
  }

  /// Takes a bookmark the drawer asked for, if it is for this vault and this
  /// is the tab in front. See [bookmarkNavigationRequestsProvider].
  bool _consumeBookmarkRequest() {
    if (_disposed || !mounted || !_initialLoadDone || !_isActiveTab) {
      return false;
    }
    final request = ref
        .read(bookmarkNavigationRequestsProvider.notifier)
        .take(widget.container.volId);
    if (request == null) return false;
    if (request.revealName != null) _onFilterChosen(null);
    unawaited(_openBookmark(request.bookmark, revealName: request.revealName));
    return request.revealName != null;
  }

  /// Takes a "back to the root" the drawer asked for (a tap on the storage
  /// this tab is already inside), if it is for this storage and this is the
  /// tab in front. See [storageRootRequestsProvider].
  void _consumeStorageRootRequest() {
    if (_disposed || !mounted || !_initialLoadDone || !_isActiveTab) return;
    final taken = ref
        .read(storageRootRequestsProvider.notifier)
        .take(widget.container.volId);
    if (!taken) return;
    _clearSearch();
    _jumpTo(0);
  }

  /// Remembers where this folder was scrolled to, so walking forward into it
  /// again (from the breadcrumb's forward path) lands in the same place.
  void _rememberScrollOffset() {
    if (_pathStack.isEmpty || !_browserScrollController.hasClients) return;
    _pathStack.last.scrollOffset = _browserScrollController.offset;
  }

  void _navigateUp() {
    if (_atRoot) return;
    // The selection belongs to the folder being left; keeping it would leave
    // the preview pane on an item that is no longer shown.
    exitSelectionMode(ownPane: true);
    _rememberScrollOffset();
    final targetSegment = _pathStack.length >= 2
        ? _pathStack[_pathStack.length - 2]
        : null;
    final savedOffset = targetSegment?.scrollOffset ?? 0.0;
    _resetBrowserScrollController(initialOffset: savedOffset);

    final parentPath = targetSegment?.fatPath ?? '';
    final parentLayoutMode = _getLayoutModeForFolder(parentPath);

    final newPath = _navNotifier.navigateUp(layoutMode: parentLayoutMode);
    if (newPath == null) return;
    final parentSort = _getSortStateForFolder(parentPath);
    _sortNotifier.restore(parentSort.sortBy, parentSort.sortAscending);
    _clearSearch();
    _loadDirectoryContents(newPath);
  }

  /// Back arrow in the toolbar at the root. It is an explicit control, so it
  /// keeps going to Home (or closing the route) whatever the tab's origin;
  /// system back uses [_resolveBack] instead.
  bool _handleBackAtRoot() {
    final workspace = widget.workspaceConfig;
    // An app-root workspace (decoy mode) has nothing beneath it: at the root
    // back asks for a second press, then the system leaves the app (see
    // _armExit and canPop in build).
    if (workspace.appRoot) return false;
    if (ref.read(appSettingsControllerProvider).settings.useBrowserTabs) {
      // With tabs enabled, the location remains in its tab at the root.
      return false;
    }

    final tabs = ref.read(browserTabsProvider(workspace).notifier);
    if (tabs.returnToDashboardAtRoot(_tabId)) return true;
    if (workspace.includeDashboardTab) {
      tabs.replaceActiveWithDashboard();
      return true;
    }

    final navigator = Navigator.of(context);
    if (!navigator.canPop()) return false;
    navigator.pop();
    return true;
  }

  /// What system back does right now, read from live state.
  BrowserBackAction _resolveBack() => resolveBrowserBack(
    selectionMode: isSelectionMode,
    searchActive: _searchActive,
    atRoot: _atRoot,
    appRoot: widget.workspaceConfig.appRoot,
    hostsHome: widget.workspaceConfig.includeDashboardTab,
    tabsEnabled: ref
        .read(appSettingsControllerProvider)
        .settings
        .useBrowserTabs,
  );

  void _onSystemBack() {
    // Scoped category views own their back behavior. In gallery mode, for
    // example, back moves through the category's folder tree while retaining
    // the filter; the directory path stack must not clear that filter here.
    if (_hasScopedCategoryFilter) return;
    switch (_resolveBack()) {
      case BrowserBackAction.exitSelection:
        exitSelectionMode(ownPane: true);
      case BrowserBackAction.clearSearch:
        setState(() => _clearSearch());
      case BrowserBackAction.navigateUp:
        _navigateUp();
      case BrowserBackAction.returnHome:
        final tabs = _workspaceNotifier;
        if (!tabs.returnToDashboardAtRoot(_tabId)) {
          tabs.replaceActiveWithDashboard();
        }
      case BrowserBackAction.popRoute:
        final navigator = Navigator.of(context);
        if (navigator.canPop()) navigator.pop();
      case BrowserBackAction.leave:
        _armExit();
      case BrowserBackAction.stay:
        break;
    }
  }

  /// The mouse's back and forward buttons, like the toolbar arrows: back
  /// closes a selection or search first, then goes up a folder; forward steps
  /// into the folder back just left. Gated like the keyboard shortcuts, so
  /// only the focused pane answers.
  /// The window this viewport is in; presses of the mouse buttons in another
  /// window are not for it.
  int? _ownViewId() => mounted ? View.maybeOf(context)?.viewId : null;

  bool _handleMouseNav(MouseNavButton button) {
    if (!_isKeyboardTarget) return false;
    switch (button) {
      case MouseNavButton.forward:
        if (!_canGoForward || isSelectionMode) return false;
        _goForward();
        return true;
      case MouseNavButton.back:
        // Scoped category views own their back behavior (see _onSystemBack).
        if (_hasScopedCategoryFilter) return false;
        final action = _resolveBack();
        // A selection or search closes first; after that a desktop's Back
        // button returns to the folder visited before, and does nothing when
        // there is none rather than guessing a folder.
        if (_usesVisitHistory &&
            action != BrowserBackAction.exitSelection &&
            action != BrowserBackAction.clearSearch) {
          if (_canGoBack) {
            _goBack();
            return true;
          }
          if (action == BrowserBackAction.navigateUp) return false;
        }
        switch (action) {
          case BrowserBackAction.leave:
          case BrowserBackAction.stay:
            // Nothing to go back to; "press again to exit" is for the
            // system back button, not a mouse click.
            return false;
          case BrowserBackAction.exitSelection:
          case BrowserBackAction.clearSearch:
          case BrowserBackAction.navigateUp:
          case BrowserBackAction.returnHome:
          case BrowserBackAction.popRoute:
            _onSystemBack();
            return true;
        }
    }
  }

  void _armExit() {
    _exitArmTimer?.cancel();
    setState(() => _exitArmed = true);
    showAppSnackBar(
      context,
      message: context.l10n.pressBackAgainToExit,
      tone: AppBannerTone.info,
    );
    _exitArmTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _exitArmed = false);
    });
  }

  bool get _hasScopedCategoryFilter =>
      _archiveContext == null &&
      FileCategory.fromFilterKey(_currentFilter) != null;

  bool get _canPreviewFolderBackGesture =>
      !_hasScopedCategoryFilter &&
      !_atRoot &&
      !isSelectionMode &&
      !_searchActive;

  /// Whether this screen should answer predictive-back events: its route is
  /// on top AND (inside tabs) it is the visible tab. Every mounted tab is a
  /// WidgetsBindingObserver, so without the tab check the first-registered
  /// hidden tab would swallow the gesture meant for the visible one.
  bool get _isOwnRouteCurrent =>
      (ModalRoute.of(context)?.isCurrent ?? false) && _isActiveTab;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (!_isOwnRouteCurrent) return false;
    if (backEvent.isButtonEvent) return false;
    // An overlay menu handles its own back through its PopScope.
    if (OpenMenuBackGuard.hasOpenMenu) return false;
    // The drawer handles back by closing itself, not previewing a folder.
    if (OpenDrawerBackGuard.hasOpenDrawer) return false;
    // "Predictive back animations" off: leave the gesture unclaimed so it takes
    // the same path as a back-button press -- on commit the PopScope in
    // build() calls _onSystemBack(), and a cancel does nothing. Only the start
    // is gated; update/cancel/commit only reach an observer that claimed it.
    if (!appPredictiveBackNotifier.value) return false;
    if (!_canPreviewFolderBackGesture) return false;
    final targetSegment = _pathStack.length >= 2
        ? _pathStack[_pathStack.length - 2]
        : null;
    final savedOffset = targetSegment?.scrollOffset ?? 0.0;
    _resetBackGesturePreviewScrollController(initialOffset: savedOffset);

    final parentPath = targetSegment?.fatPath ?? '';
    final parentLayoutMode = _getLayoutModeForFolder(parentPath);

    final started = _navNotifier.startBackGesture(
      backEvent.progress,
      layoutMode: parentLayoutMode,
    );
    if (started) {
      _backGestureProgress.value = backEvent.progress;
      _backGestureShowPreview.value = backEvent.progress >= 0.18;
    }
    return started;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    if (!_isOwnRouteCurrent) return;
    PerfTrace.count('ui.dir_view.back_progress');
    _backGestureProgress.value = backEvent.progress;
    final show = backEvent.progress >= 0.18;
    if (_backGestureShowPreview.value != show) {
      _backGestureShowPreview.value = show;
    }
  }

  @override
  void handleCancelBackGesture() {
    if (!_isOwnRouteCurrent) return;
    _backGestureProgress.value = null;
    _backGestureShowPreview.value = false;
    _navNotifier.cancelBackGesture();
  }

  @override
  void handleCommitBackGesture() {
    if (!_isOwnRouteCurrent) return;
    final targetPath = _backGesturePreviewDirPath;
    _backGestureProgress.value = 1.0;
    _backGestureShowPreview.value = true;
    _navigateUp();
    if (targetPath != null) _hideBackGesturePreviewWhenReady(targetPath);
  }

  Future<void> _hideBackGesturePreviewWhenReady(String targetPath) async {
    while (mounted && _isLoading && _currentDirPath == targetPath) {
      await Future.delayed(const Duration(milliseconds: 30));
    }
    if (!mounted) return;
    _backGestureProgress.value = null;
    _backGestureShowPreview.value = false;
    _navNotifier.clearBackGesturePreview();
  }

  List<RawEntry>? _getSortedBackPreviewItems(
    List<RawEntry>? rawItems,
    String previewDirPath,
    ({SortBy sortBy, bool sortAscending}) previewSort,
  ) {
    if (rawItems == null) {
      _cachedPreviewSource = null;
      _cachedSortedPreviewItems = null;
      return null;
    }
    final showHidden = _toolbarConfig.showHiddenFiles;
    if (identical(_cachedPreviewSource, rawItems) &&
        _cachedPreviewDirPath == previewDirPath &&
        _cachedPreviewSortBy == previewSort.sortBy &&
        _cachedPreviewSortAsc == previewSort.sortAscending &&
        _cachedPreviewShowHidden == showHidden &&
        _cachedSortedPreviewItems != null) {
      return _cachedSortedPreviewItems;
    }
    final sorted =
        List<RawEntry>.of(
          rawItems.where((item) => showHidden || !isHiddenEntryName(item.name)),
        )..sort(
          (ea, eb) => compareBrowserEntries(
            ea,
            eb,
            currentDirPath: previewDirPath,
            pinnedPaths: _pinnedPaths,
            sortBy: previewSort.sortBy,
            sortAscending: previewSort.sortAscending,
          ),
        );
    _cachedPreviewSource = rawItems;
    _cachedPreviewDirPath = previewDirPath;
    _cachedPreviewSortBy = previewSort.sortBy;
    _cachedPreviewSortAsc = previewSort.sortAscending;
    _cachedPreviewShowHidden = showHidden;
    return _cachedSortedPreviewItems = sorted;
  }

  /// Steps forward into the folder history that going back left in place.
  /// [index] is a position in the forward path: 0 is the folder just left,
  /// larger values skip straight down to a deeper one.
  void _navigateForward(int index) {
    final forward = _forwardStack;
    if (index < 0 || index >= forward.length) return;
    final target = forward[index];
    _rememberScrollOffset();
    _resetBrowserScrollController(initialOffset: target.scrollOffset);
    final newPath = _navNotifier.navigateForward(
      index + 1,
      layoutMode: _getLayoutModeForFolder(target.fatPath),
    );
    if (newPath == null) return;
    final sort = _getSortStateForFolder(newPath);
    _sortNotifier.restore(sort.sortBy, sort.sortAscending);
    _clearSearch();
    _loadDirectoryContents(newPath);
  }

  // ── Back and Forward through the folders visited ─────────────────────────

  /// A desktop file manager's Back returns to the folder visited before,
  /// wherever the path led. Elsewhere, and inside an archive (which has no
  /// places of its own to come back to), Back is the folder above and Forward
  /// the one it just left.
  bool get _usesVisitHistory => PlatformFeatures.isDesktop && !_nav.inArchive;

  bool get _canGoBack =>
      _usesVisitHistory ? _nav.canGoBackInHistory : !_atRoot;

  bool get _canGoForward =>
      _usesVisitHistory ? _nav.canGoForwardInHistory : _forwardStack.isNotEmpty;

  void _goBack() {
    if (!_canGoBack) return;
    if (_usesVisitHistory) {
      _stepHistory(back: true);
    } else {
      _navigateUp();
    }
  }

  void _goForward() {
    if (!_canGoForward) return;
    if (_usesVisitHistory) {
      _stepHistory(back: false);
    } else {
      _navigateForward(0);
    }
  }

  void _stepHistory({required bool back}) {
    final history = back ? _nav.backHistory : _nav.forwardHistory;
    if (history.isEmpty) return;
    final target = back ? history.last : history.first;
    exitSelectionMode(ownPane: true);
    _navNotifier.withHistoryStep(
      back: back,
      navigate: () {
        // A folder already on the path, or one that going up just left, is
        // reached with the calls for those, which bring its scroll position
        // and listing back with it. Any other is opened like a bookmark.
        final onPath = _pathStack.indexWhere((s) => s.fatPath == target);
        if (onPath >= 0 && onPath < _pathStack.length - 1) {
          _jumpTo(onPath);
          return;
        }
        final ahead = _forwardStack.indexWhere((s) => s.fatPath == target);
        if (ahead >= 0) {
          _navigateForward(ahead);
          return;
        }
        unawaited(_navigateToPath(target, isDir: true));
      },
    );
  }

  // ── Breadcrumb bar: root name and editable path ──────────────────────────

  final BreadcrumbBarController _breadcrumbController =
      BreadcrumbBarController();

  /// What this tab shows in the window's navigation row when the window hosts
  /// it above the sidebar (see [HoistedNavRowScope]).
  final BrowserNavRowSlot _navRowSlot = BrowserNavRowSlot();

  /// Name of the storage the path starts from: the vault's name, the device
  /// storage's name or the drive. Replaces the home icon the bar used to show.
  String get _breadcrumbRootLabel => widget.container.displayName;

  BreadcrumbPathCodec get _breadcrumbCodec => BreadcrumbPathCodec.forStorage(
    rootUri: widget.container.uri,
    isLocalStorage: widget.container.isLocalStorage,
  );

  /// The editable path, or null where typing a path makes no sense: inside an
  /// archive the folders are not real folders of the storage.
  BreadcrumbEditConfig? _breadcrumbEditConfig() {
    if (_archiveContext != null) return null;
    final l10n = context.l10n;
    return BreadcrumbEditConfig(
      pathText: _breadcrumbCodec.format(_currentDirPath),
      onSubmit: _submitBreadcrumbPath,
      hintText: l10n.pathFieldHint,
      tooltip: l10n.editPathTooltip,
      goTooltip: l10n.goLabel,
      cancelTooltip: l10n.cancel,
    );
  }

  /// Goes to what was typed in the breadcrumb bar. True when it navigated; on
  /// false the bar stays open for a correction and the reason is shown here.
  Future<bool> _submitBreadcrumbPath(String text) async {
    if (!mounted || _disposed) return false;
    final l10n = context.l10n;
    final target = _breadcrumbCodec.resolve(text, _currentDirPath);
    if (target == null) return false;
    if (target.outside) {
      _setStatus(l10n.pathOutsideStorage, error: true);
      return false;
    }
    final relative = target.relative!;
    if (relative == _currentDirPath) return true;

    // A folder the person is already inside of is the same as clicking its
    // crumb: its listing and scroll position are still remembered.
    final ancestor = _pathStack.indexWhere((s) => s.fatPath == relative);
    if (ancestor >= 0 && ancestor < _pathStack.length - 1) {
      _jumpTo(ancestor);
      return true;
    }

    final container = widget.container;
    final fileIo = ref.read(vaultFileIoApiProvider);
    final isFolder =
        relative.isEmpty ||
        await fileIo.entryExists(container, relative, isDir: true);
    if (!mounted || _disposed) return false;
    // Not awaited: like clicking a crumb, the bar closes at once and the
    // folder shows its own loading state.
    if (isFolder) {
      unawaited(_navigateToPath(relative, isDir: true));
      return true;
    }
    // A file's path opens its folder and then the file, as a bookmark does.
    if (await fileIo.entryExists(container, relative, isDir: false)) {
      if (!mounted || _disposed) return false;
      unawaited(_navigateToPath(relative, isDir: false));
      return true;
    }
    if (mounted) _setStatus(l10n.pathNotFound(text.trim()), error: true);
    return false;
  }

  /// The folders inside [segment]'s folder, for the menus the breadcrumb
  /// arrows open: names only, in natural order, hidden ones only while the
  /// listing shows them. Empty when the folder cannot be listed.
  Future<List<String>> _breadcrumbChildFolders(PathSegment segment) async {
    final raw = await ref
        .read(vaultFileIoApiProvider)
        .listDirectoryForBrowser(widget.container, segment.fatPath);
    if (raw == null) return const <String>[];
    final showHidden = _toolbarConfig.showHiddenFiles;
    final names = <String>[
      for (final entry in RawEntry.parseAll(raw))
        if (entry.isDir && (showHidden || !isHiddenEntryName(entry.name)))
          entry.name,
    ];
    names.sort((a, b) => naturalCompare(a.toLowerCase(), b.toLowerCase()));
    return names;
  }

  /// A folder chosen in a breadcrumb arrow's menu. One the person is already
  /// inside of, or just stepped back out of, is the same as clicking its crumb
  /// (its listing and scroll position are still remembered); any other opens
  /// as a new step.
  void _openBreadcrumbChild(PathSegment parent, String name) {
    if (!mounted || _disposed) return;
    final relative = joinPath(name, parent.fatPath);
    if (relative == _currentDirPath) return;
    final ancestor = _pathStack.indexWhere((s) => s.fatPath == relative);
    if (ancestor >= 0 && ancestor < _pathStack.length - 1) {
      _jumpTo(ancestor);
      return;
    }
    final forward = _forwardStack.indexWhere((s) => s.fatPath == relative);
    if (forward >= 0) {
      _navigateForward(forward);
      return;
    }
    unawaited(_navigateToPath(relative, isDir: true));
  }

  void _jumpTo(int index) {
    if (index == _pathStack.length - 1) return;
    exitSelectionMode(ownPane: true);
    _rememberScrollOffset();
    final targetSegment = index >= 0 && index < _pathStack.length
        ? _pathStack[index]
        : null;
    final savedOffset = targetSegment?.scrollOffset ?? 0.0;
    _resetBrowserScrollController(initialOffset: savedOffset);
    final newPath = _navNotifier.jumpTo(index);
    if (newPath == null) return;
    _navNotifier.setLayoutMode(_getLayoutModeForFolder(newPath));
    final jumpSort = _getSortStateForFolder(newPath);
    _sortNotifier.restore(jumpSort.sortBy, jumpSort.sortAscending);
    _clearSearch();
    _loadDirectoryContents(newPath);
  }

  // ── Selection (FileBrowserSelection controller) ──────────────────────────
  Set<RawEntry> get selectedItems =>
      ref.read(fileBrowserSelectionProvider(_stateKey)).items;
  // The action bar can aggregate selected items across tabs, but each tab
  // enters selection mode only after the user selects something in that tab.
  bool get isSelectionMode =>
      ref.read(fileBrowserSelectionProvider(_stateKey)).isSelectionMode;
  int get selectedFolderCount =>
      ref.read(fileBrowserSelectionProvider(_stateKey)).selectedFolderCount;

  List<_SelectedBrowserEntry> get _selectedBrowserEntries {
    final selected = <_SelectedBrowserEntry>[];
    for (final tab in _workspaceTabs) {
      if (tab.isDashboard || tab.isTool) continue;
      final container = tab.container;
      if (container == null) continue;
      final items = ref.read(fileBrowserSelectionProvider(tab.tabId)).items;
      if (items.isEmpty) continue;
      // Per tab, not per entry: a large selection would otherwise look up the
      // same navigation state twice for every selected item, on every build.
      final nav = ref.read(fileBrowserNavigationProvider(tab.tabId));
      final currentDirPath = nav.currentDirPath;
      final insideArchive = nav.archiveContext != null;
      for (final entry in items) {
        selected.add((
          stateKey: tab.tabId,
          container: container,
          currentDirPath: currentDirPath,
          entry: entry,
          insideArchive: insideArchive,
        ));
      }
    }
    return selected;
  }

  List<_SelectedBrowserEntry> get _uniqueSelectedBrowserEntries {
    final seen = <(int, String)>{};
    final unique = <_SelectedBrowserEntry>[];
    for (final item in _selectedBrowserEntries) {
      final path = fullPathOf(item.entry, item.currentDirPath);
      if (seen.add((item.container.volId, path))) unique.add(item);
    }
    return unique;
  }

  int get _selectedBrowserEntryCount {
    var count = 0;
    for (final tab in _workspaceTabs) {
      if (tab.isDashboard || tab.isTool) continue;
      count += ref.read(fileBrowserSelectionProvider(tab.tabId)).items.length;
    }
    return count;
  }

  int get _allSelectedTotalBytes {
    final keys = _workspaceState.tabs
        .where((tab) => !tab.isDashboard && !tab.isTool)
        .map((tab) => tab.tabId)
        .toList();
    return keys.fold<int>(
      0,
      (total, key) =>
          total +
          ref.read(fileBrowserSelectionProvider(key)).selectedTotalBytes,
    );
  }

  bool get _anySelectedFolderSizePending {
    final keys = _workspaceState.tabs
        .where((tab) => !tab.isDashboard && !tab.isTool)
        .map((tab) => tab.tabId)
        .toList();
    return keys.any(
      (key) =>
          ref.read(fileBrowserSelectionProvider(key)).hasPendingFolderSizes,
    );
  }

  void toggleSelectItem(RawEntry item) {
    ref
        .read(fileBrowserSelectionProvider(_stateKey).notifier)
        .toggleSelectItem(item);
    if (selectedFolderCount > 0) {
      fetchFolderSizes(widget.container, _currentDirPath);
    }
  }

  void setSelectedItems(Set<RawEntry> newSelection) {
    ref
        .read(fileBrowserSelectionProvider(_stateKey).notifier)
        .setSelectedItems(newSelection);
  }

  /// Clears the selection of every tab. With [ownPane] (navigation, Escape,
  /// Back in this pane) a dual-pane view clears only its own: the other pane
  /// is on screen with its own selection and preview, which must survive.
  void exitSelectionMode({bool ownPane = false}) {
    if (ownPane && widget.isDualPane) {
      ref
          .read(fileBrowserSelectionProvider(_stateKey).notifier)
          .exitSelectionMode();
      return;
    }
    for (final tab in _workspaceState.tabs) {
      if (tab.isDashboard || tab.isTool) continue;
      ref
          .read(fileBrowserSelectionProvider(tab.tabId).notifier)
          .exitSelectionMode();
    }
  }

  Future<void> fetchFolderSizes(
    MountedContainer container,
    String currentDirPath,
  ) => ref
      .read(fileBrowserSelectionProvider(_stateKey).notifier)
      .fetchFolderSizes(container, currentDirPath);

  // ── Sort (FileBrowserSort controller) ─────────────────────────────────────
  SortBy get sortBy => ref.read(fileBrowserSortProvider(_stateKey)).sortBy;
  bool get sortAscending =>
      ref.read(fileBrowserSortProvider(_stateKey)).sortAscending;
  FileBrowserSort get _sortNotifier =>
      ref.read(fileBrowserSortProvider(_stateKey).notifier);

  void setSort(SortBy by) =>
      ref.read(fileBrowserSortProvider(_stateKey).notifier).setSort(by);

  int compareItems(RawEntry ea, RawEntry eb) =>
      ref.read(fileBrowserSortProvider(_stateKey)).compare(ea, eb);

  /// Desktop-style clicks, for a mouse (or a keyboard on a tablet): Ctrl (Cmd
  /// on macOS) + click toggles one item in or out of the selection, and
  /// Shift + click selects everything from the last selected item to this
  /// one. Returns true when the click was one of these and has been handled,
  /// so the caller must not also open the item.
  bool _handleModifierClick(RawEntry entry) {
    final keyboard = HardwareKeyboard.instance;
    final toggle = keyboard.isControlPressed || keyboard.isMetaPressed;
    final range = keyboard.isShiftPressed;
    if (!toggle && !range) return false;
    _signalActivity();
    final current = selectedItems;
    if (range && current.isNotEmpty) {
      final displayed = _displayedItemsForScroll();
      final from = displayed.indexOf(current.last);
      final to = displayed.indexOf(entry);
      if (from >= 0 && to >= 0) {
        final low = from < to ? from : to;
        final high = from < to ? to : from;
        setSelectedItems({...current, ...displayed.sublist(low, high + 1)});
        if (selectedFolderCount > 0) {
          fetchFolderSizes(widget.container, _currentDirPath);
        }
        return true;
      }
    }
    // Starts selecting when nothing is selected yet, like a long-press does.
    toggleSelectItem(entry);
    return true;
  }

  // ── Keyboard (tablet with a keyboard, desktop) ────────────────────────────

  /// True when a key press should act on this viewport: it is the focused
  /// pane's active tab, on screen, under no dialog, sheet or other page, and
  /// the user is not typing into a text field (whose own keys must win).
  bool get _isKeyboardTarget {
    if (!mounted || _disposed || !_isActiveTab) return false;
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    // A hidden browser (Tools or Settings in front) stays mounted but must not
    // react.
    var hidden = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Offstage && widget.offstage) {
        hidden = true;
        return false;
      }
      return true;
    });
    if (hidden) return false;
    // Key handlers hear every window; only the one holding the focus answers.
    if (!keyboardFocusIsInViewOf(context)) return false;
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused?.findAncestorWidgetOfExactType<EditableText>() == null;
  }

  bool get _usesGridKeys =>
      _layoutMode == BrowserLayoutMode.grid ||
      _layoutMode == BrowserLayoutMode.masonry;

  /// Moves the selection to the next or previous item in the displayed order
  /// ([delta] of 1 or -1), to the first or last item when [toEdge] is set, and
  /// with [extend] grows the selection from where it started instead.
  void _moveKeyboardSelection(
    int delta, {
    bool extend = false,
    bool toEdge = false,
  }) {
    final displayed = _displayedItemsForScroll();
    if (displayed.isEmpty) return;
    _signalActivity();
    final current = selectedItems;
    final last = displayed.length - 1;
    final int index;
    if (toEdge) {
      index = delta > 0 ? last : 0;
    } else if (current.isEmpty) {
      index = delta > 0 ? 0 : last;
    } else {
      final from = displayed.indexOf(current.last);
      index = from < 0 ? 0 : (from + delta).clamp(0, last).toInt();
    }
    final target = displayed[index];
    if (extend && current.isNotEmpty) {
      final anchor = displayed.indexOf(current.first);
      if (anchor >= 0) {
        final low = anchor < index ? anchor : index;
        final high = anchor < index ? index : anchor;
        // Keeps the anchor first and the moving end last, so the next press
        // continues from the end that is moving.
        final range = displayed.sublist(low, high + 1);
        final ordered = anchor <= index ? range : range.reversed.toList();
        setSelectedItems(ordered.toSet());
      } else {
        setSelectedItems({target});
      }
    } else {
      setSelectedItems({target});
    }
    if (selectedFolderCount > 0) {
      fetchFolderSizes(widget.container, _currentDirPath);
    }
    _ensureTilesVisible(displayed, {index}, animate: false, center: false);
  }

  void _openSelectedWithKeyboard() {
    final selected = selectedItems;
    if (selected.length != 1) return;
    final entry = selected.first;
    exitSelectionMode(ownPane: true);
    // With "double-click to open" on, a lone call would only select the item
    // again; Enter counts as the second click.
    _lastClickEntry = entry;
    _lastClickAt = DateTime.now();
    if (entry.isDir) {
      _handleDirTap(entry);
    } else {
      unawaited(_handleFileTap(entry));
    }
  }

  void _renameSelectedWithKeyboard() {
    final selected = selectedItems;
    if (selected.isEmpty || _isReadOnly || _archiveContext != null) return;
    if (selected.length > 1) {
      // Several items: the advanced (pattern based) rename.
      unawaited(
        BrowserDialogs.showAdvancedRename(
          context,
          container: widget.container,
          oldEntries: selected.toList(),
          existingEntries: _currentItems,
          currentDirPath: _currentDirPath,
          onSuccess: exitSelectionMode,
          readOnly: _isReadOnly,
        ),
      );
      return;
    }
    _startRename(selected.first);
  }

  /// File manager keys: arrows (and Home/End) move the selection, Enter opens
  /// it, Backspace or Alt+Up/Left go up a folder, Ctrl/Cmd+A selects all,
  /// Ctrl/Cmd+C/X/V copy, cut and paste, Delete deletes, F2 renames, Ctrl/Cmd+F
  /// searches, Ctrl/Cmd+L, Alt+D and F4 edit the path in the breadcrumb bar,
  /// Ctrl/Cmd+Shift+N creates a folder, typing letters jumps to the item that
  /// starts with them and Escape clears the selection. In the grid and masonry
  /// layouts Left/Right step through the items; up and down are left alone
  /// there.
  ///
  /// A global handler gated on [_isKeyboardTarget] rather than a focus node,
  /// so only the focused pane reacts and no widget has to hold keyboard focus.
  bool _handleBrowserKey(KeyEvent event) {
    final isRepeat = event is KeyRepeatEvent;
    if (event is! KeyDownEvent && !isRepeat) return false;
    if (!_isKeyboardTarget) return false;

    final keyboard = HardwareKeyboard.instance;
    final isMac = Theme.of(context).platform == TargetPlatform.macOS;
    final bindings = appShortcutsNotifier.value;
    final primary = keyboard.isControlPressed || keyboard.isMetaPressed;
    final shift = keyboard.isShiftPressed;
    final alt = keyboard.isAltPressed;
    final key = event.logicalKey;
    final hasSelection = selectedItems.isNotEmpty;

    // Keys that may repeat while held.
    if (!primary && !alt) {
      final stepKey = _usesGridKeys
          ? (key == LogicalKeyboardKey.arrowRight
                ? 1
                : key == LogicalKeyboardKey.arrowLeft
                ? -1
                : 0)
          : (key == LogicalKeyboardKey.arrowDown
                ? 1
                : key == LogicalKeyboardKey.arrowUp
                ? -1
                : 0);
      if (stepKey != 0) {
        _moveKeyboardSelection(stepKey, extend: shift);
        return true;
      }
    }
    if (isRepeat) return false;

    if (bindings.matches(
          ShortcutAction.browserBack,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        _canGoBack) {
      _goBack();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserForward,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        _canGoForward) {
      _goForward();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserUp,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        !_atRoot) {
      _navigateUp();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserEditPath,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        _breadcrumbController.isAttached) {
      _breadcrumbController.startEditing();
      return true;
    }
    if (bindings.matches(
      ShortcutAction.browserSelectAll,
      event,
      keyboard,
      isMac: isMac,
    )) {
      final displayed = _displayedItemsForScroll();
      if (displayed.isEmpty) return false;
      setSelectedItems(displayed.toSet());
      if (selectedFolderCount > 0) {
        fetchFolderSizes(widget.container, _currentDirPath);
      }
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserCopy,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        hasSelection) {
      _initClipboard(cut: false);
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserCut,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        hasSelection &&
        !_isReadOnly) {
      _initClipboard(cut: true);
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserPaste,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        !_isReadOnly) {
      unawaited(_paste());
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserNewFolder,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        _archiveContext == null) {
      _signalActivity();
      BrowserDialogs.showCreateFolder(
        context,
        container: widget.container,
        currentDirPath: _currentDirPath,
        existingEntries: _currentItems,
        onSuccess: () {},
        readOnly: _isReadOnly,
      );
      return true;
    }
    if (bindings.matches(
      ShortcutAction.browserSearch,
      event,
      keyboard,
      isMac: isMac,
    )) {
      _toggleOrFocusSearch(_searchNotifier);
      return true;
    }
    if (bindings.matches(
      ShortcutAction.browserJumpFirst,
      event,
      keyboard,
      isMac: isMac,
    )) {
      _moveKeyboardSelection(-1, extend: shift, toEdge: true);
      return true;
    }
    if (bindings.matches(
      ShortcutAction.browserJumpLast,
      event,
      keyboard,
      isMac: isMac,
    )) {
      _moveKeyboardSelection(1, extend: shift, toEdge: true);
      return true;
    }
    if (bindings.matches(
      ShortcutAction.browserOpen,
      event,
      keyboard,
      isMac: isMac,
    )) {
      if (selectedItems.length != 1) return false;
      _openSelectedWithKeyboard();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserDelete,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        hasSelection &&
        !_isReadOnly) {
      _batchDelete();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserRefresh,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        !isRepeat) {
      _refreshListing();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserRename,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        selectedItems.isNotEmpty) {
      _renameSelectedWithKeyboard();
      return true;
    }
    if (bindings.matches(
          ShortcutAction.browserClearSelection,
          event,
          keyboard,
          isMac: isMac,
        ) &&
        hasSelection) {
      exitSelectionMode(ownPane: true);
      return true;
    }
    // Preserve Alt+Arrow / primary combos from falling through to type-ahead.
    if (primary || alt) return false;
    final typed = event.character;
    if (typed != null) return _selectByTyping(typed);
    return false;
  }

  /// What has been typed to jump to an item, and when the last letter came.
  String _typeAhead = '';
  DateTime? _typeAheadAt;

  /// Type-to-select, as in a file manager: letters typed one after another
  /// select the first item whose name starts with them, and a pause of a
  /// second starts over. A space only counts in the middle of a name, so a
  /// lone Space press is left to whatever else wants it. Returns whether the
  /// key was used.
  bool _selectByTyping(String character) {
    final code = character.runes.isEmpty ? 0 : character.runes.first;
    // Control characters (and Delete) are keys, not letters.
    if (code < 0x20 || code == 0x7f) return false;
    final now = DateTime.now();
    final last = _typeAheadAt;
    final typing =
        last != null && now.difference(last) <= const Duration(seconds: 1);
    if (character == ' ' && !typing) return false;
    final prefix = '${typing ? _typeAhead : ''}$character'.toLowerCase();

    final displayed = _displayedItemsForScroll();
    final index = displayed.indexWhere(
      (item) => item.name.toLowerCase().startsWith(prefix),
    );
    if (index < 0) return false;
    _typeAhead = prefix;
    _typeAheadAt = now;
    _signalActivity();
    setSelectedItems({displayed[index]});
    if (selectedFolderCount > 0) {
      fetchFolderSizes(widget.container, _currentDirPath);
    }
    _ensureTilesVisible(displayed, {index}, animate: false, center: false);
    return true;
  }

  /// "Double-click to open": the first click on an item selects it (replacing
  /// the selection), and a second click on the same item soon after opens it.
  /// Returns true when the click was the first kind and has been handled; on a
  /// second click it clears the selection and returns false so the caller opens
  /// the item. Does nothing when the setting is off.
  bool _handleDoubleClickGate(RawEntry entry) {
    if (!_toolbarConfig.doubleClickToOpen) return false;
    final now = DateTime.now();
    final lastEntry = _lastClickEntry;
    final lastAt = _lastClickAt;
    final isSecondClick =
        lastEntry == entry &&
        lastAt != null &&
        now.difference(lastAt) <= const Duration(milliseconds: 350);
    _lastClickEntry = isSecondClick ? null : entry;
    _lastClickAt = isSecondClick ? null : now;
    _signalActivity();
    if (isSecondClick) {
      exitSelectionMode(ownPane: true);
      return false;
    }
    setSelectedItems({entry});
    if (selectedFolderCount > 0) {
      fetchFolderSizes(widget.container, _currentDirPath);
    }
    return true;
  }

  // ── "Play media here" recursive scan state ────────────────────────────
  // The scan algorithm itself now lives in MediaScanService (see the note
  // above _fadeScrimOpacity) -- this is just the "kick it off, show
  // progress, allow cancel" glue tying that service to this screen's
  // status banner. A fresh CancellationToken per attempt is the direct
  // replacement for the old shared generation counter: cancelling the
  // previous token before handing out a new one gives the same
  // "starting a new scan invalidates any scan already in flight"
  // guarantee the counter used to.
  CancellationToken? _mediaScanToken;
  bool _mediaScanInProgress = false;

  Future<void> _startMediaViewerFromCurrentLocation() async {
    _signalActivity();
    final displayedListing = _getFilteredAndSortedItems(
      _searchQuery.trim().toLowerCase(),
      _activePlaceholders,
      _pendingDeletedNames,
    );

    final localMedia = displayedListing.items
        .where((e) => !e.isDir && _isSupportedMedia(e.name))
        .map((e) => e.name)
        .toList();
    if (localMedia.isNotEmpty) {
      final resolvedPaths = localMedia.map(_joinPath).toList();
      await Navigator.push(
        context,
        _buildMediaViewerRoute(mediaFiles: resolvedPaths, initialIndex: 0),
      );
      if (mounted) {
        unawaited(_loadDirectoryContents(_currentDirPath));
        unawaited(_loadToolbarConfig());
      }
      return;
    }

    // The current folder has nothing to play under the active type filter, so
    // fall back to its subfolders -- and keep honoring that filter there
    // (e.g. with "Videos" selected, only videos are collected; images/audio
    // in subfolders are skipped), same rule as the local-folder branch above.
    // Snapshot the filter so changing it while a long scan is still running
    // can't make the result a mix of two filters.
    final scanFilter = _currentFilter;
    bool matchesScanFilter(String name) =>
        _isSupportedMedia(name) && matchesFilter(name, scanFilter);

    _mediaScanToken?.cancel();
    final token = CancellationToken();
    _mediaScanToken = token;
    setState(() => _mediaScanInProgress = true);
    _navNotifier.setLoading(true);
    _navNotifier.setStatus(context.l10n.scanningSubfoldersForMedia);
    try {
      final result = await ref
          .read(mediaScanServiceProvider)
          .scan(
            container: widget.container,
            startPath: _currentDirPath,
            token: token,
            showHiddenFiles: _toolbarConfig.showHiddenFiles,
            sortBy: sortBy,
            sortAscending: sortAscending,
            pinnedPaths: _pinnedPaths,
            isSupportedMedia: matchesScanFilter,
            onProgress: (foldersChecked) {
              if (!mounted) return;
              _navNotifier.setStatus(
                context.l10n.scanningSubfoldersForMediaProgress(foldersChecked),
              );
            },
          );
      if (!mounted) return;
      if (result.cancelled) {
        _setStatus(context.l10n.mediaScanCancelled);
        return;
      }
      if (result.mediaPaths.isNotEmpty) {
        _clearStatus();
        await Navigator.push(
          context,
          _buildMediaViewerRoute(
            mediaFiles: result.mediaPaths,
            initialIndex: 0,
          ),
        );
        if (mounted) {
          unawaited(_loadDirectoryContents(_currentDirPath));
          unawaited(_loadToolbarConfig());
        }
      } else if (result.limitReached) {
        _setStatus(context.l10n.mediaScanLimitReached, error: true);
      } else {
        _setStatus(context.l10n.noMediaFilesFoundRecursive, error: true);
      }
    } catch (e) {
      if (mounted) {
        _setStatus(context.l10n.failedToScanSubfolders('$e'), error: true);
      }
    } finally {
      if (mounted) {
        _navNotifier.setLoading(false);
        setState(() => _mediaScanInProgress = false);
      }
      if (identical(_mediaScanToken, token)) _mediaScanToken = null;
    }
  }

  void _handleItemLongPress(RawEntry entry) {
    _signalActivity();
    if (!isSelectionMode) {
      HapticFeedback.selectionClick();
      setSelectedItems({...selectedItems, entry});
      if (selectedFolderCount > 0) {
        fetchFolderSizes(widget.container, _currentDirPath);
      }
    } else if (!selectedItems.contains(entry)) {
      HapticFeedback.selectionClick();
      toggleSelectItem(entry);
    }
  }

  /// Lower-case extensions of Item Vault pseudo-files (passwords, secure
  /// notes, etc. -- see [VaultItemType]). Share never hands these out: not as
  /// loose files, and not inside a shared folder's zip either, which is why
  /// they're forwarded to the native side alongside the folder paths.
  static final List<String> _vaultItemExtensions = [
    for (final t in VaultItemType.values) t.name.toLowerCase(),
  ];

  /// Shares every real file and folder in the current selection with another
  /// app via the system share sheet, skipping vault-item pseudo-files
  /// (passwords, secure notes, etc. -- see [VaultItemType]) the same way
  /// [_openFileWithApp] does for a single file. Folders are shared too, each
  /// as one zip, in every kind of container. Unlike [_openFileWithApp], this
  /// silently drops just the non-shareable entries rather than aborting
  /// the whole action, so sharing five photos alongside one accidentally
  /// co-selected password entry still shares the five photos.
  Future<void> _shareSelected() async {
    final entries = _uniqueSelectedBrowserEntries
        .where((item) => !item.insideArchive)
        .toList();
    exitSelectionMode();

    final shareable = entries.where((item) {
      final e = item.entry;
      if (e.isDir) return true;
      final parts = e.name.split('.');
      final ext = parts.length > 1 ? parts.last.toLowerCase() : '';
      return !VaultItemType.values.any((t) => t.name.toLowerCase() == ext);
    }).toList();

    if (shareable.isEmpty) {
      if (mounted) {
        _setStatus(context.l10n.itemsCannotBeSharedMessage, error: true);
      }
      return;
    }
    final containers = shareable.map((item) => item.container.volId).toSet();
    if (containers.length != 1) {
      if (mounted) {
        _setStatus(context.l10n.couldNotShareFiles, error: true);
      }
      return;
    }
    final source = shareable.first.container;
    final paths = shareable
        .map((item) => fullPathOf(item.entry, item.currentDirPath))
        .toList();
    final directoryPaths = shareable
        .where((item) => item.entry.isDir)
        .map((item) => fullPathOf(item.entry, item.currentDirPath))
        .toList();

    _signalActivity();
    try {
      // Plain on-disk storage has no vault session/ContainerDocumentsProvider
      // to stream from -- VaultLocalShareApi exposes the real files directly
      // via its own FileProvider instead (see vault_local_share_api.dart).
      // A SAF tree is *not* that: it has no real path, so (unlike
      // _openFileWithApp, which keys on isLocalStorage) it goes through
      // VaultFileIoApi.shareFiles' SAF channel along with the vault containers.
      final ok = source.isRawLocal
          ? await ref
                .read(vaultLocalShareApiProvider)
                .shareLocalFiles(
                  shareable
                      .map(
                        (item) => p.join(
                          source.uri,
                          fullPathOf(item.entry, item.currentDirPath),
                        ),
                      )
                      .toList(),
                  directoryPaths: shareable
                      .where((item) => item.entry.isDir)
                      .map(
                        (item) => p.join(
                          source.uri,
                          fullPathOf(item.entry, item.currentDirPath),
                        ),
                      )
                      .toList(),
                )
          : await ref
                .read(vaultFileIoApiProvider)
                .shareFiles(
                  source,
                  paths,
                  directoryPaths: directoryPaths,
                  skipExtensions: _vaultItemExtensions,
                );
      if (!ok && mounted) {
        _setStatus(context.l10n.couldNotShareFiles, error: true);
      }
    } catch (_) {
      if (mounted) {
        _setStatus(context.l10n.couldNotShareFiles, error: true);
      }
    }
  }

  Future<void> _addVaultItem(VaultItemType type) async {
    if (_isReadOnly) {
      _setStatus(context.l10n.readOnlyContainerWarning, error: true);
      return;
    }
    _signalActivity();
    final createdPath = await Navigator.push<String?>(
      context,
      desktopPanelRoute<String?>(
        context,
        (_) => VaultItemEditScreen(
          container: widget.container,
          type: type,
          currentDirPath: _currentDirPath,
        ),
      ),
    );
    if (createdPath != null) {
      _opSvc.notifyVolumeContentChanged(widget.container.volId);
    }
  }

  // ── Cross-tab actions ─────────────────────────────────────────────────────

  /// A single selected folder (outside archives) can be opened in a new tab
  /// straight from the selection bar, so a long-press on a folder offers it
  /// too, not only the item's 3-dot sheet.
  _SelectedBrowserEntry? get _singleSelectedFolderForNewTab {
    if (!ref.read(appSettingsControllerProvider).settings.useBrowserTabs) {
      return null;
    }
    if (_selectedBrowserEntryCount != 1) {
      return null;
    }
    final selected = _selectedBrowserEntries;
    if (selected.length != 1 ||
        !selected.single.entry.isDir ||
        selected.single.insideArchive) {
      return null;
    }
    return selected.single;
  }

  /// The one selected folder, when "open in new window" is on offer. Unlike
  /// the new-tab variant this does not depend on the tabs setting: a window
  /// has tabs of its own.
  _SelectedBrowserEntry? get _singleSelectedFolderForNewWindow {
    if (!FileManagerEnvironment.instance.canOpenWindow) return null;
    if (_selectedBrowserEntryCount != 1) return null;
    final selected = _selectedBrowserEntries;
    if (selected.length != 1 ||
        !selected.single.entry.isDir ||
        selected.single.insideArchive) {
      return null;
    }
    return selected.single;
  }

  void _openFolderInNewWindow(MountedContainer container, String fullPath) {
    final opened = FileManagerEnvironment.instance.openWindow(
      container,
      initialPath: fullPath,
    );
    // No native window to be had: the folder still opens, in a tab.
    if (!opened) _openFolderInNewTab(container, fullPath);
  }

  void _openFolderInNewTab(
    MountedContainer container,
    String fullPath, {
    TabId? stateKey,
    RawEntry? selectedEntry,
  }) {
    if (!ref.read(appSettingsControllerProvider).settings.useBrowserTabs) {
      return;
    }
    // Side by side, "a new tab" is most useful next to the folder it came
    // from: it opens in the other pane instead of covering this one.
    final split = ref.read(browserTabsProvider(widget.workspaceConfig)).isSplit;
    final tabId = split
        ? _workspaceNotifier.openInOtherPane(container, initialPath: fullPath)
        : _workspaceNotifier.openTab(container, initialPath: fullPath);
    if (tabId == null) {
      _setStatus(
        context.l10n.browserTabLimitReached(kMaxBrowserTabs),
        error: true,
      );
    } else if (stateKey != null && selectedEntry != null) {
      ref
          .read(fileBrowserSelectionProvider(stateKey).notifier)
          .toggleSelectItem(selectedEntry);
    }
  }

  // _performCompress (the old "compress directly, no staging" path) lived
  // here and is now deleted: grepping the whole file for its name found
  // zero call sites, not even a tear-off. Compress now goes entirely
  // through the same stage-in-clipboard-then-paste flow as copy/move/
  // extract (see _compressSelected in directory_content_view_archive.dart,
  // and _paste's "Archive Create Paste" branch) -- this was the
  // pre-migration direct-compress
  // implementation that never got removed once that switch happened.
  // Found during the file-browser-screen decomposition (tech-debt audit,
  // Sept 2026) while mapping this cluster's call graph.

  Future<void> _encryptSelected() => _runQuickCrypto(CryptoDirection.encrypt);

  Future<void> _decryptSelected() => _runQuickCrypto(CryptoDirection.decrypt);

  Future<void> _runQuickCrypto(CryptoDirection direction) async {
    final files = _uniqueSelectedBrowserEntries.where((item) {
      if (item.insideArchive || item.entry.isDir) return false;
      final isEncrypted = isAppEncryptedFileName(item.entry.name);
      return direction == CryptoDirection.encrypt ? !isEncrypted : isEncrypted;
    }).toList();
    exitSelectionMode();
    if (files.isEmpty) return;

    final sources = files.map((item) {
      final source = item.container;
      final entry = item.entry;
      final relPath = fullPathOf(entry, item.currentDirPath);
      if (source.isLocalStorage) {
        final absPath = p.join(source.uri, relPath);
        return CryptoSourceItem.external(
          displayName: entry.name,
          externalUri: Uri.file(absPath).toString(),
        );
      } else {
        return CryptoSourceItem.vault(
          displayName: entry.name,
          container: source,
          relativePath: relPath,
        );
      }
    }).toList();

    final destinationIsLocal = widget.container.isLocalStorage;
    final folderLabel = _currentDirPath.isEmpty
        ? widget.container.displayName
        : '${widget.container.displayName} / ${_currentDirPath.split('/').last}';

    final destination = destinationIsLocal
        ? CryptoDestination.external(
            displayName: folderLabel,
            externalPath: _currentDirPath.isEmpty
                ? widget.container.uri
                : p.join(widget.container.uri, _currentDirPath),
          )
        : CryptoDestination.vault(
            displayName: folderLabel,
            container: widget.container,
            relativePath: _currentDirPath,
          );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SkinAreaScope(
          area: SkinArea.tools,
          child: SingleFileCryptoSheet(
            initialSources: sources,
            initialDestination: destination,
            initialDirection: direction,
            allowEditingSelection: false,
          ),
        ),
      ),
    );
    if (!mounted) return;
    await _loadDirectoryContents(_currentDirPath, refresh: true);
  }

  Future<void> _onGridAspectRatioChanged(GridAspectRatio ratio) async {
    try {
      if (_toolbarConfig.rememberPerFolderLayout) {
        // Per-folder memory is on: record this folder's own aspect ratio
        // only. The app-wide `gridAspectRatio` below is the fallback for
        // folders that have never been set explicitly -- moving it here too
        // would make every such folder silently pick up whatever ratio was
        // last chosen in this one, the same bleed-through bug this whole
        // per-folder feature exists to avoid.
        final key = FileManagerToolbarConfig.folderKey(
          widget.container.uri,
          _currentDirPath,
        );
        final updatedRatios = Map<String, String>.from(
          _toolbarConfig.folderGridAspectRatios,
        );
        updatedRatios[key] = ratio.toJson();
        setState(() {
          _toolbarConfig = _toolbarConfig.copyWith(
            folderGridAspectRatios: updatedRatios,
          );
        });
      } else {
        setState(() {
          _toolbarConfig = _toolbarConfig.copyWith(gridAspectRatio: ratio);
        });
      }
      await _toolbarSvc.save(_toolbarConfig);

      // Keep the toolbar settings provider in sync so external listeners also reflect this ratio.
      final effectiveToolbarUri = widget.container.isLocalStorage
          ? null
          : widget.container.uri;
      ref
          .read(
            fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
          )
          .applyImportedConfig(_toolbarConfig);
    } catch (e) {
      if (mounted) {
        _setStatus(context.l10n.failedToSaveSettings, error: true);
      }
    }
  }

  Future<void> _onLayoutModeChanged(BrowserLayoutMode mode) async {
    // Only an actual switch counts: re-picking the current mode (e.g. the
    // grid aspect-ratio submenu, which re-selects grid) must not wipe the
    // size the user just pinched to.
    final resetSize =
        _toolbarConfig.resetSizeOnLayoutChange && mode != _layoutMode;
    if (resetSize) {
      // Applied synchronously, before the mode switch, so the incoming view
      // is built straight at the default size rather than flashing the old
      // one -- and so any follow-up handler (e.g. the aspect-ratio change
      // fired right after this one) copies from the already-reset config.
      setState(() {
        _toolbarConfig = _toolbarConfig.withDefaultSizes();
      });
    }
    _navNotifier.setLayoutMode(mode);
    try {
      if (_toolbarConfig.rememberPerFolderLayout) {
        // Per-folder memory is on: record this folder's own choice only --
        // never touch the app-wide default here. That default is the
        // fallback for folders that have never been set explicitly, and
        // updating it on every in-folder change is exactly what made other,
        // untouched folders appear to silently switch views on their own.
        final key = FileManagerToolbarConfig.folderKey(
          widget.container.uri,
          _currentDirPath,
        );
        final updatedFolderModes = Map<String, String>.from(
          _toolbarConfig.folderLayoutModes,
        );
        updatedFolderModes[key] = mode.toJson();
        _toolbarConfig = _toolbarConfig.copyWith(
          folderLayoutModes: updatedFolderModes,
        );
        await _toolbarSvc.save(_toolbarConfig);

        final effectiveToolbarUri = widget.container.isLocalStorage
            ? null
            : widget.container.uri;
        ref
            .read(
              fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
            )
            .applyImportedConfig(_toolbarConfig);
      } else {
        // Per-folder memory is off: this is a single app-wide layout mode,
        // same as before this feature existed.
        final settings = await ref
            .read(appSettingsServiceProvider)
            .loadSettings();
        final updatedSettings = settings.copyWith(defaultLayoutMode: mode);
        await ref
            .read(appSettingsServiceProvider)
            .saveSettings(updatedSettings);
        _appSettings = updatedSettings;

        // The per-folder branch above already saved the reset sizes along
        // with its folder map; this branch otherwise never touches the
        // toolbar config, so persist them here.
        if (resetSize) {
          await _toolbarSvc.save(_toolbarConfig);
          final effectiveToolbarUri = widget.container.isLocalStorage
              ? null
              : widget.container.uri;
          ref
              .read(
                fileManagerToolbarSettingsProvider(
                  effectiveToolbarUri,
                ).notifier,
              )
              .applyImportedConfig(_toolbarConfig);
        }
      }
    } catch (e) {
      if (mounted) {
        _setStatus(context.l10n.failedToSaveSettings, error: true);
      }
    }
  }

  Future<void> _onSortChanged(SortBy field) async {
    setSort(field);
    try {
      if (_toolbarConfig.rememberPerFolderLayout) {
        // Per-folder memory is on: record this folder's own sort only --
        // see _onLayoutModeChanged for why the app-wide default must not
        // also move.
        final key = FileManagerToolbarConfig.folderKey(
          widget.container.uri,
          _currentDirPath,
        );
        final updatedFolderSorts = Map<String, String>.from(
          _toolbarConfig.folderSortModes,
        );
        updatedFolderSorts[key] = encodeFolderSortState(sortBy, sortAscending);
        _toolbarConfig = _toolbarConfig.copyWith(
          folderSortModes: updatedFolderSorts,
        );
        await _toolbarSvc.save(_toolbarConfig);

        final effectiveToolbarUri = widget.container.isLocalStorage
            ? null
            : widget.container.uri;
        ref
            .read(
              fileManagerToolbarSettingsProvider(effectiveToolbarUri).notifier,
            )
            .applyImportedConfig(_toolbarConfig);
      } else {
        // Per-folder memory is off: a single app-wide sort order, same as
        // before per-folder sort existed.
        final settings = await ref
            .read(appSettingsServiceProvider)
            .loadSettings();
        final updatedSettings = settings.copyWith(
          defaultFileSortBy: sortBy,
          defaultFileSortAscending: sortAscending,
        );
        await ref
            .read(appSettingsServiceProvider)
            .saveSettings(updatedSettings);
        _appSettings = updatedSettings;
      }
    } catch (e) {
      if (mounted) {
        _setStatus(context.l10n.failedToSaveSettings, error: true);
      }
    }
  }

  final BrowserListingCache _listingCache = BrowserListingCache();

  @override
  Widget build(BuildContext context) {
    // Every file/folder tile, and the bookmark bar, below this point reads the
    // user's chosen skin from here. Kept as a thin wrapper so the (very
    // large) screen body itself is untouched.
    final t0 = PerfTrace.begin();
    PerfTrace.count('ui.dir_view.build');
    final skinTokens = Theme.of(context).extension<AppSkinTokens>();
    final built = FileManagerSkinScope(
      skin: skinTokens == null
          ? _toolbarConfig.skin
          : skinTokens.fileManagerFollowsAppSkin
          ? skinTokens.fileManagerSkin
          : skinTokens.manualFileManagerSkin,
      child: InlineRenameScope(
        controller: _inlineRename,
        child: _buildBrowser(context),
      ),
    );
    PerfTrace.end('ui.dir_view.build_ms', t0, slowMs: 25);
    return built;
  }

  Widget _buildBrowser(BuildContext context) {
    final useBrowserTabs = ref.watch(
      appSettingsControllerProvider.select(
        (settings) => settings.settings.useBrowserTabs,
      ),
    );
    // This viewport's own selection. The active viewport also follows the other
    // tabs' selections, through the aggregate it watches further down (which
    // watches every tab's selection itself); no second subscription per tab is
    // needed for that.
    ref.watch(fileBrowserSelectionProvider(_stateKey));
    ref.watch(fileBrowserSortProvider(_stateKey));
    ref.watch(fileBrowserNavigationProvider(_stateKey));
    ref.watch(vaultSyncedFolderPathsProvider(widget.container));

    final category = _archiveContext == null
        ? FileCategory.fromFilterKey(_currentFilter)
        : null;
    if (category != null) {
      return CategoryContentView(
        key: ValueKey(
          'scoped_category_${widget.container.volId}_${category.storageKey}',
        ),
        tabId: widget.tabId,
        category: category,
        workspaceConfig: widget.workspaceConfig,
        primaryLocalContainer: widget.container.isLocalStorage
            ? widget.container
            : null,
        includeVaults: !widget.container.isLocalStorage,
        scopedContainer: widget.container,
        initialDirPath: _currentDirPath,
        resolveContainer: widget.resolveContainer,
        onScopedFilterChanged: _onFilterChosen,
        onShowInFolder: (_, path) => unawaited(_showCategoryItemInFolder(path)),
      );
    }

    final effectiveToolbarUri = widget.container.isLocalStorage
        ? null
        : widget.container.uri;
    ref.listen<FileManagerToolbarSettingsState>(
      fileManagerToolbarSettingsProvider(effectiveToolbarUri),
      (previous, next) {
        if (next.loading) return;
        if (previous?.config != next.config) {
          _toolbarConfig = next.config;
          _toolbarConfigReady = true;
          _applyResolvedThumbnails(next.config);
          if (_isVisibleTab) setState(() {});
          if (previous != null &&
              previous.config.rememberPerFolderLayout !=
                  next.config.rememberPerFolderLayout) {
            Future.microtask(
              () => _reapplyFolderViewDefaults(layout: true, sort: true),
            );
          }
        }
        if (previous?.thumbnailOverridesRevision !=
            next.thumbnailOverridesRevision) {
          if (_isVisibleTab) {
            _loadToolbarConfig();
          } else {
            _navNotifier.markNeedsRefresh();
          }
        }
      },
    );
    // `_appSettings` is read when the view loads; follow later changes (the
    // Settings window edits them while this view stays open).
    ref.listen<AppSettings>(
      appSettingsControllerProvider.select((state) => state.settings),
      (previous, next) {
        if (previous == null) return;
        _appSettings = next;
        final layoutChanged =
            previous.defaultLayoutMode != next.defaultLayoutMode;
        final sortChanged =
            previous.defaultFileSortBy != next.defaultFileSortBy ||
            previous.defaultFileSortAscending != next.defaultFileSortAscending;
        if (layoutChanged || sortChanged) {
          Future.microtask(
            () => _reapplyFolderViewDefaults(
              layout: layoutChanged,
              sort: sortChanged,
            ),
          );
        }
        if (_isVisibleTab) setState(() {});
      },
    );
    ref.listen<SyncStatus>(syncStatusProvider, (previous, next) {
      if (previous?.running == true &&
          !next.running &&
          next.lastCompletedReport?.didWork == true) {
        if (_isVisibleTab) {
          _loadDirectoryContents(_currentDirPath, refresh: true);
        } else {
          _navNotifier.markNeedsRefresh();
        }
      }
    });
    // The hosting shell closes a vault's tabs when it locks, detaches, or its
    // external storage disappears, and leaves the route once none remain.
    if (_isContainerLocked) {
      return const ColoredBox(color: Colors.black, child: SizedBox.expand());
    }
    final query = _searchQuery.trim().toLowerCase();
    final placeholders = _opSvc.getActivePlaceholders(
      widget.container.volId,
      _currentDirPath,
    );
    final pendingDeletedNames = _opSvc.getPendingDeletedNames(
      widget.container.volId,
      _currentDirPath,
    );
    final itemResult = _getFilteredAndSortedItems(
      query,
      placeholders,
      pendingDeletedNames,
    );
    final filteredItems = itemResult.items;
    final dirCount = itemResult.dirCount;
    final fileCount = itemResult.fileCount;

    final previewDirPath = _backGesturePreviewDirPath ?? _currentDirPath;
    final previewArchiveRootPath = _archiveRootPathForSearch;
    final previewInsideArchive =
        previewArchiveRootPath != null &&
        (previewDirPath == previewArchiveRootPath ||
            previewDirPath.startsWith('$previewArchiveRootPath/'));
    final previewArchiveContext = previewInsideArchive ? _archiveContext : null;
    // The folder being swiped back to is shown in the sort it will be landed in
    // (see [_navigateUp]), not the sort of the folder being left, which may
    // have been changed since.
    final previewSort = _backGesturePreviewDirPath != null
        ? _getSortStateForFolder(previewDirPath)
        : (sortBy: sortBy, sortAscending: sortAscending);
    final sortedPreviewItems = _getSortedBackPreviewItems(
      _backGesturePreviewItems,
      previewDirPath,
      previewSort,
    );
    // The desktop layout (toolbar row, breadcrumb row, preview pane) is the
    // same with or without tabs; tabs only add the strip above it.
    final desktopFileManager = PlatformFeatures.isDesktop;
    // The breadcrumb row carries its own search box here, so the bottom
    // search bar (and the room it reserves) is not needed.
    final desktopInlineSearch =
        desktopFileManager &&
        _toolbarConfig.showBreadcrumbBar &&
        !_toolbarConfig.autoHideBreadcrumbBar;
    _desktopInlineSearch = desktopInlineSearch;
    final bottomSearchBarShown = _searchActive && !desktopInlineSearch;
    // One value for every pane and tab of a window, so folding the preview
    // away stays folded when the tab changes. Each window keeps its own: the
    // setting is only what a window starts with (and what is restored after a
    // restart), which is the last choice made in any window.
    final sharedPreviewPaneCollapsed = ref.watch(
      appSettingsControllerProvider.select(
        (settings) => settings.settings.desktopPreviewPaneCollapsed,
      ),
    );
    final windowId = View.maybeOf(context)?.viewId;
    final windowPreviewPaneCollapsed = windowId == null
        ? null
        : ref.watch(
            previewPaneCollapsedByWindowProvider.select(
              (byWindow) => byWindow[windowId],
            ),
          );
    if (windowId != null && windowPreviewPaneCollapsed == null) {
      // Pin the starting value to this window so a later change in another
      // window does not carry over. Done after the frame: a provider cannot
      // change while the tree is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(previewPaneCollapsedByWindowProvider.notifier)
            .seed(windowId, sharedPreviewPaneCollapsed);
      });
    }
    final windowPreviewCollapsed =
        windowPreviewPaneCollapsed ?? sharedPreviewPaneCollapsed;
    final previewPaneCollapsed = widget.isDualPane
        ? (_dualPanePreviewCollapsed ?? windowPreviewCollapsed)
        : windowPreviewCollapsed;
    final isLandscape = context.screen.useLandscapeLayout;
    // True while another viewport owns a drag: this one is then only a drop
    // target. Selecting this watch by tab keeps the source viewport (and any
    // idle one) from rebuilding when a drag starts or ends.
    final dragLocked = ref.watch(
      browserDragSessionProvider.select(
        (session) => session.isLockedFor(widget.tabId),
      ),
    );
    if (_pendingRevealNames.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _applyPendingReveal(),
      );
    }
    final useFab =
        !desktopFileManager && _toolbarConfig.useFabForToolbar;
    final showActionBar =
        (!_searchActive || desktopFileManager) &&
        (!useFab || desktopFileManager) &&
        !_musicOwnsToolbar;
    final workspace = widget.workspaceConfig;
    final appBarNavigation = _nav;
    final appBarSearch = _search;
    final appBarPathStack = List<PathSegment>.unmodifiable(
      appBarNavigation.pathStack,
    );
    final appBarForwardStack = List<PathSegment>.unmodifiable(
      appBarNavigation.forwardStack,
    );
    final appBarCurrentDirPath = appBarNavigation.currentDirPath;
    final appBarCurrentFilter = appBarNavigation.currentFilter;
    final appBarFreeSpace = appBarNavigation.freeSpace;
    final appBarArchiveContext = appBarNavigation.archiveContext;
    final appBarAtRoot = appBarNavigation.atRoot;
    final appBarSearchActive = appBarSearch.active;
    final appBarToolbarConfig = _shownToolbarConfig;
    final appBarCurrentItems = List<RawEntry>.unmodifiable(_currentItems);
    final appBarLayoutMode = appBarNavigation.layoutMode;
    final appBarSort = ref.read(fileBrowserSortProvider(_stateKey));
    final appBarSearchNotifier = _searchNotifier;
    final appBarNavigationNotifier = _navNotifier;
    final appBarMountedDocProviderFolders = _mountedDocProviderFolders;
    final appBarPinnedPaths = _pinnedPaths;
    final appBarBookmarkPaths = _bookmarkPaths;
    final appBarSettingsService = ref.read(appSettingsServiceProvider);
    final appBarSingleSelectedFolderForNewTab = _singleSelectedFolderForNewTab;
    final appBarSingleSelectedFolderForNewWindow =
        _singleSelectedFolderForNewWindow;

    final localSelection = ref.read(fileBrowserSelectionProvider(_stateKey));
    final localSelectionIsNonEmpty = localSelection.items.isNotEmpty;
    final localSelectionStats = localSelection.summaryStats;
    final listedFolderBytes = _currentItems.fold<int>(
      0,
      (total, item) => total + (item.isDir ? 0 : item.sizeBytes),
    );
    final currentFolderStatsLoading =
        _archiveContext == null &&
        (_folderStatsPath != _currentDirPath || _folderStatsLoading);
    final currentFolderTotalBytes =
        _folderStatsPath == _currentDirPath && _archiveContext == null
        ? _folderTotalBytes ?? listedFolderBytes
        : listedFolderBytes;
    final aggregateSelection = _isActiveTab
        ? ref.watch(aggregatedTabsSelectionProvider(workspace))
        : localSelectionIsNonEmpty
        ? ref.read(aggregatedTabsSelectionProvider(workspace))
        : null;

    final selectedTabs =
        <
          ({
            TabId tabId,
            MountedContainer container,
            String currentDirPath,
            bool insideArchive,
            Set<RawEntry> items,
          })
        >[];

    for (final tab in _workspaceTabs) {
      if (tab.isDashboard || tab.isTool) continue;
      final container = tab.container;
      if (container == null) continue;
      final items = aggregateSelection != null
          ? (aggregateSelection.itemsByTab[tab.tabId] ?? const <RawEntry>{})
          : ref.read(fileBrowserSelectionProvider(tab.tabId)).items;
      if (items.isEmpty) continue;
      final nav = ref.read(fileBrowserNavigationProvider(tab.tabId));
      selectedTabs.add((
        tabId: tab.tabId,
        container: container,
        currentDirPath: nav.currentDirPath,
        insideArchive: nav.archiveContext != null,
        items: items,
      ));
    }

    if (PerfTrace.enabled) {
      // Read MediaQuery without subscribing to aspects (like viewInsets) that
      // _buildBrowser does not otherwise watch when search is closed.
      final mqData = context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
      final mq = mqData == null
          ? (Size.zero, EdgeInsets.zero, EdgeInsets.zero, Orientation.portrait)
          : (
              mqData.size,
              mqData.padding,
              mqData.viewInsets,
              mqData.orientation,
            );
      // Compare colorScheme identity rather than ThemeData (ThemeData.localize
      // allocates a fresh wrapper on every Theme.of call).
      final themeScheme = Theme.of(context).colorScheme;
      final sortState = ref.read(fileBrowserSortProvider(_stateKey));
      final navChanged = !identical(_dbgLastNav, appBarNavigation);
      final selChanged = !identical(_dbgLastSel, localSelection);
      final aggSelChanged = _dbgLastAggSel != aggregateSelection;
      final sortChanged = !identical(_dbgLastSort, sortState);
      final searchChanged = !identical(_dbgLastSearch, appBarSearch);
      final toolbarChanged = !identical(_dbgLastToolbar, _toolbarConfig);
      final itemsChanged = !identical(_dbgLastItems, _currentItems);
      final dragChanged = _dbgLastDragLocked != dragLocked;
      final mqChanged = _dbgLastMq != mq;
      final themeChanged = !identical(_dbgLastTheme, themeScheme);

      if (navChanged) PerfTrace.count('ui.dir_view.why.nav');
      if (selChanged) PerfTrace.count('ui.dir_view.why.sel');
      if (aggSelChanged) PerfTrace.count('ui.dir_view.why.agg_sel');
      if (sortChanged) PerfTrace.count('ui.dir_view.why.sort');
      if (searchChanged) PerfTrace.count('ui.dir_view.why.search');
      if (toolbarChanged) PerfTrace.count('ui.dir_view.why.toolbar');
      if (itemsChanged) PerfTrace.count('ui.dir_view.why.items');
      if (dragChanged) PerfTrace.count('ui.dir_view.why.drag');
      if (mqChanged) {
        PerfTrace.count('ui.dir_view.why.mq');
        final prevMq = _dbgLastMq;
        if (prevMq != null) {
          if (prevMq.$1 != mq.$1) PerfTrace.count('ui.dir_view.why.mq.size');
          if (prevMq.$2 != mq.$2) PerfTrace.count('ui.dir_view.why.mq.pad');
          if (prevMq.$3 != mq.$3) PerfTrace.count('ui.dir_view.why.mq.insets');
          if (prevMq.$4 != mq.$4) PerfTrace.count('ui.dir_view.why.mq.orient');
        }
      }
      if (themeChanged) PerfTrace.count('ui.dir_view.why.theme');
      if (!navChanged &&
          !selChanged &&
          !aggSelChanged &&
          !sortChanged &&
          !searchChanged &&
          !toolbarChanged &&
          !dragChanged &&
          !mqChanged &&
          !themeChanged) {
        PerfTrace.count('ui.dir_view.why.other_or_parent');
      }

      _dbgLastNav = appBarNavigation;
      _dbgLastSel = localSelection;
      _dbgLastAggSel = aggregateSelection;
      _dbgLastSort = sortState;
      _dbgLastSearch = appBarSearch;
      _dbgLastToolbar = _toolbarConfig;
      _dbgLastItems = _currentItems;
      _dbgLastDragLocked = dragLocked;
      _dbgLastMq = mq;
      _dbgLastTheme = themeScheme;
    }

    final hasAnySelection =
        aggregateSelection?.hasSelection ?? selectedTabs.isNotEmpty;
    final selectionBarVisible = _isActiveTab && hasAnySelection;
    final selectionInBottomBar =
        selectionBarVisible && _toolbarConfig.bottomSelectionBar;
    final selectionInTopBar =
        hasAnySelection && !_toolbarConfig.bottomSelectionBar;

    final appBarSelectionCount =
        aggregateSelection?.count ??
        selectedTabs.fold<int>(0, (sum, t) => sum + t.items.length);
    final appBarSelectionHasReadOnlySource = selectedTabs.any(
      (t) => t.container.readOnly,
    );
    final appBarSelectedTotalBytes =
        aggregateSelection?.bytes ??
        (hasAnySelection ? _allSelectedTotalBytes : 0);
    final appBarHasPendingFolderSizes =
        aggregateSelection?.hasPendingFolderSizes ??
        (hasAnySelection ? _anySelectedFolderSizePending : false);

    final allSelectionInOneTab =
        selectedTabs.length == 1 && selectedTabs.first.tabId == _stateKey;
    final allSelectionOutsideArchives = selectedTabs.every(
      (t) => !t.insideArchive,
    );
    final selectedInOneContainer =
        selectedTabs.map((t) => t.container.volId).toSet().length == 1;
    final singleSelectionInCurrentTab =
        allSelectionInOneTab &&
        selectedTabs.first.items.length == 1 &&
        !selectedTabs.first.insideArchive;
    final hideVaultOnlyActionsForSelection = selectedTabs.isEmpty
        ? widget.container.isLocalStorage
        : selectedTabs.every((t) => t.container.isLocalStorage);
    final bool desktopCanPaste =
        desktopFileManager &&
        (ref.watch(
              crossContainerClipboardProvider.select((clip) => clip.hasItems),
            ) ||
            _hasOsClipboardContent) &&
        !_isReadOnly;
    final canExtractCurrentSelection =
        allSelectionInOneTab &&
        (selectedTabs.first.insideArchive ||
            selectedTabs.first.items.length == 1);

    final Set<RawEntry> selectedForBarSet;
    if (!hasAnySelection) {
      selectedForBarSet = const <RawEntry>{};
    } else if (allSelectionInOneTab) {
      selectedForBarSet = selectedTabs.first.items;
    } else {
      selectedForBarSet = {for (final t in selectedTabs) ...t.items};
    }

    final appBarPinsByVolId = <int, Set<String>>{};
    final appBarBookmarksByVolId = <int, List<String>>{};
    for (final t in selectedTabs) {
      appBarPinsByVolId.putIfAbsent(
        t.container.volId,
        () => ref
            .read(fileBrowserPinsBookmarksProvider(t.container.volId))
            .pinnedPaths,
      );
      appBarBookmarksByVolId.putIfAbsent(
        t.container.volId,
        () => ref
            .read(fileBrowserPinsBookmarksProvider(t.container.volId))
            .bookmarkPaths,
      );
    }

    final hasAnyPins =
        _pinnedPaths.isNotEmpty ||
        appBarPinsByVolId.values.any((s) => s.isNotEmpty);
    final hasAnyBookmarks =
        _bookmarkPaths.isNotEmpty ||
        appBarBookmarksByVolId.values.any((l) => l.isNotEmpty);
    final currentBookmarksSet = _bookmarkPaths.isNotEmpty
        ? _bookmarkPaths.toSet()
        : const <String>{};

    bool appBarIsFolderMounted(RawEntry entry) => isFolderMounted(
      entry,
      appBarCurrentDirPath,
      appBarMountedDocProviderFolders,
    );

    bool appBarIsPinned(RawEntry entry) {
      if (!hasAnyPins) return false;
      if (allSelectionInOneTab || selectedTabs.isEmpty) {
        return _pinnedPaths.contains(fullPathOf(entry, appBarCurrentDirPath));
      }
      for (final t in selectedTabs) {
        if (t.items.contains(entry)) {
          final paths = appBarPinsByVolId[t.container.volId];
          return paths != null &&
              paths.contains(fullPathOf(entry, t.currentDirPath));
        }
      }
      return false;
    }

    bool appBarIsBookmarked(RawEntry entry) {
      if (!hasAnyBookmarks) return false;
      if (allSelectionInOneTab || selectedTabs.isEmpty) {
        return currentBookmarksSet.contains(
          fullPathOf(entry, appBarCurrentDirPath),
        );
      }
      for (final t in selectedTabs) {
        if (t.items.contains(entry)) {
          final paths = appBarBookmarksByVolId[t.container.volId];
          return paths != null &&
              paths.contains(fullPathOf(entry, t.currentDirPath));
        }
      }
      return false;
    }

    final actionBuilders = _buildActionBuilders(
      searchActive: appBarSearchActive,
      isReadOnly: widget.container.readOnly,
      hasArchiveContext: appBarArchiveContext != null,
      currentDirPath: appBarCurrentDirPath,
      currentItems: appBarCurrentItems,
      layoutMode: appBarLayoutMode,
      currentFilter: appBarCurrentFilter,
      toolbarConfig: appBarToolbarConfig,
      searchNotifier: appBarSearchNotifier,
      navigationNotifier: appBarNavigationNotifier,
      sortBy: appBarSort.sortBy,
      sortAscending: appBarSort.sortAscending,
    );
    final actionMenuEntries = _buildActionMenuEntries(
      searchActive: appBarSearchActive,
      searchNotifier: appBarSearchNotifier,
      sortBy: appBarSort.sortBy,
      sortAscending: appBarSort.sortAscending,
      currentFilter: appBarCurrentFilter,
      layoutMode: appBarLayoutMode,
      toolbarConfig: appBarToolbarConfig,
      currentDirPath: appBarCurrentDirPath,
      currentItems: appBarCurrentItems,
    );
    final isFiltered = query.isNotEmpty || _currentFilter != null;
    final showBookmarkBar =
        _toolbarConfig.showBookmarkBar && _bookmarkPaths.isNotEmpty;
    final hasBookmarkBarViewportSlot = !isLandscape && !selectionInBottomBar;
    final showBookmarkBarInViewport =
        hasBookmarkBarViewportSlot && showBookmarkBar;

    Widget buildHorizontalBookmarkBar() => BookmarkBar(
      bookmarks: _bookmarks,
      axis: Axis.horizontal,
      onTapItem: (bookmark) => unawaited(_openBookmark(bookmark)),
      onRemoveBookmark: (bookmark) => _pinsBookmarksNotifier.removeBookmark(
        widget.container,
        bookmark.path,
      ),
    );

    final hasBottomNavBar =
        !desktopFileManager && !isLandscape && showActionBar;
    final bottomSystemInset = hasBottomNavBar
        ? 0.0
        : MediaQuery.paddingOf(context).bottom;
    final baseBottomOffset =
        16.0 + (!isLandscape && showBookmarkBar ? 0.0 : bottomSystemInset);

    // The desktop toolbar has its own paste button.
    final bool hasClipboardFab =
        !desktopFileManager &&
        _isActiveTab &&
        !selectionBarVisible &&
        !_searchActive &&
        ref.watch(
          crossContainerClipboardProvider.select((clip) => clip.hasItems),
        );
    final bool hasFabToolbar =
        useFab && !_searchActive && _visibleActions.isNotEmpty;

    double fabClearance = 0.0;
    if (hasClipboardFab && hasFabToolbar) {
      fabClearance =
          132.0; // Two stacked FABs (56 + 12 + 56 = 124) + 8dp clearance
    } else if (hasClipboardFab || hasFabToolbar) {
      fabClearance = 64.0; // Single FAB (56) + 8dp clearance
    }
    final hasFloatingActions = hasClipboardFab || hasFabToolbar;
    // BottomSearchBar floats over the list and lifts itself by the keyboard's
    // inset (plus the system inset above), so the list has to clear that same
    // height. Without it the bar sits on top of the last results while the
    // keyboard is up, and they cannot be scrolled out from under it.
    // The keyboard insets subscription is kept in the descendant DragTarget
    // builder below so animating the keyboard does not rebuild the entire
    // directory view and its app bar / toolbar controls on every frame.
    final baseBottomContentClearance =
        bottomSystemInset +
        (hasFloatingActions ? 16.0 + fabClearance : 0.0) +
        (showBookmarkBarInViewport ? 48.0 : 0.0) +
        (bottomSearchBarShown ? 64.0 : 0.0);

    final double bannerBottomOffset = bottomSearchBarShown
        ? 0.0
        : (baseBottomOffset + fabClearance);

    PreferredSizeWidget buildAppBar(
      BuildContext appBarContext, {
      required bool selectionMode,
    }) {
      return buildBrowserAppBar(
        appBarContext,
        appSettingsService: appBarSettingsService,
        container: widget.container,
        pathStack: appBarPathStack,
        onJumpTo: _jumpTo,
        forwardStack: appBarForwardStack,
        onForwardTo: _navigateForward,
        filteredItems: filteredItems,
        dirCount: dirCount,
        fileCount: fileCount,
        isSelectionMode: selectionMode,
        selectedItems: selectionMode ? selectedForBarSet : const {},
        selectedCountOverride: selectionMode
            ? aggregateSelection?.count ?? appBarSelectionCount
            : null,
        singleSelectionInCurrentTab: singleSelectionInCurrentTab,
        allowRenameAction:
            allSelectionInOneTab &&
            allSelectionOutsideArchives &&
            !appBarSelectionHasReadOnlySource,
        allowShareAction: selectedInOneContainer && allSelectionOutsideArchives,
        allowCompressAction:
            selectedInOneContainer && allSelectionOutsideArchives,
        allowExportAction:
            selectedInOneContainer && allSelectionOutsideArchives,
        allowExtractAction: canExtractCurrentSelection,
        allowPinBookmarkActions: allSelectionOutsideArchives,
        hideVaultOnlyActionsOverride: hideVaultOnlyActionsForSelection,
        isReadOnly: selectionMode
            ? appBarSelectionHasReadOnlySource
            : widget.container.readOnly,
        searchActive: appBarSearchActive,
        currentDirPath: appBarCurrentDirPath,
        currentFilter: appBarCurrentFilter,
        freeSpace: appBarFreeSpace,
        selectedTotalBytes: selectionMode
            ? aggregateSelection?.bytes ?? appBarSelectedTotalBytes
            : 0,
        hasPendingFolderSizes: selectionMode
            ? aggregateSelection?.hasPendingFolderSizes ??
                  appBarHasPendingFolderSizes
            : false,
         toolbarConfig: useFab
            ? appBarToolbarConfig.copyWith(
                hidden: FileManagerAction.values.toSet(),
              )
            : (desktopFileManager && desktopInlineSearch)
            ? appBarToolbarConfig.copyWith(
                hidden: {
                  ...appBarToolbarConfig.hidden,
                  FileManagerAction.search,
                },
              )
            : appBarToolbarConfig,
       selectionToolbarHeight: desktopFileManager ? 40 : kToolbarHeight,
        desktopCompactSelection: desktopFileManager && selectionMode,
        pasteAction: desktopFileManager && selectionMode
            ? _buildPasteToolbarButton()
            : null,
        pasteMenuBuilder: desktopFileManager && selectionMode
            ? (menuCtx) => MenuItemButton(
                leadingIcon: const Icon(Icons.content_paste_rounded),
                onPressed: desktopCanPaste ? () => unawaited(_paste()) : null,
                child: Text(menuCtx.l10n.paste),
              )
            : null,
        pasteActive: desktopFileManager && selectionMode && desktopCanPaste,
        selectionActive: selectionBarVisible,
        actionBuilders: actionBuilders,
        actionMenuEntries: actionMenuEntries,
        actionsRebuildOn: _music,
        isFolderMounted: appBarIsFolderMounted,
        isPinned: appBarIsPinned,
        isBookmark: appBarIsBookmarked,
        hasAnyPins: hasAnyPins,
        hasAnyBookmarks: hasAnyBookmarks,
        isInsideArchive: selectionMode
            ? (!allSelectionOutsideArchives)
            : appBarArchiveContext != null,
        onExitSelectionMode: exitSelectionMode,
        onSelectAll: () {
          final target = filteredItems.toSet();
          if (selectedItems.length == target.length &&
              selectedItems.isNotEmpty &&
              selectedItems.length == filteredItems.length) {
            return;
          }
          setSelectedItems(target);
        },
        onCopy: () => _initClipboard(cut: false),
        onCut: () => _initClipboard(cut: true),
        onCopyPath: (entry) => unawaited(_copyItemPath(entry)),
        onGoToLocation: () {
          final selected = selectedItems;
          if (selected.length == 1) {
            unawaited(_goToItemLocation(selected.first));
          }
        },
        onOpenInNewTab: appBarSingleSelectedFolderForNewTab == null
            ? null
            : () {
                final selected = appBarSingleSelectedFolderForNewTab;
                _openFolderInNewTab(
                  selected.container,
                  fullPathOf(selected.entry, selected.currentDirPath),
                  stateKey: selected.stateKey,
                  selectedEntry: selected.entry,
                );
              },
        onOpenInNewWindow: appBarSingleSelectedFolderForNewWindow == null
            ? null
            : () {
                final selected = appBarSingleSelectedFolderForNewWindow;
                _openFolderInNewWindow(
                  selected.container,
                  fullPathOf(selected.entry, selected.currentDirPath),
                );
              },
        onExport: _exportSelectedToStorage,
        onCompressSelected: _compressSelected,
        onExtractSelectedArchive: _extractSelectedArchive,
        onDelete: _batchDelete,
        onShare: _shareSelected,
        onEncryptSelected: _encryptSelected,
        onDecryptSelected: _decryptSelected,
        onTogglePin: _togglePinSelected,
        onToggleBookmark: _toggleBookmarkSelected,
        onDirectoryReload: _loadDirectoryContents,
        onRenameSingle: desktopFileManager ? _startRename : null,
        onSetStatus: (msg, {required bool error}) =>
            _setStatus(msg, error: error),
        onShowOpenWithDialog: _showOpenWithDialog,
        onShowFolderDocumentProviderSheet: _showFolderDocumentProviderSheet,
        onToggleFolderDocumentProvider: _toggleFolderDocumentProvider,
        onSyncSettings: _showSyncSettings,
        onEditMetadata: _archiveContext != null ? null : _editMetadata,
        onSyncRoot: _showRootSyncSettings,
        onEditImage: _editImage,
        onEditVideo: _editVideo,
        onEditAudio: _editAudio,
        onSettingsClosed: _loadToolbarConfig,
        isFiltered: isFiltered,
        onPaste: widget.container.readOnly ? null : _paste,
        onNavigateUp: appBarAtRoot ? null : _navigateUp,
        onBackAtRoot: !useBrowserTabs ? _handleBackAtRoot : null,
        showBackButton: widget.showBackButton,
        wrapTitle: widget.wrapAppBarTitle,
        onOpenStorageSwitcher: widget.onOpenStorageSwitcher,
      );
    }

    // App-bar factories are handed to the chrome hub. Recreating the closure on
    // every directory build makes its ValueListenable rebuild the AppBar for
    // unrelated viewport work (scrolling, thumbnails, banners), which appears
    // as a toolbar flash. Keep one factory per visible app-bar state and have
    // it delegate to the latest snapshot captured by this mounted view.
    final appBarEntriesSignature = identityHashCode(filteredItems);
    final selectedEntriesSignature = Object.hash(
      appBarSelectionCount,
      allSelectionInOneTab,
      allSelectionOutsideArchives,
      appBarSelectedTotalBytes,
      appBarHasPendingFolderSizes,
      singleSelectionInCurrentTab ? selectedTabs.first.items.first : null,
    );
    final appBarPathSignature = Object.hash(
      Object.hashAll(
        appBarPathStack.map(
          (segment) => Object.hash(
            segment.label,
            segment.fatPath,
            segment.isArchiveRoot,
          ),
        ),
      ),
      Object.hashAll(
        appBarForwardStack.map(
          (segment) => Object.hash(
            segment.label,
            segment.fatPath,
            segment.isArchiveRoot,
          ),
        ),
      ),
    );
    final appBarSignature = Object.hash(
      Object.hash(
        widget.container.volId,
        widget.container.displayName,
        widget.container.uri,
        appBarPathSignature,
        appBarCurrentDirPath,
        appBarCurrentFilter,
        appBarFreeSpace,
        appBarSearchActive,
        dirCount,
        fileCount,
        isFiltered,
        appBarEntriesSignature,
        appBarLayoutMode,
        appBarSort.sortBy,
        appBarSort.sortAscending,
      ),
      Object.hash(
        appBarArchiveContext == null,
        appBarToolbarConfig.showStatsBar,
        appBarToolbarConfig.useFabForToolbar,
        Object.hashAll(appBarToolbarConfig.visible),
        Object.hashAll(appBarToolbarConfig.hidden),
        Object.hashAll(appBarToolbarConfig.itemActionsOrder),
        Object.hashAll(
          appBarToolbarConfig.hiddenItemActions
              .map((action) => action.index)
              .toList()
            ..sort(),
        ),
        Object.hashAll(
          appBarToolbarConfig.quickItemActions
              .map((action) => action.index)
              .toList()
            ..sort(),
        ),
        Object.hashAll(appBarMountedDocProviderFolders),
        Object.hashAll(appBarPinnedPaths.toList()..sort()),
        Object.hashAll(appBarBookmarkPaths),
        selectedEntriesSignature,
        aggregateSelection?.count,
        aggregateSelection?.bytes,
        aggregateSelection?.hasPendingFolderSizes,
        selectionInTopBar,
        useBrowserTabs,
      ),
    );
    _latestAppBarBuilder = buildAppBar;
    final regularAppBarFactory = _appBarFactoryFor(
      signature: appBarSignature,
      selectionMode: false,
    );
    final selectionAppBarFactory = _appBarFactoryFor(
      signature: Object.hash(appBarSignature, true),
      selectionMode: true,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chrome.setAppBar(widget.tabId, regularAppBarFactory);
    });
    if (_isActiveTab || localSelectionIsNonEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            (!_isActiveTab &&
                ref
                    .read(fileBrowserSelectionProvider(_stateKey))
                    .items
                    .isEmpty)) {
          return;
        }
        _chrome.setSelectionAppBar(
          widget.tabId,
          !hasAnySelection || _toolbarConfig.bottomSelectionBar
              ? null
              : selectionAppBarFactory,
        );
      });
    }

    // Only the focused tab has a say in back. It vetoes the system unless the
    // policy says there is nothing left for the browser to do (decoy at its
    // root) and the exit has been armed by a first back press. Hidden tabs
    // never veto, so Home can hand back to the app shell, which asks for a
    // second back before exiting.
    final bool isActiveTab = _isActiveTab;
    final bool canPop =
        !isActiveTab ||
        (!OpenDrawerBackGuard.hasOpenDrawer &&
            _resolveBack() == BrowserBackAction.leave &&
            _exitArmed);
    final systemOverlayStyle = AppSystemUI.forTheme(Theme.of(context));
    final Widget? browserBottomBar =
        (!desktopFileManager && !isLandscape && showActionBar)
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FileManagerActionBar(
                axis: Axis.horizontal,
                actions: _visibleActions,
                builders: actionBuilders,
              ),
            ],
          )
        : null;
    final selectionBottomBar = !desktopFileManager && selectionInBottomBar
        // The shell's bottom slot sits at the screen's edge, under the
        // keyboard. Lifting the bar by the keyboard's height keeps the
        // selection actions visible and tappable while a search is still open
        // (selecting a result with the keyboard up). Read from the slot's own
        // context: that is where the keyboard inset is still intact.
        ? Builder(
            builder: (slotContext) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(slotContext).bottom,
              ),
              child: Material(
                color: Theme.of(slotContext).colorScheme.surfaceContainer,
                elevation: 0,
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: kToolbarHeight,
                    child: MediaQuery.removePadding(
                      context: slotContext,
                      removeTop: true,
                      removeBottom: true,
                      child: buildAppBar(slotContext, selectionMode: true),
                    ),
                  ),
                ),
              ),
            ),
          )
        : null;
    final Widget? musicModeBottomBar = _music.expectedEnabled
        ? MusicModeBar(
            entry: _music,
            hub: ref.read(musicLibraryProvider).hub,
            showMenu: false,
            onToggleMode: () =>
                unawaited(toggleMusicMode(context, ref, _music)),
            onEditFolders: () =>
                unawaited(editMusicFolders(context, ref, _music)),
          )
        : null;
    final Widget? embeddedBottomBar =
        selectionBottomBar ?? musicModeBottomBar ?? browserBottomBar;
    if (_isActiveTab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isActiveTab) return;
        // The hub gets a slot that never changes; the bar itself is swapped
        // inside it. Publishing the freshly built bar widget made the tab
        // shell rebuild every tab, this screen included, on every frame.
        _chrome.setBottomBar(
          widget.tabId,
          _bottomBarSlot.publish(embeddedBottomBar),
        );
      });
    }

    final currentItemsSignature = _floatingActionItemsSignature();
    final floatingActionSignature = Object.hash(
      _toolbarConfigReady,
      _toolbarConfig,
      useFab,
      hasClipboardFab,
      selectionBarVisible,
      _searchActive,
      _currentDirPath,
      _currentFilter,
      _archiveContext?.hashCode,
      _layoutMode,
      sortBy,
      sortAscending,
      Object.hashAll(_visibleActions),
      currentItemsSignature,
      showBookmarkBarInViewport,
      widget.container.readOnly,
    );
    if (_lastBuiltFloatingActionSignature != floatingActionSignature) {
      _lastBuiltFloatingActionSignature = floatingActionSignature;
      final toolbarActions = useFab
          ? _buildFabToolbar(bottomOffset: 0)
                .whereType<Positioned>()
                .map((positioned) => positioned.child)
                .whereType<Widget>()
                .toList(growable: false)
          : const <Widget>[];
      _lastBuiltFloatingAction = !hasClipboardFab && toolbarActions.isEmpty
          ? null
          : AnimatedPadding(
              duration: AppMotion.short2,
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.only(
                bottom: showBookmarkBarInViewport ? 48 : 0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (hasClipboardFab)
                    ClipboardFab(
                      onPaste: _isReadOnly
                          ? null
                          : () => unawaited(_paste(preferInternal: true)),
                      heroTag:
                          'browser_clipboard_fab_${widget.container.volId}',
                    ),
                  if (hasClipboardFab && toolbarActions.isNotEmpty)
                    const SizedBox(height: 12),
                  if (toolbarActions.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (
                          var index = 0;
                          index < toolbarActions.length;
                          index++
                        )
                          if (index == 0)
                            toolbarActions[index]
                          else ...[
                            const SizedBox(width: 12),
                            toolbarActions[index],
                          ],
                      ],
                    ),
                ],
              ),
            );
    }
    final embeddedFloatingAction = _lastBuiltFloatingAction;
    if (_toolbarConfigReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            _lastBuiltFloatingActionSignature != floatingActionSignature ||
            _lastPublishedFloatingActionSignature == floatingActionSignature) {
          return;
        }
        _lastPublishedFloatingActionSignature = floatingActionSignature;
        _chrome.setFloatingAction(widget.tabId, embeddedFloatingAction);
      });
    }

   Widget buildDesktopNavControls(BuildContext navContext) {
      final showSidebar = widget.showSidebarButton && useBrowserTabs
          ? navContext.showSidebarAction
          : null;
      final VoidCallback? desktopBackAction = _canGoBack
          ? _goBack
          : (_atRoot && !useBrowserTabs ? _handleBackAtRoot : null);
      return IconButtonTheme(
        data: const IconButtonThemeData(
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: WidgetStatePropertyAll(Size(36, 36)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSidebar != null)
              IconButton(
                icon: const Icon(Icons.menu_rounded),
                tooltip: navContext.l10n.showSidebarTooltip,
                onPressed: showSidebar,
              ),
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: withActionShortcut(
                navContext.l10n.backLabel,
                ShortcutAction.browserBack,
                isMac: Theme.of(navContext).platform == TargetPlatform.macOS,
              ),
              onPressed: desktopBackAction,
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_rounded),
              tooltip: withActionShortcut(
                navContext.l10n.forwardTooltip,
                ShortcutAction.browserForward,
                isMac: Theme.of(navContext).platform == TargetPlatform.macOS,
              ),
              onPressed: _canGoForward ? _goForward : null,
            ),
            if (PlatformFeatures.isDesktop)
              IconButton(
                icon: const Icon(Icons.arrow_upward_rounded),
                tooltip: withActionShortcut(
                  navContext.l10n.storageAnalyzerUpOneLevel,
                  ShortcutAction.browserUp,
                  isMac: Theme.of(navContext).platform == TargetPlatform.macOS,
                ),
                onPressed: _atRoot ? null : _navigateUp,
              ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: withActionShortcut(
                navContext.l10n.refreshListButton,
                ShortcutAction.browserRefresh,
                isMac: Theme.of(navContext).platform == TargetPlatform.macOS,
              ),
              onPressed: _refreshListing,
            ),
          ],
        ),
      );
    }

    // The breadcrumb row: nav buttons, path and search box. On desktop with
    // tabs the window shows it above its sidebar, so the sidebar opens under
    // it and only the file area moves; elsewhere (dual pane included) it is
    // the first row of the page. What depends on this page's own context is
    // worked out here, so the row never reads it after the page is gone.
    final hoistNavRow =
        desktopFileManager &&
        _toolbarConfig.showBreadcrumbBar &&
        !_toolbarConfig.autoHideBreadcrumbBar &&
        HoistedNavRowScope.of(context);
    final breadcrumbEdit = _toolbarConfig.showBreadcrumbBar
        ? _breadcrumbEditConfig()
        : null;
    // Search lives in the breadcrumb row: its button swaps the crumbs for the
    // search box, in the same place.
    final breadcrumbSearch = desktopInlineSearch
        ? BreadcrumbSearchConfig(
            active: _searchActive,
            query: _searchQuery,
            focusNode: _desktopSearchFocus,
            hintText: _isDeepSearch
                ? context.l10n.searchInSubfoldersHint
                : context.l10n.searchInThisFolderHint,
            tooltip: withActionShortcut(
              context.l10n.searchInThisFolderTooltip,
              ShortcutAction.browserSearch,
              isMac: Theme.of(context).platform == TargetPlatform.macOS,
            ),
            closeTooltip: context.l10n.closeSearchTooltip,
            onOpen: () {
              if (mounted) _toggleOrFocusSearch(_searchNotifier);
            },
            onChanged: _onInlineSearchChanged,
            onClose: () {
              if (mounted) _clearSearch();
            },
            isSearching: _isSearchingSubfolders,
            isDeepSearch: _isDeepSearch,
            onDeepSearchToggle: _onDeepSearchToggled,
          )
        : null;
    Widget buildBreadcrumbRow(BuildContext navContext) => BreadcrumbBar(
      // A row shown by the window is told apart per tab, so switching tabs
      // never carries a half-edited path or the scroll over to another tab.
      key: hoistNavRow ? ValueKey<TabId>(widget.tabId) : null,
      stack: _pathStack,
      onTap: _jumpTo,
      forwardStack: _forwardStack,
      onForwardTap: _navigateForward,
      // Desktop: the arrows list the folders inside the crumb before them.
      // Not inside an archive, which has no folders to list this way.
      loadChildren: desktopFileManager && _archiveContext == null
          ? _breadcrumbChildFolders
          : null,
      onChildPicked: _openBreadcrumbChild,
      rootLabel: _breadcrumbRootLabel,
      rootIcon: breadcrumbRootIconFor(widget.container),
      edit: breadcrumbEdit,
      controller: _breadcrumbController,
      leading: desktopFileManager ? buildDesktopNavControls(navContext) : null,
      search: breadcrumbSearch,
      // On desktop this is the navigation row the selected tab flows into.
      backgroundColor: desktopFileManager
          ? Theme.of(navContext).colorScheme.surfaceContainer
          : null,
    );
    final WidgetBuilder? hoistedNavRow = hoistNavRow
        ? (navContext) => IgnorePointer(
            ignoring: dragLocked,
            child: buildBreadcrumbRow(navContext),
          )
        : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navRowSlot.content.value = hoistedNavRow;
      _chrome.setNavRow(widget.tabId, _navRowSlot.build);
    });

    final Widget browserBody = Stack(
      children: [
        SafeArea(
          bottom: false,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            child: Stack(
              children: [
                Column(
                  children: [
                    // Symbolic links and entries a Cryptomator folder cannot list (e.g. sync-conflict copies).
                    // Shows nothing unless there is something to report; no-op for every other kind of storage.
                    if (!widget.container.isLocalStorage &&
                        _archiveContext == null)
                      VaultListingNotices(
                        container: widget.container,
                        dirPath: _currentDirPath,
                        listingToken: _currentItems,
                      ),
                    Expanded(
                      child: Stack(
                        children: [
                          Row(
                            children: [
                              if (isLandscape && showBookmarkBar)
                                BookmarkBar(
                                  bookmarks: _bookmarks,
                                  axis: Axis.vertical,
                                  onTapItem: (bookmark) =>
                                      unawaited(_openBookmark(bookmark)),
                                  onRemoveBookmark: (bookmark) =>
                                      _pinsBookmarksNotifier.removeBookmark(
                                        widget.container,
                                        bookmark.path,
                                      ),
                                ),
                              Expanded(
                                child: AutoHideScrollHost(
                                  enabled: _toolbarConfig.autoHideBreadcrumbBar,
                                  resetKey: _currentDirPath,
                                bar: _toolbarConfig.showBreadcrumbBar && !hoistNavRow
                                      ? IgnorePointer(
                                          ignoring: dragLocked,
                                          child: Builder(
                                            builder: buildBreadcrumbRow,
                                          ),
                                        )
                                      : null,
                                  child: Column(
                                    children: [
                                       if (desktopFileManager)
                                        MouseRegion(
                                          onEnter: (_) => unawaited(
                                            _refreshOsClipboardAvailability(),
                                          ),
                                          child: Material(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainer,
                                            child: SizedBox(
                                            height: 40,
                                            child: IconButtonTheme(
                                              data: const IconButtonThemeData(
                                                style: ButtonStyle(
                                                  visualDensity: VisualDensity.compact,
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  minimumSize: WidgetStatePropertyAll(Size(36, 36)),
                                                ),
                                              ),
                                              child: Builder(
                                                builder: (toolbarContext) => Row(
                                                  children: [
                                                    if (!_toolbarConfig.showBreadcrumbBar) ...[
                                                      const SizedBox(width: 4),
                                                      buildDesktopNavControls(toolbarContext),
                                                      const VerticalDivider(
                                                        width: 9,
                                                        indent: 8,
                                                        endIndent: 8,
                                                      ),
                                                    ] else
                                                      const SizedBox(width: 4),
                                                    Expanded(
                                                      // Unified desktop action bar: Add, file &
                                                      // clipboard actions (dimmed while nothing is
                                                      // selected; paste stays usable), and folder
                                                      // view tools in one strip with one overflow
                                                      // menu.
                                                      child: MediaQuery.removePadding(
                                                        context: toolbarContext,
                                                        removeTop: true,
                                                        removeBottom: true,
                                                        child: buildAppBar(
                                                          toolbarContext,
                                                          selectionMode: true,
                                                        ),
                                                      ),
                                                    ),
                                                    const AppBarTransferButton(
                                                      collapseWhenIdle: true,
                                                      size: 40,
                                                    ),
                                                    const SizedBox(width: 4),
                                                  ],
                                                ),
                                              ),
                                           ),
                                            ),
                                          ),
                                        ),
                                      if (!widget.container.isLocalStorage &&
                                          _archiveContext == null)
                                        SyncStatusBanner(
                                          vault: widget.container,
                                          onOpen: (item) => unawaited(
                                            _navigateToPath(
                                              item.folderPath,
                                              isDir: true,
                                            ),
                                          ),
                                        ),

                                      Expanded(
                                        child: ResizableSplitPane(
                                          axis: widget.isDualPane
                                              ? Axis.vertical
                                              : Axis.horizontal,
                                          initialFraction: widget.isDualPane
                                              ? 0.70
                                              : 0.72,
                                          minFirstExtent: widget.isDualPane
                                              ? 180
                                              : 340,
                                          minSecondExtent: widget.isDualPane
                                              ? 150
                                              : 220,
                                          collapseSecondOnResize:
                                              desktopFileManager,
                                          // Folded, nothing of the preview stays
                                          // but the divider; a tap on it (or a
                                          // drag) brings the preview back.
                                          collapsedSecondExtent: 0,
                                          dividerExtent: desktopFileManager
                                              ? 12
                                              : 8,
                                          toggleSecondOnHandleTap:
                                              desktopFileManager,
                                          secondCollapsed: desktopFileManager
                                              ? previewPaneCollapsed
                                              : null,
                                          onSecondCollapsedChanged:
                                              desktopFileManager
                                              ? (collapsed) {
                                                  if (widget.isDualPane) {
                                                    setState(
                                                      () =>
                                                          _dualPanePreviewCollapsed =
                                                              collapsed,
                                                    );
                                                    return;
                                                  }
                                                  // This window's own value,
                                                  // plus the default the next
                                                  // window (or launch) uses.
                                                  if (windowId != null) {
                                                    ref
                                                        .read(
                                                          previewPaneCollapsedByWindowProvider
                                                              .notifier,
                                                        )
                                                        .set(
                                                          windowId,
                                                          collapsed,
                                                        );
                                                  }
                                                  unawaited(
                                                    ref
                                                        .read(
                                                          appSettingsControllerProvider
                                                              .notifier,
                                                        )
                                                        .updateSettings(
                                                          (settings) =>
                                                              settings.copyWith(
                                                                desktopPreviewPaneCollapsed:
                                                                    collapsed,
                                                              ),
                                                        ),
                                                  );
                                                }
                                              : null,
                                          collapsedSecondTooltip: context
                                              .l10n
                                              .markdownViewerPreviewTooltip,
                                          first: Column(
                                            children: [
                                              if (desktopFileManager)
                                                BleedRight(
                                                  fill: Theme.of(
                                                    context,
                                                  ).colorScheme.surfaceContainerLow,
                                                  child: Material(
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.surfaceContainerLow,
                                                  child: SizedBox(
                                                    height: 28,
                                                    child: Padding(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Text(
                                                            context.l10n.folderItemCount(
                                                              dirCount + fileCount,
                                                            ),
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodySmall
                                                                ?.copyWith(
                                                                  color: Theme.of(
                                                                    context,
                                                                  ).colorScheme.onSurfaceVariant,
                                                                ),
                                                          ),
                                                          if (localSelection.items
                                                              .isNotEmpty) ...[
                                                            const SizedBox(width: 14),
                                                            Text(
                                                              context.l10n.selectedItemsCount(
                                                                localSelection.items.length,
                                                              ),
                                                              style: Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall,
                                                            ),
                                                          ],
                                                          Expanded(
                                                            child: Builder(
                                                              builder: (context) {
                                                                final style = Theme.of(context).textTheme.bodySmall?.copyWith(
                                                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                                                );
                                                                // Bare numbers, floated right; the tooltip names them.
                                                                return Tooltip(
                                                                  message: localSelection.items.isNotEmpty
                                                                      ? '${context.l10n.sortFieldSize} / ${context.l10n.totalSizeLabel}'
                                                                      : context.l10n.totalSizeLabel,
                                                                  child: Text(
                                                                    [
                                                                      if (localSelection.items.isNotEmpty)
                                                                        localSelectionStats.hasPendingFolderSizes
                                                                            ? context.l10n.sizeCalculatingLabel
                                                                            : formatBytes(localSelectionStats.totalBytes),
                                                                      currentFolderStatsLoading
                                                                          ? context.l10n.sizeCalculatingLabel
                                                                          : formatBytes(currentFolderTotalBytes),
                                                                    ].join('  /  '),
                                                                    maxLines: 1,
                                                                    overflow: TextOverflow.ellipsis,
                                                                    textAlign: TextAlign.end,
                                                                    style: style,
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  ),
                                                ),
                                              Expanded(
                                                child: Stack(
                                          children: [
                                            KeyedSubtree(
                                              key: ValueKey(_currentDirPath),
                                              child: BrowserItemDropTarget(
                                                onWillAcceptWithDetails:
                                                    (details) =>
                                                        _archiveContext ==
                                                            null &&
                                                        details.data
                                                            .canDropInto(
                                                              widget.container,
                                                              _currentDirPath,
                                                            ),
                                                onAcceptWithDetails:
                                                    (details) => unawaited(
                                                      handleBrowserItemDrop(
                                                        context,
                                                        details,
                                                        widget.container,
                                                        _currentDirPath,
                                                      ),
                                                    ),
                                                builder: (context, candidates, rejected) => _paneDropChrome(
                                                  context,
                                                  hover:
                                                      candidates.isNotEmpty &&
                                                      !widget
                                                          .container
                                                          .readOnly,
                                                  locked: dragLocked,
                                                  body: buildBrowserBody(
                                                    context,
                                                    filteredItems,
                                                    isLoading: _isLoading,
                                                    currentItems: _currentItems,
                                                    atRoot: _atRoot,
                                                    onNavigateUp: _atRoot
                                                        ? null
                                                        : _navigateUp,
                                                    searchQuery: _searchQuery,
                                                    layoutMode: _layoutMode,
                                                    container: widget.container,
                                                    currentDirPath:
                                                        _currentDirPath,
                                                    thumbnailCacheMode:
                                                        _resolvedThumbnailCacheMode,
                                                    thumbnailQuality:
                                                        _resolvedThumbnailQuality,
                                                    toolbarConfig:
                                                        _toolbarConfig,
                                                    isSelectionMode:
                                                        isSelectionMode,
                                                    selectedItems:
                                                        selectedItems,
                                                    searchActive: _searchActive,
                                                    bottomClearance:
                                                        baseBottomContentClearance +
                                                        (_searchActive
                                                            ? MediaQuery.viewInsetsOf(
                                                                context,
                                                              ).bottom
                                                            : 0.0),
                                                    mountedDocProviderFolders:
                                                        _mountedDocProviderFolders,
                                                    isFolderMounted:
                                                        _isFolderMounted,
                                                    isPinned: _isPinned,
                                                    isBookmark: _isBookmark,
                                                    isFolderSynced:
                                                        _isFolderSynced,
                                                    onDirTap: _handleDirTap,
                                                    onFileTap: _handleFileTap,
                                                    onItemLongPress:
                                                        _handleItemLongPress,
                                                    onIconTap: _handleIconTap,
                                                    onItemMoreTap:
                                                        _showItemActionsSheet,
                                                    onSelectionChanged:
                                                        setSelectedItems,
                                                    enableFileDrag:
                                                        (PlatformFeatures
                                                                .isDesktop ||
                                                            !widget
                                                                .container
                                                                .readOnly) &&
                                                        _archiveContext ==
                                                            null &&
                                                        // Subfolder search is
                                                        // on by default on
                                                        // desktop: only an
                                                        // open search shows
                                                        // entries from other
                                                        // folders.
                                                        !(_searchActive &&
                                                            _isDeepSearch),
                                                    onFileDrop:
                                                        _handleBrowserItemDrop,
                                                    onGridColumnCountChanged: (count) {
                                                      _toolbarConfig =
                                                          isLandscape
                                                          ? _toolbarConfig.copyWith(
                                                              gridColumnsLandscape:
                                                                  count,
                                                            )
                                                          : _toolbarConfig.copyWith(
                                                              gridColumnsPortrait:
                                                                  count,
                                                            );
                                                      _toolbarSvc.save(
                                                        _toolbarConfig,
                                                      );
                                                      final effectiveToolbarUri =
                                                          widget
                                                              .container
                                                              .isLocalStorage
                                                          ? null
                                                          : widget
                                                                .container
                                                                .uri;
                                                      ref
                                                          .read(
                                                            fileManagerToolbarSettingsProvider(
                                                              effectiveToolbarUri,
                                                            ).notifier,
                                                          )
                                                          .applyImportedConfig(
                                                            _toolbarConfig,
                                                          );
                                                    },
                                                    onMasonryColumnCountChanged: (count) {
                                                      _toolbarConfig =
                                                          isLandscape
                                                          ? _toolbarConfig.copyWith(
                                                              masonryColumnsLandscape:
                                                                  count,
                                                            )
                                                          : _toolbarConfig.copyWith(
                                                              masonryColumnsPortrait:
                                                                  count,
                                                            );
                                                      _toolbarSvc.save(
                                                        _toolbarConfig,
                                                      );
                                                      final effectiveToolbarUri =
                                                          widget
                                                              .container
                                                              .isLocalStorage
                                                          ? null
                                                          : widget
                                                                .container
                                                                .uri;
                                                      ref
                                                          .read(
                                                            fileManagerToolbarSettingsProvider(
                                                              effectiveToolbarUri,
                                                            ).notifier,
                                                          )
                                                          .applyImportedConfig(
                                                            _toolbarConfig,
                                                          );
                                                    },
                                                    onListZoomLevelChanged: (newZoom) {
                                                      setState(() {
                                                        _toolbarConfig =
                                                            _toolbarConfig
                                                                .copyWith(
                                                                  listZoomLevel:
                                                                      newZoom,
                                                                );
                                                      });
                                                      _toolbarSvc.save(
                                                        _toolbarConfig,
                                                      );
                                                      final effectiveToolbarUri =
                                                          widget
                                                              .container
                                                              .isLocalStorage
                                                          ? null
                                                          : widget
                                                                .container
                                                                .uri;
                                                      ref
                                                          .read(
                                                            fileManagerToolbarSettingsProvider(
                                                              effectiveToolbarUri,
                                                            ).notifier,
                                                          )
                                                          .applyImportedConfig(
                                                            _toolbarConfig,
                                                          );
                                                    },
                                                    onRefresh: () {
                                                      FolderThumbnailPreview.clearSessionCache();
                                                      return _loadDirectoryContents(
                                                        _currentDirPath,
                                                        refresh: true,
                                                      );
                                                    },
                                                    isListingTruncated:
                                                        _isListingTruncated,
                                                    isListingInProgress:
                                                        _nav.isListingPartial,
                                                    scrollController:
                                                        _browserScrollController,
                                                    archiveContext:
                                                        _archiveContext,
                                                    archiveRootPath:
                                                        _archiveRootPathForSearch,
                                                    sortBy: sortBy,
                                                    sortAscending: sortAscending,
                                                    onSortBy: _onSortChanged,
                                                    onDetailColumnWidthsChanged: (widths) =>
                                                        _updateToolbarConfigField(
                                                          (c) => c.copyWith(detailColumnWidths: widths),
                                                        ),
                                                    masonryKey: _masonryKey,
                                                    gridKey: _gridKey,
                                                    listKey: _listKey,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (sortedPreviewItems != null)
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: Stack(
                                                    fit: StackFit.expand,
                                                    children: [
                                                      ValueListenableBuilder<
                                                        bool
                                                      >(
                                                        valueListenable:
                                                            _backGestureShowPreview,
                                                        builder:
                                                            (
                                                              context,
                                                              showPreview,
                                                              _,
                                                            ) {
                                                              if (!showPreview) {
                                                                return const SizedBox.shrink();
                                                              }
                                                              return Stack(
                                                                fit: StackFit
                                                                    .expand,
                                                                children: [
                                                                  ColoredBox(
                                                                    color: Theme.of(
                                                                      context,
                                                                    ).scaffoldBackgroundColor,
                                                                  ),
                                                                  buildBrowserBody(
                                                                    context,
                                                                    sortedPreviewItems,
                                                                    isLoading:
                                                                        false,
                                                                    currentItems:
                                                                        sortedPreviewItems,
                                                                    atRoot:
                                                                        _backGesturePreviewAtRoot,
                                                                    onNavigateUp:
                                                                        null,
                                                                    searchQuery:
                                                                        '',
                                                                    layoutMode:
                                                                        _backGesturePreviewLayoutMode ??
                                                                        _layoutMode,
                                                                    container:
                                                                        widget
                                                                            .container,
                                                                    currentDirPath:
                                                                        previewDirPath,
                                                                    thumbnailCacheMode:
                                                                        _resolvedThumbnailCacheMode,
                                                                    thumbnailQuality:
                                                                        _resolvedThumbnailQuality,
                                                                    toolbarConfig:
                                                                        _toolbarConfig,
                                                                    isSelectionMode:
                                                                        false,
                                                                    selectedItems:
                                                                        const {},
                                                                    searchActive:
                                                                        false,
                                                                    bottomClearance:
                                                                        baseBottomContentClearance,
                                                                    mountedDocProviderFolders:
                                                                        _mountedDocProviderFolders,
                                                                    isFolderMounted:
                                                                        (
                                                                          e,
                                                                        ) => isFolderMounted(
                                                                          e,
                                                                          previewDirPath,
                                                                          _mountedDocProviderFolders,
                                                                        ),
                                                                    isPinned: (e) =>
                                                                        isPinned(
                                                                          e,
                                                                          previewDirPath,
                                                                          _pinnedPaths,
                                                                        ),
                                                                    isBookmark:
                                                                        (
                                                                          e,
                                                                        ) => isBookmark(
                                                                          e,
                                                                          previewDirPath,
                                                                          _bookmarkPaths,
                                                                        ),
                                                                    isFolderSynced:
                                                                        _isFolderSynced,
                                                                    onDirTap:
                                                                        (_) {},
                                                                    onFileTap:
                                                                        (_) {},
                                                                    onItemLongPress:
                                                                        (_) {},
                                                                    onIconTap:
                                                                        (_) {},
                                                                    onItemMoreTap:
                                                                        (_) {},
                                                                    onGridColumnCountChanged:
                                                                        (_) {},
                                                                    onMasonryColumnCountChanged:
                                                                        (_) {},
                                                                    onListZoomLevelChanged:
                                                                        (_) {},
                                                                    onRefresh:
                                                                        () async {},
                                                                    isListingTruncated:
                                                                        false,
                                                                    scrollController:
                                                                        _backGesturePreviewScrollController,
                                                                    archiveContext:
                                                                        previewArchiveContext,
                                                                    archiveRootPath:
                                                                        previewArchiveRootPath,
                                                                    sortBy: previewSort
                                                                        .sortBy,
                                                                    sortAscending: previewSort
                                                                        .sortAscending,
                                                                    onSortBy: _onSortChanged,
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                      ),
                                                      ValueListenableBuilder<
                                                        double?
                                                      >(
                                                        valueListenable:
                                                            _backGestureProgress,
                                                        builder: (context, progress, _) {
                                                          if (progress ==
                                                              null) {
                                                            return const SizedBox.shrink();
                                                          }
                                                          return Opacity(
                                                            opacity:
                                                                _fadeScrimOpacity(
                                                                  progress,
                                                                ),
                                                            child: ColoredBox(
                                                              color: Theme.of(
                                                                context,
                                                              ).scaffoldBackgroundColor,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          second:
                                              desktopFileManager
                                              ? BrowserPreviewPane(
                                                  container: widget.container,
                                                  selectedItems: selectedItems,
                                                  currentItems: filteredItems,
                                                  folderName: _currentDirPath.isEmpty
                                                      ? widget.container.displayName
                                                      : _pathStack.last.label,
                                                  folderTotalBytes:
                                                      _folderStatsPath ==
                                                              _currentDirPath &&
                                                          _archiveContext == null
                                                      ? _folderTotalBytes
                                                      : null,
                                                  folderStatsLoading:
                                                      currentFolderStatsLoading,
                                                  currentDirPath:
                                                      _currentDirPath,
                                                  cacheMode:
                                                      _resolvedThumbnailCacheMode,
                                                  quality:
                                                      _resolvedThumbnailQuality,
                                                  isBottom: widget.isDualPane,
                                                  archiveContext:
                                                      _archiveContext,
                                                  archiveRootPath:
                                                      _archiveRootPathForSearch,
                                                  tabId: _tabId,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          AnimatedPositioned(
                            duration: AppMotion.short2,
                            curve: Curves.easeOutCubic,
                            left: 0,
                            right: 0,
                            bottom: bannerBottomOffset,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 600,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_statusMessage != null)
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: bottomSearchBarShown ? 16 : 8,
                                          left: 16,
                                          right: 16,
                                        ),
                                        child: AnimatedSwitcher(
                                          duration: AppMotion.short2,
                                          child: InlineBanner(
                                            _statusMessage!,
                                            key: ValueKey(_statusBannerKey),
                                            tone: _statusIsError
                                                ? AppBannerTone.error
                                                : AppBannerTone.info,
                                            trailing: _mediaScanInProgress
                                                ? TextButton(
                                                    style: TextButton.styleFrom(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                          ),
                                                      minimumSize: Size.zero,
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                    onPressed: _cancelMediaScan,
                                                    child: Text(
                                                      context.l10n.cancel,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ),
                                      ),
                                    if (bottomSearchBarShown)
                                      BottomSearchBar(
                                        initialQuery: _searchQuery,
                                        onChanged: _onSearchQueryChanged,
                                        isDeepSearch: _isDeepSearch,
                                        onDeepSearchToggle:
                                            _onDeepSearchToggled,
                                        isSearchingSubfolders:
                                            _isSearchingSubfolders,
                                        onClose: () =>
                                            setState(() => _clearSearch()),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasBookmarkBarViewportSlot)
                      AnimatedSize(
                        duration: AppMotion.short2,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.bottomCenter,
                        child: showBookmarkBar
                            ? buildHorizontalBookmarkBar()
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final Widget screen = AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemOverlayStyle,
      child: PopScope(
        canPop: canPop,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (didPop || !_isActiveTab) return;
          // Let popup menus close before the drawer itself.
          if (OpenMenuBackGuard.hasOpenMenu) return;
          if (OpenDrawerBackGuard.hasOpenDrawer) return;
          _onSystemBack();
        },
        child: ExternalFileDropZone(
          label: context.l10n.dropImportOverlayLabel,
          blockedReason: _externalDropBlockedReason(context),
          isActive: () => mounted && _isVisibleTab,
          onDropped: (paths) => unawaited(_handleExternalDrop(paths)),
          onBlockedDrop: () {
            final reason = _externalDropBlockedReason(context);
            if (reason != null) _setStatus(reason, error: true);
          },
          child: browserBody,
        ),
      ),
    );
    return screen;
  }
}
