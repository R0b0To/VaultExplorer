import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';

ModalRoute<dynamic>? _activeSettingsModalRoute;

/// Returns whether the desktop Settings modal overlay is currently open.
bool get isDesktopSettingsModalOpen =>
    _activeSettingsModalRoute?.isActive ?? false;

/// Opens Settings as an in-app centered modal card with backdrop blur on
/// desktop windows (`width >= 700`), falling back to a full-screen route push
/// on mobile or narrow layouts.
Future<void> showDesktopSettingsModal(BuildContext context) async {
  final platform = Theme.of(context).platform;
  final isDesktop =
      platform == TargetPlatform.windows ||
      platform == TargetPlatform.linux ||
      platform == TargetPlatform.macOS;
  final screenSize = MediaQuery.sizeOf(context);
  if (!isDesktop || screenSize.width < 700) {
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
  final previous = _activeSettingsModalRoute;
  try {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, _, _) => const _DesktopSettingsModalDialog(),
      transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final sigma = 8.0 * curved.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (sigma > 0.05)
              IgnorePointer(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: const SizedBox.expand(),
                ),
              ),
            FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  } finally {
    if (_activeSettingsModalRoute != previous) {
      _activeSettingsModalRoute = null;
    }
  }
}

class _DesktopSettingsModalDialog extends StatefulWidget {
  const _DesktopSettingsModalDialog();

  @override
  State<_DesktopSettingsModalDialog> createState() =>
      _DesktopSettingsModalDialogState();
}

class _DesktopSettingsModalDialogState
    extends State<_DesktopSettingsModalDialog> {
  final SettingsModalController _controller = SettingsModalController();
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

  void _handleDismiss(BuildContext context) {
    if (_controller.maybePopDetail()) return;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final viewport = MediaQuery.sizeOf(context);
    final availWidth = math.max(320.0, viewport.width - 48);
    final availHeight = math.max(320.0, viewport.height - 48);
    final minW = math.min(700.0, availWidth);
    final maxW = math.min(950.0, availWidth);
    final minH = math.min(500.0, availHeight);
    final maxH = math.min(700.0, availHeight);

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
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minW,
                    maxWidth: maxW,
                    minHeight: minH,
                    maxHeight: maxH,
                  ),
                  child: Material(
                    color: cs.surface,
                    elevation: 12,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cs.outlineVariant),
                    ),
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
                              Icon(
                                Icons.settings_rounded,
                                size: 20,
                                color: cs.primary,
                              ),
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
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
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
                                  child: AppSettingsScreen(
                                    embeddedInModal: true,
                                    modalController: _controller,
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
            ),
          ),
        ),
      ),
    );
  }
}
