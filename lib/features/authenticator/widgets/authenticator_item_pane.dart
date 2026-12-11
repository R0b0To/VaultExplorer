import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_registry_controller.dart';
import 'package:vaultexplorer/features/vault_item/vault_item_detail_screen.dart';

/// The detail side of the desktop Authenticator tab: the item's own detail and
/// edit pages, shown beside the code list in a navigator of their own.
///
/// Give it a new [navigatorKey] (and a key derived from it) for each item.
class AuthenticatorItemPane extends StatefulWidget {
  const AuthenticatorItemPane({
    super.key,
    required this.navigatorKey,
    required this.entry,
    required this.onPagePopped,
  });

  static const itemRouteName = 'authenticator-item';

  final GlobalKey<NavigatorState> navigatorKey;
  final TotpVaultEntry entry;

  /// A page in the pane closed; `closed` means the item page itself did.
  final void Function(bool closed) onPagePopped;

  @override
  State<AuthenticatorItemPane> createState() => _AuthenticatorItemPaneState();
}

class _AuthenticatorItemPaneState extends State<AuthenticatorItemPane> {
  late final List<NavigatorObserver> _observers = [
    _PopObserver((closed) => widget.onPagePopped(closed)),
  ];

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return Navigator(
      key: widget.navigatorKey,
      observers: _observers,
      onGenerateInitialRoutes: (navigator, initialRoute) => [
        // Something to land on when the item page pops itself (delete).
        MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
        MaterialPageRoute<bool>(
          settings: const RouteSettings(
            name: AuthenticatorItemPane.itemRouteName,
          ),
          builder: (_) => VaultItemDetailScreen(
            container: entry.container,
            item: entry.item,
            filePath: entry.relativePath,
          ),
        ),
      ],
    );
  }
}

class _PopObserver extends NavigatorObserver {
  _PopObserver(this.onPagePopped);

  final void Function(bool closed) onPagePopped;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Menus are routes too; only pages matter here.
    if (route is PageRoute) onPagePopped(previousRoute?.isFirst ?? true);
  }
}
