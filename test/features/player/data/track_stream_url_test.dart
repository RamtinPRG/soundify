import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/features/player/data/track_stream_url.dart';

void main() {
  test('Builds the Soundify streaming URL', () {
    final url = trackStreamUrl('T-123');

    expect(url, 'https://soundify.easyfound.ir/api/v1/tracks/T-123/stream');
  });

  test('Trims whitespace from track IDs', () {
    final url = trackStreamUrl('  T-123  ');

    expect(url, 'https://soundify.easyfound.ir/api/v1/tracks/T-123/stream');
  });

  test('Rejects empty track IDs', () {
    expect(() => trackStreamUrl(''), throwsArgumentError);
  });

  test('Encodes special characters in track IDs', () {
    final url = trackStreamUrl('T/123');

    expect(url, contains('T%2F123'));
  });
}
