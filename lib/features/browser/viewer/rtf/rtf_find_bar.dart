import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/features/browser/viewer/widgets/editor_find_panel.dart';

/// State of "find in page" for an RTF document: whether the bar is open, the
/// query, and which match is current.
///
/// The view that draws the document reads [query], [caseSensitive] and
/// [currentIndex], and answers with [reportMatches]. A screen opens the bar
/// with [open] (its toolbar button; Ctrl+F is handled by the view).
class RtfFindController extends ChangeNotifier {
  RtfFindController() {
    input.addListener(_onInputChanged);
  }

  /// The find field's text and focus. Owned here so opening the bar can put
  /// the cursor in it.
  final TextEditingController input = TextEditingController();
  final FocusNode inputFocus = FocusNode(debugLabel: 'RtfFindBar');

  bool _open = false;
  bool _caseSensitive = false;
  String _query = '';
  int _currentIndex = 0;
  int _matchCount = 0;

  bool get isOpen => _open;
  bool get caseSensitive => _caseSensitive;
  String get query => _query;

  /// The current match, counted from 0. Meaningful when [matchCount] > 0.
  int get currentIndex => _currentIndex;
  int get matchCount => _matchCount;

  void _onInputChanged() {
    if (input.text == _query) return; // a selection or cursor move
    _query = input.text;
    _currentIndex = 0;
    if (_query.isEmpty) _matchCount = 0;
    notifyListeners();
  }

  /// Shows the bar (or, if it is already showing, goes back to its field)
  /// with the previous query selected, ready to be typed over.
  void open() {
    final wasOpen = _open;
    _open = true;
    input.selection = TextSelection(baseOffset: 0, extentOffset: input.text.length);
    inputFocus.requestFocus();
    if (!wasOpen) notifyListeners();
  }

  /// Hides the bar and the highlights. The query is kept for next time.
  void close() {
    if (!_open) return;
    _open = false;
    notifyListeners();
  }

  void toggleCaseSensitive() {
    _caseSensitive = !_caseSensitive;
    _currentIndex = 0;
    notifyListeners();
  }

  /// To the next match, from the last one round to the first.
  void next() => _step(1);

  /// To the previous match, from the first one round to the last.
  void previous() => _step(-1);

  void _step(int by) {
    if (!_open || _matchCount == 0) return;
    _currentIndex = (_currentIndex + by) % _matchCount;
    notifyListeners();
  }

  /// The view's answer to a new query: how many matches it found.
  void reportMatches(int count) {
    final index = count == 0 ? 0 : _currentIndex.clamp(0, count - 1);
    if (count == _matchCount && index == _currentIndex) return;
    _matchCount = count;
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    input.removeListener(_onInputChanged);
    input.dispose();
    inputFocus.dispose();
    super.dispose();
  }
}

/// The find bar of the RTF viewer.
///
/// The text editor's find bar (`EditorFindPanel`) without what a read-only,
/// rendered document has no use for: replace, and regular expressions. Same
/// place (docked above the page), same controls in the same order, same
/// strings, same keys: Enter for the next match, Shift+Enter for the previous
/// one, Escape to close.
class RtfFindBar extends StatelessWidget {
  const RtfFindBar({super.key, required this.controller, required this.onClose});

  final RtfFindController controller;

  /// Close button and Escape. The owner closes the controller and decides
  /// where the keyboard focus goes.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final matchCount = controller.matchCount;
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): onClose,
            const SingleActivator(LogicalKeyboardKey.enter, shift: true): controller.previous,
          },
          child: Material(
            color: cs.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              child: SizedBox(
                height: 40,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        enableIMEPersonalizedLearning: false,
                        controller: controller.input,
                        focusNode: controller.inputFocus,
                        autofocus: true,
                        autocorrect: false,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: context.l10n.textEditorFindHint,
                        ),
                        // Enter steps on and keeps the cursor in the field.
                        onEditingComplete: () {},
                        onSubmitted: (_) {
                          controller.next();
                          controller.inputFocus.requestFocus();
                        },
                      ),
                    ),
                    if (controller.query.isNotEmpty) ...[
                      Text(
                        matchCount == 0
                            ? context.l10n.textEditorNoMatches
                            : '${controller.currentIndex + 1}/$matchCount',
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(width: 4),
                    ],
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      tooltip: context.l10n.textEditorPreviousMatchTooltip,
                      onPressed: matchCount > 0 ? controller.previous : null,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      tooltip: context.l10n.textEditorNextMatchTooltip,
                      onPressed: matchCount > 0 ? controller.next : null,
                    ),
                    FindToggleChip(
                      label: 'Aa',
                      active: controller.caseSensitive,
                      tooltip: context.l10n.textEditorCaseSensitiveTooltip,
                      onTap: controller.toggleCaseSensitive,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded),
                      tooltip: context.l10n.textEditorCloseFindTooltip,
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
