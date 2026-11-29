import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';

import '../../../tracks/data/models/paginated_tracks.dart';
import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/track_formatters.dart';
import '../../../tracks/presentation/widgets/track_artwork.dart';

const double _featuredWidth = 176;

// The existing featured cards are replaced in Step 3.2/3.3. For now, keep
// their dimensions but reserve enough space for both scaled metadata lines.
double _featuredHeight(BuildContext context) {
  final theme = Theme.of(context).textTheme;
  final scaler = MediaQuery.textScalerOf(context);
  double lineHeight(TextStyle? style, double fallbackSize) =>
      scaler.scale(style?.fontSize ?? fallbackSize) * (style?.height ?? 1.5);
  return math.max(
    240.0,
    200 + lineHeight(theme.titleSmall, 16) + lineHeight(theme.bodySmall, 13),
  );
}

class HomeFeaturedTrackList extends StatelessWidget {
  const HomeFeaturedTrackList({required this.tracks, required this.onTrackTap});

  final List<Track> tracks;
  final ValueChanged<Track> onTrackTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _featuredHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: tracks.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: SoundifySpacing.sm),
        itemBuilder: (context, index) {
          final track = tracks[index];

          return SizedBox(
            width: _featuredWidth,
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onTrackTap(track),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: TrackArtwork(track: track, size: 144)),
                      const SizedBox(height: 12),
                      Text(
                        track.title ?? 'بدون عنوان',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        track.artist ?? 'هنرمند نامشخص',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class HomeRecentTrackList extends StatelessWidget {
  const HomeRecentTrackList({required this.page, required this.onTrackTap});

  final PaginatedTracks page;
  final ValueChanged<Track> onTrackTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final track in page.results)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            leading: TrackArtwork(track: track, size: 54),
            title: Text(
              track.title ?? 'بدون عنوان',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              track.artist ?? 'هنرمند نامشخص',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(formatTrackDuration(track.durationSeconds)),
            ),
            onTap: () => onTrackTap(track),
          ),

        if (page.hasNextPage)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'نمایش اولین ${toPersianDigits(page.results.length.toString())} آهنگ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// Static placeholders share the same viewport as the featured track list.
class HomeFeaturedSkeleton extends StatelessWidget {
  const HomeFeaturedSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'در حال بارگذاری آهنگ‌های منتخب',
    child: ExcludeSemantics(
      child: SizedBox(
        height: _featuredHeight(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 4,
          separatorBuilder: (context, index) =>
              const SizedBox(width: SoundifySpacing.sm),
          itemBuilder: (context, index) => const SizedBox(
            width: _featuredWidth,
            child: Padding(
              padding: EdgeInsets.all(SoundifySpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: SoundifySkeleton(width: 144, height: 144)),
                  SizedBox(height: SoundifySpacing.sm),
                  SoundifySkeleton(width: 128, height: 16),
                  SizedBox(height: SoundifySpacing.xs),
                  SoundifySkeleton(width: 88, height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
