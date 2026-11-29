import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../../tracks/data/repositories/tracks_repository.dart';

class SearchFilters {
  const SearchFilters({this.ordering = TrackOrdering.newest, this.artist = ''});

  final TrackOrdering ordering;
  final String artist;

  bool get isDefault => ordering == TrackOrdering.newest && artist.isEmpty;
}

String searchOrderingLabel(TrackOrdering ordering) => switch (ordering) {
  TrackOrdering.newest => 'جدیدترین',
  TrackOrdering.oldest => 'قدیمی‌ترین',
  TrackOrdering.titleAscending => 'عنوان (صعودی)',
  TrackOrdering.titleDescending => 'عنوان (نزولی)',
  TrackOrdering.shortest => 'کوتاه‌ترین',
  TrackOrdering.longest => 'طولانی‌ترین',
};

class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({
    super.key,
    required this.filters,
    required this.onEdit,
    required this.onReset,
  });

  final SearchFilters filters;
  final VoidCallback onEdit;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: SoundifySpacing.xs,
    runSpacing: SoundifySpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      OutlinedButton.icon(
        key: const ValueKey('search-edit-filters'),
        onPressed: onEdit,
        icon: const Icon(Icons.tune_rounded),
        label: const Text('فیلتر و مرتب‌سازی'),
      ),
      Text(searchOrderingLabel(filters.ordering)),
      if (filters.artist.isNotEmpty)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: SoundifyMetadataText('خواننده: ${filters.artist}'),
        ),
      if (!filters.isDefault)
        TextButton(onPressed: onReset, child: const Text('حذف فیلترها')),
    ],
  );
}

class SearchFiltersDialog extends StatefulWidget {
  const SearchFiltersDialog({super.key, required this.initial});

  final SearchFilters initial;

  @override
  State<SearchFiltersDialog> createState() => _SearchFiltersDialogState();
}

class _SearchFiltersDialogState extends State<SearchFiltersDialog> {
  late final _artist = TextEditingController(text: widget.initial.artist);
  late var _ordering = widget.initial.ordering;

  @override
  void dispose() {
    _artist.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('فیلتر و مرتب‌سازی'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('search-artist-filter'),
          controller: _artist,
          decoration: const InputDecoration(labelText: 'نام خواننده'),
        ),
        const SizedBox(height: SoundifySpacing.md),
        DropdownButton<TrackOrdering>(
          key: const ValueKey('search-ordering'),
          value: _ordering,
          isExpanded: true,
          onChanged: (value) {
            if (value != null) setState(() => _ordering = value);
          },
          items: [
            for (final value in TrackOrdering.values)
              DropdownMenuItem(
                value: value,
                child: Text(
                  searchOrderingLabel(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('انصراف'),
      ),
      TextButton(
        onPressed: () => setState(() {
          _artist.clear();
          _ordering = TrackOrdering.newest;
        }),
        child: const Text('بازنشانی'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(
          context,
        ).pop(SearchFilters(ordering: _ordering, artist: _artist.text.trim())),
        child: const Text('اعمال'),
      ),
    ],
  );
}
