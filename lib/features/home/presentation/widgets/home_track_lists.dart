import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';

import '../../../tracks/data/models/paginated_tracks.dart';
import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/track_formatters.dart';
import '../../../tracks/presentation/widgets/track_artwork.dart';

// Both the loaded carousel and its skeleton use the same geometry.
class _FeaturedGeometry {
  _FeaturedGeometry(BuildContext context, double availableWidth)
    : width = math.min(
        availableWidth,
        (availableWidth * 0.72).clamp(144.0, 248.0).toDouble(),
      ) {
    final scaler = MediaQuery.textScalerOf(context);
    final title = SoundifyTypography.title;
    final artist = SoundifyTypography.bodySmall;
    // Reserve two scaled single-line metadata slots and a small allowance
    // for the font's actual glyph metrics.
    height =
        artwork +
        2 * SoundifySpacing.xs +
        SoundifySpacing.sm +
        SoundifySpacing.xxs +
        scaler.scale(title.fontSize!) * title.height! +
        scaler.scale(artist.fontSize!) * artist.height! +
        SoundifySpacing.xs;
  }

  final double width;
  late final double height;

  double get artwork => math.max(0.0, width - 2 * SoundifySpacing.xs);
  double get stride => width + SoundifySpacing.sm;

  bool overflows(int count, double availableWidth) =>
      count > 0 && count * stride - SoundifySpacing.sm > availableWidth + 0.5;
}

/// A manually controlled carousel. Offset zero is the logical leading edge
/// in either layout direction, and the controller survives parent rebuilds.
class HomeFeaturedTrackList extends StatefulWidget {
  const HomeFeaturedTrackList({
    super.key,
    required this.tracks,
    required this.onTrackTap,
  });

  final List<Track> tracks;
  final ValueChanged<Track> onTrackTap;

  @override
  State<HomeFeaturedTrackList> createState() => _HomeFeaturedTrackListState();
}

class _HomeFeaturedTrackListState extends State<HomeFeaturedTrackList> {
  final _controller = ScrollController();
  bool _canPrevious = false;
  bool _canNext = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_scheduleSync);
  }

  // Metrics can change during layout (including a window resize). Update
  // the buttons after that frame, never call setState during layout.
  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      final position = _controller.hasClients ? _controller.position : null;
      final previous =
          position != null &&
          position.hasContentDimensions &&
          position.pixels > position.minScrollExtent + 0.5;
      final next =
          position != null &&
          position.hasContentDimensions &&
          position.pixels < position.maxScrollExtent - 0.5;
      if (previous != _canPrevious || next != _canNext) {
        setState(() {
          _canPrevious = previous;
          _canNext = next;
        });
      }
    });
  }

  void _move(double delta) {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final target = (position.pixels + delta)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.standard,
    );
    if (duration == Duration.zero) {
      _controller.jumpTo(target);
    } else {
      unawaited(
        _controller.animateTo(
          target,
          duration: duration,
          curve: SoundifyMotion.curve,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_scheduleSync);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (widget.tracks.isEmpty || constraints.maxWidth <= 0) {
          return const SizedBox.shrink();
        }
        final geometry = _FeaturedGeometry(context, constraints.maxWidth);
        final showControls = geometry.overflows(
          widget.tracks.length,
          constraints.maxWidth,
        );
        _scheduleSync();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: geometry.height,
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (_) {
                  _scheduleSync();
                  return false;
                },
                child: ListView.separated(
                  key: const PageStorageKey('home-featured-carousel'),
                  controller: _controller,
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.zero,
                  itemCount: widget.tracks.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: SoundifySpacing.sm),
                  itemBuilder: (context, index) {
                    final track = widget.tracks[index];
                    return SizedBox(
                      width: geometry.width,
                      child: _FeaturedCard(
                        key: ValueKey('featured-card-${track.id}'),
                        track: track,
                        artworkSize: geometry.artwork,
                        onTap: () => widget.onTrackTap(track),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (showControls)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'آهنگ‌های منتخب قبلی',
                    onPressed: _canPrevious
                        ? () => _move(-geometry.stride)
                        : null,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  IconButton(
                    tooltip: 'آهنگ‌های منتخب بعدی',
                    onPressed: _canNext ? () => _move(geometry.stride) : null,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    super.key,
    required this.track,
    required this.artworkSize,
    required this.onTap,
  });

  final Track track;
  final double artworkSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SoundifySpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: TrackArtwork(
                  track: track,
                  size: artworkSize,
                  borderRadius: SoundifyShapes.md,
                ),
              ),
              const SizedBox(height: SoundifySpacing.sm),
              SoundifyMetadataText(
                track.title ?? 'بدون عنوان',
                style: SoundifyTypography.title,
              ),
              const SizedBox(height: SoundifySpacing.xxs),
              SoundifyMetadataText(
                track.artist ?? 'هنرمند نامشخص',
                style: SoundifyTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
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

/// Static placeholders share the loaded carousel's card geometry.
class HomeFeaturedSkeleton extends StatelessWidget {
  const HomeFeaturedSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'در حال بارگذاری آهنگ‌های منتخب',
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <= 0) return const SizedBox.shrink();
          final geometry = _FeaturedGeometry(context, constraints.maxWidth);
          return SizedBox(
            height: geometry.height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: 4,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: SoundifySpacing.sm),
              itemBuilder: (context, index) => SizedBox(
                width: geometry.width,
                child: Padding(
                  padding: const EdgeInsets.all(SoundifySpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SoundifySkeleton(
                        width: geometry.artwork,
                        height: geometry.artwork,
                        radius: SoundifyShapes.md,
                      ),
                      const SizedBox(height: SoundifySpacing.sm),
                      SoundifySkeleton(
                        width: geometry.artwork * 0.8,
                        height: 16,
                      ),
                      const SizedBox(height: SoundifySpacing.xxs),
                      SoundifySkeleton(
                        width: geometry.artwork * 0.55,
                        height: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
