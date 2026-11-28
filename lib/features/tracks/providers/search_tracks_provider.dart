import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/paginated_tracks.dart';
import '../data/repositories/tracks_repository.dart';

typedef SearchTracksArgs = ({String query, TrackOrdering ordering, int page});

final searchTracksProvider = FutureProvider.autoDispose
    .family<PaginatedTracks, SearchTracksArgs>((ref, args) async {
      final repository = ref.watch(tracksRepositoryProvider);

      return repository.getTracks(
        query: args.query,
        ordering: args.ordering,
        page: args.page,
        pageSize: 20,
      );
    });
