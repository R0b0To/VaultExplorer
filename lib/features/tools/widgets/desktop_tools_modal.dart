import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_page_modal.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tools/tools_screen.dart';

/// Opens the Tools catalog as a modal on desktop, the way Settings opens, instead
/// of as a page of its own: a centered card while the window has room around it,
/// the whole window under the title bar once it does not. On a phone it is the
/// full-screen page it has always been.
///
/// The catalog is a launcher: choosing a tool closes the card and opens the
/// tool through [onOpenToolTab] (a workspace tab). Without it the tool opens
/// inside the card, with a back arrow to return to the catalog.
Future<void> showDesktopToolsModal(
  BuildContext context, {
  required ValueListenable<List<MountedContainer>> mountedContainers,
  ValueListenable<MountedContainer?>? localStorageContainer,
  void Function(ToolType toolType, {Map<String, dynamic>? args})? onOpenToolTab,
  ValueChanged<MountedContainer>? onOpenInBrowser,
  ValueChanged<int>? onNavigateTab,
}) {
  return showDesktopPageModal(
    context,
    // Room for three columns of tools.
    maxWidth: 1120,
    maxHeight: 640,
    builder: (pageContext, close) {
      // In the modal: close it. Pushed as a page (a phone): pop it.
      void leave() {
        if (close != null) {
          close();
        } else if (Navigator.of(pageContext).canPop()) {
          Navigator.of(pageContext).pop();
        }
      }

      return SkinAreaScope(
        area: SkinArea.tools,
        child: ToolsScreen(
          mountedContainers: mountedContainers,
          localStorageContainer: localStorageContainer,
          onNavigateTab: onNavigateTab,
          onClose: close,
          onOpenToolTab: onOpenToolTab == null
              ? null
              : (toolType, {args}) {
                  leave();
                  onOpenToolTab(toolType, args: args);
                },
          onOpenInBrowser: onOpenInBrowser == null
              ? null
              : (container) {
                  leave();
                  onOpenInBrowser(container);
                },
        ),
      );
    },
  );
}
