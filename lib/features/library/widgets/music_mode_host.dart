import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_engine_binding.dart'
    show isDesktopEngineTarget;
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/library/controllers/library_providers.dart';
import 'package:vaultexplorer/features/library/controllers/music_mode.dart';
import 'package:vaultexplorer/features/library/widgets/music_library_body.dart';
import 'package:vaultexplorer/features/library/widgets/music_mini_player.dart';

/// Wraps one file manager tab's content and adds music mode to it.
///
/// Music mode belongs to the tab: another tab on the same location can stay on
/// the file listing (or be in gallery mode) while this one shows the library.
///
/// With the mode off [child] (the normal file listing) fills the space exactly
/// as before. With it on, the Albums / Artists / Genres / Tracks views replace
/// the listing and a mini player appears above the music mode toolbar while
/// music plays. The listing is kept alive underneath, so its folder, selection
/// and scroll position are restored when music mode is turned off.
///
/// The library is shared: every tab with music mode on feeds the same merged
/// library (see `MusicHub`), so a vault and the phone's music appear together,
/// and two tabs on the same location share one scan. A location's library exists
/// only while at least one tab holds it with the mode on; leaving music mode in
/// the last such tab, closing it or locking the vault drops it from memory.
class MusicModeHost extends ConsumerStatefulWidget {
  final MountedContainer container;

  /// The tab this host belongs to; its music mode entry is keyed by it.
  final TabId tabId;
  final Widget child;

  const MusicModeHost({
    super.key,
    required this.container,
    required this.tabId,
    required this.child,
  });

  @override
  ConsumerState<MusicModeHost> createState() => _MusicModeHostState();
}

class _MusicModeHostState extends ConsumerState<MusicModeHost> {
  late final MusicModeRegistry _registry;
  late final MusicModeEntry _entry;
  late final MusicLibrary _library;

  bool _attached = false;

  @override
  void initState() {
    super.initState();
    _registry = ref.read(musicModeRegistryProvider);
    _library = ref.read(musicLibraryProvider);
    _entry = _registry.acquire(widget.container, widget.tabId);
    _entry.addListener(_onEntryChanged);
    _syncLibrary();
  }

  @override
  void dispose() {
    _entry.removeListener(_onEntryChanged);
    _detach();
    _registry.release(widget.container, widget.tabId);
    super.dispose();
  }

  void _onEntryChanged() {
    if (!mounted) return;
    _syncLibrary();
    setState(() {});
  }

  /// Joins, leaves or re-scopes the shared library to match the saved config.
  void _syncLibrary() {
    final config = _entry.config;
    if (config.enabled && !_attached) {
      _attached = true;
      _library.hub.attach(widget.container, folders: config.folders);
      unawaited(_library.covers.loadCustom(widget.container));
    } else if (!config.enabled && _attached) {
      _detach();
    } else if (config.enabled && _attached) {
      unawaited(_library.hub.setFolders(widget.container, config.folders));
    }
  }

  void _detach() {
    if (!_attached) return;
    _attached = false;
    _library.hub.detach(widget.container);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _entry.config.enabled;
    final showLibrary = _entry.libraryVisible && _attached;
    // Whether music mode is on is only known once its saved setting has been
    // read from the container, or this device remembers it was off. Until
    // then the file listing stays mounted (so it keeps loading) but is
    // covered, so a vault that opens in music mode never flashes the file
    // manager first.
    final awaitingConfig = _entry.pendingView;

    // The music mode toolbar is supplied through the file manager's bottom
    // toolbar slot, so it takes layout space instead of covering this content.
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: HeroMode(
                  enabled: !showLibrary,
                  child: Offstage(
                    offstage: showLibrary,
                    child: TickerMode(
                      enabled: !showLibrary,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
              if (awaitingConfig)
                Positioned.fill(
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ),
              if (showLibrary)
                Positioned.fill(
                  child: MusicLibraryBody(
                    container: widget.container,
                    library: _library,
                    entry: _entry,
                    tabId: widget.tabId,
                  ),
                ),
            ],
          ),
        ),
        // On Android audio that outlives its viewer is steered from the media
        // notification, so the bar is only needed with music mode on. Linux and
        // Windows have no such notification: the bar is the only control for
        // music kept playing after its viewer was closed, so it shows whether
        // or not music mode is on (it falls back to the file name for tracks
        // the library does not know, and is empty when nothing plays).
        if (enabled || isDesktopEngineTarget)
          MusicMiniPlayer(hub: _library.hub, covers: _library.covers)
        else
          const SizedBox.shrink(),
      ],
    );
  }
}
