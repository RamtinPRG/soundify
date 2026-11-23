import '../../../tracks/data/models/track.dart';
import 'playlist.dart';

class PlaylistTrack {
  const PlaylistTrack({required this.track, this.position});

  final Track track;
  final int? position;

  factory PlaylistTrack.fromJson(Map<String, dynamic> json) {
    return PlaylistTrack(
      track: Track.fromJson(json),
      position: json['position'] as int?,
    );
  }
}

class PlaylistDetail {
  const PlaylistDetail({required this.playlist, required this.tracks});

  final Playlist playlist;
  final List<PlaylistTrack> tracks;

  factory PlaylistDetail.fromJson(Map<String, dynamic> json) {
    final rawTracks = json['tracks'];

    if (rawTracks is! List) {
      throw const FormatException(
        'Expected a tracks array in playlist details.',
      );
    }

    final tracks = rawTracks
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid playlist track.');
          }

          return PlaylistTrack.fromJson(item);
        })
        .toList(growable: false);

    return PlaylistDetail(playlist: Playlist.fromJson(json), tracks: tracks);
  }
}
