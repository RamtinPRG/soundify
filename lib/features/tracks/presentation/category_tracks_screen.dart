import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_app_bar.dart';

import '../../player/presentation/widgets/mini_player.dart';

import '../data/models/music_category.dart';
import '../data/models/track.dart';
import '../providers/category_tracks_provider.dart';
import 'widgets/track_artwork.dart';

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

    setState(() {
      _page = page;
    });
  }

  Future<void> _refresh() async {
    try {
      final future = ref.refresh(categoryTracksProvider(_request).future);
      await future;
    } catch (_) {
      // Errors are displayed by AsyncValue.when.
    }
  }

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
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 56),

                const SizedBox(height: 16),

                const Text(
                  'دریافت آهنگ‌ها انجام نشد',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('تلاش مجدد'),
                ),

                if (_page > 1)
                  TextButton(
                    onPressed: () {
                      _changePage(_page - 1);
                    },
                    child: const Text('صفحه قبل'),
                  ),
              ],
            ),
          ),
        ),

        data: (data) {
          final tracks = data.results;

          return RefreshIndicator(
            onRefresh: _refresh,

            child: ListView.builder(
              controller: _scrollController,

              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),

              itemCount: tracks.length + 2,

              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      data.count == null ? 'صفحه $_page' : '${data.count} آهنگ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }

                if (index == tracks.length + 1) {
                  return Column(
                    children: [
                      if (tracks.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(Icons.music_off_rounded, size: 48),

                              SizedBox(height: 12),

                              Text('آهنگی یافت نشد'),
                            ],
                          ),
                        ),

                      _PaginationControls(
                        page: _page,
                        hasNext: data.next != null,
                        onPrevious: _page > 1
                            ? () => _changePage(_page - 1)
                            : null,
                        onNext: data.next != null
                            ? () => _changePage(_page + 1)
                            : null,
                      ),
                    ],
                  );
                }

                final track = tracks[index - 1];

                return _CategoryTrackTile(track: track);
              },
            ),
          );
        },
      ),
    );
  }
}

class _CategoryTrackTile extends StatelessWidget {
  const _CategoryTrackTile({required this.track});

  final Track track;

  String get _duration {
    final seconds = track.durationSeconds;

    if (seconds == null || seconds < 0) {
      return '--:--';
    }

    final minutes = seconds ~/ 60;

    final remainder = (seconds % 60).toString().padLeft(2, '0');

    return '$minutes:$remainder';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final metadata = [
      track.artist ?? 'هنرمند نامشخص',

      if (track.album != null && track.album!.trim().isNotEmpty) track.album!,
    ].join(' • ');

    return ListTile(
      key: ValueKey('category-track-${track.id}'),

      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),

      leading: TrackArtwork(track: track, size: 56),

      title: Text(
        track.title ?? 'بدون عنوان',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      subtitle: Text(metadata, maxLines: 2, overflow: TextOverflow.ellipsis),

      trailing: Text(
        _duration,
        textDirection: TextDirection.ltr,
        style: theme.textTheme.bodySmall,
      ),

      onTap: () {
        context.push('/tracks/${Uri.encodeComponent(track.id)}');
      },
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.page,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final bool hasNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    if (page == 1 && !hasNext) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onPrevious,
              child: const Text('صفحه قبل'),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('$page'),
          ),

          Expanded(
            child: FilledButton(
              onPressed: onNext,
              child: const Text('صفحه بعد'),
            ),
          ),
        ],
      ),
    );
  }
}
