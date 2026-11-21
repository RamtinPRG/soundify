class Track {
  const Track({
    required this.id,
    this.title,
    this.artist,
    this.album,
    this.coverUrl,
    this.durationSeconds,
    this.streamUrl,
    this.isFavorite,
  });

  final String id;
  final String? title;
  final String? artist;
  final String? album;
  final String? coverUrl;
  final int? durationSeconds;
  final String? streamUrl;
  final bool? isFavorite;

  Duration? get duration {
    final seconds = durationSeconds;
    if (seconds == null) return null;

    return Duration(seconds: seconds);
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    final id = json['id'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Track must have a valid ID.');
    }

    return Track(
      id: id,
      title: json['title'] as String?,
      artist: json['artist'] as String?,
      album: json['album'] as String?,
      coverUrl: json['cover_url'] as String?,
      durationSeconds: json['duration'] as int?,
      streamUrl: json['stream_url'] as String?,
      isFavorite: json['is_favorite'] as bool?,
    );
  }
}
