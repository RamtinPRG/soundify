import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../library/presentation/widgets/library_count.dart';
import '../../tracks/presentation/widgets/soundify_track_tile.dart';
import '../providers/favorites_providers.dart';
import 'widgets/favorite_button.dart';

class FavoritesTab extends ConsumerWidget {
  const FavoritesTab({
    super.key,
    required this.page,
    required this.onPageChanged,
  });

  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = favoriteTracksProvider(page);
    final favorites = ref.watch(provider);
    return favorites.when(
      loading: () => const SingleChildScrollView(
        padding: EdgeInsets.all(SoundifySpacing.md),
        child: SoundifyTrackListSkeleton(),
      ),
      error: (error, stackTrace) => SingleChildScrollView(
        padding: const EdgeInsets.all(SoundifySpacing.md),
        child: Column(
          children: [
            SoundifyErrorState(
              title: 'دریافت علاقه‌مندی‌ها با مشکل مواجه شد',
              onRetry: () => ref.invalidate(provider),
            ),
            if (page > 1)
              SoundifyPagination(
                page: page,
                onPrevious: () => onPageChanged(page - 1),
              ),
          ],
        ),
      ),
      data: (result) => RefreshIndicator(
        onRefresh: () async {
          try {
            final refreshFuture = ref.refresh(provider.future);
            await refreshFuture;
          } catch (_) {
            // The provider displays the error state.
          }
        },
        child: CustomScrollView(
          key: PageStorageKey('favorites-page-$page'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(SoundifySpacing.md),
              sliver: SliverToBoxAdapter(
                child: SoundifySectionHeader(
                  title: 'آهنگ‌های موردعلاقه',
                  subtitle: libraryCount(result.count, result.results.length),
                ),
              ),
            ),
            if (result.results.isEmpty)
              const SliverToBoxAdapter(
                child: SoundifyEmptyState(
                  title: 'هنوز آهنگی را به علاقه‌مندی‌ها اضافه نکرده‌اید',
                  description: 'آهنگ‌های دلخواهتان را در بخش جستجو پیدا کنید.',
                  icon: Icons.favorite_border,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: SoundifySpacing.md,
              ),
              sliver: SliverList.builder(
                itemCount: result.results.length,
                itemBuilder: (context, index) {
                  final track = result.results[index];
                  return SoundifyTrackTile(
                    key: ValueKey('favorite-${track.id}-$index'),
                    track: track,
                    showAlbum: true,
                    action: FavoriteButton(
                      key: ValueKey('favorite-action-${track.id}-$index'),
                      track: track,
                      knownFavorite: true,
                    ),
                    subtitleMaxLines: 2,
                    onTap: () => context.push(
                      '/tracks/${Uri.encodeComponent(track.id)}',
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(SoundifySpacing.md),
              sliver: SliverToBoxAdapter(
                child: SoundifyPagination(
                  page: page,
                  onPrevious: page > 1 ? () => onPageChanged(page - 1) : null,
                  onNext: result.hasNextPage
                      ? () => onPageChanged(page + 1)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
