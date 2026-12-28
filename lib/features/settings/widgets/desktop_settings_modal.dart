import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart'
    show CaptionTitleHostedScope;
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart'
    show DesktopModalCard, showDesktopModal;
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tabs/widgets/workspace_tool_opener_scope.dart';

ModalRoute<dynamic>? _activeSettingsModalRoute;

/// Returns whether the desktop Settings modal overlay is currently open.
bool get isDesktopSettingsModalOpen =>
    _activeSettingsModalRoute?.isActive ?? false;

/// Opens Settings as an in-app modal on desktop windows: a centered card with
/// backdrop blur while the window has room around it, and the whole window
/// under the title bar, once it does not. The window's
/// title bar stays usable either way, and the modal follows the window as it
/// is resized. On mobile it is a full-screen route push.
Future<void> showDesktopSettingsModal(
  BuildContext context, {
  void Function(ToolType toolType, {Map<String, dynamic>? args})? onOpenToolTab,
}) async {
  final platform = Theme.of(context).platform;
  final isDesktop =
      platform == TargetPlatform.windows ||
      platform == TargetPlatform.linux ||
      platform == TargetPlatform.macOS;
  if (!isDesktop) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const SkinAreaScope(
          area: SkinArea.settings,
          child: AppSettingsScreen(),
        ),
      ),
    );
    return;
  }

  if (isDesktopSettingsModalOpen) return;
  final resolvedOpenToolTab =
      onOpenToolTab ?? WorkspaceToolOpenerScope.maybeOf(context)?.onOpenToolTab;
  final previous = _activeSettingsModalRoute;
  try {
    await showDesktopModal<void>(
      context,
      builder: (dialogContext, captionInset) => _DesktopSettingsModalDialog(
        captionInset: captionInset,
        onOpenToolTab: resolvedOpenToolTab,
      ),
    );
  } finally {
    if (_activeSettingsModalRoute != previous) {
      _activeSettingsModalRoute = null;
    }
  }
}

class _DesktopSettingsModalDialog extends StatefulWidget {
  const _DesktopSettingsModalDialog({
    required this.captionInset,
    this.onOpenToolTab,
  });

  /// Height of the window's caption row, which the card stays clear of.
  final double captionInset;
  final void Function(ToolType toolType, {Map<String, dynamic>? args})?
      onOpenToolTab;

  @override
  State<_DesktopSettingsModalDialog> createState() =>
      _DesktopSettingsModalDialogState();
}

class _DesktopSettingsModalDialogState
    extends State<_DesktopSettingsModalDialog> {
  final SettingsModalController _controller = SettingsModalController();
  final GlobalKey<NavigatorState> _pageNavKey = GlobalKey<NavigatorState>();
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _activeSettingsModalRoute = _route;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    if (_activeSettingsModalRoute == _route) {
      _activeSettingsModalRoute = null;
    }
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    if (event.logicalKey != LogicalKeyboardKey.escape) return false;
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    _handleDismiss(context);
    return true;
  }

  /// Esc: leave a sub-screen of the detail pane first, then a page pushed in
  /// the card (the narrow layout opens each category as one), then the modal.
  void _handleDismiss(BuildContext context) {
    if (_controller.maybePopDetail()) return;
    final pageNav = _pageNavKey.currentState;
    if (pageNav != null && pageNav.canPop()) {
      pageNav.maybePop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    final pageNavigator = Navigator(
      key: _pageNavKey,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => AppSettingsScreen(
          embeddedInModal: true,
          modalController: _controller,
        ),
      ),
    );
    final hostedChild = widget.onOpenToolTab == null
        ? pageNavigator
        : WorkspaceToolOpenerScope(
            onOpenToolTab: (toolType, {args}) {
              Navigator.of(context).pop();
              widget.onOpenToolTab!(toolType, args: args);
            },
            child: pageNavigator,
          );

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _handleDismiss(context);
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: DesktopModalCard(
            captionInset: widget.captionInset,
            maxWidth: 950,
            maxHeight: 700,
            child: Column(
              children: [
                Container(
                  height: 52,
                  padding: const EdgeInsets.only(left: 20, right: 12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    border: Border(
                      bottom: BorderSide(
                        color: cs.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.settings_rounded, size: 20, color: cs.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.appSettingsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SkinAreaScope(
                    area: SkinArea.settings,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final media = MediaQuery.of(context);
                        return MediaQuery(
                          data: media.copyWith(
                            size: Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                            padding: EdgeInsets.zero,
                            viewPadding: EdgeInsets.zero,
                          ),
                          // The card is not a window of its own, so the pages
                          // opened from the narrow category list keep their
                          // app bar (with its back arrow) inside the card.
                          child: CaptionTitleHostedScope(
                            child: hostedChild,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
