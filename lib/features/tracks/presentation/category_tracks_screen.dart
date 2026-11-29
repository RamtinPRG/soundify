import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../player/presentation/widgets/mini_player.dart';
import '../data/models/music_category.dart';
import '../providers/category_tracks_provider.dart';
import 'widgets/music_category_header.dart';
import 'widgets/soundify_track_tile.dart';

class CategoryTracksScreen extends ConsumerStatefulWidget {
  const CategoryTracksScreen({super.key, required this.category});

  final MusicCategory category;

  @override
  ConsumerState<CategoryTracksScreen> createState() =>
      _CategoryTracksScreenState();
}

class _CategoryTracksScreenState extends ConsumerState<CategoryTracksScreen> {
  int _page = 1;
  final _scrollController = ScrollController();

  CategoryRequest get _request => (category: widget.category, page: _page);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _changePage(int page) {
    if (page < 1 || page == _page) return;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    setState(() => _page = page);
  }

  Future<void> _refresh() async {
    try {
      final future = ref.refresh(categoryTracksProvider(_request).future);
      await future;
    } catch (_) {
      // Errors are displayed by AsyncValue.when.
    }
  }

  Widget _pagination({required bool hasNext}) {
    if (_page == 1 && !hasNext) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: SoundifySpacing.lg),
      child: SoundifyPagination(
        page: _page,
        onPrevious: _page > 1 ? () => _changePage(_page - 1) : null,
        onNext: hasNext ? () => _changePage(_page + 1) : null,
      ),
    );
  }

  // Keep the same scroll view and collection header for every provider state.
  // The body items are built lazily, even when the catalog grows.
  Widget _collection({
    int? count,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => SoundifyContentWidth(
    maxWidth: SoundifySizing.browsingContentMaxWidth,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final inset =
            constraints.maxWidth >= SoundifySizing.wideLayoutBreakpoint
            ? SoundifySpacing.lg
            : SoundifySpacing.md;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              inset,
              SoundifySpacing.md,
              inset,
              SoundifySpacing.lg,
            ),
            itemCount: itemCount + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: SoundifySpacing.md),
                  child: MusicCategoryHeader(
                    category: widget.category,
                    page: _page,
                    totalCount: count,
                  ),
                );
              }
              return itemBuilder(context, index - 1);
            },
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(categoryTracksProvider(_request));
    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: widget.category.title,
        actions: [
          IconButton(
            tooltip: 'به‌روزرسانی',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),
      body: result.when(
        loading: () => _collection(
          itemCount: 1,
          itemBuilder: (context, index) => const SoundifyTrackListSkeleton(),
        ),
        error: (error, stackTrace) => _collection(
          itemCount: 2,
          itemBuilder: (context, index) => index == 0
              ? SoundifyErrorState(
                  title: 'دریافت آهنگ‌ها انجام نشد',
                  onRetry: _refresh,
                )
              : _pagination(hasNext: false),
        ),
        data: (data) {
          final tracks = data.results;
          final rowCount = tracks.isEmpty ? 1 : tracks.length;
          return _collection(
            count: data.count,
            itemCount: rowCount + 1,
            itemBuilder: (context, index) {
              if (index == rowCount) {
                return _pagination(hasNext: data.hasNextPage);
              }
              if (tracks.isEmpty) {
                return const SoundifyEmptyState(title: 'آهنگی یافت نشد');
              }
              final track = tracks[index];
              return SoundifyTrackTile(
                key: ValueKey('category-track-${track.id}'),
                track: track,
                showAlbum: true,
                subtitleMaxLines: 2,
                horizontalPadding: SoundifySpacing.xs,
                onTap: () =>
                    context.push('/tracks/${Uri.encodeComponent(track.id)}'),
              );
            },
          );
        },
      ),
    );
  }
}
