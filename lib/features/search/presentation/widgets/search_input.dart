import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';

/// Direction-aware search input with an independent clear action.
class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final direction = Directionality.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) => TextField(
        key: const ValueKey('search-input'),
        controller: controller,
        focusNode: focusNode,
        onTapOutside: (_) => focusNode?.unfocus(),
        textDirection: metadataDirection(value.text, fallback: direction),
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: 'جستجوی آهنگ، خواننده یا آلبوم',
          labelText: 'جستجو',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: colors.surfaceContainerHigh,
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('search-clear'),
                  tooltip: 'پاک کردن جستجو',
                  constraints: const BoxConstraints.tightFor(
                    width: SoundifySizing.touchTarget,
                    height: SoundifySizing.touchTarget,
                  ),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                ),
        ),
      ),
    );
  }
}
