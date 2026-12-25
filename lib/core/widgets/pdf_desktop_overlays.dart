import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/pdf_desktop_text_controller.dart';

/// The selection and search highlights of one page, painted over its picture.
class PdfPageHighlights extends StatefulWidget {
  const PdfPageHighlights({
    super.key,
    required this.controller,
    required this.page,
  });

  final PdfDesktopTextController controller;
  final int page;

  @override
  State<PdfPageHighlights> createState() => _PdfPageHighlightsState();
}

class _PdfPageHighlightsState extends State<PdfPageHighlights> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensure(widget.page);
  }

  @override
  void didUpdateWidget(covariant PdfPageHighlights oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page ||
        oldWidget.controller != widget.controller) {
      widget.controller.ensure(widget.page);
    }
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _HighlightPainter(widget.controller, widget.page));
}

class _HighlightPainter extends CustomPainter {
  _HighlightPainter(this.controller, this.page) : super(repaint: controller);

  final PdfDesktopTextController controller;
  final int page;

  // Fixed colours: pages are paper, whatever the app's theme.
  static const _selection = Color(0x663D82F0);
  static const _match = Color(0x66FFD600);
  static const _currentMatch = Color(0x99FF7A00);

  @override
  void paint(Canvas canvas, Size size) {
    final text = controller.placed(page);
    if (text == null) return;

    void fill(int start, int end, Color color) {
      final paint = Paint()..color = color;
      for (final r in text.rectsBetween(start, end)) {
        canvas.drawRect(
          Rect.fromLTRB(
            r.left * size.width,
            r.top * size.height,
            r.right * size.width,
            r.bottom * size.height,
          ),
          paint,
        );
      }
    }

    final current = controller.currentMatch;
    for (final m in controller.matchesOn(page)) {
      fill(m.start, m.end, m == current ? _currentMatch : _match);
    }
    final selected = controller.selectedRange(page);
    if (selected != null) fill(selected.start, selected.end, _selection);
  }

  @override
  bool shouldRepaint(covariant _HighlightPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.page != page;
}

/// "Find in file": a small bar over the top right of the document.
class PdfFindBar extends StatelessWidget {
  const PdfFindBar({
    super.key,
    required this.controller,
    required this.text,
    required this.focusNode,
    required this.onChanged,
    required this.onStep,
    required this.onClose,
  });

  final PdfDesktopTextController controller;
  final TextEditingController text;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  /// 1 for the next match, -1 for the previous one.
  final ValueChanged<int> onStep;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(10),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              child: TextField(
                enableIMEPersonalizedLearning: false,
                enableSuggestions: false,
                autocorrect: false,
                controller: text,
                focusNode: focusNode,
                autofocus: true,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: l10n.textEditorFindTooltip,
                ),
                onChanged: onChanged,
                // Given so that Enter leaves the cursor in the field.
                onEditingComplete: () {},
                onSubmitted: (_) =>
                    onStep(HardwareKeyboard.instance.isShiftPressed ? -1 : 1),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final count = controller.matchCount;
                final String label;
                if (count > 0) {
                  label = l10n.xOfYCounter(controller.currentNumber, count);
                } else if (controller.query.trim().isNotEmpty &&
                    !controller.isSearching) {
                  label = l10n.textEditorNoMatches;
                } else {
                  label = '';
                }
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.isSearching)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 64),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      tooltip: l10n.previousTooltip,
                      onPressed: count > 0 ? () => onStep(-1) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      tooltip: l10n.nextTooltip,
                      onPressed: count > 0 ? () => onStep(1) : null,
                    ),
                  ],
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l10n.closeSearchTooltip,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for the password of an encrypted document.
class PdfPasswordPrompt extends StatefulWidget {
  const PdfPasswordPrompt({
    super.key,
    required this.rejected,
    required this.onSubmit,
  });

  /// The last password tried was wrong.
  final bool rejected;
  final ValueChanged<String> onSubmit;

  @override
  State<PdfPasswordPrompt> createState() => _PdfPasswordPromptState();
}

class _PdfPasswordPromptState extends State<PdfPasswordPrompt> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isNotEmpty) widget.onSubmit(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline_rounded, size: 48, color: cs.primary),
              const SizedBox(height: 16),
              Text(l10n.passwordRequired, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                autofocus: true,
                obscureText: true,
                enableIMEPersonalizedLearning: false,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.passwordFieldLabel,
                  errorText: widget.rejected ? l10n.incorrectPassword : null,
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submit, child: Text(l10n.unlock)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Covers the document while its pages are being sent to the printer.
class PdfPrintingOverlay extends StatelessWidget {
  const PdfPrintingOverlay({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onCancel,
  });

  /// The page being drawn, from 0.
  final int page;
  final int pageCount;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ModalBarrier(dismissible: false, color: Colors.black38),
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(strokeWidth: 2.5),
                  const SizedBox(height: 16),
                  Text(l10n.pdfViewerPrintTooltip),
                  const SizedBox(height: 4),
                  Text(
                    l10n.xOfYCounter(page + 1, pageCount),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextButton(onPressed: onCancel, child: Text(l10n.cancel)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
