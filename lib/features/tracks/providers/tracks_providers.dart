import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/paginated_tracks.dart';
import '../data/models/track.dart';
import '../data/repositories/tracks_repository.dart';

final latestTracksProvider = FutureProvider<PaginatedTracks>((ref) async {
  final repository = ref.watch(tracksRepositoryProvider);

  return repository.getTracks(
    ordering: TrackOrdering.newest,
    page: 1,
    pageSize: 20,
  );
});

final featuredTracksProvider = FutureProvider<PaginatedTracks>((ref) async {
  final repository = ref.watch(tracksRepositoryProvider);

  return repository.getFeaturedTracks(page: 1, pageSize: 20);
});

final trackDetailsProvider = FutureProvider.autoDispose.family<Track, String>((
  ref,
  id,
) async {
  final repository = ref.watch(tracksRepositoryProvider);

  return repository.getTrack(id);
});
