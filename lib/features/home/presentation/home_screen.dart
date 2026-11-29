import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';

import '../../tracks/data/models/music_category.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/presentation/widgets/music_categories.dart';
import '../../tracks/providers/tracks_providers.dart';
import 'widgets/home_catalog_section.dart';
import 'widgets/home_intro.dart';
import 'widgets/home_track_lists.dart';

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

  void _openTrack(BuildContext context, Track track) {
    context.push('/tracks/${Uri.encodeComponent(track.id)}');
  }

  void _openCategory(BuildContext context, MusicCategory category) {
    context.push('/catalog/${category.name}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredTracksProvider);
    final latest = ref.watch(latestTracksProvider);

    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'Soundify',
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'پروفایل کاربری',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final inset =
              constraints.maxWidth >= SoundifySizing.wideLayoutBreakpoint
              ? SoundifySpacing.lg
              : SoundifySpacing.md;
          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: CustomScrollView(
              key: const PageStorageKey('home-scroll'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    SoundifySpacing.lg,
                    inset,
                    SoundifySpacing.lg,
                  ),
                  sliver: const SliverToBoxAdapter(child: HomeIntro()),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    0,
                    inset,
                    SoundifySpacing.xl,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: HomeCatalogSection(
                      key: const ValueKey('home-featured-section'),
                      category: MusicCategory.featured,
                      result: featured,
                      loading: const HomeFeaturedSkeleton(),
                      emptyMessage: 'هنوز آهنگ منتخبی وجود ندارد',
                      onBrowse: () =>
                          _openCategory(context, MusicCategory.featured),
                      onRetry: () => ref.invalidate(featuredTracksProvider),
                      dataBuilder: (page) => HomeFeaturedTrackList(
                        tracks: page.results,
                        onTrackTap: (track) => _openTrack(context, track),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    0,
                    inset,
                    SoundifySpacing.xl,
                  ),
                  sliver: const SliverToBoxAdapter(child: MusicCategories()),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    0,
                    inset,
                    SoundifySpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: HomeCatalogSection(
                      key: const ValueKey('home-latest-section'),
                      category: MusicCategory.latest,
                      result: latest,
                      loading: const SoundifyTrackListSkeleton(count: 3),
                      emptyMessage: 'هنوز آهنگی در فهرست نیست',
                      onBrowse: () =>
                          _openCategory(context, MusicCategory.latest),
                      onRetry: () => ref.invalidate(latestTracksProvider),
                      dataBuilder: (page) => HomeRecentTrackList(
                        page: page,
                        onTrackTap: (track) => _openTrack(context, track),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
