import 'dart:async';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/directory_listing_cache.dart';
import 'package:vaultexplorer/core/utils/listing_job.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/data/models/archive_context.dart';
import 'package:vaultexplorer/data/models/archive_models.dart';
import 'package:vaultexplorer/data/models/browser_layout_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/data/services/archive_service.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';

part 'file_browser_navigation_controller.g.dart';

class PathSegment {
  final String label;
  final String fatPath;
  final bool isArchiveRoot;

  /// Cached items belonging to this specific directory level.
  List<RawEntry>? items;
  BrowserLayoutMode? layoutMode;
  double scrollOffset;

  /// Parent directory items captured when this directory was entered,
  /// used to render the parent view during an interactive back-gesture.
  List<RawEntry>? previewItems;
  BrowserLayoutMode? previewLayoutMode;
  bool preSortedByNameAsc;

  PathSegment(
    this.label,
    this.fatPath, {
    this.isArchiveRoot = false,
    this.items,
    this.layoutMode,
    this.scrollOffset = 0.0,
    this.previewItems,
    this.previewLayoutMode,
    this.preSortedByNameAsc = false,
  });
}

class FileBrowserNavigationState {
  final List<PathSegment> pathStack;

  /// Segments the user stepped back out of (nearest first), kept so the
  /// breadcrumb can still show -- and jump forward into -- the path that was
  /// just left. Going back from `a > b > c` to `a` leaves `[b, c]` here.
  ///
  /// Entering the next forward segment consumes it; entering any other folder
  /// (or otherwise re-rooting the stack) discards the whole list, so history
  /// never branches. Never holds an archive root or anything inside one once
  /// that archive has been closed.
  final List<PathSegment> forwardStack;

  /// Folders visited before this one, oldest first, for the desktop Back and
  /// Forward buttons. Unlike [forwardStack] this follows the person, not the
  /// path: a bookmark or a typed path that jumps elsewhere is one step too.
  /// Only real folders are kept; an archive's folders cannot be come back to
  /// once it is closed.
  final List<String> backHistory;

  /// Folders that [backHistory] stepped back out of, nearest first. Any new
  /// visit empties it.
  final List<String> forwardHistory;
  final List<RawEntry> currentItems;
  final bool preSortedByNameAsc;
  final bool isLoading;
  final bool isListingTruncated;

  /// The folder whose listing [currentItems] is only the first part of, while
  /// that listing is still being read; null otherwise. Kept as a path (not a
  /// flag) so it stops applying by itself the moment the user is anywhere else.
  final String? partialListingPath;
  final String? statusMessage;
  final bool statusIsError;
  final int? freeSpace;
  final BrowserLayoutMode layoutMode;
  final String? currentFilter;
  final ArchiveContext? archiveContext;
  final bool isContainerLocked;
  final bool needsRefresh;

  // Back gesture preview state
  final double? backGestureProgress;
  final List<RawEntry>? backGesturePreviewItems;
  final BrowserLayoutMode? backGesturePreviewLayoutMode;
  final String? backGesturePreviewDirPath;
  final bool backGesturePreviewAtRoot;

  const FileBrowserNavigationState({
    this.pathStack = const [],
    this.forwardStack = const [],
    this.backHistory = const [],
    this.forwardHistory = const [],
    this.currentItems = const [],
    this.preSortedByNameAsc = false,
    this.isLoading = false,
    this.isListingTruncated = false,
    this.partialListingPath,
    this.statusMessage,
    this.statusIsError = false,
    this.freeSpace,
    this.layoutMode = BrowserLayoutMode.detailed,
    this.currentFilter,
    this.archiveContext,
    this.isContainerLocked = false,
    this.needsRefresh = false,
    this.backGestureProgress,
    this.backGesturePreviewItems,
    this.backGesturePreviewLayoutMode,
    this.backGesturePreviewDirPath,
    this.backGesturePreviewAtRoot = false,
  });

  bool get atRoot => pathStack.length <= 1;

  bool get hasForward => forwardStack.isNotEmpty;

  /// Whether the open folder is an archive or inside one.
  bool get inArchive => pathStack.any((segment) => segment.isArchiveRoot);

  /// Back and Forward through [backHistory] / [forwardHistory]. Neither is
  /// offered inside an archive, which has no places of its own to return to.
  bool get canGoBackInHistory => !inArchive && backHistory.isNotEmpty;
  bool get canGoForwardInHistory => !inArchive && forwardHistory.isNotEmpty;

  /// True while this folder's listing is still being read and [currentItems]
  /// holds only the first part of it (a big folder on slow storage).
  bool get isListingPartial =>
      isLoading && partialListingPath != null && partialListingPath == currentDirPath;

  String get currentDirPath => pathStack.isEmpty ? '' : pathStack.last.fatPath;

  String? get archiveRootPath => archiveContext == null
      ? null
      : (archiveContext!.pathStackEntryIndex < pathStack.length
            ? pathStack[archiveContext!.pathStackEntryIndex].fatPath
            : null);

  FileBrowserNavigationState copyWith({
    List<PathSegment>? pathStack,
    List<PathSegment>? forwardStack,
    List<String>? backHistory,
    List<String>? forwardHistory,
    List<RawEntry>? currentItems,
    bool? preSortedByNameAsc,
    bool? isLoading,
    bool? isListingTruncated,
    String? partialListingPath,
    bool clearPartialListing = false,
    String? statusMessage,
    bool clearStatusMessage = false,
    bool? statusIsError,
    int? freeSpace,
    bool clearFreeSpace = false,
    BrowserLayoutMode? layoutMode,
    String? currentFilter,
    bool clearCurrentFilter = false,
    ArchiveContext? archiveContext,
    bool clearArchiveContext = false,
    bool? isContainerLocked,
    bool? needsRefresh,
    double? backGestureProgress,
    List<RawEntry>? backGesturePreviewItems,
    BrowserLayoutMode? backGesturePreviewLayoutMode,
    String? backGesturePreviewDirPath,
    bool? backGesturePreviewAtRoot,
    bool clearBackGesturePreview = false,
  }) {
    return FileBrowserNavigationState(
      pathStack: pathStack ?? this.pathStack,
      forwardStack: forwardStack ?? this.forwardStack,
      backHistory: backHistory ?? this.backHistory,
      forwardHistory: forwardHistory ?? this.forwardHistory,
      currentItems: currentItems ?? this.currentItems,
      preSortedByNameAsc: preSortedByNameAsc ?? this.preSortedByNameAsc,
      isLoading: isLoading ?? this.isLoading,
      isListingTruncated: isListingTruncated ?? this.isListingTruncated,
      partialListingPath: clearPartialListing
          ? null
          : (partialListingPath ?? this.partialListingPath),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      statusIsError: statusIsError ?? this.statusIsError,
      freeSpace: clearFreeSpace ? null : (freeSpace ?? this.freeSpace),
      layoutMode: layoutMode ?? this.layoutMode,
      currentFilter: clearCurrentFilter
          ? null
          : (currentFilter ?? this.currentFilter),
      archiveContext: clearArchiveContext
          ? null
          : (archiveContext ?? this.archiveContext),
      isContainerLocked: isContainerLocked ?? this.isContainerLocked,
      needsRefresh: needsRefresh ?? this.needsRefresh,
      backGestureProgress: clearBackGesturePreview
          ? null
          : (backGestureProgress ?? this.backGestureProgress),
      backGesturePreviewItems: clearBackGesturePreview
          ? null
          : (backGesturePreviewItems ?? this.backGesturePreviewItems),
      backGesturePreviewLayoutMode: clearBackGesturePreview
          ? null
          : (backGesturePreviewLayoutMode ?? this.backGesturePreviewLayoutMode),
      backGesturePreviewDirPath: clearBackGesturePreview
          ? null
          : (backGesturePreviewDirPath ?? this.backGesturePreviewDirPath),
      backGesturePreviewAtRoot: clearBackGesturePreview
          ? false
          : (backGesturePreviewAtRoot ?? this.backGesturePreviewAtRoot),
    );
  }
}

@riverpod
class FileBrowserNavigation extends _$FileBrowserNavigation {
  int _loadGeneration = 0;
  ArchiveContext? _liveArchiveContext;

  // Recently listed folders. Revisiting one shows its entries immediately
  // while the normal background listing confirms them (stale-while-revalidate);
  // before, only the folders on the current breadcrumb were remembered, so any
  // other revisit began with an empty screen and a spinner.
  final DirectoryListingCache _listingCache = DirectoryListingCache();

  // The listing currently being read, so a newer one (or leaving the screen)
  // can stop it instead of letting a worker keep reading a huge folder that
  // nobody is waiting for.
  ListingJob<ParsedDirectoryListing>? _activeListing;

  void _cancelActiveListing() {
    _activeListing?.cancel();
    _activeListing = null;
  }

  // Identifies the container the cache above belongs to, so nothing listed
  // from one mounted container is ever shown for another.
  String? _listingCacheScope;

  void _syncListingCacheScope(MountedContainer container) {
    final scope = '${container.volId}:${container.mountedAt.millisecondsSinceEpoch}';
    if (_listingCacheScope == scope) return;
    _listingCache.clear();
    _listingCacheScope = scope;
  }

  /// The remembered listing of [path] to show at once, or null. Never used
  /// inside an archive: its virtual paths could collide with real folders.
  List<RawEntry>? _cachedListing(String path) {
    if (state.archiveContext != null) return null;
    final cached = _listingCache.get(path);
    PerfTrace.count(cached == null ? 'nav.cache_miss' : 'nav.cache_hit');
    return cached;
  }

  /// What to show immediately when returning to [segment]: its own saved
  /// entries, or -- when it has none yet (it was left before its listing
  /// finished) -- whatever the cache remembers.
  List<RawEntry> _restorableItems(PathSegment segment) {
    final own = segment.items;
    if (own != null && own.isNotEmpty) return own;
    return _cachedListing(segment.fatPath) ?? own ?? const <RawEntry>[];
  }

  @override
  FileBrowserNavigationState build(TabId tabId) {
    ref.onDispose(() {
      _cancelActiveListing();
      // The whole chain: a nested archive's parents each hold their own
      // state, and none of them has a view left to close them.
      _liveArchiveContext?.disposeChain();
    });
    return const FileBrowserNavigationState();
  }

  void initRoot({
    required String rootLabel,
    BrowserLayoutMode layoutMode = BrowserLayoutMode.detailed,
  }) {
    if (state.pathStack.isEmpty) {
      state = state.copyWith(
        pathStack: [
          PathSegment(
            rootLabel,
            '',
            layoutMode: layoutMode,
            items: state.currentItems.isNotEmpty
                ? List<RawEntry>.of(state.currentItems)
                : null,
          ),
        ],
        layoutMode: layoutMode,
      );
    }
  }

  void setLayoutMode(BrowserLayoutMode mode) {
    state = state.copyWith(layoutMode: mode);
    if (state.pathStack.isNotEmpty) {
      state.pathStack.last.layoutMode = mode;
    }
  }

  void setFilter(String? filter) {
    state = state.copyWith(
      currentFilter: filter,
      clearCurrentFilter: filter == null,
    );
  }

  void setStatus(String? message, {bool error = false}) {
    state = state.copyWith(
      statusMessage: message,
      clearStatusMessage: message == null,
      statusIsError: error,
    );
  }

  void clearStatus() {
    state = state.copyWith(clearStatusMessage: true, statusIsError: false);
  }

  void setContainerLocked(bool locked) {
    state = state.copyWith(isContainerLocked: locked);
  }

  void markNeedsRefresh() {
    if (state.needsRefresh) return;
    state = state.copyWith(needsRefresh: true);
  }

  void setFreeSpace(int? freeSpace) {
    state = state.copyWith(
      freeSpace: freeSpace,
      clearFreeSpace: freeSpace == null,
    );
  }

  void _prefetchParentIfMissing(MountedContainer container) {
    if (state.pathStack.length < 2) return;
    final parentSegment = state.pathStack[state.pathStack.length - 2];
    if (parentSegment.items != null && parentSegment.items!.isNotEmpty) return;

    final scopeAtStart = _listingCacheScope;
    unawaited(() async {
      try {
        final listing = await ref
            .read(vaultFileIoApiProvider)
            .listDirectoryEntriesForBrowser(container, parentSegment.fatPath);
        if (listing != null) {
          parentSegment.items = listing.entries;
          if (ref.mounted &&
              !listing.truncated &&
              state.archiveContext == null &&
              _listingCacheScope == scopeAtStart) {
            _listingCache.put(parentSegment.fatPath, listing.entries);
          }
        }
      } catch (e) {
        VeLog.w(
          'FileBrowserNavigation',
          'Parent prefetch failed at ${VeLog.censorUri(parentSegment.fatPath)}',
          e,
        );
      }
    }());
  }

  void removeItemsByName(Set<String> deletedNames) {
    if (deletedNames.isEmpty) return;
    // An already-running directory read may have captured these entries
    // before the delete completed. Keep that older response from restoring
    // them after this optimistic removal; the caller starts a fresh read once
    // the related metadata cleanup is done.
    _loadGeneration++;
    _cancelActiveListing();
    // Exact names: `deletedNames` come from the entries that were actually
    // deleted, and on a case-sensitive destination "Notes" and "notes" are
    // different entries -- deleting one must not hide the other.
    final updated = state.currentItems
        .where((e) => !deletedNames.contains(e.name))
        .toList();
    state = state.copyWith(currentItems: updated, clearPartialListing: true);
    if (state.pathStack.isNotEmpty) {
      state.pathStack.last.items = List<RawEntry>.of(updated);
    }
    // The remembered listing still has the deleted entries.
    _listingCache.remove(state.currentDirPath);
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  Future<void> loadDirectoryContents(
    MountedContainer container,
    String path, {
    bool refresh = false,
    BrowserLayoutMode? layoutMode,
    VoidCallback? onActivity,
  }) async {
    final generation = ++_loadGeneration;
    _cancelActiveListing();
    onActivity?.call();

    state = state.copyWith(
      isLoading: state.currentItems.isEmpty ? true : state.isLoading,
      layoutMode: layoutMode ?? state.layoutMode,
    );

    if (state.archiveContext != null) {
      _loadArchiveContents(path, layoutMode: layoutMode);
      return;
    }

    try {
      _syncListingCacheScope(container);
      final perfT0 = PerfTrace.begin();
      final job = ref
          .read(vaultFileIoApiProvider)
          .startDirectoryListingForBrowser(
            container,
            path,
            refresh: refresh,
            onPartial: (partial) =>
                _showPartialListing(generation, path, partial, perfT0),
          );
      _activeListing = job;
      final listing = await job.result.whenComplete(() {
        if (identical(_activeListing, job)) _activeListing = null;
      });
      PerfTrace.end('nav.list_total', perfT0, slowMs: 250);

      if (!ref.mounted ||
          generation != _loadGeneration ||
          path != state.currentDirPath) {
        return;
      }

      // null means the listing failed (native reports an unreadable folder
      // as null; a real empty folder is an empty list). Show nothing, but
      // don't remember it as this folder's contents and re-list as soon as
      // the view is shown again.
      final listingFailed = listing == null;
      if (listingFailed) {
        VeLog.w(
          'FileBrowserNavigation',
          'Directory listing failed at ${VeLog.censorUri(path)}',
        );
      }
      final isTruncated = listing?.truncated ?? false;
      final preSorted =
          !listingFailed && (listing.preSortedByNameAsc);
      final parsed = listing?.entries ?? <RawEntry>[];

      // A refresh of a folder that is already on screen almost always finds
      // it unchanged. Keep the list instance in that case: everything keyed on
      // it (the sorted/filtered view, layout, thumbnails' tiles) stays valid
      // instead of being rebuilt for identical content.
      final unchanged =
          !listingFailed && RawEntry.sameEntries(state.currentItems, parsed);
      PerfTrace.count(unchanged ? 'nav.listing_unchanged' : 'nav.listing_changed');
      final shown = unchanged ? state.currentItems : parsed;

      // Save the freshly loaded items on the active path segment
      if (!listingFailed &&
          state.pathStack.isNotEmpty &&
          state.pathStack.last.fatPath == path) {
        final segment = state.pathStack.last;
        if (!unchanged || segment.items == null) {
          segment.items = List<RawEntry>.of(parsed);
        }
        segment.preSortedByNameAsc = preSorted;
        segment.layoutMode = layoutMode ?? state.layoutMode;
      }

      // Remember it for the next visit. A failed listing must not leave an
      // older one behind to be shown for an unreadable folder, and a cut-short
      // one would show the wrong "truncated" state if replayed from here.
      if (listingFailed || isTruncated) {
        _listingCache.remove(path);
      } else {
        _listingCache.put(path, shown);
      }

      state = state.copyWith(
        currentItems: shown,
        preSortedByNameAsc: preSorted,
        isListingTruncated: isTruncated,
        isLoading: false,
        clearPartialListing: true,
        needsRefresh: listingFailed,
      );

      // Ensure the level directly above has items cached for the back gesture
      _prefetchParentIfMissing(container);

      // Async update for free space info
      unawaited(
        ref
            .read(vaultFileIoApiProvider)
            .getSpaceInfo(container)
            .then((space) {
              if (ref.mounted &&
                  generation == _loadGeneration &&
                  space != null &&
                  space.length > 1 &&
                  space[0] > 0 &&
                  space[1] >= 0) {
                state = state.copyWith(freeSpace: space[1]);
              }
            })
            .catchError((_) {}),
      );
    } catch (e) {
      if (!ref.mounted || generation != _loadGeneration) return;
      state = state.copyWith(isLoading: false, clearPartialListing: true);
      rethrow;
    }
  }

  /// Shows the first part of a big folder's listing while the rest is still
  /// being read.
  ///
  /// Only a folder that is showing nothing, or an earlier part of this same
  /// listing, takes one. A folder that already shows its previous contents
  /// (a refresh, or a revisit served from the cache) keeps them until the
  /// finished listing arrives: replacing a full list with a smaller one would
  /// make items vanish and come back. `isLoading` stays true, so everything
  /// that waits for the finished listing (revealing a new item, scrolling to
  /// one, the back-gesture preview) keeps waiting for it.
  void _showPartialListing(
    int generation,
    String path,
    List<RawEntry> partial,
    int perfT0,
  ) {
    if (!ref.mounted ||
        generation != _loadGeneration ||
        path != state.currentDirPath ||
        state.archiveContext != null) {
      return;
    }
    if (state.currentItems.isNotEmpty && state.partialListingPath != path) {
      return;
    }
    PerfTrace.count('nav.listing_partial');
    // How long the user waited to see anything: compare with nav.list_total.
    if (state.partialListingPath != path) {
      PerfTrace.end('nav.first_partial_visible', perfT0);
    }
    state = state.copyWith(
      currentItems: partial,
      preSortedByNameAsc: true,
      isLoading: true,
      partialListingPath: path,
    );
  }

  void _loadArchiveContents(String path, {BrowserLayoutMode? layoutMode}) {
    final ctx = state.archiveContext;
    if (ctx == null) return;
    final archiveRootPath = state.pathStack[ctx.pathStackEntryIndex].fatPath;
    String subPath = '';
    if (path.length > archiveRootPath.length) {
      subPath = path.substring(archiveRootPath.length);
      if (subPath.startsWith('/')) subPath = subPath.substring(1);
    }
    final items = ctx.listDirectory(subPath);
    final parsed = items.map(RawEntry.parse).toList();

    if (state.pathStack.isNotEmpty && state.pathStack.last.fatPath == path) {
      state.pathStack.last.items = List<RawEntry>.of(parsed);
      state.pathStack.last.layoutMode = layoutMode ?? state.layoutMode;
    }

    state = state.copyWith(
      currentItems: parsed,
      preSortedByNameAsc: false,
      isListingTruncated: false,
      isLoading: false,
      layoutMode: layoutMode ?? state.layoutMode,
      needsRefresh: false,
    );
  }

  /// Shared first step of opening an archive (top-level or nested): remembers
  /// the scroll position and items of the folder being left so leaving the
  /// archive lands back on the same spot (as for folders), flags the listing
  /// as loading, and returns the items to show as the preview of the parent.
  List<RawEntry>? _beginArchiveEntry(double currentScrollOffset) {
    if (state.pathStack.isNotEmpty) {
      state.pathStack.last.scrollOffset = currentScrollOffset;
      state.pathStack.last.items = List<RawEntry>.of(state.currentItems);
      state.pathStack.last.layoutMode = state.layoutMode;
    }

    final parentPreviewItems = state.currentItems.isNotEmpty
        ? List<RawEntry>.of(state.currentItems)
        : (state.pathStack.isNotEmpty && state.pathStack.last.items != null
              ? List<RawEntry>.of(state.pathStack.last.items!)
              : null);

    state = state.copyWith(isLoading: true);
    return parentPreviewItems;
  }

  /// Shared last step of opening an archive: for a password prompt it only
  /// clears the loading flag and hands the context back; otherwise it pushes
  /// the archive root onto the path stack and starts loading its contents.
  ArchiveContext _enterOpenedArchive(
    ArchiveContext ctx, {
    required String fullPath,
    required String archiveName,
    required List<RawEntry>? parentPreviewItems,
    required BrowserLayoutMode? layoutMode,
  }) {
    if (ctx.status == ArchiveOpenStatus.passphraseRequired ||
        ctx.status == ArchiveOpenStatus.wrongPassphrase) {
      state = state.copyWith(isLoading: false);
      return ctx;
    }

    final newStack = List<PathSegment>.from(state.pathStack)
      ..add(
        PathSegment(
          archiveName,
          fullPath,
          isArchiveRoot: true,
          layoutMode: layoutMode ?? state.layoutMode,
          previewItems: parentPreviewItems,
          previewLayoutMode: state.layoutMode,
        ),
      );

    state = state.copyWith(
      archiveContext: ctx,
      pathStack: newStack,
      forwardStack: const [],
      layoutMode: layoutMode ?? state.layoutMode,
      clearCurrentFilter: true,
    );
    _liveArchiveContext = ctx;

    _loadArchiveContents(fullPath, layoutMode: layoutMode);
    return ctx;
  }

  Future<ArchiveContext> openArchive(
    MountedContainer container,
    String fullPath,
    String archiveName, {
    String? passphrase,
    BrowserLayoutMode? layoutMode,
    VoidCallback? onActivity,
    double currentScrollOffset = 0.0,
  }) async {
    onActivity?.call();

    final parentPreviewItems = _beginArchiveEntry(currentScrollOffset);

    try {
      final ctx = container.isLocalStorage
          ? await ArchiveService.openLocal(
              pathOrUri: container.localPathOrUri(fullPath),
              archiveName: archiveName,
              archivePathInContainer: fullPath,
              pathStackEntryIndex: state.pathStack.length,
              passphrase: passphrase,
            )
          : await ArchiveService.open(
              container: container,
              archivePathInContainer: fullPath,
              pathStackEntryIndex: state.pathStack.length,
              passphrase: passphrase,
            );

      return _enterOpenedArchive(
        ctx,
        fullPath: fullPath,
        archiveName: archiveName,
        parentPreviewItems: parentPreviewItems,
        layoutMode: layoutMode,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  /// Opens [source] -- an entry of the archive that is currently open, already
  /// staged to a temporary file -- as an archive of its own, on top of the
  /// current one. [fullPath] is the entry's virtual path inside the current
  /// archive (the current folder plus its name), so everything inside the
  /// nested archive keeps that path as its prefix.
  ///
  /// Ownership of [source] passes to the returned context only when its
  /// status is [ArchiveOpenStatus.ok]. For a password prompt the caller keeps
  /// it and calls again with [passphrase]; if this throws, or the caller
  /// gives up, the caller releases it.
  Future<ArchiveContext> openNestedArchive(
    StagedArchiveSource source,
    String fullPath,
    String archiveName, {
    String? passphrase,
    BrowserLayoutMode? layoutMode,
    VoidCallback? onActivity,
    double currentScrollOffset = 0.0,
  }) async {
    final parent = state.archiveContext;
    if (parent == null) {
      throw StateError('No open archive to open a nested archive from');
    }
    onActivity?.call();

    final parentPreviewItems = _beginArchiveEntry(currentScrollOffset);

    try {
      final ctx = await ArchiveService.openNested(
        parent: parent,
        source: source,
        archiveName: archiveName,
        pathStackEntryIndex: state.pathStack.length,
        passphrase: passphrase,
      );

      return _enterOpenedArchive(
        ctx,
        fullPath: fullPath,
        archiveName: archiveName,
        parentPreviewItems: parentPreviewItems,
        layoutMode: layoutMode,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  /// Closes the innermost open archive. For an archive opened from inside
  /// another archive that is a step back out into the outer one, which stays
  /// open; for any other archive it leaves archive mode.
  void closeArchive() {
    final closing = state.archiveContext;
    closing?.dispose();
    final outer = closing?.parent;
    state = state.copyWith(
      archiveContext: outer,
      clearArchiveContext: outer == null,
      forwardStack: _withoutArchiveSegments(state.forwardStack),
    );
    _liveArchiveContext = outer;
  }

  /// Closes every open archive, innermost first, leaving archive mode.
  void closeAllArchives() {
    while (state.archiveContext != null) {
      closeArchive();
    }
  }

  /// Cuts [segments] at the first archive root. A closed archive's context is
  /// gone, so neither its root nor anything inside it can be walked forward
  /// into again.
  static List<PathSegment> _withoutArchiveSegments(
    List<PathSegment> segments,
  ) {
    final cut = segments.indexWhere((segment) => segment.isArchiveRoot);
    return cut < 0 ? segments : segments.sublist(0, cut);
  }

  /// The forward history after stepping back out of [removed] (in path
  /// order): they sit in front of whatever was already ahead.
  List<PathSegment> _forwardAfterBack(
    List<PathSegment> removed, {
    required bool archiveClosed,
  }) {
    final combined = [...removed, ...state.forwardStack];
    return archiveClosed ? _withoutArchiveSegments(combined) : combined;
  }

  /// The most places [FileBrowserNavigationState.backHistory] remembers.
  static const int _maxVisitHistory = 50;

  /// Set while [withHistoryStep] runs: where Back / Forward leave the two
  /// history lists, so that the navigation they perform is not recorded as a
  /// new visit.
  ({List<String> back, List<String> forward})? _historyStep;

  /// The folder [s] shows, or null inside an archive (not a place to come back
  /// to).
  static String? _placeOf(FileBrowserNavigationState s) =>
      s.inArchive ? null : s.currentDirPath;

  /// [next] with the visit history brought up to date: moving to another
  /// folder files the one left under Back and forgets Forward. Every call that
  /// changes the open folder hands its new state through here.
  FileBrowserNavigationState _withVisit(FileBrowserNavigationState next) {
    final step = _historyStep;
    if (step != null) {
      return next.copyWith(backHistory: step.back, forwardHistory: step.forward);
    }
    final from = _placeOf(state);
    final to = _placeOf(next);
    if (from == null || to == null || from == to) return next;
    final back = [...state.backHistory, from];
    if (back.length > _maxVisitHistory) back.removeAt(0);
    return next.copyWith(backHistory: back, forwardHistory: const []);
  }

  /// Runs [navigate], one of the ordinary navigation calls, as a step through
  /// the visit history: back to the newest entry of
  /// [FileBrowserNavigationState.backHistory], or forward to the nearest of
  /// [FileBrowserNavigationState.forwardHistory]. The folder left moves to the
  /// opposite list and nothing is recorded as a new visit. Does nothing (and
  /// does not call [navigate]) when there is no such step.
  void withHistoryStep({required bool back, required void Function() navigate}) {
    final here = _placeOf(state);
    if (here == null) return;
    final past = state.backHistory;
    final future = state.forwardHistory;
    if (back ? past.isEmpty : future.isEmpty) return;
    _historyStep = back
        ? (back: past.sublist(0, past.length - 1), forward: [here, ...future])
        : (back: [...past, here], forward: future.sublist(1));
    try {
      navigate();
    } finally {
      _historyStep = null;
    }
  }

  void updateArchiveContext(ArchiveContext archiveContext) {
    if (state.archiveContext == null) return;
    _liveArchiveContext = archiveContext;
    state = state.copyWith(archiveContext: archiveContext);
  }

  void enterDirectory(
    RawEntry entry, {
    required String newPath,
    BrowserLayoutMode? layoutMode,
    double currentScrollOffset = 0.0,
  }) {
    // 1. Save current folder's state and items onto its own segment
    if (state.pathStack.isNotEmpty) {
      state.pathStack.last.scrollOffset = currentScrollOffset;
      state.pathStack.last.items = List<RawEntry>.of(state.currentItems);
      state.pathStack.last.layoutMode = state.layoutMode;
    }

    // Capture parent listing as a back-gesture preview for the child segment
    final parentPreviewItems = state.currentItems.isNotEmpty
        ? List<RawEntry>.of(state.currentItems)
        : (state.pathStack.isNotEmpty && state.pathStack.last.items != null
              ? List<RawEntry>.of(state.pathStack.last.items!)
              : null);

    // 2. Create child segment
    final newSegment = PathSegment(
      entry.name,
      newPath,
      layoutMode: layoutMode ?? state.layoutMode,
      previewItems: parentPreviewItems,
      previewLayoutMode: state.layoutMode,
    );

    final newStack = List<PathSegment>.from(state.pathStack)..add(newSegment);

    // Re-entering the folder that was next in the forward history keeps the
    // rest of it; entering anything else starts a new branch and overwrites
    // the old forward path.
    final forward = state.forwardStack;
    final followsForward = forward.isNotEmpty && forward.first.fatPath == newPath;

    // A folder listed before opens straight onto its remembered entries; the
    // listing the caller starts next confirms or corrects them. One never
    // listed before still starts empty with a spinner.
    final cached = _cachedListing(newPath);

    state = _withVisit(
      state.copyWith(
        pathStack: newStack,
        forwardStack: followsForward ? forward.sublist(1) : const [],
        currentItems: cached ?? const [],
        preSortedByNameAsc: false,
        clearCurrentFilter: true,
        isLoading: cached == null,
        layoutMode: layoutMode ?? state.layoutMode,
      ),
    );
  }

  String? navigateUp({BrowserLayoutMode? layoutMode}) {
    if (state.atRoot) return null;

    final removed = state.pathStack.last;
    final ctx = state.archiveContext;
    final closesArchive =
        ctx != null && state.pathStack.length - 1 <= ctx.pathStackEntryIndex;
    if (closesArchive) {
      closeArchive();
    }

    final newStack = List<PathSegment>.from(state.pathStack)..removeLast();
    final targetSegment = newStack.last;
    final newPath = targetSegment.fatPath;

    // Immediately restore cached items from the parent segment
    final restoredItems = _restorableItems(targetSegment);

    state = _withVisit(
      state.copyWith(
        pathStack: newStack,
        forwardStack: _forwardAfterBack([removed], archiveClosed: closesArchive),
        currentItems: List<RawEntry>.of(restoredItems),
        preSortedByNameAsc:
            targetSegment.items != null && targetSegment.preSortedByNameAsc,
        clearCurrentFilter: true,
        isLoading: restoredItems.isEmpty,
        layoutMode: layoutMode ?? targetSegment.layoutMode ?? state.layoutMode,
      ),
    );

    return newPath;
  }

  String? jumpTo(int index, {BrowserLayoutMode? layoutMode}) {
    if (index >= state.pathStack.length - 1 || index < 0) return null;

    final removed = state.pathStack.sublist(index + 1);
    // A jump can leave several nested archives at once (back to a folder
    // outside all of them), so close every one whose root is being left.
    var closesArchive = false;
    while (state.archiveContext != null &&
        index < state.archiveContext!.pathStackEntryIndex) {
      closeArchive();
      closesArchive = true;
    }

    final targetSegment = state.pathStack[index];
    final newStack = state.pathStack.sublist(0, index + 1);
    final newPath = targetSegment.fatPath;
    final restoredItems = _restorableItems(targetSegment);

    state = _withVisit(
      state.copyWith(
        pathStack: newStack,
        forwardStack: _forwardAfterBack(removed, archiveClosed: closesArchive),
        currentItems: List<RawEntry>.of(restoredItems),
        preSortedByNameAsc:
            targetSegment.items != null && targetSegment.preSortedByNameAsc,
        clearCurrentFilter: true,
        isLoading: restoredItems.isEmpty,
        layoutMode: layoutMode ?? targetSegment.layoutMode ?? state.layoutMode,
      ),
    );

    return newPath;
  }

  /// Walks [steps] segments forward through the retained forward history
  /// (1 = the nearest one, i.e. the folder just left) and returns the path to
  /// load, or null when there is no such history.
  String? navigateForward(int steps, {BrowserLayoutMode? layoutMode}) {
    final forward = state.forwardStack;
    if (steps <= 0 || steps > forward.length) return null;

    final moved = forward.sublist(0, steps);
    final target = moved.last;
    final restoredItems = _restorableItems(target);

    state = _withVisit(
      state.copyWith(
        pathStack: [...state.pathStack, ...moved],
        forwardStack: forward.sublist(steps),
        currentItems: List<RawEntry>.of(restoredItems),
        preSortedByNameAsc: target.items != null && target.preSortedByNameAsc,
        clearCurrentFilter: true,
        isLoading: restoredItems.isEmpty,
        layoutMode: layoutMode ?? target.layoutMode ?? state.layoutMode,
      ),
    );

    return target.fatPath;
  }

  String navigateToPath(
    MountedContainer container,
    String fullPath, {
    required bool isDir,
    required String rootLabel,
    BrowserLayoutMode? layoutMode,
    BrowserLayoutMode Function(String path)? resolveLayoutMode,
    VoidCallback? onActivity,
  }) {
    onActivity?.call();
    closeAllArchives();

    // Preserve any segments that were already visited so their cached items stay intact
    final existingByPath = {
      for (final seg in state.pathStack) seg.fatPath: seg,
    };

    PathSegment makeOrReuse(String label, String fatPath) {
      final effectiveMode = resolveLayoutMode?.call(fatPath) ?? layoutMode;
      if (existingByPath.containsKey(fatPath)) {
        final existing = existingByPath[fatPath]!;
        if (effectiveMode != null) existing.layoutMode = effectiveMode;
        return existing;
      }
      return PathSegment(label, fatPath, layoutMode: effectiveMode);
    }

    final segments = fullPath.isEmpty ? <String>[] : fullPath.split('/');

    if (isDir) {
      final newStack = [makeOrReuse(rootLabel, '')];
      String current = '';
      for (final seg in segments) {
        current = current.isEmpty ? seg : '$current/$seg';
        newStack.add(makeOrReuse(seg, current));
      }
      state = _withVisit(
        state.copyWith(
          pathStack: newStack,
          forwardStack: const [],
          currentItems: const [],
          clearCurrentFilter: true,
          isLoading: true,
          layoutMode: layoutMode ?? state.layoutMode,
        ),
      );

      // Preload parent in background so swiping back displays the parent layout immediately
      _prefetchParentIfMissing(container);
      return current;
    } else {
      final parentPath = segments.length > 1
          ? segments.sublist(0, segments.length - 1).join('/')
          : '';
      final newStack = [makeOrReuse(rootLabel, '')];
      if (parentPath.isNotEmpty) {
        final parentSegments = parentPath.split('/');
        String current = '';
        for (final seg in parentSegments) {
          current = current.isEmpty ? seg : '$current/$seg';
          newStack.add(makeOrReuse(seg, current));
        }
      }
      state = _withVisit(
        state.copyWith(
          pathStack: newStack,
          forwardStack: const [],
          currentItems: const [],
          clearCurrentFilter: true,
          isLoading: true,
          layoutMode: layoutMode ?? state.layoutMode,
        ),
      );

      _prefetchParentIfMissing(container);
      return parentPath;
    }
  }

  bool startBackGesture(double progress, {BrowserLayoutMode? layoutMode}) {
    if (state.atRoot) return false;

    // Read the parent segment we are swiping back to (length - 2)
    final targetSegment = state.pathStack[state.pathStack.length - 2];
    final currentSegment = state.pathStack.last;
    final atRootAfterBack = state.pathStack.length == 2;
    final effectiveLayoutMode =
        layoutMode ??
        currentSegment.previewLayoutMode ??
        targetSegment.layoutMode ??
        state.layoutMode;

    final previewItems = currentSegment.previewItems ?? targetSegment.items;

    state = state.copyWith(
      backGestureProgress: progress,
      backGesturePreviewItems: previewItems != null
          ? List<RawEntry>.of(previewItems)
          : null,
      backGesturePreviewLayoutMode: effectiveLayoutMode,
      backGesturePreviewDirPath: targetSegment.fatPath,
      backGesturePreviewAtRoot: atRootAfterBack,
    );
    return true;
  }

  void updateBackGestureProgress(double progress) {
    state = state.copyWith(backGestureProgress: progress);
  }

  void cancelBackGesture() {
    state = state.copyWith(clearBackGesturePreview: true);
  }

  void commitBackGesture() {
    state = state.copyWith(backGestureProgress: 1.0);
  }

  void clearBackGesturePreview() {
    state = state.copyWith(clearBackGesturePreview: true);
  }
}
