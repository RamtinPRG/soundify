import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/features/tracks/data/models/music_category.dart';

void main() {
  test('Parses valid category slugs', () {
    for (final category in MusicCategory.values) {
      expect(MusicCategory.fromSlug(category.name), category);
    }
  });

  test('Rejects unknown category slugs', () {
    expect(MusicCategory.fromSlug('invalid'), isNull);

    expect(MusicCategory.fromSlug(null), isNull);
  });
}
