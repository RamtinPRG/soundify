import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tracks/data/models/paginated_tracks.dart';
import '../data/favorites_repository.dart';

final favoriteTracksProvider = FutureProvider.autoDispose
    .family<PaginatedTracks, int>((ref, page) async {
      final repository = ref.watch(favoritesRepositoryProvider);

      return repository.getFavorites(page: page, pageSize: 20);
    });
