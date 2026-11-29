import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

void main() {
  test('Thumbnail decode widths use bounded physical-pixel buckets', () {
    expect(artworkThumbnailCacheWidth(48, 1), 64);
    expect(artworkThumbnailCacheWidth(56, 2), 128);
    expect(artworkThumbnailCacheWidth(64, 2), 128);
    expect(artworkThumbnailCacheWidth(56, 3), 256);
    expect(artworkThumbnailCacheWidth(144, 3), 512);
    expect(artworkThumbnailCacheWidth(144, 100), 1024);
    expect(artworkThumbnailCacheWidth(320, 3), isNull);
    expect(artworkThumbnailCacheWidth(400, 3), isNull);
    expect(artworkThumbnailCacheWidth(0, 3), isNull);
    expect(artworkThumbnailCacheWidth(56, double.nan), isNull);
    expect(artworkThumbnailCacheWidth(double.infinity, 3), isNull);
  });
}
