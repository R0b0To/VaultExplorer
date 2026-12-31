import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/features/browser/viewer/editor_text_encoding.dart';

/// Shows a searchable picker listing the charsets supported on this platform.
///
/// Returns the selected [EditorTextEncoding], or null when dismissed.
Future<EditorTextEncoding?> showEditorEncodingPicker(
  BuildContext context, {
  required String currentEncodingName,
  String? title,
}) async {
  final encodings = await EditorTextEncoding.available();
  if (!context.mounted) return null;
  return showDialog<EditorTextEncoding>(
    context: context,
    builder: (dialogContext) => _EditorEncodingPickerDialog(
      encodings: encodings,
      currentEncodingName: currentEncodingName,
      title: title ?? dialogContext.l10n.textEditorEncodingTooltip,
    ),
  );
}

class _EditorEncodingPickerDialog extends StatefulWidget {
  final List<EditorTextEncoding> encodings;
  final String currentEncodingName;
  final String title;

  const _EditorEncodingPickerDialog({
    required this.encodings,
    required this.currentEncodingName,
    required this.title,
  });

  @override
  State<_EditorEncodingPickerDialog> createState() =>
      _EditorEncodingPickerDialogState();
}

class _EditorEncodingPickerDialogState
    extends State<_EditorEncodingPickerDialog> {
  static const double _rowHeight = 48.0;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<EditorTextEncoding> _filtered = widget.encodings;

  bool _isSelected(EditorTextEncoding encoding) =>
      encoding.name.toUpperCase() == widget.currentEncodingName.toUpperCase();

  @override
  void initState() {
    super.initState();
    final activeIndex = widget.encodings.indexWhere(_isSelected);
    if (activeIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final position = _scrollController.position;
        final target = (activeIndex * _rowHeight -
                position.viewportDimension / 2 +
                _rowHeight / 2)
            .clamp(0.0, position.maxScrollExtent);
        _scrollController.jumpTo(target);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String raw) {
    final query = raw.trim().toLowerCase();
    setState(() {
      _filtered = query.isEmpty
          ? widget.encodings
          : widget.encodings
                .where(
                  (e) =>
                      e.label.toLowerCase().contains(query) ||
                      e.name.toLowerCase().contains(query),
                )
                .toList(growable: false);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final showSearch = widget.encodings.length > 12;

    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSearch) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  enableIMEPersonalizedLearning: false,
                  textInputAction: TextInputAction.search,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: context.l10n.textEditorEncodingSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          ),
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: _filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          context.l10n.textEditorNoMatches,
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        shrinkWrap: true,
                        itemExtent: _rowHeight,
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final encoding = _filtered[index];
                          final selected = _isSelected(encoding);
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24,
                            ),
                            selected: selected,
                            selectedColor: cs.onPrimaryContainer,
                            selectedTileColor: cs.primaryContainer,
                            title: Text(
                              encoding.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: selected
                                  ? const TextStyle(fontWeight: FontWeight.w600)
                                  : null,
                            ),
                            trailing: selected
                                ? const Icon(Icons.check_rounded, size: 18)
                                : null,
                            onTap: () => Navigator.of(context).pop(encoding),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
