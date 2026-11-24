import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart';
import '../../../features/auth/data/auth_repository.dart';
import '../../tracks/data/models/paginated_tracks.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/presentation/track_formatters.dart';
import '../../tracks/presentation/widgets/track_artwork.dart';
import '../../tracks/providers/tracks_providers.dart';
import '../../favorites/providers/favorites_providers.dart';
import '../../tracks/providers/search_tracks_provider.dart';
import '../../playlists/providers/playlists_providers.dart';
import '../../player/data/playback_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      await Future.wait([
        ref.refresh(featuredTracksProvider.future),
        ref.refresh(latestTracksProvider.future),
      ]);
    } catch (_) {
      // Provider errors are displayed in their respective
      // sections, including the retry button.
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(authRepositoryProvider);
    final session = ref.read(sessionControllerProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    await ref.read(playbackControllerProvider).stop();

    try {
      await repository.logout();
    } catch (_) {
      // Local logout should still work when offline.
    }

    try {
      await session.logout();
      container.invalidate(favoriteTracksProvider);
      container.invalidate(trackDetailsProvider);
      container.invalidate(latestTracksProvider);
      container.invalidate(featuredTracksProvider);
      container.invalidate(searchTracksProvider);
      container.invalidate(playlistsProvider);
      container.invalidate(playlistDetailsProvider);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('خروج از حساب انجام نشد')));
    }
  }

  void _openTrack(BuildContext context, Track track) {
    context.push('/tracks/${Uri.encodeComponent(track.id)}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredTracksProvider);
    final latest = ref.watch(latestTracksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Soundify'),
        actions: [
          IconButton(
            tooltip: 'تنظیمات امنیتی',
            icon: const Icon(Icons.security),
            onPressed: () => context.push('/security'),
          ),
          IconButton(
            tooltip: 'خروج از حساب',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'موسیقی برای هر لحظه',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'آهنگ‌های جدید و منتخب را کشف کنید',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),

            // Featured tracks section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: _SectionHeading(
                        title: 'آهنگ‌های منتخب',
                        icon: Icons.star_outline,
                      ),
                    ),
                    const SizedBox(height: 16),

                    featured.when(
                      loading: () => const _LoadingSection(height: 240),
                      error: (error, stackTrace) => _SectionError(
                        onRetry: () {
                          ref.invalidate(featuredTracksProvider);
                        },
                      ),
                      data: (page) {
                        if (page.results.isEmpty) {
                          return const _EmptySection(
                            message: 'هنوز آهنگ منتخبی وجود ندارد',
                          );
                        }

                        return _FeaturedTrackList(
                          tracks: page.results,
                          onTrackTap: (track) => _openTrack(context, track),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Recently added tracks section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeading(
                      title: 'تازه‌ترین آهنگ‌ها',
                      icon: Icons.library_music_outlined,
                    ),
                    const SizedBox(height: 16),

                    latest.when(
                      loading: () => const _LoadingSection(height: 160),
                      error: (error, stackTrace) => _SectionError(
                        onRetry: () {
                          ref.invalidate(latestTracksProvider);
                        },
                      ),
                      data: (page) {
                        if (page.results.isEmpty) {
                          return const _EmptySection(
                            message: 'هنوز آهنگی در فهرست نیست',
                          );
                        }

                        return _RecentTrackList(
                          page: page,
                          onTrackTap: (track) => _openTrack(context, track),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}

class _FeaturedTrackList extends StatelessWidget {
  const _FeaturedTrackList({required this.tracks, required this.onTrackTap});

  final List<Track> tracks;
  final ValueChanged<Track> onTrackTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: tracks.length,
        separatorBuilder: (context, index) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          final track = tracks[index];

          return SizedBox(
            width: 176,
            child: Card(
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

class _RecentTrackList extends StatelessWidget {
  const _RecentTrackList({required this.page, required this.onTrackTap});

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
              'نمایش اولین ${page.results.length} آهنگ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.music_off_outlined, size: 40),
            const SizedBox(height: 12),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 40),
            const SizedBox(height: 12),
            const Text(
              'دریافت آهنگ‌ها با مشکل مواجه شد',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('تلاش مجدد'),
            ),
          ],
        ),
      ),
    );
  }
}
