import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';

import '../../../tracks/data/models/music_category.dart';
import '../../../tracks/presentation/widgets/music_category_card.dart';

/// Curated entry points to actual catalog categories, not invented trends.
class SearchDiscovery extends StatelessWidget {
  const SearchDiscovery({super.key, required this.onCategory});

  final ValueChanged<MusicCategory> onCategory;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: SoundifySpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SoundifySectionHeader(
          title: 'موسیقی دلخواهت را پیدا کن',
          subtitle:
              'نام آهنگ، خواننده یا آلبوم را جستجو کن یا دسته‌ای را انتخاب کن.',
        ),
        const SizedBox(height: SoundifySpacing.md),
        for (final category in MusicCategory.values) ...[
          LayoutBuilder(
            builder: (context, constraints) => MusicCategoryCard(
              category: category,
              horizontal: constraints.maxWidth >= 240,
              onTap: () => onCategory(category),
            ),
          ),
          const SizedBox(height: SoundifySpacing.sm),
        ],
      ],
    ),
  );
}

List<String> matchingSearchSuggestions(List<String> entries, String draft) {
  final key = draft.trim().toLowerCase();
  if (key.isEmpty) return const [];
  return entries
      .where((entry) {
        final normalized = entry.toLowerCase();
        return normalized != key && normalized.startsWith(key);
      })
      .take(4)
      .toList(growable: false);
}

class SearchQuerySuggestions extends StatelessWidget {
  const SearchQuerySuggestions({
    super.key,
    required this.entries,
    required this.draft,
    required this.onSelect,
  });

  final List<String> entries;
  final String draft;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final matches = matchingSearchSuggestions(entries, draft);
    if (matches.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SoundifySectionHeader(title: 'پیشنهاد از جستجوهای اخیر'),
        for (final query in matches)
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: SoundifyMetadataText(query),
            onTap: () => onSelect(query),
          ),
      ],
    );
  }
}
