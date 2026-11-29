import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';

class SearchHistoryPanel extends StatelessWidget {
  const SearchHistoryPanel({
    super.key,
    required this.entries,
    required this.onSelect,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> entries;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SoundifySectionHeader(
        title: 'جستجوهای اخیر',
        actionLabel: 'پاک کردن همه',
        onAction: onClear,
      ),
      const SizedBox(height: SoundifySpacing.xs),
      Wrap(
        spacing: SoundifySpacing.xs,
        runSpacing: SoundifySpacing.xs,
        children: [
          for (final query in entries)
            InputChip(
              key: ValueKey('recent-search-$query'),
              avatar: const Icon(Icons.history_rounded),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: SoundifyMetadataText(query),
              ),
              onPressed: () => onSelect(query),
              onDeleted: () => onRemove(query),
              deleteButtonTooltipMessage: 'حذف جستجو',
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      ),
      const SizedBox(height: SoundifySpacing.md),
    ],
  );
}
