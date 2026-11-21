import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_provider.dart';
import '../models/paginated_tracks.dart';
import '../models/track.dart';

enum TrackOrdering {
  newest('-created_at'),
  oldest('created_at'),
  titleAscending('title'),
  titleDescending('-title'),
  shortest('duration'),
  longest('-duration');

  const TrackOrdering(this.apiValue);

  final String apiValue;
}

class TracksRepository {
  const TracksRepository(this._api);

  final ApiClient _api;

  static void _validatePagination(int page, int pageSize) {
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
  }

  static Map<String, dynamic> _expectObject(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object from the API.');
    }

    return data;
  }

  Future<PaginatedTracks> getTracks({
    String? query,
    String? artist,
    TrackOrdering ordering = TrackOrdering.newest,
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page, pageSize);

    final queryParameters = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      'ordering': ordering.apiValue,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (artist != null && artist.trim().isNotEmpty) 'artist': artist.trim(),
    };

    final response = await _api.get(
      '/tracks',
      queryParameters: queryParameters,
    );

    return PaginatedTracks.fromJson(_expectObject(response.data));
  }

  Future<PaginatedTracks> getFeaturedTracks({
    int page = 1,
    int pageSize = 20,
  }) async {
    _validatePagination(page, pageSize);

    final response = await _api.get(
      '/tracks/featured',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    return PaginatedTracks.fromJson(_expectObject(response.data));
  }

  Future<Track> getTrack(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Track ID cannot be empty.');
    }

    final encodedId = Uri.encodeComponent(id);

    final response = await _api.get('/tracks/$encodedId');

    return Track.fromJson(_expectObject(response.data));
  }
}

final tracksRepositoryProvider = Provider<TracksRepository>((ref) {
  return TracksRepository(ref.read(apiClientProvider));
});
