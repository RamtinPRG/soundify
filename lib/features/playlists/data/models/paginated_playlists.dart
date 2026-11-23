import 'playlist.dart';

class PaginatedPlaylists {
  const PaginatedPlaylists({
    required this.results,
    this.count,
    this.next,
    this.previous,
  });

  final List<Playlist> results;
  final int? count;
  final String? next;
  final String? previous;

  bool get hasNextPage => next != null && next!.isNotEmpty;

  bool get hasPreviousPage => previous != null && previous!.isNotEmpty;

  factory PaginatedPlaylists.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];

    if (rawResults is! List) {
      throw const FormatException('Expected a playlist results array.');
    }

    final playlists = rawResults
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid playlist object.');
          }

          return Playlist.fromJson(item);
        })
        .toList(growable: false);

    return PaginatedPlaylists(
      results: playlists,
      count: json['count'] as int?,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
    );
  }
}
