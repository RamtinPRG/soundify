import 'track.dart';

class PaginatedTracks {
  const PaginatedTracks({
    required this.results,
    this.count,
    this.next,
    this.previous,
  });

  final int? count;
  final String? next;
  final String? previous;
  final List<Track> results;

  bool get hasNextPage => next != null && next!.isNotEmpty;

  bool get hasPreviousPage => previous != null && previous!.isNotEmpty;

  factory PaginatedTracks.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];

    if (rawResults is! List) {
      throw const FormatException('Expected a list of tracks in results.');
    }

    final tracks = rawResults
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid track object.');
          }

          return Track.fromJson(item);
        })
        .toList(growable: false);

    return PaginatedTracks(
      count: json['count'] as int?,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: tracks,
    );
  }
}
