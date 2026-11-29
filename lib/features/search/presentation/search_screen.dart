import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_app_bar.dart';

import '../../tracks/data/models/paginated_tracks.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/data/repositories/tracks_repository.dart';
import '../../tracks/presentation/track_formatters.dart';
import '../../tracks/presentation/widgets/track_artwork.dart';
import '../../tracks/providers/search_tracks_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  Timer? _debounce;

  String _query = '';
  int _page = 1;
  TrackOrdering _ordering = TrackOrdering.newest;

  void _applyQuery(String text) {
    final query = text.trim();

    if (query == _query && _page == 1) return;

    setState(() {
      _query = query;
      _page = 1;
    });
  }

  void _onSearchChanged(String text) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _applyQuery(text);
    });
  }

  void _onSearchSubmitted(String text) {
    _debounce?.cancel();
    _applyQuery(text);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _applyQuery('');
  }

  void _changeOrdering(TrackOrdering? ordering) {
    if (ordering == null) return;

    setState(() {
      _ordering = ordering;
      _page = 1;
    });
  }

  void _openTrack(Track track) {
    context.push('/tracks/${Uri.encodeComponent(track.id)}');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onChanged: _onSearchChanged,
        onSubmitted: _onSearchSubmitted,
        decoration: InputDecoration(
          hintText: 'جستجوی آهنگ، خواننده یا آلبوم',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'پاک کردن جستجو',
            icon: const Icon(Icons.clear),
            onPressed: _clearSearch,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildSorting() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.sort),
          const SizedBox(width: 8),
          const Text('مرتب‌سازی:'),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButton<TrackOrdering>(
              value: _ordering,
              isExpanded: true,
              onChanged: _changeOrdering,
              items: const [
                DropdownMenuItem(
                  value: TrackOrdering.newest,
                  child: Text('جدیدترین'),
                ),
                DropdownMenuItem(
                  value: TrackOrdering.oldest,
                  child: Text('قدیمی‌ترین'),
                ),
                DropdownMenuItem(
                  value: TrackOrdering.titleAscending,
                  child: Text('عنوان (صعودی)'),
                ),
                DropdownMenuItem(
                  value: TrackOrdering.titleDescending,
                  child: Text('عنوان (نزولی)'),
                ),
                DropdownMenuItem(
                  value: TrackOrdering.shortest,
                  child: Text('کوتاه‌ترین'),
                ),
                DropdownMenuItem(
                  value: TrackOrdering.longest,
                  child: Text('طولانی‌ترین'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackTile(Track track) {
    return ListTile(
      leading: TrackArtwork(track: track, size: 56),
      title: Text(
        track.title ?? 'بدون عنوان',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          track.artist ?? 'هنرمند نامشخص',
          if (track.album != null && track.album!.isNotEmpty) track.album!,
        ].join(' • '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(formatTrackDuration(track.durationSeconds)),
      ),
      onTap: () => _openTrack(track),
    );
  }

  Widget _buildResults(PaginatedTracks page) {
    if (page.results.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64),
            SizedBox(height: 16),
            Text('آهنگی پیدا نشد'),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'تعداد نتایج: ${page.count ?? page.results.length}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),

        Expanded(
          child: ListView.builder(
            itemCount: page.results.length,
            itemBuilder: (context, index) {
              return _buildTrackTile(page.results[index]);
            },
          ),
        ),

        // Pagination controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _page > 1
                    ? () {
                        setState(() => _page--);
                      }
                    : null,
                child: const Text('صفحه قبل'),
              ),

              Text('صفحه $_page'),

              FilledButton(
                onPressed: page.hasNextPage
                    ? () {
                        setState(() => _page++);
                      }
                    : null,
                child: const Text('صفحه بعد'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(SearchTracksArgs args) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 56),
          const SizedBox(height: 16),
          const Text('دریافت نتایج جستجو با مشکل مواجه شد'),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(searchTracksProvider(args));
            },
            icon: const Icon(Icons.refresh),
            label: const Text('تلاش مجدد'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = (query: _query, ordering: _ordering, page: _page);

    final results = ref.watch(searchTracksProvider(args));

    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'جستجوی موسیقی',
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildSearchField(),
          _buildSorting(),

          Expanded(
            child: results.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _buildError(args),
              data: _buildResults,
            ),
          ),
        ],
      ),
    );
  }
}
