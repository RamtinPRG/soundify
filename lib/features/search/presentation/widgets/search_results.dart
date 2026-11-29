import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../../tracks/data/models/paginated_tracks.dart';
import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/widgets/soundify_track_tile.dart';

/// Lazy results within the search screen's existing scroll view.
class SearchResults extends StatelessWidget {
  const SearchResults({
    super.key,
    required this.data,
    required this.page,
    required this.onTrackTap,
    this.onPrevious,
    this.onNext,
  });

  final PaginatedTracks data;
  final int page;
  final ValueChanged<Track> onTrackTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final count = toPersianDigits(
      (data.count ?? data.results.length).toString(),
    );
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: SoundifySpacing.md),
            child: SoundifySectionHeader(
              title: 'نتایج جستجو',
              subtitle: data.count == null
                  ? 'تعداد نتایج این صفحه: $count'
                  : 'تعداد نتایج: $count',
            ),
          ),
        ),
        if (data.results.isEmpty)
          const SliverToBoxAdapter(
            child: SoundifyEmptyState(
              title: 'آهنگی پیدا نشد',
              icon: Icons.search_off_rounded,
              description:
                  'عبارت دیگری را امتحان کنید یا فیلترها را تغییر دهید.',
            ),
          )
        else
          SliverList.builder(
            itemCount: data.results.length,
            itemBuilder: (context, index) {
              final track = data.results[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: SoundifySpacing.xxs),
                child: SoundifyTrackTile(
                  key: ValueKey('search-result-$index-${track.id}'),
                  track: track,
                  showAlbum: true,
                  subtitleMaxLines: 2,
                  onTap: () => onTrackTap(track),
                ),
              );
            },
          ),
        if (page > 1 || data.hasNextPage)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: SoundifySpacing.lg),
              child: SoundifyPagination(
                page: page,
                onPrevious: onPrevious,
                onNext: data.hasNextPage ? onNext : null,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: SoundifySpacing.lg)),
      ],
    );
  }
}
