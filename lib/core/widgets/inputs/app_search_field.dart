import 'package:material_ui/material_ui.dart';

/// The one search box of the app: a filled pill with a search icon and a clear
/// button, used above Settings and above Tools so the two look and sit alike.
///
/// [compact] is the smaller (36 px) rounded-rectangle form for a narrow rail
/// or a desktop header.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.clearTooltip,
    required this.onChanged,
    this.onSubmitted,
    this.compact = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(compact ? 10 : 28);
    const noBorder = BorderSide.none;

    return TextField(
      enableIMEPersonalizedLearning: false,
      controller: controller,
      focusNode: focusNode,
      style: compact ? Theme.of(context).textTheme.bodyMedium : null,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        hintText: hintText,
        isDense: compact,
        prefixIcon: Icon(Icons.search_rounded, size: compact ? 18 : null),
        prefixIconConstraints: compact
            ? const BoxConstraints(minWidth: 36, minHeight: 36)
            : null,
        suffixIconConstraints: compact
            ? const BoxConstraints(minWidth: 32, minHeight: 32)
            : null,
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: Icon(Icons.close_rounded, size: compact ? 16 : null),
              tooltip: clearTooltip,
              onPressed: () {
                controller.clear();
                onChanged('');
                focusNode.requestFocus();
              },
            );
          },
        ),
        filled: true,
        fillColor: cs.surfaceContainerHigh,
        contentPadding: compact
            ? const EdgeInsets.symmetric(vertical: 8, horizontal: 8)
            : const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: noBorder,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: noBorder,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
      ),
    );
  }
}
