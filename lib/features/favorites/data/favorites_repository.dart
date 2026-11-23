import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_provider.dart';
import '../../tracks/data/models/paginated_tracks.dart';

class FavoritesRepository {
  const FavoritesRepository(this._api);

  final ApiClient _api;

  Future<PaginatedTracks> getFavorites({
    int page = 1,
    int pageSize = 20,
  }) async {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Page must be at least 1.');
    }

    if (pageSize < 1 || pageSize > 50) {
      throw ArgumentError.value(
        pageSize,
        'pageSize',
        'Page size must be between 1 and 50.',
      );
    }

    final response = await _api.get(
      '/favorites',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object for favorites.');
    }

    return PaginatedTracks.fromJson(data);
  }

  Future<void> addFavorite(String trackId) async {
    if (trackId.trim().isEmpty) {
      throw ArgumentError.value(
        trackId,
        'trackId',
        'Track ID cannot be empty.',
      );
    }

    await _api.post('/favorites', data: {'track_id': trackId});
  }

  Future<void> removeFavorite(String trackId) async {
    if (trackId.trim().isEmpty) {
      throw ArgumentError.value(
        trackId,
        'trackId',
        'Track ID cannot be empty.',
      );
    }

    await _api.delete('/favorites/${Uri.encodeComponent(trackId)}');
  }
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository(ref.read(apiClientProvider));
});
