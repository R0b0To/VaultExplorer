import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the desktop file manager's preview pane is folded away, kept per
/// window (by the id of the window's view).
///
/// Every window shares one provider scope, so a single app-wide flag would
/// fold or unfold the preview in all of them at once. A window instead owns
/// its own value here; the app-wide setting (`desktopPreviewPaneCollapsed`)
/// only decides what a window starts with and what the next one opens with:
/// the last choice made in any window.
final previewPaneCollapsedByWindowProvider =
    NotifierProvider<PreviewPaneCollapsedByWindow, Map<int, bool>>(
      PreviewPaneCollapsedByWindow.new,
    );

class PreviewPaneCollapsedByWindow extends Notifier<Map<int, bool>> {
  @override
  Map<int, bool> build() => const <int, bool>{};

  /// Records [collapsed] as [viewId]'s own choice.
  void set(int viewId, bool collapsed) {
    if (state[viewId] == collapsed) return;
    state = <int, bool>{...state, viewId: collapsed};
  }

  /// Gives [viewId] a value of its own, taken from the app-wide default, when
  /// it has none yet. From then on a change made in another window leaves it
  /// as it is.
  void seed(int viewId, bool collapsed) {
    if (state.containsKey(viewId)) return;
    state = <int, bool>{...state, viewId: collapsed};
  }
}
