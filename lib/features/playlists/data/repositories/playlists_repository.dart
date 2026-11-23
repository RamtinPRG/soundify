import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_provider.dart';
import '../models/paginated_playlists.dart';
import '../models/playlist.dart';
import '../models/playlist_detail.dart';

class PlaylistsRepository {
  const PlaylistsRepository(this._api);

  final ApiClient _api;

  static String _playlistPath(int id) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Playlist ID must be positive.');
    }

    return '/playlists/$id';
  }

  static String _validateTrackId(String trackId) {
    final id = trackId.trim();

    if (id.isEmpty) {
      throw ArgumentError.value(
        trackId,
        'trackId',
        'Track ID cannot be empty.',
      );
    }

    return id;
  }

  static Map<String, dynamic> _expectObject(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object from the API.');
    }

    return data;
  }

  // GET /playlists
  Future<PaginatedPlaylists> getPlaylists({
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
      '/playlists',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    return PaginatedPlaylists.fromJson(_expectObject(response.data));
  }

  // GET /playlists/{id}
  Future<PlaylistDetail> getPlaylist(int id) async {
    final response = await _api.get(_playlistPath(id));

    return PlaylistDetail.fromJson(_expectObject(response.data));
  }

  // POST /playlists
  Future<Playlist> createPlaylist({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Playlist name cannot be empty.');
    }

    final response = await _api.post(
      '/playlists',
      data: {
        'name': trimmedName,
        'description': ?description,
        'is_public': isPublic,
      },
    );

    return Playlist.fromJson(_expectObject(response.data));
  }

  // PATCH /playlists/{id}
  Future<Playlist> updatePlaylist(
    int id, {
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    final path = _playlistPath(id);

    if (name == null && description == null && isPublic == null) {
      throw ArgumentError('Provide at least one field to update.');
    }

    if (name != null && name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Playlist name cannot be empty.');
    }

    final response = await _api.patch(
      path,
      data: {
        if (name != null) 'name': name.trim(),
        'description': ?description,
        'is_public': ?isPublic,
      },
    );

    return Playlist.fromJson(_expectObject(response.data));
  }

  // DELETE /playlists/{id}
  Future<void> deletePlaylist(int id) async {
    await _api.delete(_playlistPath(id));
  }

  // POST /playlists/{id}/tracks
  Future<void> addTrack(int playlistId, String trackId) async {
    final path = _playlistPath(playlistId);
    final validTrackId = _validateTrackId(trackId);

    await _api.post('$path/tracks', data: {'track_id': validTrackId});
  }

  // DELETE /playlists/{id}/tracks/{track_id}
  Future<void> removeTrack(int playlistId, String trackId) async {
    final path = _playlistPath(playlistId);
    final validTrackId = _validateTrackId(trackId);

    await _api.delete('$path/tracks/${Uri.encodeComponent(validTrackId)}');
  }
}

final playlistsRepositoryProvider = Provider<PlaylistsRepository>((ref) {
  return PlaylistsRepository(ref.read(apiClientProvider));
});
