const _baseUrl = 'https://soundify.easyfound.ir/api/v1';

String trackStreamUrl(String trackId) {
  final id = trackId.trim();

  if (id.isEmpty) {
    throw ArgumentError.value(trackId, 'trackId', 'Track ID cannot be empty.');
  }

  return '$_baseUrl/tracks/${Uri.encodeComponent(id)}/stream';
}
