import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/layout/adaptive_page_route.dart';

/// The route for a single-purpose page such as a password item. On desktop it
/// opens as a centred panel, so the sidebar and tabs stay visible behind it.
/// Elsewhere, and inside a pane that has its own navigator (the detail side of
/// the Authenticator tab), it is an ordinary page route.
Route<T> desktopPanelRoute<T>(BuildContext context, WidgetBuilder builder) {
  final inPane =
      Navigator.of(context) != Navigator.of(context, rootNavigator: true);
  if (!PlatformFeatures.isDesktop || inPane) {
    return MaterialPageRoute<T>(builder: builder);
  }
  return adaptivePageRoute<T>(
    context,
    builder: builder,
    dialogWidth: 600,
    dialogHeight: 720,
  );
}
