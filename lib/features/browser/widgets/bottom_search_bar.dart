import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';

/// Search field pinned above the on-screen keyboard, docked at the bottom of the screen.
class BottomSearchBar extends StatefulWidget {
  final String initialQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  final bool isDeepSearch;
  final ValueChanged<bool>? onDeepSearchToggle;
  final bool isSearchingSubfolders;

  /// Overrides the default hint, which assumes a folder search. Screens that
  /// search something else (a category's files across storages) pass their own.
  final String? hintText;

  const BottomSearchBar({
    super.key,
    required this.initialQuery,
    required this.onChanged,
    required this.onClose,
    this.isDeepSearch = false,
    this.onDeepSearchToggle,
    this.isSearchingSubfolders = false,
    this.hintText,
  });

  @override
  State<BottomSearchBar> createState() => _BottomSearchBarState();
}

class _BottomSearchBarState extends State<BottomSearchBar> {
  late final TextEditingController _ctrl;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mediaQueryPadding = MediaQuery.paddingOf(context);
    final mediaQueryViewInsets = MediaQuery.viewInsetsOf(context);
    final view = View.of(context);
    final rootNavInset = view.padding.bottom / view.devicePixelRatio;
    final keyboardInset = math.max(
      mediaQueryViewInsets.bottom,
      view.viewInsets.bottom / view.devicePixelRatio,
    );
    // When the keyboard is dismissed, the search bar must sit above the
    // system navigation bar (such as the 3-button navigation bar). If an
    // ancestor widget or Scaffold stripped padding.bottom, fall back to
    // the root window's physical navigation inset so the bar is never
    // obscured behind the 3 buttons. When the keyboard is up, its inset
    // already covers the navigation bar, so no additional nav inset is added.
    final systemNavBar = keyboardInset == 0
        ? math.max(mediaQueryPadding.bottom, rootNavInset)
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: keyboardInset + systemNavBar + 8,
        left: 8,
        right: 8,
      ),
      child: Material(
        elevation: 6,
        color: cs.surfaceContainerHigh,
        shape: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                tooltip: context.l10n.closeSearchTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: widget.onClose,
              ),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focusNode,
                  // enableSuggestions: false is deliberately NOT set here.
                  // On Android, Flutter's engine can only make IMEs
                  // (Gboard, Samsung Keyboard, ...) actually honor "no
                  // suggestions" by setting the native
                  // TYPE_TEXT_VARIATION_VISIBLE_PASSWORD input flag under
                  // the hood (flutter/engine#46037). Keyboards treat that
                  // as a password field and swap to a reduced layout --
                  // no emoji key, no suggestion strip, sometimes no
                  // autocapitalization -- instead of the normal keyboard
                  // every other text field in the app gets. Search gains
                  // little from suppressing suggestions, so it's left on;
                  // autocorrect alone is enough to stop it "correcting"
                  // a real filename mid-search.
                  //
                  // enableIMEPersonalizedLearning: false is the setting that does
                  // keep the keyboard from learning what is typed here (it sets
                  // IME_FLAG_NO_PERSONALIZED_LEARNING, "incognito" mode) without
                  // that reduced password layout. File names and search terms
                  // from inside a vault should not end up in the keyboard's own
                  // dictionary, which lives outside the app.
                  enableIMEPersonalizedLearning: false,
                  autocorrect: false,
                  onChanged: widget.onChanged,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText:
                        widget.hintText ??
                        (widget.isDeepSearch
                            ? context.l10n.searchInSubfoldersHint
                            : context.l10n.searchInThisFolderHint),
                    hintStyle: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              if (widget.isSearchingSubfolders)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  ),
                ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _ctrl,
                builder: (context, value, child) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    tooltip: context.l10n.clearTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _ctrl.clear();
                      widget.onChanged('');
                    },
                  );
                },
              ),
              if (widget.onDeepSearchToggle != null)
                Tooltip(
                  message: widget.isDeepSearch
                      ? context.l10n.deepSearchEnabledTooltip
                      : context.l10n.deepSearchDisabledTooltip,
                  child: IconButton(
                    icon: Icon(
                      widget.isDeepSearch
                          ? Icons.account_tree_rounded
                          : Icons.account_tree_outlined,
                      color: widget.isDeepSearch ? cs.primary : cs.onSurfaceVariant,
                      size: 20,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        widget.onDeepSearchToggle!(!widget.isDeepSearch),
                  ),
                ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}