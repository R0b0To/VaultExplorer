import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_screen.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tools/widgets/workspace_tool_opener_scope.dart';

/// Opens the Authenticator: as a workspace tab on desktop, so the sidebar and
/// the tab strip stay in place, and as a pushed screen elsewhere.
void openAuthenticator(BuildContext context) {
  final opener = PlatformFeatures.isDesktop
      ? WorkspaceToolOpenerScope.maybeOf(context)
      : null;
  if (opener != null) {
    opener.onOpenToolTab(ToolType.authenticator);
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const AuthenticatorScreen()),
  );
}
