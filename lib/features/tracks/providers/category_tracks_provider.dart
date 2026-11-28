import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/music_category.dart';
import '../data/models/paginated_tracks.dart';
import '../data/repositories/tracks_repository.dart';

typedef CategoryRequest = ({MusicCategory category, int page});

final categoryTracksProvider = FutureProvider.autoDispose
    .family<PaginatedTracks, CategoryRequest>((ref, request) {
      final repository = ref.watch(tracksRepositoryProvider);

      return switch (request.category) {
        MusicCategory.featured => repository.getFeaturedTracks(
          page: request.page,
          pageSize: 20,
        ),

        MusicCategory.latest => repository.getTracks(
          ordering: TrackOrdering.newest,
          page: request.page,
          pageSize: 20,
        ),

        MusicCategory.shortest => repository.getTracks(
          ordering: TrackOrdering.shortest,
          page: request.page,
          pageSize: 20,
        ),

        MusicCategory.longest => repository.getTracks(
          ordering: TrackOrdering.longest,
          page: request.page,
          pageSize: 20,
        ),

        MusicCategory.all => repository.getTracks(
          ordering: TrackOrdering.titleAscending,
          page: request.page,
          pageSize: 20,
        ),
      };
    });
