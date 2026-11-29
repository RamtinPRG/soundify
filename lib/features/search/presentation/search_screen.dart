import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../tracks/data/models/music_category.dart';
import '../../tracks/data/models/paginated_tracks.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/data/repositories/tracks_repository.dart';
import '../../tracks/providers/search_tracks_provider.dart';
import 'search_history.dart';
import 'artist_search_provider.dart';
import 'widgets/search_filters.dart';
import 'widgets/search_history_panel.dart';
import 'widgets/search_input.dart';
import 'widgets/search_results.dart';
import 'widgets/search_suggestions.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'soundify-search');
  bool _wasComposing = false;
  final _scrollController = ScrollController();

  final _history = SearchHistory();
  Timer? _debounce;

  String _query = '';
  bool _pending = false;
  int _page = 1;
  TrackOrdering _ordering = TrackOrdering.newest;
  String _artist = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onEditingValue);
  }

  bool get _isComposing {
    final value = _searchController.value;
    return value.isComposingRangeValid && !value.composing.isCollapsed;
  }

  // IMEs can finish composing without changing the text. Handle that case
  // rather than leaving a pending query indefinitely.
  void _onEditingValue() {
    final composing = _isComposing;
    final finished = _wasComposing && !composing;
    _wasComposing = composing;
    if (finished || composing) _onSearchChanged(_searchController.text);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) _searchFocus.unfocus();
  }

  void _applyQuery(String text) {
    final query = text.trim();

    if (query == _query && _page == 1 && !_pending) return;

    _scrollToTop();
    setState(() {
      _pending = false;
      _query = query;
      _page = 1;
    });
  }

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    if (_isComposing) {
      if (!_pending) setState(() => _pending = true);
      return;
    }

    if (text.trim() == _query) {
      if (_pending) setState(() => _pending = false);
      return;
    }
    if (text.trim().isEmpty) {
      _applyQuery('');
      return;
    }
    setState(() => _pending = true);
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _applyQuery(text);
    });
  }

  void _onSearchSubmitted(String text) {
    _debounce?.cancel();
    setState(() => _history.record(text));
    _applyQuery(text);
    _searchFocus.unfocus();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _applyQuery('');
    _searchFocus.requestFocus();
  }

  Future<void> _editFilters() async {
    _searchFocus.unfocus();
    final result = await showDialog<SearchFilters>(
      context: context,
      builder: (context) => SearchFiltersDialog(
        initial: SearchFilters(ordering: _ordering, artist: _artist),
      ),
    );
    if (!mounted || result == null) return;
    if (result.ordering == _ordering && result.artist == _artist) return;
    _scrollToTop();
    setState(() {
      _ordering = result.ordering;
      _artist = result.artist;
      _page = 1;
    });
  }

  void _resetFilters() {
    _scrollToTop();
    setState(() {
      _ordering = TrackOrdering.newest;
      _artist = '';
      _page = 1;
    });
  }

  void _selectHistory(String query) {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _onSearchSubmitted(query);
  }

  void _openTrack(Track track) {
    _searchFocus.unfocus();
    setState(() => _history.record(_query));
    context.push('/tracks/${Uri.encodeComponent(track.id)}');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.removeListener(_onEditingValue);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Widget _buildSearchField() => SearchInput(
    controller: _searchController,
    focusNode: _searchFocus,
    onChanged: _onSearchChanged,
    onSubmitted: _onSearchSubmitted,
    onClear: _clearSearch,
  );

  Widget _buildSorting() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: SoundifySpacing.md),
    child: SearchFilterBar(
      filters: SearchFilters(ordering: _ordering, artist: _artist),
      onEdit: _editFilters,
      onReset: _resetFilters,
    ),
  );

  void _scrollToTop() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _changePage(int page) {
    if (page < 1 || page == _page) return;
    _scrollToTop();
    setState(() => _page = page);
  }

  List<Widget> _buildResults(PaginatedTracks page) => [
    SearchResults(
      data: page,
      page: _page,
      onTrackTap: _openTrack,
      onPrevious: _page > 1 ? () => _changePage(_page - 1) : null,
      onNext: page.hasNextPage ? () => _changePage(_page + 1) : null,
    ),
  ];

  Widget _buildError(VoidCallback onRetry) => Column(
    children: [
      SoundifyErrorState(
        title: 'دریافت نتایج جستجو با مشکل مواجه شد',
        onRetry: onRetry,
      ),
      if (_page > 1)
        TextButton(
          onPressed: () => _changePage(_page - 1),
          child: const Text('صفحه قبل'),
        ),
    ],
  );

  void _openCategory(MusicCategory category) {
    _searchFocus.unfocus();
    context.push('/catalog/${category.name}');
  }

  @override
  Widget build(BuildContext context) {
    final args = (query: _query, ordering: _ordering, page: _page);
    final provider = _artist.isEmpty
        ? searchTracksProvider(args)
        : artistSearchTracksProvider((
            query: _query,
            artist: _artist,
            ordering: _ordering,
            page: _page,
          ));
    final idle =
        !_pending &&
        _query.isEmpty &&
        _artist.isEmpty &&
        _ordering == TrackOrdering.newest;
    // Do not fetch the entire catalog on an idle or still-editing search.
    final results = idle || _pending ? null : ref.watch(provider);
    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'جستجوی موسیقی',
        automaticallyImplyLeading: false,
      ),
      body: SoundifyContentWidth(
        maxWidth: SoundifySizing.browsingContentMaxWidth,
        child: CustomScrollView(
          key: const PageStorageKey('search-scroll'),
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(SoundifySpacing.md),
              sliver: SliverToBoxAdapter(child: _buildSearchField()),
            ),
            if (_query.isEmpty && !_pending && _history.entries.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SoundifySpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: SearchHistoryPanel(
                    entries: _history.entries,
                    onSelect: _selectHistory,
                    onRemove: (query) => setState(() => _history.remove(query)),
                    onClear: () => setState(_history.clear),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _buildSorting()),
            if (!idle && _searchController.text.trim().isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SoundifySpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: SearchQuerySuggestions(
                    entries: _history.entries,
                    draft: _searchController.text,
                    onSelect: _selectHistory,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: SoundifySpacing.md,
              ),
              sliver: SliverMainAxisGroup(
                slivers: idle
                    ? [
                        SliverToBoxAdapter(
                          child: SearchDiscovery(onCategory: _openCategory),
                        ),
                      ]
                    : _pending
                    ? [
                        SliverToBoxAdapter(
                          child: Semantics(
                            liveRegion: true,
                            child: const Padding(
                              padding: EdgeInsets.all(SoundifySpacing.md),
                              child: Text('در حال آماده‌سازی جستجو'),
                            ),
                          ),
                        ),
                      ]
                    : results!.when(
                        loading: () => const [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: SoundifySpacing.md,
                              ),
                              child: SoundifyTrackListSkeleton(),
                            ),
                          ),
                        ],
                        error: (error, stackTrace) => [
                          SliverToBoxAdapter(
                            child: _buildError(() => ref.invalidate(provider)),
                          ),
                        ],
                        data: _buildResults,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
