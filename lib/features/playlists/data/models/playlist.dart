class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.isPublic,
    this.trackCount,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String? description;
  final bool? isPublic;
  final int? trackCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];

    if (id is! int || id <= 0) {
      throw const FormatException('Playlist must have a valid integer ID.');
    }

    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Playlist must have a valid name.');
    }

    DateTime? parseDate(dynamic value) {
      if (value is! String) return null;
      return DateTime.tryParse(value);
    }

    return Playlist(
      id: id,
      name: name,
      description: json['description'] as String?,
      isPublic: json['is_public'] as bool?,
      trackCount: json['track_count'] as int?,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
}
