import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tracks/data/models/paginated_tracks.dart';
import '../../tracks/data/repositories/tracks_repository.dart';

typedef ArtistSearchArgs = ({
  String query,
  String artist,
  TrackOrdering ordering,
  int page,
});

/// Preserve the existing unfiltered provider API for other callers.
final artistSearchTracksProvider = FutureProvider.autoDispose
    .family<PaginatedTracks, ArtistSearchArgs>((ref, args) async {
      final repository = ref.watch(tracksRepositoryProvider);
      return repository.getTracks(
        query: args.query,
        artist: args.artist,
        ordering: args.ordering,
        page: args.page,
        pageSize: 20,
      );
    });
