import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';

import '../../favorites/providers/favorites_providers.dart';
import 'widgets/library_count.dart';
import '../../playlists/data/models/playlist.dart';
import '../../playlists/providers/playlists_providers.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/presentation/widgets/soundify_track_tile.dart';
import '../../playlists/data/repositories/playlists_repository.dart';
import '../../playlists/presentation/widgets/playlist_form_dialog.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  int _favoritesPage = 1;
  int _playlistsPage = 1;
  bool _creating = false;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _createPlaylist() async {
    final form = await showDialog<PlaylistFormData>(
      context: context,
      builder: (context) => const PlaylistFormDialog(),
    );

    if (!mounted || form == null) return;

    setState(() => _creating = true);

    try {
      await ref
          .read(playlistsRepositoryProvider)
          .createPlaylist(
            name: form.name,
            description: form.description,
            isPublic: form.isPublic,
          );

      if (!mounted) return;

      // Refresh all cached playlist pages.
      ref.invalidate(playlistsProvider);

      setState(() {
        _playlistsPage = 1;
      });

      // Switch to Playlists to show the new item.
      _tabController.animateTo(
        1,
        duration: SoundifyMotion.durationOf(context, SoundifyMotion.standard),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پلی‌لیست با موفقیت ساخته شد')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('ساخت پلی‌لیست انجام نشد')));
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'کتابخانه',
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'ایجاد پلی‌لیست',
            onPressed: _creating ? null : _createPlaylist,
            icon: _creating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          tabs: const [
            Tab(icon: Icon(Icons.favorite_outline), text: 'علاقه‌مندی‌ها'),
            Tab(icon: Icon(Icons.library_music_outlined), text: 'پلی‌لیست‌ها'),
          ],
        ),
      ),
      body: SoundifyContentWidth(
        maxWidth: SoundifySizing.browsingContentMaxWidth,
        child: TabBarView(
        controller: _tabController,
        children: [
          _FavoritesTab(
            page: _favoritesPage,
            onPageChanged: (page) {
              setState(() => _favoritesPage = page);
            },
          ),
          _PlaylistsTab(
            page: _playlistsPage,
            onPageChanged: (page) {
              setState(() => _playlistsPage = page);
            },
          ),
        ],
        ),
      ),
    );
  }
}

// ---------------------------------------------
// Favorites
// ---------------------------------------------

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab({required this.page, required this.onPageChanged});

  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteTracksProvider(page));

    return favorites.when(
      loading: () => const _LibraryLoading(),
      error: (error, stackTrace) => _LoadError(
        message: 'دریافت علاقه‌مندی‌ها با مشکل مواجه شد',
        onRetry: () {
          ref.invalidate(favoriteTracksProvider(page));
        },
      ),
      data: (result) => RefreshIndicator(
        onRefresh: () async {
          try {
            final refreshFuture = ref.refresh(
              favoriteTracksProvider(page).future,
            );
            await refreshFuture;
          } catch (_) {
            // The provider displays the error state.
          }
        },
        child: ListView(
          key: PageStorageKey('favorites-page-$page'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(SoundifySpacing.md),
          children: [
            SoundifySectionHeader(
              title: 'آهنگ‌های موردعلاقه',
              subtitle: libraryCount(result.count, result.results.length),
            ),
            const SizedBox(height: 16),

            if (result.results.isEmpty)
              const SoundifyEmptyState(
                icon: Icons.favorite_border,
                title: 'هنوز آهنگی را به علاقه‌مندی‌ها اضافه نکرده‌اید',
              ),

            for (final track in result.results)
              _FavoriteTrackTile(track: track),

            const SizedBox(height: 16),

            _PaginationBar(
              page: page,
              hasNextPage: result.hasNextPage,
              onPageChanged: onPageChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTrackTile extends StatelessWidget {
  const _FavoriteTrackTile({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return SoundifyTrackTile(
      track: track,
      onTap: () {
        context.push('/tracks/${Uri.encodeComponent(track.id)}');
      },
    );
  }
}

// ---------------------------------------------
// Playlists
// ---------------------------------------------

class _PlaylistsTab extends ConsumerWidget {
  const _PlaylistsTab({required this.page, required this.onPageChanged});

  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider(page));

    return playlists.when(
      loading: () => const _LibraryLoading(),
      error: (error, stackTrace) => _LoadError(
        message: 'دریافت پلی‌لیست‌ها با مشکل مواجه شد',
        onRetry: () {
          ref.invalidate(playlistsProvider(page));
        },
      ),
      data: (result) => RefreshIndicator(
        onRefresh: () async {
          try {
            final refreshFuture = ref.refresh(playlistsProvider(page).future);
            await refreshFuture;
          } catch (_) {
            // The provider displays the error state.
          }
        },
        child: ListView(
          key: PageStorageKey('playlists-page-$page'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(SoundifySpacing.md),
          children: [
            SoundifySectionHeader(
              title: 'پلی‌لیست‌های من',
              subtitle: libraryCount(result.count, result.results.length),
            ),
            const SizedBox(height: 16),

            if (result.results.isEmpty)
              const SoundifyEmptyState(
                icon: Icons.library_music_outlined,
                title: 'هنوز پلی‌لیستی نساخته‌اید',
              ),

            for (final playlist in result.results)
              _PlaylistTile(playlist: playlist),

            const SizedBox(height: 16),

            _PaginationBar(
              page: page,
              hasNextPage: result.hasNextPage,
              onPageChanged: onPageChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistTile extends StatelessWidget {
  const _PlaylistTile({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final trackCount = playlist.trackCount;

    final countText = trackCount == null
        ? 'تعداد آهنگ نامشخص'
        : '$trackCount آهنگ';

    final description = playlist.description?.trim();

    return Card(
      child: ListTile(
        leading: const Icon(Icons.queue_music, size: 32),
        title: Text(
          playlist.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          description == null || description.isEmpty
              ? countText
              : '$countText • $description',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const SoundifyForwardChevron(),
        onTap: () {
          context.push('/playlists/${playlist.id}');
        },
      ),
    );
  }
}

// ---------------------------------------------
// Shared widgets
// ---------------------------------------------

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.page,
    required this.hasNextPage,
    required this.onPageChanged,
  });

  final int page;
  final bool hasNextPage;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => SoundifyPagination(
    page: page,
    onPrevious: page > 1 ? () => onPageChanged(page - 1) : null,
    onNext: hasNextPage ? () => onPageChanged(page + 1) : null,
  );
}

class _LibraryLoading extends StatelessWidget {
  const _LibraryLoading();

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    padding: EdgeInsets.all(SoundifySpacing.md),
    child: SoundifyTrackListSkeleton(),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: SoundifyErrorState(title: message, onRetry: onRetry),
    ),
  );
}
